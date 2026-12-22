/* Prints neg_log(S) for each S (hex, below 2^254) read from stdin. */
#include "ctgauss.c"
#include <stdio.h>
int main(void)
{
    char buf[80];
    while (scanf("%79s", buf) == 1) {
        limb S[N256], L[NLOG];
        memset(S, 0, sizeof(S));
        for (char* p = buf; *p; p++) shl_in(S, N256, 2, 0), shl_in(S, N256, 2, 0), S[0] |= (limb)(*p <= '9' ? *p - '0' : *p - 'a' + 10);
        neg_log(L, S);
        for (int i = NLOG - 1; i >= 0; i--) printf(LIMB_BITS == 64 ? "%016llx" : "%08llx", (unsigned long long)L[i]);
        puts("");
    }
    return 0;
}
