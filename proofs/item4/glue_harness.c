/* CBMC harness for the instrumented copies in inst/ (see instrument.py). */
#include VARIANT
limb nondet_limb(void);
int64_t nondet_i64(void);
unsigned int nondet_uint(void);
void h_neglog(void)
{
    limb S[N128], L[NLOG];
    for (int i = 0; i < N128; i++) S[i] = nondet_limb();
    __CPROVER_assume(val(S, N128) != 0 && val(S, N128) < ((bv)1 << 126));
    neg_log(L, S);
}
void h_pair(void)
{
    int64_t out[2];
    ctgauss_pair(nondet_i64(), nondet_i64(), nondet_uint(), out);
}
