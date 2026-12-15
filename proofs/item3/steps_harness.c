#include "steps.c"
limb nondet_limb(void);
void d1(void) { limb num[2 * N256], den[N256 + 1], q[2 * N256];
  for (int i = 0; i < 2 * N256; i++) num[i] = nondet_limb(); for (int i = 0; i <= N256; i++) den[i] = nondet_limb();
  divide(q, num, 2 * N256, den, N256 + 1); }
void d2(void) { limb num[NNUM], den[N128 + 1], q[NNUM];
  for (int i = 0; i < NNUM; i++) num[i] = nondet_limb(); for (int i = 0; i <= N128; i++) den[i] = nondet_limb();
  divide(q, num, NNUM, den, N128 + 1); }
void s1(void) { limb rad[2 * NROOT], root[NROOT];
  for (int i = 0; i < 2 * NROOT; i++) rad[i] = nondet_limb();
  isqrt(root, rad); }
