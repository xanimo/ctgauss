# ctgauss

constant-time rounded gaussian sampling in c99 with no dependencies. computes one marsaglia polar attempt in integer arithmetic so that no branch, memory index or division depends on the inputs: `-ln(s)` by an atanh series, then `a^2 * (2 sigma^2 - 1/6) * -ln(s) / s` by restoring division and a digit by digit square root. sigma^2 is a power of two up to 2^96.

```c
int ctgauss_pair(int64_t a0, int64_t a1, unsigned int lg_sigma2, int64_t out[2]);
int ctgauss_from_stream(const uint8_t* stream, size_t len, unsigned int lg_sigma2,
                        int64_t* out, size_t n, size_t* consumed);
```

`ctgauss_pair` takes two signed 64-bit integers which are read as x = a * 2^-63, and returns 1 with `out[i] = floor(f * xi + 1/2)` if 0 < x0^2 + x1^2 < 1. `ctgauss_from_stream` reads 16-byte attempts, each two little-endian int64, until n samples are accepted. rejected attempts cost the same as accepted ones but the number of rejections is visible, which is the usual position for rejection sampling from an xof.

the output equals the correctly rounded real value unless that value lies within 2^-127 of a half-integer. that bound is from my own error analysis and has not been machine checked.

```
make check      # 63 vectors generated with mpmath at 256 bits
make ctcheck    # valgrind with both inputs marked undefined
python3 test/check.py ./test/harness 100000 80   # differential test against mpmath
```

limbs are 64 bits on x86_64 and aarch64 and 32 bits elsewhere. an attempt costs about 15us under clang and 25us under gcc on x86_64, and 40us with 32-bit limbs. intermediate values are wiped before return.

what has been checked: 0 mismatches against mpmath on 800k attempts at lg_sigma2 of 0, 14, 40, 80 and 96, valgrind clean under gcc and clang at -O1, -O2, -O3 and -Os for both limb sizes, the same instruction count for 12 different inputs. what has not: no formal proof of the error bound, no power or em analysis, no compiler other than gcc 13 and clang 18. `mask_of` holds an empty asm statement as a value barrier since clang otherwise turns the mask selects into branches, so recheck with `make ctcheck` on any new compiler.

mit licensed.
