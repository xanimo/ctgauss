/* Binsec/Rel harness for ctgauss_from_stream: one 32-byte secret attempt, n = 2.
 * The branch on acceptance (rejections are visible) is the documented leak. */
#include "ctgauss.h"
#include <stddef.h>
#include <stdlib.h>
uint8_t stream[32];
int64_t out[2];
void* memset(void* d, int c, size_t n) { volatile unsigned char* p = d; while (n--) *p++ = (unsigned char)c; return d; }
void* memcpy(void* d, const void* s, size_t n) { unsigned char* p = d; const unsigned char* q = s; while (n--) *p++ = *q++; return d; }
int main(void)
{
    size_t c;
    int r = ctgauss_from_stream(stream, 32, LG, out, 2, &c);
    exit(r);
}
