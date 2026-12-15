/-
ctgauss item 4, part 3: A = z + mul_hi(z, mul_hi(acc_1, w)) is within 17 ulp below
atanh(zeta) * 2^256, for z = floor(zeta * 2^256) and 0 <= zeta < 1/5.
-/
import Ctgauss.Horner

open Real Finset

namespace Ctgauss

-- keep the elaborator from unfolding the 54-step Horner recursion and 2^256
attribute [local irreducible] hor B

lemma F_zero : F 0 = 0 := by simp [F]

set_option maxHeartbeats 2000000 in
set_option linter.constructorNameAsVariable false in
/-- The series result of neg_log. W, T, P and A are exactly the integers the code computes
    (mul_hi is floor(x*y/2^256), item 3; the adds cannot wrap, see `series_result`). -/
theorem series_result (ζ : ℝ) (Z : ℕ) (h0 : 0 ≤ ζ) (h5 : ζ < 1 / 5)
    (hZ1 : ζ * B - 1 < Z) (hZ2 : (Z : ℝ) ≤ ζ * B) :
    let W := Z * Z / B
    let T := hor W 54 * W / B
    let A := Z + Z * T / B
    F ζ * B - 17 < A ∧ (A : ℝ) ≤ F ζ * B ∧ (A : ℝ) ≤ 5 / 24 * B := by
  intro W T A
  have hB := B_pos
  have hBne : (B : ℝ) ≠ 0 := hB.ne'
  set z : ℝ := (Z : ℝ) / B with hzdef
  have hZB : (Z : ℝ) = z * B := by rw [hzdef]; field_simp
  have hz0 : 0 ≤ z := by positivity
  have hzζ : z ≤ ζ := by rw [hzdef, div_le_iff₀ hB]; linarith
  have hz5 : z < 1 / 5 := by linarith
  -- W
  obtain ⟨w1, w2⟩ := natdiv_bounds (Z * Z) B Bnat_pos
  have hZZ : ((Z * Z : ℕ) : ℝ) / B = z * z * B := by push_cast; rw [hZB]; field_simp
  rw [hZZ] at w1 w2
  set w : ℝ := (W : ℝ) / B with hwdef
  have hWB : (W : ℝ) = w * B := by rw [hwdef]; field_simp
  have hw0 : 0 ≤ w := by positivity
  have hwz : w ≤ z ^ 2 := by
    have : w * B ≤ z * z * B := by rw [← hWB]; exact w2
    nlinarith
  have hzw : (z ^ 2 - w) * B < 1 := by nlinarith
  have hw25 : w < 1 / 25 := by nlinarith
  -- Horner
  obtain ⟨a1, a2⟩ := hor_err W (by rw [← hwdef]; exact hw25) 54 le_rfl
  simp only [show 55 - 54 = 1 from rfl] at a1 a2
  rw [← hwdef] at a1 a2
  set a : ℝ := (hor W 54 : ℝ)
  have hgw := g_eq_Sx w
  -- T
  obtain ⟨t1, t2⟩ := natdiv_bounds (hor W 54 * W) B Bnat_pos
  have haW : ((hor W 54 * W : ℕ) : ℝ) / B = a * w := by push_cast; rw [hWB]; field_simp; simp only [a]; ring
  rw [haW] at t1 t2
  set Tr : ℝ := (T : ℝ)
  -- P
  obtain ⟨p1, p2⟩ := natdiv_bounds (Z * T) B Bnat_pos
  have hZT : ((Z * T : ℕ) : ℝ) / B = z * Tr := by push_cast; rw [hZB]; field_simp; rfl
  rw [hZT] at p1 p2
  set P : ℝ := ((Z * T / B : ℕ) : ℝ)
  have hA : (A : ℝ) = z * B + P := by simp only [A]; push_cast; rw [hZB]
  -- the six brackets
  obtain ⟨f1, f2⟩ := F_sub_le hz0 hzζ (by linarith)
  have hζ2 : 1 - ζ ^ 2 ≥ 24 / 25 := by nlinarith
  have b1 : (F ζ - F z) * B ≤ 25 / 24 := by
    have : (F ζ - F z) * B ≤ (ζ - z) * B / (1 - ζ ^ 2) := by
      calc (F ζ - F z) * B ≤ (ζ - z) / (1 - ζ ^ 2) * B := mul_le_mul_of_nonneg_right f2 hB.le
        _ = (ζ - z) * B / (1 - ζ ^ 2) := by ring
    have hzB : (ζ - z) * B ≤ 1 := by rw [sub_mul, ← hZB]; linarith
    calc (F ζ - F z) * B ≤ (ζ - z) * B / (1 - ζ ^ 2) := this
      _ ≤ 1 / (24 / 25) := by
          apply div_le_div₀ (by norm_num) hzB (by norm_num) hζ2
      _ = 25 / 24 := by norm_num
  have b1' : 0 ≤ (F ζ - F z) * B := mul_nonneg f1 hB.le
  obtain ⟨tl, htl, tl0, tl1⟩ := F_split hz0 (by linarith)
  have b2 : tl * B ≤ 1 := by
    have hz2 : 1 - z ^ 2 ≥ 24 / 25 := by nlinarith
    have hp : z ^ 113 ≤ (1 / 5 : ℝ) ^ 113 := pow_le_pow_left₀ hz0 hz5.le _
    have : tl ≤ (1 / 5 : ℝ) ^ 113 / (24 / 25) := by
      calc tl ≤ z ^ 113 / (1 - z ^ 2) := tl1
        _ ≤ (1 / 5 : ℝ) ^ 113 / (24 / 25) := div_le_div₀ (by positivity) hp (by norm_num) hz2
    have hnum : (1 / 5 : ℝ) ^ 113 / (24 / 25) * B ≤ 1 := by unfold B; norm_num
    nlinarith
  obtain ⟨g1, g2⟩ := g_sub_le hw0 hwz (by nlinarith)
  have b3 : z * (g (z ^ 2) - g w) * B ≤ 11 := by
    have : (g (z ^ 2) - g w) * B ≤ 55 := by nlinarith
    nlinarith [mul_le_mul_of_nonneg_left this hz0]
  have b3' : 0 ≤ z * (g (z ^ 2) - g w) * B := by
    have := mul_nonneg hz0 g1; nlinarith
  have b4 : z * (g w * B - w * a) ≤ 1 := by
    have h : g w * B - w * a = w * (Sx w 1 * B - a) := by rw [← hgw]; ring
    rw [h]
    have : w * (Sx w 1 * B - a) ≤ w * 3 := mul_le_mul_of_nonneg_left (by linarith) hw0
    nlinarith [mul_le_mul_of_nonneg_left this hz0]
  have b4' : 0 ≤ z * (g w * B - w * a) := by
    have h : g w * B - w * a = w * (Sx w 1 * B - a) := by rw [← hgw]; ring
    rw [h]; exact mul_nonneg hz0 (mul_nonneg hw0 (by linarith))
  have b5 : z * (a * w - Tr) ≤ 1 := by nlinarith [mul_le_mul_of_nonneg_left (show a * w - Tr ≤ 1 by linarith) hz0]
  have b5' : 0 ≤ z * (a * w - Tr) := mul_nonneg hz0 (by linarith)
  have decomp : F ζ * B - (z * B + P)
      = (F ζ - F z) * B + tl * B + z * (g (z ^ 2) - g w) * B + z * (g w * B - w * a)
        + z * (a * w - Tr) + (z * Tr - P) := by
    rw [htl]; ring
  have tl0' : 0 ≤ tl * B := mul_nonneg tl0 hB.le
  rw [hA]
  refine ⟨by linarith, by linarith, ?_⟩
  -- F ζ ≤ ζ / (1 - ζ²) ≤ (1/5)(25/24) < 1/2
  obtain ⟨_, fz⟩ := F_sub_le (le_refl 0) h0 (by linarith)
  rw [F_zero, sub_zero, sub_zero] at fz
  have : F ζ ≤ 1 / 5 * (25 / 24) := by
    calc F ζ ≤ ζ / (1 - ζ ^ 2) := fz
      _ ≤ (1 / 5) / (24 / 25) := div_le_div₀ (by norm_num) h5.le (by norm_num) hζ2
      _ = 1 / 5 * (25 / 24) := by norm_num
  nlinarith

end Ctgauss
