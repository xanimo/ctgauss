/* Calls ctgauss_pair with a negative a0 and a positive a1, then scans dead stack
 * for a0, a1, |a0|, and the 64-bit words of a0^2 and a1^2. */
#include "ctgauss.h"
#include <stdio.h>
#include <string.h>
#include <stdint.h>
__attribute__((noinline)) static void call(int64_t a0, int64_t a1) { int64_t v[2]; ctgauss_pair(a0, a1, 40, v); __asm__ volatile("" : : "r"(v) : "memory"); }
__attribute__((noinline)) static int scan(uint64_t pat) {
    volatile unsigned char buf[32768]; int hits = 0;
    for (size_t i = 0; i + 8 <= sizeof(buf); i++) { uint64_t w; memcpy(&w, (const void*)(buf + i), 8); hits += (w == pat); }
    return hits;
}
int main(void)
{
    const int64_t a0 = -0x2d0be06f09abcdefLL, a1 = 0x1234567890abcdLL;
    const uint64_t m0 = (uint64_t)0 - (uint64_t)a0;
    const unsigned __int128 s0 = (unsigned __int128)m0 * m0, s1 = (unsigned __int128)(uint64_t)a1 * (uint64_t)a1;
    call(a0, a1);
    printf("a0 %d a1 %d |a0| %d sq0.lo %d sq0.hi %d sq1.lo %d sq1.hi %d\n", scan((uint64_t)a0), scan((uint64_t)a1), scan(m0),
           scan((uint64_t)s0), scan((uint64_t)(s0 >> 64)), scan((uint64_t)s1), scan((uint64_t)(s1 >> 64)));
    return 0;
}
