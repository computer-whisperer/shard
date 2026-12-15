/* rt.h — the C runtime under the generated C (cgen.shard writes the text
 * that includes it).
 *
 * A program is several translation units — main.c and the parts — and each
 * includes this header through the generated prog.h, which #defines the role
 * tags (RT_TAG_True, RT_TAG_False, RT_TAG_Nil, RT_TAG_Cons, RT_TAG_None,
 * RT_TAG_Some, RT_TAG_Pair, RT_TAG_World) BEFORE the include. A constructor's
 * tag is odd where it is the second constructor of its type and even
 * otherwise, these eight included: `if` reads that bit (rt_truthy).
 *
 * The header has two halves. The first is every unit's: the representation,
 * the operations small enough to be inline, and the declarations of the
 * rest. The second, under RT_MAIN — which main.c alone #defines —, is the
 * runtime itself, once in a program: its state, the allocator and the
 * collector, the bignum arithmetic, the externs.
 *
 * Representation: value_t is one machine word.
 *   odd  = small int, (i << 1) | 1, i in i63.
 *   even = pointer to cell { tag, arity, fields... }.
 * Ints outside i63 are BIGNUM cells (tag RT_TAG_BIG_, see the bignum
 * section) — arithmetic is exact like the interpreted engines, up to the
 * explicit guards (a negative shift count, RT_BIG_MAXLIMB), which trap: loud,
 * never wrong.
 *
 * Allocator: bump pointer over a big MAP_NORESERVE region, backed by a
 * CONSERVATIVE mark-sweep collector (rt_gc). GC runs only inside rt_alloc,
 * which is a function call, so the C ABI guarantees every value_t live
 * across it is on the C stack or in a callee-saved register — the registers
 * spilled into rt_gc's frame, then a word scan of [sp..stack_base] captures
 * all roots but two kinds, which are roots by name: the runtime's own five
 * cells, and the slots of the functions the generated text computes once
 * (rt_once_bind) — the one place it keeps a value outside its functions.
 * Marking is sound against false roots because a per-16B-slot START BITMAP
 * (set on every fresh bump allocation) validates that a candidate points at
 * a real cell head before any deref or mark, and a cell on a free list
 * carries a tag of its own (RT_TAG_FREE_), so a stale word that names one
 * marks nothing.
 * Reclaimed cells go to size-segregated free lists (non-moving —
 * conservative roots can't be relocated).
 *
 * The marks are a second bitmap, and a sweep leaves them set: a cell that
 * outlived a collection is not read by the next, which marks from the roots
 * through the cells made since and stops at a marked one. A FULL collection
 * clears the marks first and reads every reachable cell; it is the one that
 * frees what died among the marked. This rests on ONE RULE of whoever fills
 * a cell — the generated text and this file: every field of a cell is stored
 * before the next rt_alloc, and no field is stored a second time. A cell is
 * then whole at every collection, and a marked cell names marked cells only:
 * the collection that marked it read its fields and marked what they name.
 * (A cell filled after a collection had marked it would name a cell the
 * next collection frees.) cgen.shard keeps the rule in cg_ctor: an operand
 * whose C allocates is bound before the cell is made.
 *
 * Nothing here is proven: a binary that differs from the other engines is
 * wrong or they are (LAW.md rule 21), and the ties (test/native_tie_test.sh,
 * test/suite_tie.sh) compare it with the Rust bootstrap byte for byte.
 */
#ifndef RT_H
#define RT_H
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef intptr_t value_t;

#define RT_TAG_BIG_ 0x7ffffffeu  /* a bignum cell (the bignum section): above every constructor's tag */

__attribute__((noreturn)) void rt_trap(const char *msg);

/* ---- ints -------------------------------------------------------------- */
#define RT_INT_MAX ((int64_t)0x3fffffffffffffffLL)
#define RT_INT_MIN ((int64_t)-0x4000000000000000LL)

static inline int rt_is_int(value_t v) { return v & 1; }
static inline int64_t rt_untag(value_t v) { return (int64_t)v >> 1; }
/* i outside i63 promotes to a bignum cell (see the bignum section below) —
   the arithmetic prims are exact like the interpreted engines. */
value_t rt_big_from_i64(int64_t i);
static inline value_t rt_mk_small(int64_t i) {  /* caller guarantees i63 */
  return (value_t)((uint64_t)i << 1 | 1);
}
static inline value_t rt_tag_int(int64_t i) {
  if (i > RT_INT_MAX || i < RT_INT_MIN) return rt_big_from_i64(i);
  return (value_t)((uint64_t)i << 1 | 1);
}

/* ---- cells -------------------------------------------------------------- */
typedef struct { uint32_t tag; uint32_t arity; value_t fields[]; } rt_cell;
static inline rt_cell *rt_cellof(value_t v) { return (rt_cell *)v; }
static inline uint32_t rt_tag(value_t v) {
  return rt_is_int(v) ? 0xfffffffeu : rt_cellof(v)->tag;
}
static inline value_t rt_field(value_t v, uint32_t i) {
  return rt_cellof(v)->fields[i];
}
/* the most fields a cell has: the largest arity whose size has a class of
   the allocator's (the second half asserts it). The generator refuses a
   constructor of more fields and a bignum stops below it (RT_BIG_MAXLIMB), so
   rt_alloc never indexes past the free lists. */
#define RT_MAX_ARITY 125
/* a cell of the tag and the arity, its fields the caller's to set: every one
   of them before the next call of this, and once (the collector's rule,
   above). A collection runs nowhere but inside this call (the second half). */
value_t rt_alloc(uint32_t tag, uint32_t arity);
/* the nullary cells the runtime keeps, made in rt_init from the generated
   tag macros */
extern value_t rt_true_, rt_false_, rt_nil_, rt_none_, rt_unit_world;

/* an `if` takes its first branch on the second constructor of the condition's
   type, whatever the type: the generator gives that constructor an odd tag
   and every other one an even tag (the evaluator's rule, ev.shard). A number
   is no condition: stuck on the interpreted engines. */
static inline int rt_truthy(value_t v) {
  uint32_t t = rt_tag(v);
  if (t >= RT_TAG_BIG_) rt_trap("if on a value that is no constructor (stuck on the interpreted engines)");
  return t & 1;
}
static inline value_t rt_bool(int b) { return b ? rt_true_ : rt_false_; }

static inline value_t rt_cons(value_t h, value_t t) {
  value_t c = rt_alloc(RT_TAG_Cons, 2);
  rt_cellof(c)->fields[0] = h; rt_cellof(c)->fields[1] = t;
  return c;
}

/* ---- bignum: out-of-i63 ints as heap cells ------------------------------- */
/* Cell layout: tag RT_TAG_BIG_ (runtime-reserved), field 0 = sign
 * (tagged -1/+1), fields 1..arity-1 = 32-bit magnitude limbs little-endian,
 * each stored as a TAGGED SMALL INT so the conservative GC needs no changes.
 * CANONICAL: top limb nonzero, magnitude outside i63 (in-range values demote
 * to small ints in rt_big_make) — so tagged-word equality stays valid for
 * smalls and small-vs-big is never equal. Slow paths only: every prim keeps
 * its small-int fast path and falls through on overflow or a big operand.
 * The operations are the other engines' (prim.rs on num-bigint, ev.shard):
 * truncating `/`+`tmod`, euclidean `mod`+`ediv`, two's-complement bitwise,
 * floor shifts by any count that is a natural number. Division
 * is bit-serial (simple over fast) past 128 bits; a dividend within 128 bits
 * over a divisor within 64 takes the machine's division (rt_idiv2): a
 * structural hash written whole (name.shard `mix_whole`) is a multiply and a
 * `mod` by 2^61 - 1, a division of that size, and slow on the bit-serial
 * path. */
#define RT_BIG_MAXLIMB 120  /* ~2^3840; stays inside the GC size classes */
_Static_assert(RT_BIG_MAXLIMB + 1 <= RT_MAX_ARITY, "a bignum cell is inside the size classes");

static inline int rt_big_sign(value_t v) { return (int)rt_untag(rt_field(v, 0)); }
static inline uint32_t rt_big_n(value_t v) { return rt_cellof(v)->arity - 1; }
static inline uint32_t rt_big_limb(value_t v, uint32_t i) {
  return (uint32_t)rt_untag(rt_field(v, i + 1));
}

/* the slow paths: an operand is a bignum, or the small result overflowed */
value_t rt_iadd2(value_t a, value_t b, int negb);   /* a + b, or a - b when negb */
value_t rt_imul2(value_t a, value_t b);
value_t rt_idiv2(int op, value_t a, value_t b);     /* op: 0 `/`, 1 tmod, 2 mod, 3 ediv */
int rt_icmp2(value_t a, value_t b);                 /* three-way compare */
value_t rt_ibit2(int op, value_t a, value_t b);     /* op: 0 & 1 | 2 ^ */
value_t rt_ishl2(value_t a, uint32_t k);
value_t rt_ishr2(value_t a, uint32_t k);
value_t rt_big_dec(const char *s);                  /* a decimal literal outside i63 */

/* ---- prims (specs = ev.shard prim_apply / the bootstrap's prim.rs) -------- */
/* Every prim: small-int fast path first (both operands tagged odd), big
 * slow path on overflow or a big operand. rt_tag_int itself promotes
 * int64-but-not-i63 results, so fast paths only pre-check int64 overflow. */
static inline value_t rt_add(value_t a, value_t b) {
  if (a & b & 1) {
    int64_t r;
    if (!__builtin_add_overflow(rt_untag(a), rt_untag(b), &r))
      return rt_tag_int(r);
  }
  return rt_iadd2(a, b, 0);
}
static inline value_t rt_sub(value_t a, value_t b) {
  if (a & b & 1) {
    int64_t r;
    if (!__builtin_sub_overflow(rt_untag(a), rt_untag(b), &r))
      return rt_tag_int(r);
  }
  return rt_iadd2(a, b, 1);
}
static inline value_t rt_mul(value_t a, value_t b) {
  if (a & b & 1) {
    int64_t r;
    if (!__builtin_mul_overflow(rt_untag(a), rt_untag(b), &r))
      return rt_tag_int(r);
  }
  return rt_imul2(a, b);
}
/* `/` truncates toward zero; `mod` is the EUCLIDEAN remainder (always >= 0);
 * `tmod` is the truncating remainder; `ediv` the Euclidean division.
 * Small/small never overflows int64 (operands are i63), so the fast paths
 * are exact as-is. */
static inline value_t rt_div(value_t a, value_t b) {
  if (a & b & 1) {
    int64_t d = rt_untag(b);
    if (d == 0) rt_trap("div by zero (stuck on the interpreted engines)");
    return rt_tag_int(rt_untag(a) / d);  /* RT_INT_MIN / -1 = 2^62 promotes */
  }
  return rt_idiv2(0, a, b);
}
static inline value_t rt_mod(value_t a, value_t b) {
  if (a & b & 1) {
    int64_t n = rt_untag(a), d = rt_untag(b);
    if (d == 0) rt_trap("mod by zero (stuck on the interpreted engines)");
    int64_t r = n % d;
    if (r < 0) r += (d < 0 ? -d : d);
    return rt_mk_small(r);
  }
  return rt_idiv2(2, a, b);
}
static inline value_t rt_tmod(value_t a, value_t b) {
  if (a & b & 1) {
    int64_t d = rt_untag(b);
    if (d == 0) rt_trap("tmod by zero");
    return rt_mk_small(rt_untag(a) % d);
  }
  return rt_idiv2(1, a, b);
}
static inline value_t rt_ediv(value_t a, value_t b) {
  if (a & b & 1) {
    int64_t n = rt_untag(a), d = rt_untag(b);
    if (d == 0) rt_trap("ediv by zero");
    int64_t q = n / d, r = n % d;
    if (r < 0) q -= (d > 0 ? 1 : -1);
    return rt_tag_int(q);  /* RT_INT_MIN / -1 = 2^62 promotes */
  }
  return rt_idiv2(3, a, b);
}
static inline value_t rt_lt(value_t a, value_t b) {
  if (a & b & 1) return rt_bool(rt_untag(a) < rt_untag(b));
  return rt_bool(rt_icmp2(a, b) < 0);
}
static inline value_t rt_le(value_t a, value_t b) {
  if (a & b & 1) return rt_bool(rt_untag(a) <= rt_untag(b));
  return rt_bool(rt_icmp2(a, b) <= 0);
}
static inline value_t rt_int_eq(value_t a, value_t b) {
  if (a & b & 1) return rt_bool(a == b);  /* canonical tagged words */
  return rt_bool(rt_icmp2(a, b) == 0);
}
/* small & | ^ stay in i63 (two's complement is closed under them) */
static inline value_t rt_band(value_t a, value_t b) {
  if (a & b & 1) return rt_mk_small(rt_untag(a) & rt_untag(b));
  return rt_ibit2(0, a, b);
}
static inline value_t rt_bor(value_t a, value_t b) {
  if (a & b & 1) return rt_mk_small(rt_untag(a) | rt_untag(b));
  return rt_ibit2(1, a, b);
}
static inline value_t rt_bxor(value_t a, value_t b) {
  if (a & b & 1) return rt_mk_small(rt_untag(a) ^ rt_untag(b));
  return rt_ibit2(2, a, b);
}
static inline int rt_is_neg(value_t v) {
  return (v & 1) ? rt_untag(v) < 0 : rt_big_sign(v) < 0;
}
/* bshl and bshr by any count that is a natural number: the engine's side of
 * Init's Int.shiftLeft m n = m * 2^n and Int.shiftRight m n = floor(m / 2^n)
 * (prog.shard realization_of). A negative count is stuck on the interpreted
 * engines. A left shift whose result reaches 2^3840 ends as every integer of
 * that size does, and a count past 3840 on a nonzero m is always one; a right
 * shift by such a count leaves the sign. */
static inline value_t rt_bshl(value_t a, value_t b) {
  if (rt_is_neg(b)) rt_trap("bshl shift out of range (stuck on engines)");
  if (a == rt_mk_small(0)) return a;         /* zero whatever the count */
  if (!(b & 1) || rt_untag(b) > 32 * RT_BIG_MAXLIMB) rt_trap("bignum too large (exceeds 2^3840)");
  int64_t s = rt_untag(b);
  if ((a & 1) && s < 63) {
    int64_t r = rt_untag(a);
    if (s < 2 || (r <= (RT_INT_MAX >> s) && r >= (RT_INT_MIN >> s)))
      /* shift via unsigned: defined for negative r, same bits */
      return rt_tag_int((int64_t)((uint64_t)r << s));
  }
  return rt_ishl2(a, (uint32_t)s);
}
static inline value_t rt_bshr(value_t a, value_t b) {
  if (rt_is_neg(b)) rt_trap("bshr shift out of range (stuck on engines)");
  if (!(b & 1) || rt_untag(b) > 32 * RT_BIG_MAXLIMB) return rt_mk_small(rt_is_neg(a) ? -1 : 0);
  int64_t s = rt_untag(b);
  if (a & 1) return rt_mk_small(s < 63 ? rt_untag(a) >> s : (rt_untag(a) < 0 ? -1 : 0));  /* arithmetic = floor */
  return rt_ishr2(a, (uint32_t)s);
}
/* Nat.sub: the difference of two naturals, zero where the second is the
 * greater (ev.shard, code 22). A negative operand is no natural (stuck on the
 * interpreted engines); none reaches a typed program's Nat.sub. */
static inline value_t rt_nat_sub(value_t a, value_t b) {
  if (a & b & 1) {
    if (rt_untag(a) < rt_untag(b)) return rt_mk_small(0);
  } else if (rt_icmp2(a, b) < 0) return rt_mk_small(0);
  return rt_sub(a, b);
}
/* Nat.shiftLeft and Nat.shiftRight: total on the naturals, as the evaluator
 * computes them (ev.shard, codes 26 and 27) — n * 2^k and floor(n / 2^k) for
 * a count of any size, where the bare-named bshl and bshr above are guarded
 * to 0..63. A negative operand is no natural: stuck on the interpreted
 * engines. A left shift whose result reaches 2^3840 ends as every integer of
 * that size does; a count past 3840 on a nonzero n is always one. */
static inline value_t rt_nat_shl(value_t a, value_t b) {
  if (rt_is_neg(a) || rt_is_neg(b)) rt_trap("Nat.shiftLeft of a negative (stuck on the interpreted engines)");
  if (a == rt_mk_small(0)) return a;         /* zero whatever the count */
  if (!(b & 1) || rt_untag(b) > 32 * RT_BIG_MAXLIMB) rt_trap("bignum too large (exceeds 2^3840)");
  int64_t s = rt_untag(b);
  if ((a & 1) && s < 62 && rt_untag(a) <= (RT_INT_MAX >> s))
    return rt_mk_small(rt_untag(a) << s);
  return rt_ishl2(a, (uint32_t)s);
}
static inline value_t rt_nat_shr(value_t a, value_t b) {
  if (rt_is_neg(a) || rt_is_neg(b)) rt_trap("Nat.shiftRight of a negative (stuck on the interpreted engines)");
  /* every integer here is below 2^3840: a count past that leaves nothing */
  if (!(b & 1) || rt_untag(b) > 32 * RT_BIG_MAXLIMB) return rt_mk_small(0);
  int64_t s = rt_untag(b);
  if (a & 1) return rt_mk_small(s < 63 ? rt_untag(a) >> s : 0);
  return rt_ishr2(a, (uint32_t)s);
}

/* ---- externs, the trap of a match no arm takes, main's two calls ---------- */
value_t rt_get_args(value_t w);
value_t rt_read_file(value_t path, value_t w);
value_t rt_read_range(value_t path, value_t off, value_t n, value_t w);
value_t rt_write(value_t s, value_t w);
value_t rt_write_line(value_t s, value_t w);
value_t rt_write_file(value_t path, value_t bytes, value_t w);
value_t rt_exit(value_t code, value_t w);
__attribute__((noreturn)) value_t rt_no_match(const char *fn);
void rt_stats_bind(long long *c, const char *const *n, int k);
void rt_init(int argc, char **argv);

/* ======== the runtime itself: main.c's unit alone ========================== */
#ifdef RT_MAIN
#include <sys/mman.h>
#include <sys/resource.h>
#include <time.h>

#define RT_TAG_FREE_ 0x7ffffffdu  /* a cell on a free list: no constructor's tag, nor the bignum's */

void rt_trap(const char *msg) {
  fprintf(stderr, "rt trap: %s\n", msg);
  exit(3);
}

/* ---- heap -------------------------------------------------------------- */
/* the region's size: reserved NORESERVE, paid as used. A unit that tests the
   region's end defines a small one before the include (test/rt_heap_end.c). */
#ifndef RT_HEAP_CAP
#define RT_HEAP_CAP (64ul << 30)
#endif
static char *rt_heap, *rt_heap_base, *rt_heap_end;
static inline size_t rt_cellsz(uint32_t arity) {
  return (sizeof(rt_cell) + arity * sizeof(value_t) + 15) & ~15ul;
}

/* ---- conservative mark-sweep GC ---------------------------------------- */
/* All cells are 16-aligned, so size classes index by (size >> 4). Arity is
   small; 64 classes covers cell sizes up to 1 KiB. */
#define RT_NCLASS 64
_Static_assert(((sizeof(rt_cell) + RT_MAX_ARITY * sizeof(value_t) + 15) >> 4) < RT_NCLASS
               && ((sizeof(rt_cell) + (RT_MAX_ARITY + 1) * sizeof(value_t) + 15) >> 4) >= RT_NCLASS,
               "RT_MAX_ARITY is the last arity inside the size classes");
static rt_cell *rt_free[RT_NCLASS];   /* size-segregated free lists */
static uint8_t *rt_startmap;          /* 1 bit per 16B slot: is a cell head */
static uint8_t *rt_markmap;           /* 1 bit per 16B slot: the cell there outlived a collection */
static char *rt_stack_base;           /* high end of the C stack (set in init) */
static int rt_gc_on = 0;              /* enabled at the end of rt_init */
/* WHEN: a collection is due once SPACING bytes were asked of rt_alloc since
   the last one, and runs at the first request after that which no free list
   serves — so what a sweep freed is used before the heap grows, and the
   heap's extent (and so the resident memory) stays near the marked bytes
   plus one spacing. The spacing is RT_GC_SPACING times the marked bytes, MIN
   at the least: a collection costs the marking of what was made since the
   last one and a sweep of the whole extent, so a spacing in proportion to
   the marked bytes keeps that cost amortized-constant per allocated byte.
   A collection is FULL when the marked bytes have reached RT_GC_FULL times
   what the last full one left marked — the live bytes then —, or when the
   region is at its end; until then the cells that died among the marked
   are kept, about as many bytes as that at the most. */
#define RT_GC_MIN_SPACING (64ul << 20)
#define RT_GC_SPACING 2
#define RT_GC_FULL 2
static long long rt_alloc_bytes;      /* bytes asked of rt_alloc so far */
static long long rt_gc_due;           /* rt_alloc_bytes past which a collection is due */
static size_t rt_marked_bytes = 0;    /* marked bytes found by the last sweep */
static size_t rt_marked_full = 0;     /* the same at the last full collection: the live bytes then */

/* ---- stats (SHARD_STATS=1 dumps to stderr at exit) ---------------------- */
/* Counters are unconditional (one increment per event — noise next to the
   work each event performs); only the dump is gated. Per-generated-fn call
   counters live in the GENERATED file (rt_fnctr_g/rt_fnname_g, one slot per
   fn, incremented at fn entry AND self-tail iteration); main binds them here
   before rt_init so the dump can rank them. The measured quantities: total
   calls (checker work), allocations (term construction), the collections and
   their two phases' time, GC live peak (the most a full collection found
   live), maxrss. */
static long long rt_stat_allocs, rt_stat_gcs, rt_stat_gcs_full, rt_stat_mark_ns, rt_stat_sweep_ns;
static size_t rt_stat_live_peak;
static long long rt_now_ns(void) {
  struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts);
  return ts.tv_sec * 1000000000ll + ts.tv_nsec;
}
static long long *rt_fnctr_p; static const char *const *rt_fnname_p;
static int rt_nfn_p;
void rt_stats_bind(long long *c, const char *const *n, int k) {
  rt_fnctr_p = c; rt_fnname_p = n; rt_nfn_p = k;
}
/* The slots of the functions computed once: a function of no parameters that
   reaches no extern has one value in a run, and the generated text keeps it
   in the function's slot from its first call on (cgen.shard, cg_once) — the
   zero word, which no value is, in a slot not yet filled. main binds the
   slots here before rt_init, and every collection marks from them. */
static value_t *rt_once_p; static int rt_nonce_p;
void rt_once_bind(value_t *v, int k) { rt_once_p = v; rt_nonce_p = k; }

static inline size_t rt_slot(char *p) { return (size_t)(p - rt_heap_base) >> 4; }
static inline void rt_setstart(char *p) {
  size_t s = rt_slot(p); rt_startmap[s >> 3] |= (uint8_t)(1u << (s & 7));
}
static inline int rt_isstart(char *p) {
  size_t s = rt_slot(p); return (rt_startmap[s >> 3] >> (s & 7)) & 1;
}
static inline void rt_setmark(char *p) {
  size_t s = rt_slot(p); rt_markmap[s >> 3] |= (uint8_t)(1u << (s & 7));
}
static inline int rt_ismarked(char *p) {
  size_t s = rt_slot(p); return (rt_markmap[s >> 3] >> (s & 7)) & 1;
}

/* mark stack: cells marked but not yet scanned. Grows by doubling. */
static rt_cell **rt_mstk; static size_t rt_mtop, rt_mcap;
static void rt_mgrow(void) {
  rt_mcap = rt_mcap ? rt_mcap * 2 : (1ul << 20);
  rt_mstk = (rt_cell **)realloc(rt_mstk, rt_mcap * sizeof(rt_cell *));
  if (!rt_mstk) rt_trap("gc: mark stack realloc failed");
}
/* if v is the head of an unmarked cell in use, mark it and return it, else 0. */
static inline rt_cell *rt_try_mark(value_t v) {
  if (v & 1) return 0;                 /* small int */
  char *p = (char *)v;
  if (p < rt_heap_base || p >= rt_heap) return 0;   /* not in live heap */
  if (((uintptr_t)p) & 15) return 0;   /* cells are 16-aligned */
  if (!rt_isstart(p)) return 0;        /* not a real cell head (false root) */
  if (rt_ismarked(p)) return 0;        /* reached already, or it outlived an earlier collection */
  rt_cell *c = (rt_cell *)p;
  if (c->tag == RT_TAG_FREE_) return 0; /* on a free list (a stale word) */
  rt_setmark(p);
  return c;
}
static inline void rt_mpush(value_t v) {
  rt_cell *c = rt_try_mark(v);
  if (c) { if (rt_mtop == rt_mcap) rt_mgrow(); rt_mstk[rt_mtop++] = c; }
}
/* scan a marked cell, tail-iterating the LAST field so a long Cons spine
   costs O(1) mark-stack depth rather than O(length). */
static void rt_scan(rt_cell *c) {
  for (;;) {
    uint32_t n = c->arity;
    if (n == 0) return;
    for (uint32_t i = 0; i + 1 < n; i++) rt_mpush(c->fields[i]);
    rt_cell *nc = rt_try_mark(c->fields[n - 1]);
    if (!nc) return;
    c = nc;
  }
}
static void rt_scan_range(char *lo, char *hi) {
  lo = (char *)(((uintptr_t)lo + 7) & ~7ul);   /* word-align */
  for (char *p = lo; p + sizeof(value_t) <= hi; p += sizeof(value_t))
    rt_mpush(*(value_t *)p);
}
value_t rt_true_, rt_false_, rt_nil_, rt_none_, rt_unit_world;
/* a collection; a full one forgets the marks first: the bytes that hold the
   bits of the slots below rt_heap and no byte more. With the region filled to
   its end that is the whole bitmap, and the byte after it is another
   mapping's — the start bitmap's first, as the three mappings fall, which
   holds the bits of the five cells the runtime keeps. */
static void rt_gc(int full) {
  long long t0 = rt_now_ns();
  rt_stat_gcs++; rt_stat_gcs_full += full;
  if (full) memset(rt_markmap, 0, (rt_slot(rt_heap) + 7) >> 3);
  for (int i = 0; i < RT_NCLASS; i++) rt_free[i] = 0;
  rt_mtop = 0;
  /* roots: the preallocated singletons, the slots of the functions computed
     once, callee-saved registers, the stack */
  rt_mpush(rt_true_); rt_mpush(rt_false_); rt_mpush(rt_nil_);
  rt_mpush(rt_none_); rt_mpush(rt_unit_world);
  for (int i = 0; i < rt_nonce_p; i++) rt_mpush(rt_once_p[i]);
  /* Spill ALL callee-saved registers onto this frame's stack so the scan
     below catches roots the running computation keeps in registers. This is
     the GC idiom (cf. Boehm's GC_with_callee_saves_pushed) — more reliable
     than setjmp, whose jmp_buf mangles rbp/rsp (glibc PTR_MANGLE) and would
     hide a register-resident root. The spilled words sit in rt_gc's frame,
     which is between sp (taken after the spill) and rt_stack_base. */
  __builtin_unwind_init();
  /* Read the ACTUAL stack pointer after the spill: everything live is at an
     address >= rsp, so [rsp, base] is guaranteed to cover the spilled
     registers (a frame local like &probe might be placed above them). */
  char *sp;
#if defined(__x86_64__)
  __asm__ volatile("mov %%rsp, %0" : "=r"(sp));
#else
  volatile char probe; sp = (char *)&probe;
#endif
  rt_scan_range(sp, rt_stack_base);
  while (rt_mtop) rt_scan(rt_mstk[--rt_mtop]);
  long long t1 = rt_now_ns();
  /* sweep: linear walk; marked -> stays, the mark with it; unmarked -> its
     size class's free list, under the tag no mark takes */
  size_t marked = 0;
  for (char *p = rt_heap_base; p < rt_heap; ) {
    rt_cell *c = (rt_cell *)p;
    size_t sz = rt_cellsz(c->arity);
    if (rt_ismarked(p)) marked += sz;
    else { unsigned cl = (unsigned)(sz >> 4); c->tag = RT_TAG_FREE_;
           c->fields[0] = (value_t)rt_free[cl]; rt_free[cl] = c; }
    p += sz;
  }
  rt_marked_bytes = marked;
  if (full) { rt_marked_full = marked;
              if (marked > rt_stat_live_peak) rt_stat_live_peak = marked; }
  rt_stat_mark_ns += t1 - t0; rt_stat_sweep_ns += rt_now_ns() - t1;
}

/* Never inlined: the collector's roots are the stack and the callee-saved
   registers as this function's entry saved them (the first lines of this
   file); inlined into a function of this unit that holds a value in a
   register, it would not see that value.
   At the region's end every request no free list serves collects in full, and
   traps where that leaves no cell of its size: a freed cell serves its own
   size alone. */
__attribute__((noinline)) value_t rt_alloc(uint32_t tag, uint32_t arity) {
  size_t sz = rt_cellsz(arity);
  rt_stat_allocs++; rt_alloc_bytes += (long long)sz;
  unsigned cl = (unsigned)(sz >> 4);
  for (;;) {
    rt_cell *c = rt_free[cl];
    if (c) { rt_free[cl] = (rt_cell *)c->fields[0];
             c->tag = tag; c->arity = arity; return (value_t)c; }
    int at_end = rt_heap + sz > rt_heap_end;
    if (rt_gc_on && (rt_alloc_bytes > rt_gc_due || at_end)) {
      rt_gc(at_end || rt_marked_bytes >= RT_GC_FULL * rt_marked_full);
      size_t spacing = RT_GC_SPACING * rt_marked_bytes;
      if (spacing < RT_GC_MIN_SPACING) spacing = RT_GC_MIN_SPACING;
      rt_gc_due = rt_alloc_bytes + (long long)spacing;
      if (rt_free[cl]) continue;       /* sweep produced a cell of this class */
    }
    if (at_end) rt_trap("heap exhausted");
    rt_cell *nc = (rt_cell *)rt_heap; rt_heap += sz; rt_setstart((char *)nc);
    nc->tag = tag; nc->arity = arity; return (value_t)nc;
  }
}

/* ---- bignum arithmetic (the cell layout: the first half) ----------------- */
/* magnitude helpers: little-endian uint32 limb arrays */
static uint32_t rt_mag_norm(const uint32_t *a, uint32_t n) {
  while (n && !a[n - 1]) n--;
  return n;
}
static int rt_mag_cmp(const uint32_t *a, uint32_t na,
                      const uint32_t *b, uint32_t nb) {
  if (na != nb) return na < nb ? -1 : 1;
  for (uint32_t i = na; i > 0; i--)
    if (a[i - 1] != b[i - 1]) return a[i - 1] < b[i - 1] ? -1 : 1;
  return 0;
}
/* r = a + b (r cap max(na,nb)+1) */
static uint32_t rt_mag_add(const uint32_t *a, uint32_t na,
                           const uint32_t *b, uint32_t nb, uint32_t *r) {
  if (na < nb) { const uint32_t *tp = a; a = b; b = tp;
                 uint32_t tn = na; na = nb; nb = tn; }
  uint64_t carry = 0;
  for (uint32_t i = 0; i < na; i++) {
    uint64_t s = (uint64_t)a[i] + (i < nb ? b[i] : 0) + carry;
    r[i] = (uint32_t)s; carry = s >> 32;
  }
  if (carry) { r[na] = (uint32_t)carry; return na + 1; }
  return rt_mag_norm(r, na);
}
/* r = a - b, requires a >= b; in-place safe (r may alias a) */
static uint32_t rt_mag_sub(const uint32_t *a, uint32_t na,
                           const uint32_t *b, uint32_t nb, uint32_t *r) {
  int64_t borrow = 0;
  for (uint32_t i = 0; i < na; i++) {
    int64_t d = (int64_t)a[i] - (int64_t)(i < nb ? b[i] : 0) - borrow;
    if (d < 0) { d += (int64_t)1 << 32; borrow = 1; } else borrow = 0;
    r[i] = (uint32_t)d;
  }
  return rt_mag_norm(r, na);
}
/* r = a * b (r cap na+nb, distinct from a and b) */
static uint32_t rt_mag_mul(const uint32_t *a, uint32_t na,
                           const uint32_t *b, uint32_t nb, uint32_t *r) {
  memset(r, 0, (size_t)(na + nb) * 4);
  for (uint32_t i = 0; i < na; i++) {
    uint64_t ai = a[i], carry = 0;
    if (!ai) continue;
    for (uint32_t j = 0; j < nb; j++) {
      uint64_t s = ai * b[j] + r[i + j] + carry;
      r[i + j] = (uint32_t)s; carry = s >> 32;
    }
    r[i + nb] = (uint32_t)carry;  /* slot untouched until iteration i */
  }
  return rt_mag_norm(r, na + nb);
}
/* r = a << k, any k (r cap na + k/32 + 2, distinct from a) */
static uint32_t rt_mag_shl(const uint32_t *a, uint32_t na, uint32_t k,
                           uint32_t *r) {
  uint32_t lw = k >> 5, lb = k & 31, n = na + lw + (lb ? 1 : 0);
  memset(r, 0, (size_t)n * 4);
  for (uint32_t i = 0; i < na; i++) {
    uint64_t v = (uint64_t)a[i] << lb;
    r[i + lw] |= (uint32_t)v;
    if (lb) r[i + lw + 1] |= (uint32_t)(v >> 32);
  }
  return rt_mag_norm(r, n);
}
/* r = a >> k; *dropped = 1 iff any shifted-out bit was set (floor fix-up) */
static uint32_t rt_mag_shr(const uint32_t *a, uint32_t na, uint32_t k,
                           uint32_t *r, int *dropped) {
  uint32_t lw = k >> 5, lb = k & 31;
  *dropped = 0;
  for (uint32_t i = 0; i < lw && i < na; i++) if (a[i]) *dropped = 1;
  if (lb && lw < na && (a[lw] & ((1u << lb) - 1))) *dropped = 1;
  if (lw >= na) return 0;
  uint32_t n = na - lw;
  for (uint32_t i = 0; i < n; i++) {
    uint64_t hi = (i + lw + 1 < na) ? a[i + lw + 1] : 0;
    r[i] = lb ? (uint32_t)(((uint64_t)a[i + lw] >> lb) | (hi << (32 - lb)))
              : a[i + lw];
  }
  return rt_mag_norm(r, n);
}
/* bit-serial divmod: q = a/b, rem = a%b on magnitudes; b nonzero.
   q cap na (zeroed here), rem cap nb+1 (zeroed here). */
static void rt_mag_divmod(const uint32_t *a, uint32_t na,
                          const uint32_t *b, uint32_t nb,
                          uint32_t *q, uint32_t *nq,
                          uint32_t *rem, uint32_t *nrem) {
  memset(q, 0, (size_t)na * 4);
  memset(rem, 0, (size_t)(nb + 1) * 4);
  uint32_t rn = 0;
  for (uint32_t bit = na * 32; bit > 0; bit--) {
    uint32_t i = bit - 1;
    uint32_t carry = (a[i >> 5] >> (i & 31)) & 1;  /* rem = rem<<1 | bit */
    for (uint32_t j = 0; j <= nb; j++) {
      uint32_t nc = rem[j] >> 31;
      rem[j] = (rem[j] << 1) | carry;
      carry = nc;
    }
    rn = rt_mag_norm(rem, nb + 1);
    if (rt_mag_cmp(rem, rn, b, nb) >= 0) {
      rn = rt_mag_sub(rem, rn, b, nb, rem);
      q[i >> 5] |= 1u << (i & 31);
    }
  }
  *nq = rt_mag_norm(q, na);
  *nrem = rn;
}

/* build the canonical value; demotes to a small int when it fits */
static value_t rt_big_make(int sign, const uint32_t *limbs, uint32_t n) {
  n = rt_mag_norm(limbs, n);
  if (!n || !sign) return rt_mk_small(0);
  if (n <= 2) {
    uint64_t m = (uint64_t)limbs[0] | (n > 1 ? (uint64_t)limbs[1] << 32 : 0);
    if (sign > 0 && m <= (uint64_t)RT_INT_MAX) return rt_mk_small((int64_t)m);
    if (sign < 0 && m <= (uint64_t)RT_INT_MAX + 1)
      return rt_mk_small(m == (uint64_t)RT_INT_MAX + 1 ? RT_INT_MIN
                                                       : -(int64_t)m);
  }
  if (n > RT_BIG_MAXLIMB) rt_trap("bignum too large (exceeds 2^3840)");
  value_t c = rt_alloc(RT_TAG_BIG_, n + 1);
  rt_cellof(c)->fields[0] = rt_mk_small(sign);
  for (uint32_t i = 0; i < n; i++)
    rt_cellof(c)->fields[i + 1] = rt_mk_small((int64_t)limbs[i]);
  return c;
}
value_t rt_big_from_i64(int64_t x) {
  uint64_t m = x < 0 ? -(uint64_t)x : (uint64_t)x;
  uint32_t limbs[2] = { (uint32_t)m, (uint32_t)(m >> 32) };
  return rt_big_make(x < 0 ? -1 : 1, limbs, 2);
}

/* copy any int value's limbs into a fresh malloc'd array (>= 1 slot) */
static uint32_t *rt_limbs_alloc(value_t v, uint32_t *n, int *sign) {
  if (v & 1) {
    int64_t x = rt_untag(v);
    uint32_t *p = (uint32_t *)malloc(2 * 4);
    if (!x) { *sign = 0; *n = 0; return p; }
    uint64_t m = x < 0 ? -(uint64_t)x : (uint64_t)x;
    *sign = x < 0 ? -1 : 1;
    p[0] = (uint32_t)m; p[1] = (uint32_t)(m >> 32);
    *n = p[1] ? 2 : 1;
    return p;
  }
  uint32_t nn = rt_big_n(v);
  uint32_t *p = (uint32_t *)malloc((size_t)nn * 4);
  for (uint32_t i = 0; i < nn; i++) p[i] = rt_big_limb(v, i);
  *sign = rt_big_sign(v);
  *n = nn;
  return p;
}

/* a + b, or a - b when negb (slow path; at least one operand big or the
   small fast path overflowed) */
value_t rt_iadd2(value_t a, value_t b, int negb) {
  int sa, sb; uint32_t na, nb;
  uint32_t *A = rt_limbs_alloc(a, &na, &sa);
  uint32_t *B = rt_limbs_alloc(b, &nb, &sb);
  if (negb) sb = -sb;
  uint32_t *R = (uint32_t *)malloc(((size_t)(na > nb ? na : nb) + 1) * 4);
  int rs; uint32_t rn;
  if (!sa)      { memcpy(R, B, (size_t)nb * 4); rn = nb; rs = sb; }
  else if (!sb) { memcpy(R, A, (size_t)na * 4); rn = na; rs = sa; }
  else if (sa == sb) { rn = rt_mag_add(A, na, B, nb, R); rs = sa; }
  else {
    int c = rt_mag_cmp(A, na, B, nb);
    if (!c)      { rn = 0; rs = 0; }
    else if (c > 0) { rn = rt_mag_sub(A, na, B, nb, R); rs = sa; }
    else            { rn = rt_mag_sub(B, nb, A, na, R); rs = sb; }
  }
  value_t out = rt_big_make(rs, R, rn);
  free(A); free(B); free(R);
  return out;
}
value_t rt_imul2(value_t a, value_t b) {
  int sa, sb; uint32_t na, nb;
  uint32_t *A = rt_limbs_alloc(a, &na, &sa);
  uint32_t *B = rt_limbs_alloc(b, &nb, &sb);
  if (!sa || !sb) { free(A); free(B); return rt_mk_small(0); }
  uint32_t *R = (uint32_t *)malloc((size_t)(na + nb) * 4);
  uint32_t rn = rt_mag_mul(A, na, B, nb, R);
  value_t out = rt_big_make(sa == sb ? 1 : -1, R, rn);
  free(A); free(B); free(R);
  return out;
}
/* op: 0 = `/` (trunc), 1 = tmod, 2 = mod (euclid), 3 = ediv */
value_t rt_idiv2(int op, value_t a, value_t b) {
  int sa, sb; uint32_t na, nb;
  uint32_t *A = rt_limbs_alloc(a, &na, &sa);
  uint32_t *B = rt_limbs_alloc(b, &nb, &sb);
  if (!sb) rt_trap("div/mod by zero (stuck on the interpreted engines)");
  uint32_t *Q = (uint32_t *)malloc(((size_t)na + 1) * 4);
  uint32_t *REM = (uint32_t *)malloc(((size_t)nb + 1) * 4);
  uint32_t nq = 0, nrem = 0;
  if (sa && na <= 4 && nb <= 2) {
    /* the magnitudes' quotient and remainder by the machine's division; the
       signs are applied below exactly as for the bit-serial path */
    unsigned __int128 x = 0;
    for (uint32_t i = na; i-- > 0;) x = (x << 32) | A[i];
    uint64_t d = (uint64_t)B[0] | (nb > 1 ? (uint64_t)B[1] << 32 : 0);
    unsigned __int128 q = x / d;
    uint64_t r = (uint64_t)(x % d);
    memset(Q, 0, ((size_t)na + 1) * 4); memset(REM, 0, ((size_t)nb + 1) * 4);
    for (uint32_t i = 0; i < na; i++) Q[i] = (uint32_t)(q >> (32 * i));
    REM[0] = (uint32_t)r; REM[1] = (uint32_t)(r >> 32);
    nq = rt_mag_norm(Q, na); nrem = rt_mag_norm(REM, nb + 1);
  } else if (sa) rt_mag_divmod(A, na, B, nb, Q, &nq, REM, &nrem);
  else { memset(Q, 0, ((size_t)na + 1) * 4); memset(REM, 0, ((size_t)nb + 1) * 4); }
  value_t out;
  switch (op) {
    case 0:  /* trunc quotient: sign = sa*sb */
      out = rt_big_make(sa == sb ? 1 : -1, Q, nq);
      break;
    case 1:  /* trunc remainder: sign follows the dividend */
      out = rt_big_make(sa, REM, nrem);
      break;
    case 2:  /* euclidean remainder: in [0, |b|) */
      if (sa >= 0 || !nrem) out = rt_big_make(1, REM, nrem);
      else { nrem = rt_mag_sub(B, nb, REM, nrem, REM);
             out = rt_big_make(1, REM, nrem); }
      break;
    default: /* ediv: trunc quotient, minus-one-ward fix when a<0 with rest */
      if (sa < 0 && nrem) {
        uint32_t one = 1;
        nq = rt_mag_add(Q, nq, &one, 1, Q);  /* Q cap na+1, in-place ok */
        out = rt_big_make(-sb, Q, nq);
      } else out = rt_big_make(sa == sb ? 1 : -1, Q, nq);
      break;
  }
  free(A); free(B); free(Q); free(REM);
  return out;
}
/* three-way compare (slow path; at least one big). Canonical form makes
   sign/size decide before any limb walk. */
int rt_icmp2(value_t a, value_t b) {
  int64_t xa, xb;
  int sa = (a & 1) ? ((xa = rt_untag(a)) > 0 ? 1 : xa < 0 ? -1 : 0)
                   : rt_big_sign(a);
  int sb = (b & 1) ? ((xb = rt_untag(b)) > 0 ? 1 : xb < 0 ? -1 : 0)
                   : rt_big_sign(b);
  if (sa != sb) return sa < sb ? -1 : 1;
  if (!sa) return 0;
  int abig = !(a & 1), bbig = !(b & 1);
  if (abig != bbig) return (abig ? 1 : -1) * sa;  /* big magnitude > small */
  if (!abig) { int64_t x = rt_untag(a), y = rt_untag(b);
               return x < y ? -1 : x > y ? 1 : 0; }
  uint32_t na = rt_big_n(a), nb = rt_big_n(b);
  if (na != nb) return (na < nb ? -1 : 1) * sa;
  for (uint32_t i = na; i > 0; i--) {
    uint32_t la = rt_big_limb(a, i - 1), lb = rt_big_limb(b, i - 1);
    if (la != lb) return (la < lb ? -1 : 1) * sa;
  }
  return 0;
}
/* two's-complement bitwise (num-bigint semantics); op: 0 & 1 | 2 ^ */
value_t rt_ibit2(int op, value_t a, value_t b) {
  int sa, sb; uint32_t na, nb;
  uint32_t *A = rt_limbs_alloc(a, &na, &sa);
  uint32_t *B = rt_limbs_alloc(b, &nb, &sb);
  uint32_t len = (na > nb ? na : nb) + 1;
  uint32_t *TA = (uint32_t *)malloc((size_t)len * 4);
  uint32_t *TB = (uint32_t *)malloc((size_t)len * 4);
  /* materialize two's complement over len limbs (sign-extended) */
  for (uint32_t i = 0; i < len; i++) TA[i] = i < na ? A[i] : 0;
  for (uint32_t i = 0; i < len; i++) TB[i] = i < nb ? B[i] : 0;
  if (sa < 0) { uint64_t c = 1;
    for (uint32_t i = 0; i < len; i++) { uint64_t s = (uint64_t)(~TA[i]) + c;
      TA[i] = (uint32_t)s; c = s >> 32; } }
  if (sb < 0) { uint64_t c = 1;
    for (uint32_t i = 0; i < len; i++) { uint64_t s = (uint64_t)(~TB[i]) + c;
      TB[i] = (uint32_t)s; c = s >> 32; } }
  for (uint32_t i = 0; i < len; i++)
    TA[i] = op == 0 ? (TA[i] & TB[i]) : op == 1 ? (TA[i] | TB[i])
                                                : (TA[i] ^ TB[i]);
  value_t out;
  if (TA[len - 1] & 0x80000000u) {   /* negative: back to sign-magnitude */
    uint64_t c = 1;
    for (uint32_t i = 0; i < len; i++) { uint64_t s = (uint64_t)(~TA[i]) + c;
      TA[i] = (uint32_t)s; c = s >> 32; }
    out = rt_big_make(-1, TA, len);
  } else out = rt_big_make(1, TA, len);
  free(A); free(B); free(TA); free(TB);
  return out;
}
value_t rt_ishl2(value_t a, uint32_t k) {
  int sa; uint32_t na;
  uint32_t *A = rt_limbs_alloc(a, &na, &sa);
  uint32_t *R = (uint32_t *)malloc(((size_t)na + (k >> 5) + 2) * 4);
  uint32_t rn = rt_mag_shl(A, na, k, R);
  value_t out = rt_big_make(sa, R, rn);
  free(A); free(R);
  return out;
}
value_t rt_ishr2(value_t a, uint32_t k) {
  int sa, dropped; uint32_t na;
  uint32_t *A = rt_limbs_alloc(a, &na, &sa);
  uint32_t *R = (uint32_t *)malloc(((size_t)na + 1) * 4);
  uint32_t rn = rt_mag_shr(A, na, k, R, &dropped);
  if (sa < 0 && dropped) {           /* floor: -(|a|>>k) - 1 */
    uint32_t one = 1;
    rn = rt_mag_add(R, rn, &one, 1, R);
  }
  value_t out = rt_big_make(sa, R, rn);
  free(A); free(R);
  return out;
}
/* decimal literal -> value (cgen.shard emits rt_big_dec("...") for
   out-of-i63 literals) */
value_t rt_big_dec(const char *s) {
  int sign = 1;
  if (*s == '-') { sign = -1; s++; }
  uint32_t cap = (uint32_t)(strlen(s) / 9 + 2), n = 0;
  uint32_t *L = (uint32_t *)malloc((size_t)cap * 4);
  for (; *s; s++) {
    uint32_t carry = (uint32_t)(*s - '0');
    for (uint32_t i = 0; i < n; i++) {
      uint64_t v = (uint64_t)L[i] * 10 + carry;
      L[i] = (uint32_t)v; carry = (uint32_t)(v >> 32);
    }
    if (carry) L[n++] = carry;
  }
  value_t r = rt_big_make(sign, L, n);
  free(L);
  return r;
}
/* euclidean low byte of any int (the extern wire's mod-256 masking) */
static inline int rt_byte_of(value_t v) {
  if (v & 1) return (int)(rt_untag(v) & 0xFF);
  int b = (int)(rt_big_limb(v, 0) & 0xFF);
  return rt_big_sign(v) < 0 ? (256 - b) & 0xFF : b;
}

/* ---- externs (World = one cell, threaded for order; returned as given) --- */
static int rt_argc; static char **rt_argv;

/* The extern wire speaks RAW BYTES: every (List Int)
   payload is a byte sequence, one element per byte (masked mod 256 on the
   way out, rt_byte_of). No UTF-8 codec at this boundary —
   reads are binary-safe, writes emit the list verbatim. Matches the Rust
   bootstrap (bin/eval.rs byte_list/list_bytes). */
static value_t rt_str_list(const char *s) {
  /* argv -> its raw bytes */
  size_t len = strlen(s); const unsigned char *us = (const unsigned char *)s;
  value_t acc = rt_nil_;
  for (size_t k = len; k > 0; k--) acc = rt_cons(rt_tag_int(us[k-1]), acc);
  return acc;
}
static char *rt_cstr(value_t l, size_t *lenp) {
  size_t n = 0;
  for (value_t p = l; rt_tag(p) == RT_TAG_Cons; p = rt_field(p, 1)) n++;
  char *buf = malloc(n + 1); size_t i = 0;
  for (value_t p = l; rt_tag(p) == RT_TAG_Cons; p = rt_field(p, 1))
    buf[i++] = (char)rt_byte_of(rt_field(p, 0));
  buf[i] = 0; if (lenp) *lenp = i;
  return buf;
}
static value_t rt_pair(value_t a, value_t b) {
  value_t c = rt_alloc(RT_TAG_Pair, 2);
  rt_cellof(c)->fields[0] = a; rt_cellof(c)->fields[1] = b;
  return c;
}
static value_t rt_some(value_t a) {
  value_t c = rt_alloc(RT_TAG_Some, 1);
  rt_cellof(c)->fields[0] = a;
  return c;
}

value_t rt_get_args(value_t w) {
  value_t acc = rt_nil_;
  for (int i = rt_argc - 1; i >= 1; i--) acc = rt_cons(rt_str_list(rt_argv[i]), acc);
  return rt_pair(acc, w);
}
value_t rt_read_file(value_t path, value_t w) {
  char *p = rt_cstr(path, 0);
  FILE *f = fopen(p, "rb"); free(p);
  if (!f) return rt_pair(rt_none_, w);
  fseek(f, 0, SEEK_END); long sz = ftell(f); fseek(f, 0, SEEK_SET);
  unsigned char *buf = malloc((size_t)sz);
  if (sz > 0 && fread(buf, 1, (size_t)sz, f) != (size_t)sz) { fclose(f); free(buf); return rt_pair(rt_none_, w); }
  fclose(f);
  /* the raw bytes, binary-safe — None only on an I/O error above */
  value_t acc = rt_nil_;
  for (long k = sz; k > 0; k--) acc = rt_cons(rt_tag_int(buf[k-1]), acc);
  free(buf);
  return rt_pair(rt_some(acc), w);
}
/* a byte range of a file: at most n bytes from offset off as (Some bytes) —
 * fewer at the file's end, an empty list past it — or None on an I/O error or
 * a negative offset or count. Mirrors the bootstrap's read_range (bin/eval.rs;
 * v3/kernel/host.shard declares it). */
value_t rt_read_range(value_t path, value_t off, value_t n, value_t w) {
  int64_t o = rt_untag(off), k = rt_untag(n);
  if (o < 0 || k < 0) return rt_pair(rt_none_, w);
  char *p = rt_cstr(path, 0);
  FILE *f = fopen(p, "rb"); free(p);
  if (!f) return rt_pair(rt_none_, w);
  if (fseek(f, (long)o, SEEK_SET) != 0) { fclose(f); return rt_pair(rt_none_, w); }
  unsigned char *buf = malloc((size_t)k + 1);
  size_t got = k > 0 ? fread(buf, 1, (size_t)k, f) : 0;
  if (ferror(f)) { fclose(f); free(buf); return rt_pair(rt_none_, w); }
  fclose(f);
  value_t acc = rt_nil_;
  for (size_t i = got; i > 0; i--) acc = rt_cons(rt_tag_int(buf[i-1]), acc);
  free(buf);
  return rt_pair(rt_some(acc), w);
}
value_t rt_write(value_t s, value_t w) {
  size_t n; char *p = rt_cstr(s, &n);
  fwrite(p, 1, n, stdout); fflush(stdout); free(p);
  return w;
}
value_t rt_write_line(value_t s, value_t w) {
  rt_write(s, w); fputc('\n', stdout); fflush(stdout);
  return w;
}
value_t rt_write_file(value_t path, value_t bytes, value_t w) {
  char *p = rt_cstr(path, 0);
  size_t n; char *b = rt_cstr(bytes, &n);
  FILE *f = fopen(p, "wb");
  int ok = f && fwrite(b, 1, n, f) == n;
  if (f) fclose(f);
  free(p); free(b);
  return rt_pair(rt_bool(ok), w);
}
value_t rt_exit(value_t code, value_t w) {
  (void)w; fflush(stdout); exit((int)rt_untag(code));
}

value_t rt_no_match(const char *fn) {
  fprintf(stderr, "rt trap: inexhaustive match in %s\n", fn);
  exit(3);
}

/* ---- stats dump ---------------------------------------------------------- */
static int rt_statcmp(const void *a, const void *b) {
  long long ca = rt_fnctr_p[*(const int *)a], cb = rt_fnctr_p[*(const int *)b];
  return ca < cb ? 1 : ca > cb ? -1 : 0;
}
static void rt_stats_dump(void) {
  struct rusage ru;
  getrusage(RUSAGE_SELF, &ru);
  long long total = 0;
  for (int i = 0; i < rt_nfn_p; i++) total += rt_fnctr_p[i];
  fprintf(stderr, "== shard stats\n");
  fprintf(stderr, "calls_total %lld\n", total);
  fprintf(stderr, "allocs %lld\n", rt_stat_allocs);
  fprintf(stderr, "alloc_bytes %lld\n", rt_alloc_bytes);
  fprintf(stderr, "gcs %lld\n", rt_stat_gcs);
  fprintf(stderr, "gcs_full %lld\n", rt_stat_gcs_full);
  fprintf(stderr, "gc_mark_ms %lld\n", rt_stat_mark_ns / 1000000);
  fprintf(stderr, "gc_sweep_ms %lld\n", rt_stat_sweep_ns / 1000000);
  fprintf(stderr, "live_peak_bytes %zu\n", rt_stat_live_peak);
  fprintf(stderr, "marked_last_bytes %zu\n", rt_marked_bytes);
  fprintf(stderr, "heap_extent_bytes %zu\n", (size_t)(rt_heap - rt_heap_base));
  fprintf(stderr, "maxrss_kb %ld\n", ru.ru_maxrss);
  if (!rt_nfn_p) return;
  int *idx = (int *)malloc((size_t)rt_nfn_p * sizeof(int));
  if (!idx) return;
  for (int i = 0; i < rt_nfn_p; i++) idx[i] = i;
  qsort(idx, (size_t)rt_nfn_p, sizeof(int), rt_statcmp);
  int top = rt_nfn_p < 40 ? rt_nfn_p : 40;
  for (int i = 0; i < top; i++)
    if (rt_fnctr_p[idx[i]] > 0)
      fprintf(stderr, "fn %lld %s\n", rt_fnctr_p[idx[i]], rt_fnname_p[idx[i]]);
  free(idx);
}

/* ---- init ---------------------------------------------------------------- */
/* The stack-scan upper bound must sit ABOVE every later computation frame.
   argv points at the kernel-placed argv array on the initial process stack,
   above main's frame — a layout-independent bound. (&argc is no such bound:
   a spill slot INSIDE rt_init's frame, safe only while the compiler happens
   to place it at the frame top; where it does not, the frames above it
   escape the root scan and live cells are swept — seen with gcc 16.1.1 -O2.) */
void rt_init(int argc, char **argv) {
  rt_argc = argc; rt_argv = argv;
  if (getenv("SHARD_STATS")) atexit(rt_stats_dump);
  rt_stack_base = (char *)argv;
  struct rlimit rl = { 2ul << 30, 2ul << 30 };
  setrlimit(RLIMIT_STACK, &rl);  /* best effort; deep non-self recursion */
  size_t cap = RT_HEAP_CAP;
  size_t bits = ((cap >> 4) + 7) >> 3;   /* a bitmap's bytes: one bit per 16B slot */
  rt_heap = mmap(0, cap, PROT_READ | PROT_WRITE,
                 MAP_PRIVATE | MAP_ANONYMOUS | MAP_NORESERVE, -1, 0);
  if (rt_heap == MAP_FAILED) rt_trap("mmap failed");
  rt_heap_base = rt_heap;
  rt_heap_end = rt_heap + cap;
  /* the two bitmaps, NORESERVE (touched pages only) */
  rt_startmap = mmap(0, bits, PROT_READ | PROT_WRITE,
                     MAP_PRIVATE | MAP_ANONYMOUS | MAP_NORESERVE, -1, 0);
  if (rt_startmap == MAP_FAILED) rt_trap("startmap mmap failed");
  rt_markmap = mmap(0, bits, PROT_READ | PROT_WRITE,
                    MAP_PRIVATE | MAP_ANONYMOUS | MAP_NORESERVE, -1, 0);
  if (rt_markmap == MAP_FAILED) rt_trap("markmap mmap failed");
  rt_gc_due = RT_GC_MIN_SPACING;
  rt_true_  = rt_alloc(RT_TAG_True, 0);
  rt_false_ = rt_alloc(RT_TAG_False, 0);
  rt_nil_   = rt_alloc(RT_TAG_Nil, 0);
  rt_none_  = rt_alloc(RT_TAG_None, 0);
  rt_unit_world = rt_alloc(RT_TAG_World, 0);
  rt_gc_on = 1;   /* singletons allocated; collector live from here */
}
#endif /* RT_MAIN */
#endif
