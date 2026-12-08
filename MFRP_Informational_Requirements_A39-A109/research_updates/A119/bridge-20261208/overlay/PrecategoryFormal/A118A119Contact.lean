import A119.Global
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Algebra.Order.Floor.Ring

set_option autoImplicit false
set_option maxHeartbeats 1500000

namespace PrecategoryFormal.A118A119Contact
open Filter
open scoped Topology
noncomputable section

/-- Original A117 ceiling, not a discretization of the limiting phase. -/
def contactIndex (M : ℕ) (s α : ℝ) : ℤ :=
  ⌈(M:ℝ)*Real.log (s*(1+2*α/(M:ℝ)))/(2*Real.log s)⌉

private theorem log_lower {y : ℝ} (hy : 0 < y) :
    (y-1)/y ≤ Real.log y := by
  have h := Real.log_le_sub_one_of_pos (inv_pos.mpr hy)
  rw [Real.log_inv] at h
  have hm : (y-1)/y = 1-y⁻¹ := by field_simp
  rw [hm]
  linarith

/--
Select the original contact cell at a finite index. The strictly positive
logarithmic error is what keeps an exact upper-edge resonance in this cell.
-/
theorem select_contact (odd : Bool) (M h r : ℕ) (s α : ℝ)
    (hM : 0 < M) (hp : M=2*h+(if odd then 1 else 0))
    (hs : 0 < s) (hL : 0 < A119.widthLog s) (ha : 0 < α)
    (hl : A119.leftEdge odd r s * (1+2*α/(M:ℝ)) ≤ α)
    (hu : α ≤ A119.rightEdge odd r s) :
    contactIndex M s α = (h:ℤ)-(r:ℤ) := by
  let n : ℝ := M
  let L := A119.widthLog s
  let y := 1+2*α/n
  have hn : 0 < n := by change 0 < (M:ℝ); exact_mod_cast hM
  have hy1 : 1 < y := by dsimp [y]; linarith only [show 0 < 2*α/n by positivity]
  have hy : 0 < y := zero_lt_one.trans hy1
  have hL0 : 0 < L := hL
  have hlog : Real.log s = -L := by simp [L,A119.widthLog]
  have hpow : n/2*(y-1) = α := by dsimp [y]; field_simp; ring
  have hc : n/2*Real.log y < α := by
    have h := mul_lt_mul_of_pos_left (Real.log_lt_sub_one_of_pos hy hy1.ne') (show 0<n/2 by positivity)
    rwa [hpow] at h
  have hd : A119.leftEdge odd r s ≤ n/2*Real.log y := by
    have hb : A119.leftEdge odd r s ≤ α/y := (le_div_iff₀ hy).2 hl
    have hf := mul_le_mul_of_nonneg_left (log_lower hy) (show 0 ≤ n/2 by positivity)
    have heq : n/2*((y-1)/y) = α/y := by rw [← mul_div_assoc,hpow]
    rw [heq] at hf
    exact hb.trans hf
  have hpR : n/2 = (h:ℝ)+A119.sigma odd := by
    have he : (M:ℝ) = 2*(h:ℝ)+((if odd then 1 else 0 : ℕ):ℝ) := by exact_mod_cast hp
    dsimp [n]
    cases odd <;> norm_num [A119.sigma] at he ⊢ <;> linarith
  have hrw : n*Real.log (s*y)/(2*Real.log s) = n/2-(n/2*Real.log y)/L := by
    rw [Real.log_mul hs.ne' hy.ne',hlog]
    field_simp
    ring
  unfold contactIndex
  change ⌈n*Real.log (s*y)/(2*Real.log s)⌉ = (h:ℤ)-(r:ℤ)
  rw [hrw,Int.ceil_eq_iff,Int.cast_sub,Int.cast_natCast,Int.cast_natCast]
  constructor
  · have he : (n/2*Real.log y)/L < (r:ℝ)+1+A119.sigma odd :=
      (div_lt_iff₀ hL0).2 (hc.trans_le hu)
    linarith only [hpR,he]
  · have he : (r:ℝ)+A119.sigma odd ≤ (n/2*Real.log y)/L :=
      (le_div_iff₀ hL0).2 hd
    linarith only [hpR,he]

/--
The genuine A117 half-open limiting cell selects the claimed integer
for all sufficiently large indices of the declared parity.
-/
theorem eventually_select_contact (odd : Bool) (r : ℕ) (s α : ℝ)
    (hs0 : A119.sLo ≤ s) (hs1 : s ≤ A119.sHi)
    (hl : A119.leftEdge odd r s < α) (hu : α ≤ A119.rightEdge odd r s) :
    ∀ᶠ M : ℕ in atTop, ∀ h : ℕ,
      M=2*h+(if odd then 1 else 0) → contactIndex M s α = (h:ℤ)-(r:ℤ) := by
  have hs : 0 < s := (show 0 < A119.sLo by norm_num [A119.sLo]).trans_le hs0
  have hL : 0 < A119.widthLog s := (by norm_num : (0:ℝ) < 2).trans (A119.log_window hs0 hs1).1
  let a := A119.leftEdge odd r s
  have ha0 : 0 ≤ a := by
    change 0 ≤ ((r:ℝ)+A119.sigma odd)*A119.widthLog s
    have hsig : 0 ≤ A119.sigma odd := by cases odd <;> norm_num [A119.sigma]
    positivity
  have ha : 0 < α := ha0.trans_lt hl
  have hlim : Tendsto (fun M : ℕ => (a*(2*α))/(M:ℝ)) atTop (𝓝 0) := by
    simpa using tendsto_const_div_pow (a*(2*α)) 1 (by decide)
  filter_upwards [eventually_ge_atTop 1, hlim.eventually_lt_const (sub_pos.mpr hl)]
    with M hM hsmall h hp
  apply select_contact odd M h r s α (by omega) hp hs hL ha _ hu
  change a*(1+2*α/(M:ℝ)) ≤ α
  have heq : a*(1+2*α/(M:ℝ)) = a+(a*(2*α))/(M:ℝ) := by ring
  rw [heq]
  linarith

end
end PrecategoryFormal.A118A119Contact
