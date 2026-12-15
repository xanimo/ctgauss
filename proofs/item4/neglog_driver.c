/* Prints neg_log(S) for each S (hex, below 2^126) read from stdin. */
#include "ctgauss.c"
#include <stdio.h>
int main(void)
{
    char buf[64];
    while (scanf("%63s", buf) == 1) {
        unsigned __int128 v = 0;
        for (char* p = buf; *p; p++) v = v * 16 + (unsigned)(*p <= '9' ? *p - '0' : *p - 'a' + 10);
        limb S[N128], L[NLOG];
        for (int i = 0; i < N128; i++) S[i] = (limb)(v >> (i * LIMB_BITS));
        neg_log(L, S);
        for (int i = NLOG - 1; i >= 0; i--) printf(LIMB_BITS == 64 ? "%016llx" : "%08llx", (unsigned long long)L[i]);
        puts("");
    }
    return 0;
}
