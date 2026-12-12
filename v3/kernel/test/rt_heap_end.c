/* v3/kernel/test/rt_heap_end.c — the runtime's region at its end (rt_heap_end_test.sh compiles
 * and runs it). The unit is a program's main.c in small: the role tags, RT_MAIN, rt.h — over a
 * region of 1 MiB (RT_HEAP_CAP), so that its end is met at once. No collection is due before
 * 64 MiB were asked for, so the region fills by the bump alone.
 *
 *   rt_heap_end fill      a list is kept; the region is filled to its last byte by cells nothing
 *                         keeps, of 32 bytes and of 16; the next request collects, in full. Then
 *                         lists are built and dropped, 64 times the region's size, every request
 *                         served by a freed cell or a full collection. After each step: the five
 *                         cells the runtime keeps carry their tags, and the kept list is whole.
 *                         One line a check, `ok …` or `FAIL …`; exit = the checks that failed.
 *   rt_heap_end exhaust   a list is kept and grown until the region holds nothing else:
 *                         `rt trap: heap exhausted`, exit 3.
 */
#define RT_TAG_True 901
#define RT_TAG_False 900
#define RT_TAG_Nil 902
#define RT_TAG_Cons 903
#define RT_TAG_None 904
#define RT_TAG_Some 905
#define RT_TAG_Pair 906
#define RT_TAG_World 908
#define RT_HEAP_CAP (1ul << 20)
#define RT_MAIN
#include "rt.h"

static int failed;
static void check(int ok, const char *what) {
  printf("%s %s\n", ok ? "ok" : "FAIL", what);
  if (!ok) failed++;
}
/* the list n-1 … 0 */
static value_t count_down(long n) {
  value_t l = rt_nil_;
  for (long i = 0; i < n; i++) l = rt_cons(rt_tag_int(i), l);
  return l;
}
/* is l the list n-1 … 0, cell for cell */
static int is_count_down(value_t l, long n) {
  for (long i = n - 1; i >= 0; i--) {
    if (rt_tag(l) != RT_TAG_Cons || rt_field(l, 0) != rt_tag_int(i)) return 0;
    l = rt_field(l, 1);
  }
  return l == rt_nil_;
}
static int kept_cells(void) {
  return rt_tag(rt_true_) == RT_TAG_True && rt_tag(rt_false_) == RT_TAG_False
      && rt_tag(rt_nil_) == RT_TAG_Nil && rt_tag(rt_none_) == RT_TAG_None
      && rt_tag(rt_unit_world) == RT_TAG_World;
}

int main(int argc, char **argv) {
  rt_init(argc, argv);
  if (argc == 2 && !strcmp(argv[1], "exhaust")) {
    value_t l = rt_nil_;
    for (long i = 0;; i++) l = rt_cons(rt_tag_int(i), l);
  }
  if (argc != 2 || strcmp(argv[1], "fill")) { fprintf(stderr, "usage: rt_heap_end fill|exhaust\n"); return 2; }

  value_t keep = count_down(1000);
  /* half the region in cells of 32 bytes, the rest in cells of 16, to the last byte */
  while (rt_heap + 32 <= rt_heap_base + RT_HEAP_CAP / 2) (void)rt_cons(rt_tag_int(7), rt_nil_);
  while (rt_heap < rt_heap_end) { value_t c = rt_alloc(RT_TAG_Some, 1); rt_cellof(c)->fields[0] = rt_tag_int(7); }
  check(rt_heap == rt_heap_end && rt_stat_gcs == 0, "the region is filled to its last byte, and nothing was collected on the way");

  value_t c = rt_alloc(RT_TAG_Some, 1); rt_cellof(c)->fields[0] = keep;
  check(rt_stat_gcs == 1 && rt_stat_gcs_full == 1, "the request after that collects once, in full");
  check(kept_cells(), "after it the five cells the runtime keeps carry their tags");
  check(is_count_down(keep, 1000) && rt_tag(c) == RT_TAG_Some && rt_field(c, 0) == keep, "and the kept list is whole");

  int whole = 1;
  for (long done = 0; done < 64 * (long)RT_HEAP_CAP; done += 100 * 32) {
    value_t l = count_down(100);
    whole &= is_count_down(l, 100);
  }
  check(whole, "64 times the region's size in lists built and dropped: each list whole when read");
  check(rt_heap == rt_heap_end && rt_stat_gcs_full >= 64, "every one of them from freed cells, by full collections at the region's end");
  check(kept_cells(), "after them the five cells the runtime keeps carry their tags");
  check(is_count_down(keep, 1000), "and the kept list is whole");
  return failed;
}
