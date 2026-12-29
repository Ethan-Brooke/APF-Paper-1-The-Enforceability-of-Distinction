/-
Paper 1, additions to Theorems 1 and 7.

1. A least cost for the whole of what is held is enough for the bound on the number of records. It need not be shown for every additional record.
2. If records can also be released, a history can go on making records only as it releases others.
-/
import WhatCannotBeUndone
import Mathlib.Algebra.BigOperators.Intervals

set_option autoImplicit false

namespace Paper1

variable {S R : Type*} [DecidableEq R] {rec : S → Finset R} {price : Finset R → ℝ} {C ε : ℝ}

/-- each set of records that can be held costs at least `ε` for each of its records, on the whole -/
def OnTheWhole (price : Finset R → ℝ) (C ε : ℝ) : Prop := ∀ A : Finset R, price A ≤ C → ε * A.card ≤ price A

/-- the assumption of a least cost for every additional record implies this one -/
theorem each_gives_the_whole (pos : 0 < ε) (md : Floor price C ε) (none : price ∅ = 0) : OnTheWhole price C ε := fun A a1 => (theorem1 pos md none A a1).1

omit [DecidableEq R] in
/-- **Theorem 1(d).** It is enough for the bound -/
theorem counted_on_the_whole (pos : 0 < ε) (w : OnTheWhole price C ε) (B : Finset R) (a1 : price B ≤ C) : (B.card : ℝ) ≤ C / ε :=
  (le_div_iff₀ pos).2 (by linarith [w B a1, mul_comm ε (B.card : ℝ)])

/-- the converse fails. Let one record cost 2 and any two or more records 1 each: every set of `n` records costs at least `n`, and a second record costs nothing -/
theorem the_whole_does_not_give_each : ∃ price : Finset ℕ → ℝ, price ∅ = 0 ∧ OnTheWhole price 2 1 ∧ ¬ ∃ ε > 0, Floor price 2 ε := by
  refine ⟨fun A => if A.card = 1 then 2 else A.card, by simp, fun A _ => ?_, fun ⟨ε, pos, md⟩ => ?_⟩
  · dsimp only
    split_ifs with h
    · rw [h]; norm_num
    · rw [one_mul]
  · have := md {0} 1 (by decide) (by simp)
    simp at this; linarith

/-- how many records are made in the first `n` steps -/
def made (rec : S → Finset R) (c : ℕ → S) (n : ℕ) : ℕ := ∑ i ∈ Finset.range n, (rec (c (i + 1)) \ rec (c i)).card
/-- how many are released -/
def released (rec : S → Finset R) (c : ℕ → S) (n : ℕ) : ℕ := ∑ i ∈ Finset.range n, (rec (c i) \ rec (c (i + 1))).card

/-- what is held at the start and what is made is what is released and what is held at the end -/
theorem the_account (rec : S → Finset R) (c : ℕ → S) (n : ℕ) : (rec (c 0)).card + made rec c n = released rec c n + (rec (c n)).card := by
  induction n with
  | zero => simp [made, released]
  | succ n ih =>
    unfold made released at ih ⊢
    rw [Finset.sum_range_succ, Finset.sum_range_succ]
    have a := Finset.card_sdiff_add_card_inter (rec (c (n + 1))) (rec (c n))
    have b := Finset.card_sdiff_add_card_inter (rec (c n)) (rec (c (n + 1)))
    rw [Finset.inter_comm] at b
    omega

/-- **Theorem 7(c). To go on, it has to forget.** Without any condition on the operations, the number of records made is at most `C / ε`, less those held at the start, and one more for each that is released -/
theorem to_go_on_it_has_to_forget (pos : 0 < ε) (w : OnTheWhole price C ε) (c : ℕ → S) (a1 : ∀ i, price (rec (c i)) ≤ C) (n : ℕ) :
    (made rec c n : ℝ) ≤ C / ε - (rec (c 0)).card + released rec c n := by
  have h : ((rec (c 0)).card : ℝ) + made rec c n = released rec c n + (rec (c n)).card := by exact_mod_cast the_account rec c n
  linarith [counted_on_the_whole pos w (rec (c n)) (a1 n)]

/-- so if the number of records made has no bound, neither has the number of those released -/
theorem no_end_of_making_no_end_of_releasing (pos : 0 < ε) (w : OnTheWhole price C ε) (c : ℕ → S) (a1 : ∀ i, price (rec (c i)) ≤ C) (more : ∀ k, ∃ n, k ≤ made rec c n) :
    ∀ k, ∃ n, k ≤ released rec c n := by
  intro k
  obtain ⟨m, hm⟩ := exists_nat_ge (C / ε)
  obtain ⟨n, hn⟩ := more (k + m)
  refine ⟨n, ?_⟩
  have h := to_go_on_it_has_to_forget pos w c a1 n
  have : ((k + m : ℕ) : ℝ) ≤ made rec c n := by exact_mod_cast hn
  push_cast at this
  have z : (0 : ℝ) ≤ (rec (c 0)).card := Nat.cast_nonneg _
  exact_mod_cast (by linarith : (k : ℝ) ≤ released rec c n)

/-- where no record is released, the steps that make a record are at most `C / ε`, less the number of records held at the start -/
theorem steps_counted_on_the_whole {step : S → S → Prop} (k : Keeps step rec) (pos : 0 < ε) (w : OnTheWhole price C ε) (c : ℕ → S) (go : ∀ i, Reach step (c i) (c (i + 1)))
    (a1 : ∀ i, price (rec (c i)) ≤ C) (n : ℕ) : (((Finset.range n).filter fun i => rec (c (i + 1)) ≠ rec (c i)).card : ℝ) ≤ C / ε - (rec (c 0)).card := by
  have none : released rec c n = 0 := Finset.sum_eq_zero fun i _ => by rw [Finset.card_eq_zero, Finset.sdiff_eq_empty_iff_subset]; exact records_stay k (go i)
  have h := to_go_on_it_has_to_forget pos w c a1 n
  rw [none] at h
  have le : ((Finset.range n).filter fun i => rec (c (i + 1)) ≠ rec (c i)).card ≤ made rec c n := by
    rw [Finset.card_filter]
    refine Finset.sum_le_sum fun i _ => ?_
    split_ifs with ne
    · exact Finset.one_le_card.2 (Finset.sdiff_nonempty.2 fun s => ne (Finset.Subset.antisymm s (records_stay k (go i))))
    · exact Nat.zero_le _
  have : (((Finset.range n).filter fun i => rec (c (i + 1)) ≠ rec (c i)).card : ℝ) ≤ made rec c n := by exact_mod_cast le
  push_cast at h; linarith

end Paper1

#print axioms Paper1.each_gives_the_whole
#print axioms Paper1.counted_on_the_whole
#print axioms Paper1.the_whole_does_not_give_each
#print axioms Paper1.the_account
#print axioms Paper1.to_go_on_it_has_to_forget
#print axioms Paper1.no_end_of_making_no_end_of_releasing
#print axioms Paper1.steps_counted_on_the_whole
