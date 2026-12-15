# ctgauss

constant-time rounded gaussian sampling in c99 with no dependencies. computes one marsaglia polar attempt in integer arithmetic so that no branch, memory index or division depends on the inputs: `-ln(s)` by an atanh series, then `a^2 * (2 sigma^2 - 1/6) * -ln(s) / s` by restoring division and a digit by digit square root. sigma^2 is a power of two up to 2^96.

```c
int ctgauss_pair(int64_t a0, int64_t a1, unsigned int lg_sigma2, int64_t out[2]);
int ctgauss_from_stream(const uint8_t* stream, size_t len, unsigned int lg_sigma2,
                        int64_t* out, size_t n, size_t* consumed);
```

`ctgauss_pair` takes two signed 64-bit integers which are read as x = a * 2^-63, and returns 1 with `out[i] = floor(f * xi + 1/2)` if 0 < x0^2 + x1^2 < 1. `ctgauss_from_stream` reads 16-byte attempts, each two little-endian int64, until n samples are accepted. rejected attempts cost the same as accepted ones but the number of rejections is visible, which is the usual position for rejection sampling from an xof.

the output equals the correctly rounded real value unless that value lies within 2^-128 + 2^-149 of a half-integer. that bound is proved in lean 4 with mathlib, from the integer facts about the c code that cbmc checks; the old figure of 2^-127 was loose but not wrong. the proofs and the scripts that rerun them are in `proofs/`.

```
make check      # 63 vectors generated with mpmath at 256 bits
make ctcheck    # valgrind with both inputs marked undefined
python3 test/check.py ./test/harness 100000 80   # differential test against mpmath
```

limbs are 64 bits on x86_64 and aarch64 and 32 bits elsewhere. an attempt costs about 15us under clang and 25us under gcc on x86_64, and 40us with 32-bit limbs. the arrays holding the inputs and intermediate values are wiped before return; values the compiler keeps only in registers or spills on its own are not.

what has been checked, on the code at this commit: memory safety and the absence of undefined behaviour with cbmc 6.4.1 for both limb sizes; constant time on the compiled binaries with binsec/rel 0.11.3 for gcc 13 and clang 18 at -O1, -O2, -O3, -Os and -O2 -march=x86-64-v3, both limb sizes, every lg_sigma2, except gcc -O2 -march=x86-64-v3 with 32-bit limbs, which emits vpmaskmovd and which binsec cannot decode; exactness of the integer primitives with cbmc, z3 and cvc5; the error bound in lean 4 with mathlib. 0 mismatches against mpmath on 800k attempts at lg_sigma2 of 0, 14, 40, 80 and 96. what has not: no power or em analysis, no compiler other than gcc 13 and clang 18, and the functional proofs trust the compiler. `mask_of` holds an empty asm statement as a value barrier since clang otherwise turns the mask selects into branches, so recheck with `make ctcheck` on any new compiler.

mit licensed.
