/* ctgauss_from_stream on one 16-byte attempt; the caller wipes its stream copy,
 * then scans dead stack for the attempt's two words. */
#include "ctgauss.h"
#include <stdio.h>
#include <string.h>
#include <stdint.h>
static uint8_t stream[16];
__attribute__((noinline)) static void call(void) { int64_t out[2]; size_t c; ctgauss_from_stream(stream, 16, 40, out, 2, &c); __asm__ volatile("" : : "r"(out) : "memory"); }
__attribute__((noinline)) static int scan(uint64_t pat) {
    volatile unsigned char buf[32768]; int hits = 0;
    for (size_t i = 0; i + 8 <= sizeof(buf); i++) { uint64_t w; memcpy(&w, (const void*)(buf + i), 8); hits += (w == pat); }
    return hits;
}
int main(void)
{
    const uint64_t a0 = 0x2d0be06f09abcdefULL, a1 = 0x1234567890abcdULL;
    for (int j = 0; j < 8; j++) { stream[j] = (uint8_t)(a0 >> (8 * j)); stream[8 + j] = (uint8_t)(a1 >> (8 * j)); }
    call();
    memset(stream, 0, sizeof(stream));
    printf("a0 found %d times, a1 found %d times\n", scan(a0), scan(a1));
    return 0;
}
