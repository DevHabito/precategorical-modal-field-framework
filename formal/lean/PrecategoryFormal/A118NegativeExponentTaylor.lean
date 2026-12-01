import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Tactic
import PrecategoryFormal.A118CollisionExponentBridge

set_option autoImplicit false
set_option warningAsError true

namespace PrecategoryFormal.A118NegativeExponentTaylor

theorem exp_neg_seven_le : Real.exp (-7) ≤ (1 : ℝ) / 1000 := by
  have h := Real.sum_le_exp_of_nonneg (x := (7 : ℝ)) (by norm_num) 12
  have hs :
      (1000 : ℝ) ≤ ∑ i ∈ Finset.range 12, (7 : ℝ)^i / (Nat.factorial i : ℝ) := by
    norm_num [Finset.sum_range_succ, Nat.factorial]
  rw [Real.exp_neg]
  rw [one_div]
  exact (inv_le_inv₀ (Real.exp_pos (7 : ℝ)) (by norm_num)).2 (le_trans hs h)

private theorem exp_sub_le (u v : ℝ) (huv : u ≤ v) (hv : v ≤ -7) :
    Real.exp v - Real.exp u ≤ (v - u)/1000 := by
  rcases huv.eq_or_lt with heq | hlt
  · simp [heq]
  obtain ⟨c, hc, hs⟩ := exists_hasDerivAt_eq_slope Real.exp Real.exp hlt
    Real.continuous_exp.continuousOn (fun y _ => Real.hasDerivAt_exp y)
  have hdiff : Real.exp c * (v - u) = Real.exp v - Real.exp u :=
    (eq_div_iff (sub_ne_zero.mpr hlt.ne')).1 hs
  have hc' := (Real.exp_le_exp_of_le (hc.2.le.trans hv)).trans exp_neg_seven_le
  rw [← hdiff]
  calc
    Real.exp c * (v - u) ≤ ((1 : ℝ)/1000) * (v - u) :=
      mul_le_mul_of_nonneg_right hc' (sub_nonneg.mpr huv)
    _ = (v - u)/1000 := by ring

theorem exp_sub_abs_le (u v : ℝ) (hu : u ≤ -7) (hv : v ≤ -7) :
    |Real.exp v - Real.exp u| ≤ |v - u|/1000 := by
  rcases le_total u v with huv | hvu
  · rw [abs_of_nonneg (sub_nonneg.mpr (Real.exp_le_exp_of_le huv)),
      abs_of_nonneg (sub_nonneg.mpr huv)]
    exact exp_sub_le u v huv hv
  · rw [abs_of_nonpos (sub_nonpos.mpr (Real.exp_le_exp_of_le hvu)),
      abs_of_nonpos (sub_nonpos.mpr hvu), neg_sub, neg_sub]
    exact exp_sub_le v u hvu hu

theorem exp_linear_remainder (u v : ℝ) (huv : u ≤ v) (hv : v ≤ -7) :
    |Real.exp v - Real.exp u * (1 + (v - u))| ≤ (v - u)^2/2000 := by
  have hlo := Real.add_one_le_exp (v - u)
  have hlo' := mul_le_mul_of_nonneg_left hlo (Real.exp_pos u).le
  have he : Real.exp u * Real.exp (v - u) = Real.exp v := by
    rw [← Real.exp_add]
    congr 1
    ring
  rw [he] at hlo'
  rw [abs_of_nonneg (by linarith : 0 ≤ Real.exp v - Real.exp u * (1 + (v-u)))]
  rcases huv.eq_or_lt with heq | hlt
  · simp [heq]
  let g := fun t : ℝ => Real.exp t - Real.exp u * (1+(t-u)) - (t-u)^2/2000
  let g' := fun t : ℝ => Real.exp t - Real.exp u - (t-u)/1000
  have hd (t : ℝ) : HasDerivAt g (g' t) t := by
    have hid := (hasDerivAt_id t).sub_const u
    have hlin := (hid.const_add 1).const_mul (Real.exp u)
    have hquad := (hid.pow 2).div_const (2000 : ℝ)
    have hvalue : g' t = Real.exp t - Real.exp u * 1 - 2 * (t-u)^1 * 1 / 2000 := by
      dsimp [g']
      ring
    rw [hvalue]
    exact ((Real.hasDerivAt_exp t).sub hlin).sub hquad
  have hcont : ContinuousOn g (Set.Icc u v) := by
    fun_prop
  obtain ⟨c, hc, hs⟩ := exists_hasDerivAt_eq_slope g g' hlt hcont (fun t _ => hd t)
  have hc' : g' c ≤ 0 := by
    dsimp [g']
    linarith [exp_sub_le u c hc.1.le (hc.2.le.trans hv)]
  have hgv : g v - g u ≤ 0 := by
    have heq' := (eq_div_iff (sub_ne_zero.mpr hlt.ne')).1 hs
    rw [← heq']
    exact mul_nonpos_of_nonpos_of_nonneg hc' (sub_nonneg.mpr hlt.le)
  have hgu : g u = 0 := by simp [g]
  rw [hgu, sub_zero] at hgv
  dsimp [g] at hgv
  linarith

/-- Transfer the log-exponent remainder to the collision-power remainder. -/
theorem collision_power_error_of_exponent_error
    (x α A L : ℝ) (hx : 0 ≤ x) (hxmax : x ≤ 1/1000)
    (hα : 8 ≤ α) (hA : 0 ≤ A) (hAmax : A ≤ 3690)
    (hscaled : A ≤ (82 : ℝ)*α)
    (hL : |L + α - A*x| ≤ 238000*x^2) :
    |Real.exp L - Real.exp (-α)*(1 + A*x)| ≤ (140921/20)*x^2 := by
  let T := -α + A*x
  have hAx : A*x ≤ (82/1000)*α := by
    calc
      A*x ≤ (82*α)*x := mul_le_mul_of_nonneg_right hscaled hx
      _ ≤ (82*α)*(1/1000) := mul_le_mul_of_nonneg_left hxmax (by positivity)
      _ = (82/1000)*α := by ring
  have hT : T ≤ -918/125 := by
    dsimp [T]
    linarith
  have hLT : |L - T| ≤ 238000*x^2 := by
    convert hL using 1
    congr 1
    dsimp [T]
    ring
  have hx2 := pow_le_pow_left₀ hx hxmax 2
  have hLneg : L ≤ -7 := by
    have h := (abs_le.mp hLT).2
    linarith
  have hTneg : T ≤ -7 := by linarith
  have huT : -α ≤ T := by
    dsimp [T]
    linarith [mul_nonneg hA hx]
  have hshift : T - (-α) = A*x := by dsimp [T]; ring
  have h1 := exp_sub_abs_le T L hTneg hLneg
  have h2 := exp_linear_remainder (-α) T huT hTneg
  rw [hshift] at h2
  have hA2 := pow_le_pow_left₀ hA hAmax 2
  have hquad : (A*x)^2 ≤ (3690 : ℝ)^2*x^2 := by
    rw [mul_pow]
    exact mul_le_mul_of_nonneg_right hA2 (sq_nonneg x)
  calc
    _ = |(Real.exp L - Real.exp T) +
        (Real.exp T - Real.exp (-α)*(1 + A*x))| := by ring_nf
    _ ≤ |Real.exp L - Real.exp T| +
        |Real.exp T - Real.exp (-α)*(1 + A*x)| := abs_add_le _ _
    _ ≤ (140921/20)*x^2 := by linarith

open PrecategoryFormal.A118CollisionExponentBridge

theorem collision_exponent_error (x α b : ℝ)
    (hx : 0 < x) (hxmax : x ≤ 1/1000) (hα : 0 ≤ α) (hαmax : α ≤ 45)
    (hb : 0 ≤ b) (hbmax : b ≤ 37/2) :
    |(-1/(2*x)+b)*Real.log (1+2*α*x) + α - (α^2+2*b*α)*x| ≤
      238000*x^2 := by
  let z := 2*α*x
  let R := Real.log (1+z) - (z-z^2/2+z^3/3)
  let B := -(4/3)*α^3 - 2*b*α^2
  have hz : 0 ≤ z := by dsimp [z]; positivity
  have hzx : z ≤ 90*x := by
    dsimp [z]
    nlinarith [mul_le_mul_of_nonneg_right hαmax hx.le]
  have hzmax : z ≤ 9/100 := by linarith
  have hden : (0 : ℝ) < 1-z := by linarith
  have hR : |R| ≤ 72200000*x^4 := by
    have henclose : |R| ≤ z^4/(1-z) :=
      collision_log_remainder_enclosure x α hx.le hxmax hα hαmax
    have hz4 := pow_le_pow_left₀ hz hzx 4
    refine henclose.trans ((div_le_iff₀ hden).2 ?_)
    calc
      z^4 ≤ (90*x)^4 := hz4
      _ = 65610000*x^4 := by ring
      _ ≤ (72200000*x^4)*(91/100) := by
        nlinarith only [show 0 ≤ x^4 by positivity]
      _ ≤ (72200000*x^4)*(1-z) :=
        mul_le_mul_of_nonneg_left (by linarith) (by positivity)
  have hxden : 0 < 2*x := by positivity
  have hbx : b*x ≤ (37/2)*(1/1000) :=
    (mul_le_mul_of_nonneg_right hbmax hx.le).trans
      (mul_le_mul_of_nonneg_left hxmax (by norm_num))
  have hbdiv : b ≤ 1/(2*x) := (le_div_iff₀ hxden).2 (by linarith)
  have hfactor : |(-1/(2*x)+b)| ≤ 1/(2*x) := by
    rw [abs_le]
    constructor <;> rw [neg_div] <;> linarith
  have hprod : |(-1/(2*x)+b)*R| ≤ 36100000*x^3 := by
    rw [abs_mul]
    calc
      _ ≤ (1/(2*x))*(72200000*x^4) := mul_le_mul hfactor hR (abs_nonneg _) (by positivity)
      _ = 36100000*x^3 := by field_simp [hx.ne']; ring
  have ha2 := pow_le_pow_left₀ hα hαmax 2
  have ha3 := pow_le_pow_left₀ hα hαmax 3
  have hb2 := mul_le_mul hbmax ha2 (sq_nonneg α) (by norm_num : (0:ℝ) ≤ 37/2)
  have hb3 := mul_le_mul hbmax ha3 (by positivity : 0 ≤ α^3) (by norm_num : (0:ℝ) ≤ 37/2)
  have hB : |B| ≤ 196425 := by
    dsimp [B]
    rw [abs_le]
    constructor <;> nlinarith [mul_nonneg hb (sq_nonneg α), show 0 ≤ α^3 by positivity]
  have hcubic : |(8/3)*b*α^3*x^3| ≤ 4500000*x^3 := by
    rw [abs_of_nonneg (by positivity)]
    have hcoeff : (8/3)*b*α^3 ≤ (4500000 : ℝ) := by nlinarith
    nlinarith [mul_le_mul_of_nonneg_right hcoeff (show 0 ≤ x^3 by positivity)]
  have hEq := exact_collision_exponent_decomposition x α b hx.ne'
  have hEq' : (-1/(2*x)+b)*Real.log (1+2*α*x) + α - (α^2+2*b*α)*x =
      (-1/(2*x)+b)*R + (8/3)*b*α^3*x^3 + B*x^2 := by
    dsimp [R, z, B]
    linarith
  rw [hEq']
  have hx3 : x^3 ≤ x^2/1000 := by nlinarith [mul_le_mul_of_nonneg_right hxmax (sq_nonneg x)]
  calc
    _ ≤ |(-1/(2*x)+b)*R| + |(8/3)*b*α^3*x^3| + |B*x^2| :=
      (abs_add_le _ _).trans (add_le_add_left (abs_add_le _ _) _)
    _ ≤ 36100000*x^3 + 4500000*x^3 + 196425*x^2 := by
      rw [show |B*x^2| = |B| * x^2 by rw [abs_mul, abs_of_nonneg (sq_nonneg x)]]
      exact add_le_add (add_le_add hprod hcubic) (mul_le_mul_of_nonneg_right hB (sq_nonneg x))
    _ ≤ 238000*x^2 := by nlinarith only [hx3, sq_nonneg x]

theorem collision_power_remainder (x α b : ℝ)
    (hx : 0 < x) (hxmax : x ≤ 1/1000) (hα : 8 ≤ α) (hαmax : α ≤ 45)
    (hb : 0 ≤ b) (hbmax : b ≤ 37/2) :
    |Real.exp ((-1/(2*x)+b)*Real.log (1+2*α*x)) -
      Real.exp (-α)*(1 + (α^2+2*b*α)*x)| ≤ (140921/20)*x^2 := by
  have hα0 : 0 ≤ α := by linarith
  have hscaled : α^2+2*b*α ≤ 82*α := by
    nlinarith [mul_le_mul_of_nonneg_right (show α+2*b ≤ 82 by linarith) hα0]
  apply collision_power_error_of_exponent_error x α _ _ hx.le hxmax hα
  · positivity
  · linarith
  · exact hscaled
  · exact collision_exponent_error x α b hx hxmax hα0 hαmax hb hbmax

/-- Two power errors in the source bracket contribute at cubic order after its outer factor. -/
theorem weighted_collision_errors (x c₁ c₂ e₁ e₂ C₁ C₂ : ℝ) (hx : 0 ≤ x)
    (hc₁ : |c₁| ≤ C₁) (hc₂ : |c₂| ≤ C₂)
    (he₁ : |e₁| ≤ (140921/20)*x^2) (he₂ : |e₂| ≤ (140921/20)*x^2) :
    |x*(c₁*e₁ + c₂*e₂)| ≤ (140921/20)*(C₁+C₂)*x^3 := by
  have h₁ := mul_le_mul hc₁ he₁ (abs_nonneg e₁) ((abs_nonneg c₁).trans hc₁)
  have h₂ := mul_le_mul hc₂ he₂ (abs_nonneg e₂) ((abs_nonneg c₂).trans hc₂)
  rw [abs_mul, abs_of_nonneg hx]
  calc
    _ ≤ x*(|c₁*e₁| + |c₂*e₂|) :=
      mul_le_mul_of_nonneg_left (abs_add_le _ _) hx
    _ ≤ x*(C₁*((140921/20)*x^2) + C₂*((140921/20)*x^2)) := by
      rw [abs_mul, abs_mul]
      exact mul_le_mul_of_nonneg_left (add_le_add h₁ h₂) hx
    _ = (140921/20)*(C₁+C₂)*x^3 := by ring

end PrecategoryFormal.A118NegativeExponentTaylor
