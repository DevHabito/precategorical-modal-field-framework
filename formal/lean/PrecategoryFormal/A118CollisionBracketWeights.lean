import PrecategoryFormal.A115CollisionCoreFactor
import PrecategoryFormal.A118NegativeExponentTaylor

set_option autoImplicit false
set_option warningAsError true

namespace PrecategoryFormal.A118CollisionBracketWeights

open PrecategoryFormal.A115CollisionCoreFactor
open PrecategoryFormal.A118NegativeExponentTaylor

noncomputable def hWeight (x s α aSource z : ℝ) : ℝ :=
  α*s*(1-s)*z + (1-s*(1+2*α*x))*aSource

noncomputable def kWeight (x s α β δ aTarget b : ℝ) : ℝ :=
  let τ := s*(1+2*α*x)
  (aTarget*(β/τ+2*δ))/τ *
    (s*α*(s-1)+s*s-s + x*(2*s*α*(b*(s-1)+1)))

theorem bracket_difference (x s α β δ aTarget aSource z b fh fk jh jk : ℝ) :
    collisionBracket x s α β δ aTarget aSource z b fh fk -
      collisionBracket x s α β δ aTarget aSource z b jh jk =
    hWeight x s α aSource z * (fh-jh) +
      kWeight x s α β δ aTarget b * (fk-jk) := by
  dsimp [collisionBracket, hWeight, kWeight, div_eq_mul_inv]
  ring

private theorem scale_bounds (x s α : ℝ) (hx : 0 ≤ x) (hxmax : x ≤ 1/1000)
    (hs : 129/1000 ≤ s) (hsmax : s ≤ 133/1000)
    (hα : 0 ≤ α) (hαmax : α ≤ 45) :
    (1:ℝ)/8 ≤ s*(1+2*α*x) ∧ s*(1+2*α*x) ≤ 1 := by
  have hs0 : 0 ≤ s := by linarith
  have hαx := (mul_le_mul_of_nonneg_right hαmax hx).trans
    (mul_le_mul_of_nonneg_left hxmax (by norm_num : (0:ℝ) ≤ 45))
  constructor
  · nlinarith [mul_nonneg hs0 (mul_nonneg hα hx)]
  · have ht : 1+2*α*x ≤ (109:ℝ)/100 := by linarith
    have hp := mul_le_mul hsmax ht (by positivity : 0 ≤ 1+2*α*x)
      (by norm_num : (0:ℝ) ≤ 133/1000)
    linarith

theorem hWeight_bound (x s α aSource z H : ℝ)
    (hx : 0 ≤ x) (hxmax : x ≤ 1/1000)
    (hs : 129/1000 ≤ s) (hsmax : s ≤ 133/1000)
    (hα : 0 ≤ α) (hαmax : α ≤ 45)
    (ha : 0 ≤ aSource) (hamax : aSource ≤ 1)
    (hz : 0 ≤ z) (hzmax : z ≤ H) (hH : 1 ≤ H) :
    |hWeight x s α aSource z| ≤ 7*H := by
  have hτ := scale_bounds x s α hx hxmax hs hsmax hα hαmax
  have hs0 : 0 ≤ s := by linarith
  have hOne : 0 ≤ 1-s := by linarith
  have hαs : α*s ≤ 6 := by
    linarith [mul_le_mul hαmax hsmax hs0 (by norm_num : (0:ℝ) ≤ 45)]
  have hp : α*s*(1-s) ≤ 6 := by
    linarith [mul_le_mul hαs (show 1-s ≤ (1:ℝ) by linarith) hOne (by norm_num : (0:ℝ) ≤ 6)]
  have ht : 0 ≤ 1-s*(1+2*α*x) := by linarith [hτ.2]
  have hrest : (1-s*(1+2*α*x))*aSource ≤ 1 := by
    simpa using mul_le_mul (show 1-s*(1+2*α*x) ≤ 1 by linarith [hτ.1]) hamax ha
      (zero_le_one : (0:ℝ) ≤ 1)
  unfold hWeight
  rw [abs_of_nonneg (add_nonneg (mul_nonneg (mul_nonneg (mul_nonneg hα hs0) hOne) hz)
    (mul_nonneg ht ha))]
  linarith [mul_le_mul hp hzmax hz (by norm_num : (0:ℝ) ≤ 6)]

theorem kWeight_bound (x s α aTarget b : ℝ)
    (hx : 0 ≤ x) (hxmax : x ≤ 1/1000)
    (hs : 129/1000 ≤ s) (hsmax : s ≤ 133/1000)
    (hα : 0 ≤ α) (hαmax : α ≤ 45)
    (ha : 0 ≤ aTarget) (hamax : aTarget ≤ 1)
    (hb : 0 ≤ b) (hbmax : b ≤ 37/2) :
    |kWeight x s α (1/8) (1/1875) aTarget b| ≤ 51 := by
  let τ := s*(1+2*α*x)
  have hs0 : 0 ≤ s := by linarith
  have hτ : (1:ℝ)/8 ≤ τ ∧ τ ≤ 1 := scale_bounds x s α hx hxmax hs hsmax hα hαmax
  have hτlo : (129:ℝ)/1000 ≤ τ := by
    dsimp [τ]
    nlinarith [mul_nonneg hs0 (mul_nonneg hα hx)]
  have hτpos : 0 < τ := by linarith [hτ.1]
  have hratio : (1/8:ℝ)/τ ≤ 125/129 := by
    apply (div_le_iff₀ hτpos).2
    linarith
  have hCentral : 0 ≤ (1/8:ℝ)/τ+2*(1/1875) := by positivity
  have hU : aTarget*((1/8)/τ+2*(1/1875)) ≤ 1 := by
    have hC : (1/8:ℝ)/τ+2*(1/1875) ≤ 1 := by linarith
    simpa using mul_le_mul hamax hC hCentral (zero_le_one : (0:ℝ) ≤ 1)
  have hU0 := mul_nonneg ha hCentral
  have hpref : aTarget*((1/8)/τ+2*(1/1875))/τ ≤ 8 := by
    apply (div_le_iff₀ hτpos).2
    linarith [hτ.1]
  have hsabs : |s-1| ≤ 1 := by
    rw [abs_le]
    constructor <;> linarith
  have hg0 : |s*α*(s-1)+s*s-s| ≤ (6118:ℝ)/1000 := by
    rw [show s*α*(s-1)+s*s-s = (s*(α+1))*(s-1) by ring, abs_mul,
      abs_of_nonneg (show 0 ≤ s*(α+1) by positivity)]
    have h := mul_le_mul hsmax (show α+1 ≤ 46 by linarith)
      (show 0 ≤ α+1 by positivity) (by norm_num : (0:ℝ) ≤ 133/1000)
    have h' : s*(α+1) ≤ (6118:ℝ)/1000 := by linarith
    simpa using mul_le_mul h' hsabs (abs_nonneg _) (by norm_num : (0:ℝ) ≤ 6118/1000)
  have hbabs : |b*(s-1)+1| ≤ (39:ℝ)/2 := by
    calc
      _ ≤ |b*(s-1)| + |(1:ℝ)| := abs_add_le _ _
      _ ≤ (39:ℝ)/2 := by
        rw [abs_mul, abs_of_nonneg hb, abs_one]
        have h := mul_le_mul hbmax hsabs (abs_nonneg _) (by norm_num : (0:ℝ) ≤ 37/2)
        linarith
  have hcoef : x*(2*s*α) ≤ (1197:ℝ)/100000 := by
    have h : 2*s*α ≤ (1197:ℝ)/100 := by
      linarith [mul_le_mul hsmax hαmax hα (by norm_num : (0:ℝ) ≤ 133/1000)]
    have h' := mul_le_mul hxmax h (show 0 ≤ 2*s*α by positivity)
      (by norm_num : (0:ℝ) ≤ 1/1000)
    linarith
  have hg1 : |x*(2*s*α*(b*(s-1)+1))| ≤ (234:ℝ)/1000 := by
    rw [← mul_assoc, abs_mul, abs_of_nonneg (show 0 ≤ x*(2*s*α) by positivity)]
    have h := mul_le_mul hcoef hbabs (abs_nonneg _) (by norm_num : (0:ℝ) ≤ 1197/100000)
    linarith
  change |(aTarget*((1/8)/τ+2*(1/1875))/τ) *
    ((s*α*(s-1)+s*s-s) + x*(2*s*α*(b*(s-1)+1)))| ≤ 51
  rw [abs_mul, abs_of_nonneg (div_nonneg hU0 hτpos.le)]
  have hg := (abs_add_le (s*α*(s-1)+s*s-s) (x*(2*s*α*(b*(s-1)+1)))).trans
    (add_le_add hg0 hg1)
  have h := mul_le_mul hpref hg (abs_nonneg _) (by norm_num : (0:ℝ) ≤ 8)
  linarith

private theorem contact_scale_bound (s : ℝ) (r : ℕ)
    (hs : 129/1000 ≤ s) (hsmax : s ≤ 133/1000) (hr : r ≤ 19) :
    0 ≤ (1/s)^(r-1) ∧ (1/s)^(r-1) ≤ (8:ℝ)^18 := by
  have hspos : 0 < s := by linarith
  have hLow : 1 ≤ 1/s := (le_div_iff₀ hspos).2 (by linarith)
  have hHigh : 1/s ≤ 8 := (div_le_iff₀ hspos).2 (by linarith)
  constructor
  · positivity
  · exact (pow_le_pow_right₀ hLow (show r-1 ≤ 18 by omega)).trans
      (pow_le_pow_left₀ (by positivity) hHigh 18)

/-- Uniform contribution of replacing both collision powers by their first-order jets. -/
theorem bracket_power_replacement (x s α aTarget aSource σ : ℝ) (r : ℕ)
    (hx : 0 < x) (hxmax : x ≤ 1/1000)
    (hs : 129/1000 ≤ s) (hsmax : s ≤ 133/1000)
    (hα : 8 ≤ α) (hαmax : α ≤ 45)
    (haT : 0 ≤ aTarget) (haTmax : aTarget ≤ 1)
    (haS : 0 ≤ aSource) (haSmax : aSource ≤ 1)
    (hσ : 0 ≤ σ) (hσmax : σ ≤ 1/2)
    (hrmin : 4 ≤ r) (hrmax : r ≤ 19) :
    let z := (1/s)^(r-1)
    let b := σ+(r:ℝ)-1
    let power := fun t : ℝ => Real.exp ((-1/(2*x)+t)*Real.log (1+2*α*x))
    let jet := fun t : ℝ => Real.exp (-α)*(1+(α^2+2*t*α)*x)
    |x*(collisionBracket x s α (1/8) (1/1875) aTarget aSource z b (power σ) (power b) -
        collisionBracket x s α (1/8) (1/1875) aTarget aSource z b (jet σ) (jet b))| ≤
      (140921/20)*(7*8^18+51)*x^3 := by
  intro z b power jet
  have hrlo : (4:ℝ) ≤ (r:ℝ) := by exact_mod_cast hrmin
  have hrhi : (r:ℝ) ≤ (19:ℝ) := by exact_mod_cast hrmax
  have hb : 0 ≤ b := by dsimp [b]; linarith
  have hbmax : b ≤ 37/2 := by dsimp [b]; linarith
  have hα0 : 0 ≤ α := by linarith
  have hz := contact_scale_bound s r hs hsmax hrmax
  have hh := hWeight_bound x s α aSource z (8^18) hx.le hxmax hs hsmax hα0 hαmax
    haS haSmax hz.1 hz.2 (by norm_num)
  have hk := kWeight_bound x s α aTarget b hx.le hxmax hs hsmax hα0 hαmax haT haTmax hb hbmax
  have eh : |power σ - jet σ| ≤ (140921/20)*x^2 :=
    collision_power_remainder x α σ hx hxmax hα hαmax hσ (by linarith)
  have ek : |power b - jet b| ≤ (140921/20)*x^2 :=
    collision_power_remainder x α b hx hxmax hα hαmax hb hbmax
  rw [bracket_difference]
  exact weighted_collision_errors _ _ _ _ _ _ _ hx.le hh hk eh ek

end PrecategoryFormal.A118CollisionBracketWeights
