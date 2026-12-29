/-
Paper 1, what a record of the strip model is, by Definition 1, with an addition to Theorem 14(c).

A query made at once returns the value of a bit, and the value is the same whether the bit is recorded or not. What shows the record is that the bit stays. It reads 1 after every run,
and a bit that is not recorded can be brought to 0 by at most two steps of its own strip. So the tests that read a record are queries after steps of the same strip. They look at one strip each.
-/
import TheStripsMeetIt

set_option autoImplicit false

namespace Paper1

open Minimal

variable {n m : ℕ} (σ : Fin m → Equiv.Perm (Fin (n + 1)))

/-- `k` steps of strip `a` -/
def own (a : Fin n) (k : ℕ) : List (Line n m) := List.replicate k (.hold (.inl a.succ))

/-- what a query of a strip returns after `k` steps of that strip, from the condition of the strip alone -/
def look (s : Place × (Bool × Bool)) (k : ℕ) (b : Bool) : Bool := side b ((ownStep s.2)^[k] s.1)

theorem own_runs (a : Fin n) (k : ℕ) : ∀ P : Page n, (run σ (own a k) P).book = P.book ∧ (run σ (own a k) P).reads a = (ownStep (recs P.book a))^[k] (P.reads a) := by
  induction k with
  | zero => exact fun P => ⟨rfl, rfl⟩
  | succ k ih =>
    intro P
    obtain ⟨h1, h2⟩ := own_line σ a P
    obtain ⟨i1, i2⟩ := ih (cross σ (.hold (.inl a.succ)) P)
    refine ⟨?_, ?_⟩
    · show (run σ (own a k) (cross σ (.hold (.inl a.succ)) P)).book = _; rw [i1, h1]
    · show (run σ (own a k) (cross σ (.hold (.inl a.succ)) P)).reads a = _
      rw [i2, h1, h2, Function.update_self, Function.iterate_succ_apply]

/-- **the test looks at one strip.** What a query returns after steps of the same strip depends on the condition of that strip alone. The steps make no record -/
theorem a_test_of_one_strip (P : Page n) (a : Fin n) (k : ℕ) (b : Bool) : (run σ (own a k) P).shows (a, b) = look (strip P a) k b ∧ (run σ (own a k) P).book = P.book := by
  obtain ⟨h1, h2⟩ := own_runs σ a k P
  exact ⟨by rw [Page.shows, h2]; rfl, h1⟩

theorem by_cases_of_a_strip : ∀ s : Place × (Bool × Bool), ((s.2.1 = true → side false s.1 = true) ∧ (s.2.2 = true → side true s.1 = true)) →
    (s.2.1 = true ↔ ∀ k : Fin 3, look s k false = true) ∧ (s.2.2 = true ↔ ∀ k : Fin 3, look s k true = true) := by decide

/-- **a record can be read.** A bit is recorded exactly when it reads 1 at once, after one step and after two steps of its strip -/
theorem a_record_can_be_read (P : Page n) (t : P.True) (o : Output n) : o ∈ P.book ↔ ∀ k : Fin 3, (run σ (own o.1 k) P).shows o = true := by
  obtain ⟨a, b⟩ := o
  have f := ((the_strips_are_parts (n := n) (ε := 0)).1 P).1 t a
  have c := by_cases_of_a_strip (strip P a) f
  have e : ∀ k : Fin 3, (run σ (own a k) P).shows (a, b) = look (strip P a) k b := fun k => (a_test_of_one_strip σ P a k b).1
  simp only [e]
  cases b
  · exact (show (a, false) ∈ P.book ↔ (strip P a).2.1 = true by simp [strip, recs]).trans c.1
  · exact (show (a, true) ∈ P.book ↔ (strip P a).2.2 = true by simp [strip, recs]).trans c.2

/-- **it lasts, and nothing else does.** A bit is recorded exactly when it reads 1 after every run, whatever steps, exchanges and queries the run is made of -/
theorem a_record_is_what_lasts (P : Page n) (t : P.True) (o : Output n) : o ∈ P.book ↔ ∀ w : List (Line n m), (run σ w P).shows o = true :=
  ⟨fun h w => (what_is_recorded_stays σ w P o h).trans (t o h), fun h => (a_record_can_be_read σ P t o).2 fun _ => h _⟩

/-- **a query made at once does not show it.** There are two pages that differ in a record, and every query made at once returns the same at both -/
theorem not_at_once : ∃ P Q : Page 1, P.True ∧ Q.True ∧ P.book ≠ Q.book ∧ ∀ o, P.shows o = Q.shows o := by
  refine ⟨⟨fun a => if a = 0 then (false, false) else (true, false), ∅⟩, ⟨fun a => if a = 0 then (false, false) else (true, false), {(0, false)}⟩, ?_, ?_, ?_, ?_⟩
  · intro o ho; exact absurd ho (Finset.notMem_empty o)
  · intro o ho; rw [Finset.mem_singleton.1 ho]; decide
  · decide
  · intro o; rfl

/-- **the tests tell all conditions of a strip apart:** where it stands, and which of its bits are recorded. There are nine -/
theorem all_conditions_of_a_strip : (∀ s s' : Place × (Bool × Bool), ((s.2.1 = true → side false s.1 = true) ∧ (s.2.2 = true → side true s.1 = true)) →
    ((s'.2.1 = true → side false s'.1 = true) ∧ (s'.2.2 = true → side true s'.1 = true)) → (∀ k : Fin 4, ∀ b, look s k b = look s' k b) → s = s') ∧
    (Finset.univ.filter fun s : Place × (Bool × Bool) => (s.2.1 = true → side false s.1 = true) ∧ (s.2.2 = true → side true s.1 = true)).card = 9 := by
  constructor
  · decide +kernel
  · decide

end Paper1

#print axioms Paper1.a_test_of_one_strip
#print axioms Paper1.a_record_can_be_read
#print axioms Paper1.a_record_is_what_lasts
#print axioms Paper1.not_at_once
#print axioms Paper1.all_conditions_of_a_strip
