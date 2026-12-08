import PrecategoryFormal.A118A119Finite
import PrecategoryFormal.A118A119Contact

set_option autoImplicit false
set_option maxHeartbeats 4000000
set_option maxRecDepth 10000

namespace PrecategoryFormal.A118A119Original
open Filter
open PrecategoryFormal.A115CentralResponseBounds
open PrecategoryFormal.A115FullPowerTail (fullCofactor)
open PrecategoryFormal.A118A119Finite (fullNormalized eventually_fullNormalized_pos)
open PrecategoryFormal.A118A119Contact (contactIndex eventually_select_contact)
noncomputable section

def nodeA (M : ℕ) (a : ℝ) : ℝ := (1+a^M)/2
def nodeB (M k : ℕ) (a : ℝ) : ℝ := a^k-1+((k:ℝ)/M)*(1-a^M)
def nodeD (M k : ℕ) (a : ℝ) : ℝ := (a-1)*a^k+(1/M)*(1-a^M)

def responseLevel (odd : Bool) (M h : ℕ) (a τ d : ℝ) : ℝ :=
  nodeA M a - parityFactor odd a*a^h +
    parityFactor odd τ*τ^h*(centralDenominator h a / centralDenominator h τ+d)

/-- Finite A115 cofactor E_k with the original, untruncated node values. -/
def finiteE (odd : Bool) (M h k : ℕ) (s τ : ℝ) : ℝ :=
  let β : ℝ := 1/8
  let d : ℝ := 2/1875
  let A := nodeA M τ
  let Hb := responseLevel odd M h β τ d
  let Hs := responseLevel odd M h s τ (-d)
  (A*nodeB M k β-Hb*nodeB M k τ)*nodeD M k s +
    (-A*nodeD M k β+Hb*nodeD M k τ)*nodeB M k s +
    (-nodeB M k β*nodeD M k τ+nodeB M k τ*nodeD M k β)*Hs

def finiteJ (odd : Bool) (M h k : ℕ) (s τ : ℝ) : ℝ :=
  finiteE odd M h k s τ - τ⁻¹*finiteE odd M h (k+1) s τ

private theorem response_eq (odd : Bool) (M h : ℕ) (a τ d : ℝ) (ht : τ ≠ 0) :
    1/2+τ^h*exactResponse odd h M a τ d = responseLevel odd M h a τ d := by
  unfold exactResponse responseLevel nodeA
  rw [div_pow]
  field_simp
  ring

private def factoredE (odd : Bool) (M h k : ℕ) (s τ : ℝ) : ℝ :=
  let β : ℝ := 1/8
  let d : ℝ := 2/1875
  let u := τ^h
  fullCofactor (1/M) ((k:ℝ)/M) u β s τ (β^k/u) (s^k/u) (τ^k/u)
    (exactResponse odd h M β τ d) (exactResponse odd h M s τ (-d)) (β^M) (s^M) (τ^M)

private theorem factored_eq (odd : Bool) (M h k : ℕ) (s τ : ℝ) (ht : τ ≠ 0) :
    factoredE odd M h k s τ = finiteE odd M h k s τ := by
  have hu : τ^h ≠ 0 := pow_ne_zero _ ht
  unfold factoredE fullCofactor finiteE
  dsimp only
  rw [response_eq odd M h _ τ _ ht, response_eq odd M h _ τ _ ht]
  simp only [nodeA,nodeB,nodeD,mul_assoc,mul_div_cancel₀ _ hu]

/-- Exact identity back to the original finite normalization J/tau^(h+k). -/
theorem fullNormalized_eq_finiteJ (odd : Bool) (M h k : ℕ) (s τ : ℝ) (ht : 0 < τ) :
    fullNormalized odd M h k s τ = finiteJ odd M h k s τ/τ^(h+k) := by
  have hp : τ^h ≠ 0 := pow_ne_zero _ ht.ne'
  have hk : τ^k ≠ 0 := pow_ne_zero _ ht.ne'
  let β : ℝ := 1/8
  let d : ℝ := 2/1875
  let u := τ^h
  let x : ℝ := 1/M
  let q : ℝ := (k:ℝ)/M
  let K := β^k/u
  let W := s^k/u
  let T := τ^k/u
  let U := exactResponse odd h M β τ d
  let V := exactResponse odd h M s τ (-d)
  have hnext : fullCofactor x (q+x) u β s τ (β*K) (s*W) (τ*T) U V
      (β^M) (s^M) (τ^M) = factoredE odd M h (k+1) s τ := by
    dsimp [factoredE,x,q,K,W,T,u,U,V,β,d]
    push_cast
    rw [add_div]
    simp only [pow_succ']
    congr 1 <;> ring
  change (τ*factoredE odd M h k s τ-
    fullCofactor x (q+x) u β s τ (β*K) (s*W) (τ*T) U V
      (β^M) (s^M) (τ^M))/(τ*u^2*T) = _
  rw [hnext, factored_eq odd M h k s τ ht.ne', factored_eq odd M h (k+1) s τ ht.ne']
  unfold finiteJ
  dsimp only [u,T]
  rw [pow_add]
  field_simp

def contactK (M : ℕ) (s α : ℝ) : ℕ := (contactIndex M s α+1).toNat

/--
Critical sign for the original, untruncated A115 adjacent comparison,
at the actual A117 ceiling-selected index. The source window, frozen
contract and named half-open critical cell specify its scope.
-/
theorem eventually_original_critical_positive (odd : Bool) (r : ℕ) (s α : ℝ)
    (hr : 4 ≤ r) (hs0 : A119.sLo ≤ s) (hs1 : s ≤ A119.sHi)
    (hl : A119.leftEdge odd r s < α) (hu : α ≤ A119.rightEdge odd r s)
    (hc : A119.phase odd r s α = 0) :
    ∀ᶠ M : ℕ in atTop, ∀ h : ℕ, M=2*h+(if odd then 1 else 0) →
      let k := contactK M s α
      k+1 ≤ h-2 ∧ 0 < finiteJ odd M h k s (s*(1+2*α/(M:ℝ))) := by
  filter_upwards [eventually_fullNormalized_pos, eventually_select_contact odd r s α hs0 hs1 hl hu,
    eventually_ge_atTop (2*r+1000)] with M hfull hsel hlarge h hp
  let k := contactK M s α
  change k+1 ≤ h-2 ∧ 0 < finiteJ odd M h k s (s*(1+2*α/(M:ℝ)))
  have hh : r ≤ h := by cases odd <;> simp at hp <;> omega
  have hb := hsel h hp
  have hki : (k:ℤ) = (h:ℤ)-(r:ℤ)+1 := by
    unfold k contactK
    rw [hb, Int.toNat_of_nonneg]
    omega
  have hk : k+(r-1)=h := by omega
  refine ⟨by omega,?_⟩
  have hMp : (0:ℝ) < (M:ℝ) := by exact_mod_cast (show 0 < M by omega)
  have hs : 0 < s := (show 0 < A119.sLo by norm_num [A119.sLo]).trans_le hs0
  have ha : 0 < α := by
    have hL0 : 0 ≤ A119.widthLog s := by linarith [(A119.log_window hs0 hs1).1]
    have hsig : 0 ≤ A119.sigma odd := by cases odd <;> norm_num [A119.sigma]
    exact (mul_nonneg (add_nonneg (Nat.cast_nonneg _) hsig) hL0).trans_lt hl
  let τ := s*(1+2*α/(M:ℝ))
  have ht : 0 < τ := by dsimp [τ]; positivity
  have hf := hfull odd h k r s α hp hk hr hs0 hs1 hl.le hu hc
  have hτ : s*(1+2*α*(1/(M:ℝ))) = τ := by dsimp [τ]; ring
  rw [hτ,fullNormalized_eq_finiteJ odd M h k s τ ht] at hf
  exact (div_pos_iff_of_pos_right (pow_pos ht _)).mp hf

/-- The finite node increment is the exact difference, including a^M. -/
theorem node_increment (M k : ℕ) (a : ℝ) :
    nodeB M (k+1) a-nodeB M k a = nodeD M k a := by
  unfold nodeB nodeD
  push_cast
  rw [pow_succ]
  ring

/-- Formulation with h defined by integer division and parity fixed by M mod 2. -/
theorem eventually_original_fixed_parity (odd : Bool) (r : ℕ) (s α : ℝ)
    (hr : 4 ≤ r) (hs0 : A119.sLo ≤ s) (hs1 : s ≤ A119.sHi)
    (hl : A119.leftEdge odd r s < α) (hu : α ≤ A119.rightEdge odd r s)
    (hc : A119.phase odd r s α = 0) :
    ∀ᶠ M : ℕ in atTop, M%2=(if odd then 1 else 0) →
      let h := M/2
      let k := contactK M s α
      k+1 ≤ h-2 ∧ 0 < finiteJ odd M h k s (s*(1+2*α/(M:ℝ))) := by
  filter_upwards [eventually_original_critical_positive odd r s α hr hs0 hs1 hl hu hc]
    with M hm hp
  apply hm (M/2)
  omega

end
end PrecategoryFormal.A118A119Original

#print axioms PrecategoryFormal.A118A119Original.fullNormalized_eq_finiteJ
#print axioms PrecategoryFormal.A118A119Original.eventually_original_critical_positive

#print axioms PrecategoryFormal.A118A119Original.eventually_original_fixed_parity
