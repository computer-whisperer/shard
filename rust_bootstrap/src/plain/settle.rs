//! A read body's static types, its operators by their operands' types, its
//! rows written out (`v3/meta/classify.shard`: c_type, settle_ops,
//! expand_rows — the same functions by name).
//!
//! The variables' types are a slice, the outermost first: `BVar i` is at
//! `tys[len - 1 - i]`.

use super::read::{bool_eq_cond, bool_false, bool_true, cmp_prim, prim_find, realization_type};
use super::{Decl, EBind, EInfo, ETy, Lit, Name, Pat, R, Tables, Tm, rep_row, unread};

fn con(n: &str) -> ETy {
    ETy::Con(n.to_string(), vec![])
}

fn is_named(t: &Option<ETy>, n: &str) -> bool {
    matches!(t, Some(ETy::Con(m, args)) if m == n && args.is_empty())
}

pub fn subst_ty(args: &[ETy], t: &ETy) -> ETy {
    match t {
        ETy::Var(i) => args.get(*i).cloned().unwrap_or(ETy::Var(*i)),
        ETy::Con(n, ts) => ETy::Con(n.clone(), ts.iter().map(|x| subst_ty(args, x)).collect()),
    }
}

/// One more than the greatest type parameter a type names.
pub fn tvar_count(t: &ETy) -> usize {
    match t {
        ETy::Var(i) => i + 1,
        ETy::Con(_, ts) => ts.iter().map(tvar_count).max().unwrap_or(0),
    }
}

pub type Sub = Vec<(usize, ETy)>;

/// A type parameter is bound once, by the first type that reaches it.
pub fn unify_ty(d: &ETy, a: &ETy, acc: &mut Sub) {
    match d {
        ETy::Var(i) => {
            if !acc.iter().any(|(j, _)| j == i) {
                acc.push((*i, a.clone()));
            }
        }
        ETy::Con(_, ds) => {
            if let ETy::Con(_, as_) = a {
                for (d1, a1) in ds.iter().zip(as_) {
                    unify_ty(d1, a1, acc);
                }
            }
        }
    }
}

/// The type parameters a head's declared types take from its arguments' static types.
fn unify_all(t: &Tables, tys: &[Option<ETy>], decl: &[ETy], args: &[Tm]) -> Sub {
    let mut acc = Vec::new();
    for (d, a) in decl.iter().zip(args) {
        if let Some(at) = c_type(t, tys, a) {
            unify_ty(d, &at, &mut acc);
        }
    }
    acc
}

/// The parameter list 0..n-1 from the bindings, an unbound one left as itself.
pub fn params_from(acc: &Sub, n: usize) -> Vec<ETy> {
    (0..n).map(|i| acc.iter().find(|(j, _)| *j == i).map(|(_, t)| t.clone()).unwrap_or(ETy::Var(i))).collect()
}

/// Constructor c's field types under the scrutinee's type arguments, when
/// its inductive is the scrutinee's.
pub fn ctor_field_types(t: &Tables, st: &Option<ETy>, c: &str) -> Option<Vec<ETy>> {
    let Some(ETy::Con(ind, args)) = st else { return None };
    let Some(Decl::Ind { ctors, .. }) = t.find_decl(ind) else { return None };
    let (_, fts) = ctors.iter().find(|(n, _)| n == c)?;
    Some(fts.iter().map(|ft| subst_ty(args, ft)).collect())
}

/// A pattern's variables' types in capture order, from the scrutinee's type.
pub fn pat_types(t: &Tables, st: &Option<ETy>, p: &Pat) -> Vec<Option<ETy>> {
    match p {
        Pat::Var => vec![st.clone()],
        Pat::Lit(_) => vec![],
        Pat::Ctor(c, subs) => {
            let fts = ctor_field_types(t, st, c);
            let mut out = Vec::new();
            for (i, sp) in subs.iter().enumerate() {
                let ft = fts.as_ref().and_then(|f| f.get(i).cloned());
                out.extend(pat_types(t, &ft, sp));
            }
            out
        }
    }
}

/// A primitive's result type head (prog.shard prim_result).
fn prim_result(code: u32) -> ETy {
    match code {
        0 | 3 | 4 | 34 | 35 => con("Bool"),
        36..=38 => con("Decidable"),
        22..=33 => con("Nat"),
        _ => con("Int"),
    }
}

/// The static E type of a term, as far as the declarations determine it.
pub fn c_type(t: &Tables, tys: &[Option<ETy>], tm: &Tm) -> Option<ETy> {
    match tm {
        Tm::BVar(i) => tys.len().checked_sub(1 + *i).and_then(|k| tys[k].clone()),
        Tm::Lit(Lit::Nat(_)) => Some(con("Nat")),
        Tm::Lit(Lit::Int(_)) => Some(con("Int")),
        Tm::Ctor(c, args) => {
            let Some(EInfo::Ctor { ind, .. }) = t.einfo(c) else { return None };
            match t.ctor_fields(c) {
                Some((_, np, fts)) => Some(ETy::Con(ind.clone(), params_from(&unify_all(t, tys, fts, args), np))),
                None => Some(ETy::Con(ind.clone(), vec![])),
            }
        }
        Tm::Call(f, args) | Tm::Ext(f, args) => match (tm, t.find_decl(f)) {
            (Tm::Call(..), Some(Decl::Fn { params, ret, .. }))
            | (Tm::Call(..), Some(Decl::Sig { params, ret, .. }))
            | (Tm::Ext(..), Some(Decl::Extern { params, ret, .. })) => {
                Some(subst_ty(&params_from(&unify_all(t, tys, params, args), tvar_count(ret)), ret))
            }
            // a template's call: its result under the type arguments its arguments fix
            (Tm::Call(..), None) => match t.templates.get(f) {
                Some(tm) => fixed_type(&tm.rt, &tm_solve(t, &[], tys, &tm.ebs, args), tm.nt),
                None => None,
            },
            _ => None,
        },
        Tm::Prim(n, args) => match prim_find(n) {
            Some((code, _)) => {
                // + - * at two Nat operands is Nat, else the table's result type
                if matches!(code, 1 | 2 | 8)
                    && args.len() == 2
                    && is_named(&c_type(t, tys, &args[0]), "Nat")
                    && is_named(&c_type(t, tys, &args[1]), "Nat")
                {
                    Some(con("Nat"))
                } else {
                    Some(prim_result(code))
                }
            }
            // a row kept by name while the body is typed: a subtype's value is at its base
            None => {
                if n == "Subtype.val" {
                    match args.first().map(|x| c_type(t, tys, x)) {
                        Some(Some(ETy::Con(_, targs))) if targs.len() == 1 => Some(targs[0].clone()),
                        _ => None,
                    }
                } else {
                    realization_type(n)
                }
            }
        },
        Tm::Match(s, arms) => {
            // the first arm that is not a refuted row
            let (p, b) = arms.iter().find(|(_, b)| !matches!(b, Tm::Absurd))?;
            let mut tys1 = tys.to_vec();
            tys1.extend(pat_types(t, &c_type(t, tys, s), p));
            c_type(t, &tys1, b)
        }
        Tm::Let(rs, b) => {
            let mut tys1 = tys.to_vec();
            for r in rs {
                let ty = c_type(t, &tys1, r);
                tys1.push(ty);
            }
            c_type(t, &tys1, b)
        }
        Tm::If(_, b, _) => c_type(t, tys, b),
        Tm::Lam(ts, rt, _) => lam_type(ts, rt),
        Tm::Absurd => None,
    }
}

/// A term at a type the reading holds for it: the typed node with no binder (classify.shard
/// held_at). Its body is read at the type, its own type is the type, and `expand_rows` writes
/// it out as the term: no program holds one.
pub fn held_at(st: Option<ETy>, tm: Tm) -> Tm {
    match st {
        Some(ty) => Tm::Lam(Vec::new(), ty, Box::new(tm)),
        None => tm,
    }
}

/// The type of a typed node: with no binder, the type its term is held at; a lambda's, none.
fn lam_type(ts: &[ETy], rt: &ETy) -> Option<ETy> {
    if ts.is_empty() { Some(rt.clone()) } else { None }
}

/// A type that names no type parameter.
fn closed_type(ty: ETy) -> Option<ETy> {
    if tvar_count(&ty) > 0 { None } else { Some(ty) }
}

/// The type parameters a head's declared types take from the types its arguments state.
fn own_unify(t: &Tables, tys: &[Option<ETy>], decl: &[ETy], args: &[Tm]) -> Sub {
    let mut acc = Vec::new();
    for (d, a) in decl.iter().zip(args) {
        if let Some(at) = own_type(t, tys, a) {
            unify_ty(d, &at, &mut acc);
        }
    }
    acc
}

/// The type a term STATES (classify.shard own_type): what the declarations and the types its
/// variables state fix of it, with nothing taken from where it stands and nothing by default.
/// A numeral states none, nor a comparison, nor a call or a constructor one of whose type
/// arguments nothing in it states; a written operator its first operand's that states one, an
/// entry written by name its own, an `if` and a match their first branch's, a let its body's.
pub fn own_type(t: &Tables, tys: &[Option<ETy>], tm: &Tm) -> Option<ETy> {
    match tm {
        Tm::BVar(i) => tys.len().checked_sub(1 + *i).and_then(|k| tys[k].clone()),
        Tm::Lit(Lit::Nat(_)) | Tm::Lit(Lit::Int(_)) => None,
        Tm::Ctor(c, args) => {
            let Some(EInfo::Ctor { ind, .. }) = t.einfo(c) else { return None };
            match t.ctor_fields(c) {
                Some((_, np, fts)) => closed_type(ETy::Con(ind.clone(), params_from(&own_unify(t, tys, fts, args), np))),
                None => Some(ETy::Con(ind.clone(), vec![])),
            }
        }
        Tm::Call(f, args) | Tm::Ext(f, args) => match (tm, t.find_decl(f)) {
            (Tm::Call(..), Some(Decl::Fn { params, ret, .. }))
            | (Tm::Call(..), Some(Decl::Sig { params, ret, .. }))
            | (Tm::Ext(..), Some(Decl::Extern { params, ret, .. })) => {
                closed_type(subst_ty(&params_from(&own_unify(t, tys, params, args), tvar_count(ret)), ret))
            }
            (Tm::Call(..), None) => match t.templates.get(f) {
                Some(tm) => fixed_type(&tm.rt, &tm_stated(t, &[], tys, &tm.ebs, args), tm.nt),
                None => None,
            },
            _ => None,
        },
        Tm::Prim(n, args) => {
            if cmp_prim(n) {
                None
            } else if arith_op(n) || bit_op(n) {
                match args.as_slice() {
                    [a, b] => own_type(t, tys, a).or_else(|| if shift_op(n) { None } else { own_type(t, tys, b) }),
                    _ => None,
                }
            } else {
                match prim_find(n) {
                    Some((code, _)) => Some(prim_result(code)),
                    None => {
                        if n == "Subtype.val" {
                            match args.first().map(|x| own_type(t, tys, x)) {
                                Some(Some(ETy::Con(_, targs))) if targs.len() == 1 => Some(targs[0].clone()),
                                _ => None,
                            }
                        } else {
                            realization_type(n)
                        }
                    }
                }
            }
        }
        Tm::Match(s, arms) => {
            let (p, b) = arms.iter().find(|(_, b)| !matches!(b, Tm::Absurd))?;
            let mut tys1 = tys.to_vec();
            tys1.extend(pat_types(t, &own_type(t, tys, s), p));
            own_type(t, &tys1, b)
        }
        Tm::Let(rs, b) => {
            let mut tys1 = tys.to_vec();
            for r in rs {
                let ty = own_type(t, &tys1, r);
                tys1.push(ty);
            }
            own_type(t, &tys1, b)
        }
        Tm::If(_, b, _) => own_type(t, tys, b),
        Tm::Lam(ts, rt, _) => lam_type(ts, rt),
        Tm::Absurd => None,
    }
}

// -----------------------------------------------------------------------------
// A template's call (classify.shard settle_tm, tm_solve)
// -----------------------------------------------------------------------------

fn unify_tys(ds: &[ETy], as_: &[ETy], acc: &mut Sub) {
    for (d, a) in ds.iter().zip(as_) {
        unify_ty(d, a, acc);
    }
}

/// A binder's type under the type arguments fixed so far, where they fix all of it.
pub fn fixed_type(ty: &ETy, sub: &Sub, nt: usize) -> Option<ETy> {
    let t = subst_ty(&params_from(sub, nt), ty);
    if tvar_count(&t) > 0 { None } else { Some(t) }
}

/// The registry's constant as a function: its two operands' type, its result (prog.shard
/// registry_signature).
fn registry_signature(c: &str) -> Option<(Vec<ETy>, ETy)> {
    let p = super::read::realization_of(c)?;
    let comps: Vec<&str> = c.split('.').collect();
    let ty = con(if comps.len() == 2 { comps[0] } else { "Int" });
    let rt = if cmp_prim(p) { con("Decidable") } else { ty.clone() };
    Some((vec![ty.clone(), ty], rt))
}

/// A static argument's parameter types and result: a fn's or a sig fn's of the table, a
/// lambda this body lifted, a constant of the registry.
pub fn shape_signature(t: &Tables, ls: &[Decl], g: &str) -> Option<(Vec<ETy>, ETy)> {
    match t.find_decl(g) {
        Some(Decl::Fn { params, ret, .. }) | Some(Decl::Sig { params, ret, .. }) => return Some((params.clone(), ret.clone())),
        _ => {}
    }
    for d in ls {
        if let Decl::Fn { name, params, ret, .. } = d {
            if name == g {
                return Some((params.clone(), ret.clone()));
            }
        }
    }
    registry_signature(g)
}

/// An argument's place where the type parameters still open are fixed by how it reads: 0 a
/// variable (it states its type, and is read as it stands), 1 any other, 2 a numeral.
fn tm_arg_pass(a: &Tm) -> u8 {
    match a {
        Tm::BVar(_) => 0,
        Tm::Lit(Lit::Nat(_)) | Tm::Lit(Lit::Int(_)) => 2,
        _ => 1,
    }
}

/// A function argument against its static parameter: its parameter types past its captured
/// values and its result — a lambda's written binders and result, a named function's declared.
fn sig_bind(t: &Tables, ls: &[Decl], doms: &[ETy], res: &ETy, a: &Tm, sub: &mut Sub) {
    match a {
        Tm::Lam(ts, rt, _) => {
            unify_tys(doms, ts, sub);
            unify_ty(res, rt, sub);
        }
        Tm::Call(g, cs) => {
            if let Some((ps, grt)) = shape_signature(t, ls, g) {
                unify_tys(doms, ps.get(cs.len()..).unwrap_or(&[]), sub);
                unify_ty(res, &grt, sub);
            }
        }
        _ => {}
    }
}

/// One argument against its binder, as it reads: a data argument's static type (a numeral a
/// Nat); a function argument's signature.
fn tm_bind(t: &Tables, ls: &[Decl], tys: &[Option<ETy>], b: &EBind, a: &Tm, sub: &mut Sub) {
    match b {
        EBind::Data(ty) => {
            if let Some(at) = c_type(t, tys, a) {
                unify_ty(ty, &at, sub);
            }
        }
        EBind::Static(doms, res) => sig_bind(t, ls, doms, res, a, sub),
    }
}

/// The type parameters the arguments that state their type fix: a function argument by its
/// signature, a data argument by the type own_type reads off it.
pub fn tm_stated(t: &Tables, ls: &[Decl], tys: &[Option<ETy>], ebs: &[EBind], args: &[Tm]) -> Sub {
    let mut sub = Vec::new();
    for (b, a) in ebs.iter().zip(args) {
        match b {
            EBind::Data(ty) => {
                if let Some(at) = own_type(t, tys, a) {
                    unify_ty(ty, &at, &mut sub);
                }
            }
            EBind::Static(doms, res) => sig_bind(t, ls, doms, res, a, &mut sub),
        }
    }
    sub
}

fn tm_pass(t: &Tables, ls: &[Decl], tys: &[Option<ETy>], ebs: &[EBind], args: &[Tm], pass: u8, sub: &mut Sub) {
    for (b, a) in ebs.iter().zip(args) {
        if tm_arg_pass(a) == pass {
            tm_bind(t, ls, tys, b, a, sub);
        }
    }
}

/// The type arguments a template's call fixes: by what states its type first, then, where one
/// is still open, by the arguments that state none as they read, left to right, the bare
/// numerals last.
pub fn tm_solve(t: &Tables, ls: &[Decl], tys: &[Option<ETy>], ebs: &[EBind], args: &[Tm]) -> Sub {
    let mut sub = tm_stated(t, ls, tys, ebs, args);
    for pass in 1..3 {
        tm_pass(t, ls, tys, ebs, args, pass, &mut sub);
    }
    sub
}

/// The same with the type expected of the call, for a call held at one (classify.shard
/// tm_solve_at): what the arguments state, then that type against the template's result, then
/// the rest as they read — the type arguments `settle_tm` read the arguments at.
pub fn tm_solve_at(t: &Tables, ls: &[Decl], tys: &[Option<ETy>], ebs: &[EBind], rt: &ETy, e: &ETy, args: &[Tm]) -> Sub {
    let mut sub = tm_stated(t, ls, tys, ebs, args);
    unify_ty(rt, e, &mut sub);
    for pass in 1..3 {
        tm_pass(t, ls, tys, ebs, args, pass, &mut sub);
    }
    sub
}

/// The decisions of equality in sight of the body being read: a type, its procedure.
pub type Dv = [(ETy, Name)];

/// A template's call (classify.shard settle_tm). What states its type fixes the template's
/// type parameters, whatever its place among the arguments; then the type expected of the
/// call against the template's result. Every other argument is read at its binder's type so
/// fixed; where a type parameter is still open it is fixed by the first of them, left to
/// right, as it reads with nothing expected. A bare numeral is left as written. No order of
/// the elaborator's is followed.
fn settle_tm(t: &Tables, dv: &Dv, tys: &[Option<ETy>], exp: &Option<ETy>, ebs: &[EBind], rt: &ETy, nt: usize, args: Vec<Tm>) -> R<Vec<Tm>> {
    let mut sub = tm_stated(t, &[], tys, ebs, &args);
    if let Some(e) = exp {
        unify_ty(rt, e, &mut sub);
    }
    let mut out = Vec::new();
    for (i, a) in args.into_iter().enumerate() {
        match ebs.get(i) {
            None => out.push(settle_ops(t, dv, tys, &None, a)?),
            Some(b) => {
                if tm_arg_pass(&a) != 1 {
                    out.push(a);
                    continue;
                }
                let a1 = settle_tm_arg(t, dv, tys, b, nt, a, &sub)?;
                tm_bind(t, &[], tys, b, &a1, &mut sub);
                out.push(a1);
            }
        }
    }
    Ok(out)
}

/// The type expected of a template's call, where it can fix a type argument (classify.shard
/// call_expected): a closed type, the template's result over a type parameter. The call is
/// held at it, so that the instance is taken at the type arguments it was read at (take.rs
/// `take_held`).
fn call_expected(rt: &ETy, exp: &Option<ETy>) -> Option<ETy> {
    if tvar_count(rt) > 0 { exp.clone().and_then(closed_type) } else { None }
}

fn settle_tm_arg(t: &Tables, dv: &Dv, tys: &[Option<ETy>], b: &EBind, nt: usize, a: Tm, sub: &Sub) -> R<Tm> {
    match b {
        EBind::Data(ty) => settle_ops(t, dv, tys, &fixed_type(ty, sub, nt), a),
        EBind::Static(..) => match a {
            Tm::Lam(ts, rt, body) => {
                let mut tys1 = tys.to_vec();
                tys1.extend(ts.iter().cloned().map(Some));
                let body1 = settle_ops(t, dv, &tys1, &Some(rt.clone()), *body)?;
                Ok(Tm::Lam(ts, rt, Box::new(body1)))
            }
            Tm::Call(g, cs) => match shape_signature(t, &[], &g) {
                Some((ps, _)) => {
                    let n = cs.len().min(ps.len());
                    Ok(Tm::Call(g, settle_args(t, dv, tys, &ps[..n], cs)?))
                }
                None => settle_ops(t, dv, tys, &None, Tm::Call(g, cs)),
            },
            other => settle_ops(t, dv, tys, &None, other),
        },
    }
}

// -----------------------------------------------------------------------------
// The operators of a body, by their operands' types
// -----------------------------------------------------------------------------

fn arith_op(p: &str) -> bool {
    matches!(p, "+" | "-" | "*" | "/" | "mod")
}

/// The bit-level five, whose entry is their operands' type's too: Init's at
/// Nat, the bare one at Int and where no type is known.
fn bit_op(p: &str) -> bool {
    matches!(p, "band" | "bor" | "bxor") || shift_op(p)
}

fn shift_op(p: &str) -> bool {
    matches!(p, "bshl" | "bshr")
}

/// The type an operator's second operand is read at, the first's being `ty`:
/// a shift's count is a Nat.
fn second_type(p: &str, ty: &Option<ETy>) -> Option<ETy> {
    if shift_op(p) { Some(con("Nat")) } else { ty.clone() }
}

/// A numeral, or an operator over numerals: it has no type of its own.
pub fn lit_only(t: &Tm) -> bool {
    match t {
        Tm::Lit(Lit::Nat(_)) => true,
        Tm::Prim(p, args) if args.len() == 2 && arith_op(p) => lit_only(&args[0]) && lit_only(&args[1]),
        _ => false,
    }
}

fn arith_entry(p: &str, ty: &Option<ETy>) -> String {
    let e = if is_named(ty, "Nat") {
        match p {
            "-" => "Nat.sub",
            "/" => "Nat.div",
            "mod" => "Nat.mod",
            "band" => "Nat.land",
            "bor" => "Nat.lor",
            "bxor" => "Nat.xor",
            "bshl" => "Nat.shiftLeft",
            "bshr" => "Nat.shiftRight",
            _ => p,
        }
    } else if is_named(ty, "Int") {
        match p {
            "/" => "Int.ediv",
            "mod" => "Int.emod",
            _ => p,
        }
    } else {
        p
    };
    e.to_string()
}

/// The operand type an entry written by name states.
fn prim_ptypes(p: &str) -> Vec<ETy> {
    match prim_find(p) {
        Some((22..=38, _)) => vec![con("Nat"), con("Nat")],
        Some((18..=21, _)) => vec![con("Int"), con("Int")],
        _ => vec![],
    }
}

/// A head's parameter types under the type arguments its result type takes
/// from the type expected of the call.
fn ptypes_under(ps: &[ETy], rt: &ETy, exp: &Option<ETy>) -> Vec<ETy> {
    match exp {
        Some(e) => {
            let mut sub = Vec::new();
            unify_ty(rt, e, &mut sub);
            let n = ps.iter().chain(std::iter::once(rt)).map(tvar_count).max().unwrap_or(0);
            let args = params_from(&sub, n);
            ps.iter().map(|p| subst_ty(&args, p)).collect()
        }
        None => ps.to_vec(),
    }
}

fn head_ptypes(t: &Tables, f: &str, exp: &Option<ETy>) -> Vec<ETy> {
    match t.find_decl(f) {
        Some(Decl::Fn { params, ret, .. }) | Some(Decl::Sig { params, ret, .. }) | Some(Decl::Extern { params, ret, .. }) => {
            ptypes_under(params, ret, exp)
        }
        _ => vec![],
    }
}

fn ctor_ptypes(t: &Tables, c: &str, exp: &Option<ETy>) -> Vec<ETy> {
    match t.ctor_fields(c) {
        Some((ind, _, fts)) => match exp {
            Some(ETy::Con(ind2, targs)) if ind == ind2 => fts.iter().map(|ft| subst_ty(targs, ft)).collect(),
            _ => fts.clone(),
        },
        None => vec![],
    }
}

fn settle_args(t: &Tables, dv: &Dv, tys: &[Option<ETy>], pts: &[ETy], args: Vec<Tm>) -> R<Vec<Tm>> {
    args.into_iter().enumerate().map(|(i, a)| settle_ops(t, dv, tys, &pts.get(i).cloned(), a)).collect()
}

/// An operator's meaning is its operands' type: `-` at Nat is Nat.sub; `/`
/// and `mod` are Nat.div and Nat.mod there, Int.ediv and Int.emod at Int; a
/// comparison where Init's Bool is expected is the decision's value. A
/// numeral takes the type of the operand beside it, else the type expected
/// of the operation.
pub fn settle_ops(t: &Tables, dv: &Dv, tys: &[Option<ETy>], exp: &Option<ETy>, tm: Tm) -> R<Tm> {
    Ok(match tm {
        Tm::BVar(_) | Tm::Lit(_) | Tm::Absurd => tm,
        Tm::Ctor(c, args) => {
            let pts = ctor_ptypes(t, &c, exp);
            Tm::Ctor(c, settle_args(t, dv, tys, &pts, args)?)
        }
        Tm::Call(f, args) => match t.templates.get(&f) {
            Some(tm) if t.find_decl(&f).is_none() => {
                let args1 = settle_tm(t, dv, tys, exp, &tm.ebs, &tm.rt, tm.nt, args)?;
                held_at(call_expected(&tm.rt, exp), Tm::Call(f, args1))
            }
            _ => {
                let pts = head_ptypes(t, &f, exp);
                Tm::Call(f, settle_args(t, dv, tys, &pts, args)?)
            }
        },
        Tm::Lam(ts, rt, b) => {
            let mut tys1 = tys.to_vec();
            tys1.extend(ts.iter().cloned().map(Some));
            let b1 = settle_ops(t, dv, &tys1, &Some(rt.clone()), *b)?;
            Tm::Lam(ts, rt, Box::new(b1))
        }
        Tm::Ext(f, args) => {
            let pts = head_ptypes(t, &f, exp);
            Tm::Ext(f, settle_args(t, dv, tys, &pts, args)?)
        }
        Tm::Prim(p, args) => settle_prim(t, dv, tys, exp, p, args)?,
        Tm::Match(s, arms) => {
            let s1 = settle_ops(t, dv, tys, &None, *s)?;
            let st = c_type(t, tys, &s1);
            let mut out = Vec::new();
            for (p, b) in arms {
                let mut tys1 = tys.to_vec();
                tys1.extend(pat_types(t, &st, &p));
                let b1 = settle_ops(t, dv, &tys1, exp, b)?;
                out.push((p, b1));
            }
            Tm::Match(Box::new(s1), out)
        }
        Tm::Let(rs, b) => {
            let mut tys1 = tys.to_vec();
            let mut out = Vec::new();
            for v in rs {
                let v1 = settle_ops(t, dv, &tys1, &None, v)?;
                tys1.push(c_type(t, &tys1, &v1));
                out.push(v1);
            }
            Tm::Let(out, Box::new(settle_ops(t, dv, &tys1, exp, *b)?))
        }
        Tm::If(c, a, b) => Tm::If(
            Box::new(settle_ops(t, dv, tys, &test_expected(&c), *c)?),
            Box::new(settle_ops(t, dv, tys, exp, *a)?),
            Box::new(settle_ops(t, dv, tys, exp, *b)?),
        ),
    })
}

/// What is expected of an `if`'s test (classify.shard `test_expected`): nothing of a
/// comparison, which is the test itself; of an `if` that stands as the test, Init's Bool,
/// so that a comparison in a branch of it is the decision's value there.
fn test_expected(c: &Tm) -> Option<ETy> {
    match c {
        Tm::If(..) => Some(ETy::Con("Bool".into(), Vec::new())),
        _ => None,
    }
}

fn settle_prim(t: &Tables, dv: &Dv, tys: &[Option<ETy>], exp: &Option<ETy>, p: String, mut args: Vec<Tm>) -> R<Tm> {
    if args.len() == 2 && (arith_op(&p) || bit_op(&p) || cmp_prim(&p)) {
        let b = args.pop().unwrap();
        let a = args.pop().unwrap();
        // under an expected Nat or Int the operation is that type's and both operands are
        // read at it (a shift's count at Nat)
        if !cmp_prim(&p) && (is_named(exp, "Nat") || is_named(exp, "Int")) {
            let a2 = settle_ops(t, dv, tys, exp, a)?;
            return Ok(Tm::Prim(arith_entry(&p, exp), vec![a2, settle_ops(t, dv, tys, &second_type(&p, exp), b)?]));
        }
        // no numeric type expected: the operation is the first operand's type's — of the
        // second where the first is numerals alone — and the other operand is read at it
        let (ty, a2, b2) = if lit_only(&a) && !lit_only(&b) {
            let b1 = settle_ops(t, dv, tys, &None, b)?;
            let ty = c_type(t, tys, &b1);
            (ty.clone(), settle_ops(t, dv, tys, &ty, a)?, b1)
        } else {
            let a1 = settle_ops(t, dv, tys, &None, a)?;
            let ty = c_type(t, tys, &a1);
            (ty.clone(), a1, settle_ops(t, dv, tys, &second_type(&p, &ty), b)?)
        };
        if cmp_prim(&p) {
            let seen = (c_type(t, tys, &a2), c_type(t, tys, &b2));
            let cond = cmp_cond(t, dv, &p, &ty, seen, a2, b2)?;
            return Ok(if is_named(exp, "Bool") { Tm::If(Box::new(cond), Box::new(bool_true()), Box::new(bool_false())) } else { cond });
        }
        return Ok(Tm::Prim(arith_entry(&p, &ty), vec![a2, b2]));
    }
    let pts = prim_ptypes(&p);
    Ok(Tm::Prim(p, settle_args(t, dv, tys, &pts, args)?))
}

/// A comparison as the test an `if` reads: the primitive at Nat and Int;
/// `=` at Init's Bool the test over its operands;
/// at a type with one registered decision in sight (`Tables::eqs_in_sight`)
/// the call of that decision. `ty` is the type the operands were read at —
/// the first operand's, or the second's where the first is numerals alone —
/// and `seen` the static type of each as settled: a registered decision is
/// called only where neither operand is seen at another type (the reading
/// that elaborates unifies the two; this one would call the decision of the
/// first operand's type, and says so instead). At any other named type this
/// reader reads no `=`: a derivation that generates its decision it does
/// not read, and where no decision is in sight the loader refuses.
fn cmp_cond(t: &Tables, dv: &Dv, p: &str, ty: &Option<ETy>, seen: (Option<ETy>, Option<ETy>), a: Tm, b: Tm) -> R<Tm> {
    if p == "=" && is_named(ty, "Bool") {
        return Ok(bool_eq_cond(a, b));
    }
    if p == "=" && !is_named(ty, "Nat") && !is_named(ty, "Int") {
        if let Some(ty) = ty {
            let mut procs: Vec<&Name> = Vec::new();
            for (d, f) in dv {
                if d == ty && !procs.contains(&f) {
                    procs.push(f);
                }
            }
            match procs.as_slice() {
                [f] => {
                    for s in [&seen.0, &seen.1] {
                        if s.as_ref().is_some_and(|s| s != ty) {
                            return unread("decision_operands", format!("= read at {ty:?} with an operand at {s:?}: {f} is the decision of the first"));
                        }
                    }
                    return Ok(Tm::Call((*f).clone(), vec![a, b]));
                }
                [f, g, ..] => return unread("ambiguous_decision", format!("= at {ty:?}: {f} and {g}")),
                [] => {}
            }
        }
    }
    if let Some(ETy::Con(n, _)) = ty {
        if rep_row(n) || matches!(t.einfo(n), Some(EInfo::Ind { .. })) {
            return unread("derived_equality", format!("{p} at {n}: a derived decision's call"));
        }
        if p == "=" && n != "Nat" && n != "Int" {
            return unread("no_decision", format!("= at {n}: no decision of equality is in sight"));
        }
    }
    Ok(Tm::Prim(p.to_string(), vec![a, b]))
}

/// The rows kept by name while the body was typed, written out: `Int.ofNat
/// x` and a row's projection are their argument, a row with an expression is
/// the expression over its argument bound once.
pub fn expand_rows(tm: Tm) -> Tm {
    let all = |ts: Vec<Tm>| -> Vec<Tm> { ts.into_iter().map(expand_rows).collect() };
    match tm {
        Tm::BVar(_) | Tm::Lit(_) | Tm::Absurd => tm,
        Tm::Ctor(c, args) => Tm::Ctor(c, all(args)),
        Tm::Call(f, args) => Tm::Call(f, all(args)),
        Tm::Ext(f, args) => Tm::Ext(f, all(args)),
        Tm::Prim(p, mut args) if args.len() == 1 => {
            let a = expand_rows(args.pop().unwrap());
            match p.as_str() {
                "Int.ofNat" | "Fin.val" | "Subtype.val" => a,
                // |n|: (if (< n 0) (- 0 n) n)
                "Int.natAbs" => {
                    let zero = || Tm::Lit(Lit::Nat(0.into()));
                    Tm::Let(
                        vec![a],
                        Box::new(Tm::If(
                            Box::new(Tm::Prim("<".into(), vec![Tm::BVar(0), zero()])),
                            Box::new(Tm::Prim("-".into(), vec![zero(), Tm::BVar(0)])),
                            Box::new(Tm::BVar(0)),
                        )),
                    )
                }
                _ => Tm::Prim(p, vec![a]),
            }
        }
        Tm::Prim(p, args) => Tm::Prim(p, all(args)),
        Tm::Match(s, arms) => Tm::Match(Box::new(expand_rows(*s)), arms.into_iter().map(|(p, b)| (p, expand_rows(b))).collect()),
        Tm::Let(rs, b) => Tm::Let(all(rs), Box::new(expand_rows(*b))),
        Tm::If(c, a, b) => Tm::If(Box::new(expand_rows(*c)), Box::new(expand_rows(*a)), Box::new(expand_rows(*b))),
        // a typed node with no binder is written out as its term
        Tm::Lam(ts, _, b) if ts.is_empty() => expand_rows(*b),
        Tm::Lam(ts, rt, b) => Tm::Lam(ts, rt, Box::new(expand_rows(*b))),
    }
}
