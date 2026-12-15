/* CBMC: no unsigned wrap anywhere in mul for a 1x1 and a 2x2 limb product,
 * with all inputs symbolic. This is the C-level form of mul_inner_no_dlimb_overflow. */
#include "ctgauss.c"
limb nondet_limb(void);
void h11(void) { limb a[1] = {nondet_limb()}, b[1] = {nondet_limb()}, r[2]; mul(r, a, 1, b, 1); }
void h22(void) { limb a[2] = {nondet_limb(), nondet_limb()}, b[2] = {nondet_limb(), nondet_limb()}, r[4]; mul(r, a, 2, b, 2); }
