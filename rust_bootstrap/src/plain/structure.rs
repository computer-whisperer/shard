//! A `structure` of the closure, read from its form in K's place.
//!
//! `(structure NAME BINDERS (FIELD TYPE)…)` declares in K an inductive of one constructor,
//! `NAME.mk` — the structure's parameters implicit in it, its fields as written — and a
//! projection function `NAME.FIELD` per field (`v3/meta/reader.shard` read_structure). The
//! loader's reading of programs asks K about each of the three. On the structure's first
//! citation by a program form it is an E type where it is eligible
//! (`v3/meta/erase.shard` ind_eligible): its parameters types or propositions, each field a
//! proposition — a proof, erased — or an E type. Its constructor is then read by its binders'
//! roles, a pattern of it by its fields', and a projection is the field's variable under a
//! match (`v3/meta/classify.shard` k_flags, ctor_data_flags, read_proj_fn).
//!
//! This reader has no K, and reads the same off the form. Whether a field is a proof is the
//! classifier's test of a written type (`read::prop_type`), under the variables a
//! quantification binds: a comparison's or a connective's spelling, a constant whose type
//! ends in Prop, a function type or a quantification into one.
//!
//! What the form does not settle is said, never guessed. A structure is an E type here only
//! where every parameter is `(x Type)` or `(x Prop)`, every field reads as a proof or at a
//! type a program holds, and no name of a field's type is one that two declarations answer
//! — K read the form where it stands, before the declarations below it. It is a package —
//! passed to a template, no value of a program, a fn with a binder at it no program of its
//! own — only where every field is a proof, data, a function over types a program holds or
//! a package, with one function at least (`erase.shard` package_fields). Any other has no
//! reading: its first citation by a program form is recorded as unread, and so is each fn
//! with a binder or a result at it, which is left out.

use std::collections::HashMap;
use std::rc::Rc;

use super::sexpr::Value;

use super::facts::{self, Fact, Flag, Proj, Role};
use super::read::{self, Bd, Cx, Rd};
use super::{
    Decl, EInfo, ETy, Name, Native, NativeKind, Res, Scope, Tables, Unread, append, builtin_type, ety_names, head_sym, rep_row, strip_at,
};

/// A structure as its form declares it: the module, the scope its form stands in, its binders
/// and its fields as written; what it is to a program, once read; whether a program form has
/// cited it.
#[derive(Clone, Debug)]
pub struct Struct {
    pub module: Name,
    sc: Rc<Scope>,
    binders: Vec<Value>,
    fields: Vec<Value>,
    view: Option<View>,
    cited: bool,
}

#[derive(Clone, Debug)]
pub enum View {
    /// An E type. Its parameters in order, true for a type and false for a proposition; its
    /// fields in order, each with whether a constructor's call writes it and, where it is
    /// runtime data, its E type over the type parameters (None for a proof).
    E { params: Vec<bool>, fields: Vec<(bool, Option<ETy>)> },
    /// No E type. `before`: the types of the data fields that stand before the first field
    /// that is neither a proof nor data, which the loader registers on its way to that field.
    /// `why`: None for a package, else why the structure has no reading.
    NotE { before: Vec<ETy>, why: Option<Unread> },
}

/// `(x TYPE)` or `(x TYPE MARKER)`: the name, the type, whether a call writes the binder
/// (`v3/meta/elab.shard` binder_info).
fn binder(b: &Value) -> Option<(&str, &Value, bool)> {
    match read::list_of(b).as_slice() {
        [x, ty] => Some((x.as_symbol()?, *ty, true)),
        [x, ty, m] if matches!(m.as_symbol(), Some("implicit" | "strict" | "inst")) => Some((x.as_symbol()?, *ty, false)),
        _ => None,
    }
}

/// Does a written type end in `Prop`: `Prop` itself, a function type or a quantification
/// into it? A constant of that type is a proposition or a predicate.
pub fn ends_in_prop(v: &Value) -> bool {
    if let Some(x) = v.as_symbol() {
        return x == "Prop";
    }
    match head_sym(v) {
        Some("->" | "forall") => read::list_of(v).last().is_some_and(|l| ends_in_prop(l)),
        _ => false,
    }
}

/// `(structure NAME BINDERS (FIELD TYPE)…)`: the constants K holds of it, by name — the
/// structure, its constructor, a projection function per field — and its form, kept for the
/// first program form that cites it.
pub fn declare(t: &mut Tables, sc: &Rc<Scope>, items: &[&Value]) {
    let Some(n) = items.get(1).and_then(|v| super::declared_name(v)) else { return };
    let id = sc.qualify(n);
    let binders: Vec<Value> = items.get(2).map(|b| read::list_of(b)).unwrap_or_default().into_iter().cloned().collect();
    let fields: Vec<Value> = items.iter().skip(3).map(|f| (*f).clone()).collect();
    let native = |kind, prop| Native { module: sc.tag.clone(), kind, prop, form: None };
    t.add_native(id.clone(), native(NativeKind::Structure, false));
    let c = append(&id, "mk");
    t.add_native(c.clone(), native(NativeKind::Ctor, false));
    t.ctor_of.insert(c, id.clone());
    for (i, f) in fields.iter().enumerate() {
        let Some((x, ty, _)) = binder(f) else { continue };
        let p = append(&id, x);
        t.add_native(p.clone(), native(NativeKind::Proj, ends_in_prop(ty)));
        // λ {params} self. self.i: a call writes the subject alone
        let mut lams = vec![false; binders.len()];
        lams.push(true);
        t.projs.insert(p, Proj { structure: id.clone(), index: i, lams });
    }
    t.structs.insert(id, Struct { module: sc.tag.clone(), sc: sc.clone(), binders, fields, view: None, cited: false });
}

/// A structure's parameters as a type's citation writes them: explicit unless marked, a type
/// argument kept where the parameter is a type and dropped where it is a proposition. None
/// where a parameter is neither: every argument is then read as a type
/// (`v3/meta/classify.shard` type_flags).
pub fn type_flags(t: &Tables, id: &str) -> Option<Vec<Flag>> {
    let s = t.structs.get(id)?;
    let mut out = Vec::new();
    for b in &s.binders {
        let (_, ty, explicit) = binder(b)?;
        let role = if read::is_type_sym(ty) {
            Role::Keep
        } else if ty.as_symbol() == Some("Prop") {
            Role::Drop
        } else {
            return None;
        };
        out.push(Flag { explicit, role });
    }
    Some(out)
}

/// A type at a binder or a result of a fn: None where it is data — no structure of the
/// closure, or one that is an E type —, Some(None) where it is a package, Some(why) where
/// the structure has no reading.
pub fn not_data(t: &Tables, id: &str) -> Option<Option<Unread>> {
    if !t.structs.contains_key(id) {
        return None;
    }
    match view_in(t, id, &mut Vec::new(), &mut HashMap::new()) {
        View::E { .. } => None,
        View::NotE { why, .. } => Some(why),
    }
}

/// The view of a structure: the one kept, the one read in this walk, or read now. `pending`
/// holds the structures under examination — a field at one of them counts as an E type while
/// its own reading runs — and `memo` what this walk has read.
fn view_in(t: &Tables, id: &str, pending: &mut Vec<Name>, memo: &mut HashMap<Name, View>) -> View {
    if let Some(v) = t.structs.get(id).and_then(|s| s.view.as_ref()).or_else(|| memo.get(id)) {
        return v.clone();
    }
    pending.push(id.to_string());
    let v = read_view(t, id, pending, memo);
    pending.pop();
    memo.insert(id.to_string(), v.clone());
    v
}

fn is_bound(bound: &[Bd], n: &str) -> bool {
    bound.iter().any(|b| match b {
        Bd::Var(m, _) | Bd::Ghost(m, _) | Bd::Type(m, _) | Bd::Shape(m, ..) => m == n,
    })
}

/// A name of a written type that two declarations answer, where it is no parameter and no
/// earlier field. K read the form where it stands, with the declarations above it; this
/// reader holds the whole file's, and cannot tell which of the two K took.
fn two_answer(cx: &Cx, bound: &[Bd], v: &Value) -> Option<(Name, Name)> {
    if let Some(x) = v.as_symbol() {
        let n = strip_at(x);
        if is_bound(bound, n) {
            return None;
        }
        return match cx.t.k_resolve(cx.sc, n, false) {
            Res::Ambiguous(a, b) => Some((a, b)),
            _ => None,
        };
    }
    read::list_of(v).into_iter().find_map(|i| two_answer(cx, bound, i))
}

/// Is a field's written type a proposition? The classifier's test (`read::prop_type`), with
/// the variables a quantification binds bound for its body: `(forall ((p Prop)) (-> p p))`.
fn is_proof(cx: &Cx, bound: &[Bd], ty: &Value) -> bool {
    match head_sym(ty) {
        Some("forall") => {
            let items = read::list_of(ty);
            let [_, bs, body] = items.as_slice() else { return false };
            let mut inner = bound.to_vec();
            for b in read::list_of(bs) {
                let Some((x, bty, _)) = binder(b) else { return false };
                inner.push(Bd::Ghost(x.to_string(), ends_in_prop(bty)));
            }
            is_proof(cx, &inner, body)
        }
        Some("->") => read::list_of(ty).last().is_some_and(|l| is_proof(cx, bound, l)),
        _ => read::prop_type(cx, &Rd { bound: bound.to_vec(), own: None }, ty),
    }
}

/// `(-> D… R)` with a domain, each part at a type a program holds: a package's function.
fn is_static(cx: &Cx, tps: &[String], ty: &Value, pending: &mut Vec<Name>, memo: &mut HashMap<Name, View>) -> bool {
    if head_sym(ty) != Some("->") {
        return false;
    }
    let items = read::list_of(ty);
    items.len() >= 3 && items[1..].iter().all(|p| matches!(read::read_ety(cx, tps, p), Ok(et) if e_type(cx.t, &et, pending, memo)))
}

/// The view read off the form.
fn read_view(t: &Tables, id: &str, pending: &mut Vec<Name>, memo: &mut HashMap<Name, View>) -> View {
    let no = |reason: &'static str, about: String| Unread(reason, format!("{id}: {about}"));
    let Some(s) = t.structs.get(id) else {
        return View::NotE { before: Vec::new(), why: Some(no("unknown_type", "no structure of this closure".into())) };
    };
    let cx = Cx { t, sc: &s.sc };
    let mut bound: Vec<Bd> = Vec::new();
    let mut tps: Vec<String> = Vec::new();
    let mut params = Vec::new();
    let mut before: Vec<ETy> = Vec::new();
    for b in &s.binders {
        let parsed = binder(b);
        let why = match parsed {
            None => Some(no("bad_binder", "a parameter is (x TYPE)".into())),
            Some((x, ty, _)) if read::is_type_sym(ty) => {
                tps.push(x.to_string());
                bound.push(Bd::Ghost(x.to_string(), false));
                params.push(true);
                None
            }
            Some((x, ty, _)) if ty.as_symbol() == Some("Prop") => {
                bound.push(Bd::Ghost(x.to_string(), true));
                params.push(false);
                None
            }
            Some((x, _, _)) => Some(no("structure_parameter", format!("the parameter {x} is neither (x Type) nor (x Prop): no reading as a program's type"))),
        };
        if why.is_some() {
            return View::NotE { before, why };
        }
    }
    let mut fields = Vec::new();
    // the functions among the fields, and the first field with no reading
    let mut statics = 0;
    let mut why: Option<Unread> = None;
    for f in &s.fields {
        let Some((x, ty, explicit)) = binder(f) else {
            return View::NotE { before, why: Some(no("bad_field", "a field is (FIELD TYPE)".into())) };
        };
        // the walk that registers the fields' types ends at the first field that is neither
        // a proof nor data (erase.shard ctor_fields)
        let walking = statics == 0 && why.is_none();
        let mut refuse = |u: Unread| {
            why.get_or_insert(u);
        };
        if let Some((a, b)) = two_answer(&cx, &bound, ty) {
            refuse(no("ambiguous_type", format!("the field {x} names what both {a} and {b} answer: the form does not say which K read")));
            bound.push(Bd::Var(x.to_string(), None));
        } else if read::is_type_sym(ty) || ends_in_prop(ty) {
            refuse(no("structure_field", format!("the field {x} is a type or a predicate: no value of a program")));
            bound.push(Bd::Ghost(x.to_string(), ends_in_prop(ty)));
        } else if is_proof(&cx, &bound, ty) {
            fields.push((explicit, None));
            bound.push(Bd::Ghost(x.to_string(), false));
        } else if is_static(&cx, &tps, ty, pending, memo) {
            statics += 1;
            bound.push(Bd::Ghost(x.to_string(), false));
        } else if matches!(head_sym(ty), Some("->" | "forall")) {
            refuse(no("structure_field", format!("the field {x} is at {ty}, which this reader reads neither as a proof nor as a package's function")));
            bound.push(Bd::Ghost(x.to_string(), false));
        } else {
            match read::read_ety(&cx, &tps, ty) {
                Ok(et) if e_type(t, &et, pending, memo) => {
                    if walking {
                        before.push(et.clone());
                    }
                    bound.push(Bd::Var(x.to_string(), Some(et.clone())));
                    fields.push((explicit, Some(et)));
                }
                // a package in a field makes a package (erase.shard package_fields)
                Ok(et) if at_package(t, &et, pending, memo) => {
                    statics += 1;
                    bound.push(Bd::Ghost(x.to_string(), false));
                }
                Ok(_) => {
                    refuse(no("structure_field", format!("the field {x} is at {ty}, which this reader reads as no type of a program")));
                    bound.push(Bd::Var(x.to_string(), None));
                }
                Err(Unread(reason, about)) => {
                    refuse(no(reason, format!("the field {x}: {about}")));
                    bound.push(Bd::Var(x.to_string(), None));
                }
            }
        }
    }
    if statics == 0 && why.is_none() {
        View::E { params, fields }
    } else {
        View::NotE { before, why }
    }
}

/// Is the type one a program holds (`v3/meta/erase.shard` l_to_etype)? A type parameter;
/// `Nat`, `Int`; a row of the registry; an E type of the table — a `type`, a view's `sig
/// type`, an inductive of Init, a structure registered —; an inductive of Init that is an E
/// type and is not registered yet; a structure that is one.
fn e_type(t: &Tables, et: &ETy, pending: &mut Vec<Name>, memo: &mut HashMap<Name, View>) -> bool {
    let ETy::Con(n, args) = et else { return true };
    if !args.iter().all(|a| e_type(t, a, pending, memo)) {
        return false;
    }
    if builtin_type(n) || rep_row(n) || pending.contains(n) {
        return true;
    }
    if matches!(t.einfo(n), Some(EInfo::Ind { .. } | EInfo::SigType(_))) {
        return true;
    }
    if matches!(t.facts.get(n), Some(Fact::Ind { view: facts::View::E(..) | facts::View::Row | facts::View::Int, .. })) {
        return true;
    }
    t.structs.contains_key(n) && matches!(view_in(t, n, pending, memo), View::E { .. })
}

/// Is the type a structure that is a package?
fn at_package(t: &Tables, et: &ETy, pending: &mut Vec<Name>, memo: &mut HashMap<Name, View>) -> bool {
    let ETy::Con(n, _) = et else { return false };
    !pending.contains(n) && t.structs.contains_key(n) && matches!(view_in(t, n, pending, memo), View::NotE { why: None, .. })
}

/// A program form cites the structure, by its name or by its constructor's. The first time:
/// where it is an E type it is registered, under the module that declared it — the type with
/// its constructor's runtime fields, the constructor with its binders' flags and its fields'
/// — and with it the types its fields are at (`v3/meta/erase.shard` ind_eligible,
/// register_ind); where it is none, the types of the data fields the loader's walk passed
/// are, and a structure with no reading is recorded as unread. A name a view's `sig`
/// already stands under is no E type of K's (ind_eligible): a citation leaves it the
/// parameter it is (`implement` is where a structure takes a `sig type`'s place).
pub fn register(t: &mut Tables, id: &str) {
    if t.einfo(id).is_some() {
        return;
    }
    enter(t, id)
}

/// A structure of an implementation declared under the name of its view's `sig type` takes
/// the parameter's place AT ITS FORM, as a `type` does by its own — cited or not, and by no
/// citation from elsewhere — where it is a type a program holds (`v3/meta/loader.shard`
/// impl_decl, impl_struct_enter; one that is none the loader refuses, `impl_type`).
pub fn implement(t: &mut Tables, id: &str) {
    if matches!(t.einfo(id), Some(EInfo::SigType(_))) {
        enter(t, id)
    }
}

fn enter(t: &mut Tables, id: &str) {
    let Some(module) = t.structs.get(id).filter(|s| !s.cited).map(|s| s.module.clone()) else { return };
    let mut memo = HashMap::new();
    let v = view_in(t, id, &mut Vec::new(), &mut memo);
    for (n, w) in memo {
        if let Some(s) = t.structs.get_mut(&n) {
            s.view.get_or_insert(w);
        }
    }
    if let Some(s) = t.structs.get_mut(id) {
        s.cited = true;
    }
    let held = match v {
        View::E { params, fields } => {
            let c = append(id, "mk");
            let fts: Vec<ETy> = fields.iter().filter_map(|(_, ft)| ft.clone()).collect();
            let ntp = params.iter().filter(|p| **p).count();
            t.register(id, &module, EInfo::Ind { nparams: ntp, ctors: vec![c.clone()] });
            t.register(&c, &module, EInfo::Ctor { ind: id.to_string(), ord: 0, nfields: fts.len() });
            let mut flags = vec![Flag { explicit: false, role: Role::Drop }; params.len()];
            flags.extend(fields.iter().map(|(explicit, ft)| Flag { explicit: *explicit, role: if ft.is_some() { Role::Keep } else { Role::Proof } }));
            t.flags.insert(c.clone(), flags);
            t.ctor_rt.insert(c.clone(), fields.iter().map(|(_, ft)| ft.is_some()).collect());
            t.add_decl(Decl::Ind { name: id.to_string(), nparams: ntp, ctors: vec![(c, fts.clone())] });
            fts
        }
        View::NotE { before, why } => {
            if let Some(u) = why {
                t.unread.push((id.to_string(), u));
            }
            before
        }
    };
    let mut cited = Vec::new();
    held.iter().for_each(|ft| ety_names(ft, &mut cited));
    for n in cited {
        t.register_init(&n);
        register(t, &n);
    }
}
