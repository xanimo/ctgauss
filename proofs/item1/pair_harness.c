/* CBMC harness for ctgauss_pair: all a0, a1 and every unsigned lg_sigma2.
 * EXPECT_LIMB_BITS is set per architecture so the run proves which limb
 * size was compiled. */
#include "ctgauss.c"

int64_t nondet_i64(void);
unsigned int nondet_uint(void);

void harness(void)
{
    __CPROVER_assert(LIMB_BITS == EXPECT_LIMB_BITS, "limb size for this arch");
    int64_t a0 = nondet_i64(), a1 = nondet_i64();
    unsigned int lg = nondet_uint();
    int64_t out[2];
    int r = ctgauss_pair(a0, a1, lg, out);
    __CPROVER_assert(r == 0 || r == 1, "return is 0 or 1");
}
