/* CBMC harness for ctgauss_from_stream with loop contracts: any len and n below
 * the object-size limits, NULL or valid stream, out and consumed. ctgauss_pair
 * is replaced by pair_stub.c, justified by the pair proof. */
#define STREAM_PROOF
#include "ctgauss_contracts.c"
#include "pair_stub.c"
#include <stdlib.h>

size_t nondet_size(void);
unsigned int nondet_uint(void);
_Bool nondet_bool(void);

void harness(void)
{
    size_t len = nondet_size(), n = nondet_size();
    __CPROVER_assume(len < ((size_t)1 << 40) && n < ((size_t)1 << 36));
    const uint8_t* stream = nondet_bool() ? NULL : malloc(len);
    int64_t* out = nondet_bool() ? NULL : malloc(n * sizeof(int64_t));
    size_t consumed_obj;
    size_t* consumed = nondet_bool() ? NULL : &consumed_obj;
    int r = ctgauss_from_stream(stream, len, nondet_uint(), out, n, consumed);
    __CPROVER_assert(r == 0 || r == 1, "return is 0 or 1");
#ifdef VACUITY
    __CPROVER_assert(!(r && out && n >= 4 && consumed), "vacuity: a successful 4-sample call is reachable (expect FAILURE)");
#endif
    if (r && consumed) __CPROVER_assert(consumed_obj <= len && consumed_obj % 32 == 0, "consumed in range");
}
