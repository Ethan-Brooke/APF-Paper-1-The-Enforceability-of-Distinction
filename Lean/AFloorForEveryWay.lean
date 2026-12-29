/-
Paper 1, ways of holding records in a film of magnetic grains, and what any reader can recover (the section on magnetic grains in the supplement).

The film consists of grains that reverse independently of one another. A grain whose barrier is `x`, in units of `k T`, is found reversed after the time `τ`
with the probability `(1 - exp (-2 r exp (-x))) / 2`, where `r` is `τ` divided by the attempt time. A way to hold `N` records with two values each is any
rule, which may use chance, that writes the values of the records on the grains, together with any rule that reads them again. Error-correcting codes are
included. The way is chosen before the values are known, the film is left alone during the time, and the reader sees the grains and nothing else. The bounds on the volume are in `WhatAGrainIsWorth`.
-/
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp

set_option autoImplicit false

namespace Paper1
open Finset

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- the probability that grains written as `x` are found as `y`, if grain `i` is found reversed with the probability `p i` -/
noncomputable def found (p : ι → ℝ) (x y : ι → Bool) : ℝ := ∏ i, if x i = y i then 1 - p i else p i

/-- a way to hold `N` records on the grains `ι`: a rule that writes, which may use chance, and a rule that reads -/
structure Way (N : ℕ) (ι : Type*) [Fintype ι] [DecidableEq ι] where
  write : (Fin N → Bool) → (ι → Bool) → ℝ
  nonneg : ∀ m x, 0 ≤ write m x
  total : ∀ m, ∑ x, write m x = 1
  read : (ι → Bool) → Fin N → Bool

/-- the probability that all records are read correctly, in the mean over their possible values -/
noncomputable def Way.right {N : ℕ} (w : Way N ι) (p : ι → ℝ) : ℝ := (∑ m, ∑ x, ∑ y, if w.read y = m then w.write m x * found p x y else 0) / 2 ^ N

/-- **What any reader can recover.** Whatever the way, the probability that all `N` records are read correctly is at most the product of `2 (1 - p i)` over the grains, divided by `2 ^ N` -/
theorem no_reader_does_better {N : ℕ} (w : Way N ι) (p : ι → ℝ) (p0 : ∀ i, 0 ≤ p i) (p1 : ∀ i, p i ≤ 1 / 2) : w.right p ≤ (∏ i, 2 * (1 - p i)) / 2 ^ N := by
  have small : ∀ x y, found p x y ≤ ∏ i, (1 - p i) := fun x y => by
    refine prod_le_prod (fun i _ => ?_) fun i _ => ?_
    · split_ifs
      · linarith [p1 i]
      · exact p0 i
    · split_ifs
      · exact le_rfl
      · linarith [p1 i]
  refine div_le_div_of_nonneg_right ?_ (by positivity)
  calc (∑ m, ∑ x, ∑ y, if w.read y = m then w.write m x * found p x y else 0)
      ≤ ∑ m, ∑ x, ∑ y, if w.read y = m then w.write m x * ∏ i, (1 - p i) else 0 := by
        refine sum_le_sum fun m _ => sum_le_sum fun x _ => sum_le_sum fun y _ => ?_
        split_ifs
        · exact mul_le_mul_of_nonneg_left (small x y) (w.nonneg m x)
        · exact le_rfl
    _ = ∑ m, ∑ y, if w.read y = m then ∏ i, (1 - p i) else 0 := by
        refine sum_congr rfl fun m _ => ?_
        rw [sum_comm]
        refine sum_congr rfl fun y _ => ?_
        split_ifs
        · rw [← sum_mul, w.total, one_mul]
        · simp
    _ = ∑ _y : ι → Bool, ∏ i, (1 - p i) := by
        rw [sum_comm]
        exact sum_congr rfl fun y _ => by rw [sum_ite_eq]; simp
    _ = ∏ i, 2 * (1 - p i) := by
        rw [sum_const, card_univ, Fintype.card_fun, Fintype.card_bool, nsmul_eq_mul, prod_mul_distrib, prod_const, card_univ]; push_cast; ring

/-- the probability that a grain with the barrier `x` is found reversed, if it is held for `r` attempt times -/
noncomputable def reversed (r x : ℝ) : ℝ := (1 - Real.exp (-(2 * r * Real.exp (-x)))) / 2

end Paper1

#print axioms Paper1.no_reader_does_better
