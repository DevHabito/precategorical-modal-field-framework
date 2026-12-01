import PrecategoryFormal.A118SourceFirstJet
import PrecategoryFormal.A118CollisionBracketWeights

set_option autoImplicit false
set_option warningAsError true
set_option maxHeartbeats 8000000
set_option maxRecDepth 10000

namespace PrecategoryFormal.A118RationalJetCertificate

open PrecategoryFormal.A115CollisionCoreFactor
open PrecategoryFormal.A118SourceFirstJet
open PrecategoryFormal.A118CollisionBracketWeights
open PrecategoryFormal.A119CriticalSubstitutionIdentity (xiPublished)

private abbrev Monomial := ℚ × (Fin 8 → ℕ)

private noncomputable def evalTerm (v : Fin 8 → ℝ) (m : Monomial) : ℝ :=
  (m.1 : ℝ) * ∏ i, v i ^ m.2 i

private noncomputable def eval (v : Fin 8 → ℝ) (ms : List Monomial) : ℝ :=
  (ms.map (evalTerm v)).sum

private noncomputable def envelope (v : Fin 8 → ℝ) (ms : List Monomial) : ℝ :=
  (ms.map (fun m => |(m.1 : ℝ)| * ∏ i, v i ^ m.2 i)).sum

private theorem eval_le_envelope (v w : Fin 8 → ℝ) (ms : List Monomial)
    (h : ∀ i, |v i| ≤ w i) : |eval v ms| ≤ envelope w ms := by
  induction ms with
  | nil => simp [eval, envelope]
  | cons m ms ih =>
    have hm : |evalTerm v m| ≤ |(m.1 : ℝ)| * ∏ i, w i ^ m.2 i := by
      rw [evalTerm, abs_mul, Finset.abs_prod]
      apply mul_le_mul_of_nonneg_left _ (abs_nonneg _)
      simp only [abs_pow]
      exact Finset.prod_le_prod (fun i _ => by positivity)
        (fun i _ => pow_le_pow_left₀ (abs_nonneg _) (h i) _)
    simp only [eval, envelope, List.map_cons, List.sum_cons] at *
    exact (abs_add_le _ _).trans (add_le_add hm ih)

noncomputable def jetBracket
    (odd : Bool) (x s α β δ e z r : ℝ) : ℝ :=
  let σ := if odd then (1/2:ℝ) else 0
  let a := if odd then (1+s)/2 else 1
  let τ := s*(1+2*α*x)
  let atarget := if odd then (1+τ)/2 else 1
  let b := σ+r-1
  let jet := fun t : ℝ => e*(1+(α^2+2*t*α)*x)
  collisionBracket x s α β δ atarget a z b (jet σ) (jet b)

noncomputable def lambda (s α β δ a z e : ℝ) : ℝ :=
  (1-s)*(-a*(1-β/s-4*δ)+e*(a*(1-(β/s+2*δ))+α*(s*z-a*(β/s+2*δ))))

/- Exact numerator coefficients after factoring out x².
   The identities below check the tables against the source formulas. -/
private def evenTerms : List Monomial := [
  (-8, ![2, 3, 5, 0, 0, 1, 0, 0]),
  (-8, ![1, 3, 5, 0, 1, 1, 0, 0]),
  (-8, ![1, 3, 4, 0, 1, 1, 0, 1]),
  (16, ![1, 3, 4, 0, 1, 1, 0, 0]),
  (-8, ![1, 3, 4, 0, 0, 1, 0, 0]),
  (16, ![1, 3, 3, 0, 1, 1, 0, 2]),
  (-64, ![1, 3, 3, 0, 1, 1, 0, 1]),
  (64, ![1, 3, 3, 0, 1, 1, 0, 0]),
  (-4, ![1, 2, 5, 1, 0, 1, 0, 0]),
  (8, ![1, 2, 5, 0, 1, 1, 0, 0]),
  (-8, ![1, 2, 4, 1, 0, 1, 0, 1]),
  (20, ![1, 2, 4, 1, 0, 1, 0, 0]),
  (8, ![1, 2, 4, 0, 1, 1, 0, 1]),
  (-8, ![1, 2, 4, 0, 1, 1, 0, 0]),
  (-16, ![1, 2, 3, 1, 0, 1, 0, 1]),
  (32, ![1, 2, 3, 1, 0, 1, 0, 0]),
  (-16, ![1, 2, 3, 0, 1, 1, 0, 2]),
  (80, ![1, 2, 3, 0, 1, 1, 0, 1]),
  (-96, ![1, 2, 3, 0, 1, 1, 0, 0]),
  (-8, ![1, 2, 3, 0, 0, 0, 0, 0]),
  (4, ![1, 1, 5, 1, 0, 1, 0, 0]),
  (8, ![1, 1, 4, 1, 0, 1, 0, 1]),
  (-20, ![1, 1, 4, 1, 0, 1, 0, 0]),
  (16, ![1, 1, 3, 1, 0, 1, 0, 1]),
  (-40, ![1, 1, 3, 1, 0, 1, 0, 0]),
  (8, ![1, 1, 3, 1, 0, 0, 0, 0]),
  (-4, ![0, 3, 4, 0, 1, 1, 0, 0]),
  (-4, ![0, 3, 3, 0, 1, 1, 0, 1]),
  (8, ![0, 3, 3, 0, 1, 1, 0, 0]),
  (-2, ![0, 3, 3, 0, 0, 1, 0, 0]),
  (8, ![0, 3, 2, 0, 1, 1, 0, 2]),
  (-32, ![0, 3, 2, 0, 1, 1, 0, 1]),
  (32, ![0, 3, 2, 0, 1, 1, 0, 0]),
  (-4, ![0, 2, 4, 1, 0, 1, 0, 0]),
  (4, ![0, 2, 4, 0, 1, 1, 0, 0]),
  (-6, ![0, 2, 3, 1, 0, 1, 0, 1]),
  (14, ![0, 2, 3, 1, 0, 1, 0, 0]),
  (4, ![0, 2, 3, 0, 1, 1, 0, 1]),
  (-4, ![0, 2, 3, 0, 1, 1, 0, 0]),
  (4, ![0, 2, 2, 1, 0, 1, 0, 2]),
  (-24, ![0, 2, 2, 1, 0, 1, 0, 1]),
  (32, ![0, 2, 2, 1, 0, 1, 0, 0]),
  (-8, ![0, 2, 2, 0, 1, 1, 0, 2]),
  (40, ![0, 2, 2, 0, 1, 1, 0, 1]),
  (-48, ![0, 2, 2, 0, 1, 1, 0, 0]),
  (-4, ![0, 2, 2, 0, 0, 0, 0, 0]),
  (4, ![0, 1, 4, 1, 0, 1, 0, 0]),
  (6, ![0, 1, 3, 1, 0, 1, 0, 1]),
  (-12, ![0, 1, 3, 1, 0, 1, 0, 0]),
  (-4, ![0, 1, 2, 1, 0, 1, 0, 2]),
  (28, ![0, 1, 2, 1, 0, 1, 0, 1]),
  (-44, ![0, 1, 2, 1, 0, 1, 0, 0]),
  (4, ![0, 1, 2, 1, 0, 0, 0, 0])
]

private def oddTerms : List Monomial := [
  (8, ![2, 4, 5, 0, 1, 1, 0, 1]),
  (-4, ![2, 4, 5, 0, 1, 1, 0, 0]),
  (-4, ![2, 4, 5, 0, 0, 1, 0, 0]),
  (16, ![2, 4, 4, 0, 1, 1, 0, 2]),
  (-16, ![2, 4, 4, 0, 1, 1, 0, 1]),
  (4, ![2, 4, 4, 0, 1, 1, 0, 0]),
  (-32, ![2, 4, 4, 0, 1, 0, 0, 0]),
  (-4, ![2, 4, 4, 0, 0, 1, 0, 0]),
  (-8, ![2, 3, 5, 0, 1, 1, 0, 1]),
  (12, ![2, 3, 5, 0, 1, 1, 0, 0]),
  (-4, ![2, 3, 5, 0, 0, 1, 0, 0]),
  (-16, ![2, 3, 4, 0, 1, 1, 0, 2]),
  (32, ![2, 3, 4, 0, 1, 1, 0, 1]),
  (-12, ![2, 3, 4, 0, 1, 1, 0, 0]),
  (-4, ![2, 3, 4, 0, 0, 1, 0, 0]),
  (8, ![1, 4, 4, 0, 1, 1, 0, 1]),
  (-4, ![1, 4, 4, 0, 1, 1, 0, 0]),
  (-4, ![1, 4, 4, 0, 0, 1, 0, 0]),
  (16, ![1, 4, 3, 0, 1, 1, 0, 2]),
  (-16, ![1, 4, 3, 0, 1, 1, 0, 1]),
  (4, ![1, 4, 3, 0, 1, 1, 0, 0]),
  (-32, ![1, 4, 3, 0, 1, 0, 0, 0]),
  (-4, ![1, 4, 3, 0, 0, 1, 0, 0]),
  (-2, ![1, 3, 5, 1, 0, 1, 0, 0]),
  (-4, ![1, 3, 5, 0, 1, 1, 0, 0]),
  (-2, ![1, 3, 4, 1, 0, 1, 0, 1]),
  (3, ![1, 3, 4, 1, 0, 1, 0, 0]),
  (-12, ![1, 3, 4, 0, 1, 1, 0, 1]),
  (18, ![1, 3, 4, 0, 1, 1, 0, 0]),
  (-4, ![1, 3, 4, 0, 0, 1, 0, 0]),
  (4, ![1, 3, 3, 1, 0, 1, 0, 2]),
  (-12, ![1, 3, 3, 1, 0, 1, 0, 1]),
  (9, ![1, 3, 3, 1, 0, 1, 0, 0]),
  (-8, ![1, 3, 3, 0, 1, 1, 0, 2]),
  (8, ![1, 3, 3, 0, 1, 1, 0, 1]),
  (6, ![1, 3, 3, 0, 1, 1, 0, 0]),
  (-4, ![1, 3, 3, 0, 0, 1, 0, 0]),
  (4, ![1, 2, 5, 0, 1, 1, 0, 0]),
  (-2, ![1, 2, 4, 1, 0, 1, 0, 1]),
  (7, ![1, 2, 4, 1, 0, 1, 0, 0]),
  (4, ![1, 2, 4, 0, 1, 1, 0, 1]),
  (-2, ![1, 2, 4, 0, 1, 1, 0, 0]),
  (-4, ![1, 2, 3, 1, 0, 1, 0, 2]),
  (8, ![1, 2, 3, 1, 0, 1, 0, 1]),
  (-3, ![1, 2, 3, 1, 0, 1, 0, 0]),
  (-8, ![1, 2, 3, 0, 1, 1, 0, 2]),
  (32, ![1, 2, 3, 0, 1, 1, 0, 1]),
  (-30, ![1, 2, 3, 0, 1, 1, 0, 0]),
  (-4, ![1, 2, 3, 0, 0, 0, 0, 0]),
  (2, ![1, 1, 5, 1, 0, 1, 0, 0]),
  (4, ![1, 1, 4, 1, 0, 1, 0, 1]),
  (-8, ![1, 1, 4, 1, 0, 1, 0, 0]),
  (8, ![1, 1, 3, 1, 0, 1, 0, 1]),
  (-16, ![1, 1, 3, 1, 0, 1, 0, 0]),
  (4, ![1, 1, 3, 1, 0, 0, 0, 0]),
  (2, ![0, 4, 3, 0, 1, 1, 0, 1]),
  (-1, ![0, 4, 3, 0, 1, 1, 0, 0]),
  (-1, ![0, 4, 3, 0, 0, 1, 0, 0]),
  (4, ![0, 4, 2, 0, 1, 1, 0, 2]),
  (-4, ![0, 4, 2, 0, 1, 1, 0, 1]),
  (1, ![0, 4, 2, 0, 1, 1, 0, 0]),
  (-8, ![0, 4, 2, 0, 1, 0, 0, 0]),
  (-1, ![0, 4, 2, 0, 0, 1, 0, 0]),
  (-1, ![0, 3, 4, 1, 0, 1, 0, 0]),
  (-2, ![0, 3, 4, 0, 1, 1, 0, 0]),
  (-1, ![0, 3, 3, 1, 0, 1, 0, 1]),
  (3/2, ![0, 3, 3, 1, 0, 1, 0, 0]),
  (-4, ![0, 3, 3, 0, 1, 1, 0, 1]),
  (6, ![0, 3, 3, 0, 1, 1, 0, 0]),
  (-1, ![0, 3, 3, 0, 0, 1, 0, 0]),
  (2, ![0, 3, 2, 1, 0, 1, 0, 2]),
  (-6, ![0, 3, 2, 1, 0, 1, 0, 1]),
  (9/2, ![0, 3, 2, 1, 0, 1, 0, 0]),
  (-4, ![0, 3, 2, 0, 1, 1, 0, 1]),
  (6, ![0, 3, 2, 0, 1, 1, 0, 0]),
  (-1, ![0, 3, 2, 0, 0, 1, 0, 0]),
  (-1, ![0, 2, 4, 1, 0, 1, 0, 0]),
  (2, ![0, 2, 4, 0, 1, 1, 0, 0]),
  (-2, ![0, 2, 3, 1, 0, 1, 0, 1]),
  (5, ![0, 2, 3, 1, 0, 1, 0, 0]),
  (2, ![0, 2, 3, 0, 1, 1, 0, 1]),
  (-1, ![0, 2, 3, 0, 1, 1, 0, 0]),
  (-2, ![0, 2, 2, 1, 0, 1, 0, 1]),
  (3, ![0, 2, 2, 1, 0, 1, 0, 0]),
  (-4, ![0, 2, 2, 0, 1, 1, 0, 2]),
  (16, ![0, 2, 2, 0, 1, 1, 0, 1]),
  (-15, ![0, 2, 2, 0, 1, 1, 0, 0]),
  (-2, ![0, 2, 2, 0, 0, 0, 0, 0]),
  (2, ![0, 1, 4, 1, 0, 1, 0, 0]),
  (3, ![0, 1, 3, 1, 0, 1, 0, 1]),
  (-9/2, ![0, 1, 3, 1, 0, 1, 0, 0]),
  (-2, ![0, 1, 2, 1, 0, 1, 0, 2]),
  (12, ![0, 1, 2, 1, 0, 1, 0, 1]),
  (-31/2, ![0, 1, 2, 1, 0, 1, 0, 0]),
  (2, ![0, 1, 2, 1, 0, 0, 0, 0])
]

private noncomputable def bounds : Fin 8 → ℝ := ![1/1000, 1, 45, 1, 1, 1, 8^18, 19]

private theorem even_envelope : envelope bounds evenTerms ≤ (129/1000)^2*10^10 := by
  norm_num [envelope, bounds, evenTerms, Fin.prod_univ_succ, Matrix.cons_val_two, Matrix.vecHead, Matrix.vecTail]

private theorem odd_envelope : envelope bounds oddTerms ≤ (129/1000)^2*10^10 := by
  norm_num [envelope, bounds, oddTerms, Fin.prod_univ_succ, Matrix.cons_val_two, Matrix.vecHead, Matrix.vecTail]

private theorem cleared_residual
    (odd : Bool) (x s α β δ e z r : ℝ) (hs : s ≠ 0) (ht : 1+2*α*x ≠ 0) :
    let σ := if odd then (1/2:ℝ) else 0
    let a := if odd then (1+s)/2 else 1
    (s*(1+2*α*x))^2 *
        (jetBracket odd x s α β δ e z r - lambda s α β δ a z e -
          x*xiBySourceZ s α β δ a σ z e r) =
      x^2 * eval ![x,s,α,β,δ,e,z,r] (if odd then oddTerms else evenTerms) := by
  cases odd <;>
    simp [jetBracket, collisionBracket, lambda, xiBySourceZ, eval, evalTerm,
      evenTerms, oddTerms, Fin.prod_univ_succ] <;>
    field_simp [hs, ht] <;> ring

/-- The rational first jet has a uniform quadratic error, including both parities. -/
theorem rational_jet_error
    (odd : Bool) (x s α β δ e z r : ℝ)
    (hx : 0 ≤ x) (hxmax : x ≤ 1/1000)
    (hs : 129/1000 ≤ s) (hsmax : s ≤ 1)
    (hα : 0 ≤ α) (hαmax : α ≤ 45)
    (hβ : 0 ≤ β) (hβmax : β ≤ 1) (hδ : 0 ≤ δ) (hδmax : δ ≤ 1)
    (he : 0 ≤ e) (hemax : e ≤ 1) (hz : 0 ≤ z) (hzmax : z ≤ 8^18)
    (hr : 0 ≤ r) (hrmax : r ≤ 19) :
    let σ := if odd then (1/2:ℝ) else 0
    let a := if odd then (1+s)/2 else 1
    |jetBracket odd x s α β δ e z r - lambda s α β δ a z e -
      x*xiBySourceZ s α β δ a σ z e r| ≤ 10^10*x^2 := by
  intro σ a
  let τ := s*(1+2*α*x)
  let err := jetBracket odd x s α β δ e z r - lambda s α β δ a z e -
    x*xiBySourceZ s α β δ a σ z e r
  let ms := if odd then oddTerms else evenTerms
  have hs0 : 0 < s := by linarith
  have ht : 0 < 1+2*α*x := by nlinarith [mul_nonneg hα hx]
  have hτ : (129:ℝ)/1000 ≤ τ := by
    dsimp [τ]
    nlinarith [mul_nonneg hs0.le (mul_nonneg hα hx)]
  have hv (i : Fin 8) : |(![x,s,α,β,δ,e,z,r] : Fin 8 → ℝ) i| ≤ bounds i := by
    fin_cases i <;>
      simp [bounds, abs_of_nonneg hx, abs_of_nonneg hs0.le, abs_of_nonneg hα,
        abs_of_nonneg hβ, abs_of_nonneg hδ, abs_of_nonneg he, abs_of_nonneg hz,
        abs_of_nonneg hr] <;> first | assumption | simpa only [one_div] using hxmax
  have hEnv : envelope bounds ms ≤ (129/1000)^2*10^10 := by
    cases odd
    · exact even_envelope
    · exact odd_envelope
  have hEval := (eval_le_envelope _ bounds ms hv).trans hEnv
  have hEq : τ^2*err = x^2*eval ![x,s,α,β,δ,e,z,r] ms :=
    cleared_residual odd x s α β δ e z r hs0.ne' ht.ne'
  change |err| ≤ 10^10*x^2
  have hτsq : 0 < τ^2 := by
    have : 0 < τ := by linarith
    positivity
  apply le_of_mul_le_mul_left _ hτsq
  calc
    τ^2 * |err| = x^2 * |eval ![x,s,α,β,δ,e,z,r] ms| := by
      have h := congrArg abs hEq
      simpa only [abs_mul, abs_of_nonneg (sq_nonneg τ), abs_of_nonneg (sq_nonneg x)] using h
    _ ≤ x^2*((129/1000)^2*10^10) := mul_le_mul_of_nonneg_left hEval (sq_nonneg x)
    _ ≤ τ^2*(10^10*x^2) := by
      have h := pow_le_pow_left₀ (by norm_num : (0:ℝ) ≤ 129/1000) hτ 2
      nlinarith only [mul_le_mul_of_nonneg_right h (show 0 ≤ (10:ℝ)^10*x^2 by positivity)]

/-- The reduced collision core has the published A117 and A118 coefficients
with a uniform cubic remainder. The finite-power error is separate. -/
theorem reduced_cofactor_error (odd : Bool) (x s α : ℝ) (r : ℕ)
    (hx : 0 < x) (hxmax : x ≤ 1/1000)
    (hs : 129/1000 ≤ s) (hsmax : s ≤ 133/1000)
    (hα : 8 ≤ α) (hαmax : α ≤ 45) (hrmin : 4 ≤ r) (hrmax : r ≤ 19) :
    let σ := if odd then (1/2:ℝ) else 0
    let a := if odd then (1+s)/2 else 1
    let τ := s*(1+2*α*x)
    let atarget := if odd then (1+τ)/2 else 1
    let z := (1/s)^(r-1)
    let b := σ+(r:ℝ)-1
    let p := fun t : ℝ => Real.exp ((-1/(2*x)+t)*Real.log (1+2*α*x))
    let e := Real.exp (-α)
    |x*collisionBracket x s α (1/8) (1/1875) atarget a z b (p σ) (p b) -
        x*lambda s α (1/8) (1/1875) a z e - x^2*xiPublished s α e odd r| ≤
      ((140921/20)*(7*8^18+51)+10^10)*x^3 := by
  intro σ a τ atarget z b p e
  have hspos : 0 < s := by linarith
  have hα0 : 0 ≤ α := by linarith
  have hτ : 0 ≤ τ ∧ τ ≤ 1 := by
    have hαx := (mul_le_mul_of_nonneg_right hαmax hx.le).trans
      (mul_le_mul_of_nonneg_left hxmax (by norm_num : (0:ℝ) ≤ 45))
    have h : 1+2*α*x ≤ (109:ℝ)/100 := by linarith
    dsimp [τ]
    constructor
    · positivity
    · linarith [mul_le_mul hsmax h (by positivity : 0 ≤ 1+2*α*x)
        (by norm_num : (0:ℝ) ≤ 133/1000)]
  have ha : 0 ≤ a ∧ a ≤ 1 := by
    by_cases ho : odd
    · simp only [a, ho, if_true]
      constructor <;> linarith
    · simp [a, ho]
  have haT : 0 ≤ atarget ∧ atarget ≤ 1 := by
    by_cases ho : odd
    · simp only [atarget, ho, if_true]
      constructor <;> linarith [hτ.1,hτ.2]
    · simp [atarget, ho]
  have hσ : 0 ≤ σ ∧ σ ≤ 1/2 := by cases odd <;> norm_num [σ]
  have hz := contact_scale_bound s r hs hsmax hrmax
  have hsource : s*z = (s^(r-2))⁻¹ := by
    dsimp [z]
    rw [one_div, inv_pow, show r-1 = (r-2)+1 by omega, pow_succ]
    field_simp [hspos.ne']
  have hXi : xiBySourceZ s α (1/8) (1/1875) a σ z e r = xiPublished s α e odd r := by
    have h := source_xi_minus_published s α z e odd r
    rw [hsource, sub_self, mul_zero] at h
    exact sub_eq_zero.mp h
  let j := jetBracket odd x s α (1/8) (1/1875) e z r
  let c := collisionBracket x s α (1/8) (1/1875) atarget a z b (p σ) (p b)
  let l := lambda s α (1/8) (1/1875) a z e
  let ξ := xiPublished s α e odd r
  have hp : |x*(c-j)| ≤ (140921/20)*(7*8^18+51)*x^3 :=
    bracket_power_replacement x s α atarget a σ r hx hxmax hs hsmax hα hαmax
      haT.1 haT.2 ha.1 ha.2 hσ.1 hσ.2 hrmin hrmax
  have hj : |j-l-x*ξ| ≤ 10^10*x^2 := by
    dsimp only [ξ]
    rw [← hXi]
    exact rational_jet_error odd x s α (1/8) (1/1875) e z r hx.le hxmax hs
      (by linarith) hα0 hαmax (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (Real.exp_pos _).le (Real.exp_le_one_iff.mpr (by linarith))
      hz.1 hz.2 (by positivity) (by exact_mod_cast hrmax)
  have hj' : |x*(j-l-x*ξ)| ≤ 10^10*x^3 := by
    rw [abs_mul, abs_of_nonneg hx.le]
    calc
      _ ≤ x*(10^10*x^2) := mul_le_mul_of_nonneg_left hj hx.le
      _ = _ := by ring
  change |x*c-x*l-x^2*ξ| ≤ _
  calc
    _ = |x*(c-j)+x*(j-l-x*ξ)| := by ring_nf
    _ ≤ |x*(c-j)|+|x*(j-l-x*ξ)| := abs_add_le _ _
    _ ≤ _ := by linarith

end PrecategoryFormal.A118RationalJetCertificate
