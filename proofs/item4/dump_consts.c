/* Prints LN2, ONE and RECIP[0..55] as compiled, most significant limb first. */
#include "ctgauss.c"
#include <stdio.h>
static void p(const limb* a) { for (int i = N256 - 1; i >= 0; i--) printf(LIMB_BITS == 64 ? "%016llx" : "%08llx", (unsigned long long)a[i]); puts(""); }
int main(void) { p(LN2); p(ONE); for (int j = 0; j <= ATANH_TERMS; j++) p(RECIP[j]); printf("%d\n", ATANH_TERMS); return 0; }
