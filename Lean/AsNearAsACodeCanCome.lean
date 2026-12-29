/-
Paper 1, how near the best way of holding records in a film the bound comes (the section on magnetic grains in the supplement).

`AFloorForEveryWay` bounds what a reader can recover by the most probable writing alone. Here a moment of any order `a > 1` is taken in its place, as Arimoto did for a noisy channel. For a grain with two directions the moment of
order `a` is bounded by `a` times what the grain carries in Shannon's sense. The best choice of `a` gives a bound for every number of records and every film of independent grains. Its leading term cannot be improved.
-/
import AFieldDoesNotHelp
import Mathlib.Analysis.MeanInequalities
import Mathlib.Analysis.MeanInequalitiesPow
import Mathlib.Analysis.SpecialFunctions.BinaryEntropy

set_option autoImplicit false

namespace Paper1
open Finset

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- **A moment bounds what any reader can recover.** Here `a` is any number greater than 1 -/
theorem one_moment {N : ℕ} (w : Way N ι) (p : ι → ℝ) (p0 : ∀ i, 0 ≤ p i) (p1 : ∀ i, p i ≤ 1 / 2) {a : ℝ} (ha : 1 < a) :
    (w.right p * 2 ^ N) ^ a ≤ ((2 : ℝ) ^ Fintype.card ι) ^ (a - 1) * (2 ^ N * ∏ i, (p i ^ a + (1 - p i) ^ a)) := by
  have f0 : ∀ x y, 0 ≤ found p x y := fun x y => prod_nonneg fun i _ => by split_ifs <;> linarith [p0 i, p1 i]
  set g : (ι → Bool) → ℝ := fun y => ∑ x, w.write (w.read y) x * found p x y with hg
  have g0 : ∀ y, 0 ≤ g y := fun y => sum_nonneg fun x _ => mul_nonneg (w.nonneg _ x) (f0 x y)
  have r : w.right p * 2 ^ N = ∑ y, g y := by
    unfold Way.right
    rw [div_mul_cancel₀ _ (by positivity)]
    calc _ = ∑ m, ∑ y, ∑ x, (if w.read y = m then w.write m x * found p x y else 0) := sum_congr rfl fun m _ => sum_comm
      _ = ∑ y, ∑ m, ∑ x, (if w.read y = m then w.write m x * found p x y else 0) := sum_comm
      _ = _ := sum_congr rfl fun y _ => by
        rw [sum_eq_single (w.read y)]
        · simp [hg]
        · intro m _ h; simp [Ne.symm h]
        · simp
  have all : ∀ x, ∑ y, found p x y ^ a = ∏ i, (p i ^ a + (1 - p i) ^ a) := fun x => by
    have e : ∀ y, found p x y ^ a = ∏ i, (if x i = y i then 1 - p i else p i) ^ a := fun y => by
      unfold found; rw [← Real.finsetProd_rpow _ _ fun i _ => by split_ifs <;> linarith [p0 i, p1 i]]
    simp only [e]
    rw [← Fintype.prod_sum fun i b => (if x i = b then 1 - p i else p i) ^ a]
    exact prod_congr rfl fun i _ => by rw [Fintype.sum_bool]; cases x i <;> simp [add_comm]
  rw [r]
  calc (∑ y, g y) ^ a ≤ ((univ : Finset (ι → Bool)).card : ℝ) ^ (a - 1) * ∑ y, g y ^ a := Real.rpow_sum_le_const_mul_sum_rpow_of_nonneg _ ha.le fun y _ => g0 y
    _ ≤ ((2 : ℝ) ^ Fintype.card ι) ^ (a - 1) * (2 ^ N * ∏ i, (p i ^ a + (1 - p i) ^ a)) := by
      have c : ((univ : Finset (ι → Bool)).card : ℝ) = 2 ^ Fintype.card ι := by rw [card_univ, Fintype.card_fun, Fintype.card_bool]; push_cast; rfl
      rw [c]
      refine mul_le_mul_of_nonneg_left ?_ (by positivity)
      calc ∑ y, g y ^ a ≤ ∑ y, ∑ x, w.write (w.read y) x * found p x y ^ a := sum_le_sum fun y _ =>
            Real.rpow_arith_mean_le_arith_mean_rpow _ _ _ (fun x _ => w.nonneg _ x) (w.total _) (fun x _ => f0 x y) ha.le
        _ ≤ ∑ y, ∑ m, ∑ x, w.write m x * found p x y ^ a := sum_le_sum fun y _ =>
            single_le_sum (f := fun m => ∑ x, w.write m x * found p x y ^ a) (fun m _ => sum_nonneg fun x _ => mul_nonneg (w.nonneg m x) (Real.rpow_nonneg (f0 x y) a)) (mem_univ (w.read y))
        _ = ∑ m : Fin N → Bool, ∑ x, w.write m x * ∑ y, found p x y ^ a := by
            rw [sum_comm]
            refine sum_congr rfl fun m _ => ?_
            rw [sum_comm]
            exact sum_congr rfl fun x _ => by rw [mul_sum]
        _ = _ := by
            simp only [all, ← sum_mul, w.total, one_mul]
            rw [sum_const, card_univ, Fintype.card_fun, Fintype.card_bool, Fintype.card_fin, nsmul_eq_mul]; push_cast; ring

/-- the hyperbolic tangent lies below its tangent lines on the right -/
theorem below_the_tangent {w d : ℝ} (hw : 0 ≤ w) (hd : 0 ≤ d) : Real.sinh d * Real.cosh w ≤ d * Real.cosh (w + d) := by
  have t : Real.sinh d ≤ d * Real.cosh d := by
    have mono : MonotoneOn (fun z : ℝ => z * Real.cosh z - Real.sinh z) (Set.Ici 0) := by
      refine monotoneOn_of_deriv_nonneg (convex_Ici 0) (by fun_prop) (by fun_prop) fun z hz => ?_
      rw [interior_Ici, Set.mem_Ioi] at hz
      have : HasDerivAt (fun z : ℝ => z * Real.cosh z - Real.sinh z) (1 * Real.cosh z + z * Real.sinh z - Real.cosh z) z :=
        ((hasDerivAt_id z).mul (Real.hasDerivAt_cosh z)).sub (Real.hasDerivAt_sinh z)
      rw [this.deriv]
      have := mul_nonneg hz.le (Real.sinh_nonneg_iff.2 hz.le)
      linarith
    have := mono (Set.mem_Ici.2 le_rfl) (Set.mem_Ici.2 hd) hd
    simp at this; linarith
  rw [Real.cosh_add]
  have a := mul_le_mul_of_nonneg_right t (Real.cosh_pos w).le
  have b : 0 ≤ d * (Real.sinh w * Real.sinh d) := mul_nonneg hd (mul_nonneg (Real.sinh_nonneg_iff.2 hw) (Real.sinh_nonneg_iff.2 hd))
  linarith

/-- the inequality behind `a_moment_of_a_grain`, for the hyperbolic functions -/
theorem in_hyperbolic_terms {w a : ℝ} (hw : 0 ≤ w) (ha : 1 ≤ a) :
    Real.log (Real.cosh (a * w)) ≤ a * (a - 1) * (w * (Real.sinh w / Real.cosh w)) + a * (2 - a) * Real.log (Real.cosh w) := by
  have der : ∀ z : ℝ, HasDerivAt (fun z : ℝ => a * (a - 1) * (z * (Real.sinh z / Real.cosh z)) + a * (2 - a) * Real.log (Real.cosh z) - Real.log (Real.cosh (a * z)))
      (a * (a - 1) * (1 * (Real.sinh z / Real.cosh z) + z * ((Real.cosh z * Real.cosh z - Real.sinh z * Real.sinh z) / Real.cosh z ^ 2)) + a * (2 - a) * (Real.sinh z / Real.cosh z)
        - Real.sinh (a * z) * (a * 1) / Real.cosh (a * z)) z := fun z => by
    have c := (Real.cosh_pos z).ne'
    have h1 := (hasDerivAt_id z).mul ((Real.hasDerivAt_sinh z).div (Real.hasDerivAt_cosh z) c)
    have h2 := (Real.hasDerivAt_cosh z).log c
    have h3 := ((Real.hasDerivAt_cosh (a * z)).comp z ((hasDerivAt_id z).const_mul a)).log (Real.cosh_pos (a * z)).ne'
    exact ((h1.const_mul (a * (a - 1))).add (h2.const_mul (a * (2 - a)))).sub h3
  have mono : MonotoneOn (fun z : ℝ => a * (a - 1) * (z * (Real.sinh z / Real.cosh z)) + a * (2 - a) * Real.log (Real.cosh z) - Real.log (Real.cosh (a * z))) (Set.Ici 0) := by
    refine monotoneOn_of_deriv_nonneg (convex_Ici 0) (fun z _ => (der z).continuousAt.continuousWithinAt) (fun z _ => (der z).differentiableAt.differentiableWithinAt) fun z hz => ?_
    rw [interior_Ici, Set.mem_Ioi] at hz
    rw [(der z).deriv]
    have c := Real.cosh_pos z
    have k := Real.cosh_pos (a * z)
    have d0 : 0 ≤ (a - 1) * z := mul_nonneg (by linarith) hz.le
    have t := below_the_tangent hz.le d0
    have e : z + (a - 1) * z = a * z := by ring
    rw [e] at t
    have s : Real.sinh (a * z) * Real.cosh z - Real.cosh (a * z) * Real.sinh z = Real.sinh ((a - 1) * z) := by
      rw [← Real.sinh_sub]; ring_nf
    have sq : Real.cosh z * Real.cosh z - Real.sinh z * Real.sinh z = 1 := by have := Real.cosh_sq z; nlinarith
    have main : Real.sinh (a * z) / Real.cosh (a * z) ≤ Real.sinh z / Real.cosh z + (a - 1) * z / Real.cosh z ^ 2 := by
      have q : Real.sinh z / Real.cosh z + (a - 1) * z / Real.cosh z ^ 2 - Real.sinh (a * z) / Real.cosh (a * z)
          = ((a - 1) * z * Real.cosh (a * z) - Real.sinh ((a - 1) * z) * Real.cosh z) / (Real.cosh z ^ 2 * Real.cosh (a * z)) := by
        rw [← s]; field_simp; ring
      have : 0 ≤ Real.sinh z / Real.cosh z + (a - 1) * z / Real.cosh z ^ 2 - Real.sinh (a * z) / Real.cosh (a * z) := by
        rw [q]; exact div_nonneg (by linarith) (by positivity)
      linarith
    have a0 : 0 ≤ a := by linarith
    have := mul_le_mul_of_nonneg_left main a0
    rw [sq]
    have r1 : a * (a - 1) * (1 * (Real.sinh z / Real.cosh z) + z * (1 / Real.cosh z ^ 2)) + a * (2 - a) * (Real.sinh z / Real.cosh z) - Real.sinh (a * z) * (a * 1) / Real.cosh (a * z)
        = a * (Real.sinh z / Real.cosh z + (a - 1) * z / Real.cosh z ^ 2) - a * (Real.sinh (a * z) / Real.cosh (a * z)) := by ring
    rw [r1]; linarith
  have := mono (Set.mem_Ici.2 le_rfl) (Set.mem_Ici.2 hw) hw
  simp at this; linarith

/-- what a grain carries in Shannon's sense, in units of `log 2`: the capacity of a symmetric channel that inverts a bit with the probability `p` -/
noncomputable def carries (p : ℝ) : ℝ := Real.log 2 - Real.binEntropy p

/-- **A moment of a grain** of order `a` is at most `a` times what the grain carries -/
theorem a_moment_of_a_grain {p a : ℝ} (p0 : 0 ≤ p) (p1 : p ≤ 1 / 2) (ha : 1 < a) : (a - 1) * Real.log 2 + Real.log (p ^ a + (1 - p) ^ a) ≤ a * (a - 1) * carries p := by
  have l2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  rcases p0.eq_or_lt with h | h
  · subst h
    rw [Real.zero_rpow (by linarith), sub_zero, Real.one_rpow, zero_add, Real.log_one, add_zero, carries, Real.binEntropy_zero, sub_zero]
    nlinarith [mul_pos (sub_pos.2 ha) l2]
  · -- the grain in terms of `w`
    set w := Real.log ((1 - p) / p) / 2 with hw
    have w0 : 0 ≤ w := div_nonneg (Real.log_nonneg ((one_le_div h).2 (by linarith))) (by norm_num)
    have c := Real.cosh_pos w
    have e2 : Real.exp w * Real.exp w = (1 - p) / p := by rw [← Real.exp_add, hw, add_halves, Real.exp_log (div_pos (by linarith) h)]
    have em : Real.exp w * Real.exp (-w) = 1 := by rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
    have ep := Real.exp_pos w
    have en := Real.exp_pos (-w)
    have c2 : 2 * Real.cosh w = Real.exp w + Real.exp (-w) := by rw [Real.cosh_eq]; ring
    have pe : p = Real.exp (-w) / (2 * Real.cosh w) := by
      rw [c2, eq_div_iff (by positivity)]
      have : p * (Real.exp w * Real.exp w) = 1 - p := by rw [e2]; field_simp
      have k : p * (Real.exp w * (Real.exp w + Real.exp (-w))) = Real.exp w * Real.exp (-w) := by rw [mul_add, em, mul_add, this]; ring
      have : Real.exp w * (p * (Real.exp w + Real.exp (-w))) = Real.exp w * Real.exp (-w) := by rw [← k]; ring
      exact mul_left_cancel₀ ep.ne' this
    have qe : 1 - p = Real.exp w / (2 * Real.cosh w) := by
      have : p + Real.exp w / (2 * Real.cosh w) = 1 := by rw [pe, ← add_div, c2, add_comm, div_self (by positivity)]
      linarith
    have q0 : 0 < 1 - p := by linarith
    have lp : Real.log p = -w - (Real.log 2 + Real.log (Real.cosh w)) := by
      conv_lhs => rw [pe]
      rw [Real.log_div en.ne' (by positivity), Real.log_exp, Real.log_mul (by norm_num) c.ne']
    have lq : Real.log (1 - p) = w - (Real.log 2 + Real.log (Real.cosh w)) := by
      rw [qe, Real.log_div ep.ne' (by positivity), Real.log_exp, Real.log_mul (by norm_num) c.ne']
    have th : 1 - 2 * p = Real.sinh w / Real.cosh w := by
      have : 1 - 2 * p = (1 - p) - p := by ring
      rw [this, qe]; conv_lhs => rw [pe]
      rw [Real.sinh_eq]; field_simp
    have ca : carries p = w * (Real.sinh w / Real.cosh w) - Real.log (Real.cosh w) := by
      rw [carries, Real.binEntropy_eq_negMulLog_add_negMulLog_one_sub, Real.negMulLog, Real.negMulLog, lp, lq, ← th]; ring
    have mo : Real.log (p ^ a + (1 - p) ^ a) = Real.log 2 + Real.log (Real.cosh (a * w)) - a * (Real.log 2 + Real.log (Real.cosh w)) := by
      have s : p ^ a + (1 - p) ^ a = 2 * Real.cosh (a * w) / Real.exp (a * (Real.log 2 + Real.log (Real.cosh w))) := by
        rw [Real.rpow_def_of_pos h, Real.rpow_def_of_pos q0, lp, lq, eq_div_iff (Real.exp_pos _).ne', add_mul, ← Real.exp_add, ← Real.exp_add]
        have x1 : (-w - (Real.log 2 + Real.log (Real.cosh w))) * a + a * (Real.log 2 + Real.log (Real.cosh w)) = -(a * w) := by ring
        have x2 : (w - (Real.log 2 + Real.log (Real.cosh w))) * a + a * (Real.log 2 + Real.log (Real.cosh w)) = a * w := by ring
        rw [x1, x2, Real.cosh_eq]; ring
      rw [s, Real.log_div (by have := Real.cosh_pos (a * w); positivity) (Real.exp_pos _).ne', Real.log_exp, Real.log_mul (by norm_num) (Real.cosh_pos _).ne']
    rw [mo, ca]
    have := in_hyperbolic_terms w0 ha.le
    linarith

/-- **The bound with a free number.** All `N` records can be read correctly with a probability of at least `1 - η` only if the grains carry enough together, for every `t > 0` -/
theorem for_every_order {N : ℕ} (w : Way N ι) (p : ι → ℝ) (p0 : ∀ i, 0 ≤ p i) (p1 : ∀ i, p i ≤ 1 / 2) {η : ℝ} (hη : η < 1) (right : 1 - η ≤ w.right p) {t : ℝ} (ht : 0 < t) :
    N * Real.log 2 ≤ (1 + t) * ∑ i, carries (p i) + (1 + 1 / t) * Real.log (1 / (1 - η)) := by
  have q : 0 < 1 - η := by linarith
  have ha : (1 : ℝ) < 1 + t := by linarith
  have s0 : ∀ i, 0 < p i ^ (1 + t) + (1 - p i) ^ (1 + t) := fun i => add_pos_of_nonneg_of_pos (Real.rpow_nonneg (p0 i) _) (Real.rpow_pos_of_pos (by linarith [p1 i]) _)
  have h := (Real.rpow_le_rpow (by positivity) (mul_le_mul_of_nonneg_right right (by positivity)) (by linarith)).trans (one_moment w p p0 p1 ha)
  have l := Real.log_le_log (by positivity) h
  rw [Real.log_rpow (by positivity), Real.log_mul q.ne' (by positivity), Real.log_pow, Real.log_mul (by positivity) (mul_pos (by positivity) (prod_pos fun i _ => s0 i)).ne',
    Real.log_rpow (by positivity), Real.log_pow, Real.log_mul (by positivity) (prod_pos fun i _ => s0 i).ne', Real.log_pow, Real.log_prod fun i _ => (s0 i).ne'] at l
  have m : ∑ i, ((1 + t - 1) * Real.log 2 + Real.log (p i ^ (1 + t) + (1 - p i) ^ (1 + t))) ≤ ∑ i, (1 + t) * (1 + t - 1) * carries (p i) := sum_le_sum fun i _ => a_moment_of_a_grain (p0 i) (p1 i) ha
  rw [sum_add_distrib, sum_const, card_univ, nsmul_eq_mul, ← mul_sum] at m
  rw [one_div (1 - η), Real.log_inv]
  have k : t * (N * Real.log 2) ≤ t * ((1 + t) * ∑ i, carries (p i) + (1 + 1 / t) * -Real.log (1 - η)) := by
    have : t * ((1 + t) * ∑ i, carries (p i) + (1 + 1 / t) * -Real.log (1 - η)) = (1 + t) * t * ∑ i, carries (p i) - (1 + t) * Real.log (1 - η) := by field_simp; ring
    rw [this]; nlinarith
  exact le_of_mul_le_mul_left k ht

/-- the best choice of the free number -/
theorem the_best_order {S I l : ℝ} (hI : 0 ≤ I) (hl : 0 ≤ l) (h : ∀ t : ℝ, 0 < t → S ≤ (1 + t) * I + (1 + 1 / t) * l) : √S ≤ √I + √l := by
  refine le_of_forall_pos_le_add fun d hd => ?_
  set e := (d / 2) ^ 2 with he
  have e0 : 0 < e := by positivity
  have i0 : 0 < √(I + e) := Real.sqrt_pos.2 (by linarith)
  have j0 : 0 < √(l + e) := Real.sqrt_pos.2 (by linarith)
  have i2 := Real.sq_sqrt (by linarith : 0 ≤ I + e)
  have j2 := Real.sq_sqrt (by linarith : 0 ≤ l + e)
  have k := h (√(l + e) / √(I + e)) (div_pos j0 i0)
  have t0 : 0 < √(l + e) / √(I + e) := div_pos j0 i0
  have b : S ≤ (√(I + e) + √(l + e)) ^ 2 := by
    have : (1 + √(l + e) / √(I + e)) * (I + e) + (1 + 1 / (√(l + e) / √(I + e))) * (l + e) = (√(I + e) + √(l + e)) ^ 2 := by
      have x : ∀ u v : ℝ, 0 < u → 0 < v → (1 + v / u) * u ^ 2 + (1 + 1 / (v / u)) * v ^ 2 = (u + v) ^ 2 := fun u v hu hv => by field_simp; ring
      have := x _ _ i0 j0
      rwa [i2, j2] at this
    rw [← this]
    refine k.trans (add_le_add ?_ ?_)
    · exact mul_le_mul_of_nonneg_left (by linarith) (by linarith)
    · exact mul_le_mul_of_nonneg_left (by linarith) (by positivity)
  have root : ∀ u v : ℝ, 0 ≤ u → 0 ≤ v → √(u + v) ≤ √u + √v := fun u v hu hv => by
    rw [← Real.sqrt_sq (by positivity : 0 ≤ √u + √v)]
    refine Real.sqrt_le_sqrt ?_
    have := mul_nonneg (Real.sqrt_nonneg u) (Real.sqrt_nonneg v)
    nlinarith [Real.sq_sqrt hu, Real.sq_sqrt hv]
  have se : √e = d / 2 := by rw [he]; exact Real.sqrt_sq (by linarith)
  calc √S ≤ √(I + e) + √(l + e) := by rw [← Real.sqrt_sq (by positivity : 0 ≤ √(I + e) + √(l + e))]; exact Real.sqrt_le_sqrt b
    _ ≤ (√I + √e) + (√l + √e) := add_le_add (root I e hI e0.le) (root l e hl e0.le)
    _ = √I + √l + d := by rw [se]; ring

/-- **What independent grains can hold.** If all `N` records are read correctly with a probability of at least `1 - η`, then `√(N log 2) ≤ √I + √(log (1 / (1 - η)))`, where `I` is what the grains carry together -/
theorem as_near_as_a_code_can_come {N : ℕ} (w : Way N ι) (p : ι → ℝ) (p0 : ∀ i, 0 ≤ p i) (p1 : ∀ i, p i ≤ 1 / 2) {η : ℝ} (e0 : 0 ≤ η) (hη : η < 1) (right : 1 - η ≤ w.right p) :
    √(N * Real.log 2) ≤ √(∑ i, carries (p i)) + √(Real.log (1 / (1 - η))) := by
  refine the_best_order (sum_nonneg fun i _ => ?_) (Real.log_nonneg ((one_le_div (by linarith)).2 (by linarith))) fun t ht => for_every_order w p p0 p1 hη right ht
  exact sub_nonneg.2 Real.binEntropy_le_log_two

end Paper1

#print axioms Paper1.one_moment
#print axioms Paper1.a_moment_of_a_grain
#print axioms Paper1.for_every_order
#print axioms Paper1.as_near_as_a_code_can_come
