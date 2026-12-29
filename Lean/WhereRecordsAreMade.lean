/-
Paper 1, Theorem 7, and the condition under which there is a way back: how many steps make a record, and where records are made.

1. How many steps make a record is bounded without the return condition (K2), and what is held at the start counts against the budget.
2. The return condition (K2) holds wherever the operations that make no record are one-to-one on finitely many conditions.
3. On finitely many conditions a one-to-one operation that removes no record makes none. So a record is made only where two conditions are taken to one.
-/
import WhatCannotBeUndone
import Mathlib.Dynamics.PeriodicPts.Lemmas
import Mathlib.Algebra.Order.Floor.Semiring
import Mathlib.Data.Fin.VecNotation

set_option autoImplicit false

namespace Paper1

variable {S R : Type*} {step : S → S → Prop} {rec : S → Finset R}

/-- **The number of steps that make a record,** with (K1) alone. It is at most the room that is left at the start, in units of `ε`. Each of these steps cannot be undone -/
theorem steps_that_make_a_record [DecidableEq R] (k : Keeps step rec) {price : Finset R → ℝ} {C ε : ℝ} (pos : 0 < ε) (md : Floor price C ε)
    (c : ℕ → S) (go : ∀ i, Reach step (c i) (c (i + 1))) (a1 : ∀ i, price (rec (c i)) ≤ C) :
    {i | rec (c (i + 1)) ≠ rec (c i)}.Finite ∧ {i | rec (c (i + 1)) ≠ rec (c i)}.ncard ≤ ⌊(C - price (rec (c 0))) / ε⌋₊ ∧
      ∀ i, rec (c (i + 1)) ≠ rec (c i) → ¬ Reach step (c (i + 1)) (c i) := by
  have few : ∀ F : Finset ℕ, (F : Set ℕ) ⊆ {i | rec (c (i + 1)) ≠ rec (c i)} → (F.card : ℝ) ≤ (C - price (rec (c 0))) / ε := by
    intro F hF
    have p := paid_along_the_way k pos.le md c go a1 (F.sup id + 1)
    have sub : F ⊆ (Finset.range (F.sup id + 1)).filter fun i => rec (c (i + 1)) ≠ rec (c i) := fun i hi =>
      Finset.mem_filter.2 ⟨Finset.mem_range.2 (Nat.lt_succ_of_le (Finset.le_sup (f := id) hi)), hF hi⟩
    refine ((Nat.cast_le (α := ℝ)).2 (Finset.card_le_card sub)).trans ((le_div_iff₀ pos).2 ?_)
    have := a1 (F.sup id + 1)
    rw [mul_comm]; linarith
  have fin : {i | rec (c (i + 1)) ≠ rec (c i)}.Finite := by
    by_contra inf
    obtain ⟨n, hn⟩ := exists_nat_gt ((C - price (rec (c 0))) / ε)
    obtain ⟨F, hF, card⟩ := Set.Infinite.exists_subset_card_eq inf n
    have := few F hF; rw [card] at this; linarith
  refine ⟨fin, ?_, fun i h => a_new_record_is_not_undone k (go i) h⟩
  rw [Set.ncard_eq_toFinset_card _ fin]
  exact Nat.le_floor (few _ (by simp))

/-- with (K2) there are no others: the steps that cannot be undone are those that make a record -/
theorem and_there_are_no_others (k : Keeps step rec) (v : Reversible step rec) (c : ℕ → S) (go : ∀ i, Reach step (c i) (c (i + 1))) :
    {i | ¬ Reach step (c (i + 1)) (c i)} = {i | rec (c (i + 1)) ≠ rec (c i)} := by
  ext i; exact not_congr (undone_exactly_when k v (go i))

/-- one condition leads to another when some operation in `F` takes the one to the other -/
def By (F : Set (S → S)) (x y : S) : Prop := ∃ f ∈ F, y = f x

theorem again_and_again {F : Set (S → S)} {f : S → S} (hf : f ∈ F) (n : ℕ) (x : S) : Reach (By F) x (f^[n] x) := by
  induction n with
  | zero => exact Relation.ReflTransGen.refl
  | succ n ih => rw [Function.iterate_succ_apply']; exact Relation.ReflTransGen.tail ih ⟨f, hf, rfl⟩

/-- **Where the return condition holds.** Take each operation on the conditions at which it makes no record. Let these be finitely many, let the operation keep them among themselves, and let it be one-to-one on them. Then every change that makes no record has a way back: the same operation, repeated -/
theorem where_there_is_a_way_back {F : Set (S → S)} (rec : S → Finset R) (fin : ∀ f ∈ F, {x | rec (f x) = rec x}.Finite)
    (among : ∀ f ∈ F, Set.MapsTo f {x | rec (f x) = rec x} {x | rec (f x) = rec x}) (one : ∀ f ∈ F, Set.InjOn f {x | rec (f x) = rec x}) :
    Reversible (By F) rec := by
  rintro x _ ⟨f, hf, rfl⟩ h
  have : Finite {x | rec (f x) = rec x} := (fin f hf).to_subtype
  let g : {x | rec (f x) = rec x} → {x | rec (f x) = rec x} := (among f hf).restrict
  have inj : Function.Injective g := fun a b e => Subtype.ext (one f hf a.2 b.2 (congrArg Subtype.val e))
  obtain ⟨n, npos, hn⟩ := inj.mem_periodicPts ⟨x, h⟩
  have it : ∀ m (y : {x | rec (f x) = rec x}), ((g^[m] y : {x | rec (f x) = rec x}) : S) = f^[m] y := by
    intro m; induction m with
    | zero => exact fun _ => rfl
    | succ m ih => intro y; rw [Function.iterate_succ_apply, Function.iterate_succ_apply, ih]; rfl
  have back : f^[n] x = x := (it n ⟨x, h⟩).symm.trans (congrArg Subtype.val hn)
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
  have := again_and_again hf m (f x)
  rwa [← Function.iterate_succ_apply, back] at this

/-- That the operation keeps these conditions among themselves cannot be omitted. Let one operation take `0` to `1`, `1` to `2` and leave `2` as it is, and let a record be held at `2` alone. The operation makes no record at `0` and at `2`, and it is one-to-one on these two. It leads from `0` to `1` without a record, and nothing leads back -/
theorem it_has_to_stay_among : ∃ (f : Fin 3 → Fin 3) (rec : Fin 3 → Finset Unit), (∀ x, rec x ⊆ rec (f x)) ∧ Set.InjOn f {x | rec (f x) = rec x} ∧
    rec (f 0) = rec 0 ∧ ¬ Reach (By {f}) (f 0) 0 := by
  refine ⟨![1, 2, 2], ![∅, ∅, {()}], by decide, ?_, by decide, fun h => ?_⟩
  · intro x hx y hy e; revert x y; decide
  · have : ∀ y, Reach (By {(![1, 2, 2] : Fin 3 → Fin 3)}) 1 y → y ≠ 0 := by
      intro y r
      induction r with
      | refl => decide
      | tail _ st ih =>
        obtain ⟨f, rfl, rfl⟩ := st
        rename_i u _
        exact (by decide : ∀ u : Fin 3, u ≠ 0 → (![1, 2, 2] : Fin 3 → Fin 3) u ≠ 0) u ih
    exact this 0 h rfl

/-- **Records are made only where conditions are merged.** On finitely many conditions, a one-to-one operation that removes no record makes none -/
theorem one_to_one_makes_no_record [Finite S] {f : S → S} (one : Function.Injective f) (keeps : ∀ x, rec x ⊆ rec (f x)) (x : S) : rec (f x) = rec x := by
  have up : ∀ (n : ℕ) (y : S), rec y ⊆ rec (f^[n] y) := by
    intro n; induction n with
    | zero => exact fun _ => subset_rfl
    | succ n ih => intro y; rw [Function.iterate_succ_apply]; exact (keeps y).trans (ih _)
  obtain ⟨n, npos, hn⟩ := one.mem_periodicPts x
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
  have b : f^[m] (f x) = x := by rw [← Function.iterate_succ_apply]; exact hn
  exact Finset.Subset.antisymm (by have := up m (f x); rwa [b] at this) (keeps x)

/-- so an operation that makes a record somewhere takes two different conditions to one -/
theorem a_record_merges_two [Finite S] {f : S → S} (keeps : ∀ x, rec x ⊆ rec (f x)) {x : S} (new : rec (f x) ≠ rec x) : ∃ y z, y ≠ z ∧ f y = f z := by
  by_contra h; push Not at h
  exact new (one_to_one_makes_no_record (fun y z e => by_contra fun ne => h y z ne e) keeps x)

/-- finitely many conditions are needed. On the natural numbers the next number is a one-to-one operation, and it can make a record each time -/
theorem with_no_end_of_conditions : ∃ rec : ℕ → Finset ℕ, Function.Injective Nat.succ ∧ (∀ x, rec x ⊆ rec x.succ) ∧ ∀ x, rec x.succ ≠ rec x := by
  refine ⟨Finset.range, Nat.succ_injective, fun x => Finset.range_subset_range.2 (Nat.le_succ x), fun x h => ?_⟩
  have := congrArg Finset.card h; simp at this

end Paper1

#print axioms Paper1.steps_that_make_a_record
#print axioms Paper1.and_there_are_no_others
#print axioms Paper1.where_there_is_a_way_back
#print axioms Paper1.it_has_to_stay_among
#print axioms Paper1.one_to_one_makes_no_record
#print axioms Paper1.a_record_merges_two
#print axioms Paper1.with_no_end_of_conditions
