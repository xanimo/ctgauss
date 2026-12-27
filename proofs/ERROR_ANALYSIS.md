# error analysis of ctgauss_pair

written against src/ctgauss.c at 9a0efab, which takes 128-bit inputs. every step names the lemma or check that covers it, so the gaps are visible. "ulp" below always means 2^-256, and m, z, w and A are read as reals in [0, 2) by dividing the integer by 2^256.

## what is computed

with x_i = a_i 2^-127 and s = x_0^2 + x_1^2, the target for each i is v_i = sign(a_i) u_i, where

    u_i^2 = V_i = K x_i^2 (-ln s) / s,   K = 2^(lg+1) - 1/6,

and the claimed output is floor(v_i + 1/2). the code never forms x or s. it works with mag_i = |a_i| (2^127 for the most negative input), sq_i = mag_i^2 and S = sq_0 + sq_1, so s = S / 2^254 and x_i^2 / s = sq_i / S. it also uses k = 12 * 2^lg - 1 = 6K.

## exact steps

these involve no rounding, so they contribute no error. the primitives are exact by item 3. the glue between them is checked by CBMC on instrumented copies of the source (item4/instrument.py, which only adds assertions and havocs), at both limb widths.

mag_i, the limbs of mag_i and the sign bit come out right (pair.c, "mag = |a|"). sq_i = mag_i^2 and S = sq_0 + sq_1 are exact (mul and add, item 3). S <= 2^255 fits 256 bits, so add's carry is 0. the code accepts iff 0 < S < 2^254, i.e. iff 0 < s < 1 (pair.c, "accept"). on rejection it continues with S = 1 and sq_i = 0 (pair.c), so the output is 0.

in neg_log, len is the bit length of S (front.c). N = S << (256 - len) has bit 255 set, and hi is bit 254 of N. write M = N when hi = 1 and M = 2N when hi = 0, so M = S 2^(2+e) with e = 255 - len - hi. the mantissa m = M / 2^256 and the exponent e satisfy m 2^-e = s exactly, with m in [3/4, 3/2), 0 <= e <= 254, and hi = 1 iff m < 1 (front.c). when hi = 1, e = 254 - len <= 253, because len >= 1. the divide operands are num = |N - one| 2^256 and den = N + one, where one is 2^256 when hi = 1 and 2^255 otherwise, and the top bit of den is clear (front.c). so the computed z is floor(zt 2^256), where zt = |m - 1| / (m + 1). from the range of m, 0 <= zt < 1/5.

after the series, L = e LN2 + 2A if hi, else e LN2 - 2A, modulo 2^(W NLOG) (back.c, for any A < 2^255). lemma L7_L_no_wrap shows the true value lies in [0, 2^264), so the modular result is the integer. lemma L6_A_below_half discharges the assumption A < 2^255.

k = 3 * 2^(lg+2) - 1 and den = 6S, with the top bit of den clear (pair.c). the final assembly gives out_i = floor(R / 2^128 + 1/2) when a_i >= 0 and out_i = -ceil(R / 2^128 - 1/2) when a_i < 0, where R is what isqrt returned (pair.c, for any R < 2^190). lemma L11 gives q < 2^361, so R < 2^181.

## the logarithm

range reduction is exact: s = m 2^-e, so -ln s = e ln 2 - ln m (axiom A3). by axiom A2, ln m = 2 atanh(zt) when m >= 1 and -2 atanh(zt) when m < 1, which is why the sign of the 2A term flips on hi.

the series is atanh(z) = z + z g(z^2) + tail, where g(w) = sum_{k=1}^{55} w^k / (2k+1). the code evaluates g by Horner from RECIP[55] down to RECIP[1], and every multiply truncates. the rounding errors, all floors and so all downward, are:

1. z itself: zt - z < 1 ulp. since atanh has slope at most 1/(1 - zt^2) <= 25/24 on [0, 1/5) (L1, L3), this costs under 25/24 ulp.
2. w = floor(z^2) as a 256-bit fraction: z^2 - w < 1 ulp. on [0, 1/25], g has slope at most sum_{k=1}^{55} k (1/25)^(k-1) / (2k+1) = 0.350048705 (L1, L4, exact rational sum). times z < 1/5, that is under 0.36/5 ulp.
3. the reciprocals RECIP[j] = floor(2^256 / (2j+1)) (checked exactly) and each Horner product truncation, 2 ulp per step at most. the Horner error d_j stays in (-25/12, 0] ulp by induction (L5), because w < 1/25 shrinks the carried error 25-fold each step. it enters multiplied by z w < 1/125, so under 1/60 ulp.
4. t = floor(acc w): enters times z, under 1/5 ulp.
5. floor(z t): under 1 ulp.
6. the series tail after 55 terms: at most z^113 / (113 (1 - z^2)) < 2^-269 (L2), which is 2^-13 ulp.

each of these makes the computed A smaller than the true value, so A <= atanh(zt) 2^256. the total shortfall is below E_A = 25/24 + 2^-13 + 0.36/5 + 1/60 + 1/5 + 1 = 2.330444 ulp (L6).

LN2 = floor(ln 2 * 2^256) is checked by exact rationals, using ln 2 = 2 atanh(1/3) with a bounded tail. the truncation is theta2 = 0.905158408086 ulp. so for delta_L = L - (-ln s) 2^256 (L7):

    hi = 1 (m < 1, e <= 253):  delta_L = -e theta2 - 2 (atanh(zt) 2^256 - A)   in (-233.67, 0]
    hi = 0 (m >= 1, e >= 1):   delta_L = -e theta2 + 2 (atanh(zt) 2^256 - A)   in [-229.92, 3.76)

so |delta_L| < 234 ulp. measured on the real neg_log against mpmath at 1200 bits, over 20000 values of S including every power of two, every 3 * 2^k and their neighbours, delta_L lies in [-229.91, 3.04] at both limb widths. the lower end is S = 1 (e = 254, m = 1): there the error is exactly -254 theta2, so that end of the bound is attained.

## v^2 and the division

num = sq_i k L and q = floor(num / (6S)), both exact (item 3). writing c = sq_i / S = x_i^2 / s, which lies in [0, 1],

    q = V_i 2^256 + c K delta_L - theta,   theta in [0, 1),

so q = V_i 2^256 + E1 with |E1| < 234 * 2^97 + 1 (L8). scaled back, e1 = E1 2^-256 satisfies |e1| < 2^-151. the bound is weakest at lg = 96, where K is near 2^97. the inputs stay in range: -ln s <= 254 ln 2 < 177, so q < 2^361 fits the 384 bits that isqrt reads, and num < 2^672 fits NNUM limbs (L11).

## square root and rounding

R = floor(sqrt(q)) exactly (item 3). let rho = R / 2^128 and r = sqrt(q) / 2^128. then r^2 = u^2 + e1 and rho <= r < rho + 2^-128.

if u >= 1/4, then |r - u| = |e1| / (r + u) <= 4 |e1|, so (L9)

    -2^-128 - 2^-149 < rho - u < 2^-149.

with delta = 2^-128 + 2^-149, suppose u is at least delta from every half-integer. for a_i >= 0, floor(rho + 1/2) = floor(u + 1/2). for a_i < 0, -ceil(rho - 1/2) = -ceil(u - 1/2) = floor(v_i + 1/2) (L10_round_nonneg, L10_round_neg).

if u < 1/4, then rho < 1/2, and the computed and exact outputs are both 0 for either sign, with no margin needed (L9_root_small, L10_round_small).

## result

ctgauss_pair returns 1 exactly when 0 < s < 1. when it does, out_i = floor(v_i + 1/2) unless v_i lies within 2^-128 + 2^-149 of a half-integer. the window is one-sided in practice: rho - u ranges over (-2^-128 - 2^-149, 2^-149).

inside the window the output is still one of the two integers next to v_i: the output is the rounding of ±rho and |rho - u| < 2^-128 + 2^-149 when u >= 1/4, and it is 0 when u < 1/4, so |out_i - v_i| <= 1/2 + 2^-128 + 2^-149 for every accepted input.

2^-128 + 2^-149 is below 2^-127. a sample that is not exact needs v_i in a window of width about 2^-127 around a half-integer. that happens with probability around 2^-127 per output, so testing will not find one. no such input is exhibited here, and none was looked for.

## what is mechanised, and what is not

two independent mechanisations exist.

the lean 4 development in item4/lean (lean 4.37.0-rc2, mathlib at 55067106) proves the whole real-number chain with no axioms beyond lean's standard three (propext, Classical.choice, Quot.sound; `lake env lean Check.lean` prints them). its end theorem, Ctgauss.ctgauss_pair_correct, takes as hypotheses exactly the integer facts that CBMC and the item 3 proofs establish about the C code: S, the mantissa M = S 2^(2+e) with 3/4 <= M/2^256 < 3/2, the e/len/hi relation, k, and the floor-product, floor-division and isqrt semantics of the primitives. it concludes that L >= 0, q < 2^384, R < 2^190, and that both shifted outputs equal floor(v + 1/2) for their sign unless |v| is within 2^-128 + 2^-148 of a half-integer. Ctgauss.ctgauss_pair_near takes the same hypotheses and concludes, with no condition on v, that each output is within 1/2 + 2^-128 + 2^-148 of its v. both rest on Ctgauss.root_close, the bound on rho - u. the integer side of A, the 55-step Horner loop, z, w, t, p, is modelled exactly as natural-number floor divisions, as the code computes them. in place of A1 to A4, everything analytic comes from mathlib:

- the atanh series is `Real.hasSum_log_sub_log_of_abs_lt_one`.
- ln 2 comes from `Real.hasSum_log_one_add_inv`.
- LN2 = floor(ln 2 * 2^256) is proved inside lean with an exact 85-term rational bracket.
- ln m = ±2 atanh(zeta) and ln(m 2^-e) = ln m - e ln 2 are proved from `Real.log_div` and `Real.log_pow`.

the lean bound uses coarser constants (a 17 ulp series budget, theta2 < 1, a Lipschitz constant of 55 for g), so its bound on delta_L is 288 ulp where the z3 chain has 234, and it gives 2^-148 where the z3 chain gets 2^-149.

the z3 and cvc5 chain in item4/error_bound.py is kept as a second, independent check with tighter constants. it still relies on axioms A1 to A4 and on hand links between lemmas, so the lean proof is the one to rely on.

the step between the C code and the lean hypotheses is machine-checked:

- by CBMC on instrumented copies of the source (item4/inst), for the glue
- by item 3, for the primitives
- by CBMC loop contracts on the real divide and isqrt loop bodies, for the per-iteration relations the item 3 models assume (item3/run_steps.sh)

what remains outside any proof:

- that the compiler preserves the source semantics. CBMC and lean reason about C as written; item 2 covers only constant time on the binaries.
- that the series code in neg_log is the lean model Aof. CBMC havocs A in back.c, so this is checked by reading and by item4/model_diff.py, which gives 0 mismatches on 200,000 inputs at both limb widths.
- that the mul loop in the C is the three-statement loop the item 3 model transcribes. that is checked by reading, by mutation, and by 240,000 differential operations, and its no-wrap property is checked by CBMC at C level.
