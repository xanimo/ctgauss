/* Model of ctgauss_pair for the stream proof. The pair proof shows the real
 * function writes nothing outside out[0..2) and its own locals. */
#include <stdint.h>
int nondet_int(void);
int64_t nondet_i64(void);
int ctgauss_pair(const uint64_t a0[2], const uint64_t a1[2], unsigned int lg_sigma2, int64_t out[2])
{
    (void)lg_sigma2;
    __CPROVER_assert(__CPROVER_r_ok(a0, 2 * sizeof(uint64_t)) && __CPROVER_r_ok(a1, 2 * sizeof(uint64_t)), "pair: inputs have 2 readable words");
    __CPROVER_assert(__CPROVER_w_ok(out, 2 * sizeof(int64_t)), "pair: out has 2 writable elements");
    out[0] = nondet_i64();
    out[1] = nondet_i64();
    int r = nondet_int();
    __CPROVER_assume(r == 0 || r == 1);
    return r;
}
