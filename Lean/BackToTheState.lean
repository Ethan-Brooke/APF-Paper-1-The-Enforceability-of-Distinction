/-
Paper 1, addition to Theorem 5: undoing for states instead of conditions.

Two conditions that no test distinguishes are one state. If every test can also be made after every operation, the operations act on states, and it is a
matter of the state whether a change can be undone.
-/
import WhereRecordsAreMade

set_option autoImplicit false

namespace Paper1

variable {S R V : Type*} {F : Set (S → S)} {rec : S → Finset R}

/-- no test in `T` distinguishes `x` from `y` -/
def SameState (T : Set (S → V)) (x y : S) : Prop := ∀ t ∈ T, t x = t y

/-- every test can be made after every operation -/
def Closed (T : Set (S → V)) (F : Set (S → S)) : Prop := ∀ t ∈ T, ∀ f ∈ F, t ∘ f ∈ T

/-- **Operations act on states.** Whatever is reached from `x`, a condition in the same state is reached from any `x'` in the state of `x` -/
theorem operations_act_on_states {T : Set (S → V)} (cl : Closed T F) {x x' y : S} (s : SameState T x x') (h : Reach (By F) x y) : ∃ y', Reach (By F) x' y' ∧ SameState T y y' := by
  induction h with
  | refl => exact ⟨x', Relation.ReflTransGen.refl, s⟩
  | tail _ st ih =>
    obtain ⟨y', r, e⟩ := ih
    obtain ⟨f, hf, rfl⟩ := st
    exact ⟨f y', r.tail ⟨f, hf, rfl⟩, fun t ht => e (t ∘ f) (cl t ht f hf)⟩

/-- **A gain of records excludes the return to the state,** and not only to the condition, if it is a matter of the state which records are held -/
theorem not_back_to_the_state {T : Set (S → V)} (of_state : ∀ x y, SameState T x y → rec x = rec y) (k : Keeps (By F) rec) {x y : S} (h : Reach (By F) x y) (new : rec y ≠ rec x) :
    ¬ ∃ z, Reach (By F) y z ∧ SameState T z x := fun ⟨z, r, s⟩ =>
  new (Finset.Subset.antisymm (by have := records_stay k r; rwa [of_state z x s] at this) (records_stay k h))

/-- **Theorem 5(b) for states.** Let each operation that makes no record have a way back to the state. Then a change has a way back to the state exactly when the records are the same -/
theorem back_to_the_state_exactly_when {T : Set (S → V)} (cl : Closed T F) (of_state : ∀ x y, SameState T x y → rec x = rec y) (k : Keeps (By F) rec)
    (back : ∀ x, ∀ f ∈ F, rec (f x) = rec x → ∃ z, Reach (By F) (f x) z ∧ SameState T z x) {x y : S} (h : Reach (By F) x y) :
    (∃ z, Reach (By F) y z ∧ SameState T z x) ↔ rec y = rec x := by
  refine ⟨fun b => by_contra fun ne => not_back_to_the_state of_state k h ne b, ?_⟩
  induction h with
  | refl => exact fun _ => ⟨x, Relation.ReflTransGen.refl, fun _ _ => rfl⟩
  | tail r st ih =>
    intro e
    rename_i u w
    have a := records_stay k r
    have b := k _ _ st
    have eu : rec u = rec x := Finset.Subset.antisymm (e ▸ b) a
    obtain ⟨f, hf, rfl⟩ := st
    obtain ⟨z, rz, sz⟩ := back u f hf (e.trans eu.symm)
    obtain ⟨z', rz', sz'⟩ := ih eu
    obtain ⟨z'', r'', s''⟩ := operations_act_on_states cl (fun t ht => (sz t ht).symm) rz'
    exact ⟨z'', rz.trans r'', fun t ht => (s'' t ht).symm.trans (sz' t ht)⟩

/-- the return condition for conditions implies the one for states -/
theorem back_to_the_condition_is_more (T : Set (S → V)) (v : Reversible (By F) rec) : ∀ x, ∀ f ∈ F, rec (f x) = rec x → ∃ z, Reach (By F) (f x) z ∧ SameState T z x :=
  fun x f hf e => ⟨x, v _ _ ⟨f, hf, rfl⟩ e, fun _ _ => rfl⟩

end Paper1

#print axioms Paper1.operations_act_on_states
#print axioms Paper1.not_back_to_the_state
#print axioms Paper1.back_to_the_state_exactly_when
#print axioms Paper1.back_to_the_condition_is_more
