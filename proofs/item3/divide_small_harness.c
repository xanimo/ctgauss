/* CBMC: the real divide() at nn = nd = 1 with 32-bit limbs, all inputs: q == num / den.
 * This exercises the C loop itself, including the q bit stores, at one size. */
#include "ctgauss.c"
limb nondet_limb(void);
void h_div11(void)
{
    limb num[1] = {nondet_limb()}, den[1] = {nondet_limb()}, q[1];
    __CPROVER_assume(den[0] != 0 && (den[0] >> (LIMB_BITS - 1)) == 0);
    divide(q, num, 1, den, 1);
    __CPROVER_assert(q[0] == num[0] / den[0], "divide exact at nn = nd = 1");
}
void h_div21(void)
{
    limb num[2] = {nondet_limb(), nondet_limb()}, den[1] = {nondet_limb()}, q[2];
    __CPROVER_assume(den[0] != 0 && (den[0] >> (LIMB_BITS - 1)) == 0 && (den[0] >> 12) == 0);
    divide(q, num, 2, den, 1);
    dlimb n = (dlimb)num[1] << LIMB_BITS | num[0], qq = (dlimb)q[1] << LIMB_BITS | q[0];
    __CPROVER_assert(qq == n / den[0], "divide exact at nn = 2, nd = 1 (den < 2^12)");
}
