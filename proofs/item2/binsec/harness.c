/* Binsec/Rel harness: a0 and a1 are secret globals, lg is fixed at build time (-DLG).
 * memset and memcpy are plain loops, because the analysis starts at main and skips
 * glibc's IFUNC resolution; their sizes are always public in ctgauss. */
#include "ctgauss.h"
#include <stddef.h>
#include <stdlib.h>
uint64_t a0[2], a1[2];
int64_t out[2];
void* memset(void* d, int c, size_t n) { volatile unsigned char* p = d; while (n--) *p++ = (unsigned char)c; return d; }
void* memcpy(void* d, const void* s, size_t n) { unsigned char* p = d; const unsigned char* q = s; while (n--) *p++ = *q++; return d; }
int main(void)
{
    int r = ctgauss_pair(a0, a1, LG, out);
    exit(r);
}
