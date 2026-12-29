/-
Paper 1. The strip model holds a system and a memory. One strip is the system, `k` others are the memory, and one exchange moves all of them on by a place.
A disturbance turns both bits of the system over, or doesn't. After every exchange the system is blank again, up to `k` times, nothing is recorded, and the memory
strips hold what happened. A query of a memory strip then makes a record exactly when the disturbance took place.
And the bound on steps that can't be undone is reached: `2 n` queries in a row can each make a new record.
-/
import MinimalPage

set_option autoImplicit false

namespace Paper1

open Minimal Simple

/-- the exchange that moves every strip on by one place, and the last one to the first -/
def on (k : ℕ) : Fin 1 → Equiv.Perm (Fin (k + 1)) := fun _ => (finRotate (k + 1)).symm

/-- one round: the system is turned over or not, and then the exchange -/
def round (k : ℕ) (b : Bool) : List (Step (k + 1) 1) := (if b then [.inl 0, .inl 0] else []) ++ [.inr 0]

/-- how the strips stand after a history: the system blank, and the memory holding the history, the last entry first -/
def holds (k : ℕ) (l : List Bool) : Bits (k + 1) := Fin.cases (false, false) fun i => (l.reverse.getD i false, l.reverse.getD i false)

theorem one_round (k : ℕ) (l : List Bool) (b : Bool) (h : l.length < k) : steps (on k) (round k b) (holds k l) = holds k (l ++ [b]) := by
  obtain ⟨k, rfl⟩ : ∃ k', k = k' + 1 := ⟨k - 1, by omega⟩
  have key : ∀ x : Bits (k + 2), x 0 = (b, b) → (∀ i : Fin (k + 1), x i.succ = holds (k + 1) l i.succ) → step (on (k + 1)) (.inr 0) x = holds (k + 1) (l ++ [b]) := by
    intro x x0 xs
    funext a
    change x ((finRotate (k + 2)).symm a) = _
    refine Fin.cases ?_ (fun i => ?_) a
    · have : (finRotate (k + 2)).symm 0 = Fin.last (k + 1) := by rw [Equiv.symm_apply_eq, finRotate_last]
      rw [this, show Fin.last (k + 1) = (Fin.last k).succ from rfl, xs]
      have e : l.reverse.getD (Fin.last k : Fin (k + 1)) false = false := by
        rw [List.getD_eq_getElem?_getD, List.getElem?_eq_none (by simp; omega)]; rfl
      simp only [holds, Fin.cases_succ, Fin.cases_zero, e]
    · have : (finRotate (k + 2)).symm i.succ = i.castSucc := by rw [Equiv.symm_apply_eq, finRotate_apply]; exact (Fin.coeSucc_eq_succ).symm
      rw [this]
      refine Fin.cases ?_ (fun i' => ?_) i
      · rw [Fin.castSucc_zero, x0]
        change (b, b) = ((l ++ [b]).reverse.getD 0 false, (l ++ [b]).reverse.getD 0 false)
        simp
      · rw [Fin.castSucc_succ, xs]; simp [holds]
  cases b with
  | false => exact key _ rfl fun _ => rfl
  | true =>
    refine key (step (on (k + 1)) (.inl 0) (step (on (k + 1)) (.inl 0) (holds (k + 1) l))) ?_ fun i => ?_
    · rfl
    · have e : ∀ y : Bits (k + 2), step (on (k + 1)) (.inl 0) y i.succ = y i.succ := fun y => by
        simp only [Simple.step]; rw [if_neg (Fin.succ_ne_zero i)]
      rw [e, e]

/-- **the strips hold the history,** as long as there is a memory strip for each entry -/
theorem after_a_history (k : ℕ) (l : List Bool) (h : l.length ≤ k) : steps (on k) (l.flatMap (round k)) (holds k []) = holds k l := by
  induction l using List.reverseRecOn with
  | nil => rfl
  | append_singleton l b ih =>
    rw [List.length_append, List.length_singleton] at h
    rw [List.flatMap_append, show steps (on k) (l.flatMap (round k) ++ [b].flatMap (round k)) (holds k []) = steps (on k) ([b].flatMap (round k)) (steps (on k) (l.flatMap (round k)) (holds k [])) from
      List.foldl_append, ih (by omega), List.flatMap_singleton, one_round k l b (by omega)]

/-- **the model corrects.** On a page of `k + 1` strips with nothing recorded and all of them blank, `k` disturbances of strip `0` are corrected one after another by one and the same
exchange. Strip `0` is blank after each, nothing is recorded, and a query of memory strip `i` would make a record exactly if the disturbance `i` rounds before the last took place -/
theorem the_model_corrects (k : ℕ) : ∃ (σ : Fin 1 → Equiv.Perm (Fin (k + 1 + 1))), ∀ l : List Bool, l.length ≤ k →
    let P := run σ ((l.flatMap (round k)).map (onPage id)) (blank (holds k []))
    P.reads 0 = (false, false) ∧ P.book = ∅ ∧ ∀ i : Fin k, P.shows (i.succ, false) = l.reverse.getD i false := by
  obtain ⟨σ, hσ⟩ := can_be_had (on k)
  refine ⟨σ, fun l h => ?_⟩
  obtain ⟨r, b⟩ := it_is_the_simple_model hσ (l.flatMap (round k)) (blank (holds k [])) fun s _ => nothing_is_stopped σ _
  rw [blank_reads, after_a_history k l h] at r
  refine ⟨by rw [r]; rfl, b, fun i => ?_⟩
  rw [Page.shows, r]; rfl

variable {n m : ℕ} (σ : Fin m → Equiv.Perm (Fin (n + 1)))

/-- a query that finds a bit at one records it, whatever is recorded already -/
theorem queries_in_a_row (P : Page n) (all : ∀ o, P.shows o = true) (os : List (Output n)) : (run σ (os.map .record) P).ring = P.ring ∧ (run σ (os.map .record) P).book = P.book ∪ os.toFinset := by
  induction os generalizing P with
  | nil => simp
  | cons o os ih =>
    have e : cross σ (.record o) P = { P with book := insert o P.book } := by
      rw [cross, if_neg (by simp [Stopped])]; exact if_pos (all o)
    rw [List.map_cons, run_cons, e]
    obtain ⟨h1, h2⟩ := ih { P with book := insert o P.book } all
    refine ⟨h1, ?_⟩
    rw [h2, List.toFinset_cons, Finset.insert_union, Finset.union_insert]

/-- **the bound of `2 n` is reached.** There is a page, and a list of `2 n` queries, each of which makes a new record -/
theorem the_bound_is_reached (n : ℕ) : ∃ (P : Page n) (os : List (Output n)), os.length = 2 * n ∧ P.book = ∅ ∧ ∀ i ≤ 2 * n, ∀ {m : ℕ} (σ : Fin m → Equiv.Perm (Fin (n + 1))), (run σ ((os.take i).map .record) P).book.card = i := by
  refine ⟨blank fun _ => (true, true), (Finset.univ : Finset (Output n)).toList, by simp [mul_comm], rfl, fun i hi m σ => ?_⟩
  rw [(queries_in_a_row σ _ (fun o => by rw [Page.shows, blank_reads]; obtain ⟨a, b⟩ := o; cases b <;> rfl) _).2]
  rw [show (blank fun _ : Fin n => (true, true)).book = ∅ from rfl, Finset.empty_union, List.toFinset_card_of_nodup ((List.take_sublist _ _).nodup (Finset.nodup_toList _)), List.length_take]
  simp; omega

end Paper1

#print axioms Paper1.the_model_corrects
#print axioms Paper1.the_bound_is_reached
