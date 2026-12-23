/* Calls ctgauss_pair (or with -DSTREAM ctgauss_from_stream) on an accepted pair with
 * a0 < 0, then scans the dead stack the call used for the 64-bit words of a0, a1,
 * |a0|, a0^2 and a1^2. The caller's own copies are static and wiped before the scan. */
#include "ctgauss.h"
#include <stdio.h>
#include <string.h>
#include <stdint.h>
typedef unsigned __int128 u128;
static uint64_t a[4];
static uint8_t stream[32];
__attribute__((noinline)) static void call(void)
{
    int64_t v[2];
#ifdef STREAM
    size_t c;
    ctgauss_from_stream(stream, 32, 40, v, 2, &c);
#else
    ctgauss_pair(a, a + 2, 40, v);
#endif
    __asm__ volatile("" : : "r"(v) : "memory");
}
__attribute__((noinline)) static int scan(uint64_t pat)
{
    volatile unsigned char buf[65536]; /* overlaps the frames call() just used */
    int hits = 0;
    for (size_t i = 0; i + 8 <= sizeof(buf); i++) { uint64_t w; memcpy(&w, (const void*)(buf + i), 8); hits += (w == pat); }
    return hits;
}
/* 256-bit square of a 128-bit magnitude, as four words */
static void square(uint64_t r[4], u128 m)
{
    const uint64_t lo = (uint64_t)m, hi = (uint64_t)(m >> 64);
    const u128 ll = (u128)lo * lo, lh = (u128)lo * hi, hh = (u128)hi * hi;
    u128 t = (ll >> 64) + (uint64_t)lh + (uint64_t)lh;
    r[0] = (uint64_t)ll; r[1] = (uint64_t)t;
    t = (t >> 64) + (lh >> 64) + (lh >> 64) + (uint64_t)hh;
    r[2] = (uint64_t)t; r[3] = (uint64_t)((t >> 64) + (hh >> 64));
}
int main(void)
{
    const u128 m0 = ((u128)0x2d0be06f09abcdefULL << 64) | 0x5a17c0de13579bdfULL;
    const u128 x0 = (u128)0 - m0, x1 = ((u128)0x001234567890abcdULL << 64) | 0x0fedcba987654321ULL;
    uint64_t pat[16], s[4];
    pat[0] = (uint64_t)x0; pat[1] = (uint64_t)(x0 >> 64); pat[2] = (uint64_t)x1; pat[3] = (uint64_t)(x1 >> 64);
    pat[4] = (uint64_t)m0; pat[5] = (uint64_t)(m0 >> 64);
    square(s, m0); memcpy(pat + 6, s, sizeof(s));
    square(s, x1); memcpy(pat + 10, s, sizeof(s));
    memcpy(a, pat, sizeof(a));
    for (int j = 0; j < 32; j++) stream[j] = (uint8_t)(a[j >> 3] >> (8 * (j & 7)));
    call();
    memset(a, 0, sizeof(a));
    memset(stream, 0, sizeof(stream));
    int hits = 0;
    for (int i = 0; i < 14; i++) hits += scan(pat[i]);
    printf("%d hits over 14 words\n", hits);
    return 0;
}
