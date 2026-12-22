/* CBMC harness for the instrumented copies in inst/ (see instrument.py). */
#include VARIANT
limb nondet_limb(void);
uint64_t nondet_u64(void);
unsigned int nondet_uint(void);
void h_neglog(void)
{
    limb S[N256], L[NLOG];
    for (int i = 0; i < N256; i++) S[i] = nondet_limb();
    __CPROVER_assume(val(S, N256) != 0 && val(S, N256) < ((bv)1 << 254));
    neg_log(L, S);
}
void h_pair(void)
{
    int64_t out[2];
    uint64_t a0[2] = {nondet_u64(), nondet_u64()}, a1[2] = {nondet_u64(), nondet_u64()};
    ctgauss_pair(a0, a1, nondet_uint(), out);
}
