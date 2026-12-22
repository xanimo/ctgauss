/-
ctgauss item 4, part 4: L = e*LN2 +- 2A approximates -ln(s) * 2^256 to within 160 ulp.
-/
import Ctgauss.SeriesResult

open Real Finset

namespace Ctgauss

attribute [local irreducible] hor B

/-- LN2 as compiled (src/ctgauss.c, checked against the binary by item4/check_consts.py). -/
def LN2 : ℕ := 0xb17217f7d1cf79abc9e3b39803f2f6af40f343267298b62d8a0d175b8baafa2b

/-- log 2 = Σ 2/(2k+1) (1/3)^(2k+1), from Mathlib. -/
lemma hasSum_log2 :
    HasSum (fun k : ℕ => (2 : ℝ) * (1 / (2 * k + 1)) * (1 / 3) ^ (2 * k + 1)) (log 2) := by
  have := Real.hasSum_log_one_add_inv (a := 1) one_pos
  have e1 : (1 : ℝ) / (2 * 1 + 1) = 1 / 3 := by norm_num
  have e2 : (1 : ℝ) + 1⁻¹ = 2 := by norm_num
  rw [e1, e2] at this
  exact this

/-- The partial sum with 85 terms brackets log 2 to within 2^-269. -/
lemma log2_bracket :
    (∑ k ∈ range 85, (2 : ℝ) * (1 / (2 * k + 1)) * (1 / 3) ^ (2 * k + 1)) ≤ log 2 ∧
      log 2 ≤ (∑ k ∈ range 85, (2 : ℝ) * (1 / (2 * k + 1)) * (1 / 3) ^ (2 * k + 1))
        + 2 * (1 / 3) ^ 171 * (9 / 8) := by
  have h := hasSum_log2
  have hnn : ∀ k : ℕ, 0 ≤ (2 : ℝ) * (1 / (2 * k + 1)) * (1 / 3) ^ (2 * k + 1) := fun k => by positivity
  refine ⟨sum_le_hasSum _ (fun k _ => hnn k) h, ?_⟩
  have ht := (hasSum_nat_add_iff' 85).mpr h
  have hg := (hasSum_geometric_of_lt_one (r := (1 / 9 : ℝ)) (by norm_num) (by norm_num)).mul_left
    (2 * (1 / 3 : ℝ) ^ 171)
  have hle := hasSum_le (fun k => ?_) ht hg
  · have : (2 * (1 / 3 : ℝ) ^ 171) * (1 - 1 / 9)⁻¹ = 2 * (1 / 3) ^ 171 * (9 / 8) := by norm_num
    linarith
  · have h1 : ((1 : ℝ) / 3) ^ (2 * (k + 85) + 1) = (1 / 3) ^ 171 * (1 / 9) ^ k := by
      rw [show 2 * (k + 85) + 1 = 171 + 2 * k by ring, pow_add, pow_mul]; norm_num
    show (2 : ℝ) * (1 / (2 * ((k + 85 : ℕ) : ℝ) + 1)) * (1 / 3) ^ (2 * (k + 85) + 1)
      ≤ 2 * (1 / 3 : ℝ) ^ 171 * (1 / 9) ^ k
    rw [h1]
    have : (1 : ℝ) / (2 * ((k + 85 : ℕ) : ℝ) + 1) ≤ 1 := by
      rw [div_le_one (by positivity)]; push_cast; linarith [(k.cast_nonneg : (0:ℝ) ≤ k)]
    have hp : (0 : ℝ) ≤ (1 / 3) ^ 171 * (1 / 9) ^ k := by positivity
    nlinarith

set_option maxRecDepth 100000 in
set_option maxHeartbeats 4000000 in
/-- LN2 = floor(log 2 * 2^256), by exact rational arithmetic on the bracket. -/
lemma LN2_floor : (LN2 : ℝ) ≤ log 2 * B ∧ log 2 * B < LN2 + 1 := by
  obtain ⟨l1, l2⟩ := log2_bracket
  have hB : (B : ℝ) = 2 ^ 256 := by unfold B; norm_num
  rw [hB]
  set P := ∑ k ∈ range 85, (2 : ℝ) * (1 / (2 * k + 1)) * (1 / 3) ^ (2 * k + 1) with hP
  have hPv : P = ∑ k ∈ range 85, (2 : ℚ) * (1 / (2 * k + 1)) * (1 / 3) ^ (2 * k + 1) := by
    rw [hP]; push_cast; rfl
  have e1 : (LN2 : ℝ) ≤ P * 2 ^ 256 := by
    rw [hPv]
    have : (LN2 : ℚ) ≤ (∑ k ∈ range 85, (2 : ℚ) * (1 / (2 * k + 1)) * (1 / 3) ^ (2 * k + 1)) * 2 ^ 256 := by
      unfold LN2; simp only [Finset.sum_range_succ, Finset.sum_range_zero]; norm_num
    exact_mod_cast this
  have e2 : (P + 2 * (1 / 3) ^ 171 * (9 / 8)) * 2 ^ 256 < (LN2 : ℝ) + 1 := by
    rw [hP]; unfold LN2; simp only [Finset.sum_range_succ, Finset.sum_range_zero]; norm_num
  constructor <;> nlinarith [show (0 : ℝ) < 2 ^ 256 by positivity]

set_option maxRecDepth 100000 in
lemma LN2_half : (B : ℝ) / 2 ≤ LN2 := by
  have : ((2 ^ 256 : ℕ) : ℝ) / 2 ≤ (LN2 : ℝ) := by unfold LN2; norm_num
  unfold B; exact this

/-- ln m = ±2 atanh(ζ) for m = M/O, ζ = |M - O| / (M + O). -/
lemma log_m (M O : ℝ) (hO : 0 < O) (hM : 0 < M) :
    (O ≤ M → log (M / O) = 2 * F ((M - O) / (M + O))) ∧
      (M < O → log (M / O) = -(2 * F ((O - M) / (M + O)))) := by
  have hMO : 0 < M + O := by linarith
  constructor
  · intro _
    unfold F
    have h1 : 1 + (M - O) / (M + O) = 2 * M / (M + O) := by field_simp; ring
    have h2 : 1 - (M - O) / (M + O) = 2 * O / (M + O) := by field_simp; ring
    rw [h1, h2, ← Real.log_div (by positivity) (by positivity)]
    have : 2 * M / (M + O) / (2 * O / (M + O)) = M / O := by field_simp
    rw [this]; ring
  · intro _
    unfold F
    have h1 : 1 + (O - M) / (M + O) = 2 * O / (M + O) := by field_simp; ring
    have h2 : 1 - (O - M) / (M + O) = 2 * M / (M + O) := by field_simp; ring
    rw [h1, h2, ← Real.log_div (by positivity) (by positivity)]
    have : 2 * O / (M + O) / (2 * M / (M + O)) = (M / O)⁻¹ := by field_simp
    rw [this, Real.log_inv]; ring

/-- The z the code divides out: floor(|M - O| * 2^256 / (M + O)). -/
def zOf (M O : ℕ) : ℕ := (if O ≤ M then M - O else O - M) * B / (M + O)

/-- A as the code computes it from z. -/
def Aof (Z : ℕ) : ℕ := Z + Z * (hor (Z * Z / B) 54 * (Z * Z / B) / B) / B

lemma Aof_eq (Z : ℕ) :
    Aof Z = (let W := Z * Z / B; let T := hor W 54 * W / B; Z + Z * T / B) := rfl

attribute [local irreducible] LN2

set_option maxHeartbeats 4000000 in
/-- Main lemma of neg_log. M is the mantissa scaled by O (the code has O = 2^256, with M the shifted S or twice it), with
    3/4 <= M/O < 3/2; s = M / (O 2^e); L = e LN2 + 2A when M < O, else e LN2 - 2A.
    Then 0 <= L and |L - (-ln s) 2^256| < 288. -/
theorem neg_log_bound (M O e : ℕ) (hO : 0 < O) (hM1 : 3 * O ≤ 4 * M) (hM2 : 2 * M < 3 * O)
    (he : e ≤ 254) (hehi : M < O → e ≤ 253) (helo : O ≤ M → 1 ≤ e) :
    let A := Aof (zOf M O)
    let L : ℤ := if M < O then e * LN2 + 2 * A else e * LN2 - 2 * A
    0 ≤ L ∧ |(L : ℝ) - (-log ((M : ℝ) / (O * 2 ^ e))) * B| < 288 := by
  intro A L
  have hB := B_pos
  have hOr : (0 : ℝ) < O := by exact_mod_cast hO
  have hMn : 0 < M := by omega
  have hMr : (0 : ℝ) < M := by exact_mod_cast hMn
  have hM1r : 3 * (O : ℝ) ≤ 4 * M := by exact_mod_cast hM1
  have hM2r : 2 * (M : ℝ) < 3 * O := by exact_mod_cast hM2
  have hls : -log ((M : ℝ) / (O * 2 ^ e)) = e * log 2 - log ((M : ℝ) / O) := by
    rw [← div_div, Real.log_div (by positivity) (by positivity), Real.log_pow]; ring
  rw [hls]
  obtain ⟨n1, n2⟩ := LN2_floor
  have hLN2 := LN2_half
  have he0 : (0 : ℝ) ≤ e := Nat.cast_nonneg _
  have n1e := mul_le_mul_of_nonneg_left n1 he0
  have n2e := mul_le_mul_of_nonneg_left n2.le he0
  by_cases hhi : M < O
  · have hhir : (M : ℝ) < O := by exact_mod_cast hhi
    set ζ : ℝ := ((O : ℝ) - M) / (M + O) with hζ
    have hζ0 : 0 ≤ ζ := div_nonneg (by linarith) (by positivity)
    have hζ5 : ζ < 1 / 5 := by rw [div_lt_iff₀ (by positivity)]; linarith
    have hZ : zOf M O = (O - M) * B / (M + O) := by simp [zOf, show ¬ O ≤ M by omega]
    obtain ⟨z1, z2⟩ := natdiv_bounds ((O - M) * B) (M + O) (by omega)
    have hcast : (((O - M) * B : ℕ) : ℝ) / ((M + O : ℕ) : ℝ) = ζ * B := by
      rw [Nat.cast_mul, Nat.cast_sub hhi.le, hζ]; push_cast; ring
    rw [hcast, ← hZ] at z1 z2
    obtain ⟨s1, s2, s3⟩ := series_result ζ (zOf M O) hζ0 hζ5 z1 z2
    have hA : (A : ℝ) = ((Aof (zOf M O) : ℕ) : ℝ) := rfl
    rw [Aof_eq] at hA
    rw [← hA] at s1 s2 s3
    rw [(log_m (M : ℝ) O hOr hMr).2 hhir]
    have hL : (L : ℝ) = e * LN2 + 2 * A := by simp [L, hhi]
    have he' : (e : ℝ) ≤ 253 := by exact_mod_cast hehi hhi
    refine ⟨by simp only [L, hhi, if_true]; positivity, ?_⟩
    rw [hL, abs_lt]
    constructor <;> nlinarith
  · have hlo : O ≤ M := by omega
    have hlor : (O : ℝ) ≤ M := by exact_mod_cast hlo
    set ζ : ℝ := ((M : ℝ) - O) / (M + O) with hζ
    have hζ0 : 0 ≤ ζ := div_nonneg (by linarith) (by positivity)
    have hζ5 : ζ < 1 / 5 := by rw [div_lt_iff₀ (by positivity)]; linarith
    have hZ : zOf M O = (M - O) * B / (M + O) := by simp [zOf, hlo]
    obtain ⟨z1, z2⟩ := natdiv_bounds ((M - O) * B) (M + O) (by omega)
    have hcast : (((M - O) * B : ℕ) : ℝ) / ((M + O : ℕ) : ℝ) = ζ * B := by
      rw [Nat.cast_mul, Nat.cast_sub hlo, hζ]; push_cast; ring
    rw [hcast, ← hZ] at z1 z2
    obtain ⟨s1, s2, s3⟩ := series_result ζ (zOf M O) hζ0 hζ5 z1 z2
    have hA : (A : ℝ) = ((Aof (zOf M O) : ℕ) : ℝ) := rfl
    rw [Aof_eq] at hA
    rw [← hA] at s1 s2 s3
    rw [(log_m (M : ℝ) O hOr hMr).1 hlor]
    have hL : (L : ℝ) = e * LN2 - 2 * A := by simp [L, hhi]
    have he1 : (1 : ℝ) ≤ e := by exact_mod_cast helo hlo
    have he' : (e : ℝ) ≤ 254 := by exact_mod_cast he
    refine ⟨?_, ?_⟩
    · have : (0 : ℝ) ≤ L := by
        rw [hL]; nlinarith [mul_le_mul_of_nonneg_right he1 (show (0:ℝ) ≤ LN2 by positivity), hB]
      exact_mod_cast this
    have hid : (L : ℝ) - (e * log 2 - 2 * F ζ) * B = e * (LN2 - log 2 * B) + 2 * (F ζ * B - A) := by
      rw [hL]; ring
    have p1 : e * (LN2 - log 2 * B) ≤ 0 := by nlinarith
    have p2 : -(e : ℝ) ≤ e * (LN2 - log 2 * B) := by nlinarith
    rw [hid, abs_lt]
    constructor <;> nlinarith

end Ctgauss
