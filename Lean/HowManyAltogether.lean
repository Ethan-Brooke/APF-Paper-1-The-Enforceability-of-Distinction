/-
Paper 1. How many conditions a finite budget lets records tell apart when different conditions may hold different records.
For one fixed set of `n` records the bound is `2 ^ n` (`how_many_can_be_told_apart`). If the records may be chosen from `M`, with at most `k` held at a time,
it is the sum over `j` from `0` to `k` of `C(M, j) * 2 ^ j`. With no end of records to choose from there is no bound, as an example shows
(`one_record_each`).
-/
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Nat.Choose.Sum
import Mathlib.Algebra.BigOperators.Fin
import WhatCannotBeUndone

set_option autoImplicit false

namespace Paper1

/-- what a condition holds: which records, and how each of them stands -/
abbrev Holding (M k : ℕ) : Type := (B : {B : Finset (Fin M) // B.card ≤ k}) × (B.1 → Bool)

/-- **the count,** when at most `k` records out of `M` are held at a time -/
theorem how_many_altogether {M k N : ℕ} (stands : Fin N → Holding M k) (apart : Function.Injective stands) :
    N ≤ ∑ j ∈ Finset.range (k + 1), M.choose j * 2 ^ j := by
  have h := Fintype.card_le_of_injective stands apart
  rw [Fintype.card_fin, Fintype.card_sigma] at h
  refine h.trans (le_of_eq ?_)
  have e : ∑ B : {B : Finset (Fin M) // B.card ≤ k}, Fintype.card (B.1 → Bool) = ∑ B ∈ Finset.univ.filter (fun B : Finset (Fin M) => B.card ≤ k), 2 ^ B.card := by
    rw [Finset.sum_subtype (Finset.univ.filter fun B : Finset (Fin M) => B.card ≤ k) (p := fun B => B.card ≤ k) (by simp)]
    exact Finset.sum_congr rfl fun B _ => by simp
  rw [e, ← Finset.sum_fiberwise_of_maps_to (s := Finset.univ.filter fun B : Finset (Fin M) => B.card ≤ k) (t := Finset.range (k + 1)) (g := Finset.card)
    (fun B hB => Finset.mem_range.2 (by have := (Finset.mem_filter.1 hB).2; omega))]
  refine Finset.sum_congr rfl fun j hj => ?_
  have hj : j ≤ k := by have := Finset.mem_range.1 hj; omega
  have s : (Finset.univ.filter fun B : Finset (Fin M) => B.card ≤ k).filter (fun B => B.card = j) = Finset.powersetCard j Finset.univ := by
    ext B; simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_powersetCard, Finset.subset_univ]; omega
  rw [s, Finset.sum_congr rfl fun B hB => by rw [(Finset.mem_powersetCard.1 hB).2], Finset.sum_const, Finset.card_powersetCard, Finset.card_univ, Fintype.card_fin, smul_eq_mul]

/-- and that many can be told apart: the holdings themselves -/
theorem and_that_many (M k : ℕ) : Fintype.card (Holding M k) = ∑ j ∈ Finset.range (k + 1), M.choose j * 2 ^ j := by
  refine le_antisymm (how_many_altogether (Fintype.equivFin (Holding M k)).symm (Equiv.injective _)) ?_
  rw [Fintype.card_sigma]
  have e : ∑ B : {B : Finset (Fin M) // B.card ≤ k}, Fintype.card (B.1 → Bool) = ∑ B ∈ Finset.univ.filter (fun B : Finset (Fin M) => B.card ≤ k), 2 ^ B.card := by
    rw [Finset.sum_subtype (Finset.univ.filter fun B : Finset (Fin M) => B.card ≤ k) (p := fun B => B.card ≤ k) (by simp)]
    exact Finset.sum_congr rfl fun B _ => by simp
  rw [e, ← Finset.sum_fiberwise_of_maps_to (s := Finset.univ.filter fun B : Finset (Fin M) => B.card ≤ k) (t := Finset.range (k + 1)) (g := Finset.card)
    (fun B hB => Finset.mem_range.2 (by have := (Finset.mem_filter.1 hB).2; omega))]
  refine Finset.sum_le_sum fun j hj => ?_
  have hj : j ≤ k := by have := Finset.mem_range.1 hj; omega
  have s : (Finset.univ.filter fun B : Finset (Fin M) => B.card ≤ k).filter (fun B => B.card = j) = Finset.powersetCard j Finset.univ := by
    ext B; simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_powersetCard, Finset.subset_univ]; omega
  rw [s, Finset.sum_congr rfl fun B hB => by rw [(Finset.mem_powersetCard.1 hB).2], Finset.sum_const, Finset.card_powersetCard, Finset.card_univ, Fintype.card_fin, smul_eq_mul]

/-- one record each, and no end of them: both assumptions hold with the budget `ε`, and no two conditions hold the same record -/
theorem one_record_each (ε : ℝ) : Floor (fun A : Finset ℕ => ε * A.card) ε ε ∧ (∀ i : ℕ, ε * (({i} : Finset ℕ).card : ℝ) ≤ ε) ∧ Function.Injective fun i : ℕ => ({i} : Finset ℕ) := by
  refine ⟨fun A r hr _ => ?_, fun i => by simp, fun i j h => by simpa using h⟩
  simp only [Finset.card_insert_of_notMem hr]; push_cast; linarith

variable {S R : Type*} {step : S → S → Prop} {rec : S → Finset R}

/-- **"Later" in two ways.** Where records are kept and what makes none can be undone, to be later is to be reached with no way back. This is the word as Paper 50 has it -/
theorem later_is_no_way_back (k : Keeps step rec) (v : Reversible step rec) (x y : S) : Later step rec x y ↔ Reach step x y ∧ ¬ Reach step y x :=
  ⟨fun h => ⟨h.1, a_new_record_is_not_undone k h.1 h.2⟩, fun h => ⟨h.1, fun e => h.2 ((undone_exactly_when k v h.1).2 e)⟩⟩

end Paper1

#print axioms Paper1.and_that_many
#print axioms Paper1.later_is_no_way_back
