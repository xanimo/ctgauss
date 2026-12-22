# Item 4: the error bound, as a chain of lemmas. Each lemma is either a Z3 VC
# (real or mixed integer/real arithmetic, rechecked by cvc5 from smt2/) or an
# exact rational computation. The links between lemmas are written out in
# ERROR_ANALYSIS.md; the axioms used are listed there and in AXIOMS below.
#
# Units: "ulp" means 2^-256. zt = zeta = |m-1|/(m+1) (exact), z = computed z / 2^256,
# w = computed w / 2^256, A = computed acc / 2^256 at the end of the series.
#
# usage: python3 -I error_bound.py    (exit status 0 iff every lemma holds)
import os, sys
from fractions import Fraction as F
from z3 import (Reals, Real, Ints, Int, Solver, And, Or, Not, Implies, If, ToReal, unsat, sat,
                set_param)

set_param("timeout", 120000)
os.makedirs("smt2", exist_ok=True)
results = []

AXIOMS = """
A1 atanh(t) = sum_{k>=0} t^(2k+1)/(2k+1) for 0 <= t < 1 (definition), and sum_{k>=0} t^(2k) = 1/(1-t^2).
A2 ln m = 2 atanh((m-1)/(m+1)) for m >= 1, and ln m = -2 atanh((1-m)/(1+m)) for 0 < m < 1.
A3 ln(m 2^-e) = ln m - e ln 2, and ln 2 = 2 atanh(1/3).
A4 a series of nonnegative terms may be bounded term by term and summed (used for the tail and the
   two Lipschitz bounds below).
"""


def vc(name, hyps, goal, logic="QF_NRA"):
    s = Solver()
    s.add(*hyps)
    s.add(Not(goal))
    with open("smt2/%s.smt2" % name, "w") as f:
        f.write("(set-logic %s)\n" % logic + s.to_smt2())
    v = Solver(); v.add(*hyps)
    if v.check() != sat:
        results.append((name, "VACUOUS")); print("%-40s VACUOUS" % name); return
    r = s.check()
    tag = "PROVED" if r == unsat else ("COUNTEREXAMPLE" if r == sat else "UNKNOWN")
    results.append((name, tag)); print("%-40s %s" % (name, tag))
    if r == sat:
        print("   ", s.model())


def fact(name, ok, note=""):
    results.append((name, "PROVED" if ok else "FALSE"))
    print("%-40s %s %s" % (name, "PROVED" if ok else "FALSE", note))


ULP = F(1, 2 ** 256)

# ------------------------------------------------------------- constants (exact)
# theta2 = ln2 * 2^256 - LN2, bracketed by check_consts.py; bracket repeated here with
# the same rational series so this file stands alone.
K = 300
lo = sum(F(2, (2 * k + 1) * 3 ** (2 * k + 1)) for k in range(K))
hi = lo + F(2, (2 * K + 1) * 3 ** (2 * K + 1)) / (1 - F(1, 9))
LN2 = (lo * 2 ** 256).__floor__()
TH2_LO, TH2_HI = lo * 2 ** 256 - LN2, hi * 2 ** 256 - LN2
LN2_LO, LN2_HI = lo, hi
fact("theta2_bracket", 0 < TH2_LO <= TH2_HI < 1 and TH2_HI - TH2_LO < F(1, 10 ** 100),
     "(theta2 = %.12f)" % float(TH2_LO))

# L1. x^n - y^n <= n x^(n-1) (x - y) and 0 <= y^n <= x^n for x >= y >= 0, n >= 1, by induction on n.
x, y, X, Y, Xm, n = Reals("x y X Y Xm n")
vc("L1_powdiff_base", [x >= y, y >= 0], And(x - y <= 1 * 1 * (x - y), 0 <= y, y <= x))
vc("L1_powdiff_step",
   [x >= y, y >= 0, n >= 1, Xm >= 0, X == x * Xm, Y >= 0, Y <= X, X - Y <= n * Xm * (x - y)],
   And(x * X - y * Y <= (n + 1) * X * (x - y), 0 <= y * Y, y * Y <= x * X))

# L2. Tail of the atanh series after 55 terms, for 0 <= t < 1/5: each term k >= 56 is at most
# t^113 t^(2(k-56)) / 113, so (A1, A4) the tail is at most t^113 / (113 (1 - t^2)) < (1/5)^113 / (113 * 24/25).
TAIL = F(1, 5) ** 113 / (113 * F(24, 25))
fact("L2_tail_below_2^-268", TAIL < F(1, 2 ** 268))

# L3. atanh is Lipschitz on [0, 1/5]: by L1 per term, atanh(a) - atanh(b) <= (a - b) / (1 - a^2) for
# 0 <= b <= a < 1/5 (A1, A4), and 1/(1 - a^2) <= 25/24 there.
a = Real("a")
vc("L3_atanh_lipschitz_const", [0 <= a, a < F(1, 5)], 1 / (1 - a * a) <= F(25, 24))

# L4. g(w) = sum_{k=1}^{55} w^k/(2k+1) is Lipschitz on [0, 1/25]: by L1 per term,
# g(a) - g(b) <= (a - b) sum_{k=1}^{55} k a^(k-1)/(2k+1), and that finite sum has positive
# coefficients so it is largest at a = 1/25. Exact value:
GP = sum(F(k, 2 * k + 1) * F(1, 25) ** (k - 1) for k in range(1, 56))
fact("L4_g_lipschitz_const", GP < F(36, 100), "(sum = %.9f)" % float(GP))

# L5. Horner error. In ulps, a_55 = R55 = 1/111 - eps55 and a_j = floor(a_{j+1} w) + R_j,
# R_j = 1/(2j+1) - eps_j. With S_j(w) = sum_{k=j}^{55} w^(k-j)/(2k+1), d_j = a_j - S_j(w) satisfies
# d_j = d_{j+1} w - phi_j - eps_j with phi_j, eps_j in [0, 1) ulp. Invariant: -25/12 < d_j <= 0.
d, w, phi, eps = Reals("d w phi eps")
D = F(25, 12)
vc("L5_horner_base", [0 <= eps, eps < 1], And(-D < -eps, -eps <= 0))
vc("L5_horner_step", [-D < d, d <= 0, 0 <= w, w < F(1, 25), 0 <= phi, phi < 1, 0 <= eps, eps < 1],
   And(-D < d * w - phi - eps, d * w - phi - eps <= 0))
# and no Horner value reaches 2^256: a_j <= S_j(w) <= (1/3) * 25/24 < 1 (as a fraction of 2^256)
fact("L5_horner_no_wrap", F(1, 3) * F(25, 24) < 1)

# L6. The series result. With every term nonnegative and every rounding a floor,
#   atanh(zt) - A = [atanh(zt) - atanh(z)] + z*tail(z^2) + z*[g(z^2) - g(w)] - z*w*d_1*ulp
#                   + z*phi*ulp + phi'*ulp,
# where zt - z < 1 ulp (division floor), z^2 - w < 1 ulp (mul_hi floor), d_1 from L5, phi from
# t = floor(acc*w), phi' from floor(z*t). Every bracket is >= 0, so A <= atanh(zt), and in ulps:
c1, c2, c3, c4, c5, c6, z = Reals("c1 c2 c3 c4 c5 c6 z")
EA = F(25, 24) + TAIL / ULP + F(1, 5) * F(36, 100) + F(1, 5) * F(1, 25) * D + F(1, 5) + 1
vc("L6_series_error",
   [0 <= z, z < F(1, 5), 0 <= w, w < F(1, 25),
    0 <= c1, c1 < F(25, 24),                     # L3 with zt - z < 1 ulp
    0 <= c2, c2 <= TAIL / ULP,                   # L2 (the tail includes its leading z)
    0 <= c3, c3 < z * F(36, 100),                # L4 with z^2 - w < 1 ulp
    0 <= c4, c4 <= z * w * D,                    # L5
    0 <= c5, c5 < z,                             # z * phi, phi < 1
    0 <= c6, c6 < 1],                            # phi' < 1
   And(0 <= c1 + c2 + c3 + c4 + c5 + c6, c1 + c2 + c3 + c4 + c5 + c6 < EA))
fact("L6_EA_value", EA < F(2331, 1000), "(E_A = %.6f ulp)" % float(EA))
# A stays below 2^255 (the assumption in inst/back.c): A <= atanh(zt) <= (1/5)(25/24) < 1/2
fact("L6_A_below_half", F(1, 5) * F(25, 24) < F(1, 2))

# L7. L = e*LN2 + (hi ? 2A : -2A) exactly (CBMC, back.c), Lambda = -ln s = e ln2 - ln m (A3),
# ln m = -2 atanh(zt) if hi else 2 atanh(zt) (A2). With LN2 = ln2*2^256 - theta2 and
# Delta = atanh(zt)*2^256 - A in [0, E_A):
e, th2, Dl, dL = Reals("e th2 Dl dL")
vc("L7_deltaL_hi", [0 <= e, e <= 253, TH2_LO <= th2, th2 <= TH2_HI, 0 <= Dl, Dl < EA,
                    dL == -e * th2 - 2 * Dl], And(-234 < dL, dL <= 0))
vc("L7_deltaL_lo", [1 <= e, e <= 254, TH2_LO <= th2, th2 <= TH2_HI, 0 <= Dl, Dl < EA,
                    dL == -e * th2 + 2 * Dl], And(-231 < dL, dL < 4))
# the true L is in [0, 2^(W*NLOG)), so the modular result of back.c is the integer itself
At, l2 = Reals("At l2")
vc("L7_L_no_wrap", [F(LN2, 2 ** 256) <= l2, l2 <= LN2_HI,  # covers both LN2/2^256 and ln 2
                    0 <= At, At <= F(1, 5) * F(25, 24),
                    0 <= e, e <= 254],
   And(Implies(e >= 1, e * l2 - 2 * At > 0), e * l2 + 2 * At < 2 ** 8))

# L8. Division: q = floor(sq*k*L / (6 S)) exactly (item 3), and sq*k/(6 S) = c*K with c = x^2/s in
# [0, 1] and K = 2^(lg+1) - 1/6 <= 2^97 - 1/6. So q = V*2^256 + E1 with
# E1 = c*K*dL - theta, theta in [0,1), and |E1| < 234*2^97 + 1, i.e. |e1| = |E1| 2^-256 < 2^-151.
cK, th, E1, Kv = Reals("cK th E1 Kv")
vc("L8_E1", [0 <= Kv, Kv <= 2 ** 97, 0 <= cK, cK <= Kv, -234 < dL, dL < 4, 0 <= th, th < 1,
             E1 == cK * dL - th], And(-(234 * 2 ** 97 + 1) < E1, E1 < 4 * 2 ** 97))
fact("L8_e1_below_2^-151", F(234 * 2 ** 97 + 1, 2 ** 256) < F(1, 2 ** 151))
EPS = F(1, 2 ** 151)

# L9. Square root: R = floor(sqrt(q)) exactly (item 3); rho = R/2^128, u = |v| >= 0 with u^2 = V,
# r = sqrt(q)/2^128 so r^2 = u^2 + e1 and rho <= r < rho + 2^-128.
u, r, rho, e1 = Reals("u r rho e1")
H128 = F(1, 2 ** 128)
sq_h = [u >= 0, r >= 0, r * r == u * u + e1, -EPS < e1, e1 < EPS, rho <= r, r < rho + H128]
vc("L9_root_close", sq_h + [u >= F(1, 4)], And(-H128 - 4 * EPS < rho - u, rho - u < 4 * EPS))
vc("L9_root_small", sq_h + [u < F(1, 4), rho >= 0], And(0 <= rho, rho < F(1, 2)))

# L10. Rounding. delta = 2^-128 + 2^-149 bounds |rho - u| when u >= 1/4 (L9: 4 * 2^-151 = 2^-149).
DELTA = H128 + 4 * EPS
M, Mo = Ints("M Mo")
# a >= 0: out = floor(rho + 1/2) (CBMC, pair.c), exact = floor(u + 1/2) = M.
vc("L10_round_nonneg",
   [u >= F(1, 4), -H128 - 4 * EPS < rho - u, rho - u < 4 * EPS,   # exactly the conclusion of L9_root_close
    ToReal(M) <= u + F(1, 2), u + F(1, 2) < ToReal(M) + 1,          # M = floor(u + 1/2)
    u + F(1, 2) - ToReal(M) >= DELTA, ToReal(M) + 1 - (u + F(1, 2)) >= DELTA,  # u not within DELTA of M -+ 1/2
    ToReal(Mo) <= rho + F(1, 2), rho + F(1, 2) < ToReal(Mo) + 1],    # Mo = floor(rho + 1/2)
   Mo == M, logic="QF_NIRA")
# a < 0: out = -ceil(rho - 1/2) (CBMC, pair.c), exact = floor(-u + 1/2) = -ceil(u - 1/2) = -M.
vc("L10_round_neg",
   [u >= F(1, 4), -H128 - 4 * EPS < rho - u, rho - u < 4 * EPS,   # exactly the conclusion of L9_root_close
    ToReal(M) - 1 < u - F(1, 2), u - F(1, 2) <= ToReal(M),          # M = ceil(u - 1/2)
    u - F(1, 2) - (ToReal(M) - 1) >= DELTA, ToReal(M) - (u - F(1, 2)) >= DELTA,
    ToReal(Mo) - 1 < rho - F(1, 2), rho - F(1, 2) <= ToReal(Mo)],    # Mo = ceil(rho - 1/2)
   Mo == M, logic="QF_NIRA")
# u < 1/4: all four roundings (computed and exact, either sign) give 0, with no margin needed.
Me, Mc, Mn = Ints("Me Mc Mn")
vc("L10_round_small",
   [0 <= u, u < F(1, 4), 0 <= rho, rho < F(1, 2),
    ToReal(Mo) <= rho + F(1, 2), rho + F(1, 2) < ToReal(Mo) + 1,      # computed, a >= 0
    ToReal(Mc) - 1 < rho - F(1, 2), rho - F(1, 2) <= ToReal(Mc),      # computed, a < 0 (negated)
    ToReal(Me) <= u + F(1, 2), u + F(1, 2) < ToReal(Me) + 1,          # exact, a >= 0
    ToReal(Mn) - 1 < u - F(1, 2), u - F(1, 2) <= ToReal(Mn)],         # exact, a < 0 (negated)
   And(Mo == 0, Mc == 0, Me == 0, Mn == 0), logic="QF_NIRA")
fact("L10_delta_below_2^-127", DELTA < F(1, 2 ** 127), "(delta = 2^-128 + 2^-149)")

# L11. Ranges used by the exact steps: Lambda <= 254 ln 2 < 177, V <= K * Lambda < 2^97 * 177,
# q < V*2^256 + 4*2^97 < 2^361 (isqrt reads 2*NROOT limbs = 384 bits),
# R <= sqrt(q) < 2^181 (pair.c assumes R < 2^190), |out| <= R/2^128 + 1 < 2^53.
fact("L11_q_below_2^361", 254 * LN2_HI < 177 and 2 ** 97 * 177 * 2 ** 256 + 4 * 2 ** 97 < 2 ** 361)
fact("L11_num_fits", (2 ** 254) * (3 * 2 ** 98) * (177 * 2 ** 256 + 4) < 2 ** 672)

bad = [nm for nm, tag in results if tag != "PROVED"]
print("\n%d lemmas, %d proved%s" % (len(results), len(results) - len(bad), ("; NOT proved: " + ", ".join(bad)) if bad else ""))
print("Axioms used:" + AXIOMS)
sys.exit(1 if bad else 0)
