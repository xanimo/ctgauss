/-
ctgauss item 4, part 6: the end-to-end statement.

Hypotheses are exactly the facts established elsewhere:
  * S = sq0 + sq1 with sq_i = |a_i|^2 and 0 < S < 2^254 (acceptance)  -- CBMC pair.c, item 3 mul/add
  * M = S * 2^(2+e), 3/4 <= M/2^256 < 3/2, and the e/len/hi relation -- CBMC front.c
  * L = e*LN2 + 2A (m < 1) or e*LN2 - 2A (m >= 1), no wrap              -- CBMC back.c, NegLog here
  * A, q, R, out computed by floor products, floor division, isqrt      -- item 3
  * k = 3*2^(lg+2) - 1, den = 6S, the output shifts                      -- CBMC pair.c
-/
import Ctgauss.Final

open Real

set_option maxRecDepth 20000

namespace Ctgauss

attribute [local irreducible] hor B LN2

lemma s_eq (S M e : ℕ) (hM : M = S * 2 ^ (2 + e)) :
    (M : ℝ) / ((2 ^ 256 : ℕ) * 2 ^ e) = (S : ℝ) / 2 ^ 254 := by
  rw [hM, Nat.cast_mul, Nat.cast_pow, Nat.cast_pow, Nat.cast_ofNat, pow_add,
    show (2 : ℝ) ^ 256 = 2 ^ 2 * 2 ^ 254 by rw [← pow_add]]
  field_simp

/-- ctgauss_pair, end to end: with v = sign(a) sqrt(K x^2 (-ln s)/s), out = floor(v + 1/2)
    for both signs unless |v| is within 2^-128 + 2^-148 of a half-integer. -/
theorem ctgauss_pair_correct (S sq M e lg : ℕ) (hlg : lg ≤ 96) (hS0 : 0 < S) (hS1 : S < 2 ^ 254)
    (hsq : sq ≤ S) (hM : M = S * 2 ^ (2 + e))
    (hM1 : 3 * 2 ^ 256 ≤ 4 * M) (hM2 : 2 * M < 3 * 2 ^ 256)
    (he : e ≤ 254) (hehi : M < 2 ^ 256 → e ≤ 253) (helo : 2 ^ 256 ≤ M → 1 ≤ e) :
    let A := Aof (zOf M (2 ^ 256))
    let Lz : ℤ := if M < 2 ^ 256 then e * LN2 + 2 * A else e * LN2 - 2 * A
    let L := Lz.toNat
    let k := 3 * 2 ^ (lg + 2) - 1
    let q := sq * k * L / (6 * S)
    let R := Nat.sqrt q
    let u := Real.sqrt ((k : ℝ) / 6 * ((sq : ℝ) / S) * (-log ((S : ℝ) / 2 ^ 254)))
    0 ≤ Lz ∧ q < 2 ^ 384 ∧ R < 2 ^ 190 ∧
      ((∀ h : ℤ, (1 / 2 ^ 128 + 1 / 2 ^ 148 : ℝ) ≤ |u - (h + 1 / 2)|) →
        (((R + 2 ^ 127) / 2 ^ 128 : ℕ) : ℤ) = ⌊u + 1 / 2⌋ ∧
          -(((R + 2 ^ 127 - 1) / 2 ^ 128 : ℕ) : ℤ) = ⌊-u + 1 / 2⌋) := by
  intro A Lz L k q R u
  obtain ⟨hL0, hLb⟩ := neg_log_bound M (2 ^ 256) e (by positivity) hM1 hM2 he hehi helo
  have hLL : ((L : ℕ) : ℝ) = (Lz : ℝ) := by
    have : ((L : ℕ) : ℤ) = Lz := Int.toNat_of_nonneg hL0
    rw [← this]; push_cast; rfl
  rw [s_eq S M e hM] at hLb
  have hL' : |((L : ℕ) : ℝ) - (-log ((S : ℝ) / 2 ^ 254)) * B| < 288 := by rw [hLL]; exact hLb
  obtain ⟨h1, h2, h3⟩ := output_correct S sq k L lg hlg hS0 hS1 hsq rfl hL'
  exact ⟨hL0, h1, h2, h3⟩

/-- ctgauss_pair with no condition on v: each output is within 1/2 + 2^-128 + 2^-148 of
    its target, u for a >= 0 and -u for a < 0. -/
theorem ctgauss_pair_near (S sq M e lg : ℕ) (hlg : lg ≤ 96) (hS0 : 0 < S) (hS1 : S < 2 ^ 254)
    (hsq : sq ≤ S) (hM : M = S * 2 ^ (2 + e))
    (hM1 : 3 * 2 ^ 256 ≤ 4 * M) (hM2 : 2 * M < 3 * 2 ^ 256)
    (he : e ≤ 254) (hehi : M < 2 ^ 256 → e ≤ 253) (helo : 2 ^ 256 ≤ M → 1 ≤ e) :
    let A := Aof (zOf M (2 ^ 256))
    let Lz : ℤ := if M < 2 ^ 256 then e * LN2 + 2 * A else e * LN2 - 2 * A
    let L := Lz.toNat
    let k := 3 * 2 ^ (lg + 2) - 1
    let q := sq * k * L / (6 * S)
    let R := Nat.sqrt q
    let u := Real.sqrt ((k : ℝ) / 6 * ((sq : ℝ) / S) * (-log ((S : ℝ) / 2 ^ 254)))
    |(((R + 2 ^ 127) / 2 ^ 128 : ℕ) : ℝ) - u| ≤ 1 / 2 + (1 / 2 ^ 128 + 1 / 2 ^ 148) ∧
      |(-(((R + 2 ^ 127 - 1) / 2 ^ 128 : ℕ) : ℝ)) - -u| ≤ 1 / 2 + (1 / 2 ^ 128 + 1 / 2 ^ 148) := by
  intro A Lz L k q R u
  obtain ⟨hL0, hLb⟩ := neg_log_bound M (2 ^ 256) e (by positivity) hM1 hM2 he hehi helo
  have hLL : ((L : ℕ) : ℝ) = (Lz : ℝ) := by
    have : ((L : ℕ) : ℤ) = Lz := Int.toNat_of_nonneg hL0
    rw [← this]; push_cast; rfl
  rw [s_eq S M e hM] at hLb
  have hL' : |((L : ℕ) : ℝ) - (-log ((S : ℝ) / 2 ^ 254)) * B| < 288 := by rw [hLL]; exact hLb
  obtain ⟨h1, h2⟩ := output_near S sq k L lg hlg hS0 hS1 hsq rfl hL'
  refine ⟨h1, ?_⟩
  rw [neg_sub_neg, abs_sub_comm]
  exact h2

end Ctgauss
