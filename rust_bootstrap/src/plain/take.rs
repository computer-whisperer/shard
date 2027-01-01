//! The instances a body takes and the lambdas it lifts (`classify.shard`
//! take_instances, take_lambda, take_instance), and the loop that builds
//! what was demanded.
//!
//! A program holds no function value. A call of a template — a fn with a
//! function-typed binder — becomes the call of an instance: a fn of its
//! own for the tuple of shapes the call gives the template, named by the
//! taking module, the template with its type arguments, and each shape's
//! function with its captured count. A lambda is lifted to `OWNER.lam_N`,
//! the variables it uses its leading parameters. The instance's program
//! is read from the template's source (`read.rs` classify_instance).

use std::rc::Rc;

use super::settle::{c_type, expand_rows, lit_only, params_from, pat_types, shape_signature, tm_solve, tm_solve_at, tvar_count};
use super::{Decl, EBind, EDemand, EInfo, EShape, ETy, Name, Pat, R, Scope, Tables, Tm, Unread, unread};

/// What taking accumulates: the fn being read, the count of lambdas met — the next is
/// `lam_N` under the fn's name —, the lambdas lifted with their programs, the instances
/// demanded.
pub struct Tk {
    pub owner: Name,
    n: usize,
    pub lifted: Vec<Decl>,
    pub demands: Vec<EDemand>,
}

impl Tk {
    pub fn new(owner: &str) -> Tk {
        Tk { owner: owner.to_string(), n: 0, lifted: Vec::new(), demands: Vec::new() }
    }
}

/// Over the read body with its variables' types: every call of a template becomes the call
/// of its instance at the captured values then the data, and the instance is demanded; a
/// lambda is lifted.
pub fn take_instances(t: &Tables, sc: &Scope, tys: &[Option<ETy>], tm: Tm, acc: &mut Tk) -> R<Tm> {
    Ok(match tm {
        Tm::BVar(_) | Tm::Lit(_) | Tm::Absurd => tm,
        Tm::Ctor(c, args) => Tm::Ctor(c, take_all(t, sc, tys, args, acc)?),
        Tm::Call(f, args) => {
            let tmpl = if t.find_decl(&f).is_none() { t.templates.get(&f) } else { None };
            match tmpl {
                None => Tm::Call(f, take_all(t, sc, tys, args, acc)?),
                Some(tp) => {
                    // the types are solved over the arguments as read, before a lambda is
                    // lifted or an inner instance taken, where each still has its type
                    let orig = args.clone();
                    let args1 = take_all(t, sc, tys, args, acc)?;
                    if let Some(m) = captured_bad(t, tys, &tp.ebs, &orig) {
                        return unread("type_mismatch", m);
                    }
                    let sub = tm_solve(t, &[], tys, &tp.ebs, &orig);
                    take_instance(t, sc, &f, &tp.ebs, tp.nt, &sub, args1, acc)?
                }
            }
        }
        Tm::Prim(p, args) => Tm::Prim(p, take_all(t, sc, tys, args, acc)?),
        Tm::Ext(x, args) => Tm::Ext(x, take_all(t, sc, tys, args, acc)?),
        Tm::Match(s, arms) => {
            let st = c_type(t, tys, &s);
            let s1 = take_instances(t, sc, tys, *s, acc)?;
            let mut out = Vec::new();
            for (p, b) in arms {
                let mut tys1 = tys.to_vec();
                tys1.extend(pat_types(t, &st, &p));
                let b1 = take_instances(t, sc, &tys1, b, acc)?;
                out.push((p, b1));
            }
            Tm::Match(Box::new(s1), out)
        }
        Tm::Let(rs, b) => {
            let mut tys1 = tys.to_vec();
            let mut out = Vec::new();
            for v in rs {
                // typed as read: an instance's call has no type of its own
                let ty = c_type(t, &tys1, &v);
                out.push(take_instances(t, sc, &tys1, v, acc)?);
                tys1.push(ty);
            }
            Tm::Let(out, Box::new(take_instances(t, sc, &tys1, *b, acc)?))
        }
        Tm::If(c, a, b) => {
            let c1 = take_instances(t, sc, tys, *c, acc)?;
            let a1 = take_instances(t, sc, tys, *a, acc)?;
            let b1 = take_instances(t, sc, tys, *b, acc)?;
            Tm::If(Box::new(c1), Box::new(a1), Box::new(b1))
        }
        Tm::Lam(ts, rt, b) if ts.is_empty() => take_held(t, sc, tys, rt, *b, acc)?,
        Tm::Lam(ts, rt, b) => take_lambda(t, sc, tys, ts, rt, *b, acc)?,
    })
}

/// A term held at a type (classify.shard take_held): its term is walked and it stays held — no
/// lambda is lifted and no number taken. Where the term is a template's call the type is the
/// type expected of the call, and the instance is taken at the type arguments the arguments
/// and that type fix, as the call's arguments were read.
fn take_held(t: &Tables, sc: &Scope, tys: &[Option<ETy>], rt: ETy, b: Tm, acc: &mut Tk) -> R<Tm> {
    let b1 = match b {
        Tm::Call(f, args) if t.find_decl(&f).is_none() && t.templates.contains_key(&f) => {
            let tp = &t.templates[&f];
            let orig = args.clone();
            let args1 = take_all(t, sc, tys, args, acc)?;
            if let Some(m) = captured_bad(t, tys, &tp.ebs, &orig) {
                return unread("type_mismatch", m);
            }
            let sub = tm_solve_at(t, &[], tys, &tp.ebs, &tp.rt, &rt, &orig);
            take_instance(t, sc, &f, &tp.ebs, tp.nt, &sub, args1, acc)?
        }
        b => take_instances(t, sc, tys, b, acc)?,
    };
    Ok(Tm::Lam(Vec::new(), rt, Box::new(b1)))
}

fn take_all(t: &Tables, sc: &Scope, tys: &[Option<ETy>], ts: Vec<Tm>, acc: &mut Tk) -> R<Vec<Tm>> {
    let mut out = Vec::new();
    for x in ts {
        out.push(take_instances(t, sc, tys, x, acc)?);
    }
    Ok(out)
}

/// A lambda, lifted: OWNER.lam_N, numbered as the lambdas are met — an outer one before
/// those in its body. The body's variables that are not the lambda's own are captured, first
/// occurrence first, as the fn's leading parameters at their declared types; its binders
/// follow; its result is the type it states. What it leaves
/// in the body is the fn applied to the captured variables.
fn take_lambda(t: &Tables, sc: &Scope, tys: &[Option<ETy>], ts: Vec<ETy>, rt: ETy, b: Tm, acc: &mut Tk) -> R<Tm> {
    let n = acc.n + 1;
    acc.n = n;
    let mut tys1 = tys.to_vec();
    tys1.extend(ts.iter().cloned().map(Some));
    let b1 = take_instances(t, sc, &tys1, b.clone(), acc)?;
    let mut free = Vec::new();
    free_vars(&b, ts.len(), &mut free);
    let mut ctys = Vec::new();
    for j in &free {
        match tys.len().checked_sub(1 + *j).and_then(|k| tys[k].clone()) {
            Some(ty) if tvar_count(&ty) == 0 => ctys.push(ty),
            _ => {
                return unread(
                    "function_value",
                    "a lambda over a local with no closed E type — one whose type the declarations do not fix, or one over a type parameter",
                );
            }
        }
    }
    let rty = rt;
    if tvar_count(&rty) > 0 {
        return unread("function_value", "a lambda whose result is over a type parameter is not supported");
    }
    let name = format!("{}.lam_{}", acc.owner, n);
    let body = expand_rows(lam_body(b1, ts.len(), &free));
    let mut params = ctys;
    params.extend(ts);
    acc.lifted.push(Decl::Fn { name: name.clone(), ntp: 0, params, ret: rty, body: Some(body) });
    Ok(Tm::Call(name, free.iter().map(|j| Tm::BVar(*j)).collect()))
}

fn pat_slots(p: &Pat) -> usize {
    match p {
        Pat::Var => 1,
        Pat::Lit(_) => 0,
        Pat::Ctor(_, subs) => subs.iter().map(pat_slots).sum(),
    }
}

/// The variables of a term past its d innermost binders, as indices of the body around
/// it: each once, in order of first occurrence (an operator's operands and a call's
/// arguments left to right, a match's scrutinee before its rows, a let's values before its
/// body).
fn free_vars(tm: &Tm, d: usize, acc: &mut Vec<usize>) {
    match tm {
        Tm::BVar(i) => {
            if *i >= d && !acc.contains(&(*i - d)) {
                acc.push(*i - d);
            }
        }
        Tm::Lit(_) | Tm::Absurd => {}
        Tm::Ctor(_, args) | Tm::Call(_, args) | Tm::Prim(_, args) | Tm::Ext(_, args) => {
            for a in args {
                free_vars(a, d, acc);
            }
        }
        Tm::Match(s, arms) => {
            free_vars(s, d, acc);
            for (p, b) in arms {
                free_vars(b, d + pat_slots(p), acc);
            }
        }
        Tm::Let(rs, b) => {
            for (k, v) in rs.iter().enumerate() {
                free_vars(v, d + k, acc);
            }
            free_vars(b, d + rs.len(), acc);
        }
        Tm::If(a, b, c) => {
            free_vars(a, d, acc);
            free_vars(b, d, acc);
            free_vars(c, d, acc);
        }
        Tm::Lam(ts, _, b) => free_vars(b, d + ts.len(), acc),
    }
}

/// The lifted fn's body: a variable under the d binders in scope is as it was; a captured
/// one is its parameter, the captured leading.
fn lam_body(tm: Tm, d: usize, free: &[usize]) -> Tm {
    let all = |ts: Vec<Tm>| -> Vec<Tm> { ts.into_iter().map(|x| lam_body(x, d, free)).collect() };
    match tm {
        Tm::BVar(i) => {
            if i < d {
                return Tm::BVar(i);
            }
            match free.iter().position(|j| *j == i - d) {
                Some(p) => Tm::BVar(d + (free.len() - 1 - p)),
                None => Tm::BVar(i),
            }
        }
        Tm::Lit(_) | Tm::Absurd => tm,
        Tm::Ctor(c, args) => Tm::Ctor(c, all(args)),
        Tm::Call(f, args) => Tm::Call(f, all(args)),
        Tm::Prim(q, args) => Tm::Prim(q, all(args)),
        Tm::Ext(x, args) => Tm::Ext(x, all(args)),
        Tm::Match(s, arms) => Tm::Match(
            Box::new(lam_body(*s, d, free)),
            arms.into_iter()
                .map(|(p, b)| {
                    let k = pat_slots(&p);
                    (p, lam_body(b, d + k, free))
                })
                .collect(),
        ),
        Tm::Let(rs, b) => {
            let n = rs.len();
            let rs1 = rs.into_iter().enumerate().map(|(k, v)| lam_body(v, d + k, free)).collect();
            Tm::Let(rs1, Box::new(lam_body(*b, d + n, free)))
        }
        Tm::If(a, b, c) => Tm::If(Box::new(lam_body(*a, d, free)), Box::new(lam_body(*b, d, free)), Box::new(lam_body(*c, d, free))),
        Tm::Lam(ts, rt, b) => {
            let k = ts.len();
            Tm::Lam(ts, rt, Box::new(lam_body(*b, d + k, free)))
        }
    }
}

/// One template call: the shapes read off the static arguments, the instance named, the
/// call the instance's at the captured values then the data. A type argument left open —
/// undetermined, or a type parameter of the body — has no instance.
#[allow(clippy::too_many_arguments)]
fn take_instance(t: &Tables, sc: &Scope, c: &str, ebs: &[EBind], nt: usize, sub: &super::settle::Sub, args: Vec<Tm>, acc: &mut Tk) -> R<Tm> {
    let (shapes, caps, data) = take_args(t, &acc.lifted, c, ebs, args)?;
    let tye = params_from(sub, nt);
    if tye.iter().any(|x| tvar_count(x) > 0) {
        return unread("function_value", format!("{c}: an instance at an open type"));
    }
    let name = instance_name_of(sc, c, &tye, &shapes);
    if !acc.demands.iter().any(|d| d.name == name) {
        acc.demands.push(EDemand { name: name.clone(), c: c.to_string(), tye, shapes });
    }
    let mut all = caps;
    all.extend(data);
    Ok(Tm::Call(name, all))
}

/// The shapes of a call's static arguments, the captured values group by group, the data:
/// over the arguments once taken — a lambda is by now its lifted fn applied to what it
/// captured.
fn take_args(t: &Tables, ls: &[Decl], c: &str, ebs: &[EBind], args: Vec<Tm>) -> R<(Vec<EShape>, Vec<Tm>, Vec<Tm>)> {
    let (mut shapes, mut caps, mut data) = (Vec::new(), Vec::new(), Vec::new());
    for (b, a) in ebs.iter().zip(args) {
        match b {
            EBind::Data(_) => data.push(a),
            EBind::Static(doms, _) => match a {
                Tm::Call(g, cs) => {
                    let Some((ps, _)) = shape_signature(t, ls, &g) else {
                        return unread("function_value", format!("{g}: a static argument with no program of the E table"));
                    };
                    let n = cs.len();
                    if ps.len().checked_sub(n) != Some(doms.len()) {
                        return unread("function_value", format!("{g}: its parameters past the captured values are not the static parameter's arity"));
                    }
                    shapes.push(EShape { g, k: doms.len(), ctys: ps[..n].to_vec() });
                    caps.extend(cs);
                }
                _ => return unread("function_value", format!("{c}: a static argument is a lambda, a name or a named partial application")),
            },
        }
    }
    Ok((shapes, caps, data))
}

/// A named partial application's captured values against its name's declared parameter
/// types, over the call as read: None when every determined one agrees, else what differs.
fn captured_bad(t: &Tables, tys: &[Option<ETy>], ebs: &[EBind], args: &[Tm]) -> Option<String> {
    for (b, a) in ebs.iter().zip(args) {
        if let (EBind::Static(..), Tm::Call(g, cs)) = (b, a) {
            if let Some((ps, _)) = shape_signature(t, &[], g) {
                for (x, p) in cs.iter().zip(&ps) {
                    if let Some(at) = c_type(t, tys, x) {
                        // numerals alone under an Int parameter are the integer they are
                        let int = matches!(p, ETy::Con(n, a) if n == "Int" && a.is_empty());
                        if !(at == *p || (lit_only(x) && int)) {
                            return Some(format!("{g}: a captured value's type is not the parameter's"));
                        }
                    }
                }
            }
        }
    }
    None
}

fn flat_name(n: &str) -> String {
    n.replace('.', "_")
}

fn flat_ety(t: &ETy) -> String {
    match t {
        ETy::Var(i) => format!("T{i}"),
        ETy::Con(n, args) => format!("{}{}", flat_name(n), flat_etys(args)),
    }
}

fn flat_etys(ts: &[ETy]) -> String {
    ts.iter().map(|t| format!("_{}", flat_ety(t))).collect()
}

/// The instance's name: MODULE.TEMPLATE_flat[_TYPE…].of.SHAPE… — the taking module's, the
/// template flattened with its type arguments, `of`, then each shape as its function
/// flattened and its captured count (etable.shard instance_name_of).
pub fn instance_name_of(sc: &Scope, c: &str, tye: &[ETy], shapes: &[EShape]) -> Name {
    let mut name = sc.qualify(&format!("{}{}.of", flat_name(c), flat_etys(tye)));
    for s in shapes {
        name.push_str(&format!(".{}_{}", flat_name(&s.g), s.ctys.len()));
    }
    name
}

/// The instances of one template a closure may hold (loader.shard instance_budget).
const INSTANCE_BUDGET: usize = 1024;

/// What a body took, entered: the lambdas it lifted, each a fn of the taking module, then
/// each instance it demanded, read from its template's source — with the lambdas that
/// reading lifts and the instances it demands in turn, to a fixpoint.
pub fn enter(t: &mut Tables, sc: &Rc<Scope>, taker: &str, lifted: Vec<Decl>, demands: Vec<EDemand>, fuel: usize) {
    for d in lifted {
        match t.find_decl(d.name()) {
            None => {
                if let Decl::Fn { name, params, .. } = &d {
                    t.register(name, &sc.tag, EInfo::Fn(params.len()));
                }
                t.add_decl(d);
            }
            // the lambda read again
            Some(d0) if *d0 == d => {}
            // another declaration under the lambda's name: a function of the source
            Some(_) => t.name_taken(d.name()),
        }
    }
    for d in demands {
        if let Some(d0) = t.instances.get(&d.name) {
            if *d0 != d {
                t.unread.push((taker.to_string(), Unread("instance_clash", d.name.clone())));
            }
            continue;
        }
        // a declaration under the instance's name that is no instance: a function of the
        // source, whose signature was read before any body
        if t.find_decl(&d.name).is_some() {
            t.name_taken(&d.name);
            continue;
        }
        if fuel == 0 {
            t.unread.push((taker.to_string(), Unread("define_loop", "the instances did not settle".into())));
            return;
        }
        if t.instances.values().filter(|x| x.c == d.c).count() >= INSTANCE_BUDGET {
            t.unread.push((taker.to_string(), Unread("specialization_budget", d.c.clone())));
            return;
        }
        let Some(tm) = t.templates.get(&d.c).cloned() else {
            t.unread.push((taker.to_string(), Unread("unknown_template", d.c.clone())));
            continue;
        };
        match super::read::classify_instance(t, &tm, sc, &d) {
            Err(u) => t.unread.push((d.name.clone(), u)),
            Ok((decl, lifted2, demands2)) => {
                let name = d.name.clone();
                if let Decl::Fn { params, .. } = &decl {
                    t.register(&name, &sc.tag, EInfo::Fn(params.len()));
                }
                // its lambdas before it, as the loader enters them
                enter(t, sc, &name, lifted2, Vec::new(), fuel);
                t.add_decl(decl);
                t.instances.insert(name.clone(), d);
                enter(t, sc, &name, Vec::new(), demands2, fuel - 1);
            }
        }
    }
}
