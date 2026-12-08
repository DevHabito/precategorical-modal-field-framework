import A119.Core
import Mathlib.Tactic.GCongr

namespace A119
noncomputable section

def sLo : ℝ := 129/1000
def sHi : ℝ := 133/1000
def B (s : ℝ) : ℝ := beta/s+2*delta
def C (s : ℝ) : ℝ := 1-beta/s-4*delta
def bHi : ℝ := B sLo
def cHi : ℝ := C sHi

def edge (s L a σ g : ℝ) (m : ℕ) : ℝ :=
  let n := (m : ℝ)+σ
  (-a*C s + n*L*s^3*g + a*s^m*g*(1-B s-n*L*B s))

private theorem decay {m0 m : ℕ} (hsmall : 1 ≤ m0) (hm : m0 ≤ m) {σ : ℝ} (hσ : 0 ≤ σ) :
    ((m : ℝ)+σ)*sHi^m ≤ ((m0 : ℝ)+σ)*sHi^m0 := by
  induction hm with
  | refl => rfl
  | @step k hk ih =>
    have hk1 : (1 : ℝ) ≤ k := by exact_mod_cast hsmall.trans hk
    have hstep : ((k : ℝ)+1+σ)*sHi ≤ (k : ℝ)+σ := by unfold sHi; linarith
    have hp : 0 ≤ sHi^k := pow_nonneg (by norm_num [sHi]) _
    apply le_trans _ ih
    rw [Nat.cast_succ, pow_succ]
    nlinarith only [mul_le_mul_of_nonneg_right hstep hp]

private theorem edge_from_base {s L a σ g gLo gHi aHi : ℝ} {m0 m : ℕ}
    (hstart : 1 ≤ m0) (hm : m0 ≤ m) (hσ : 0 ≤ σ)
    (hs0 : sLo ≤ s) (hs1 : s ≤ sHi) (hL0 : 2 ≤ L) (hL1 : L ≤ 21/10)
    (ha : 0 ≤ a) (ha1 : a ≤ aHi) (hg0 : 0 ≤ gLo) (hg1 : gLo ≤ g) (hg2 : g ≤ gHi)
    (hbase : 0 < -aHi*cHi+((m0 : ℝ)+σ)*2*sLo^3*gLo
      -aHi*(21/10)*bHi*gHi*(((m0 : ℝ)+σ)*sHi^m0)) :
    0 < edge s L a σ g m := by
  have hs : 0 < s := (show 0 < sLo by norm_num [sLo]).trans_le hs0
  have hsLo : 0 < sLo := by norm_num [sLo]
  have hsHi : 0 < sHi := by norm_num [sHi]
  have hβ : 0 ≤ beta := by norm_num [beta]
  have hg : 0 ≤ g := hg0.trans hg1
  have hB0 : 0 ≤ B s := by unfold B delta; positivity
  have hB : B s ≤ bHi := by
    unfold B bHi
    exact add_le_add_right (div_le_div_of_nonneg_left hβ hsLo hs0) _
  have hB1 : B s ≤ 1 := hB.trans (by norm_num [bHi,B,beta,delta,sLo])
  have hbHi : 0 ≤ bHi := hB0.trans hB
  have hcHi : 0 ≤ cHi := by norm_num [cHi,C,beta,delta,sHi]
  have hC : C s ≤ cHi := by
    unfold cHi C
    linarith only [div_le_div_of_nonneg_left hβ hs hs1]
  have hc : a*C s ≤ aHi*cHi :=
    (mul_le_mul_of_nonneg_left hC ha).trans (mul_le_mul_of_nonneg_right ha1 hcHi)
  have hn : 0 ≤ (m : ℝ)+σ := add_nonneg (Nat.cast_nonneg _) hσ
  have hn0 : 0 ≤ (m0 : ℝ)+σ := add_nonneg (Nat.cast_nonneg _) hσ
  have hnm : (m0 : ℝ)+σ ≤ (m : ℝ)+σ := add_le_add_right (by exact_mod_cast hm) _
  have hp : sLo^3 ≤ s^3 := pow_le_pow_left₀ hsLo.le hs0 _
  have hp' : s^m ≤ sHi^m := pow_le_pow_left₀ hs.le hs1 _
  have hp0 : 0 ≤ s^m := pow_nonneg hs.le _
  have hmain : ((m0 : ℝ)+σ)*2*sLo^3*gLo ≤ ((m : ℝ)+σ)*L*s^3*g := by
    gcongr
  have hdec : ((m : ℝ)+σ)*s^m ≤ ((m0 : ℝ)+σ)*sHi^m0 :=
    (mul_le_mul_of_nonneg_left hp' hn).trans (decay hstart hm hσ)
  have hdec0 : 0 ≤ ((m : ℝ)+σ)*s^m := mul_nonneg hn hp0
  have hd : a*L*B s*g*(((m : ℝ)+σ)*s^m) ≤
      aHi*(21/10)*bHi*gHi*(((m0 : ℝ)+σ)*sHi^m0) := by
    have hL : 0 ≤ L := by linarith
    have haHi : 0 ≤ aHi := ha.trans ha1
    have hgHi : 0 ≤ gHi := hg.trans hg2
    gcongr
  have he : 0 ≤ a*s^m*g*(1-B s) := mul_nonneg (mul_nonneg (mul_nonneg ha hp0) hg) (sub_nonneg.mpr hB1)
  unfold edge
  dsimp only
  nlinarith only [hbase,hc,hmain,hd,he]

/-- Positive right edge for every even depth r ≥ 13, with m = r + 1. -/
theorem even_edge_pos {s L : ℝ} {m : ℕ} (hm : 14 ≤ m)
    (hs0 : sLo ≤ s) (hs1 : s ≤ sHi) (hL0 : 2 ≤ L) (hL1 : L ≤ 21/10) :
    0 < edge s L 1 0 1 m := by
  apply edge_from_base (m0:=14) (gLo:=1) (gHi:=1) (aHi:=1)
    (by decide) hm (by norm_num) hs0 hs1 hL0 hL1
  all_goals norm_num [sLo,sHi,bHi,cHi,B,C,beta,delta]

/-- Positive right edge for every odd depth r ≥ 20, with m = r + 1. -/
theorem odd_edge_pos {s L g : ℝ} {m : ℕ} (hm : 21 ≤ m)
    (hs0 : sLo ≤ s) (hs1 : s ≤ sHi) (hL0 : 2 ≤ L) (hL1 : L ≤ 21/10)
    (hg0 : 359/1000 ≤ g) (hg1 : g ≤ 365/1000) :
    0 < edge s L ((1+s)/2) (1/2) g m := by
  have ha : 0 ≤ (1+s)/2 := by unfold sLo at hs0; linarith
  have ha1 : (1+s)/2 ≤ 567/1000 := by unfold sHi at hs1; linarith
  apply edge_from_base (m0:=21) (gLo:=359/1000) (gHi:=365/1000) (aHi:=567/1000)
    (by decide) hm (by norm_num) hs0 hs1 hL0 hL1 ha ha1 (by norm_num) hg0 hg1
  norm_num [sLo,sHi,bHi,cHi,B,C,beta,delta]

end
end A119
