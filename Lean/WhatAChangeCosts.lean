/-
Paper 1, Theorems 1(c), 2(b) and 6: how many conditions a budget lets one tell apart, what a change costs, and that forgetting never costs more.
-/
import WhatCannotBeUndone
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Pi
import Mathlib.Order.Bounds.Basic

set_option autoImplicit false

namespace Paper1

/-! ## 1. How many can be told apart -/

section telling
variable {R : Type*} [DecidableEq R]

/-- **Theorem 1(c).** Let `N` conditions be told apart by the records in `B`, each with two ways to stand. Then `N` is at most `2 ^ n`, with `n` the number of records, and `n` is at most `C / ε` -/
theorem how_many_can_be_told_apart {price : Finset R → ℝ} {C ε : ℝ} (pos : 0 < ε) (md : Floor price C ε) (none : price ∅ = 0) (B : Finset R) (a1 : price B ≤ C)
    {N : ℕ} (stands : Fin N → B → Bool) (apart : Function.Injective stands) : N ≤ 2 ^ B.card ∧ (B.card : ℝ) ≤ C / ε := by
  refine ⟨?_, (theorem1 pos md none B a1).2⟩
  have := Fintype.card_le_of_injective stands apart
  simpa using this

/-- **Records are counted, and not distinctions.** `n` records with two ways each answer `2 ^ (2 ^ n)` different yes or no questions, and none of them costs more than the records do -/
theorem questions_that_go_by_the_records (n : ℕ) : Fintype.card ((Fin n → Bool) → Bool) = 2 ^ 2 ^ n := by simp

/-- **The other form of MD.** A task that takes `n` new records costs at least `n ε` more than what is held already. So the floor that grows with the task follows from the floor for one record -/
theorem a_task_pays_for_each_record_it_takes {price : Finset R → ℝ} {C ε : ℝ} (pos : 0 ≤ ε) (md : Floor price C ε) (A D : Finset R) (new : Disjoint A D) (a1 : price (A ∪ D) ≤ C) :
    ε * D.card ≤ price (A ∪ D) - price A := by linarith [each_new_record_is_paid pos md A D new a1]

end telling

/-! ## 2. What a change costs -/

section change
variable {S R : Type*} [DecidableEq R] {step : S → S → Prop} {rec : S → Finset R} {price : Finset R → ℝ} {C ε : ℝ}

/-- what it costs to go from `x` to `y`: the price of what is held at `y`, less the price of what is held at `x` -/
def change (price : Finset R → ℝ) (rec : S → Finset R) (x y : S) : ℝ := price (rec y) - price (rec x)

/-- **Theorem 6. A change costs what its new records cost.** Where no operation removes a record, a change that makes none costs nothing, and one that makes any costs at least `ε`. The costs of changes made one after another add. So there is no charge for motion by itself -/
theorem what_a_change_costs (k : Keeps step rec) (pos : 0 < ε) (md : Floor price C ε) (a1 : ∀ x, price (rec x) ≤ C) :
    (∀ x y, Reach step x y → rec y = rec x → change price rec x y = 0) ∧ (∀ x y, Reach step x y → rec y ≠ rec x → ε ≤ change price rec x y) ∧
    ∀ x y z, change price rec x y + change price rec y z = change price rec x z := by
  refine ⟨fun x y _ e => by unfold change; rw [e, sub_self], fun x y h ne => ?_, fun x y z => by unfold change; ring⟩
  have sub := records_stay k h
  have e : rec x ∪ (rec y \ rec x) = rec y := Finset.union_sdiff_of_subset sub
  have p := a_task_pays_for_each_record_it_takes pos.le md (rec x) (rec y \ rec x) Finset.disjoint_sdiff (by rw [e]; exact a1 y)
  rw [e] at p
  have one : 1 ≤ (rec y \ rec x).card := Finset.one_le_card.2 (Finset.sdiff_nonempty.2 fun q => ne (Finset.Subset.antisymm q sub))
  have : (1 : ℝ) ≤ ((rec y \ rec x).card : ℝ) := by exact_mod_cast one
  have := mul_le_mul_of_nonneg_left this pos.le
  unfold change; linarith

/-- a change can be undone exactly when it costs nothing, where what makes no record can be undone -/
theorem undone_exactly_when_it_is_free (k : Keeps step rec) (v : Reversible step rec) (pos : 0 < ε) (md : Floor price C ε) (a1 : ∀ x, price (rec x) ≤ C) {x y : S} (h : Reach step x y) :
    Reach step y x ↔ change price rec x y = 0 := by
  obtain ⟨free, paid, _⟩ := what_a_change_costs k pos md a1
  rw [undone_exactly_when k v h]
  exact ⟨free x y h, fun z => by_contra fun ne => absurd (paid x y h ne) (by linarith)⟩

end change

/-! ## 3. Forgetting never costs more -/

/-- **Theorem 2(b).** `W` holds the bills of the ways to do one task, and `W'` those of another. If each way to do the first also does the second, for no more, then the least cost of the second is no more than that of the first -/
theorem forgetting_never_costs_more {W W' : Set ℝ} {c c' : ℝ} (least : IsGLB W c) (least' : IsGLB W' c') (does : ∀ w ∈ W, ∃ w' ∈ W', w' ≤ w) : c' ≤ c :=
  least.2 fun w hw => let ⟨_, h, le⟩ := does w hw; (least'.1 h).trans le

end Paper1

#print axioms Paper1.how_many_can_be_told_apart
#print axioms Paper1.questions_that_go_by_the_records
#print axioms Paper1.a_task_pays_for_each_record_it_takes
#print axioms Paper1.what_a_change_costs
#print axioms Paper1.undone_exactly_when_it_is_free
#print axioms Paper1.forgetting_never_costs_more
