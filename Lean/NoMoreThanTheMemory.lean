/-
Paper 1, on corrections in the strip model: no choice of steps and exchanges corrects more often than the memory has strips.

A strip has four states, so a memory of `n` strips has `4 ^ n`, and Theorem 11 alone would allow `2 n` corrections of a disturbance that happens or not. Steps and exchanges don't reach
that. With one strip as the system, `n` others as the memory and a reference, they correct at most `n` times, whichever steps and exchanges are chosen, and even if the choice differs from one
time to the next. `the_model_corrects` reaches `n`. So `n` is the largest number, exactly.

The reason. Steps and exchanges carry each pair to some place and turn it by some amount, both settled in advance. A pair that has stood at the place of the system when a disturbance was possible
carries it from then on. To set the system right, a pair must come there that carries none, and the pair that is the reference must carry none either.
-/
import TheModelCorrects

set_option autoImplicit false

namespace Paper1

open Minimal Simple

variable {M m : ℕ} (σ : Fin m → Equiv.Perm (Fin M))

/-- **a run of steps and exchanges carries each pair to a place and turns it,** and neither depends on how the pairs stand -/
theorem carried_and_turned (w : List (Step M m)) : ∃ (π : Equiv.Perm (Fin M)) (k : Fin M → ℕ), ∀ x a, steps σ w x a = turn^[k a] (x (π a)) := by
  induction w with
  | nil => exact ⟨1, fun _ => 0, fun _ _ => rfl⟩
  | cons s w ih =>
    obtain ⟨π, k, h⟩ := ih
    rcases s with r | j
    · refine ⟨π, fun a => k a + if π a = r then 1 else 0, fun x a => ?_⟩
      rw [show steps σ (.inl r :: w) x = steps σ w (step σ (.inl r) x) from rfl, h]
      simp only [step]
      split_ifs
      · rw [Function.iterate_add_apply]; rfl
      · rfl
    · exact ⟨π.trans (σ j), k, fun x a => by rw [show steps σ (.inr j :: w) x = steps σ w (step σ (.inr j) x) from rfl, h]; rfl⟩

/-- the pair at place `s` is stepped `d` times, or nothing happens -/
def disturbed (s : Fin M) (d : ℕ) (b : Bool) (x : Bits M) : Bits M := fun a => if a = s ∧ b = true then turn^[d] (x a) else x a

/-- how the pairs stand after `i` occasions. On each there is a disturbance or not, as `b` says, and then the run `w` of that occasion -/
def after (s : Fin M) (d : ℕ) (w : ℕ → List (Step M m)) (x : Bits M) (b : ℕ → Bool) : ℕ → Bits M
  | 0 => x
  | i + 1 => steps σ (w i) (disturbed s d (b i) (after s d w x b i))

/-- **what each pair carries.** `T i a` is the pair that stands at place `a` after `i` occasions. It has been turned by an amount settled in advance, and by `d` for each disturbance that met it at the place of the system -/
theorem what_each_pair_carries (s : Fin M) (d : ℕ) (w : ℕ → List (Step M m)) (x : Bits M) : ∃ (T : ℕ → Equiv.Perm (Fin M)) (K : ℕ → Fin M → ℕ), ∀ (b : ℕ → Bool) (i : ℕ) (a : Fin M),
    after σ s d w x b i a = turn^[K i a + d * ((Finset.range i).filter fun j => T j s = T i a ∧ b j = true).card] (x (T i a)) := by
  choose π k h using fun i => carried_and_turned σ (w i)
  let T : ℕ → Equiv.Perm (Fin M) := fun i => Nat.rec 1 (fun i t => (π i).trans t) i
  let K : ℕ → Fin M → ℕ := fun i => Nat.rec (fun _ => 0) (fun i c a => k i a + c (π i a)) i
  have T1 : ∀ i a, T (i + 1) a = T i (π i a) := fun _ _ => rfl
  have K1 : ∀ i a, K (i + 1) a = k i a + K i (π i a) := fun _ _ => rfl
  refine ⟨T, K, fun b i => ?_⟩
  induction i with
  | zero => intro a; rw [Finset.range_zero, Finset.filter_empty, Finset.card_empty, Nat.mul_zero]; rfl
  | succ i ih =>
    intro a
    have e : (T i s = T i (π i a)) ↔ π i a = s := ⟨fun q => ((T i).injective q).symm, fun q => by rw [q]⟩
    rw [show after σ s d w x b (i + 1) = steps σ (w i) (disturbed s d (b i) (after σ s d w x b i)) from rfl, h, T1, K1]
    simp only [disturbed]
    rw [Finset.range_add_one, Finset.filter_insert]
    by_cases q : π i a = s ∧ b i = true
    · rw [if_pos q, if_pos ⟨e.2 q.1, q.2⟩, ih, ← Function.iterate_add_apply, ← Function.iterate_add_apply, Finset.card_insert_of_notMem (by simp)]
      congr 1; ring_nf
    · rw [if_neg q, if_neg fun c => q ⟨e.1 c.1, c.2⟩, ih, ← Function.iterate_add_apply]
      congr 1; ring_nf

theorem a_turn_shows : ∀ (d : Fin 4) (r y : Place), d ≠ 0 → told r (turn^[(d : ℕ)] y) ≠ told r y ∧ told (turn^[(d : ℕ)] r) y ≠ told r y := by decide

/-- **no more corrections than strips of memory.** Let `n + 2` pairs be given: a reference at place `r`, a system at place `s`, and `n` others. A disturbance steps the system once, twice or three
times, or doesn't happen. After each of `N` occasions a run of steps and exchanges follows, which may be a different one each time and may move the reference too. If the system then reads the same
against the reference as at the start, after every occasion of every history, then `N` is at most `n` -/
theorem no_more_than_the_memory {n : ℕ} (σ : Fin m → Equiv.Perm (Fin (n + 2))) {r s : Fin (n + 2)} (rs : r ≠ s) (d : Fin 4) (hd : d ≠ 0) (w : ℕ → List (Step (n + 2) m)) (x : Bits (n + 2)) (z : Place) (N : ℕ)
    (corrects : ∀ (b : ℕ → Bool) (i : ℕ), i ≤ N → told (after σ s d w x b i r) (after σ s d w x b i s) = z) : N ≤ n := by
  obtain ⟨T, K, h⟩ := what_each_pair_carries σ s d w x
  -- one disturbance, on occasion `j` alone, against none
  have none' : ∀ i a, after σ s d w x (fun _ => false) i a = turn^[K i a] (x (T i a)) := fun i a => by rw [h]; simp
  have hit : ∀ j i a, j < i → T j s = T i a → after σ s d w x (fun k => decide (k = j)) i a = turn^[(d : ℕ)] (turn^[K i a] (x (T i a))) := by
    intro j i a ji e
    have c : ((Finset.range i).filter fun k => T k s = T i a ∧ decide (k = j) = true) = {j} := by
      ext k; simp only [Finset.mem_filter, Finset.mem_range, Finset.mem_singleton, decide_eq_true_eq]
      exact ⟨fun q => q.2.2, fun q => by subst q; exact ⟨ji, e, rfl⟩⟩
    rw [h, c, Finset.card_singleton, mul_one, add_comm, Function.iterate_add_apply]
  have miss : ∀ j i a, T j s ≠ T i a → after σ s d w x (fun k => decide (k = j)) i a = turn^[K i a] (x (T i a)) := by
    intro j i a e
    have c : ((Finset.range i).filter fun k => T k s = T i a ∧ decide (k = j) = true) = ∅ := by
      ext k; simp only [Finset.mem_filter, Finset.mem_range, Finset.notMem_empty, iff_false, decide_eq_true_eq]
      rintro ⟨_, q, rfl⟩; exact e q
    rw [h, c]; simp
  have fresh : ∀ i ≤ N, ∀ j < i, T j s ≠ T i s ∧ T j s ≠ T i r := by
    intro i hi j ji
    have c0 := corrects (fun _ => false) i hi
    have c1 := corrects (fun k => decide (k = j)) i hi
    rw [none', none'] at c0
    constructor
    · intro e
      rw [hit j i s ji e, miss j i r fun q => rs ((T i).injective (q.symm.trans e))] at c1
      exact (a_turn_shows d _ _ hd).1 (c1.trans c0.symm)
    · intro e
      rw [hit j i r ji e, miss j i s fun q => rs ((T i).injective (e.symm.trans q))] at c1
      exact (a_turn_shows d _ _ hd).2 (c1.trans c0.symm)
  -- the pairs that stood at the place of the system on occasions `0, …, N`, and the reference at the end, are all different
  let g : Fin (N + 2) → Fin (n + 2) := fun i => if (i : ℕ) ≤ N then T i s else T N r
  have inj : Function.Injective g := by
    have lt : ∀ i j : Fin (N + 2), (i : ℕ) < j → g i ≠ g j := by
      intro i j ij
      have iN : (i : ℕ) ≤ N := by omega
      by_cases jN : (j : ℕ) ≤ N
      · simp only [g, if_pos iN, if_pos jN]; exact (fresh j jN i ij).1
      · simp only [g, if_pos iN, if_neg jN]
        rcases Nat.lt_or_ge (i : ℕ) N with q | q
        · exact (fresh N le_rfl i q).2
        · rw [show (i : ℕ) = N by omega]; exact fun e => rs ((T N).injective e).symm
    intro i j e
    by_contra ne
    rcases Nat.lt_or_gt_of_ne (fun q => ne (Fin.ext q)) with q | q
    · exact lt i j q e
    · exact lt j i q e.symm
  have := Fintype.card_le_of_injective g inj
  simp only [Fintype.card_fin] at this; omega

/-- with nothing recorded, the pairs of a page move as these runs say. So the bound is one on the model of Theorem 14 -/
theorem it_is_the_model {n : ℕ} (σ : Fin m → Equiv.Perm (Fin (n + 1))) (w : List (Step (n + 1) m)) : ∀ x : Bits (n + 1), run σ (w.map .hold) ⟨x, ∅⟩ = ⟨steps σ w x, ∅⟩ := by
  induction w with
  | nil => exact fun _ => rfl
  | cons s w ih =>
    intro x
    rw [List.map_cons, run_cons, show cross σ (.hold s) (⟨x, ∅⟩ : Page n) = ⟨step σ s x, ∅⟩ from if_neg (nothing_is_stopped σ _), ih]; rfl

end Paper1

#print axioms Paper1.carried_and_turned
#print axioms Paper1.what_each_pair_carries
#print axioms Paper1.no_more_than_the_memory
#print axioms Paper1.it_is_the_model
