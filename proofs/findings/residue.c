/* Calls ctgauss_pair with a distinctive a0, then scans the dead stack area the
 * call used for the 8 bytes of a0 (and of -a0, i.e. its magnitude when negative). */
#include "ctgauss.h"
#include <stdio.h>
#include <string.h>
#include <stdint.h>
__attribute__((noinline)) static void call(int64_t a0, int64_t a1) { int64_t v[2]; ctgauss_pair(a0, a1, 40, v); __asm__ volatile("" : : "r"(v) : "memory"); }
__attribute__((noinline)) static int scan(uint64_t pat) {
    volatile unsigned char buf[32768];          /* overlaps the frames call() just used */
    int hits = 0;
    for (size_t i = 0; i + 8 <= sizeof(buf); i++) { uint64_t w; memcpy(&w, (const void*)(buf + i), 8); hits += (w == pat); }
    return hits;
}
int main(void)
{
    const int64_t a0 = (int64_t)0x5a17c0de13579bdfULL >> 1, a1 = 0x1234567890abcdLL;  /* accepted pair */
    call(a0, a1);
    printf("a0 found %d times, a1 found %d times in dead stack after return\n", scan((uint64_t)a0), scan((uint64_t)a1));
    return 0;
}
