/-
Paper 1, the numbers for the film, with the holding time and the attempt time left free (the section on magnetic grains in the supplement).

Let `R` be twice the holding time divided by the attempt time, and at least `10 ^ 16`. A grain whose barrier is `x`, in units of `k T`, contributes at most `x / (log R + 4)` binary digits to the first bound, and carries at most
`x / (log R + 6)` binary digits in Shannon's sense. The grains may have different attempt times, if none is longer than the one that is used.
-/
import AsNearAsACodeCanCome

set_option autoImplicit false

namespace Paper1
open Finset

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- the logarithm of the number `R` -/
theorem a_long_time {R : ℝ} (long : 10 ^ 16 ≤ R) : 36.8 ≤ Real.log R := by
  rw [Real.le_log_iff_exp_le (by linarith)]
  have e1 := Real.exp_one_lt_d9
  have a : Real.exp 36.8 = Real.exp 1 ^ 36 * Real.exp 0.8 := by rw [← Real.exp_nat_mul, ← Real.exp_add]; norm_num
  have b : Real.exp 0.8 ≤ 2.2256 := by
    have q : Real.exp 0.8 ^ 5 = Real.exp 1 ^ 4 := by rw [← Real.exp_nat_mul, ← Real.exp_nat_mul]; norm_num
    refine le_of_pow_le_pow_left₀ (n := 5) (by norm_num) (by norm_num) ?_
    rw [q]
    exact (pow_le_pow_left₀ (Real.exp_pos _).le e1.le 4).trans (by norm_num)
  have c : Real.exp 1 ^ 36 ≤ 4.3113e15 := (pow_le_pow_left₀ (Real.exp_pos _).le e1.le 36).trans (by norm_num)
  rw [a]
  calc _ ≤ 4.3113e15 * 2.2256 := mul_le_mul c b (Real.exp_pos _).le (by norm_num)
    _ ≤ (10 : ℝ) ^ 16 := by norm_num
    _ ≤ R := long

/-- **The first number.** What a grain contributes to the first bound is at most its barrier divided by `log R + 4` -/
theorem what_a_grain_gives_at_any_time {R x : ℝ} (long : 10 ^ 16 ≤ R) (hx : 1 ≤ x) : 1 + Real.exp (-(R * Real.exp (-x))) ≤ Real.exp (x / (Real.log R + 4) * Real.log 2) := by
  have l1 := Real.log_two_lt_d9
  have l0 := Real.log_two_gt_d9
  have e1 := Real.exp_one_lt_d9
  have e0 := Real.exp_one_gt_d9
  have hl := a_long_time long
  have R0 : 0 < R := by linarith
  set l := Real.log R + 4 with hL
  have l40 : 40.8 ≤ l := by linarith
  set s := l - x with hs
  have u : R * Real.exp (-x) = Real.exp (s - 4) := by
    conv_lhs => rw [← Real.exp_log R0]
    rw [← Real.exp_add]; congr 1; rw [hs, hL]; ring
  rw [u]
  have two : Real.exp (x / l * Real.log 2) = 2 * Real.exp (-(s / l * Real.log 2)) := by
    conv_rhs => rw [← Real.exp_log (by norm_num : (0 : ℝ) < 2), ← Real.exp_add, Real.log_exp]
    congr 1; rw [hs]; field_simp; ring
  rcases le_or_gt s 0 with h | h
  · have a : Real.exp (-Real.exp (s - 4)) ≤ 1 := Real.exp_le_one_iff.2 (by linarith [Real.exp_pos (s - 4)])
    have b : 1 ≤ Real.exp (-(s / l * Real.log 2)) := Real.one_le_exp (by have := div_nonneg (neg_nonneg.2 h) (by linarith : 0 ≤ l); rw [neg_div] at this; nlinarith)
    rw [two]; linarith
  · rcases le_or_gt s 6 with h' | h'
    · have e3 : 0.0497 ≤ Real.exp (-3) := by
        have : Real.exp 3 = Real.exp 1 ^ 3 := by rw [← Real.exp_nat_mul]; norm_num
        rw [Real.exp_neg, le_inv_comm₀ (by norm_num) (Real.exp_pos _), this]
        exact (pow_le_pow_left₀ (Real.exp_pos _).le e1.le 3).trans (by norm_num)
      have v : 0.0497 * s ≤ Real.exp (s - 4) := by
        have a := Real.add_one_le_exp (s - 1)
        have b : Real.exp (s - 4) = Real.exp (-3) * Real.exp (s - 1) := by rw [← Real.exp_add]; ring_nf
        rw [b]
        exact mul_le_mul e3 (by linarith) h.le (Real.exp_pos _).le
      have a : Real.exp (-Real.exp (s - 4)) ≤ 1 - 0.034 * s := by
        have q : 1 + 0.0497 * s ≤ Real.exp (Real.exp (s - 4)) := by linarith [Real.add_one_le_exp (Real.exp (s - 4))]
        have q0 : 0 < 1 + 0.0497 * s := by linarith
        rw [Real.exp_neg]
        refine (inv_anti₀ q0 q).trans ((inv_le_iff_one_le_mul₀ q0).2 ?_)
        nlinarith
      have b := Real.add_one_le_exp (-(s / l * Real.log 2))
      have c : s / l * Real.log 2 ≤ 0.017 * s := by
        rw [div_mul_eq_mul_div, div_le_iff₀ (by linarith)]
        nlinarith [mul_le_mul_of_nonneg_left l40 h.le]
      rw [two]; linarith
    · -- `s` is greater than 6
      have z : 1 + (s - 4) + (s - 4) ^ 2 / 2 ≤ Real.exp (s - 4) := Real.quadratic_le_exp_of_nonneg (by linarith)
      have y0 : 0 < Real.exp (s - 4) := Real.exp_pos _
      have a : Real.exp (-Real.exp (s - 4)) ≤ 1 / (1 + Real.exp (s - 4) + Real.exp (s - 4) ^ 2 / 2) := by
        rw [Real.exp_neg, one_div]
        exact inv_anti₀ (by positivity) (Real.quadratic_le_exp_of_nonneg y0.le)
      have b := Real.add_one_le_exp (x / l * Real.log 2)
      have c : 1 / (1 + Real.exp (s - 4) + Real.exp (s - 4) ^ 2 / 2) ≤ 1 / (2 * (1 + s)) := by
        refine one_div_le_one_div_of_le (by linarith) ?_
        nlinarith
      have d : 1 / (2 * (1 + s)) ≤ x / l * Real.log 2 := by
        rw [div_mul_eq_mul_div, div_le_div_iff₀ (by linarith) (by linarith)]
        have : l = x + s := by rw [hs]; ring
        rw [this]
        nlinarith [mul_nonneg (by linarith : 0 ≤ x - 1) h.le, mul_nonneg (mul_nonneg (by linarith : 0 ≤ x) h.le) (by linarith : (0 : ℝ) ≤ Real.log 2 - 0.69)]
      linarith

/-- what a grain carries, by the logarithms of the two probabilities -/
theorem the_entropy {p : ℝ} : Real.binEntropy p = -(p * Real.log p) - (1 - p) * Real.log (1 - p) := by
  rw [Real.binEntropy_eq_negMulLog_add_negMulLog_one_sub, Real.negMulLog, Real.negMulLog]; ring

/-- the inequality for a grain that is seldom reversed, after its logarithm has been taken out -/
theorem three_tangents {p : ℝ} (p0 : 0 < p) (p13 : p ≤ 0.15) : 6.6932 ≤ -Real.log p * (1 + 61.7 * p) + 61.7 * (p * (1 - p)) - 3 * p := by
  have e1 := Real.exp_one_lt_d9
  have tan : ∀ (n : ℕ) (c : ℝ), (2.7182818286 : ℝ) ^ n ≤ c → (n : ℝ) + 1 - c * p ≤ -Real.log p := fun n c hc => by
    have hc' : Real.exp n ≤ c := by
      have : Real.exp n = Real.exp 1 ^ n := by rw [← Real.exp_nat_mul]; norm_num
      rw [this]; exact (pow_le_pow_left₀ (Real.exp_pos _).le e1.le n).trans hc
    have := Real.log_le_sub_one_of_pos (mul_pos p0 (Real.exp_pos (n : ℝ)))
    rw [Real.log_mul p0.ne' (Real.exp_pos _).ne', Real.log_exp] at this
    have := mul_le_mul_of_nonneg_left hc' p0.le
    linarith
  rcases le_or_gt p 0.0055 with h1 | h1
  · have t := tan 6 403.5 (by norm_num); push_cast at t
    have := mul_le_mul_of_nonneg_right t (by linarith : 0 ≤ 1 + 61.7 * p)
    nlinarith
  · rcases le_or_gt p 0.025 with h2 | h2
    · have t := tan 5 148.5 (by norm_num); push_cast at t
      have := mul_le_mul_of_nonneg_right t (by linarith : 0 ≤ 1 + 61.7 * p)
      nlinarith
    · have t := tan 3 20.1 (by norm_num); push_cast at t
      have := mul_le_mul_of_nonneg_right t (by linarith : 0 ≤ 1 + 61.7 * p)
      nlinarith

/-- a grain that is seldom reversed -/
theorem seldom_reversed {l u : ℝ} (hl : 36.8 ≤ l) (u0 : 0 < u) (h : u ≤ 0.3) : (l + 6) * carries ((1 - Real.exp (-u)) / 2) ≤ (l - Real.log u) * Real.log 2 := by
  have l1 := Real.log_two_lt_d9
  have l0 := Real.log_two_gt_d9
  have d0 : 0 < Real.exp (-u) := Real.exp_pos _
  have d1 : Real.exp (-u) < 1 := Real.exp_lt_one_iff.2 (by linarith)
  have low := Real.add_one_le_exp (-u)
  have up : Real.exp (-u) ≤ 1 - 2 / 3 * u := by
    have q : Real.exp (-u) ≤ 1 / (1 + u) := by
      rw [Real.exp_neg, one_div]; exact inv_anti₀ (by linarith) (by linarith [Real.add_one_le_exp u])
    refine q.trans ?_
    rw [div_le_iff₀ (by linarith)]; nlinarith
  have grow : u ≤ (1 - Real.exp (-u)) * Real.exp u := by
    have : Real.exp (-u) * Real.exp u = 1 := by rw [← Real.exp_add, neg_add_cancel, Real.exp_zero]
    rw [sub_mul, this]; linarith [Real.add_one_le_exp u]
  obtain ⟨p, hp⟩ : ∃ p, p = (1 - Real.exp (-u)) / 2 := ⟨_, rfl⟩
  have p0 : 0 < p := by rw [hp]; linarith
  have three : u ≤ 3 * p := by rw [hp]; linarith
  have p13 : p ≤ 0.15 := by rw [hp]; linarith
  have two : 1 - Real.exp (-u) = 2 * p := by rw [hp]; ring
  rw [two] at grow
  rw [← hp]
  have small : Real.log u ≤ Real.log 2 + Real.log p + 3 * p := by
    have := Real.log_le_log u0 grow
    rw [Real.log_mul (mul_pos two_pos p0).ne' (Real.exp_pos _).ne', Real.log_mul two_ne_zero p0.ne', Real.log_exp] at this
    linarith
  have key := three_tangents p0 p13
  have k0 : 0 < -Real.log p := by linarith [Real.log_neg p0 (by linarith)]
  have ent : p * -Real.log p + p * (1 - p) ≤ Real.binEntropy p := by
    have a := Real.log_le_sub_one_of_pos (by linarith : 0 < 1 - p)
    have b := mul_le_mul_of_nonneg_left a (by linarith : 0 ≤ 1 - p)
    rw [the_entropy]; linarith
  obtain ⟨k, hk⟩ : ∃ k, k = -Real.log p := ⟨_, rfl⟩
  rw [← hk] at key k0 ent
  have w0 : 0 ≤ p * k + p * (1 - p) := add_nonneg (mul_nonneg p0.le k0.le) (mul_nonneg p0.le (by linarith))
  have a : Real.log 2 * (61.7 * (p * k + p * (1 - p))) ≤ (l + 6) * (p * k + p * (1 - p)) := by
    rw [← mul_assoc]; exact mul_le_mul_of_nonneg_right (by linarith) w0
  have b := mul_le_mul_of_nonneg_left (by linarith : 6 + Real.log 2 - k + 3 * p ≤ 61.7 * (p * k + p * (1 - p))) (by linarith : 0 ≤ Real.log 2)
  have c := mul_le_mul_of_nonneg_left ent (by linarith : 0 ≤ l + 6)
  have d := mul_le_mul_of_nonneg_left (by linarith : Real.log u ≤ Real.log 2 - k + 3 * p) (by linarith : 0 ≤ Real.log 2)
  unfold carries
  linarith

/-- a grain that is often reversed carries little -/
theorem often_reversed {l u : ℝ} (hl : 36.8 ≤ l) (h : 0.3 < u) (hx : 1 ≤ l - Real.log u) : (l + 6) * carries ((1 - Real.exp (-u)) / 2) ≤ (l - Real.log u) * Real.log 2 := by
  have l1 := Real.log_two_lt_d9
  have l0 := Real.log_two_gt_d9
  have e0 := Real.exp_one_gt_d9
  have u0 : 0 < u := by linarith
  have d0 : 0 < Real.exp (-u) := Real.exp_pos _
  have d1 : Real.exp (-u) < 1 := Real.exp_lt_one_iff.2 (by linarith)
  have car : carries ((1 - Real.exp (-u)) / 2) ≤ Real.exp (-(2 * u)) := by
    obtain ⟨p, hp⟩ : ∃ p, p = (1 - Real.exp (-u)) / 2 := ⟨_, rfl⟩
    have p0 : 0 < p := by rw [hp]; linarith
    have p1 : p < 1 / 2 := by rw [hp]; linarith
    have e : Real.exp (-(2 * u)) = (1 - 2 * p) ^ 2 := by
      have : 1 - 2 * p = Real.exp (-u) := by rw [hp]; ring
      rw [this, ← Real.exp_nat_mul]; congr 1; push_cast; ring
    have a := Real.log_le_sub_one_of_pos (by linarith : 0 < 2 * p)
    have b := Real.log_le_sub_one_of_pos (by linarith : 0 < 2 * (1 - p))
    rw [Real.log_mul two_ne_zero p0.ne'] at a
    rw [Real.log_mul two_ne_zero (by linarith)] at b
    have c := mul_le_mul_of_nonneg_left a p0.le
    have d := mul_le_mul_of_nonneg_left b (by linarith : 0 ≤ 1 - p)
    rw [← hp, e, carries, the_entropy]
    linarith
  refine (mul_le_mul_of_nonneg_left car (by linarith)).trans ?_
  rcases le_or_gt u 1 with h1 | h1
  · have a : Real.exp (-(2 * u)) ≤ 0.5489 := by
      have b : Real.exp (-(2 * u)) ≤ Real.exp (-0.6) := Real.exp_le_exp.2 (by linarith)
      have c : (1.822 : ℝ) ≤ Real.exp 0.6 := by
        have q : Real.exp 0.6 ^ 5 = Real.exp 1 ^ 3 := by rw [← Real.exp_nat_mul, ← Real.exp_nat_mul]; norm_num
        refine le_of_pow_le_pow_left₀ (n := 5) (by norm_num) (Real.exp_pos _).le ?_
        rw [q]; exact le_trans (by norm_num) (pow_le_pow_left₀ (by norm_num) e0.le 3)
      refine b.trans ?_
      rw [Real.exp_neg]; exact (inv_anti₀ (by norm_num) c).trans (by norm_num)
    have b := Real.log_nonpos u0.le h1
    have c := mul_le_mul_of_nonneg_left a (by linarith : 0 ≤ l + 6)
    have d := mul_le_mul_of_nonneg_right (by linarith : l ≤ l - Real.log u) (by linarith : 0 ≤ Real.log 2)
    have e := mul_le_mul_of_nonneg_left l0.le (by linarith : 0 ≤ l)
    linarith
  · have lg := Real.log_le_sub_one_of_pos u0
    have q : Real.exp (-(2 * u)) ≤ 1 / (1 + 2 * u + (2 * u) ^ 2 / 2) := by
      rw [Real.exp_neg, one_div]
      exact inv_anti₀ (by positivity) (Real.quadratic_le_exp_of_nonneg (by linarith))
    rcases le_or_gt u 3 with h3 | h3
    · have a : Real.exp (-(2 * u)) ≤ 1 / 5 := q.trans (one_div_le_one_div_of_le (by norm_num) (by nlinarith))
      have c := mul_le_mul_of_nonneg_left a (by linarith : 0 ≤ l + 6)
      have d := mul_le_mul_of_nonneg_right (by linarith : l - 2 ≤ l - Real.log u) (by linarith : 0 ≤ Real.log 2)
      have e := mul_le_mul_of_nonneg_left l0.le (by linarith : 0 ≤ l - 2)
      linarith
    · have fine : Real.exp (-(2 * u)) ≤ 1 / (2 * (6 + u)) := by
        have a : Real.exp (-(2 * u)) = Real.exp (-u) * Real.exp (-u) := by rw [← Real.exp_add]; ring_nf
        have b : Real.exp (-u) ≤ 1 / (1 + u + u ^ 2 / 2) := by
          rw [Real.exp_neg, one_div]
          exact inv_anti₀ (by positivity) (Real.quadratic_le_exp_of_nonneg u0.le)
        have c : 1 / (1 + u + u ^ 2 / 2) ≤ 1 / (2.8 * u) := one_div_le_one_div_of_le (by linarith) (by nlinarith)
        have d := mul_le_mul (b.trans c) (b.trans c) d0.le (by positivity)
        rw [a]
        refine d.trans ?_
        rw [one_div_mul_one_div]
        exact one_div_le_one_div_of_le (by linarith) (by nlinarith)
      obtain ⟨x, x_eq⟩ : ∃ x, x = l - Real.log u := ⟨_, rfl⟩
      rw [← x_eq] at hx ⊢
      have b : l + 6 ≤ x * (6 + u) := by nlinarith
      have c := mul_le_mul b fine (Real.exp_pos _).le (by positivity)
      have d : x * (6 + u) * (1 / (2 * (6 + u))) = x / 2 := by field_simp
      rw [d] at c
      nlinarith

/-- **The second number.** What a grain carries in Shannon's sense is at most its barrier divided by `log R + 6`, in units of `log 2` -/
theorem what_a_grain_carries {R x : ℝ} (long : 10 ^ 16 ≤ R) (hx : 1 ≤ x) : (Real.log R + 6) * carries ((1 - Real.exp (-(R * Real.exp (-x)))) / 2) ≤ x * Real.log 2 := by
  have hl := a_long_time long
  have R0 : 0 < R := by linarith
  have u0 : 0 < R * Real.exp (-x) := mul_pos R0 (Real.exp_pos _)
  have lu : Real.log R - Real.log (R * Real.exp (-x)) = x := by rw [Real.log_mul R0.ne' (Real.exp_pos _).ne', Real.log_exp]; ring
  rcases le_or_gt (R * Real.exp (-x)) 0.3 with h | h
  · have := seldom_reversed hl u0 h; rwa [lu] at this
  · have := often_reversed hl h (by rw [lu]; exact hx); rwa [lu] at this

/-- a grain that is found reversed more often carries less -/
theorem carries_less {p q : ℝ} (p0 : 0 ≤ p) (h : p ≤ q) (q1 : q ≤ 1 / 2) : carries q ≤ carries p := by
  have := Real.binEntropy_strictMonoOn.monotoneOn (Set.mem_Icc.2 ⟨p0, by linarith⟩) (Set.mem_Icc.2 ⟨p0.trans h, by linarith⟩) h
  unfold carries; linarith

/-- **A least cost for every way, for any holding time and any attempt time.** Grain `i` is found reversed with the probabilities `p i true` and `p i false` from its two directions. Its barrier without a field is `b i`, at most its
volume `v i`. The grain is reversed at least as often as in the time `τ` with `2 τ / τ₀ = R`, or it holds nothing. Then the volume is at least `(log R + 4) (N - log₂ (1 / (1 - η)))` -/
theorem every_way_costs_at_any_time {N : ℕ} (w : Way N ι) {R η : ℝ} (long : 10 ^ 16 ≤ R) (b v : ι → ℝ) (v0 : ∀ i, 0 ≤ v i) (bar : ∀ i, b i ≤ v i) (p : ι → Bool → ℝ) (p0 : ∀ i t, 0 ≤ p i t)
    (p1 : ∀ i, p i true + p i false ≤ 1) (grain : ∀ i, (1 ≤ b i ∧ 1 - Real.exp (-(R * Real.exp (-b i))) ≤ p i true + p i false) ∨ p i true + p i false = 1) (hη : η < 1) (right : 1 - η ≤ w.rightFrom p) :
    (Real.log R + 4) * (N - Real.log (1 / (1 - η)) / Real.log 2) ≤ ∑ i, v i := by
  have l0 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have L0 : 0 < Real.log R + 4 := by linarith [a_long_time long]
  have h := right.trans (no_reader_does_better_in_a_field w p p0 p1)
  have one : ∀ i, 2 - p i true - p i false ≤ Real.exp (v i / (Real.log R + 4) * Real.log 2) := fun i => by
    rcases grain i with ⟨b1, g⟩ | g
    · have a := what_a_grain_gives_at_any_time long b1
      have m : Real.exp (b i / (Real.log R + 4) * Real.log 2) ≤ Real.exp (v i / (Real.log R + 4) * Real.log 2) :=
        Real.exp_le_exp.2 (mul_le_mul_of_nonneg_right (div_le_div_of_nonneg_right (bar i) L0.le) l0.le)
      linarith
    · have := Real.add_one_le_exp (v i / (Real.log R + 4) * Real.log 2)
      have q : 0 ≤ v i / (Real.log R + 4) * Real.log 2 := mul_nonneg (div_nonneg (v0 i) L0.le) l0.le
      linarith
  have up : ∏ i, (2 - p i true - p i false) ≤ Real.exp ((∑ i, v i) / (Real.log R + 4) * Real.log 2) := by
    calc _ ≤ ∏ i, Real.exp (v i / (Real.log R + 4) * Real.log 2) := prod_le_prod (fun i _ => by linarith [p1 i]) fun i _ => one i
      _ = _ := by rw [← Real.exp_sum, sum_div, sum_mul]
  have two : (2 : ℝ) ^ N = Real.exp (N * Real.log 2) := by rw [Real.exp_nat_mul, Real.exp_log (by norm_num)]
  have q : 0 < 1 - η := by linarith
  rw [le_div_iff₀ (by positivity), two] at h
  have k := h.trans up
  rw [← Real.exp_log q, ← Real.exp_add, Real.exp_le_exp] at k
  rw [one_div, Real.log_inv, mul_comm, ← le_div_iff₀ L0, neg_div, sub_neg_eq_add, ← mul_le_mul_iff_left₀ l0, add_mul, div_mul_cancel₀ _ l0.ne']
  linarith

/-- **Ten years.** If `R` is at least `6 * 10 ^ 17`, as for ten years and an attempt time of a nanosecond, and all records are to be read correctly with a probability of 99 in 100, every record costs at least 44 units, on the whole and for
every way -/
theorem at_least_44_each {N : ℕ} (w : Way N ι) {R : ℝ} (long : 6 * 10 ^ 17 ≤ R) (b v : ι → ℝ) (v0 : ∀ i, 0 ≤ v i) (bar : ∀ i, b i ≤ v i) (p : ι → Bool → ℝ) (p0 : ∀ i t, 0 ≤ p i t)
    (p1 : ∀ i, p i true + p i false ≤ 1) (grain : ∀ i, (1 ≤ b i ∧ 1 - Real.exp (-(R * Real.exp (-b i))) ≤ p i true + p i false) ∨ p i true + p i false = 1) (right : 99 / 100 ≤ w.rightFrom p) :
    44 * (N : ℝ) ≤ ∑ i, v i := by
  rcases Nat.eq_zero_or_pos N with h | h
  · subst h; simpa using sum_nonneg fun i _ => v0 i
  · have k := every_way_costs_at_any_time w (η := 1 / 100) (by linarith : 10 ^ 16 ≤ R) b v v0 bar p p0 p1 grain (by norm_num) (by norm_num at right ⊢; exact right)
    have n1 : (1 : ℝ) ≤ N := by exact_mod_cast h
    have l0 := Real.log_two_gt_d9
    have lr : 40.8 ≤ Real.log R := by
      have a := a_long_time (le_refl ((10 : ℝ) ^ 16))
      have e1 := Real.exp_one_lt_d9
      have m : Real.log (10 ^ 16 * 60) ≤ Real.log R := Real.log_le_log (by norm_num) (by linarith)
      have e4 : (4 : ℝ) ≤ Real.log 60 := by
        have : Real.exp 4 ≤ 60 := by
          have q : Real.exp 4 = Real.exp 1 ^ 4 := by rw [← Real.exp_nat_mul]; norm_num
          rw [q]; exact (pow_le_pow_left₀ (Real.exp_pos _).le e1.le 4).trans (by norm_num)
        rwa [Real.le_log_iff_exp_le (by norm_num)]
      rw [Real.log_mul (by norm_num) (by norm_num)] at m
      exact (by norm_num : (40.8 : ℝ) ≤ 36.8 + 4).trans ((add_le_add a e4).trans m)
    have a : Real.log (1 / (1 - 1 / 100)) ≤ 1 / 99 := (Real.log_le_sub_one_of_pos (by norm_num)).trans (by norm_num)
    have c : Real.log (1 / (1 - 1 / 100)) / Real.log 2 ≤ 1 / 60 := by
      rw [div_le_iff₀ (by linarith)]; linarith
    have q : 0 ≤ (N : ℝ) - Real.log (1 / (1 - 1 / 100)) / Real.log 2 := by linarith
    have z := mul_le_mul_of_nonneg_right (by linarith : (44.8 : ℝ) ≤ Real.log R + 4) q
    linarith

/-- **The bound for many records.** Without a field, the volume `V` obeys `√N ≤ √(V / (log R + 6)) + √(log₂ (1 / (1 - η)))` -/
theorem many_records {N : ℕ} (w : Way N ι) {R η : ℝ} (long : 10 ^ 16 ≤ R) (b v : ι → ℝ) (v0 : ∀ i, 0 ≤ v i) (bar : ∀ i, b i ≤ v i) (p : ι → ℝ) (p0 : ∀ i, 0 ≤ p i) (p1 : ∀ i, p i ≤ 1 / 2)
    (grain : ∀ i, (1 ≤ b i ∧ (1 - Real.exp (-(R * Real.exp (-b i)))) / 2 ≤ p i) ∨ p i = 1 / 2) (e0 : 0 ≤ η) (hη : η < 1) (right : 1 - η ≤ w.right p) :
    √N ≤ √((∑ i, v i) / (Real.log R + 6)) + √(Real.log (1 / (1 - η)) / Real.log 2) := by
  have l0 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have L0 : 0 < Real.log R + 6 := by linarith [a_long_time long]
  have R0 : 0 < R := by linarith
  have h := as_near_as_a_code_can_come w p p0 p1 e0 hη right
  have one : ∀ i, carries (p i) ≤ v i * Real.log 2 / (Real.log R + 6) := fun i => by
    rcases grain i with ⟨b1, g⟩ | g
    · have q0 : 0 ≤ (1 - Real.exp (-(R * Real.exp (-b i)))) / 2 := by
        have : Real.exp (-(R * Real.exp (-b i))) ≤ 1 := Real.exp_le_one_iff.2 (by have := mul_pos R0 (Real.exp_pos (-b i)); linarith)
        linarith
      have a := what_a_grain_carries long b1
      have c := mul_le_mul_of_nonneg_left (carries_less q0 g (p1 i)) L0.le
      rw [le_div_iff₀ L0, mul_comm]
      exact (c.trans a).trans (mul_le_mul_of_nonneg_right (bar i) l0.le)
    · have : carries (p i) = 0 := by rw [g, carries, one_div, Real.binEntropy_two_inv, sub_self]
      rw [this]; exact div_nonneg (mul_nonneg (v0 i) l0.le) L0.le
  have all : ∑ i, carries (p i) ≤ (∑ i, v i) / (Real.log R + 6) * Real.log 2 := by
    refine (sum_le_sum fun i _ => one i).trans (le_of_eq ?_)
    rw [← sum_div, ← sum_mul]; ring
  have k := h.trans (add_le_add_left (Real.sqrt_le_sqrt all) _)
  have s0 : 0 < √(Real.log 2) := Real.sqrt_pos.2 l0
  have r : Real.log (1 / (1 - η)) = Real.log (1 / (1 - η)) / Real.log 2 * Real.log 2 := by rw [div_mul_cancel₀ _ l0.ne']
  have V0 : 0 ≤ (∑ i, v i) / (Real.log R + 6) := div_nonneg (sum_nonneg fun i _ => v0 i) L0.le
  have E0 : 0 ≤ Real.log (1 / (1 - η)) / Real.log 2 := div_nonneg (Real.log_nonneg ((one_le_div (by linarith)).2 (by linarith))) l0.le
  rw [r, Real.sqrt_mul (Nat.cast_nonneg N), Real.sqrt_mul V0, Real.sqrt_mul E0, ← add_mul] at k
  exact le_of_mul_le_mul_right k s0

/-- the probability of being found in the other direction after `r` attempt times, if the grain leaves its direction at the rate `a` and returns at the rate `c` -/
noncomputable def leaves (a c r : ℝ) : ℝ := a / (a + c) * (1 - Real.exp (-((a + c) * r)))

/-- **A grain in a constant field along its axis** meets the condition of the theorem. Without a field its barrier is `x`, at least 1. In a field of the strength `h`, in units of the field at which one barrier vanishes, the barriers
are `x (1 + h)²` and `x (1 - h)²` -/
theorem a_grain_in_a_field {x h r : ℝ} (hx : 1 ≤ x) (h0 : 0 ≤ h) (h1 : h ≤ 1) (r0 : 0 ≤ r) : let a := Real.exp (-(x * (1 + h) ^ 2)); let c := Real.exp (-(x * (1 - h) ^ 2))
    0 ≤ leaves a c r ∧ 0 ≤ leaves c a r ∧ leaves a c r + leaves c a r ≤ 1 ∧ 2 * reversed r x ≤ leaves a c r + leaves c a r := by
  intro a c
  have a0 : 0 < a := Real.exp_pos _
  have c0 : 0 < c := Real.exp_pos _
  have e1 : Real.exp (-((a + c) * r)) ≤ 1 := Real.exp_le_one_iff.2 (by nlinarith)
  have sum : leaves a c r + leaves c a r = 1 - Real.exp (-((a + c) * r)) := by
    unfold leaves; rw [add_comm c a, ← add_mul, ← add_div, div_self (add_pos a0 c0).ne', one_mul]
  refine ⟨mul_nonneg (by positivity) (by linarith), mul_nonneg (by positivity) (by rw [add_comm c a]; linarith), by rw [sum]; linarith [Real.exp_pos (-((a + c) * r))], ?_⟩
  rw [sum]
  have f := a_field_does_not_help hx h0 h1
  have : Real.exp (-((a + c) * r)) ≤ Real.exp (-(2 * r * Real.exp (-x))) := Real.exp_le_exp.2 (by have := mul_le_mul_of_nonneg_right f r0; linarith)
  unfold reversed; linarith

end Paper1

#print axioms Paper1.what_a_grain_gives_at_any_time
#print axioms Paper1.what_a_grain_carries
#print axioms Paper1.every_way_costs_at_any_time
#print axioms Paper1.at_least_44_each
#print axioms Paper1.many_records
#print axioms Paper1.a_grain_in_a_field
