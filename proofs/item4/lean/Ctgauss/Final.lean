/-
ctgauss item 4, part 5: from |L - Lambda 2^256| < 288 to the output.
q = floor(sq k L / (6 S)) (divide, item 3), R = isqrt q (isqrt, item 3),
out = (R + 2^127) >> 128 for a >= 0 and -((R + 2^127 - 1) >> 128) for a < 0 (pair.c glue, CBMC).
-/
import Ctgauss.NegLog

open Real

set_option linter.constructorNameAsVariable false
set_option maxRecDepth 20000

namespace Ctgauss

attribute [local irreducible] hor B LN2

/-- Square-root perturbation: rho^2 <= Q < (rho + gap)^2 and |Q - u^2| <= eps, u >= 1/4. -/
lemma sqrt_close {u ρ ε gap Q : ℝ} (hu : 1 / 4 ≤ u) (hε : 0 ≤ ε) (hε1 : ε ≤ 1 / 1000)
    (hg : 0 < gap) (hg1 : gap ≤ 1 / 1000) (hρ : 0 ≤ ρ)
    (hQ1 : Q - u ^ 2 ≤ ε) (hQ2 : u ^ 2 - Q ≤ ε) (h1 : ρ ^ 2 ≤ Q) (h2 : Q < (ρ + gap) ^ 2) :
    -gap - 4 * ε < ρ - u ∧ ρ - u ≤ 4 * ε := by
  constructor
  · by_contra hc
    push Not at hc
    -- ρ + gap ≤ u - 4ε, so (ρ + gap)^2 ≤ (u - 4ε)^2 ≤ u^2 - 2ε < ... ≤ Q
    have h3 : 0 ≤ ρ + gap := by linarith
    have h4 : (ρ + gap) ^ 2 ≤ (u - 4 * ε) ^ 2 := by
      apply pow_le_pow_left₀ h3; linarith
    nlinarith
  · by_contra hc
    push Not at hc
    have h4 : (u + 4 * ε) ^ 2 ≤ ρ ^ 2 := by
      apply pow_le_pow_left₀ (by linarith); linarith
    nlinarith

lemma sqrt_small {u ρ ε Q : ℝ} (hu0 : 0 ≤ u) (hu : u < 1 / 4) (hε1 : ε ≤ 1 / 1000) (hρ : 0 ≤ ρ)
    (hQ1 : Q - u ^ 2 ≤ ε) (h1 : ρ ^ 2 ≤ Q) : ρ < 1 / 2 := by
  by_contra hc; push Not at hc; nlinarith

/-- Rounding transfer, a >= 0: m = floor(rho + 1/2) equals floor(u + 1/2) when |rho - u| < δ
    and u is at least δ away from every half-integer. -/
lemma round_pos {u ρ δ : ℝ} (m : ℤ) (hc1 : -δ < ρ - u) (hc2 : ρ - u < δ)
    (hd : ∀ h : ℤ, δ ≤ |u - (h + 1 / 2)|) (hm1 : (m : ℝ) ≤ ρ + 1 / 2) (hm2 : ρ + 1 / 2 < m + 1) :
    m = ⌊u + 1 / 2⌋ := by
  symm; rw [Int.floor_eq_iff]
  have d1 := hd (m - 1); have d2 := hd m
  push_cast at d1 d2
  constructor
  · by_contra h; push Not at h
    have : u - ((m : ℝ) - 1 + 1 / 2) < 0 := by linarith
    rw [abs_of_neg this] at d1; linarith
  · by_contra h; push Not at h
    have : 0 ≤ u - ((m : ℝ) + 1 / 2) := by linarith
    rw [abs_of_nonneg this] at d2; linarith

/-- Rounding transfer, a < 0: m = ceil(rho - 1/2) gives -m = floor(-u + 1/2). -/
lemma round_neg {u ρ δ : ℝ} (m : ℤ) (hc1 : -δ < ρ - u) (hc2 : ρ - u < δ)
    (hd : ∀ h : ℤ, δ ≤ |u - (h + 1 / 2)|) (hm1 : (m : ℝ) - 1 < ρ - 1 / 2) (hm2 : ρ - 1 / 2 ≤ m) :
    -m = ⌊-u + 1 / 2⌋ := by
  symm; rw [Int.floor_eq_iff]
  have d1 := hd (m - 1); have d2 := hd m
  push_cast at d1 d2 ⊢
  constructor
  · by_contra h; push Not at h
    have : 0 < u - ((m : ℝ) + 1 / 2) := by linarith
    rw [abs_of_pos this] at d2; linarith
  · by_contra h; push Not at h
    have : u - ((m : ℝ) - 1 + 1 / 2) ≤ 0 := by linarith
    rw [abs_of_nonpos this] at d1; linarith

/-- (R + h) / (2h) is floor(R/(2h) + 1/2). -/
lemma shift_pos_gen (R h : ℕ) (hh : 0 < h) :
    (((R + h) / (2 * h) : ℕ) : ℝ) ≤ (R : ℝ) / (2 * h) + 1 / 2 ∧
      (R : ℝ) / (2 * h) + 1 / 2 < (((R + h) / (2 * h) : ℕ) : ℝ) + 1 := by
  obtain ⟨h1, h2⟩ := natdiv_bounds (R + h) (2 * h) (by omega)
  have hr : (0 : ℝ) < h := by exact_mod_cast hh
  have e : ((R + h : ℕ) : ℝ) / ((2 * h : ℕ) : ℝ) = (R : ℝ) / (2 * h) + 1 / 2 := by
    push_cast; field_simp
  rw [e] at h1 h2
  constructor <;> linarith

/-- (R + h - 1) / (2h) is ceil(R/(2h) - 1/2). -/
lemma shift_neg_gen (R h : ℕ) (hh : 0 < h) :
    (((R + h - 1) / (2 * h) : ℕ) : ℝ) - 1 < (R : ℝ) / (2 * h) - 1 / 2 ∧
      (R : ℝ) / (2 * h) - 1 / 2 ≤ (((R + h - 1) / (2 * h) : ℕ) : ℝ) := by
  set D := 2 * h with hD
  set m := (R + h - 1) / D with hm
  have hD0 : 0 < D := by omega
  have hdm := Nat.div_add_mod (R + h - 1) D
  have hr := Nat.mod_lt (R + h - 1) hD0
  have i1 : D * m + 1 ≤ R + h := by rw [hm]; omega
  have i2 : R + h ≤ D * (m + 1) := by
    rw [← hm] at hdm
    rw [Nat.mul_add, Nat.mul_one]
    generalize D * m = t at hdm ⊢
    omega
  have i1r : (D : ℝ) * m + 1 ≤ R + h := by exact_mod_cast i1
  have i2r : (R : ℝ) + h ≤ D * (m + 1) := by exact_mod_cast i2
  have hDr : (D : ℝ) = 2 * h := by simp [hD]
  have hhr : (0 : ℝ) < h := by exact_mod_cast hh
  rw [hDr] at i1r i2r
  have key : (R : ℝ) / (2 * h) - 1 / 2 = ((R : ℝ) - h) / (2 * h) := by field_simp
  rw [key]
  constructor
  · rw [lt_div_iff₀ (by positivity)]; nlinarith
  · rw [div_le_iff₀ (by positivity)]; nlinarith

lemma shift_pos (R : ℕ) :
    (((R + 2 ^ 127) / 2 ^ 128 : ℕ) : ℝ) ≤ (R : ℝ) / 2 ^ 128 + 1 / 2 ∧
      (R : ℝ) / 2 ^ 128 + 1 / 2 < (((R + 2 ^ 127) / 2 ^ 128 : ℕ) : ℝ) + 1 := by
  have := shift_pos_gen R (2 ^ 127) (by positivity)
  rwa [show 2 * 2 ^ 127 = 2 ^ 128 by norm_num, show (2 : ℝ) * ((2 ^ 127 : ℕ) : ℝ) = 2 ^ 128 by norm_num] at this

lemma shift_neg (R : ℕ) :
    (((R + 2 ^ 127 - 1) / 2 ^ 128 : ℕ) : ℝ) - 1 < (R : ℝ) / 2 ^ 128 - 1 / 2 ∧
      (R : ℝ) / 2 ^ 128 - 1 / 2 ≤ (((R + 2 ^ 127 - 1) / 2 ^ 128 : ℕ) : ℝ) := by
  have := shift_neg_gen R (2 ^ 127) (by positivity)
  rwa [show 2 * 2 ^ 127 = 2 ^ 128 by norm_num, show (2 : ℝ) * ((2 ^ 127 : ℕ) : ℝ) = 2 ^ 128 by norm_num] at this

/-- |q - V B| ≤ E + 1 from the floor and |cL - V B| ≤ E. -/
lemma q_close {cL q VB E : ℝ} (h1 : cL - 1 < q) (h2 : q ≤ cL) (h3 : |cL - VB| ≤ E) :
    q - VB ≤ E + 1 ∧ VB - q ≤ E + 1 := by
  rw [abs_le] at h3; constructor <;> linarith

lemma scale_close {q V Bv E : ℝ} (hB : 0 < Bv) (h1 : q - V * Bv ≤ E) (h2 : V * Bv - q ≤ E) :
    q / Bv - V ≤ E / Bv ∧ V - q / Bv ≤ E / Bv := by
  constructor
  · rw [div_sub' hB.ne', div_le_div_iff_of_pos_right hB]; linarith
  · rw [sub_div' hB.ne', div_le_div_iff_of_pos_right hB]; linarith

lemma cL_close {c L Λ Bv : ℝ} (hc0 : 0 ≤ c) (hc : c ≤ 2 ^ 97) (hL : |L - Λ * Bv| < 288) :
    |c * L - c * Λ * Bv| ≤ 2 ^ 97 * 288 := by
  rw [show c * L - c * Λ * Bv = c * (L - Λ * Bv) by ring, abs_mul, abs_of_nonneg hc0]
  exact mul_le_mul hc hL.le (abs_nonneg _) (by positivity)

lemma rho_sq {R q : ℕ} {H : ℝ} (hH : 0 < H) (h1 : R ^ 2 ≤ q) (h2 : q < (R + 1) ^ 2) :
    ((R : ℝ) / H) ^ 2 ≤ (q : ℝ) / H ^ 2 ∧ (q : ℝ) / H ^ 2 < ((R : ℝ) / H + 1 / H) ^ 2 := by
  have a1 : ((R : ℝ)) ^ 2 ≤ q := by exact_mod_cast h1
  have a2 : (q : ℝ) < ((R : ℝ) + 1) ^ 2 := by exact_mod_cast h2
  constructor
  · rw [div_pow]; exact div_le_div_of_nonneg_right a1 (by positivity)
  · rw [← add_div, div_pow]; exact div_lt_div_of_pos_right a2 (by positivity)

lemma Lambda_range {S : ℕ} (hS0 : 0 < S) (hS1 : (S : ℝ) < 2 ^ 254) :
    0 ≤ -log ((S : ℝ) / 2 ^ 254) ∧ -log ((S : ℝ) / 2 ^ 254) ≤ 177 := by
  have hSr : (0 : ℝ) < S := by exact_mod_cast hS0
  constructor
  · rw [neg_nonneg]; apply Real.log_nonpos (by positivity)
    rw [div_le_one (by positivity)]; exact hS1.le
  · have hS1' : (1 : ℝ) ≤ S := by exact_mod_cast hS0
    have : -log ((S : ℝ) / 2 ^ 254) = 254 * log 2 - log S := by
      rw [Real.log_div (by positivity) (by positivity), Real.log_pow]; push_cast; ring
    rw [this]
    have := Real.log_nonneg hS1'
    have := Real.log_two_lt_d9
    linarith

lemma k_range {k lg : ℕ} (hlg : lg ≤ 96) (hk : k = 3 * 2 ^ (lg + 2) - 1) : (k : ℝ) / 6 ≤ 2 ^ 97 := by
  have h1 : 2 ^ (lg + 2) ≤ 2 ^ 98 := Nat.pow_le_pow_right (by norm_num) (by omega)
  have h2 : k ≤ 3 * 2 ^ 98 := by rw [hk]; omega
  have : (k : ℝ) ≤ 3 * 2 ^ 98 := by exact_mod_cast h2
  rw [div_le_iff₀ (by norm_num)]; linarith

lemma R_range {R q : ℕ} (hq : (q : ℝ) < 2 ^ 380) (hR : R ^ 2 ≤ q) : R < 2 ^ 190 := by
  by_contra h; push Not at h
  have a1 : ((2 : ℝ) ^ 190) ^ 2 ≤ (R : ℝ) ^ 2 := by
    have : (2 : ℝ) ^ 190 ≤ R := by exact_mod_cast h
    exact pow_le_pow_left₀ (by positivity) this 2
  have a2 : (R : ℝ) ^ 2 ≤ q := by exact_mod_cast hR
  have a3 : ((2 : ℝ) ^ 190) ^ 2 = 2 ^ 380 := by rw [← pow_mul]
  have a4 : (2 : ℝ) ^ 380 ≤ q := by rw [← a3]; exact a1.trans a2
  exact absurd hq (not_lt.mpr a4)

lemma eps_facts {ε : ℝ} (h : ε = (2 ^ 97 * 288 + 1) / 2 ^ 256) :
    0 ≤ ε ∧ ε ≤ 1 / 1000 ∧ 4 * ε ≤ 1 / 2 ^ 148 := by
  subst h; refine ⟨by positivity, by norm_num, by norm_num⟩

set_option maxHeartbeats 4000000 in
/-- The root before rounding: rho = R / 2^128 is within 2^-128 + 2^-148 of u when u >= 1/4 and
    below 1/2 when u < 1/4, with no condition on u. -/
theorem root_close (S sq k L lg : ℕ) (hlg : lg ≤ 96) (hS0 : 0 < S) (hS1 : S < 2 ^ 254)
    (hsq : sq ≤ S) (hk : k = 3 * 2 ^ (lg + 2) - 1)
    (hL : |(L : ℝ) - (-log ((S : ℝ) / 2 ^ 254)) * B| < 288) :
    let q := sq * k * L / (6 * S)
    let R := Nat.sqrt q
    let u := Real.sqrt ((k : ℝ) / 6 * ((sq : ℝ) / S) * (-log ((S : ℝ) / 2 ^ 254)))
    let δ : ℝ := 1 / 2 ^ 128 + 1 / 2 ^ 148
    q < 2 ^ 384 ∧ R < 2 ^ 190 ∧ 0 ≤ u ∧
      (1 / 4 ≤ u → -δ < (R : ℝ) / 2 ^ 128 - u ∧ (R : ℝ) / 2 ^ 128 - u < δ) ∧
      (u < 1 / 4 → (R : ℝ) / 2 ^ 128 < 1 / 2) := by
  intro q R u δ
  have hBH : (B : ℝ) = ((2 : ℝ) ^ 128) ^ 2 := by unfold B; norm_num
  have hBp : (0 : ℝ) < B := B_pos
  have hSr : (0 : ℝ) < S := by exact_mod_cast hS0
  have hS1r : (S : ℝ) < 2 ^ 254 := by
    have := Nat.cast_lt (α := ℝ) |>.mpr hS1
    rwa [Nat.cast_pow, Nat.cast_ofNat] at this
  obtain ⟨hΛ0, hΛ88⟩ := Lambda_range hS0 hS1r
  set Λ : ℝ := -log ((S : ℝ) / 2 ^ 254) with hΛ
  have hk6 := k_range hlg hk
  have hk0 : (0 : ℝ) ≤ (k : ℝ) / 6 := by positivity
  have hc1 : (sq : ℝ) / S ≤ 1 := by rw [div_le_one hSr]; exact_mod_cast hsq
  have hc0 : (0 : ℝ) ≤ (sq : ℝ) / S := by positivity
  set c : ℝ := (k : ℝ) / 6 * ((sq : ℝ) / S) with hcdef
  have hc : c ≤ 2 ^ 97 := by
    calc c ≤ 2 ^ 97 * 1 := mul_le_mul hk6 hc1 hc0 (by positivity)
      _ = 2 ^ 97 := by ring
  have hc0' : 0 ≤ c := mul_nonneg hk0 hc0
  set V : ℝ := c * Λ with hV
  have hV0 : 0 ≤ V := mul_nonneg hc0' hΛ0
  have hu2 : u ^ 2 = V := Real.sq_sqrt hV0
  have hu0 : 0 ≤ u := Real.sqrt_nonneg _
  -- q = floor(N / (6S)) with N/(6S) = c L
  obtain ⟨q1, q2⟩ := natdiv_bounds (sq * k * L) (6 * S) (by omega)
  have hN : ((sq * k * L : ℕ) : ℝ) / ((6 * S : ℕ) : ℝ) = c * L := by
    rw [hcdef]; push_cast; field_simp
  rw [hN] at q1 q2
  have hcl := cL_close hc0' hc hL
  rw [show c * Λ * B = V * B by rw [hV]] at hcl
  obtain ⟨e1, e2⟩ := q_close q1 q2 hcl
  obtain ⟨f1, f2⟩ := scale_close hBp e1 e2
  set ε : ℝ := (2 ^ 97 * 288 + 1) / 2 ^ 256 with hεdef
  obtain ⟨hε0, hε1, h4ε⟩ := eps_facts hεdef
  have hEB : (2 ^ 97 * 288 + 1) / (B : ℝ) = ε := by
    rw [hεdef, hBH]; norm_num
  rw [hEB] at f1 f2
  rw [← hu2] at f1 f2
  -- ranges
  have hVmax : V ≤ 2 ^ 97 * 177 := by rw [hV]; exact mul_le_mul hc hΛ88 hΛ0 (by positivity)
  have hq380 : ((q : ℕ) : ℝ) < 2 ^ 380 := by
    have hQ : ((q : ℕ) : ℝ) / B ≤ 2 ^ 97 * 177 + 1 / 1000 := by rw [hu2] at f1; linarith
    rw [div_le_iff₀ hBp, hBH] at hQ
    have b1 : (2 ^ 97 * 177 + 1 / 1000 : ℝ) ≤ 2 ^ 105 := by
      have : (2 : ℝ) ^ 105 = 2 ^ 97 * 256 := by rw [show (105 : ℕ) = 97 + 8 by rfl, pow_add]; norm_num
      rw [this]; have : (0 : ℝ) < 2 ^ 97 := by positivity
      nlinarith
    have b2 : (2 : ℝ) ^ 105 * ((2 : ℝ) ^ 128) ^ 2 = 2 ^ 361 := by rw [← pow_mul, ← pow_add]
    have b3 : (2 : ℝ) ^ 361 < 2 ^ 380 := pow_lt_pow_right₀ (by norm_num) (by norm_num)
    have b4 : (2 ^ 97 * 177 + 1 / 1000 : ℝ) * ((2 : ℝ) ^ 128) ^ 2 ≤ 2 ^ 105 * ((2 : ℝ) ^ 128) ^ 2 :=
      mul_le_mul_of_nonneg_right b1 (by positivity)
    calc ((q : ℕ) : ℝ) ≤ (2 ^ 97 * 177 + 1 / 1000 : ℝ) * ((2 : ℝ) ^ 128) ^ 2 := hQ
      _ ≤ 2 ^ 105 * ((2 : ℝ) ^ 128) ^ 2 := b4
      _ = 2 ^ 361 := b2
      _ < 2 ^ 380 := b3
  have hRsq := Nat.sqrt_le' q
  have hRlt := Nat.lt_succ_sqrt' q
  have hR190 : R < 2 ^ 190 := R_range hq380 hRsq
  have hq384 : q < 2 ^ 384 := by
    have : ((q : ℕ) : ℝ) < 2 ^ 384 := by
      have : (2 : ℝ) ^ 380 ≤ 2 ^ 384 := pow_le_pow_right₀ (by norm_num) (by norm_num)
      exact lt_of_lt_of_le hq380 this
    exact_mod_cast this
  obtain ⟨hρ1, hρ2⟩ := rho_sq (H := 2 ^ 128) (by positivity) hRsq (by simpa using hRlt)
  rw [← hBH] at hρ1 hρ2
  set ρ : ℝ := (R : ℝ) / 2 ^ 128 with hρdef
  have hρ0 : 0 ≤ ρ := by positivity
  refine ⟨hq384, hR190, hu0, fun hu4 => ?_, fun hu4 => sqrt_small hu0 hu4 hε1 hρ0 f1 hρ1⟩
  obtain ⟨c1, c2⟩ := sqrt_close (gap := 1 / 2 ^ 128) hu4 hε0 hε1 (by positivity) (by norm_num)
    hρ0 f1 f2 hρ1 hρ2
  have hδ : δ = 1 / 2 ^ 128 + 1 / 2 ^ 148 := rfl
  have hg : (0 : ℝ) < 1 / 2 ^ 148 := by positivity
  have hg2 : (0 : ℝ) < 1 / 2 ^ 128 := by positivity
  constructor
  · rw [hδ]; linarith
  · rw [hδ]; exact lt_of_le_of_lt (c2.trans h4ε) (lt_add_of_pos_left _ hg2)

/-- The output theorem. Lambda = -ln(S / 2^254) and u = |v| = sqrt(K x^2 Lambda / s) with
    K = k/6 and x^2/s = sq/S. If u is at least 2^-128 + 2^-148 from every half-integer, the
    code's outputs for a >= 0 and for a < 0 are floor(u + 1/2) and floor(-u + 1/2). Also q fits
    the 384 bits isqrt reads, and R < 2^190 (the bound the pair.c glue proof assumed). -/
theorem output_correct (S sq k L lg : ℕ) (hlg : lg ≤ 96) (hS0 : 0 < S) (hS1 : S < 2 ^ 254)
    (hsq : sq ≤ S) (hk : k = 3 * 2 ^ (lg + 2) - 1)
    (hL : |(L : ℝ) - (-log ((S : ℝ) / 2 ^ 254)) * B| < 288) :
    let q := sq * k * L / (6 * S)
    let R := Nat.sqrt q
    let u := Real.sqrt ((k : ℝ) / 6 * ((sq : ℝ) / S) * (-log ((S : ℝ) / 2 ^ 254)))
    let δ : ℝ := 1 / 2 ^ 128 + 1 / 2 ^ 148
    q < 2 ^ 384 ∧ R < 2 ^ 190 ∧
      ((∀ h : ℤ, δ ≤ |u - (h + 1 / 2)|) →
        (((R + 2 ^ 127) / 2 ^ 128 : ℕ) : ℤ) = ⌊u + 1 / 2⌋ ∧
          -(((R + 2 ^ 127 - 1) / 2 ^ 128 : ℕ) : ℤ) = ⌊-u + 1 / 2⌋) := by
  intro q R u δ
  obtain ⟨hq384, hR190, hu0, hbig, hsmall⟩ := root_close S sq k L lg hlg hS0 hS1 hsq hk hL
  have hu0 : 0 ≤ u := hu0
  have hbig : 1 / 4 ≤ u → -δ < (R : ℝ) / 2 ^ 128 - u ∧ (R : ℝ) / 2 ^ 128 - u < δ := hbig
  have hsmall : u < 1 / 4 → (R : ℝ) / 2 ^ 128 < 1 / 2 := hsmall
  refine ⟨hq384, hR190, ?_⟩
  intro hd
  set ρ : ℝ := (R : ℝ) / 2 ^ 128 with hρdef
  obtain ⟨p1, p2⟩ := shift_pos R
  obtain ⟨m1, m2⟩ := shift_neg R
  rw [← hρdef] at p1 p2 m1 m2
  by_cases hu4 : 1 / 4 ≤ u
  · obtain ⟨k1, k2⟩ := hbig hu4
    refine ⟨round_pos _ k1 k2 hd (by rw [Int.cast_natCast]; exact p1) (by rw [Int.cast_natCast]; exact p2), ?_⟩
    exact round_neg _ k1 k2 hd (by rw [Int.cast_natCast]; exact m1) (by rw [Int.cast_natCast]; exact m2)
  · push Not at hu4
    have hρh := hsmall hu4
    have z1 : ((R + 2 ^ 127) / 2 ^ 128 : ℕ) = 0 := by
      have : (((R + 2 ^ 127) / 2 ^ 128 : ℕ) : ℝ) < 1 := by linarith
      have : ((R + 2 ^ 127) / 2 ^ 128 : ℕ) < 1 := by exact_mod_cast this
      omega
    have z2 : ((R + 2 ^ 127 - 1) / 2 ^ 128 : ℕ) = 0 := by
      have : (((R + 2 ^ 127 - 1) / 2 ^ 128 : ℕ) : ℝ) < 1 := by linarith
      have : ((R + 2 ^ 127 - 1) / 2 ^ 128 : ℕ) < 1 := by exact_mod_cast this
      omega
    rw [z1, z2]
    constructor
    · symm; rw [Int.floor_eq_iff]; push_cast; constructor <;> linarith
    · symm; rw [Int.floor_eq_iff]; push_cast; constructor <;> linarith

/-- With no condition on u, both shifted outputs are within 1/2 + 2^-128 + 2^-148 of u. The
    output for a < 0 is the negative of the second and its target is -u. -/
theorem output_near (S sq k L lg : ℕ) (hlg : lg ≤ 96) (hS0 : 0 < S) (hS1 : S < 2 ^ 254)
    (hsq : sq ≤ S) (hk : k = 3 * 2 ^ (lg + 2) - 1)
    (hL : |(L : ℝ) - (-log ((S : ℝ) / 2 ^ 254)) * B| < 288) :
    let q := sq * k * L / (6 * S)
    let R := Nat.sqrt q
    let u := Real.sqrt ((k : ℝ) / 6 * ((sq : ℝ) / S) * (-log ((S : ℝ) / 2 ^ 254)))
    let δ : ℝ := 1 / 2 ^ 128 + 1 / 2 ^ 148
    |(((R + 2 ^ 127) / 2 ^ 128 : ℕ) : ℝ) - u| ≤ 1 / 2 + δ ∧
      |(((R + 2 ^ 127 - 1) / 2 ^ 128 : ℕ) : ℝ) - u| ≤ 1 / 2 + δ := by
  intro q R u δ
  obtain ⟨-, -, hu0, hbig, hsmall⟩ := root_close S sq k L lg hlg hS0 hS1 hsq hk hL
  have hu0 : 0 ≤ u := hu0
  have hbig : 1 / 4 ≤ u → -δ < (R : ℝ) / 2 ^ 128 - u ∧ (R : ℝ) / 2 ^ 128 - u < δ := hbig
  have hsmall : u < 1 / 4 → (R : ℝ) / 2 ^ 128 < 1 / 2 := hsmall
  have hδ : δ = 1 / 2 ^ 128 + 1 / 2 ^ 148 := rfl
  have hδ0 : (0 : ℝ) < 1 / 2 ^ 128 + 1 / 2 ^ 148 := by positivity
  rw [hδ]
  set ρ : ℝ := (R : ℝ) / 2 ^ 128 with hρdef
  have hρ0 : 0 ≤ ρ := by positivity
  obtain ⟨p1, p2⟩ := shift_pos R
  obtain ⟨m1, m2⟩ := shift_neg R
  rw [← hρdef] at p1 p2 m1 m2
  by_cases hu4 : 1 / 4 ≤ u
  · obtain ⟨k1, k2⟩ := hbig hu4
    rw [hδ] at k1 k2
    constructor <;> rw [abs_le] <;> constructor <;> linarith
  · push Not at hu4
    have hρh := hsmall hu4
    have z1 : ((R + 2 ^ 127) / 2 ^ 128 : ℕ) = 0 := by
      have : (((R + 2 ^ 127) / 2 ^ 128 : ℕ) : ℝ) < 1 := by linarith
      have : ((R + 2 ^ 127) / 2 ^ 128 : ℕ) < 1 := by exact_mod_cast this
      omega
    have z2 : ((R + 2 ^ 127 - 1) / 2 ^ 128 : ℕ) = 0 := by
      have : (((R + 2 ^ 127 - 1) / 2 ^ 128 : ℕ) : ℝ) < 1 := by linarith
      have : ((R + 2 ^ 127 - 1) / 2 ^ 128 : ℕ) < 1 := by exact_mod_cast this
      omega
    rw [z1, z2, Nat.cast_zero]
    constructor <;> rw [abs_le] <;> constructor <;> linarith

end Ctgauss
