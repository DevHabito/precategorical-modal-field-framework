import PrecategoryFormal.A115FinitePowerDecomposition

set_option autoImplicit false
set_option warningAsError true

namespace PrecategoryFormal.A115FinitePowerGeometricBound

open PrecategoryFormal.A115FinitePowerDecomposition
open PrecategoryFormal.A115FullPowerTail
open PrecategoryFormal.A115CofactorReducedCore

private theorem bmul {a b A B : ℝ} (ha : |a| ≤ A) (hb : |b| ≤ B) :
    |a*b| ≤ A*B := by
  rw [abs_mul]
  exact mul_le_mul ha hb (abs_nonneg _) ((abs_nonneg _).trans ha)

private theorem badd {a b A B : ℝ} (ha : |a| ≤ A) (hb : |b| ≤ B) :
    |a+b| ≤ A+B := (abs_add_le _ _).trans (add_le_add ha hb)

private theorem bsub {a b A B : ℝ} (ha : |a| ≤ A) (hb : |b| ≤ B) :
    |a-b| ≤ A+B := by simpa [sub_eq_add_neg] using badd ha (a := a) (b := -b) (by simpa using hb)

private theorem nonneg_abs {a A : ℝ} (h : 0 ≤ a) (hA : a ≤ A) : |a| ≤ A := by
  rwa [abs_of_nonneg h]

private theorem unit_sub {a b : ℝ} (ha : 0 ≤ a) (ha1 : a ≤ 1)
    (hb : 0 ≤ b) (hb1 : b ≤ 1) : |a-b| ≤ 1 := by
  rw [abs_le]
  constructor <;> linarith

theorem contact_bounds (x q a τ : ℝ)
    (hx : 0 ≤ x) (hx1 : x ≤ 1/1000) (hq : 0 ≤ q) (hq1 : q ≤ 1)
    (ha : 0 ≤ a) (ha1 : a ≤ 1) (ht : 0 ≤ τ) (ht1 : τ ≤ 1) :
    |contactP x q a τ| ≤ 2 ∧ |contactQ a τ| ≤ 1 := by
  have hA := unit_sub ha ha1 zero_le_one le_rfl
  have hB := unit_sub ha ha1 ht ht1
  have hQ : |(a-1)*(a-τ)| ≤ 1 := by simpa using bmul hA hB
  have haa : |a*a| ≤ 1 := by simpa using bmul (nonneg_abs ha ha1) (nonneg_abs ha ha1)
  have h2a : |2*a| ≤ 2 := by
    simpa using bmul (show |(2:ℝ)| ≤ 2 by norm_num) (nonneg_abs ha ha1)
  have hquad := badd (bsub haa h2a) (nonneg_abs ht ht1)
  have hl := bmul (nonneg_abs hq hq1) hQ
  have hr := bmul (nonneg_abs hx hx1) hquad
  constructor
  · unfold contactP
    rw [mul_assoc q]
    exact (badd hl hr).trans (by norm_num)
  · exact hQ

/-- Bound the exact correction with all three full-length powers present.
The size parameter R can be instantiated by the geometric envelope. -/
theorem normalized_full_power_bound
    (x q u β s τ K W T U V vb vs vt H R : ℝ)
    (hx : 0 ≤ x) (hx1 : x ≤ 1/1000) (hq : 0 ≤ q) (hq1 : q ≤ 1)
    (hβ : 0 ≤ β) (hβ1 : β ≤ 1) (hs : 0 ≤ s) (hs1 : s ≤ 1)
    (ht : 1/8 ≤ τ) (ht1 : τ ≤ 1)
    (hu : 0 < u) (hu1 : u ≤ 1) (hgeom : u ≤ (100/99)*R)
    (hH : 1 ≤ H) (hK : |K| ≤ H) (hW : |W| ≤ H)
    (hT : 1 ≤ T) (hTH : T ≤ H) (hU : |U| ≤ 3) (hV : |V| ≤ 3)
    (hvb : 0 ≤ vb) (hvb1 : vb ≤ u^2) (hvs : 0 ≤ vs) (hvs1 : vs ≤ u^2)
    (hvt : 0 ≤ vt) (hvt1 : vt ≤ u^2) :
    let difference :=
      τ*(fullCofactor x q u β s τ K W T U V vb vs vt -
         reducedCofactor x q u β s τ K W T U V) -
      (fullCofactor x (q+x) u β s τ (β*K) (s*W) (τ*T) U V vb vs vt -
       reducedCofactor x (q+x) u β s τ (β*K) (s*W) (τ*T) U V)
    |difference|/(τ*u^2*T) ≤ 200*H^2*R := by
  intro difference
  have ht0 : 0 ≤ τ := by linarith
  have htpos : 0 < τ := by linarith
  have hT0 : 0 ≤ T := by linarith
  have hH0 : 0 ≤ H := by linarith
  have hτ1 := unit_sub ht0 ht1 zero_le_one le_rfl
  have hτT : |τ*T| ≤ H := by simpa using bmul (nonneg_abs ht0 ht1) (nonneg_abs hT0 hTH)
  have hTτ : |T*τ| ≤ H := by simpa [mul_comm T τ] using hτT
  have hPc := contact_bounds x q β τ hx hx1 hq hq1 hβ hβ1 ht0 ht1
  have hPs := contact_bounds x q s τ hx hx1 hq hq1 hs hs1 ht0 ht1
  have htwo : |(2:ℝ)| ≤ 2 := by norm_num
  have hxa := nonneg_abs hx (le_refl x)
  have hvba := nonneg_abs hvb hvb1
  have hvsa := nonneg_abs hvs hvs1
  have hvta := nonneg_abs hvt hvt1
  have huu : u^2 ≤ u := by nlinarith [mul_le_mul_of_nonneg_left hu1 hu.le]
  have hu2 : u^2 ≤ 1 := huu.trans hu1
  have hC0 : |tailConstant x τ vb vs vt| ≤ 2*x*u^4 := by
    unfold tailConstant
    have hb := bmul (bmul (bmul hxa hτ1) hvta) (bsub hvsa hvba)
    exact hb.trans (by ring_nf; rfl)
  have hC1 : |tailLinear x q β s τ K W T U V vb vs vt| ≤ 19*H*u^2 := by
    unfold tailLinear
    have hβterm := bmul hvba (badd (bmul (bmul hτ1 hxa)
      (bsub (bmul htwo hV) hTτ)) (bmul hW hPs.1))
    have hsterm := bmul hvsa (bsub (bmul (bmul hτ1 hxa)
      (bsub hTτ (bmul htwo hU))) (bmul hK hPc.1))
    have htterm := bmul hvta (badd (badd (bmul hK (bsub (bmul htwo hPc.1) hPc.2))
      (bmul (bmul (bmul htwo hxa) hτ1) (bsub hU hV)))
      (bmul hW (bsub hPs.2 (bmul htwo hPs.1))))
    have hvcommon : vb*vt ≤ u^2 := by
      calc
        _ ≤ u^2*1 := mul_le_mul hvb1 (hvt1.trans hu2) hvt (sq_nonneg u)
        _ = _ := mul_one _
    have hscommon : vs*vt ≤ u^2 := by
      calc
        _ ≤ u^2*1 := mul_le_mul hvs1 (hvt1.trans hu2) hvt (sq_nonneg u)
        _ = _ := mul_one _
    have hmixβ := bmul (bmul (nonneg_abs (mul_nonneg hvb hvt) hvcommon) hW) hPs.1
    have hmixs := bmul (bmul (nonneg_abs (mul_nonneg hvs hvt) hscommon) hK) hPc.1
    refine (bsub (badd (badd (badd hβterm hsterm) htterm) hmixβ) hmixs).trans ?_
    have hsmall : 18*H+2*x*H+24*x ≤ 19*H := by
      nlinarith only [mul_le_mul_of_nonneg_right hx1 hH0, hx1, hH]
    nlinarith only [mul_le_mul_of_nonneg_right hsmall (sq_nonneg u)]
  have hC2 : |tailQuadratic x q β s τ K W T U V vb vs vt| ≤ 26*H^2*u^2 := by
    unfold tailQuadratic
    have hfirst := bmul (bmul (bmul (bmul htwo hTτ) hxa) hτ1)
      (bsub (bmul hvsa hU) (bmul hvba hV))
    have hsep := unit_sub hβ hβ1 hs hs1
    have hpsep := unit_sub (mul_nonneg hβ hs)
      (by simpa using mul_le_mul hβ1 hs1 hs zero_le_one) ht0 ht1
    have hmiddle := bmul (bmul (bmul hK hW) hsep) hpsep
    have hsecond := bmul hvta (bsub
      (badd (bmul (bmul (bmul htwo hK) hV) hPc.1) hmiddle)
      (bmul (bmul (bmul htwo hU) hW) hPs.1))
    rw [show 2*T*τ*x*(τ-1) = 2*(T*τ)*x*(τ-1) by ring]
    refine (badd hfirst hsecond).trans ?_
    have hsmall : H^2+(24+12*x)*H ≤ 26*H^2 := by
      nlinarith only [mul_le_mul_of_nonneg_right hx1 hH0,
        mul_nonneg hH0 (sub_nonneg.mpr hH), hH]
    nlinarith only [mul_le_mul_of_nonneg_right hsmall (sq_nonneg u)]
  have hEq : 2*difference = tailConstant x τ vb vs vt +
      u*tailLinear x q β s τ K W T U V vb vs vt +
      u^2*tailQuadratic x q β s τ K W T U V vb vs vt :=
    exact_full_power_correction x q u β s τ K W T U V vb vs vt
  have hsum := badd (badd hC0 (bmul (nonneg_abs hu.le (le_refl u)) hC1))
    (bmul (nonneg_abs (sq_nonneg u) (le_refl _)) hC2)
  rw [← hEq, abs_mul, abs_of_nonneg (by norm_num : (0:ℝ) ≤ 2)] at hsum
  let B := 2/1000+19*H+26*H^2
  have hB : 0 ≤ B := by dsimp [B]; positivity
  have hu4 : u^4 ≤ u^3 := by
    nlinarith only [mul_le_mul_of_nonneg_left hu1 (show 0 ≤ u^3 by positivity)]
  have hfinal : 2*|difference| ≤ B*u^3 := by
    refine hsum.trans ?_
    dsimp [B]
    nlinarith only [mul_le_mul hx1 hu4 (show 0 ≤ u^4 by positivity)
      (by norm_num : (0:ℝ) ≤ 1/1000), mul_le_mul_of_nonneg_left hu4
      (show 0 ≤ 26*H^2 by positivity)]
  have htT : (1:ℝ)/8 ≤ τ*T := by
    nlinarith only [mul_le_mul ht hT (by norm_num : (0:ℝ) ≤ 1) ht0]
  have hscale : |difference|/(τ*u^2*T) ≤ 4*B*u := by
    apply (div_le_iff₀ (by positivity)).2
    nlinarith only [hfinal, mul_le_mul_of_nonneg_right htT
      (show 0 ≤ 8*B*u^3 by positivity)]
  refine hscale.trans ((mul_le_mul_of_nonneg_left hgeom (by positivity)).trans ?_)
  have hR : 0 ≤ R := by linarith
  have hconst : 4*B*(100/99) ≤ 200*H^2 := by
    dsimp [B]
    nlinarith only [hH, mul_nonneg hH0 (sub_nonneg.mpr hH)]
  nlinarith only [mul_le_mul_of_nonneg_right hconst hR]

/-- Powers on both parities fit the hypotheses of the finite-power estimate. -/
theorem finite_power_inputs (τ a : ℝ) (M h : ℕ)
    (ht : 0 < τ) (htmax : τ ≤ 3/20) (ha : 0 ≤ a) (hat : a ≤ τ)
    (hlo : 2*h ≤ M) (hhi : M ≤ 2*h+1) :
    0 < τ^h ∧ τ^h ≤ 1 ∧ a^M ≤ (τ^h)^2 ∧
      τ^h ≤ (100/99)*(99/100:ℝ)^M := by
  have ht1 : τ ≤ 1 := by linarith
  refine ⟨pow_pos ht h, ?_, ?_, ?_⟩
  · simpa using pow_le_pow_left₀ ht.le ht1 h
  · calc
      a^M ≤ τ^M := pow_le_pow_left₀ ha hat M
      _ ≤ τ^(2*h) := pow_le_pow_of_le_one ht.le ht1 hlo
      _ = (τ^h)^2 := by rw [Nat.mul_comm, pow_mul]
  · have hr : (0:ℝ) ≤ 99/100 := by norm_num
    have hh : τ^h ≤ ((99/100:ℝ)^2)^h :=
      pow_le_pow_left₀ ht.le (htmax.trans (by norm_num)) h
    rw [← pow_mul] at hh
    have hm : (99/100:ℝ)^(2*h+1) ≤ (99/100:ℝ)^M :=
      pow_le_pow_of_le_one hr (by norm_num) hhi
    rw [pow_succ] at hm
    nlinarith only [hh, hm]

/-- The two explicit auxiliary corrections are controlled once the contact
ratios and central responses satisfy the indicated bounds. -/
theorem normalized_auxiliary_bound
    (x q u β s τ K W T U V H R : ℝ)
    (hx : 0 ≤ x) (hx1 : x ≤ 1/1000) (hq : 0 ≤ q) (hq1 : q ≤ 1)
    (hβ : 0 ≤ β) (hβ1 : β ≤ 1) (hs : 0 ≤ s) (hs1 : s ≤ 1)
    (ht : 1/8 ≤ τ) (ht1 : τ ≤ 1)
    (hu : 0 < u) (hgeom : u ≤ (100/99)*R) (hH : 1 ≤ H)
    (hK : |K| ≤ H) (hKg : |K| ≤ H*(100/99)*R) (hW : |W| ≤ H)
    (hT : 1 ≤ T) (hTH : T ≤ H) (hU : |U| ≤ 3) (hV : |V| ≤ 3) :
    |(τ*reducedCofactor x q u β s τ K W T U V -
        reducedCofactor x (q+x) u β s τ (β*K) (s*W) (τ*T) U V)/(τ*u^2*T) -
      coreTau x q s τ W T U V/(2*τ*T)| ≤ 47*H^2*R := by
  have ht0 : 0 ≤ τ := by linarith
  have htpos : 0 < τ := by linarith
  have hTpos : 0 < T := by linarith
  have hH0 : 0 ≤ H := by linarith
  have hR : 0 ≤ R := by linarith
  have hHsq : H ≤ H^2 := by nlinarith only [mul_nonneg hH0 (sub_nonneg.mpr hH)]
  have hτT : |τ*T| ≤ H := by
    simpa using bmul (nonneg_abs ht0 ht1) (nonneg_abs hTpos.le hTH)
  have hden : (1:ℝ)/4 ≤ 2*τ*T := by
    nlinarith only [mul_le_mul ht hT (by norm_num : (0:ℝ) ≤ 1) ht0]
  have hβQ := (contact_bounds x (1-q) β τ hx hx1 (by linarith) (by linarith)
    hβ hβ1 ht0 ht1).2
  have hsQ := (contact_bounds x (1-q) s τ hx hx1 (by linarith) (by linarith)
    hs hs1 ht0 ht1).2
  have hP : |(q-1)*(β-1)*(β-τ)+x*(β*β-2*β+τ)| ≤ 1+4*x := by
    have hh := unit_sub hq hq1 zero_le_one le_rfl
    have hqterm : |(q-1)*(β-1)*(β-τ)| ≤ 1 := by
      rw [mul_assoc]
      simpa [contactQ] using bmul hh hβQ
    have hb2 : |β*β| ≤ 1 := by simpa using bmul (nonneg_abs hβ hβ1) (nonneg_abs hβ hβ1)
    have h2b : |2*β| ≤ 2 := by
      simpa using bmul (show |(2:ℝ)| ≤ 2 by norm_num) (nonneg_abs hβ hβ1)
    have hquad : |β*β-2*β+τ| ≤ 4 :=
      (badd (bsub hb2 h2b) (nonneg_abs ht0 ht1)).trans (by norm_num)
    have he := badd hqterm (bmul (nonneg_abs hx (le_refl x)) hquad)
    linarith only [he]
  have hsep := unit_sub hs hs1 hβ hβ1
  have hpsep := unit_sub (mul_nonneg hβ hs)
    (by simpa using mul_le_mul hβ1 hs1 hs zero_le_one) ht0 ht1
  have hbBeta : |betaRemainderTau x q β s τ W T V| ≤ 9*H := by
    unfold betaRemainderTau
    rw [show -τ*T*(β-1)*(β-τ) = -(τ*T*contactQ β τ) by unfold contactQ; ring]
    have hhead : |-(τ*T*contactQ β τ)| ≤ H := by
      simpa only [abs_neg, mul_one] using bmul hτT hβQ
    have hmid := bmul (bmul (show |(2:ℝ)| ≤ 2 by norm_num) hV) hP
    have hlast := bmul (bmul hW hsep) hpsep
    exact (bsub (bsub hhead hmid) hlast).trans (by linarith)
  have hbeta : |K*betaRemainderTau x q β s τ W T V/(2*τ*T)| ≤ 40*H^2*R := by
    rw [abs_div, abs_of_nonneg (by positivity : 0 ≤ 2*τ*T)]
    apply (div_le_iff₀ (by positivity)).2
    have hnum := bmul hKg hbBeta
    have hprod := mul_le_mul_of_nonneg_left hden (show 0 ≤ 40*H^2*R by positivity)
    nlinarith only [hnum, hprod, show 0 ≤ H^2*R by positivity]
  let c := -K*V*contactQ β τ+U*W*contactQ s τ
  have hc : |c| ≤ 6*H := by
    have hneg : |-K| ≤ H := by simpa using hK
    exact (badd (bmul (bmul hneg hV) hβQ) (bmul (bmul hU hW) hsQ)).trans
      (by linarith)
  have hcubic : |u*c| ≤ 7*H^2*R := by
    have hnum := bmul (nonneg_abs hu.le hgeom) hc
    nlinarith only [hnum, mul_le_mul_of_nonneg_right hHsq hR, show 0 ≤ H*R by positivity]
  have hEq := exact_reduced_adjacent_core x q u β s τ K W T U V
  have hnorm :
      (τ*reducedCofactor x q u β s τ K W T U V -
        reducedCofactor x (q+x) u β s τ (β*K) (s*W) (τ*T) U V)/(τ*u^2*T) -
      coreTau x q s τ W T U V/(2*τ*T) =
        K*betaRemainderTau x q β s τ W T V/(2*τ*T)+u*c := by
    have hrewrite := congrArg (fun v : ℝ => v/(2*τ*u^2*T)) hEq
    have hcu : cubicRemainderTau β s τ K W T U V = 2*τ*T*c := by
      dsimp [cubicRemainderTau, c, contactQ]; ring
    rw [hcu] at hrewrite
    field_simp [htpos.ne', hu.ne', hTpos.ne'] at hrewrite ⊢
    linarith only [hrewrite]
  rw [hnorm]
  exact (badd hbeta hcubic).trans (by ring_nf; rfl)

/-- Transfer bounds on the central responses through the exact collision core. -/
theorem normalized_central_replacement
    (x q s τ W T U V U₀ V₀ H R : ℝ)
    (hx : 0 ≤ x) (hx1 : x ≤ 1/1000)
    (ht : 1/8 ≤ τ) (ht1 : τ ≤ 1) (hT : 1 ≤ T)
    (hH : 1 ≤ H) (hW : |W| ≤ H) (hR : 0 ≤ R)
    (hU : |U-U₀| ≤ 30*R) (hV : |V-V₀| ≤ 29*R)
    (hG : |(s-τ)*(s-1)*(q-1)+x*(s*s-2*s+τ)| ≤ 2) :
    |coreTau x q s τ W T U V/(2*τ*T) -
      coreTau x q s τ W T U₀ V₀/(2*τ*T)| ≤ 481*H^2*R := by
  have htpos : 0 < τ := by linarith
  have hTpos : 0 < T := by linarith
  let G := (s-τ)*(s-1)*(q-1)+x*(s*s-2*s+τ)
  have hden : (1:ℝ)/8 ≤ τ*T := by
    nlinarith only [mul_le_mul ht hT zero_le_one htpos.le]
  have hEq : coreTau x q s τ W T U V/(2*τ*T) -
      coreTau x q s τ W T U₀ V₀/(2*τ*T) =
      x*(1-τ)*((U-U₀)-(V-V₀)) + (U-U₀)*W*G/(τ*T) := by
    unfold coreTau G
    field_simp [htpos.ne', hTpos.ne']
    ring
  have hfirst := bmul (bmul (nonneg_abs hx hx1)
    (unit_sub zero_le_one le_rfl htpos.le ht1)) (bsub hU hV)
  have hsecond : |(U-U₀)*W*G/(τ*T)| ≤ 480*H*R := by
    rw [abs_div, abs_of_nonneg (by positivity : 0 ≤ τ*T)]
    apply (div_le_iff₀ (by positivity)).2
    have h := bmul (bmul hU hW) (show |G| ≤ 2 from hG)
    have hd := mul_le_mul_of_nonneg_left hden (show 0 ≤ 480*H*R by positivity)
    nlinarith only [h, hd]
  rw [hEq]
  refine (badd hfirst hsecond).trans ?_
  have hH0 : 0 ≤ H := by linarith
  have hHsq : H ≤ H^2 := by nlinarith only [mul_nonneg hH0 (sub_nonneg.mpr hH)]
  nlinarith only [mul_le_mul_of_nonneg_right hHsq hR, mul_le_mul_of_nonneg_right hH hR, hR]

/-- Sum the three verified estimates through the intermediate normalized cofactors. -/
theorem aggregate_normalized_error (full auxiliary exactCore reducedCore H R : ℝ)
    (hfull : |full-auxiliary| ≤ 200*H^2*R)
    (haux : |auxiliary-exactCore| ≤ 47*H^2*R)
    (hcentral : |exactCore-reducedCore| ≤ 481*H^2*R) :
    |full-reducedCore| ≤ 728*H^2*R := by
  rw [show full-reducedCore =
    (full-auxiliary)+(auxiliary-exactCore)+(exactCore-reducedCore) by ring]
  exact (badd (badd hfull haux) hcentral).trans (by ring_nf; rfl)

end PrecategoryFormal.A115FinitePowerGeometricBound
