/* Copyright (c) 2026 xanimo
 * Distributed under the MIT software license, see the accompanying
 * file LICENSE or http://www.opensource.org/licenses/mit-license.php. */

#include "ctgauss.h"

#include <stdio.h>
#include <string.h>

struct vector {
    unsigned int lg_sigma2;
    uint64_t a0[2], a1[2];
    int accept;
    int64_t v0, v1;
};

static const struct vector VECTORS[] = {
#include "vectors.h"
};

#define NVEC (sizeof(VECTORS) / sizeof(VECTORS[0]))

static int failures;
#define CHECK(cond)                                              \
    do {                                                         \
        if (!(cond)) {                                           \
            printf("FAILED %s:%d: %s\n", __FILE__, __LINE__, #cond); \
            failures++;                                          \
        }                                                        \
    } while (0)

int main(void)
{
    uint8_t stream[32 * NVEC];
    int64_t expected[2 * NVEC], out[2 * NVEC + 2];
    size_t slen = 0, n = 0, consumed = 0, pairs = 0;

    for (size_t i = 0; i < NVEC; i++) {
        const struct vector* v = &VECTORS[i];
        int64_t got[2] = {1, 1};
        const int ok = ctgauss_pair(v->a0, v->a1, v->lg_sigma2, got);
        if (ok == v->accept && got[0] == v->v0 && got[1] == v->v1) pairs++;

        if (v->lg_sigma2 != 40) continue;
        const uint64_t a[4] = {v->a0[0], v->a0[1], v->a1[0], v->a1[1]};
        for (int j = 0; j < 32; j++)
            stream[slen++] = (uint8_t)(a[j >> 3] >> (8 * (j & 7)));
        if (!v->accept) continue;
        expected[n++] = v->v0;
        expected[n++] = v->v1;
    }
    CHECK(pairs == NVEC);

    CHECK(ctgauss_from_stream(stream, slen, 40, out, n, &consumed));
    CHECK(memcmp(out, expected, n * sizeof(out[0])) == 0);
    CHECK(consumed == slen);

    /* one more pair than the stream holds, an odd count, an oversized sigma and null pointers */
    CHECK(!ctgauss_from_stream(stream, slen, 40, out, n + 2, NULL));
    /* running out zeroes what was written and reports the bytes read */
    size_t k;
    consumed = 0;
    CHECK(!ctgauss_from_stream(stream, slen, 40, out, n + 2, &consumed));
    for (k = 0; k < n && out[k] == 0; k++) {}
    CHECK(k == n && consumed == slen);
    CHECK(!ctgauss_from_stream(stream, slen, 40, out, 3, NULL));
    CHECK(!ctgauss_from_stream(stream, slen, CTGAUSS_MAX_LG_SIGMA2 + 1, out, 2, NULL));
    CHECK(!ctgauss_from_stream(NULL, slen, 40, out, 2, NULL));
    CHECK(!ctgauss_from_stream(stream, slen, 40, NULL, 2, NULL));
    out[0] = out[1] = 1;
    CHECK(!ctgauss_pair(VECTORS[0].a0, VECTORS[0].a1, CTGAUSS_MAX_LG_SIGMA2 + 1, out) && out[0] == 0 && out[1] == 0);

    printf("%zu/%zu vectors, %d failures\n", pairs, (size_t)NVEC, failures);
    return failures != 0;
}
