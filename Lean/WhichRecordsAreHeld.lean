/-
Paper 1, which records are held in a condition ("Which records are held" in the supplement).

A possible record is given by a reader, which is a function of the condition. It shows one of the values or nothing. A record that is held is a reader together with the value that it shows.
-/
import Mathlib.Data.Set.Basic
import Mathlib.Data.Fintype.Basic

set_option autoImplicit false

namespace Paper1

variable {X I V W : Type*}

/-- the records held in the condition `x`: the readers that show a value, each with its value -/
def held (ρ : I → X → Option V) (x : X) : Set (I × V) := {r | ρ r.1 x = some r.2}

/-- a reader shows one value at most -/
theorem one_value_each {ρ : I → X → Option V} {x : X} {i : I} {v w : V} (h : (i, v) ∈ held ρ x) (k : (i, w) ∈ held ρ x) : v = w := Option.some.inj (h.symm.trans k)

/-- the records of `x` are held in `y` exactly when every reader that shows a value at `x` shows the same value at `y` -/
theorem kept_exactly_when {ρ : I → X → Option V} {x y : X} : held ρ x ⊆ held ρ y ↔ ∀ i v, ρ i x = some v → ρ i y = some v :=
  ⟨fun h i v e => h (show (i, v) ∈ held ρ x from e), fun h r e => h r.1 r.2 e⟩

/-- if every reader is among the tests, conditions that no test distinguishes hold the same records -/
theorem the_tests_decide {ρ : I → X → Option V} {T : Set (X → Option V)} (r : ∀ i, ρ i ∈ T) {x y : X} (same : ∀ t ∈ T, t x = t y) : held ρ x = held ρ y := by
  ext ⟨i, v⟩; exact Eq.congr_left (same _ (r i))

/-- **What an observer can decide.** Which records are held can be computed from the results of the tests exactly when conditions that no test distinguishes hold the same records -/
theorem can_be_decided {ρ : I → X → Option V} {T : Set (X → W)} : (∃ g : (T → W) → Set (I × V), ∀ x, held ρ x = g fun t => t.1 x) ↔ ∀ x y, (∀ t ∈ T, t x = t y) → held ρ x = held ρ y := by
  classical
  constructor
  · rintro ⟨g, hg⟩ x y same
    rw [hg, hg]; congr 1; funext t; exact same _ t.2
  · intro h
    refine ⟨fun r => if e : ∃ x, (fun t : T => t.1 x) = r then held ρ e.choose else ∅, fun x => ?_⟩
    have e : ∃ y, (fun t : T => t.1 y) = fun t : T => t.1 x := ⟨x, rfl⟩
    simp only [dif_pos e]
    exact h _ _ fun t ht => (congrFun e.choose_spec ⟨t, ht⟩).symm

/-- **A change of the encoding.** If the readers are changed together with the carrier, the same records are held -/
theorem the_readers_go_along {ρ ρ' : I → X → Option V} (g : X → X) (along : ∀ i x, ρ' i (g x) = ρ i x) (x : X) : held ρ' (g x) = held ρ x := by
  ext ⟨i, v⟩; exact Eq.congr_left (along i x)

/-- two places, each of which is blank or shows a bit -/
abbrev TwoPlaces := Option Bool × Option Bool

/-- a reader for each place -/
def placeReader : Bool → TwoPlaces → Option Bool := fun i x => if i then x.2 else x.1
/-- one reader for the two places, which shows the bit of the first place that isn't blank -/
def eitherReader : Unit → TwoPlaces → Option Bool := fun _ x => x.1.orElse fun _ => x.2

/-- **Example.** The bit at the first place is moved to the second. For the readers of the places one record is released and another is made. For the reader of both the record is kept -/
theorem moved_or_kept (b : Bool) : let x : TwoPlaces := (some b, none); let y : TwoPlaces := (none, some b)
    held placeReader x = {(false, b)} ∧ held placeReader y = {(true, b)} ∧ held eitherReader x = {((), b)} ∧ held eitherReader y = {((), b)} := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> ext ⟨i, v⟩ <;> cases b <;> cases v <;> (try cases i) <;> simp [held, placeReader, eitherReader]

end Paper1

#print axioms Paper1.one_value_each
#print axioms Paper1.kept_exactly_when
#print axioms Paper1.the_tests_decide
#print axioms Paper1.can_be_decided
#print axioms Paper1.the_readers_go_along
#print axioms Paper1.moved_or_kept
