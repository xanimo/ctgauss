/* Reads "lg a0lo a0hi a1lo a1hi" lines. With CT_CHECK the secret inputs are marked undefined
 * for memcheck. With TRACE_ONE only the first line is run, for lackey traces. */
#include "ctgauss.h"
#include <inttypes.h>
#include <stdio.h>
#ifdef CT_CHECK
#include <valgrind/memcheck.h>
#endif
#ifdef TRACE_ONE
/* the trace is cut between these two calls */
__attribute__((noinline)) void trace_begin(void) { __asm__ volatile(""); }
__attribute__((noinline)) void trace_end(void) { __asm__ volatile(""); }
#endif
int main(void)
{
    unsigned lg;
    uint64_t a0[2], a1[2];
    while (scanf("%u %" SCNu64 " %" SCNu64 " %" SCNu64 " %" SCNu64, &lg, &a0[0], &a0[1], &a1[0], &a1[1]) == 5) {
        int64_t v[2];
#ifdef CT_CHECK
        VALGRIND_MAKE_MEM_UNDEFINED(a0, sizeof(a0));
        VALGRIND_MAKE_MEM_UNDEFINED(a1, sizeof(a1));
#endif
#ifdef TRACE_ONE
        trace_begin();
#endif
        int ok = ctgauss_pair(a0, a1, lg, v);
#ifdef TRACE_ONE
        trace_end();
#endif
#ifdef CT_CHECK
        VALGRIND_MAKE_MEM_DEFINED(&ok, sizeof(ok));
        VALGRIND_MAKE_MEM_DEFINED(v, sizeof(v));
#endif
        printf("%d %" PRId64 " %" PRId64 "\n", ok, v[0], v[1]);
#ifdef TRACE_ONE
        break;
#endif
    }
    return 0;
}
