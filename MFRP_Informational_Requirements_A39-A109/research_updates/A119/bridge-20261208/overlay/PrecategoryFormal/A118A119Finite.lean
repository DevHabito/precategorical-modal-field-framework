import PrecategoryFormal.A118A119Bridge
import PrecategoryFormal.A115CentralResponseBounds
import Mathlib.Analysis.SpecificLimits.Normed

set_option autoImplicit false
set_option maxRecDepth 10000
set_option maxHeartbeats 3000000

namespace PrecategoryFormal.A118A119Finite
open Filter
open scoped Topology
open PrecategoryFormal.A118A119Bridge (reducedCore remainderK critical_window critical_reduced_lower_bound)
open PrecategoryFormal.A115CentralResponseBounds
open PrecategoryFormal.A115CollisionCoreFactor
open PrecategoryFormal.A115CofactorReducedCore (coreTau)
open PrecategoryFormal.A115FullPowerTail (fullCofactor)
noncomputable section

def finiteError (M : ℕ) : ℝ :=
  728*((8:ℝ)^18)^2*(99/100:ℝ)^M

/-- All finite powers are retained; no response is replaced by its asymptotic value. -/
def fullNormalized (odd : Bool) (M h k : ℕ) (s τ : ℝ) : ℝ :=
  let x : ℝ := 1/M
  let q : ℝ := (k:ℝ)/M
  let β : ℝ := 1/8
  let d : ℝ := 2/1875
  let u := τ^h
  let K := β^k/u
  let W := s^k/u
  let T := τ^k/u
  let U := exactResponse odd h M β τ d
  let V := exactResponse odd h M s τ (-d)
  (τ*fullCofactor x q u β s τ K W T U V (β^M) (s^M) (τ^M) -
    fullCofactor x (q+x) u β s τ (β*K) (s*W) (τ*T) U V (β^M) (s^M) (τ^M)) /
    (τ*u^2*T)

private theorem power_to_exp {s α x : ℝ} {n : ℕ} {c : ℝ}
    (hs : 0 < s) (ht : 0 < 1+2*α*x) (hc : -1/(2*x)+c = -(n:ℝ)) :
    (s/(s*(1+2*α*x)))^n =
      Real.exp ((-1/(2*x)+c)*Real.log (1+2*α*x)) := by
  rw [hc, neg_mul, Real.exp_neg, Real.exp_nat_mul, Real.exp_log ht]
  rw [show s/(s*(1+2*α*x)) = (1+2*α*x)⁻¹ by field_simp [hs.ne',ht.ne']]
  rw [inv_pow]

private theorem depth_bounds {odd : Bool} {r : ℕ} {s α : ℝ}
    (hr : 4 ≤ r) (hs0 : A119.sLo ≤ s) (hs1 : s ≤ A119.sHi)
    (hl : A119.leftEdge odd r s ≤ α) (hu : α ≤ A119.rightEdge odd r s)
    (hc : A119.phase odd r s α = 0) :
    r ≤ 19 ∧ 8 ≤ α ∧ α ≤ 45 := by
  obtain ⟨h,hlow,hhigh⟩ := critical_window odd r s α hr hs0 hs1 hl hu hc
  refine ⟨?_,hlow,hhigh.trans (by norm_num)⟩
  cases odd <;> simp at h <;> omega

/-- Match the original finite ratios to the exponentials in the reduced core. -/
theorem finite_core_error (odd : Bool) (M h k r : ℕ) (s α : ℝ)
    (hM : 1000 ≤ M) (hpar : M=2*h+(if odd then 1 else 0))
    (hk : k+(r-1)=h) (hs0 : A119.sLo ≤ s) (hs1 : s ≤ A119.sHi)
    (hr : 4 ≤ r) (hrmax : r ≤ 19) (ha0 : 8 ≤ α) (ha1 : α ≤ 45) :
    let x : ℝ := 1/M
    let τ := s*(1+2*α*x)
    |fullNormalized odd M h k s τ - reducedCore odd x s α r| ≤ finiteError M := by
  intro x τ
  have hs0' : (129/1000 : ℝ) ≤ s := hs0
  have hs1' : s ≤ (133/1000 : ℝ) := hs1
  have hs : 0 < s := by linarith
  have hM' : (1000 : ℝ) ≤ (M:ℝ) := by exact_mod_cast hM
  have hM0 : (0 : ℝ) < (M:ℝ) := by linarith
  have hx : 0 < x := one_div_pos.mpr hM0
  have hx1 : x ≤ 1/1000 := one_div_le_one_div_of_le (by norm_num) hM'
  have hcoeff : 1 ≤ 1+2*α*x := by linarith only [show 0 ≤ 2*α*x by positivity]
  have hcoeff0 : 0 < 1+2*α*x := zero_lt_one.trans_le hcoeff
  have hax : 2*α*x ≤ 90/1000 := by
    nlinarith only [mul_le_mul ha1 hx1 hx.le (by norm_num : (0:ℝ) ≤ 45)]
  have hst : s ≤ τ := by dsimp [τ]; nlinarith only [mul_le_mul_of_nonneg_left hcoeff hs.le]
  have hτpos : 0 < τ := hs.trans_le hst
  have htmax : τ ≤ 3/20 := by
    dsimp [τ]
    have hb : 1+2*α*x ≤ (109:ℝ)/100 := by linarith
    exact (mul_le_mul hs1' hb hcoeff0.le (by norm_num)).trans (by norm_num)
  have hpLo : 2*h ≤ M := by cases odd <;> simp_all
  have hpHi : M ≤ 2*h+1 := by cases odd <;> simp_all
  have hh : 2 ≤ h := by omega
  have hkM : k ≤ M := by omega
  have hq0 : 0 ≤ (k:ℝ)/(M:ℝ) := by positivity
  have hq1 : (k:ℝ)/(M:ℝ) ≤ 1 := (div_le_one hM0).mpr (by exact_mod_cast hkM)
  have hparR : (M:ℝ)/2 = (h:ℝ)+A119.sigma odd := by
    have hh' : (M:ℝ) = 2*(h:ℝ)+((if odd then 1 else 0 : ℕ):ℝ) := by exact_mod_cast hpar
    cases odd <;> norm_num [A119.sigma] at hh' ⊢ <;> linarith
  have hkR : (k:ℝ)+(r:ℝ)-1 = (h:ℝ) := by
    have hnat : k+r = h+1 := by omega
    have hr' : (k:ℝ)+(r:ℝ) = (h:ℝ)+1 := by exact_mod_cast hnat
    linarith
  have hxInv : 1/(2*x) = (M:ℝ)/2 := by dsimp [x]; field_simp
  have hq : (k:ℝ)/(M:ℝ) = 1/2-(A119.sigma odd+(r:ℝ)-1)*x := by
    dsimp [x]
    field_simp
    linarith
  have hfh : (s/τ)^h = Real.exp ((-1/(2*x)+A119.sigma odd)*Real.log (1+2*α*x)) := by
    apply power_to_exp hs hcoeff0
    rw [neg_div,hxInv]; linarith
  have hfk : (s/τ)^k = Real.exp ((-1/(2*x)+(A119.sigma odd+(r:ℝ)-1))*Real.log (1+2*α*x)) := by
    apply power_to_exp hs hcoeff0
    rw [neg_div,hxInv]; linarith
  let W := s^k/τ^h
  let T := τ^k/τ^h
  let U := parityFactor odd τ*((1/8)/τ+2/1875)
  let V := parityFactor odd τ*(s/τ-2/1875)-parityFactor odd s*(s/τ)^h
  have hT : 0 < T := by dsimp [T]; positivity
  have hW : W = (1/s)^(r-1)*(s/τ)^h :=
    contact_ratio_factorization s τ k h r hs.ne' hτpos.ne' hk
  have hWT : W/T = (s/τ)^k := by
    dsimp [W,T]
    rw [div_pow]
    field_simp
  have he := source_geometric_bound odd x ((k:ℝ)/M) s τ M h k r
    hx.le hx1 hq0 hq1 hs0' hst htmax hh hrmax hk hpLo hpHi
  change |fullNormalized odd M h k s τ - coreTau x ((k:ℝ)/M) s τ W T U V/(2*τ*T)| ≤
    finiteError M at he
  have hconvert : coreTau x ((k:ℝ)/M) s τ W T U V/(2*τ*T) =
      collisionCore x ((k:ℝ)/M) s τ W (W/T) U V := by
    unfold coreTau collisionCore
    field_simp
  rw [hconvert, hq, hWT, hW] at he
  have hid := exact_collision_x_factor x s α (1/8) (1/1875)
    (parityFactor odd τ) (parityFactor odd s) ((1/s)^(r-1))
    (A119.sigma odd+(r:ℝ)-1) ((s/τ)^h) ((s/τ)^k) hτpos.ne'
  change |fullNormalized odd M h k s τ - _| ≤ finiteError M
  -- The exact core identity is used before substituting the real exponential formula.
  have hreduced : collisionCore x (1/2-(A119.sigma odd+(r:ℝ)-1)*x) s τ
      ((1/s)^(r-1)*(s/τ)^h) ((s/τ)^k) U V = reducedCore odd x s α r := by
    have hU : U = parityFactor odd τ*((1/8)/τ+2*(1/1875)) := by dsimp [U]; ring
    have hV : V = parityFactor odd τ*(s/τ-2*(1/1875))-parityFactor odd s*(s/τ)^h := by dsimp [V]; ring
    rw [hU,hV]
    rw [hid]
    rw [hfh,hfk]
    rfl
  rwa [hreduced] at he

/-- A quantitative finite-model lower bound at a critical cell. -/
theorem critical_full_lower_bound (odd : Bool) (M h k r : ℕ) (s α : ℝ)
    (hM : 1000 ≤ M) (hpar : M=2*h+(if odd then 1 else 0))
    (hk : k+(r-1)=h) (hr : 4 ≤ r)
    (hs0 : A119.sLo ≤ s) (hs1 : s ≤ A119.sHi)
    (hl : A119.leftEdge odd r s ≤ α) (hu : α ≤ A119.rightEdge odd r s)
    (hc : A119.phase odd r s α = 0) :
    let x : ℝ := 1/M
    let τ := s*(1+2*α*x)
    x^2*((3/2 : ℝ)-remainderK*x)-finiteError M < fullNormalized odd M h k s τ := by
  intro x τ
  have hM' : (1000:ℝ) ≤ (M:ℝ) := by exact_mod_cast hM
  have hx : 0 < x := by dsimp [x]; positivity
  have hx1 : x ≤ 1/1000 := one_div_le_one_div_of_le (by norm_num) hM'
  obtain ⟨hR,ha0,ha1⟩ := depth_bounds hr hs0 hs1 hl hu hc
  have he := finite_core_error odd M h k r s α hM hpar hk hs0 hs1 hr hR ha0 ha1
  change |fullNormalized odd M h k s τ - reducedCore odd x s α r| ≤ finiteError M at he
  have hp := critical_reduced_lower_bound odd x s α r hx hx1 hr hs0 hs1 hl hu hc
  exact (sub_lt_sub_right hp (finiteError M)).trans_le
    (by linarith only [(abs_le.mp he).1])

/-- The threshold can be chosen uniformly; the contact/parity hypotheses remain explicit. -/
theorem eventually_fullNormalized_pos :
    ∀ᶠ M : ℕ in atTop, ∀ (odd : Bool) (h k r : ℕ) (s α : ℝ),
      M=2*h+(if odd then 1 else 0) → k+(r-1)=h → 4 ≤ r →
      A119.sLo ≤ s → s ≤ A119.sHi →
      A119.leftEdge odd r s ≤ α → α ≤ A119.rightEdge odd r s →
      A119.phase odd r s α = 0 →
      0 < fullNormalized odd M h k s (s*(1+2*α*(1/(M:ℝ)))) := by
  have hxL : Tendsto (fun M : ℕ => remainderK/(M:ℝ)) atTop (𝓝 0) := by
    simpa using tendsto_const_div_pow remainderK 1 (by decide)
  have heL : Tendsto (fun M : ℕ => (M:ℝ)^2 * finiteError M) atTop (𝓝 0) := by
    have h := (tendsto_pow_const_mul_const_pow_of_lt_one 2
      (show (0:ℝ) ≤ 99/100 by norm_num) (by norm_num)).const_mul (728*((8:ℝ)^18)^2)
    convert h using 1
    · ext M
      unfold finiteError
      ring
    · simp
  filter_upwards [eventually_ge_atTop 1000, hxL.eventually_lt_const (show (0:ℝ) < 1/2 by norm_num),
    heL.eventually_lt_const (show (0:ℝ) < 1 by norm_num)]
    with M hM hxK heM odd h k r s α hp hk hr hs0 hs1 hl hu hc
  have hMN : 0 < M := by omega
  have hMp : (0:ℝ) < (M:ℝ) := by exact_mod_cast hMN
  have hon : 0 < (1/(M:ℝ))^2 := by positivity
  have hK : remainderK*(1/(M:ℝ)) < 1/2 := by
    simpa only [div_eq_mul_inv, one_mul] using hxK
  have he : finiteError M < (1/(M:ℝ))^2 := by
    rw [div_pow, one_pow, lt_div_iff₀ (pow_pos hMp _)]
    simpa only [mul_comm] using heM
  have hb := critical_full_lower_bound odd M h k r s α hM hp hk hr hs0 hs1 hl hu hc
  have hm := mul_lt_mul_of_pos_left (show (1:ℝ) < 3/2-remainderK*(1/(M:ℝ)) by linarith) hon
  have hn : 0 < (1/(M:ℝ))^2*(3/2-remainderK*(1/(M:ℝ)))-finiteError M :=
    sub_pos.mpr (he.trans (by simpa only [mul_one] using hm))
  exact hn.trans hb


end
end PrecategoryFormal.A118A119Finite
