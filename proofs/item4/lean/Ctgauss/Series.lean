/-
ctgauss item 4, part 1: the atanh series behind neg_log, from Mathlib's
`Real.hasSum_log_sub_log_of_abs_lt_one`. No axioms beyond Mathlib.
-/
import Mathlib

open Real Finset

namespace Ctgauss

/-- atanh, written through log so that Mathlib's series applies. -/
noncomputable def F (x : ℝ) : ℝ := (log (1 + x) - log (1 - x)) / 2

lemma hasSum_F {x : ℝ} (h : |x| < 1) :
    HasSum (fun k : ℕ => x ^ (2 * k + 1) / (2 * k + 1)) (F x) := by
  have := (Real.hasSum_log_sub_log_of_abs_lt_one h).div_const 2
  convert this using 1
  funext k
  have : (2 * (k : ℝ) + 1) ≠ 0 := by positivity
  field_simp
  rfl

/-- x^(n+1) - y^(n+1) ≤ (n+1) (x - y) x^n for 0 ≤ y ≤ x. -/
lemma pow_sub_pow_le {x y : ℝ} (hy : 0 ≤ y) (hxy : y ≤ x) (n : ℕ) :
    x ^ (n + 1) - y ^ (n + 1) ≤ (n + 1) * (x - y) * x ^ n := by
  have hx : 0 ≤ x := hy.trans hxy
  induction n with
  | zero => simp
  | succ n ih =>
    have h1 : y ^ (n + 1) ≤ x ^ (n + 1) := pow_le_pow_left₀ hy hxy _
    have hxy' : 0 ≤ x - y := by linarith
    calc x ^ (n + 1 + 1) - y ^ (n + 1 + 1)
        = x * (x ^ (n + 1) - y ^ (n + 1)) + y ^ (n + 1) * (x - y) := by ring
      _ ≤ x * ((n + 1) * (x - y) * x ^ n) + x ^ (n + 1) * (x - y) := by
          gcongr
      _ = ((n + 1 : ℕ) + 1 : ℝ) * (x - y) * x ^ (n + 1) := by push_cast; ring

lemma pow_le_pow_of_le {x y : ℝ} (hy : 0 ≤ y) (hxy : y ≤ x) (n : ℕ) : y ^ n ≤ x ^ n :=
  pow_le_pow_left₀ hy hxy n

/-- atanh is increasing and Lipschitz with constant 1/(1-a^2) below a. -/
lemma F_sub_le {a b : ℝ} (hb : 0 ≤ b) (hba : b ≤ a) (ha : a < 1) :
    0 ≤ F a - F b ∧ F a - F b ≤ (a - b) / (1 - a ^ 2) := by
  have ha0 : 0 ≤ a := hb.trans hba
  have habs : |a| < 1 := by rwa [abs_of_nonneg ha0]
  have hbbs : |b| < 1 := by rw [abs_of_nonneg hb]; linarith
  have hs := (hasSum_F habs).sub (hasSum_F hbbs)
  have hterm : ∀ k : ℕ, 0 ≤ a ^ (2 * k + 1) / (2 * k + 1) - b ^ (2 * k + 1) / (2 * k + 1) := by
    intro k
    rw [← sub_div]
    apply div_nonneg _ (by positivity)
    linarith [pow_le_pow_of_le hb hba (2 * k + 1)]
  refine ⟨?_, ?_⟩
  · exact hasSum_le (fun k => hterm k) hasSum_zero hs
  · have ha2 : a ^ 2 < 1 := by nlinarith
    have hg := (hasSum_geometric_of_lt_one (by positivity) ha2).mul_left (a - b)
    have := hasSum_le (fun k => ?_) hs hg
    · simpa [div_eq_mul_inv] using this
    · rw [← sub_div, div_le_iff₀ (by positivity)]
      have := pow_sub_pow_le hb hba (2 * k)
      calc a ^ (2 * k + 1) - b ^ (2 * k + 1) ≤ ((2 * k : ℕ) + 1) * (a - b) * a ^ (2 * k) := this
        _ = (a - b) * (a ^ 2) ^ k * (2 * k + 1) := by push_cast; rw [← pow_mul]; ring

/-- The polynomial the code evaluates: g(w) = Σ_{k=1}^{55} w^k / (2k+1). -/
noncomputable def g (w : ℝ) : ℝ := ∑ i ∈ range 55, w ^ (i + 1) / (2 * ((i : ℝ) + 1) + 1)

/-- F z = z + z g(z²) + tail, with 0 ≤ tail ≤ z^113 / (1 - z²). -/
lemma F_split {z : ℝ} (hz : 0 ≤ z) (hz1 : z < 1) :
    ∃ t, F z = z + z * g (z ^ 2) + t ∧ 0 ≤ t ∧ t ≤ z ^ 113 / (1 - z ^ 2) := by
  have habs : |z| < 1 := by rwa [abs_of_nonneg hz]
  have h := hasSum_F habs
  have htail := (hasSum_nat_add_iff' 56).mpr h
  refine ⟨F z - ∑ i ∈ range 56, z ^ (2 * i + 1) / (2 * i + 1), ?_, ?_, ?_⟩
  · have key : ∀ i : ℕ, z ^ (2 * (i + 1) + 1) / (2 * ((i + 1 : ℕ) : ℝ) + 1)
        = z * ((z ^ 2) ^ (i + 1) / (2 * ((i : ℝ) + 1) + 1)) := by
      intro i; push_cast; rw [← pow_mul, mul_div_assoc', ← pow_succ']
    have : ∑ i ∈ range 56, z ^ (2 * i + 1) / (2 * (i : ℝ) + 1) = z + z * g (z ^ 2) := by
      rw [Finset.sum_range_succ', g, Finset.mul_sum]
      rw [Finset.sum_congr rfl fun i _ => key i]
      simp
      ring
    rw [this]; ring
  · exact hasSum_le (fun k => by positivity) hasSum_zero htail
  · have hz2 : z ^ 2 < 1 := by nlinarith
    have hg := (hasSum_geometric_of_lt_one (by positivity) hz2).mul_left (z ^ 113)
    have := hasSum_le (fun k => ?_) htail hg
    · simpa [div_eq_mul_inv] using this
    · rw [div_le_iff₀ (by positivity)]
      have h1 : z ^ (2 * (k + 56) + 1) = z ^ 113 * (z ^ 2) ^ k := by
        rw [← pow_mul, ← pow_add]; congr 1; ring
      rw [h1]
      have : (1 : ℝ) ≤ 2 * ((k + 56 : ℕ) : ℝ) + 1 := by push_cast; linarith [(k.cast_nonneg : (0:ℝ) ≤ k)]
      nlinarith [show 0 ≤ z ^ 113 * (z ^ 2) ^ k by positivity]

/-- g is increasing and Lipschitz on [0, 1/25] with constant 55 (crude, enough here). -/
lemma g_sub_le {a b : ℝ} (hb : 0 ≤ b) (hba : b ≤ a) (ha : a ≤ 1) :
    0 ≤ g a - g b ∧ g a - g b ≤ 55 * (a - b) := by
  unfold g
  rw [← Finset.sum_sub_distrib]
  have hterm : ∀ i ∈ range 55, 0 ≤ a ^ (i + 1) / (2 * ((i : ℝ) + 1) + 1) - b ^ (i + 1) / (2 * ((i : ℝ) + 1) + 1)
      ∧ a ^ (i + 1) / (2 * ((i : ℝ) + 1) + 1) - b ^ (i + 1) / (2 * ((i : ℝ) + 1) + 1) ≤ a - b := by
    intro i _
    rw [← sub_div]
    have hd : (1 : ℝ) ≤ 2 * ((i : ℝ) + 1) + 1 := by linarith [(i.cast_nonneg : (0:ℝ) ≤ i)]
    have hp := pow_sub_pow_le hb hba i
    have hpi : a ^ i ≤ 1 := pow_le_one₀ (hb.trans hba) ha
    have hnn : 0 ≤ a ^ (i + 1) - b ^ (i + 1) := by linarith [pow_le_pow_of_le hb hba (i + 1)]
    refine ⟨div_nonneg hnn (by linarith), ?_⟩
    rw [div_le_iff₀ (by linarith)]
    have : ((i : ℝ) + 1) * (a - b) * a ^ i ≤ ((i : ℝ) + 1) * (a - b) := by
      have : 0 ≤ ((i : ℝ) + 1) * (a - b) := by
        have := (i.cast_nonneg : (0:ℝ) ≤ i); nlinarith
      nlinarith
    nlinarith [(i.cast_nonneg : (0:ℝ) ≤ i)]
  refine ⟨Finset.sum_nonneg fun i hi => (hterm i hi).1, ?_⟩
  calc _ ≤ ∑ _i ∈ range 55, (a - b) := Finset.sum_le_sum fun i hi => (hterm i hi).2
    _ = 55 * (a - b) := by simp; ring

end Ctgauss
