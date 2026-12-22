/* Differential test driver: reads an op and hex operands, runs the real static
 * primitive from ctgauss.c at its call-site size, prints the result in hex. */
#include "ctgauss.c"
#include <stdio.h>
#include <stdlib.h>
static void rd(limb* a, int n) { for (int i = 0; i < n; i++) { unsigned long long v; if (scanf("%llx", &v) != 1) exit(1); a[i] = (limb)v; } }
static void wr(const limb* a, int n) { for (int i = 0; i < n; i++) printf("%llx ", (unsigned long long)a[i]); puts(""); }
int main(void)
{
    char op[16];
    printf("%d\n", LIMB_BITS);
    while (scanf("%15s", op) == 1) {
        if (!strcmp(op, "mul")) { limb a[N256], b[N256], r[2 * N256]; rd(a, N256); rd(b, N256); mul(r, a, N256, b, N256); wr(r, 2 * N256); }
        else if (!strcmp(op, "mulnum")) { limb a[N256 + N128], b[NLOG], r[NNUM]; rd(a, N256 + N128); rd(b, NLOG); mul(r, a, N256 + N128, b, NLOG); wr(r, NNUM); }
        else if (!strcmp(op, "mulhi")) { limb a[N256], b[N256], r[N256]; rd(a, N256); rd(b, N256); mul_hi(r, a, b); wr(r, N256); }
        else if (!strcmp(op, "div1")) { limb n[2 * N256], d[N256 + 1], q[2 * N256]; rd(n, 2 * N256); rd(d, N256 + 1); divide(q, n, 2 * N256, d, N256 + 1); wr(q, 2 * N256); }
        else if (!strcmp(op, "div2")) { limb n[NNUM], d[N256 + 1], q[NNUM]; rd(n, NNUM); rd(d, N256 + 1); divide(q, n, NNUM, d, N256 + 1); wr(q, NNUM); }
        else if (!strcmp(op, "isqrt")) { limb r[2 * NROOT], o[NROOT]; rd(r, 2 * NROOT); isqrt(o, r); wr(o, NROOT); }
        else return 2;
    }
    return 0;
}
