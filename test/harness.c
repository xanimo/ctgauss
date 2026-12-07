/* Reads "lg a0 a1" lines and prints "v0 v1" or "R". With -DCT_CHECK the
 * inputs are marked undefined so valgrind reports any dependence on them. */
#include "ctgauss.h"

#include <inttypes.h>
#include <stdio.h>

#ifdef CT_CHECK
#include <valgrind/memcheck.h>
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
        int ok = ctgauss_pair(a0, a1, lg, v);
#ifdef CT_CHECK
        VALGRIND_MAKE_MEM_DEFINED(&ok, sizeof(ok));
        VALGRIND_MAKE_MEM_DEFINED(v, sizeof(v));
#endif
        if (ok)
            printf("%" PRId64 " %" PRId64 "\n", v[0], v[1]);
        else
            puts("R");
    }
    return 0;
}
