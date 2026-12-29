/-
Paper 1, an addition to the bound for every way of holding records in a film (the section on magnetic grains in the supplement).

In `AFloorForEveryWay` a grain is found reversed with the same probability from either direction. A constant field, of a neighbor or of a layer beneath, makes one direction last longer and the other shorter. It does not help. What any reader
can recover depends on the sum of the two rates only, and a field along the axis does not make this sum smaller.
-/
import AFloorForEveryWay
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp

set_option autoImplicit false

namespace Paper1
open Finset

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- the probability that grains written as `x` are found as `y`, if grain `i` is found reversed with the probability `p i true` from one direction and `p i false` from the other -/
noncomputable def foundFrom (p : ι → Bool → ℝ) (x y : ι → Bool) : ℝ := ∏ i, if x i = y i then 1 - p i (x i) else p i (x i)

/-- the probability that all records are read correctly, in the mean over their possible values -/
noncomputable def Way.rightFrom {N : ℕ} (w : Way N ι) (p : ι → Bool → ℝ) : ℝ := (∑ m, ∑ x, ∑ y, if w.read y = m then w.write m x * foundFrom p x y else 0) / 2 ^ N

/-- **What any reader can recover, if the two directions do not last equally long.** Each grain contributes at most two, less the two probabilities of being reversed -/
theorem no_reader_does_better_in_a_field {N : ℕ} (w : Way N ι) (p : ι → Bool → ℝ) (p0 : ∀ i b, 0 ≤ p i b) (p1 : ∀ i, p i true + p i false ≤ 1) :
    w.rightFrom p ≤ (∏ i, (2 - p i true - p i false)) / 2 ^ N := by
  have le1 : ∀ i b, p i b ≤ 1 := fun i b => by cases b <;> linarith [p1 i, p0 i true, p0 i false]
  have small : ∀ x y, foundFrom p x y ≤ ∏ i, (1 - p i (y i)) := fun x y => by
    refine prod_le_prod (fun i _ => ?_) fun i _ => ?_
    · split_ifs
      · linarith [le1 i (x i)]
      · exact p0 i _
    · split_ifs with h
      · rw [h]
      · cases hx : x i <;> cases hy : y i
        · exact absurd (hx.trans hy.symm) h
        · linarith [p1 i]
        · linarith [p1 i]
        · exact absurd (hx.trans hy.symm) h
  refine div_le_div_of_nonneg_right ?_ (by positivity)
  calc (∑ m, ∑ x, ∑ y, if w.read y = m then w.write m x * foundFrom p x y else 0)
      ≤ ∑ m, ∑ x, ∑ y, if w.read y = m then w.write m x * ∏ i, (1 - p i (y i)) else 0 := by
        refine sum_le_sum fun m _ => sum_le_sum fun x _ => sum_le_sum fun y _ => ?_
        split_ifs
        · exact mul_le_mul_of_nonneg_left (small x y) (w.nonneg m x)
        · exact le_rfl
    _ = ∑ m, ∑ y, if w.read y = m then ∏ i, (1 - p i (y i)) else 0 := by
        refine sum_congr rfl fun m _ => ?_
        rw [sum_comm]
        refine sum_congr rfl fun y _ => ?_
        split_ifs
        · rw [← sum_mul, w.total, one_mul]
        · simp
    _ = ∑ y : ι → Bool, ∏ i, (1 - p i (y i)) := by
        rw [sum_comm]
        exact sum_congr rfl fun y _ => by rw [sum_ite_eq]; simp
    _ = ∏ i, (2 - p i true - p i false) := by
        rw [← Fintype.prod_sum fun i b => 1 - p i b]
        exact prod_congr rfl fun i _ => by rw [Fintype.sum_bool]; ring

/-- **A field along the axis does not lower the sum of the rates.** Its strength `h` is in units of the field at which the barrier vanishes. The barriers are then `x (1 + h)²` and `x (1 - h)²` -/
theorem a_field_does_not_help {x h : ℝ} (hx : 1 ≤ x) (h0 : 0 ≤ h) (h1 : h ≤ 1) : 2 * Real.exp (-x) ≤ Real.exp (-(x * (1 + h) ^ 2)) + Real.exp (-(x * (1 - h) ^ 2)) := by
  set y := 2 * x * h with hy
  have y0 : 0 ≤ y := by positivity
  have t0 : 0 ≤ x * h ^ 2 := by positivity
  -- the claim, for the hyperbolic cosine
  have main : Real.exp (x * h ^ 2) ≤ Real.cosh y := by
    rcases le_or_gt (x * h ^ 2) (1 / 2) with s | s
    · have a : Real.exp (x * h ^ 2) ≤ 1 + 2 * (x * h ^ 2) := by
        have p : 0 < 1 - x * h ^ 2 := by linarith
        have b : 1 - x * h ^ 2 ≤ Real.exp (-(x * h ^ 2)) := by linarith [Real.add_one_le_exp (-(x * h ^ 2))]
        have c : Real.exp (x * h ^ 2) * Real.exp (-(x * h ^ 2)) = 1 := by rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
        nlinarith [Real.exp_pos (x * h ^ 2), mul_le_mul_of_nonneg_left b (Real.exp_pos (x * h ^ 2)).le]
      have b : 1 + y ^ 2 / 2 ≤ Real.cosh y := by
        have q : Real.cosh y = 1 + 2 * Real.sinh (y / 2) ^ 2 := by
          have := Real.cosh_two_mul (y / 2); have := Real.cosh_sq (y / 2); rw [show y = 2 * (y / 2) by ring, Real.cosh_two_mul, Real.cosh_sq]; ring_nf
        have z : y / 2 ≤ Real.sinh (y / 2) := Real.self_le_sinh_iff.2 (by linarith)
        rw [q]; nlinarith
      have c : 2 * (x * h ^ 2) ≤ y ^ 2 / 2 := by rw [hy]; nlinarith [sq_nonneg h, mul_nonneg (sq_nonneg h) (mul_nonneg (by linarith : (0 : ℝ) ≤ x) (sub_nonneg.2 hx))]
      linarith
    · -- then `y ≥ 1` is large enough
      have big : 2 * (x * h ^ 2) ≤ y := by rw [hy]; nlinarith [mul_nonneg (by linarith : (0 : ℝ) ≤ x) (mul_nonneg h0 (sub_nonneg.2 h1))]
      have e2 : 2 ≤ Real.exp (y - x * h ^ 2) := by
        have : Real.log 2 ≤ y - x * h ^ 2 := by
          have l := Real.log_two_lt_d9
          -- `y (1 - h / 2) ≥ log 2`
          have q : 1 / 2 < x * h ^ 2 := s
          by_contra no; push Not at no
          have z : x * h * (2 - h) < Real.log 2 := by rw [hy] at no; nlinarith
          nlinarith [mul_nonneg h0 (sub_nonneg.2 h1), mul_nonneg (by linarith : (0 : ℝ) ≤ x - 1) (mul_nonneg h0 (by linarith : (0 : ℝ) ≤ 2 - h))]
        calc (2 : ℝ) = Real.exp (Real.log 2) := (Real.exp_log two_pos).symm
          _ ≤ _ := Real.exp_le_exp.2 this
      rw [Real.cosh_eq]
      have : Real.exp y = Real.exp (y - x * h ^ 2) * Real.exp (x * h ^ 2) := by rw [← Real.exp_add]; ring_nf
      nlinarith [Real.exp_pos (x * h ^ 2), Real.exp_pos (-y)]
  have e : Real.exp (-(x * (1 + h) ^ 2)) + Real.exp (-(x * (1 - h) ^ 2)) = 2 * Real.exp (-x) * (Real.exp (-(x * h ^ 2)) * Real.cosh y) := by
    rw [Real.cosh_eq, show -(x * (1 + h) ^ 2) = -x + -(x * h ^ 2) + -y by rw [hy]; ring, show -(x * (1 - h) ^ 2) = -x + -(x * h ^ 2) + y by rw [hy]; ring, Real.exp_add (-x + -(x * h ^ 2)), Real.exp_add (-x + -(x * h ^ 2)), Real.exp_add (-x)]; ring
  rw [e]
  have one : 1 ≤ Real.exp (-(x * h ^ 2)) * Real.cosh y := by
    calc (1 : ℝ) = Real.exp (-(x * h ^ 2)) * Real.exp (x * h ^ 2) := by rw [← Real.exp_add, neg_add_cancel, Real.exp_zero]
      _ ≤ _ := mul_le_mul_of_nonneg_left main (Real.exp_pos _).le
  nlinarith [Real.exp_pos (-x)]

end Paper1

#print axioms Paper1.no_reader_does_better_in_a_field
#print axioms Paper1.a_field_does_not_help
