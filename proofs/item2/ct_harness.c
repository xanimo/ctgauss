/* Reads "lg a0 a1" lines. With CT_CHECK the secret inputs are marked undefined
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
    int64_t a0, a1;
    while (scanf("%u %" SCNd64 " %" SCNd64, &lg, &a0, &a1) == 3) {
        int64_t v[2];
#ifdef CT_CHECK
        VALGRIND_MAKE_MEM_UNDEFINED(&a0, sizeof(a0));
        VALGRIND_MAKE_MEM_UNDEFINED(&a1, sizeof(a1));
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
