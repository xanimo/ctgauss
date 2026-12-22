# ctgauss

constant-time rounded gaussian sampling in c99 with no dependencies. computes one marsaglia polar attempt in integer arithmetic so that no branch, memory index or division depends on the inputs: `-ln(s)` by an atanh series, then `a^2 * (2 sigma^2 - 1/6) * -ln(s) / s` by restoring division and a digit by digit square root. sigma^2 is a power of two up to 2^96.

```c
int ctgauss_pair(const uint64_t a0[2], const uint64_t a1[2], unsigned int lg_sigma2, int64_t out[2]);
int ctgauss_from_stream(const uint8_t* stream, size_t len, unsigned int lg_sigma2,
                        int64_t* out, size_t n, size_t* consumed);
```

`ctgauss_pair` takes two signed 128-bit integers, each as two little-endian 64-bit words, which are read as x = a * 2^-127, and returns 1 with `out[i] = floor(f * xi + 1/2)` if 0 < x0^2 + x1^2 < 1. `ctgauss_from_stream` reads 32-byte attempts, each two little-endian 128-bit integers, until n samples are accepted. the inputs were 64 bits each up to f243bc3. the order 2 renyi divergence of an output pair from two rounded gaussians falls with the square of the grid spacing, and at 64 bits a bound on it over 2^30 pairs at sigma^2 = 2^41 comes to 2^-13 in statistical distance. rejected attempts cost the same as accepted ones but the number of rejections is visible, which is the usual position for rejection sampling from an xof.

the output equals the correctly rounded real value unless that value lies within 2^-128 + 2^-148 of a half-integer. that bound is proved in lean 4 with mathlib from the integer facts about the c code that cbmc checks. with 64-bit inputs it was 2^-149: the exponent of s now reaches 254 where it reached 126, so the logarithm is within 288 * 2^-256 where it was within 160 * 2^-256. the proofs and the scripts that rerun them are in `proofs/`, and `proofs/RERUN_WIDE.txt` is their output on this code.

```
make check      # 66 vectors generated with mpmath at 640 bits
make ctcheck    # valgrind with both inputs marked undefined
python3 test/check.py ./test/harness 100000 80   # differential test against mpmath
```

limbs are 64 bits on x86_64 and aarch64 and 32 bits elsewhere. an attempt costs about 37us under gcc on x86_64 and 60us with 32-bit limbs, against 25 and 40 with 64-bit inputs. the arrays holding the intermediate values are wiped before return; values the compiler keeps only in registers or spills on its own are not.

what has been checked, on the code at this commit: memory safety and the absence of undefined behaviour with cbmc 6.4.1 for both limb sizes; constant time on the compiled binaries with binsec/rel 0.11.3 for gcc 13 and clang 18 at -O1, -O2, -O3, -Os and -O2 -march=x86-64-v3, both limb sizes, every lg_sigma2, 1940 of 1940 runs; exactness of the integer primitives with cbmc, z3 and cvc5; the error bound in lean 4 with mathlib. valgrind with the inputs undefined reports nothing for those twenty builds. 0 mismatches against mpmath on 1M attempts at lg_sigma2 of 0, 12, 14, 40, 41, 80 and 96. what has not: no power or em analysis, no compiler other than gcc 13 and clang 18, and the functional proofs trust the compiler. `REPORT.md` and `ERROR_ANALYSIS.md` in `proofs/` were written for the 64-bit code and keep its constants. `mask_of` and `nonzero` hold an empty asm statement as a value barrier, since clang otherwise turns the mask selects into branches and the zero test into a movmskps that binsec cannot decode, so recheck with `make ctcheck` on any new compiler.

mit licensed.
