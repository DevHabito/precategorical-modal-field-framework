import A119
import A119.Cutoff
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Tactic.LinearCombination

namespace A119
noncomputable section

def widthLog (s : ℝ) : ℝ := -Real.log s
def rightEdge (odd : Bool) (r : ℕ) (s : ℝ) : ℝ :=
  ((r : ℝ)+1+sigma odd)*widthLog s
def leftEdge (odd : Bool) (r : ℕ) (s : ℝ) : ℝ :=
  ((r : ℝ)+sigma odd)*widthLog s
def phase (odd : Bool) (r : ℕ) (s t : ℝ) : ℝ :=
  -aParity odd s * C s +
    Real.exp (-t) * criticalDen s t (aParity odd s) (s^((2 : ℤ) - (r : ℤ)))
def gain (odd : Bool) (s : ℝ) : ℝ := if odd then √s else 1

theorem log_window {s : ℝ} (hs0 : sLo ≤ s) (hs1 : s ≤ sHi) :
    2 < widthLog s ∧ widthLog s < 21/10 := by
  have hs : 0 < s := (show 0 < sLo by norm_num [sLo]).trans_le hs0
  have he2U : Real.exp 2 < 1000/133 := by
    rw [show (2 : ℝ) = 1+1 by norm_num, Real.exp_add]
    exact (mul_lt_mul Real.exp_one_lt_d9 Real.exp_one_lt_d9.le
      (Real.exp_pos 1) (by norm_num)).trans (by norm_num)
  have he2L : (73/10 : ℝ) < Real.exp 2 := by
    rw [show (2 : ℝ) = 1+1 by norm_num, Real.exp_add]
    exact (show (73/10 : ℝ) < (2.7182818283 : ℝ)*2.7182818283 by norm_num).trans
      (mul_lt_mul Real.exp_one_gt_d9 Real.exp_one_gt_d9.le (by norm_num) (Real.exp_pos 1).le)
  have he21L : (1000/129 : ℝ) < Real.exp (21/10) := by
    rw [show (21/10 : ℝ) = 2+1/10 by norm_num,Real.exp_add]
    have hl := Real.add_one_le_exp (1/10)
    have h := mul_le_mul (show (73/10 : ℝ) ≤ Real.exp 2 from he2L.le)
      hl (by norm_num) (Real.exp_pos 2).le
    norm_num at h
    linarith
  have hexU : Real.exp 2 * s < 1 := by
    have hh := mul_lt_mul_of_pos_right he2U hs
    unfold sHi at hs1
    linarith
  have hexL : 1 < Real.exp (21/10) * s := by
    have hh := mul_lt_mul_of_pos_right he21L hs
    unfold sLo at hs0
    linarith
  have h0 : s < Real.exp (-2) := by
    rw [Real.exp_neg, ← one_div, lt_div_iff₀ (Real.exp_pos _)]
    simpa only [mul_comm] using hexU
  have h1 : Real.exp (-(21/10)) < s := by
    rw [Real.exp_neg, ← one_div, div_lt_iff₀ (Real.exp_pos _)]
    simpa only [mul_comm] using hexL
  rw [← Real.exp_log hs, Real.exp_lt_exp] at h0 h1
  unfold widthLog
  constructor <;> linarith

private theorem edge_exp {odd : Bool} {r : ℕ} {s : ℝ} (hs : 0 < s) :
    Real.exp (-rightEdge odd r s) = s^(r+1)*gain odd s := by
  calc
    _ = Real.exp (Real.log s * (↑(r+1 : ℕ)+sigma odd)) := by
      congr 1
      unfold rightEdge widthLog
      push_cast
      ring
    _ = _ := by
      rw [← Real.rpow_def_of_pos hs, Real.rpow_add hs, Real.rpow_natCast]
      cases odd <;> simp [sigma,gain,Real.sqrt_eq_rpow]

private theorem edge_same {odd : Bool} {r : ℕ} {s : ℝ} (hs : 0 < s) :
    phase odd r s (rightEdge odd r s) =
      edge s (widthLog s) (aParity odd s) (sigma odd) (gain odd s) (r+1) := by
  have hp : s^(r+1) * s^((2 : ℤ)-(r : ℤ)) = s^(3 : ℕ) := by
    rw [← zpow_natCast s (r+1), ← zpow_add₀ hs.ne', ← zpow_natCast s 3]
    congr 1
    push_cast
    ring
  unfold phase
  rw [edge_exp hs]
  unfold criticalDen originalB edge rightEdge
  change _ = _
  have hB : beta/s+2*delta = B s := rfl
  rw [hB]
  push_cast
  linear_combination (gain odd s * ((r : ℝ)+1+sigma odd) * widthLog s) * hp

theorem deep_edge_pos {odd : Bool} {r : ℕ} {s : ℝ}
    (hr : (if odd then 20 else 13) ≤ r) (hs0 : sLo ≤ s) (hs1 : s ≤ sHi) :
    0 < phase odd r s (rightEdge odd r s) := by
  have hs := (show 0 < sLo by norm_num [sLo]).trans_le hs0
  have hL := log_window hs0 hs1
  rw [edge_same hs]
  cases odd with
  | false =>
    apply even_edge_pos _ hs0 hs1 hL.1.le hL.2.le
    simp only [Bool.false_eq_true, if_false] at hr
    omega
  | true =>
    have hm : 21 ≤ r+1 := by simp at hr; omega
    have hg0 : 359/1000 ≤ Real.sqrt s :=
      (Real.le_sqrt (by norm_num) hs.le).2
        ((show (359/1000 : ℝ)^2 ≤ sLo by norm_num [sLo]).trans hs0)
    have hg1 : Real.sqrt s ≤ 365/1000 :=
      Real.sqrt_le_iff.mpr ⟨by norm_num, hs1.trans (by norm_num [sHi])⟩
    exact odd_edge_pos hm hs0 hs1 hL.1.le hL.2.le hg0 hg1

private theorem phase_ge_right {odd : Bool} {r : ℕ} {s t : ℝ}
    (hr : 4 ≤ r) (hs0 : sLo ≤ s) (hs1 : s ≤ sHi)
    (ht : 1 ≤ t) (htr : t ≤ rightEdge odd r s) :
    phase odd r s (rightEdge odd r s) ≤ phase odd r s t := by
  let a := aParity odd s
  let A := a * (1 - originalB s)
  let D := s^((2 : ℤ) - (r : ℤ)) - a * originalB s
  let u := rightEdge odd r s
  have hs : 0 < s := (show 0 < sLo by norm_num [sLo]).trans_le hs0
  have hs' : s ≤ 1 := hs1.trans (by norm_num [sHi])
  have ha : 0 ≤ a := by
    cases odd with
    | false => norm_num [a,aParity]
    | true =>
      change 0 ≤ (1+s)/2
      positivity
  have ha1 : a ≤ 1 := by
    cases odd with
    | false => norm_num [a,aParity]
    | true => dsimp [a,aParity]; linarith
  have hB0 : 0 ≤ originalB s := by unfold originalB beta delta; positivity
  have hB1 : originalB s ≤ 1 := by
    change B s ≤ 1
    have hb : B s ≤ bHi := add_le_add
      (div_le_div_of_nonneg_left (by norm_num [beta]) (by norm_num [sLo]) hs0) le_rfl
    exact hb.trans (by norm_num [bHi,B,beta,delta,sLo])
  have hA : 0 ≤ A := mul_nonneg ha (sub_nonneg.mpr hB1)
  have hD : 0 ≤ D := by
    have hp : 1 ≤ s^((2 : ℤ)-(r : ℤ)) := by
      have he : (2 : ℤ)-(r : ℤ) = -(↑(r-2) : ℤ) := by omega
      rw [he,zpow_neg,zpow_natCast,← one_div]
      exact (le_div_iff₀ (pow_pos hs _)).2 (by simpa using (pow_le_one₀ (n:=r-2) hs.le hs'))
    have hAB : a * originalB s ≤ 1 :=
      (mul_le_mul_of_nonneg_right ha1 hB0).trans (by simpa using hB1)
    exact sub_nonneg.mpr (hAB.trans hp)
  have hh : 0 ≤ A+t*D := add_nonneg hA (mul_nonneg (by linarith) hD)
  change -a*C s + Real.exp (-u)*(A+u*D) ≤ -a*C s + Real.exp (-t)*(A+t*D)
  apply add_le_add le_rfl
  have hline : A+u*D ≤ (1+(u-t))*(A+t*D) := by
    have hn := mul_nonneg ((show 0 ≤ u-t from sub_nonneg.mpr htr)) (add_nonneg hA (mul_nonneg (sub_nonneg.mpr ht) hD))
    nlinarith only [hn]
  calc
    _ ≤ Real.exp (-u)*(Real.exp (u-t)*(A+t*D)) := by
      apply mul_le_mul_of_nonneg_left _ (Real.exp_pos _).le
      apply hline.trans
      apply mul_le_mul_of_nonneg_right _ hh
      simpa only [add_comm] using Real.add_one_le_exp (u-t)
    _ = _ := by
      rw [← mul_assoc, ← Real.exp_add, show -u+(u-t) = -t by ring]

theorem deep_no_critical {odd : Bool} {r : ℕ} {s t : ℝ}
    (hr : (if odd then 20 else 13) ≤ r) (hs0 : sLo ≤ s) (hs1 : s ≤ sHi)
    (ht0 : leftEdge odd r s ≤ t) (ht1 : t ≤ rightEdge odd r s) :
    0 < phase odd r s t := by
  have hr4 : 4 ≤ r := by cases odd <;> simp at hr <;> omega
  have hc : (1 : ℝ) ≤ (r : ℝ)+sigma odd := by
    have h : (4 : ℝ) ≤ r := by exact_mod_cast hr4
    have hz : 0 ≤ sigma odd := by cases odd <;> norm_num [sigma]
    linarith
  have ht2 : (2 : ℝ) ≤ widthLog s := (log_window hs0 hs1).1.le
  have ht : 1 ≤ t := by
    apply le_trans _ ht0
    unfold leftEdge
    have hh := mul_le_mul hc ht2 (by norm_num : (0 : ℝ) ≤ 2) (by linarith : (0 : ℝ) ≤ (r : ℝ)+sigma odd)
    norm_num at hh
    linarith
  exact (deep_edge_pos hr hs0 hs1).trans_le (phase_ge_right hr4 hs0 hs1 ht ht1)

theorem all_critical_lower_bound {odd : Bool} {r : ℕ} {s t : ℝ}
    (hr : 4 ≤ r) (hs0 : sLo ≤ s) (hs1 : s ≤ sHi)
    (ht0 : leftEdge odd r s ≤ t) (ht1 : t ≤ rightEdge odd r s)
    (hcrit : phase odd r s t = 0) :
    (3/2 : ℝ) < xiAtQ s t (aParity odd s) (sigma odd) r
      (s^((2 : ℤ)-(r : ℤ))) (Real.exp (-t)) := by
  have hmax : r ≤ if odd then 19 else 12 := by
    by_contra! hn
    have hdeep : (if odd then 20 else 13) ≤ r := by cases odd <;> simp at hn ⊢ <;> omega
    exact (deep_no_critical hdeep hs0 hs1 ht0 ht1).ne' hcrit
  have hL := log_window hs0 hs1
  apply finite_critical_lower_bound hr hmax hs0 hs1 hL.1.le hL.2.le ht0 ht1
  unfold phase at hcrit
  change _ = aParity odd s * C s
  linarith only [hcrit]

end
end A119

#print axioms A119.deep_no_critical
#print axioms A119.all_critical_lower_bound
