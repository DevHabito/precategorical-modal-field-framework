import A119.Even04
import A119.Even05
import A119.Even06
import A119.Even07
import A119.Even08
import A119.Even09
import A119.Even10
import A119.Even11
import A119.Even12
import A119.Odd04
import A119.Odd05
import A119.Odd06
import A119.Odd07
import A119.Odd08
import A119.Odd09
import A119.Odd10
import A119.Odd11
import A119.Odd12
import A119.Odd13
import A119.Odd14
import A119.Odd15
import A119.Odd16
import A119.Odd17
import A119.Odd18
import A119.Odd19

namespace A119
noncomputable section

private theorem all_certificates {odd : Bool} {r : ℕ} {x y : ℝ}
    (hr : 4 ≤ r) (hmax : r ≤ if odd then 19 else 12)
    (hx : 0 ≤ x) (hx1 : x ≤ 1) (hy : 0 ≤ y) (hy1 : y ≤ 1) :
    0 < xiden odd r x y ∧ 0 < xinum odd r x y - (3/2)*xiden odd r x y := by
  cases odd with
  | false =>
    simp only [Bool.false_eq_true, if_false] at hmax
    interval_cases r
    · exact even4_certificate hx hx1 hy hy1
    · exact even5_certificate hx hx1 hy hy1
    · exact even6_certificate hx hx1 hy hy1
    · exact even7_certificate hx hx1 hy hy1
    · exact even8_certificate hx hx1 hy hy1
    · exact even9_certificate hx hx1 hy hy1
    · exact even10_certificate hx hx1 hy hy1
    · exact even11_certificate hx hx1 hy hy1
    · exact even12_certificate hx hx1 hy hy1
  | true =>
    simp only [if_true] at hmax
    interval_cases r
    · exact odd4_certificate hx hx1 hy hy1
    · exact odd5_certificate hx hx1 hy hy1
    · exact odd6_certificate hx hx1 hy hy1
    · exact odd7_certificate hx hx1 hy hy1
    · exact odd8_certificate hx hx1 hy hy1
    · exact odd9_certificate hx hx1 hy hy1
    · exact odd10_certificate hx hx1 hy hy1
    · exact odd11_certificate hx hx1 hy hy1
    · exact odd12_certificate hx hx1 hy hy1
    · exact odd13_certificate hx hx1 hy hy1
    · exact odd14_certificate hx hx1 hy hy1
    · exact odd15_certificate hx hx1 hy hy1
    · exact odd16_certificate hx hx1 hy hy1
    · exact odd17_certificate hx hx1 hy hy1
    · exact odd18_certificate hx hx1 hy hy1
    · exact odd19_certificate hx hx1 hy hy1

theorem normalized_lower_bound {odd : Bool} {r : ℕ} {x y : ℝ}
    (hr : 4 ≤ r) (hmax : r ≤ if odd then 19 else 12)
    (hx : 0 ≤ x) (hx1 : x ≤ 1) (hy : 0 ≤ y) (hy1 : y ≤ 1) :
    (3/2 : ℝ) < xiRaw (source x) (alphaAt odd r y) (aParity odd (source x))
      (sigma odd) r (1 / (source x * (source x)^(r-3))) := by
  have hs : 0 < source x := by unfold source; linarith
  have hw : (source x)^(r-3) ≠ 0 := pow_ne_zero _ hs.ne'
  obtain ⟨hQ,hP⟩ := all_certificates hr hmax hx hx1 hy hy1
  have hQ' : denom (source x) (alphaAt odd r y) (aParity odd (source x))
      ((source x)^(r-3)) ≠ 0 := hQ.ne'
  rw [xiRaw_eq_ratio hs.ne' hw hQ']
  exact (lt_div_iff₀ hQ).2 (sub_pos.mp hP)

theorem finite_rectangles_lower_bound {odd : Bool} {r : ℕ} {s t : ℝ}
    (hr : 4 ≤ r) (hmax : r ≤ if odd then 19 else 12)
    (hs0 : 129/1000 ≤ s) (hs1 : s ≤ 133/1000)
    (ht0 : 2*((r : ℝ)+sigma odd) ≤ t)
    (ht1 : t ≤ (21/10)*((r : ℝ)+1+sigma odd)) :
    (3/2 : ℝ) < xiRaw s t (aParity odd s) (sigma odd) r (1 / (s*s^(r-3))) := by
  let w := (21/10)*((r : ℝ)+1+sigma odd)-2*((r : ℝ)+sigma odd)
  have hr0 : (0 : ℝ) ≤ r := Nat.cast_nonneg _
  have hsig : 0 ≤ sigma odd := by cases odd <;> norm_num [sigma]
  have hw : 0 < w := by dsimp [w]; linarith
  let x := 250*(s-129/1000)
  let y := (t-2*((r : ℝ)+sigma odd))/w
  have hx : 0 ≤ x := by dsimp [x]; linarith
  have hx1 : x ≤ 1 := by dsimp [x]; linarith
  have hy : 0 ≤ y := div_nonneg (sub_nonneg.mpr ht0) hw.le
  have hy1 : y ≤ 1 := by
    apply (div_le_iff₀ hw).2
    dsimp [w]
    linarith
  have hxs : source x = s := by dsimp [source,x]; ring
  have hyt : alphaAt odd r y = t := by
    change 2*((r : ℝ)+sigma odd) + w*y = t
    dsimp [y]
    rw [mul_div_cancel₀ _ hw.ne']
    ring
  simpa only [hxs,hyt] using normalized_lower_bound hr hmax hx hx1 hy hy1

/-- The power in the original A119 formula is s^(2-r), an integer power. -/
private theorem inverse_power {s : ℝ} {r : ℕ} (hr : 4 ≤ r) :
    1 / (s * s^(r-3)) = s^((2 : ℤ) - (r : ℤ)) := by
  have hn : r - 3 + 1 = r - 2 := by omega
  have hz : (2 : ℤ) - (r : ℤ) = -(↑(r - 2) : ℤ) := by omega
  rw [hz, zpow_neg, zpow_natCast, ← hn, pow_succ', one_div]

/-- Covers each closed A117 cell once its logarithmic bound is supplied. -/
theorem finite_cells_lower_bound {odd : Bool} {r : ℕ} {s t L : ℝ}
    (hr : 4 ≤ r) (hmax : r ≤ if odd then 19 else 12)
    (hs0 : 129/1000 ≤ s) (hs1 : s ≤ 133/1000)
    (hL0 : 2 ≤ L) (hL1 : L ≤ 21/10)
    (ht0 : ((r : ℝ)+sigma odd)*L ≤ t)
    (ht1 : t ≤ ((r : ℝ)+1+sigma odd)*L) :
    (3/2 : ℝ) < xiRaw s t (aParity odd s) (sigma odd) r
      (s^((2 : ℤ) - (r : ℤ))) := by
  have hsig : 0 ≤ sigma odd := by cases odd <;> norm_num [sigma]
  have hr0 : (0 : ℝ) ≤ r := Nat.cast_nonneg _
  have hlo : 0 ≤ (r : ℝ)+sigma odd := by linarith
  have hhi : 0 ≤ (r : ℝ)+1+sigma odd := by linarith
  have h0 := (mul_le_mul_of_nonneg_right hL0 hlo).trans
      (show L*((r : ℝ)+sigma odd) ≤ t by simpa only [mul_comm] using ht0)
  have h1 := (show t ≤ L*((r : ℝ)+1+sigma odd) by simpa only [mul_comm] using ht1).trans
      (mul_le_mul_of_nonneg_right hL1 hhi)
  rw [← inverse_power hr]
  exact finite_rectangles_lower_bound hr hmax hs0 hs1 h0 h1

def originalB (s : ℝ) : ℝ := beta / s + 2 * delta
def originalC (s : ℝ) : ℝ := 1 - beta / s - 4 * delta
def criticalDen (s t a p : ℝ) : ℝ :=
  a*(1-originalB s) + t*(p-a*originalB s)

def xiAtQ (s t a sigma r kpow q : ℝ) : ℝ :=
  let B := originalB s
  let T := 1-2*delta
  let S := 1-q-2*delta
  let h := t*t+2*sigma*t
  let k := t*t+2*t*(sigma+r-1)
  let b1 := 2*sigma*t*s*B-2*a*t*beta/s
  let s1 := 2*sigma*t*s*T-2*a*t-a*q*h
  let g := 2*t*(1+(1-s)*(t+2-sigma-r))
  (1-s)*t*kpow*q*h + q*(a*B*g-(1-s)*(t+1)*(b1+a*B*k)) +
    (1-s)*(b1-s1)-2*t*s*a*(B-S)

theorem critical_den_pos {odd : Bool} {r : ℕ} {s t : ℝ}
    (hr : 4 ≤ r) (hs0 : 129/1000 ≤ s) (hs1 : s ≤ 133/1000)
    (ht : 0 ≤ t) :
    0 < criticalDen s t (aParity odd s) (s^((2 : ℤ) - (r : ℤ))) := by
  have hs : 0 < s := by linarith
  have hs' : s ≤ 1 := by linarith
  have ha : 0 < aParity odd s := by
    cases odd with
    | false => norm_num [aParity]
    | true =>
      change 0 < (1+s)/2
      linarith
  have ha1 : aParity odd s ≤ 1 := by
    cases odd with
    | false => norm_num [aParity]
    | true =>
      change (1+s)/2 ≤ 1
      linarith
  have hB0 : 0 ≤ originalB s := by unfold originalB beta delta; positivity
  have hB1 : originalB s < 1 := by
    unfold originalB beta delta
    rw [show (1/8 : ℝ)/s + 2*(1/1875) = (1/8 + (2/1875)*s)/s by
      field_simp; ring]
    apply (div_lt_iff₀ hs).2
    linarith
  have hp0 : 0 < s*s^(r-3) := mul_pos hs (pow_pos hs _)
  have hp1 : s*s^(r-3) ≤ 1 :=
    (mul_le_mul_of_nonneg_left (pow_le_one₀ hs.le hs') hs.le).trans (by simpa using hs')
  have hsp : 1 ≤ s^((2 : ℤ) - (r : ℤ)) := by
    rw [← inverse_power hr]
    exact (le_div_iff₀ hp0).2 (by simpa using hp1)
  have hAB : aParity odd s * originalB s ≤ originalB s := by
    simpa using mul_le_mul_of_nonneg_right ha1 hB0
  have hD : 0 < s^((2 : ℤ) - (r : ℤ)) - aParity odd s * originalB s := by
    linarith
  unfold criticalDen
  exact add_pos_of_pos_of_nonneg (mul_pos ha (sub_pos.mpr hB1)) (mul_nonneg ht hD.le)

/-- The finite A119 bound with the critical relation supplied explicitly. -/
theorem finite_critical_lower_bound {odd : Bool} {r : ℕ} {s t L q0 : ℝ}
    (hr : 4 ≤ r) (hmax : r ≤ if odd then 19 else 12)
    (hs0 : 129/1000 ≤ s) (hs1 : s ≤ 133/1000)
    (hL0 : 2 ≤ L) (hL1 : L ≤ 21/10)
    (ht0 : ((r : ℝ)+sigma odd)*L ≤ t)
    (ht1 : t ≤ ((r : ℝ)+1+sigma odd)*L)
    (hcrit : q0 * criticalDen s t (aParity odd s) (s^((2 : ℤ) - (r : ℤ))) =
       aParity odd s * originalC s) :
    (3/2 : ℝ) < xiAtQ s t (aParity odd s) (sigma odd) r
      (s^((2 : ℤ) - (r : ℤ))) q0 := by
  have hL : 0 ≤ L := by linarith
  have hsig : 0 ≤ sigma odd := by cases odd <;> norm_num [sigma]
  have ht : 0 ≤ t := (mul_nonneg (add_nonneg (Nat.cast_nonneg _) hsig) hL).trans ht0
  have hd := critical_den_pos (odd := odd) hr hs0 hs1 ht
  rw [(eq_div_iff hd.ne').2 hcrit]
  exact finite_cells_lower_bound hr hmax hs0 hs1 hL0 hL1 ht0 ht1

end
end A119

#print axioms A119.finite_rectangles_lower_bound

#print axioms A119.finite_cells_lower_bound

#print axioms A119.finite_critical_lower_bound
