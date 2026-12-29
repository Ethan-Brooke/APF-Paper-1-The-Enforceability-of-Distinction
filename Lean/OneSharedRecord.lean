/-
Paper 1, The Enforceability of Distinction. Shared records, Theorem 13, and some of the small examples.
What two parties can say who draw their answers from one shared record; what a note between them allows.
-/
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity

set_option autoImplicit false

namespace PaperOne

open Finset

/-- An answer, written as `1` or `-1`. -/
def sign (b : Bool) : ℝ := if b then 1 else -1

/-- `p x y a b` is how often the answers are `a` and `b` when the questions are `x` and `y`. The table comes from one shared record
if there are finitely many records, each with a frequency that does not go by the questions, and the record settles the answer of each
party to each question that this party can be asked. -/
def FromOneRecord {X Y A B : Type*} [DecidableEq A] [DecidableEq B] (p : X → Y → A → B → ℝ) : Prop :=
  ∃ (R : Type) (_ : Fintype R) (w : R → ℝ) (f : R → X → A) (g : R → Y → B), (∀ r, 0 ≤ w r) ∧ ∑ r, w r = 1 ∧
    ∀ x y a b, p x y a b = ∑ r, w r * if f r x = a ∧ g r y = b then 1 else 0

/-- The average product of the two answers. -/
def average (p : Bool → Bool → Bool → Bool → ℝ) (x y : Bool) : ℝ := ∑ a, ∑ b, sign a * sign b * p x y a b

/-- The four averages, one of them with a minus sign. -/
def fourTogether (p : Bool → Bool → Bool → Bool → ℝ) : ℝ := average p false false + average p false true + average p true false - average p true true

/-- On one record the four products come to `2` or to `-2`. -/
theorem on_one_record (a a' b b' : Bool) : sign a * sign b + sign a * sign b' + sign a' * sign b - sign a' * sign b' = 2 ∨
    sign a * sign b + sign a * sign b' + sign a' * sign b - sign a' * sign b' = -2 := by
  cases a <;> cases a' <;> cases b <;> cases b' <;> norm_num [sign]

/-- **Theorem 13, first half (Bell; Clauser, Horne, Shimony and Holt).** Answers that come from one shared record keep to `2`. -/
theorem from_one_record_at_most_two {p : Bool → Bool → Bool → Bool → ℝ} (h : FromOneRecord p) : |fourTogether p| ≤ 2 := by
  obtain ⟨R, _, w, f, g, pos, one, eq⟩ := h
  have av : ∀ x y, average p x y = ∑ r, w r * (sign (f r x) * sign (g r y)) := by
    intro x y
    simp only [average, eq, mul_sum]
    rw [sum_congr rfl fun a _ => sum_comm, sum_comm]
    refine sum_congr rfl fun r _ => ?_
    cases f r x <;> cases g r y <;> simp [sign]
  have S : fourTogether p = ∑ r, w r * (sign (f r false) * sign (g r false) + sign (f r false) * sign (g r true) +
      sign (f r true) * sign (g r false) - sign (f r true) * sign (g r true)) := by
    simp only [fourTogether, av, ← sum_add_distrib, ← sum_sub_distrib]
    exact sum_congr rfl fun r _ => by ring
  rw [S]
  calc _ ≤ ∑ r, |w r * (sign (f r false) * sign (g r false) + sign (f r false) * sign (g r true) +
        sign (f r true) * sign (g r false) - sign (f r true) * sign (g r true))| := abs_sum_le_sum_abs _ _
    _ = ∑ r, w r * 2 := sum_congr rfl fun r _ => by
        rw [abs_mul, abs_of_nonneg (pos r)]
        rcases on_one_record (f r false) (f r true) (g r false) (g r true) with e | e <;> rw [e] <;> norm_num
    _ = 2 := by rw [← sum_mul, one, one_mul]

/-- What one party does, taken alone, does not go by the question that the other is asked, if the answers come from one shared record. -/
theorem from_one_record_no_signal {X Y A B : Type*} [DecidableEq A] [DecidableEq B] [Fintype B] {p : X → Y → A → B → ℝ} (h : FromOneRecord p) (x : X) (y y' : Y) (a : A) :
    ∑ b, p x y a b = ∑ b, p x y' a b := by
  obtain ⟨R, _, w, f, g, -, -, eq⟩ := h
  have : ∀ y, ∑ b, p x y a b = ∑ r, w r * if f r x = a then 1 else 0 := by
    intro y
    simp only [eq]
    rw [sum_comm]
    refine sum_congr rfl fun r _ => ?_
    by_cases e : f r x = a <;> simp [e]
  rw [this y, this y']

/-- **With a note.** Take any table in which the first party's answers, taken alone, do not go by the question put to the second. If the
second party first reads which question the first was asked and what the answer was, the table is had: the first answers with the
frequencies `q`, and the second with frequencies `s` that go by the note and by its own question. -/
theorem with_a_note {X Y A B : Type*} [Fintype A] [Fintype B] [Nonempty B] (p : X → Y → A → B → ℝ) (pos : ∀ x y a b, 0 ≤ p x y a b) (one : ∀ x y, ∑ a, ∑ b, p x y a b = 1)
    (alone : ∀ x y y' a, ∑ b, p x y a b = ∑ b, p x y' a b) : ∃ (q : X → A → ℝ) (s : X → A → Y → B → ℝ), (∀ x a, 0 ≤ q x a) ∧ (∀ x a y b, 0 ≤ s x a y b) ∧
    (Nonempty Y → ∀ x, ∑ a, q x a = 1) ∧ (∀ x a y, ∑ b, s x a y b = 1) ∧ ∀ x y a b, p x y a b = q x a * s x a y b := by
  classical
  have card : (0 : ℝ) < Fintype.card B := by exact_mod_cast Fintype.card_pos
  refine ⟨fun x a => if h : Nonempty Y then ∑ b, p x h.some a b else 0,
    fun x a y b => if ∑ b', p x y a b' = 0 then 1 / Fintype.card B else p x y a b / ∑ b', p x y a b', ?_, ?_, ?_, ?_, ?_⟩
  · intro x a
    dsimp only
    split
    · exact sum_nonneg fun b _ => pos _ _ _ _
    · exact le_rfl
  · intro x a y b
    dsimp only
    split
    · positivity
    · exact div_nonneg (pos _ _ _ _) (sum_nonneg fun b _ => pos _ _ _ _)
  · intro h x
    simp only [h, dite_true]
    exact one x _
  · intro x a y
    by_cases z : ∑ b', p x y a b' = 0
    · simp only [z, if_true, sum_const, card_univ, nsmul_eq_mul]
      field_simp
    · simp only [z, if_false, ← sum_div]
      exact div_self z
  · intro x y a b
    have h : Nonempty Y := ⟨y⟩
    simp only [h, dite_true]
    rw [alone x h.some y a]
    by_cases z : ∑ b', p x y a b' = 0
    · rw [z, zero_mul]
      exact (sum_eq_zero_iff_of_nonneg fun b _ => pos _ _ _ _).1 z b (mem_univ b)
    · simp only [z, if_false]
      field_simp

/-- That the order matters is not enough: the last of two settings wins, and one bit records it all. -/
theorem the_last_one_wins : let off : Bool → Bool := fun _ => false; let on : Bool → Bool := fun _ => true
    (∀ b, on (off b) = true) ∧ ∀ b, off (on b) = false := by simp

/-- Three demands of one unit each, and a budget of two: any two fit, and the three do not. -/
theorem three_coats_and_two_hooks : (∀ A : Finset (Fin 3), A ≠ univ → A.card ≤ 2) ∧ ¬ (univ : Finset (Fin 3)).card ≤ 2 := by decide

/-- Without a least cost there is no bound: records that take a half, a quarter, an eighth and so on all cost something, and any number of them stays under one unit. -/
theorem without_a_least_cost : (∀ i : ℕ, (0 : ℝ) < (1 / 2) ^ (i + 1)) ∧ ∀ n : ℕ, ∑ i ∈ range n, (1 / 2 : ℝ) ^ (i + 1) = 1 - (1 / 2) ^ n := by
  refine ⟨fun i => by positivity, fun n => ?_⟩
  induction n with
  | zero => simp
  | succ n ih => rw [sum_range_succ, ih]; ring

/-- A pair that can only be asked whether its two members agree: no test at either member, and the pairs are still told apart. -/
theorem a_test_of_both : (fun x : Bool × Bool => x.1 == x.2) (false, false) ≠ (fun x : Bool × Bool => x.1 == x.2) (false, true) := by decide

/-- Two readings through one shared amplifier: the amplifier is paid for once, and the two bills taken singly count it twice. -/
theorem one_amplifier (a b c : ℝ) (pos : 0 < c) : a + b + c < (a + c) + (b + c) := by linarith

end PaperOne
