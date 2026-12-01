import PrecategoryFormal.A115FinitePowerGeometricBound

set_option autoImplicit false
set_option warningAsError true

namespace PrecategoryFormal.A115CentralResponseBounds

open PrecategoryFormal.A115FinitePowerGeometricBound

noncomputable def centralDenominator (h : ℕ) (t : ℝ) : ℝ :=
  t-(h:ℝ)*t^h+((h:ℝ)-1)*t^(h+1)

theorem small_base_power (t ρ : ℝ) (M h : ℕ)
    (ht : 0 ≤ t) (htρ : t ≤ ρ^2) (hρ : 0 < ρ) (hρ1 : ρ ≤ 1) (hM : M ≤ 2*h+1) :
    t^h ≤ (1/ρ)*ρ^M := by
  have hh := pow_le_pow_left₀ ht htρ h
  rw [← pow_mul] at hh
  have hm := pow_le_pow_of_le_one hρ.le hρ1 hM
  rw [pow_succ] at hm
  have hm' : ρ^(2*h) ≤ ρ^M/ρ := (le_div_iff₀ hρ).2 hm
  exact hh.trans (by simpa [div_eq_mul_inv, mul_comm] using hm')

private theorem linear_le_two_pow (n : ℕ) : (n:ℝ)+1 ≤ 2^n := by
  induction n with
  | zero => norm_num
  | succ n ih =>
    rw [pow_succ, Nat.cast_succ]
    linarith [Nat.cast_nonneg (α := ℝ) n]

theorem weighted_tau_power (τ : ℝ) (M h : ℕ)
    (ht : 0 ≤ τ) (htmax : τ ≤ 3/20) (hM : 1 ≤ M) (hhi : M ≤ 2*h+1) :
    (M:ℝ)*τ^h ≤ (5/4)*(99/100:ℝ)^M := by
  have hu : τ^h ≤ (5/2)*(2/5:ℝ)^M := by
    convert small_base_power τ (2/5) M h ht (htmax.trans (by norm_num))
      (by norm_num) (by norm_num) hhi using 1; norm_num
  have hm : (M:ℝ)*(1/2:ℝ)^M ≤ 1/2 := by
    cases M with
    | zero => omega
    | succ n =>
      have h := mul_le_mul_of_nonneg_right (linear_le_two_pow n)
        (show 0 ≤ (1/2:ℝ)^(n+1) by positivity)
      rw [Nat.cast_succ]
      calc
        _ ≤ (2:ℝ)^n*(1/2:ℝ)^(n+1) := h
        _ = _ := by rw [pow_succ, ← mul_assoc, ← mul_pow]; norm_num
  have hρ : (2/5:ℝ)^M ≤ ((1/2)*(99/100):ℝ)^M :=
    pow_le_pow_left₀ (by norm_num) (by norm_num) M
  rw [mul_pow] at hρ
  calc
    _ ≤ (M:ℝ)*((5/2)*(2/5:ℝ)^M) := mul_le_mul_of_nonneg_left hu (by positivity)
    _ ≤ (M:ℝ)*((5/2)*((1/2:ℝ)^M*(99/100:ℝ)^M)) :=
      mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hρ (by norm_num)) (by positivity)
    _ ≤ _ := by
      nlinarith only [mul_le_mul_of_nonneg_right hm (show 0 ≤ (99/100:ℝ)^M by positivity)]

private theorem h_power_bound (t : ℝ) (n : ℕ) (ht : 0 ≤ t) (htmax : t ≤ 3/20) :
    ((n:ℝ)+2)*t^n ≤ 2 := by
  induction n with
  | zero => norm_num
  | succ n ih =>
    rw [pow_succ, Nat.cast_succ]
    have hnext : ((n:ℝ)+1+2)*t ≤ (n:ℝ)+2 := by
      nlinarith only [mul_le_mul_of_nonneg_left htmax
        (show 0 ≤ (n:ℝ)+1+2 by positivity), Nat.cast_nonneg (α := ℝ) n]
    nlinarith only [mul_le_mul_of_nonneg_right hnext (pow_nonneg ht n), ih]

theorem central_denominator_bounds (t : ℝ) (h : ℕ)
    (ht : 0 ≤ t) (htmax : t ≤ 3/20) (hh : 2 ≤ h) :
    (7/10)*t ≤ centralDenominator h t ∧ centralDenominator h t ≤ t := by
  have hh' : (2:ℝ) ≤ h := by exact_mod_cast hh
  have hp : (h:ℝ)*t^h ≤ (3/10)*t := by
    have heq : h-2+2 = h := by omega
    have heqr : ((h-2:ℕ):ℝ)+2 = h := by exact_mod_cast heq
    have hb := h_power_bound t (h-2) ht htmax
    rw [heqr] at hb
    have hpow : t^h = t^(h-2)*t^2 := by
      conv_lhs => rw [← heq]
      rw [pow_add]
    rw [hpow]
    nlinarith only [mul_le_mul_of_nonneg_right hb (sq_nonneg t),
      mul_le_mul_of_nonneg_right htmax ht]
  have hfactor : 0 ≤ (h:ℝ)-((h:ℝ)-1)*t := by
    nlinarith only [mul_le_mul_of_nonneg_left htmax (show 0 ≤ (h:ℝ)-1 by linarith), hh']
  unfold centralDenominator
  rw [pow_succ]
  constructor
  · nlinarith only [hp, mul_nonneg (show 0 ≤ (h:ℝ)-1 by linarith)
      (mul_nonneg (pow_nonneg ht h) ht)]
  · nlinarith only [mul_nonneg hfactor (pow_nonneg ht h)]

private theorem denominator_error (a τ : ℝ) (h : ℕ)
    (ha : 0 ≤ a) (hat : a ≤ τ) (ht : τ ≤ 3/20) (hh : 2 ≤ h) :
    |centralDenominator h a-a| ≤ (h:ℝ)*τ^h := by
  have hL := central_denominator_bounds a h ha (hat.trans ht) hh
  have hh' : (2:ℝ) ≤ h := by exact_mod_cast hh
  rw [abs_of_nonpos (sub_nonpos.mpr hL.2)]
  unfold centralDenominator
  nlinarith only [
    mul_le_mul_of_nonneg_left (pow_le_pow_left₀ ha hat h) (Nat.cast_nonneg (α := ℝ) h),
    mul_nonneg (show 0 ≤ (h:ℝ)-1 by linarith) (pow_nonneg ha (h+1))]

theorem central_ratio_error (a τ : ℝ) (h : ℕ)
    (ha : 0 ≤ a) (hat : a ≤ τ) (ht : 129/1000 ≤ τ)
    (htmax : τ ≤ 3/20) (hh : 2 ≤ h) :
    |centralDenominator h a/centralDenominator h τ-a/τ| ≤
      (20000/903)*(h:ℝ)*τ^h := by
  have htpos : 0 < τ := by linarith
  have hL := (central_denominator_bounds τ h htpos.le htmax hh).1
  have hLpos : 0 < centralDenominator h τ := by linarith
  have har : 0 ≤ a/τ := by positivity
  have har1 : a/τ ≤ 1 := (div_le_one htpos).mpr hat
  have hid : centralDenominator h a/centralDenominator h τ-a/τ =
      ((centralDenominator h a-a)-(a/τ)*(centralDenominator h τ-τ))/centralDenominator h τ := by
    field_simp [htpos.ne', hLpos.ne']; ring
  rw [hid, abs_div, abs_of_nonneg hLpos.le]
  apply (div_le_iff₀ hLpos).2
  have hprod : |(a/τ)*(centralDenominator h τ-τ)| ≤ (h:ℝ)*τ^h := by
    rw [abs_mul, abs_of_nonneg har]
    simpa using mul_le_mul har1 (denominator_error τ τ h htpos.le le_rfl htmax hh)
      (abs_nonneg _) zero_le_one
  have hnum := (abs_sub _ _).trans
    (add_le_add (denominator_error a τ h ha hat htmax hh) hprod)
  have hD : (903:ℝ)/10000 ≤ centralDenominator h τ := by linarith
  nlinarith only [hnum, mul_le_mul_of_nonneg_left hD
    (show 0 ≤ (20000/903:ℝ)*(h:ℝ)*τ^h by positivity)]

noncomputable def parityFactor (odd : Bool) (a : ℝ) : ℝ :=
  if odd then (1+a)/2 else 1

noncomputable def exactResponse (odd : Bool) (h M : ℕ) (a τ d : ℝ) : ℝ :=
  parityFactor odd τ*(centralDenominator h a / centralDenominator h τ + d) -
    parityFactor odd a*(a/τ)^h + a^M/(2*τ^h)

private theorem parity_bounds (odd : Bool) (a : ℝ) (ha : 0 ≤ a) (ha1 : a ≤ 1) :
    0 ≤ parityFactor odd a ∧ parityFactor odd a ≤ 1 := by
  cases odd
  · norm_num [parityFactor]
  · simp only [parityFactor, if_true]
    constructor <;> linarith

theorem exact_response_bounds (odd : Bool) (h M : ℕ) (a τ d : ℝ)
    (ha : 0 ≤ a) (hat : a ≤ τ) (ht : 129/1000 ≤ τ) (htmax : τ ≤ 3/20)
    (hh : 2 ≤ h) (hlo : 2*h ≤ M) (hhi : M ≤ 2*h+1) (hd : |d| ≤ 2/1875) :
    |exactResponse odd h M a τ d| ≤ 3 ∧
    |exactResponse odd h M a τ d -
      (parityFactor odd τ*(a/τ+d)-parityFactor odd a*(a/τ)^h)| ≤
      (12500/903+50/99)*(99/100:ℝ)^M := by
  have htpos : 0 < τ := by linarith
  have ht1 : τ ≤ 1 := by linarith
  have hparτ := parity_bounds odd τ htpos.le ht1
  have hpara := parity_bounds odd a ha (hat.trans ht1)
  have hp := finite_power_inputs τ a M h htpos htmax ha hat hlo hhi
  have hdL := central_denominator_bounds a h ha (hat.trans htmax) hh
  have hdT := central_denominator_bounds τ h htpos.le htmax hh
  have hdtpos : 0 < centralDenominator h τ := by linarith [hdT.1]
  have hratio : |centralDenominator h a / centralDenominator h τ| ≤ 10/7 := by
    rw [abs_of_nonneg (div_nonneg (by linarith [hdL.1]) hdtpos.le)]
    apply (div_le_iff₀ hdtpos).2
    linarith [hdL.2, hdT.1]
  have hpow : |(a/τ)^h| ≤ 1 := by
    have hn : 0 ≤ a/τ := by positivity
    have h1 : a/τ ≤ 1 := (div_le_one htpos).mpr hat
    simpa [abs_of_nonneg (pow_nonneg hn h)] using pow_le_pow_left₀ hn h1 h
  have htail0 : 0 ≤ a^M/(2*τ^h) := by positivity
  have htail : |a^M/(2*τ^h)| ≤ τ^h/2 := by
    rw [abs_of_nonneg htail0]
    apply (div_le_iff₀ (by positivity)).2
    nlinarith only [hp.2.2.1]
  have hratioErr := central_ratio_error a τ h ha hat ht htmax hh
  have hcast : 2*(h:ℝ) ≤ (M:ℝ) := by exact_mod_cast hlo
  have hM : 1 ≤ M := by omega
  have hMpow := weighted_tau_power τ M h htpos.le htmax hM hhi
  have hratioDecay : |centralDenominator h a/centralDenominator h τ-a/τ| ≤
      (12500/903)*(99/100:ℝ)^M := by
    refine hratioErr.trans ?_
    nlinarith only [mul_le_mul_of_nonneg_right hcast (pow_nonneg htpos.le h), hMpow]
  constructor
  · unfold exactResponse
    have hm : |parityFactor odd τ*(centralDenominator h a/centralDenominator h τ+d)| ≤
        10/7+2/1875 := by
      rw [abs_mul, abs_of_nonneg hparτ.1]
      simpa using mul_le_mul hparτ.2 ((abs_add_le _ _).trans (add_le_add hratio hd))
        (abs_nonneg _) zero_le_one
    have hn : |parityFactor odd a*(a/τ)^h| ≤ 1 := by
      rw [abs_mul, abs_of_nonneg hpara.1]
      simpa using mul_le_mul hpara.2 hpow (abs_nonneg _) zero_le_one
    have hsub : |parityFactor odd τ*(centralDenominator h a/centralDenominator h τ+d)-
        parityFactor odd a*(a/τ)^h| ≤ (10/7+2/1875)+1 :=
      (abs_sub _ _).trans (add_le_add hm hn)
    exact (abs_add_le _ _).trans ((add_le_add hsub htail).trans (by linarith [hp.2.1]))
  · have heq : exactResponse odd h M a τ d -
        (parityFactor odd τ*(a/τ+d)-parityFactor odd a*(a/τ)^h) =
        parityFactor odd τ*(centralDenominator h a/centralDenominator h τ-a/τ) +
        a^M/(2*τ^h) := by unfold exactResponse; ring
    rw [heq]
    have hm : |parityFactor odd τ*(centralDenominator h a/centralDenominator h τ-a/τ)| ≤
        (12500/903)*(99/100:ℝ)^M := by
      rw [abs_mul, abs_of_nonneg hparτ.1]
      simpa using mul_le_mul hparτ.2 hratioDecay (abs_nonneg _) zero_le_one
    exact (abs_add_le _ _).trans ((add_le_add hm htail).trans (by linarith [hp.2.2.2]))

theorem source_response_bounds (odd : Bool) (h M : ℕ) (s τ : ℝ)
    (hs : 129/1000 ≤ s) (hst : s ≤ τ) (htmax : τ ≤ 3/20)
    (hh : 2 ≤ h) (hlo : 2*h ≤ M) (hhi : M ≤ 2*h+1) :
    let β : ℝ := 1/8
    let d : ℝ := 2/1875
    let U := exactResponse odd h M β τ d
    let V := exactResponse odd h M s τ (-d)
    let U₀ := parityFactor odd τ*(β/τ+d)
    let V₀ := parityFactor odd τ*(s/τ-d)-parityFactor odd s*(s/τ)^h
    |U| ≤ 3 ∧ |V| ≤ 3 ∧ |U-U₀| ≤ 16*(99/100:ℝ)^M ∧
      |V-V₀| ≤ 15*(99/100:ℝ)^M := by
  intro β d U V U₀ V₀
  have hs0 : 0 ≤ s := by linarith
  have ht := hs.trans hst
  have htpos : 0 < τ := by linarith
  have hb0 : 0 ≤ β := by norm_num [β]
  have hbt : β ≤ τ := by dsimp [β]; linarith
  have hU := exact_response_bounds odd h M β τ d hb0 hbt ht htmax hh hlo hhi (by norm_num [d])
  have hV := exact_response_bounds odd h M s τ (-d) hs0 hst ht htmax hh hlo hhi (by norm_num [d])
  have hρ : 0 ≤ (99/100:ℝ)^M := by positivity
  have hbase : (β/τ)^h ≤ (100/99)*(99/100:ℝ)^M := by
    have hbound : β/τ ≤ (99/100:ℝ)^2 := by
      apply (div_le_iff₀ htpos).2
      dsimp [β]
      linarith
    convert small_base_power (β/τ) (99/100) M h (by positivity) hbound
      (by norm_num) (by norm_num) hhi using 1; norm_num
  refine ⟨hU.1, hV.1, ?_, ?_⟩
  · let m := parityFactor odd β*(β/τ)^h
    have hm : |m| ≤ (100/99)*(99/100:ℝ)^M := by
      have hpar := parity_bounds odd β hb0 (by norm_num [β])
      have hp : 0 ≤ (β/τ)^h := by positivity
      unfold m
      rw [abs_of_nonneg (mul_nonneg hpar.1 hp)]
      simpa using mul_le_mul hpar.2 hbase hp zero_le_one
    have heq : U-U₀ = (U-(U₀-m))-m := by ring
    rw [heq]
    exact (abs_sub _ _).trans ((add_le_add hU.2 hm).trans (by linarith))
  · exact hV.2.trans (by linarith)

theorem contact_ratio_factorization (a τ : ℝ) (k h r : ℕ)
    (ha : a ≠ 0) (ht : τ ≠ 0) (hk : k+(r-1) = h) :
    a^k/τ^h = (1/a)^(r-1)*(a/τ)^h := by
  rw [one_div, inv_pow, div_pow, ← hk, pow_add a]
  rw [hk]
  field_simp [ha, ht]

theorem source_contact_ratio_bounds (s τ : ℝ) (M h k r : ℕ)
    (hs : 129/1000 ≤ s) (hst : s ≤ τ) (htmax : τ ≤ 3/20)
    (hr : r ≤ 19) (hk : k+(r-1) = h) (hhi : M ≤ 2*h+1) :
    let H : ℝ := 8^18
    let K := (1/8:ℝ)^k/τ^h
    let W := s^k/τ^h
    let T := τ^k/τ^h
    0 ≤ K ∧ K ≤ H ∧ K ≤ H*(100/99)*(99/100:ℝ)^M ∧
      0 ≤ W ∧ W ≤ H ∧ 1 ≤ T ∧ T ≤ H := by
  intro H K W T
  have hspos : 0 < s := by linarith
  have htpos : 0 < τ := hspos.trans_le hst
  have hpow (a : ℝ) (ha : 1/8 ≤ a) (ha1 : a ≤ 1) :
      1 ≤ (1/a)^(r-1) ∧ (1/a)^(r-1) ≤ H := by
    have hap : 0 < a := by linarith
    have hlo : 1 ≤ 1/a := (le_div_iff₀ hap).2 (by linarith)
    have hmax : 1/a ≤ 8 := (div_le_iff₀ hap).2 (by linarith)
    constructor
    · simpa using pow_le_pow_left₀ zero_le_one hlo (r-1)
    · exact (pow_le_pow_left₀ (by positivity) hmax (r-1)).trans
        (pow_le_pow_right₀ (by norm_num) (show r-1 ≤ 18 by omega))
  have hbdec : ((1/8:ℝ)/τ)^h ≤ (100/99)*(99/100:ℝ)^M := by
    have hbound : (1/8:ℝ)/τ ≤ (99/100:ℝ)^2 := by
      apply (div_le_iff₀ htpos).2
      linarith [hs.trans hst]
    convert small_base_power ((1/8)/τ) (99/100) M h (by positivity) hbound
      (by norm_num) (by norm_num) hhi using 1; norm_num
  have hK : K = (1/(1/8):ℝ)^(r-1)*((1/8:ℝ)/τ)^h :=
    contact_ratio_factorization _ _ k h r (by norm_num) htpos.ne' hk
  have hW : W = (1/s)^(r-1)*(s/τ)^h :=
    contact_ratio_factorization _ _ k h r hspos.ne' htpos.ne' hk
  have hT : T = (1/τ)^(r-1) := by
    dsimp [T]
    rw [contact_ratio_factorization τ τ k h r htpos.ne' htpos.ne' hk]
    simp [htpos.ne']
  have hkcoef := (hpow (1/8) le_rfl (by norm_num)).2
  have hwcoef := (hpow s (by linarith) (by linarith)).2
  have hb1 : ((1/8:ℝ)/τ)^h ≤ 1 := by
    simpa using pow_le_pow_left₀ (by positivity : 0 ≤ (1/8:ℝ)/τ)
      ((div_le_one htpos).mpr (by linarith [hs.trans hst])) h
  have hs1 : (s/τ)^h ≤ 1 := by
    simpa using pow_le_pow_left₀ (by positivity : 0 ≤ s/τ) ((div_le_one htpos).mpr hst) h
  refine ⟨by dsimp [K]; positivity, ?_, ?_, by dsimp [W]; positivity, ?_, ?_⟩
  · rw [hK]
    simpa using mul_le_mul hkcoef hb1 (by positivity) (show 0 ≤ H by positivity)
  · rw [hK]
    have h := mul_le_mul hkcoef hbdec (by positivity) (show 0 ≤ H by positivity)
    nlinarith only [h]
  · rw [hW]
    simpa using mul_le_mul hwcoef hs1 (by positivity) (show 0 ≤ H by positivity)
  · rw [hT]
    exact hpow τ (by linarith [hs.trans hst]) (by linarith)

open PrecategoryFormal.A115FullPowerTail (fullCofactor)
open PrecategoryFormal.A115CofactorReducedCore (reducedCofactor coreTau)

/-- Geometric error of the full finite polynomial cofactor with the original responses
and all three length-M powers substituted. The scale and index bounds remain explicit. -/
theorem source_geometric_bound (odd : Bool) (x q s τ : ℝ) (M h k r : ℕ)
    (hx : 0 ≤ x) (hxmax : x ≤ 1/1000) (hq : 0 ≤ q) (hqmax : q ≤ 1)
    (hs : 129/1000 ≤ s) (hst : s ≤ τ) (htmax : τ ≤ 3/20)
    (hh : 2 ≤ h) (hr : r ≤ 19) (hk : k+(r-1) = h)
    (hlo : 2*h ≤ M) (hhi : M ≤ 2*h+1) :
    let β : ℝ := 1/8
    let d : ℝ := 2/1875
    let u := τ^h
    let K := β^k/u
    let W := s^k/u
    let T := τ^k/u
    let U := exactResponse odd h M β τ d
    let V := exactResponse odd h M s τ (-d)
    let U₀ := parityFactor odd τ*(β/τ+d)
    let V₀ := parityFactor odd τ*(s/τ-d)-parityFactor odd s*(s/τ)^h
    |(τ*fullCofactor x q u β s τ K W T U V (β^M) (s^M) (τ^M) -
      fullCofactor x (q+x) u β s τ (β*K) (s*W) (τ*T) U V (β^M) (s^M) (τ^M)) /
      (τ*u^2*T) - coreTau x q s τ W T U₀ V₀/(2*τ*T)| ≤
      728*((8:ℝ)^18)^2*(99/100:ℝ)^M := by
  intro β d u K W T U V U₀ V₀
  let H : ℝ := 8^18
  let R : ℝ := (99/100)^M
  have htpos : 0 < τ := by linarith
  have ht : 1/8 ≤ τ := by linarith
  have ht1 : τ ≤ 1 := by linarith
  have hs0 : 0 ≤ s := by linarith
  have hs1 : s ≤ 1 := hst.trans ht1
  have hβ0 : 0 ≤ β := by norm_num [β]
  have hβ1 : β ≤ 1 := by norm_num [β]
  have hβt : β ≤ τ := ht
  have hH : 1 ≤ H := by norm_num [H]
  have hR : 0 ≤ R := by unfold R; positivity
  obtain ⟨hu, hu1, hvb, hgeom⟩ := finite_power_inputs τ β M h
    htpos htmax hβ0 hβt hlo hhi
  have hvs := (finite_power_inputs τ s M h htpos htmax hs0 hst hlo hhi).2.2.1
  have hvt := (finite_power_inputs τ τ M h htpos htmax htpos.le le_rfl hlo hhi).2.2.1
  obtain ⟨hk0, hkb, hkg, hw0, hwb, htlo, hthi⟩ :=
    source_contact_ratio_bounds s τ M h k r hs hst htmax hr hk hhi
  obtain ⟨hU, hV, hUdiff, hVdiff⟩ := source_response_bounds odd h M s τ hs hst htmax hh hlo hhi
  have hkabs : |K| ≤ H := by rwa [abs_of_nonneg hk0]
  have hkgabs : |K| ≤ H*(100/99)*R := by rwa [abs_of_nonneg hk0]
  have hwabs : |W| ≤ H := by rwa [abs_of_nonneg hw0]
  have hG : |(s-τ)*(s-1)*(q-1)+x*(s*s-2*s+τ)| ≤ 2 := by
    have hsτ : |s-τ| ≤ 1 := by rw [abs_le]; constructor <;> linarith
    have hsone : |s-1| ≤ 1 := by rw [abs_le]; constructor <;> linarith
    have hqone : |q-1| ≤ 1 := by rw [abs_le]; constructor <;> linarith
    have hsprod : |s*s| ≤ 1 := by
      rw [abs_of_nonneg (mul_nonneg hs0 hs0)]
      simpa using mul_le_mul hs1 hs1 hs0 zero_le_one
    have hquad : |s*s-2*s+τ| ≤ 4 := by
      rw [abs_le] at hsprod ⊢
      constructor <;> linarith [hsprod.1, hsprod.2]
    have ha : |(s-τ)*(s-1)*(q-1)| ≤ 1 := by
      rw [abs_mul, abs_mul]
      have h := mul_le_mul (mul_le_mul hsτ hsone (abs_nonneg _) zero_le_one)
        hqone (abs_nonneg _) (show (0:ℝ) ≤ 1*1 by norm_num)
      simpa using h
    have hb : |x*(s*s-2*s+τ)| ≤ 4/1000 := by
      rw [abs_mul, abs_of_nonneg hx]
      have h := mul_le_mul hxmax hquad (abs_nonneg _) (by norm_num : (0:ℝ) ≤ 1/1000)
      linarith
    exact (abs_add_le _ _).trans ((add_le_add ha hb).trans (by norm_num))
  have hf := normalized_full_power_bound x q u β s τ K W T U V (β^M) (s^M) (τ^M)
    H R hx hxmax hq hqmax hβ0 hβ1 hs0 hs1 ht ht1 hu hu1 hgeom hH hkabs hwabs
    htlo hthi hU hV (by positivity) hvb (by positivity) hvs (by positivity) hvt
  have ha := normalized_auxiliary_bound x q u β s τ K W T U V H R hx hxmax hq hqmax
    hβ0 hβ1 hs0 hs1 ht ht1 hu hgeom hH hkabs hkgabs hwabs htlo hthi hU hV
  have hc := normalized_central_replacement x q s τ W T U V U₀ V₀ H R hx hxmax ht ht1
    htlo hH hwabs hR (hUdiff.trans (by linarith)) (hVdiff.trans (by linarith)) hG
  let full := (τ*fullCofactor x q u β s τ K W T U V (β^M) (s^M) (τ^M) -
      fullCofactor x (q+x) u β s τ (β*K) (s*W) (τ*T) U V (β^M) (s^M) (τ^M))/(τ*u^2*T)
  let aux := (τ*reducedCofactor x q u β s τ K W T U V -
      reducedCofactor x (q+x) u β s τ (β*K) (s*W) (τ*T) U V)/(τ*u^2*T)
  have hd : |full-aux| ≤ 200*H^2*R := by
    dsimp only [full, aux]
    rw [← sub_div, abs_div, abs_of_nonneg (by positivity : 0 ≤ τ*u^2*T)]
    dsimp only at hf
    rw [show τ*fullCofactor x q u β s τ K W T U V (β^M) (s^M) (τ^M) -
      fullCofactor x (q+x) u β s τ (β*K) (s*W) (τ*T) U V (β^M) (s^M) (τ^M) -
      (τ*reducedCofactor x q u β s τ K W T U V -
       reducedCofactor x (q+x) u β s τ (β*K) (s*W) (τ*T) U V) =
      τ*(fullCofactor x q u β s τ K W T U V (β^M) (s^M) (τ^M) -
         reducedCofactor x q u β s τ K W T U V) -
      (fullCofactor x (q+x) u β s τ (β*K) (s*W) (τ*T) U V (β^M) (s^M) (τ^M) -
       reducedCofactor x (q+x) u β s τ (β*K) (s*W) (τ*T) U V) by ring]
    exact hf
  exact aggregate_normalized_error full aux _ _ H R hd ha hc

end PrecategoryFormal.A115CentralResponseBounds
