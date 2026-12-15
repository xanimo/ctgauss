# Item 3, layer 2: inductive proofs that mul, mul_hi, divide and isqrt in
# ctgauss.c return the exact mathematical result, for every operand length and
# every limb base beta >= 2 (or beta = 2^W with W >= 4 where a power of two is
# needed). Each loop is modelled statement by statement; each verification
# condition (VC) is checked with Z3 and written to smt2/ for a cvc5 recheck.
#
# Facts taken from layer 1 (CBMC, bit-precise, at the sizes used):
#   sub, shl_in, select_limbs, mask_of, bits_at and the q bit update in divide.
# Facts about C semantics used in the model:
#   a limb is an integer in [0, beta); a dlimb holds [0, beta^2) and the model
#   proves that no dlimb sum in mul exceeds it, so C's arithmetic there is exact.
#
# usage: python3 -I inductive.py      (exit status 0 iff every VC is proved)
import os, sys
from z3 import Ints, Int, Solver, And, Or, Not, Implies, If, unsat, sat, set_param

set_param("timeout", 120000)
os.makedirs("smt2", exist_ok=True)
results = []


def prove(name, hyps, goal):
    s = Solver()
    s.add(*hyps)
    s.add(Not(goal))
    with open("smt2/%s.smt2" % name, "w") as f:
        f.write("(set-logic QF_NIA)\n" + s.to_smt2())
    v = Solver(); v.add(*hyps)  # non-vacuity: the hypotheses alone must be satisfiable
    if v.check() != sat:
        results.append((name, "VACUOUS")); print("%-34s VACUOUS (hypotheses unsatisfiable)" % name); return
    r = s.check()
    tag = "PROVED" if r == unsat else ("COUNTEREXAMPLE" if r == sat else "UNKNOWN")
    results.append((name, tag))
    print("%-34s %s" % (name, tag))
    if r == sat:
        print("   ", s.model())


def limb(beta, *xs):
    return And(*[And(0 <= x, x < beta) for x in xs])


# ---------------------------------------------------------------- mul
# for (i < na) { c = 0; for (j < nb) { c += a[i]*b[j] + r[i+j]; r[i+j] = (limb)c; c >>= W; } r[i+nb] = c; }
# Notation: Ai = val(a[0..i)), B = val(b[0..nb)), Bj = val(b[0..j)), Pi = beta^i,
# Pj = beta^j, Pre = sum_{k<i+j} r[k] beta^k (already rewritten),
# Tail = sum_{i+j<=k<i+nb} r[k] beta^k (not yet rewritten), T1 = Tail without r[i+j].
beta, c, ai, bj, rold, Ai, B, Bj, Pi, Pj, Pre, Tail, T1, t, rnew, c2 = Ints(
    "beta c ai bj rold Ai B Bj Pi Pj Pre Tail T1 t rnew c2")
base = [beta >= 2, Pi >= 1, Pj >= 1, Ai >= 0, B >= 0, Bj >= 0, Pre >= 0, T1 >= 0]
J = And(Pre + c * Pi * Pj + Tail == Ai * B + ai * Bj * Pi, 0 <= c, c < beta)
step = [limb(beta, ai, bj, rold), Tail == rold * Pi * Pj + T1,  # definition of Tail at k = i+j
        t == c + ai * bj + rold]
prove("mul_inner_no_dlimb_overflow", base + [J] + step, And(0 <= t, t < beta * beta))
quot = [t == c2 * beta + rnew, 0 <= rnew, rnew < beta]  # (limb)c and c >> W, exact since t < beta^2
# the step of the inner invariant, split into the value equation and the carry bound
prove("mul_inner_step_value", base + [J] + step + quot,
      (Pre + rnew * Pi * Pj) + c2 * Pi * Pj * beta + T1 == Ai * B + ai * (Bj + bj * Pj) * Pi)
prove("mul_inner_step_carry", base + [J] + step + quot + [t < beta * beta], And(0 <= c2, c2 < beta))
# inner entry (j = 0, c = 0): outer invariant Pre + Tail = val(r[0..i+nb)) = Ai * B
prove("mul_inner_invariant_init", base + [Pj == 1, Bj == 0, Pre + Tail == Ai * B],
      Implies(c == 0, J))
# inner exit (j = nb, Tail empty) then r[i+nb] = c gives val(r[0..i+1+nb)) = A_{i+1} * B
prove("mul_outer_invariant_step", base + [J, Tail == 0, Bj == B],
      Pre + c * Pi * Pj == (Ai + ai * Pi) * B)
# outer entry: memset makes r zero, so val(r[0..nb)) = 0 = A_0 * B; exit i = na gives a * b
prove("mul_outer_invariant_init", [B >= 0], 0 == 0 * B)

# ---------------------------------------------------------------- mul_hi
# t = a * b over 2N limbs, r = t[N..2N): with t = lo + hi * M, 0 <= lo < M, hi = floor(a*b / M)
lo, hi, M, ab = Ints("lo hi M ab")
prove("mul_hi_is_floor", [M >= 1, ab >= 0, ab == lo + hi * M, 0 <= lo, lo < M],
      And(hi * M <= ab, ab < (hi + 1) * M))

# ---------------------------------------------------------------- divide
# rem = 0; q = 0; for (i = W*nn-1 .. 0) { rem = rem<<1 | bit_i; ge = rem >= den; rem = ge ? rem-den : rem; q bit i = ge; }
# Notation: H = floor(num / 2^(i+1)) before step i, Q = bits of q above i,
# Mod = beta^nd (width of rem and den), den < Mod/2 (top bit clear), den >= 1.
rem, den, H, Q, bit, Mod, rem1, ge, tt, rem2, Q2, H2 = Ints("rem den H Q bit Mod rem1 ge tt rem2 Q2 H2")
dhyp = [Mod >= 2, den >= 1, 2 * den < Mod, H >= 0, Q >= 0]
I = And(Q * den + rem == H, 0 <= rem, rem < den)
dstep = [Or(bit == 0, bit == 1),
         rem1 == 2 * rem + bit,  # shl_in gives (2 rem + bit) mod Mod; next VC shows no wrap
         # sub and select (layer 1): ge = 1 - borrow = [rem1 >= den]; rem2 = ge ? rem1 - den : rem1
         ge == If(rem1 >= den, 1, 0), rem2 == If(ge == 1, rem1 - den, rem1),
         Q2 == 2 * Q + ge, H2 == 2 * H + bit]  # floor(num/2^i) = 2 floor(num/2^(i+1)) + bit_i
prove("divide_shift_no_wrap", dhyp + [I] + dstep, rem1 < Mod)
prove("divide_sub_no_wrap", dhyp + [I] + dstep, Implies(ge == 1, And(0 <= rem1 - den, rem1 - den < Mod)))
prove("divide_invariant_step", dhyp + [I] + dstep, And(Q2 * den + rem2 == H2, 0 <= rem2, rem2 < den))
# entry: H = floor(num / 2^(W nn)) = 0 since num has nn limbs; Q = rem = 0
prove("divide_invariant_init", dhyp + [H == 0, Q == 0, rem == 0], I)
# exit (after bit 0): H = num, so Q = floor(num / den)
num = Int("num")
prove("divide_post_floor", dhyp + [I, H == num], And(Q * den <= num, num < (Q + 1) * den))

# ---------------------------------------------------------------- isqrt
# rem = r = 0; for (i = W*K-1 .. 0) { rem = rem<<2 | d_i; trial = r<<2 | 1;
#   ge = rem >= trial; rem = ge ? rem - trial : rem; r = r<<1 | ge; }
# Notation: P = floor(rad / 4^(i+1)), G = 2^(W K) bounds the root, Mod = beta^(K+1) = G * 2^W,
# E = 2^(number of steps done), E <= G. Layer-1 facts give shl_in, sub and select.
r, P, d, E, G, Wp, remA, trial, geS, remB, r2, P2, E2 = Ints("r P d E G Wp remA trial geS remB r2 P2 E2")
shyp = [Wp >= 16, G >= 1, Mod == G * Wp, E >= 1, P >= 0]
S = And(r * r <= P, P == r * r + rem, 0 <= rem, rem <= 2 * r, 0 <= r, r < E)
sstep = [And(0 <= d, d <= 3), 2 * E <= G,  # a step remains, so E doubles to at most G
         remA == 4 * rem + d, trial == 4 * r + 1,
         geS == If(remA >= trial, 1, 0), remB == If(geS == 1, remA - trial, remA),
         r2 == 2 * r + geS, P2 == 4 * P + d, E2 == 2 * E]
prove("isqrt_shift_no_wrap", shyp + [S] + sstep, And(remA < Mod, trial < Mod, r2 < Mod))
prove("isqrt_invariant_step", shyp + [S] + sstep,
      And(r2 * r2 <= P2, P2 == r2 * r2 + remB, 0 <= remB, remB <= 2 * r2, 0 <= r2, r2 < E2))
prove("isqrt_invariant_init", shyp + [E == 1, P == 0, r == 0, rem == 0], S)
# exit: P = rad, and rem <= 2r gives rad < (r+1)^2, so r = floor(sqrt(rad)); r < E = G fits K limbs
rad = Int("rad")
prove("isqrt_post_floor_sqrt", shyp + [S, P == rad, E == G],
      And(r * r <= rad, rad < (r + 1) * (r + 1), r < G))

bad = [n for n, tag in results if tag != "PROVED"]
print("\n%d VCs, %d proved%s" % (len(results), len(results) - len(bad), ("; NOT proved: " + ", ".join(bad)) if bad else ""))
sys.exit(1 if bad else 0)
