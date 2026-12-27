# ctgauss audit: items 1 to 4, complete pass

this describes xanimo/ctgauss at 9a0efab, which takes 128-bit inputs. the audit was first done on the 64-bit code at e3838c9, where it found the two bugs listed under "bugs fixed", and every script was then ported to the 128-bit code and rerun. RERUN_WIDE.txt is the output of items 1, 3 and 4. the whole run is `./run_all.sh /path/to/ctgauss`, and SETUP.md lists how each tool was installed.

in short:

- item 1 is proven.
- item 2 is proven by Binsec/Rel for all 20 builds of the real code (with the barriers), at every public lg, with negative controls.
- item 3 is proven, with one loop linked by hand. the linear primitives are proven on the real C at every call-site size. mul, mul_hi, divide and isqrt are proven by inductive verification conditions (VCs), and the per-iteration step of the real divide and isqrt loops is machine-checked against those VCs' transition relations. the one loop whose transcription into its VCs is checked only by reading, mutation and testing is mul's three-statement inner loop.
- item 4 is proven in Lean 4 with Mathlib from the CBMC-checked integer facts and a model of the series loop that is linked to the C by hand, with no axioms beyond Lean's standard three. the bound is 2^-128 + 2^-148.

## tools

- cbmc, goto-cc and goto-instrument 6.4.1, for items 1 and 3 and the item 4 glue.
- binsec 0.11.3 (checkct, relational symbolic execution) on OCaml 4.14.2 with unisim_archisec 0.0.14, using bitwuzla 0.11.1, for item 2.
- lean 4.37.0-rc2 with mathlib 55067106, for item 4.
- z3 5.5.0.0 and cvc5 1.5.0, for the item 3 VCs and the item 4 cross-check.
- valgrind 3.22.0, for the item 2 cross-check and the findings.
- gcc 13.3.0 and clang 18.1.3 produced the binaries under test.

## item 1: memory safety and no undefined behaviour

status: proven.

- ctgauss_pair: CBMC, all a0, a1 and lg_sigma2, with full unwinding plus unwinding assertions, and bounds, pointer, overflow, shift and division checks. it ran with 64-bit limbs on LP64, 32-bit limbs on LP64, and 32-bit limbs on ILP32: 0 of 595 properties fail in each.
- negative control: cutting the 704-iteration divide loop must fail, and it does.
- ctgauss_from_stream: proven for every len below 2^40 and every n below 2^36, with loop contracts (invariant, assigns, decreases) that are generated onto the source by item1/make_contracts.py. 0 of 483 properties fail. a vacuity check shows a successful call is reachable.

assumptions and remarks:

- CBMC's memset and memcpy models.
- the empty asm in mask_of and nonzero is treated as a no-op, which a probe confirmed.
- the ILP32 run used the x86_64 glibc headers.
- the conversion of the result to int64_t is implementation-defined, not undefined.

## item 2: constant time on the binary

status: proven for all 20 barrier builds.

item2/binsec/run_binsec.sh builds:

- gcc and clang, at -O1, -O2, -O3, -Os and -O2 -march=x86-64-v3
- 64-bit and 32-bit limbs
- with and without the asm barrier in mask_of

it links each against a harness with a0 and a1 as secret globals and lg fixed, then runs `binsec -sse -checkct`. relational symbolic execution checks every conditional jump and every memory address for dependence on the secrets.

the script fixes `fs_base` and `df` to concrete values. otherwise the stack-protector canary load and gcc's `rep stos` make Binsec give up with unknowns. the ABI guarantees DF = 0, and the canary is public. the harness supplies plain memset and memcpy, because the analysis starts at main and skips glibc's IFUNC setup; ctgauss calls them with public sizes only.

```
barrier on, every lg in 0..96:
  gcc and clang at -O1 -O2 -O3 -Os -O2 -march=x86-64-v3, both limb sizes      : 97/97 secure each
  in all: 1940 of 1940 runs secure, 0 unknown, 0 insecure; 0 unknown solver queries;
  73.0 million control-flow and 249 million memory-address checks passed
barrier off, lg 40:
  gcc, 10 builds secure
  clang -O1 and -Os, both limb sizes: insecure, one secret-dependent memory address each
  clang -O2 and -O2 -march=x86-64-v3, both limb sizes: secure
  clang -O3, both limb sizes: no result in 600 s
stream harness (one secret 32-byte attempt):
  20 builds insecure with exactly one flagged instruction each, in every case the jump on
  ctgauss_pair's return value, i.e. the documented, public accept test
```

nonzero carries the same barrier as mask_of. without it clang -Os with 32-bit limbs turns the OR over the limbs of S into a vector compare and `movmskps`, which Binsec does not decode, and that build was unknown at all 97 values of lg.

a typical secure run is gcc -O2, 64-bit limbs, lg 40:

```
[checkct:result] Program status is : secure (3.849)
[checkct:info] 1 visited path covering 1366 instructions
[checkct:info] 34765 / 34765 control flow checks pass
[checkct:info] 115139 / 115139 memory access checks pass
```

the barrier in mask_of is needed for clang 18 and not for gcc 13. it is sufficient on every configuration checked.

assumptions:

- checkct's leakage model covers control flow and memory addresses. its experimental multiplication and division checks were off, because mul, imul and mulx on secret operands are intrinsic to the design. their constant latency on the target cores is assumed, and the object scan finds no div, sqrt or bit-scan instructions.
- the harness is compiled separately, at -O1. it is not under test.
- caches beyond addresses, power and EM are out of scope.

the valgrind cross-check (item2/run_item2.sh): 20/20 barrier builds are memcheck-clean on 1386 inputs with a0 and a1 undefined, and all 40 builds give identical outputs (item2/memcheck_summary.txt). the instruction and data-address traces of the 20 barrier builds are identical across 16 inputs at each of lg 0, 57 and 96 (item2/traces). without the barrier, memcheck reports and the traces differ on clang -O1, -O3 and -Os at both limb sizes, which covers the two -O3 builds Binsec did not finish, and the other 14 builds are clean with identical traces. no object has a div, sqrt or bit-scan instruction (item2/insn_scan.txt).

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
    ((∀ h : ℤ, (1 / 2 ^ 128 + 1 / 2 ^ 148 : ℝ) ≤ |u - (h + 1 / 2)|) →
      (((R + 2 ^ 127) / 2 ^ 128 : ℕ) : ℤ) = ⌊u + 1 / 2⌋ ∧
        -(((R + 2 ^ 127 - 1) / 2 ^ 128 : ℕ) : ℤ) = ⌊-u + 1 / 2⌋)

'Ctgauss.ctgauss_pair_correct' depends on axioms: [propext, Classical.choice, Quot.sound]
```

`ctgauss_pair_near` has the same hypotheses and no condition on u, and says each output is within 1/2 + 2^-128 + 2^-148 of its target, with the same three axioms.

their hypotheses are the integer facts that CBMC (item4/inst, both limb widths, eight mutants failing) and item 3 establish: 0 < S < 2^254, M = S 2^(2+e) with 3/4 <= M / 2^256 < 3/2, and e <= 254. the build log is item4/lean/BUILD_LOG_WIDE.txt. the series between them (z, w, the Horner loop, t and A) is the lean model Aof, which CBMC does not tie to the C since back.c havocs A. item4/model_diff.py runs a python copy of the model against the C: 200,000 inputs, 0 mismatches at both limb widths. everything analytic is proved from Mathlib's log series. that includes LN2 = floor(ln 2 * 2^256), done by an exact 85-term rational bracket inside the proof.

the Z3 and cvc5 lemma chain remains as a second check. it is tighter, at 2^-128 + 2^-149, but rests on axioms. the measured δ_L on the real neg_log, [-229.91, 3.04] ulp over 20,000 values of S, sits inside both proofs' bounds, which are (-234, 4) for the chain and 288 in absolute value for Lean.

## bugs fixed

both were found on the 64-bit code at e3838c9.

1. inputs left on the stack. ctgauss_pair copied a0 and a1 into a `const uint64_t in[2]` that was never wiped. after return, both values sat in dead stack in 10 of 16 builds, and in the stream path under gcc -O2. the 128-bit code takes pointers and keeps no copy. findings/run_residue.sh scans the dead stack after a call for the 14 words of a0, a1, |a0| and the two squares: 0 hits in all 16 builds for ctgauss_pair and for ctgauss_from_stream, and 8 hits in each of the 32 when the wipe of the squares is removed.
2. a failed stream call kept samples. when the stream ran out, ctgauss_from_stream returned 0 but left the samples it had accepted in out, and left *consumed unwritten. now it zeroes them and reports the bytes read. a new test in test_ctgauss.c fails before the fix and passes after. the RECIP comment now says entry 0 is unused.
3. README and header text. they now give the proven bound and say which arrays are wiped.

not changed: the implementation-defined int64 conversion, which gcc and clang define as modular.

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
- not covered: other compilers; power and EM.
