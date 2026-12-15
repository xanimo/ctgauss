/-
ctgauss item 4, part 2: the series as the code evaluates it, in natural numbers.
Every mul_hi is `x * y / B` (floor; exact by item 3), RECIP[j] is `B / (2j+1)`,
and every add is exact because no value reaches B (proved here).
-/
import Ctgauss.Series

open Real Finset

namespace Ctgauss

/-- 2^256 -/
def B : ℕ := 2 ^ 256

/-- RECIP[j] = floor(2^256 / (2j + 1)) -/
def R (j : ℕ) : ℕ := B / (2 * j + 1)

/-- acc after n steps of the loop `for (j = 54; j >= 1; j--) acc = mul_hi(acc, w) + RECIP[j]`,
    starting from RECIP[55]; step n handles j = 55 - n. -/
def hor (W : ℕ) : ℕ → ℕ
  | 0 => R 55
  | n + 1 => hor W n * W / B + R (54 - n)

/-- The exact Horner value from index j: Σ_{i < 56 - j} w^i / (2 (j + i) + 1). -/
noncomputable def Sx (w : ℝ) (j : ℕ) : ℝ := ∑ i ∈ range (56 - j), w ^ i / (2 * ((j : ℝ) + i) + 1)

lemma Sx_55 (w : ℝ) : Sx w 55 = 1 / 111 := by
  simp [Sx]; norm_num

lemma Sx_rec (w : ℝ) {j : ℕ} (hj : j ≤ 54) :
    Sx w j = 1 / (2 * (j : ℝ) + 1) + w * Sx w (j + 1) := by
  unfold Sx
  rw [show 56 - j = (56 - (j + 1)) + 1 by omega, Finset.sum_range_succ', Finset.mul_sum]
  simp only [Nat.cast_zero, add_zero, pow_zero, Nat.cast_add, Nat.cast_one]
  rw [add_comm (∑ _ ∈ _, _)]
  congr 1
  refine Finset.sum_congr rfl fun i _ => ?_
  ring

lemma g_eq_Sx (w : ℝ) : w * Sx w 1 = g w := by
  unfold Sx g
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  push_cast; ring_nf

/-- floor division by a positive natural, as reals. -/
lemma natdiv_bounds (N D : ℕ) (hD : 0 < D) :
    (N : ℝ) / D - 1 < ((N / D : ℕ) : ℝ) ∧ ((N / D : ℕ) : ℝ) ≤ (N : ℝ) / D := by
  have h1 := Nat.div_add_mod N D
  have h2 := Nat.mod_lt N hD
  have hDr : (0 : ℝ) < D := by exact_mod_cast hD
  have e : (N : ℝ) = D * ((N / D : ℕ) : ℝ) + ((N % D : ℕ) : ℝ) := by exact_mod_cast h1.symm
  have hm : ((N % D : ℕ) : ℝ) < D := by exact_mod_cast h2
  have hm0 : (0 : ℝ) ≤ ((N % D : ℕ) : ℝ) := Nat.cast_nonneg _
  constructor
  · rw [e, add_div, mul_div_cancel_left₀ _ hDr.ne']
    have : ((N % D : ℕ) : ℝ) / D < 1 := (div_lt_one hDr).mpr hm
    linarith
  · rw [e, add_div, mul_div_cancel_left₀ _ hDr.ne']
    have : 0 ≤ ((N % D : ℕ) : ℝ) / D := div_nonneg hm0 hDr.le
    linarith

lemma B_pos : (0 : ℝ) < B := by unfold B; positivity

lemma Bnat_pos : 0 < B := by unfold B; positivity

/-- mul_hi as reals: x*y/B is within 1/B below (X/B)(Y/B). -/
lemma mulhi_bounds (X Y : ℕ) :
    (X : ℝ) / B * ((Y : ℝ) / B) - 1 / B < ((X * Y / B : ℕ) : ℝ) / B ∧
      ((X * Y / B : ℕ) : ℝ) / B ≤ (X : ℝ) / B * ((Y : ℝ) / B) := by
  obtain ⟨h1, h2⟩ := natdiv_bounds (X * Y) B Bnat_pos
  have hB := B_pos
  push_cast at h1 h2
  constructor
  · rw [lt_div_iff₀ hB]
    have : (X : ℝ) / B * ((Y : ℝ) / B) * B = X * Y / B := by field_simp
    rw [sub_mul, this, div_mul_cancel₀ _ hB.ne']; linarith
  · rw [div_le_iff₀ hB]
    have : (X : ℝ) / B * ((Y : ℝ) / B) * B = X * Y / B := by field_simp
    rw [this]; exact h2

lemma R_bounds (j : ℕ) :
    1 / (2 * (j : ℝ) + 1) - 1 / B < (R j : ℝ) / B ∧ (R j : ℝ) / B ≤ 1 / (2 * (j : ℝ) + 1) := by
  obtain ⟨h1, h2⟩ := natdiv_bounds B (2 * j + 1) (by omega)
  have hB := B_pos
  have hd : (0 : ℝ) < 2 * j + 1 := by positivity
  push_cast at h1 h2
  unfold R
  constructor
  · rw [lt_div_iff₀ hB, sub_mul, one_div_mul_cancel hB.ne']
    calc 1 / (2 * (j : ℝ) + 1) * B - 1 = (B : ℝ) / (2 * j + 1) - 1 := by ring
      _ < _ := h1
  · rw [div_le_iff₀ hB]
    calc ((B / (2 * j + 1) : ℕ) : ℝ) ≤ (B : ℝ) / (2 * j + 1) := h2
      _ = 1 / (2 * (j : ℝ) + 1) * B := by ring

/-- Horner error, scaled by B: after n steps, exact*B - 3 < acc ≤ exact*B, for w = W/B < 1/25. -/
lemma hor_err (W : ℕ) (hw : (W : ℝ) / B < 1 / 25) :
    ∀ n ≤ 54, Sx ((W : ℝ) / B) (55 - n) * B - 3 < (hor W n : ℝ) ∧
      (hor W n : ℝ) ≤ Sx ((W : ℝ) / B) (55 - n) * B := by
  have hB := B_pos
  have hw0 : (0 : ℝ) ≤ (W : ℝ) / B := by positivity
  intro n
  induction n with
  | zero =>
    intro _
    simp only [hor, Nat.sub_zero, Sx_55]
    obtain ⟨h1, h2⟩ := natdiv_bounds B (2 * 55 + 1) (by omega)
    unfold R
    push_cast at h1 h2 ⊢
    constructor <;> linarith
  | succ n ih =>
    intro hn
    obtain ⟨i1, i2⟩ := ih (by omega)
    obtain ⟨m1, m2⟩ := natdiv_bounds (hor W n * W) B Bnat_pos
    obtain ⟨r1, r2⟩ := natdiv_bounds B (2 * (54 - n) + 1) (by omega)
    have hrec := Sx_rec ((W : ℝ) / B) (j := 54 - n) (by omega)
    rw [show 54 - n + 1 = 55 - n by omega] at hrec
    rw [show 55 - (n + 1) = 54 - n by omega, hrec]
    simp only [hor]
    unfold R
    set w : ℝ := (W : ℝ) / B with hwdef
    set X : ℝ := Sx w (55 - n)
    have hq : ((hor W n * W : ℕ) : ℝ) / B = (hor W n : ℝ) * w := by
      rw [hwdef]; push_cast; ring
    rw [hq] at m1 m2
    have hd : (0 : ℝ) < 2 * ((54 - n : ℕ) : ℝ) + 1 := by positivity
    have hR : ((B : ℕ) : ℝ) / ((2 * (54 - n) + 1 : ℕ) : ℝ) = 1 / (2 * ((54 - n : ℕ) : ℝ) + 1) * B := by
      push_cast; ring
    rw [hR] at r1 r2
    push_cast
    have key1 : w * (X * B - (hor W n : ℝ)) ≤ w * 3 := mul_le_mul_of_nonneg_left (by linarith) hw0
    have key2 : w * ((hor W n : ℝ) - X * B) ≤ 0 :=
      mul_nonpos_of_nonneg_of_nonpos hw0 (by linarith)
    constructor <;> nlinarith

/-- Sx w j ≤ 25/24 / (2j+1) for w ∈ [0, 1/25]: so acc never reaches B. -/
lemma Sx_le (w : ℝ) (hw0 : 0 ≤ w) (hw : w ≤ 1 / 25) (j : ℕ) :
    Sx w j ≤ 25 / 24 * (1 / (2 * (j : ℝ) + 1)) := by
  unfold Sx
  have hd : (0 : ℝ) < 2 * j + 1 := by positivity
  calc ∑ i ∈ range (56 - j), w ^ i / (2 * ((j : ℝ) + i) + 1)
      ≤ ∑ i ∈ range (56 - j), w ^ i * (1 / (2 * (j : ℝ) + 1)) := by
        refine Finset.sum_le_sum fun i _ => ?_
        rw [div_eq_mul_one_div]
        gcongr
        linarith [(i.cast_nonneg : (0:ℝ) ≤ i)]
    _ = (∑ i ∈ range (56 - j), w ^ i) * (1 / (2 * (j : ℝ) + 1)) := by rw [Finset.sum_mul]
    _ ≤ 25 / 24 * (1 / (2 * (j : ℝ) + 1)) := by
        gcongr
        have hlt : w < 1 := by linarith
        have := geom_sum_Ico_le_of_lt_one (m := 0) (n := 56 - j) hw0 hlt
        simp only [Finset.range_eq_Ico, pow_zero] at this ⊢
        calc _ ≤ 1 / (1 - w) := this
          _ ≤ 25 / 24 := by rw [div_le_div_iff₀ (by linarith) (by norm_num)]; linarith

end Ctgauss
