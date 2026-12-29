/-
Paper 1, histories of a system that is disturbed at random ("Histories of the film" in the supplement).

The operations define a system without disturbances, to which the theorems on records and undoing apply. A run of the physical system follows this system as long as no disturbance occurs. What the theorems say of every history then
holds with at least the probability that none occurs.
-/
import WhereRecordsAreMade
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

set_option autoImplicit false

namespace Paper1
open Finset

/-- **No disturbance at all.** If the `i`th of many independent disturbances occurs with the probability `d i`, none occurs with a probability of at least `1 - ∑ d i` -/
theorem none_occurs {ι : Type*} (s : Finset ι) (d : ι → ℝ) (d0 : ∀ i, 0 ≤ d i) (d1 : ∀ i, d i ≤ 1) : 1 - ∑ i ∈ s, d i ≤ ∏ i ∈ s, (1 - d i) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | insert a s ha ih =>
    rw [sum_insert ha, prod_insert ha]
    have p1 : ∏ i ∈ s, (1 - d i) ≤ 1 := prod_le_one (fun i _ => by linarith [d1 i]) fun i _ => by linarith [d0 i]
    nlinarith [d0 a, mul_nonneg (d0 a) (sub_nonneg.2 p1)]

variable {Ω S R : Type*} [Fintype Ω]

/-- the probability of an event, if the outcome `ω` has the probability `P ω` -/
noncomputable def chance (P : Ω → ℝ) (A : Ω → Prop) : ℝ := by classical exact ∑ ω, if A ω then P ω else 0

theorem at_least_as_likely {P : Ω → ℝ} (P0 : ∀ ω, 0 ≤ P ω) {A B : Ω → Prop} (h : ∀ ω, A ω → B ω) : chance P A ≤ chance P B := by
  classical
  unfold chance
  refine sum_le_sum fun ω _ => ?_
  by_cases a : A ω
  · simp [a, h ω a]
  · simp only [a, if_false]; split_ifs
    · exact P0 ω
    · exact le_rfl

/-- **Histories with a given probability.** Let the operations remove no record. Let a run follow the operations whenever it is quiet, that is, whenever no disturbance occurs, and let it be quiet with a probability of at least `1 - η`. Then with
at least this probability no record is lost during the run, at most `(C - price at the start) / ε` steps make a record, and none of these can be undone by the operations -/
theorem as_long_as_nothing_disturbs [DecidableEq R] {step : S → S → Prop} {rec : S → Finset R} (k : Keeps step rec) {price : Finset R → ℝ} {C ε : ℝ} (pos : 0 < ε) (md : Floor price C ε)
    {P : Ω → ℝ} (P0 : ∀ ω, 0 ≤ P ω) (run : Ω → ℕ → S) (x₀ : S) (start : ∀ ω, run ω 0 = x₀) (a1 : ∀ ω i, price (rec (run ω i)) ≤ C) (quiet : Ω → Prop)
    (follows : ∀ ω, quiet ω → ∀ i, Reach step (run ω i) (run ω (i + 1))) {η : ℝ} (likely : 1 - η ≤ chance P quiet) :
    1 - η ≤ chance P fun ω => (∀ i j, i ≤ j → rec (run ω i) ⊆ rec (run ω j)) ∧ {i | rec (run ω (i + 1)) ≠ rec (run ω i)}.ncard ≤ ⌊(C - price (rec x₀)) / ε⌋₊ ∧
      ∀ i, rec (run ω (i + 1)) ≠ rec (run ω i) → ¬ Reach step (run ω (i + 1)) (run ω i) := by
  refine likely.trans (at_least_as_likely P0 fun ω q => ⟨fun i j ij => ?_, ?_⟩)
  · induction j, ij using Nat.le_induction with
    | base => exact subset_rfl
    | succ j _ ih => exact ih.trans (records_stay k (follows ω q j))
  · have h := steps_that_make_a_record k pos md (run ω) (follows ω q) (a1 ω)
    rw [start ω] at h
    exact h.2

/-- **With the disturbances as steps of their own, nothing is ordered.** If every step can also be taken back by a disturbance, whatever is reached can be undone -/
theorem disturbances_lead_back {step : S → S → Prop} (back : ∀ x y, step x y → step y x) {x y : S} (h : Reach step x y) : Reach step y x := by
  induction h with
  | refl => exact Relation.ReflTransGen.refl
  | tail _ s ih => exact Relation.ReflTransGen.head (back _ _ s) ih

end Paper1

#print axioms Paper1.none_occurs
#print axioms Paper1.as_long_as_nothing_disturbs
#print axioms Paper1.disturbances_lead_back
