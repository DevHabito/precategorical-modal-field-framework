import PrecategoryFormal.A115CentralResponseBounds
import PrecategoryFormal.A118RationalJetCertificate

set_option autoImplicit false
set_option warningAsError true

namespace PrecategoryFormal.A118FiniteCofactorRemainder

open PrecategoryFormal.A115CentralResponseBounds
open PrecategoryFormal.A115CollisionCoreFactor
open PrecategoryFormal.A115CofactorReducedCore (coreTau)
open PrecategoryFormal.A115FullPowerTail (fullCofactor)
open PrecategoryFormal.A118RationalJetCertificate
open PrecategoryFormal.A119CriticalSubstitutionIdentity (xiPublished)

private theorem exp_neg_nat_log (d : ℝ) (n : ℕ) (hd : 0 < d) :
    Real.exp (-(n:ℝ)*Real.log d) = (1/d)^n := by
  rw [neg_mul, Real.exp_neg, Real.exp_nat_mul, Real.exp_log hd, one_div, inv_pow]

private theorem nat_mul_decay (n : ℕ) : ((n:ℝ)+1)*(99/100:ℝ)^n ≤ 99 := by
  induction n with
  | zero => norm_num
  | succ n ih =>
    by_cases hn : n < 98
    · have hn' : (n:ℝ) < 98 := by exact_mod_cast hn
      have hp : (99/100:ℝ)^(n+1) ≤ 1 := by
        simpa using pow_le_pow_left₀ (by norm_num : (0:ℝ) ≤ 99/100)
          (by norm_num : (99/100:ℝ) ≤ 1) (n+1)
      rw [Nat.cast_succ]
      have h := mul_le_mul_of_nonneg_left hp (show 0 ≤ (n:ℝ)+1+1 by positivity)
      linarith
    · have hn' : (98:ℝ) ≤ n := by exact_mod_cast (show 98 ≤ n by omega)
      have hstep : ((n:ℝ)+1+1)*(99/100) ≤ (n:ℝ)+1 := by linarith
      rw [Nat.cast_succ, pow_succ]
      nlinarith only [mul_le_mul_of_nonneg_right hstep
        (show 0 ≤ (99/100:ℝ)^n by positivity), ih]

theorem geometric_le_cubic (M : ℕ) (hM : 0 < M) :
    (99/100:ℝ)^M ≤ (297:ℝ)^3*(1/(M:ℝ))^3 := by
  let n := M/3
  have hlo : n*3 ≤ M := by dsimp [n]; omega
  have hhi : M ≤ 3*(n+1) := by dsimp [n]; omega
  have hc : (M:ℝ) ≤ 3*((n:ℝ)+1) := by exact_mod_cast hhi
  have hMp : 0 < (M:ℝ) := by exact_mod_cast hM
  have hp := pow_le_pow_of_le_one (by norm_num : (0:ℝ) ≤ 99/100)
    (by norm_num : (99/100:ℝ) ≤ 1) hlo
  rw [pow_mul] at hp
  have hlin : (99/100:ℝ)^n ≤ 297/(M:ℝ) := by
    apply (le_div_iff₀ hMp).2
    nlinarith only [nat_mul_decay n,
      mul_le_mul_of_nonneg_right hc (show 0 ≤ (99/100:ℝ)^n by positivity)]
  calc
    _ ≤ ((99/100:ℝ)^n)^3 := hp
    _ ≤ (297/(M:ℝ))^3 := pow_le_pow_left₀ (by positivity) hlin 3
    _ = _ := by simp [div_pow, div_eq_mul_inv]

/-- Cubic remainder for the finite A115 adjacent cofactor, with its three
length-M powers and exact central responses. The Bool records the parity of M. -/
theorem finite_cofactor_cubic_error (odd : Bool) (M h k r : ℕ) (s α : ℝ)
    (hM : 1000 ≤ M) (hpar : M = 2*h + if odd then 1 else 0)
    (hk : k+(r-1) = h) (hrmin : 4 ≤ r) (hrmax : r ≤ 19)
    (hs : 129/1000 ≤ s) (hsmax : s ≤ 133/1000)
    (hα : 8 ≤ α) (hαmax : α ≤ 45) :
    let x : ℝ := 1/(M:ℝ)
    let q : ℝ := (k:ℝ)*x
    let τ := s*(1+2*α*x)
    let β : ℝ := 1/8
    let u := τ^h
    let K := β^k/u
    let W := s^k/u
    let T := τ^k/u
    let U := exactResponse odd h M β τ (2/1875)
    let V := exactResponse odd h M s τ (-2/1875)
    let E := fullCofactor x q u β s τ K W T U V (β^M) (s^M) (τ^M)
    let E' := fullCofactor x (q+x) u β s τ (β*K) (s*W) (τ*T) U V
      (β^M) (s^M) (τ^M)
    |(E-E'/τ)/(u*τ^k) -
       x*lambda s α β (1/1875) (parityFactor odd s) ((1/s)^(r-1)) (Real.exp (-α)) -
       x^2*xiPublished s α (Real.exp (-α)) odd r| ≤ 10^11*((8:ℝ)^18)^2*x^3 := by
  intro x q τ β u K W T U V E E'
  let σ : ℝ := if odd then 1/2 else 0
  let b := σ+(r:ℝ)-1
  let z := (1/s)^(r-1)
  let p := fun t : ℝ => Real.exp ((-1/(2*x)+t)*Real.log (1+2*α*x))
  let U₀ := parityFactor odd τ*(β/τ+2/1875)
  let V₀ := parityFactor odd τ*(s/τ-2/1875)-parityFactor odd s*(s/τ)^h
  have hlo : 2*h ≤ M := by cases odd <;> simp at hpar <;> omega
  have hhi : M ≤ 2*h+1 := by cases odd <;> simp at hpar <;> omega
  have hh : 2 ≤ h := by omega
  have hMr : (1000:ℝ) ≤ M := by exact_mod_cast hM
  have hMp : 0 < (M:ℝ) := by linarith
  have hx : 0 < x := by dsimp [x]; positivity
  have hxmax : x ≤ 1/1000 := by
    dsimp [x]
    exact div_le_div_of_nonneg_left zero_le_one (by norm_num) hMr
  have hMx : (M:ℝ)*x = 1 := by dsimp [x]; field_simp [hMp.ne']
  have hq0 : 0 ≤ q := by dsimp [q]; positivity
  have hq1 : q ≤ 1 := by
    have hc : (k:ℝ) ≤ M := by exact_mod_cast (show k ≤ M by omega)
    dsimp [q]
    exact (mul_le_mul_of_nonneg_right hc hx.le).trans_eq hMx
  have hspos : 0 < s := by linarith
  have hα0 : 0 ≤ α := by linarith
  have htBase : 0 < 1+2*α*x := by positivity
  have hst : s ≤ τ := by dsimp [τ]; nlinarith [mul_nonneg hspos.le (mul_nonneg hα0 hx.le)]
  have htpos : 0 < τ := hspos.trans_le hst
  have htmax : τ ≤ 3/20 := by
    have hp := (mul_le_mul_of_nonneg_right hαmax hx.le).trans
      (mul_le_mul_of_nonneg_left hxmax (by norm_num : (0:ℝ) ≤ 45))
    dsimp [τ]
    have hb : 1+2*α*x ≤ (109:ℝ)/100 := by linarith
    linarith [mul_le_mul hsmax hb htBase.le (by norm_num : (0:ℝ) ≤ 133/1000)]
  have hparR : (M:ℝ) = 2*((h:ℝ)+σ) := by
    cases odd
    · simp at hpar
      have hm : (M:ℝ) = 2*(h:ℝ) := by exact_mod_cast hpar
      change (M:ℝ) = 2*((h:ℝ)+0)
      linarith
    · simp at hpar
      have hm : (M:ℝ) = 2*(h:ℝ)+1 := by exact_mod_cast hpar
      change (M:ℝ) = 2*((h:ℝ)+1/2)
      linarith
  have hkR : (k:ℝ)+(r:ℝ)-1 = h := by
    have hn : 1 ≤ r := by omega
    have hv : (k:ℝ)+((r-1:ℕ):ℝ) = h := by exact_mod_cast hk
    rw [Nat.cast_sub hn] at hv
    norm_num at hv
    linarith
  have hInv : 1/(2*x) = (M:ℝ)/2 := by
    apply (div_eq_iff (by positivity)).2
    nlinarith only [hMx]
  have hqEq : q = 1/2-b*x := by dsimp [q, b]; nlinarith only [congrArg (fun v : ℝ => v*x) hparR, congrArg (fun v : ℝ => v*x) hkR, hMx]
  have hbase : s/τ = 1/(1+2*α*x) := by dsimp [τ]; field_simp [hspos.ne', htBase.ne']
  have hph : p σ = (s/τ)^h := by
    dsimp [p]
    rw [neg_div, hInv, show -((M:ℝ)/2)+σ = -(h:ℝ) by linarith, hbase]
    exact exp_neg_nat_log _ _ htBase
  have hpk : p b = (s/τ)^k := by
    dsimp [p]
    rw [neg_div, hInv, show -((M:ℝ)/2)+b = -(k:ℝ) by dsimp [b]; linarith, hbase]
    exact exp_neg_nat_log _ _ htBase
  have hu : 0 < u := by dsimp [u]; positivity
  have hT : 0 < T := by dsimp [T]; positivity
  have hW : W = z*p σ := by
    rw [hph]
    exact contact_ratio_factorization s τ k h r hspos.ne' htpos.ne' hk
  have hWT : W/T = p b := by
    rw [hpk]
    dsimp [W,T]
    rw [div_pow]
    field_simp [hu.ne', htpos.ne']
  have hcore : coreTau x q s τ W T U₀ V₀/(2*τ*T) =
      x*collisionBracket x s α β (1/1875) (parityFactor odd τ)
        (parityFactor odd s) z b (p σ) (p b) := by
    calc
      _ = collisionCore x q s τ W (W/T) U₀ V₀ := by
        unfold coreTau collisionCore
        field_simp [htpos.ne', hT.ne']
        ring
      _ = _ := by
        have hU₀ : U₀ = parityFactor odd τ*(β/τ+2*(1/1875)) := by
          dsimp [U₀]
          ring
        have hV₀ : V₀ = parityFactor odd τ*(s/τ-2*(1/1875))-
            parityFactor odd s*p σ := by
          dsimp only [V₀]
          rw [hph]
          ring
        rw [hqEq, hWT, hW, hU₀, hV₀]
        exact exact_collision_x_factor x s α β (1/1875)
          (parityFactor odd τ) (parityFactor odd s) z b (p σ) (p b) htpos.ne'
  have hnorm : (τ*E-E')/(τ*u^2*T) = (E-E'/τ)/(u*τ^k) := by
    dsimp [T]
    field_simp [hu.ne', htpos.ne']
    ring
  have hg := source_geometric_bound odd x q s τ M h k r hx.le hxmax hq0 hq1 hs hst
    htmax hh hrmax hk hlo hhi
  change |(τ*E-E')/(τ*u^2*T)-coreTau x q s τ W T U₀ V₀/(2*τ*T)| ≤ _ at hg
  rw [hnorm, hcore] at hg
  have hj := reduced_cofactor_error odd x s α r hx hxmax hs hsmax hα hαmax hrmin hrmax
  let c := x*collisionBracket x s α β (1/1875) (parityFactor odd τ)
    (parityFactor odd s) z b (p σ) (p b)
  let L := x*lambda s α β (1/1875) (parityFactor odd s) z (Real.exp (-α))
  let Q := x^2*xiPublished s α (Real.exp (-α)) odd r
  let N := (E-E'/τ)/(u*τ^k)
  change |N-c| ≤ _ at hg
  change |c-L-Q| ≤ _ at hj
  change |N-L-Q| ≤ _
  rw [show N-L-Q = (N-c)+(c-L-Q) by ring]
  refine (abs_add_le _ _).trans ((add_le_add hg hj).trans ?_)
  have hp := geometric_le_cubic M (by omega)
  have hgeom := mul_le_mul_of_nonneg_left hp
    (show 0 ≤ 728*((8:ℝ)^18)^2 by positivity)
  have hconst : 728*((8:ℝ)^18)^2*297^3+((140921/20)*(7*8^18+51)+10^10) ≤
      10^11*((8:ℝ)^18)^2 := by norm_num
  change 728*((8:ℝ)^18)^2*(99/100:ℝ)^M ≤
    728*((8:ℝ)^18)^2*(297^3*x^3) at hgeom
  nlinarith only [hgeom, mul_le_mul_of_nonneg_right hconst (show 0 ≤ x^3 by positivity)]

end PrecategoryFormal.A118FiniteCofactorRemainder
