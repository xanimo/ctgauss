# ctgauss audit: items 1 to 4, complete pass

## rerun on 128-bit inputs

everything below this section describes the 64-bit code. the scripts were ported to the 128-bit code (s below 2^254, exponent up to 254, m = M / 2^256 with M the shifted S or twice it, both divides with a 257-bit divisor) and rerun, and RERUN_WIDE.txt is their output.

- item 1: 0 of 595 properties fail for ctgauss_pair on each of the three targets, cutting the 704-iteration divide loop fails, 0 of 483 for ctgauss_from_stream with a successful call reachable. the stream no longer casts to int64_t, so the conversion check reports nothing.
- item 2: 1940 of 1940 barrier builds secure, 0 unknown solver queries. the stream harness is insecure by its one acceptance branch on all 20. without the barrier gcc is secure on all 10, clang is insecure at -O1 and -Os, secure at -O2 and -O2 -march=x86-64-v3, and did not finish in 600 seconds at -O3.
- item 3: the linear primitives at the new call-site sizes pass with every mutant failing, the 16 VCs are proved by z3 and unsat in cvc5, 0 mismatches in 120000 operations at each limb size, and the divide and isqrt loop bodies meet their transition relations.
- item 4: the six glue checks pass and the eight mutants fail, the 25 lemmas of error_bound.py are proved with delta_L in (-234, 4), and the measured delta_L is in [-229.91, 3.04] over 20000 values of S. the lean theorem builds with e up to 254 and |L - (-ln s) 2^256| < 288, which gives 2^-128 + 2^-148 (item4/lean/BUILD_LOG_WIDE.txt). the python copy of the lean model agrees with the c on 200000 cases at each limb size.

not rerun: findings/ and item2's trace comparison and instruction scan.

audited xanimo/ctgauss at e3838c92552895251b17bde52d019071904b2014. after the fixes below, everything was rerun on the fixed tree, which is e3838c9 plus three commits: the first wipes the input copy, the second zeroes written samples on stream failure and the third updates the README and header text. the whole run is `./run_all.sh /path/to/ctgauss`, and SETUP.md lists how each tool was installed.

in short:

- item 1 is proven.
- item 2 is proven by Binsec/Rel for 19 of the 20 builds of the real code (with the barrier), at every public lg, with negative controls. the remaining one, gcc -O2 -march=x86-64-v3 with 32-bit limbs, hits an AVX2 instruction Binsec cannot decode and is covered only by the valgrind evidence.
- item 3 is proven, with one loop linked by hand. the linear primitives are proven on the real C at every call-site size. mul, mul_hi, divide and isqrt are proven by inductive verification conditions (VCs), and the per-iteration step of the real divide and isqrt loops is machine-checked against those VCs' transition relations. the one loop whose transcription into its VCs is checked only by reading, mutation and testing is mul's three-statement inner loop.
- item 4 is proven in Lean 4 with Mathlib from the CBMC-checked integer facts and a model of the series loop that is linked to the C by hand, with no axioms beyond Lean's standard three. the provable bound is 2^-128 + 2^-149, against the README's 2^-127.

two bugs were found and fixed: the inputs were never wiped, and a failed stream call left accepted samples in out.

## tools

- cbmc, goto-cc and goto-instrument 6.4.1, for items 1 and 3 and the item 4 glue.
- binsec 0.11.3 (checkct, relational symbolic execution) on OCaml 4.14.2 with unisim_archisec 0.0.14, using bitwuzla 0.11.1, for item 2.
- lean 4.37.0-rc2 with mathlib 55067106, for item 4.
- z3 5.5.0.0 and cvc5 1.5.0, for the item 3 VCs and the item 4 cross-check.
- valgrind 3.22.0, for the item 2 cross-check and the findings.
- gcc 13.3.0 and clang 18.1.3 produced the binaries under test.

## item 1: memory safety and no undefined behaviour

status: proven, on the fixed code.

- ctgauss_pair: CBMC, all a0, a1 and lg_sigma2, with full unwinding plus unwinding assertions, and bounds, pointer, overflow, shift and division checks. it ran with 64-bit limbs on LP64, 32-bit limbs on LP64, and 32-bit limbs on ILP32: 0 of 572 properties fail in each.
- negative control: cutting the 576-iteration loop must fail, and it does.
- ctgauss_from_stream: proven for every len below 2^40 and every n below 2^36, with loop contracts (invariant, assigns, decreases) that are generated onto the source by item1/make_contracts.py. 0 of 472 properties fail. a vacuity check shows a successful call is reachable.

assumptions and remarks:

- CBMC's memset and memcpy models.
- the empty asm in mask_of is treated as a no-op, which a probe confirmed.
- the ILP32 run used the x86_64 glibc headers.
- two conversions are implementation-defined, not undefined.

## item 2: constant time on the binary

status: proven for 19 of the 20 barrier builds; one is not covered (below).

item2/binsec/run_binsec.sh builds:

- gcc and clang, at -O1, -O2, -O3, -Os and -O2 -march=x86-64-v3
- 64-bit and 32-bit limbs
- with and without the asm barrier

it links each against a harness with a0 and a1 as secret globals and lg fixed, then runs `binsec -sse -checkct`. relational symbolic execution checks every conditional jump and every memory address for dependence on the secrets.

the script fixes `fs_base` and `df` to concrete values. otherwise the stack-protector canary load and gcc's `rep stos` make Binsec give up with unknowns. the ABI guarantees DF = 0, and the canary is public. the harness supplies plain memset and memcpy, because the analysis starts at main and skips glibc's IFUNC setup; ctgauss calls them with public sizes only.

```
barrier on, every lg in 0..96:
  gcc  -O1 -O2 -O3 -Os, both limb sizes; -O2 -march=x86-64-v3, 64-bit limbs   : 97/97 secure each
  clang -O1 -O2 -O3 -Os -O2 -march=x86-64-v3, both limb sizes                 : 97/97 secure each
  gcc -O2 -march=x86-64-v3, 32-bit limbs                                      : unknown, path cut at
      vpmaskmovd (an AVX2 masked load Binsec's decoder lacks); all checks before the cut pass
  in all: 1843 of 1940 runs secure, 97 unknown (that one build), 0 insecure; 0 unknown solver
  queries; 54.7 million control-flow and 193 million memory-address checks passed
barrier off, lg 40:
  gcc, 9 builds secure, and the -march 32-bit build unknown as above
  clang, 8 of 10 insecure with proven leaks (e.g. clang -O2, 64-bit limbs: six je in the
  normalising shift of neg_log); clang -O2 and -O2 -march with 32-bit limbs happen to be
  secure. clang -Os with 32-bit limbs explodes into paths and was interrupted after 613 s
  with one leak already proven
stream harness (one secret 16-byte attempt):
  19 builds insecure with exactly one flagged instruction each, in every case the jump on
  ctgauss_pair's return value, i.e. the documented, public accept test; the 20th is the
  vpmaskmovd build
```

the unknown build has two vpmaskmovd, both in ctgauss_pair from the loop of `shl` at src/ctgauss.c:125-126. both masks are constants loaded from .rodata and both addresses are rsp-relative, so neither depends on the inputs. valgrind exits 0 on that build. the commands and output are in item2/vpmaskmovd.txt.

a typical secure run is gcc -O2, 64-bit limbs, lg 40:

```
[checkct:result] Program status is : secure (0.894)
[checkct:info] 1 visited path covering 1308 instructions
[checkct:info] 23442 / 23442 control flow checks pass
[checkct:info] 86709 / 86709 memory access checks pass
```

the barrier is needed for clang 18 and not for gcc 13. it is sufficient on every configuration checked. Binsec and memcheck agree on every barrier-off build.

assumptions:

- checkct's leakage model covers control flow and memory addresses. its experimental multiplication and division checks were off, because mul, imul and mulx on secret operands are intrinsic to the design. their constant latency on the target cores is assumed, and the object scan finds no div, sqrt or bit-scan instructions.
- the harness is compiled separately, at -O1. it is not under test.
- caches beyond addresses, power and EM are out of scope.

the valgrind evidence from the first pass also holds on the fixed code. 20/20 barrier builds are memcheck-clean on 1386 inputs, 8/10 barrier-off builds report, all 40 builds give identical outputs, and the full-trace comparison is in item2/traces.

## item 3: exactness of the integer primitives

status: proven, except that mul's inner-loop transcription is checked by reading, mutation and testing rather than by a tool.

- add, sub, shl, shl_in, negate, select_limbs, bits_at, mask_of and nonzero: CBMC, bit-precise, on the real functions, for all inputs, at every size and aliasing pattern the code uses, with both limb widths. 14 mutated specs all fail.
- mul, mul_hi, divide and isqrt: 16 inductive VCs over symbolic limb base, length and position, proven by Z3 and rechecked by cvc5. six seeded bugs give counterexamples.
- the link from those VCs to the C code:
  - CBMC loop contracts on the real divide and isqrt loops (item3/run_steps.sh) show that one arbitrary iteration, from any state, satisfies exactly the transition relation the VCs assume. this was checked at both call sites of divide and with both limb widths; mutants fail.
  - CBMC on the real divide loop, with each comparison bit left free, shows the q stores assemble Σ ge_i 2^i at both call sites.
  - CBMC --unsigned-overflow-check shows no dlimb wrap in the real mul.
- differential test against Python integers: 240,000 operations, 0 mismatches.

what remains is reading, not proof. the three-statement inner loop of mul is transcribed into the VCs by hand. it is checked by mutation and differential testing.

## item 4: the error bound

status: proven in Lean. the plain write-up is ERROR_ANALYSIS.md.

the end theorem is in item4/lean/Ctgauss/Main.lean:

```
theorem ctgauss_pair_correct (S sq M e lg : ℕ) ... :
  0 ≤ Lz ∧ q < 2 ^ 384 ∧ R < 2 ^ 190 ∧
    ((∀ h : ℤ, (1 / 2 ^ 128 + 1 / 2 ^ 149 : ℝ) ≤ |u - (h + 1 / 2)|) →
      (((R + 2 ^ 127) / 2 ^ 128 : ℕ) : ℤ) = ⌊u + 1 / 2⌋ ∧
        -(((R + 2 ^ 127 - 1) / 2 ^ 128 : ℕ) : ℤ) = ⌊-u + 1 / 2⌋)

'Ctgauss.ctgauss_pair_correct' depends on axioms: [propext, Classical.choice, Quot.sound]
```

its hypotheses are the integer facts that CBMC (item4/inst, both limb widths, eight mutants failing) and item 3 establish. the series between them (z, w, the Horner loop, t and A) is the lean model Aof, which CBMC does not tie to the C since back.c havocs A. item4/model_diff.py runs a python copy of the model against the C: 200,000 inputs, 0 mismatches at both limb widths. everything analytic is proved from Mathlib's log series. that includes LN2 = floor(ln 2 * 2^256), done by an exact 85-term rational bracket inside the proof.

the Z3 and cvc5 lemma chain from the first pass remains as a second check. it is tighter, at 2^-128 + 2^-150, but rests on axioms. the measured δ_L on the real neg_log, [-114.05, 2.92] ulp over 20,000 values of S, sits inside both proofs' bounds.

the README's 2^-127 is true. 2^-128 + 2^-149 is what the Lean proof gives.

## bugs fixed

1. inputs left on the stack. ctgauss_pair copied a0 and a1 into a `const uint64_t in[2]` that was never wiped. after return, both values sat in dead stack in 10 of 16 builds, and in the stream path under gcc -O2. reproducer: findings/run_residue.sh. after the fix there are 0 hits in all 16 builds, for a0, a1, |a0| and both words of each square, and none in the stream path.
2. a failed stream call kept samples. when the stream ran out, ctgauss_from_stream returned 0 but left the samples it had accepted in out, and left *consumed unwritten. now it zeroes them and reports the bytes read. a new test in test_ctgauss.c fails before the fix and passes after. the RECIP comment now says entry 0 is unused.
3. README and header text. they now give the proven bound and say which arrays are wiped.

not changed: the two implementation-defined int64 conversions, which gcc and clang define as modular.

## every assumption, in one place

- C semantics as CBMC models them.
- the compiler, from source to binary, for items 1, 3 and 4. item 2 checks constant time on the binaries only.
- Binsec's x86-64 semantics, checkct's leakage model, and constant-latency multiply.
- the harness setup: concrete fs_base, DF = 0, harness memset and memcpy.
- the mul inner-loop transcription (item 3).
- the series transcription into the lean model (item 4).
- Lean's kernel and Mathlib, and Z3, cvc5 and Bitwuzla where they are used.
- the item 1 stream proof is for len < 2^40 and n < 2^36.
- the ILP32 run used the host glibc headers.
- not covered: gcc -O2 -march=x86-64-v3 with 32-bit limbs under Binsec; other compilers; power and EM.
