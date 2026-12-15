#include "qbits.c"
void h1(void) { limb num[2 * N256], den[N256 + 1], q[2 * N256];
  for (int i = 0; i < 2 * N256; i++) num[i] = nondet_limb(); for (int i = 0; i <= N256; i++) den[i] = nondet_limb();
  divide(q, num, 2 * N256, den, N256 + 1); }
void h2(void) { limb num[NNUM], den[N128 + 1], q[NNUM];
  for (int i = 0; i < NNUM; i++) num[i] = nondet_limb(); for (int i = 0; i <= N128; i++) den[i] = nondet_limb();
  divide(q, num, NNUM, den, N128 + 1); }
