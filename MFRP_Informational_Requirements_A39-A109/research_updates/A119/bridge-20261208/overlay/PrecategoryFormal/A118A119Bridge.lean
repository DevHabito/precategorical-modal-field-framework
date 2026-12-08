import PrecategoryFormal.A118RationalJetCertificate
import A119.Global
import Mathlib.Tactic

set_option autoImplicit false
set_option maxHeartbeats 8000000
set_option maxRecDepth 10000

namespace PrecategoryFormal.A118A119Bridge
noncomputable section
open PrecategoryFormal.A115CollisionCoreFactor (collisionBracket)
open PrecategoryFormal.A118RationalJetCertificate (lambda reduced_cofactor_error)
open PrecategoryFormal.A119CriticalSubstitutionIdentity (xiPublished)

/-- Natural subtraction is justified by the depth restriction. -/
theorem inverse_power (s : ℝ) (r : ℕ) (hr : 4 ≤ r) :
    (s^(r-2))⁻¹ = s^((2 : ℤ)-(r : ℤ)) := by
  have hz : (2 : ℤ)-(r : ℤ) = -(↑(r-2) : ℤ) := by omega
  rw [hz, zpow_neg, zpow_natCast]

theorem source_power (s : ℝ) (r : ℕ) (hs : s ≠ 0) (hr : 4 ≤ r) :
    s*(1/s)^(r-1) = s^((2 : ℤ)-(r : ℤ)) := by
  rw [← inverse_power s r hr, one_div, inv_pow,
    show r-1 = (r-2)+1 by omega, pow_succ]
  field_simp [hs]

/-- The coefficient comparison does not use criticality or divide by the phase. -/
theorem xi_eq_atQ (odd : Bool) (r : ℕ) (s α q : ℝ) (hr : 4 ≤ r) :
    xiPublished s α q odd r =
      A119.xiAtQ s α (A119.aParity odd s) (A119.sigma odd) r
        (s^((2 : ℤ)-(r : ℤ))) q := by
  simp only [xiPublished, A119.xiAtQ, A119.originalB, A119.beta,
    A119.delta, A119.aParity, A119.sigma, inverse_power s r hr]
  ring

theorem xi_eq_exp (odd : Bool) (r : ℕ) (s α : ℝ) (hr : 4 ≤ r) :
    xiPublished s α (Real.exp (-α)) odd r =
      A119.xiAtQ s α (A119.aParity odd s) (A119.sigma odd) r
        (s^((2 : ℤ)-(r : ℤ))) (Real.exp (-α)) :=
  xi_eq_atQ odd r s α (Real.exp (-α)) hr

theorem lambda_eq_phase (odd : Bool) (r : ℕ) (s α : ℝ)
    (hs : s ≠ 0) (hr : 4 ≤ r) :
    lambda s α (1/8) (1/1875) (A119.aParity odd s)
        ((1/s)^(r-1)) (Real.exp (-α)) = (1-s)*A119.phase odd r s α := by
  unfold lambda A119.phase A119.C A119.criticalDen A119.originalB A119.beta A119.delta
  rw [source_power s r hs hr]

theorem critical_iff (odd : Bool) (r : ℕ) (s α : ℝ)
    (hs : s ≠ 0) (hs1 : s ≠ 1) (hr : 4 ≤ r) :
    lambda s α (1/8) (1/1875) (A119.aParity odd s)
        ((1/s)^(r-1)) (Real.exp (-α)) = 0 ↔ A119.phase odd r s α = 0 := by
  rw [lambda_eq_phase odd r s α hs hr]
  constructor
  · intro h
    rcases mul_eq_zero.mp h with h | h
    · exact False.elim (hs1 (by linarith))
    · exact h
  · intro h
    rw [h, mul_zero]

/-- The closed A119 cells imply the A118 remainder window at a critical point. -/
theorem critical_window (odd : Bool) (r : ℕ) (s α : ℝ)
    (hr : 4 ≤ r) (hs0 : A119.sLo ≤ s) (hs1 : s ≤ A119.sHi)
    (hl : A119.leftEdge odd r s ≤ α) (hu : α ≤ A119.rightEdge odd r s)
    (hc : A119.phase odd r s α = 0) :
    (r ≤ if odd then 19 else 12) ∧ 8 ≤ α ∧ α ≤ 861/20 := by
  have hm : r ≤ if odd then 19 else 12 := by
    by_contra! hn
    have hd : (if odd then 20 else 13) ≤ r := by
      cases odd <;> simp at hn ⊢ <;> omega
    exact (A119.deep_no_critical hd hs0 hs1 hl hu).ne' hc
  have hL := A119.log_window hs0 hs1
  have hsig : 0 ≤ A119.sigma odd ∧ A119.sigma odd ≤ 1/2 := by
    cases odd <;> norm_num [A119.sigma]
  have hr4 : (4 : ℝ) ≤ (r : ℝ) := by exact_mod_cast hr
  have hr19n : r ≤ 19 := by cases odd <;> simp at hm <;> omega
  have hr19 : (r : ℝ) ≤ 19 := by exact_mod_cast hr19n
  have hlow : 0 ≤ (r : ℝ)+A119.sigma odd := by linarith [hsig.1]
  have hhigh : 0 ≤ (r : ℝ)+1+A119.sigma odd := by linarith [hsig.1]
  have h0 := mul_le_mul_of_nonneg_left hL.1.le hlow
  have h1 := mul_le_mul_of_nonneg_left hL.2.le hhigh
  unfold A119.leftEdge at hl
  unfold A119.rightEdge at hu
  refine ⟨hm, ?_, ?_⟩
  · linarith [hsig.1]
  · linarith [hsig.2]

/-- This is the exact expression occurring in the A118 error theorem. -/
def reducedCore (odd : Bool) (x s α : ℝ) (r : ℕ) : ℝ :=
  let σ := if odd then (1/2 : ℝ) else 0
  let a := if odd then (1+s)/2 else 1
  let τ := s*(1+2*α*x)
  let atarget := if odd then (1+τ)/2 else 1
  let z := (1/s)^(r-1)
  let b := σ+(r:ℝ)-1
  let p := fun t : ℝ => Real.exp ((-1/(2*x)+t)*Real.log (1+2*α*x))
  x*collisionBracket x s α (1/8) (1/1875) atarget a z b (p σ) (p b)

def remainderK : ℝ := (140921/20)*(7*8^18+51)+10^10

/-- The leading coefficient vanishes and the reduced core has a strict lower bound. -/
theorem critical_reduced_lower_bound (odd : Bool) (x s α : ℝ) (r : ℕ)
    (hx : 0 < x) (hxmax : x ≤ 1/1000)
    (hr : 4 ≤ r) (hs0 : A119.sLo ≤ s) (hs1 : s ≤ A119.sHi)
    (hl : A119.leftEdge odd r s ≤ α) (hu : α ≤ A119.rightEdge odd r s)
    (hc : A119.phase odd r s α = 0) :
    x^2*((3/2 : ℝ)-remainderK*x) < reducedCore odd x s α r := by
  have hw := critical_window odd r s α hr hs0 hs1 hl hu hc
  have hr19 : r ≤ 19 := by
    have hm := hw.1
    cases odd <;> simp at hm <;> omega
  have hα45 : α ≤ 45 := by linarith [hw.2.2]
  have hs0' : (129/1000 : ℝ) ≤ s := hs0
  have hs1' : s ≤ (133/1000 : ℝ) := hs1
  have hs : s ≠ 0 := by linarith
  have hLambda := lambda_eq_phase odd r s α hs hr
  rw [hc, mul_zero] at hLambda
  have hLambda' : lambda s α (1/8) (1/1875) (if odd then (1+s)/2 else 1)
      ((1/s)^(r-1)) (Real.exp (-α)) = 0 := hLambda
  have hXi := A119.all_critical_lower_bound hr hs0 hs1 hl hu hc
  rw [← xi_eq_exp odd r s α hr] at hXi
  have he := reduced_cofactor_error odd x s α r hx hxmax hs0' hs1' hw.2.1 hα45 hr hr19
  change |reducedCore odd x s α r -
    x*lambda s α (1/8) (1/1875) (if odd then (1+s)/2 else 1)
      ((1/s)^(r-1)) (Real.exp (-α)) -
    x^2*xiPublished s α (Real.exp (-α)) odd r| ≤ remainderK*x^3 at he
  rw [hLambda', mul_zero, sub_zero] at he
  have helo := (abs_le.mp he).1
  have hstrict := mul_lt_mul_of_pos_left hXi (pow_pos hx 2)
  calc
    x^2*((3/2 : ℝ)-remainderK*x) = x^2*(3/2)-remainderK*x^3 := by ring
    _ < x^2*xiPublished s α (Real.exp (-α)) odd r-remainderK*x^3 :=
      sub_lt_sub_right hstrict _
    _ ≤ reducedCore odd x s α r := by linarith only [helo]

/-- A sufficient positivity threshold, not a claim about finite-M cell selection. -/
theorem critical_reduced_positive (odd : Bool) (x s α : ℝ) (r : ℕ)
    (hx : 0 < x) (hxmax : x ≤ 1/1000) (hsmall : remainderK*x ≤ 3/2)
    (hr : 4 ≤ r) (hs0 : A119.sLo ≤ s) (hs1 : s ≤ A119.sHi)
    (hl : A119.leftEdge odd r s ≤ α) (hu : α ≤ A119.rightEdge odd r s)
    (hc : A119.phase odd r s α = 0) : 0 < reducedCore odd x s α r :=
  (mul_nonneg (sq_nonneg x) (sub_nonneg.mpr hsmall)).trans_lt
    (critical_reduced_lower_bound odd x s α r hx hxmax hr hs0 hs1 hl hu hc)

end
end PrecategoryFormal.A118A119Bridge

#print axioms PrecategoryFormal.A118A119Bridge.source_power
#print axioms PrecategoryFormal.A118A119Bridge.xi_eq_atQ
#print axioms PrecategoryFormal.A118A119Bridge.xi_eq_exp
#print axioms PrecategoryFormal.A118A119Bridge.lambda_eq_phase
#print axioms PrecategoryFormal.A118A119Bridge.critical_iff
#print axioms PrecategoryFormal.A118A119Bridge.critical_window
#print axioms PrecategoryFormal.A118A119Bridge.critical_reduced_lower_bound
#print axioms PrecategoryFormal.A118A119Bridge.critical_reduced_positive
