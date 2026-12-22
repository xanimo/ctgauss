/* CBMC harness for ctgauss_pair: all a0, a1 and every unsigned lg_sigma2.
 * EXPECT_LIMB_BITS is set per architecture so the run proves which limb
 * size was compiled. */
#include "ctgauss.c"

uint64_t nondet_u64(void);
unsigned int nondet_uint(void);

void harness(void)
{
    __CPROVER_assert(LIMB_BITS == EXPECT_LIMB_BITS, "limb size for this arch");
    uint64_t a0[2] = {nondet_u64(), nondet_u64()}, a1[2] = {nondet_u64(), nondet_u64()};
    unsigned int lg = nondet_uint();
    int64_t out[2];
    int r = ctgauss_pair(a0, a1, lg, out);
    __CPROVER_assert(r == 0 || r == 1, "return is 0 or 1");
}
