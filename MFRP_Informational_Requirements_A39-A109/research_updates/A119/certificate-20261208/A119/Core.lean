import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Positivity

namespace A119
noncomputable section

-- Coefficients in this representation incorporate the binomial factors.
def blend (x : ℝ) : ℕ → List ℝ → ℝ
  | _, [] => 0
  | n, c :: cs => c * (1 - x)^n + x * blend x (n - 1) cs

theorem blend_pos {x : ℝ} (hx : 0 ≤ x) (hx1 : x ≤ 1)
    {n : ℕ} {cs : List ℝ} (hlen : cs.length = n + 1)
    (hcs : ∀ c ∈ cs, 0 < c) : 0 < blend x n cs := by
  induction n generalizing cs with
  | zero =>
    cases cs with
    | nil => simp at hlen
    | cons c cs =>
      have hnil : cs = [] := by simpa using hlen
      subst cs
      simpa [blend] using hcs c (by simp)
  | succ n ih =>
    cases cs with
    | nil => simp at hlen
    | cons c cs =>
      have htail : cs.length = n + 1 := by simpa using hlen
      have hval : 0 < c := hcs c (by simp)
      have hrec := ih htail (fun z hz => hcs z (by simp [hz]))
      simp only [blend, Nat.add_sub_cancel]
      rcases hx.eq_or_lt with hzero | hpositive
      · subst x
        simpa using hval
      · exact add_pos_of_nonneg_of_pos
          (mul_nonneg hval.le (pow_nonneg (sub_nonneg.mpr hx1) _))
          (mul_pos hpositive hrec)

abbrev Table := List (List ℚ)
def rowOK (n : ℕ) (cs : List ℚ) : Bool :=
  (cs.length == n + 1) && cs.all (fun q => decide (0 < q))

def tableOK (m n : ℕ) (cs : Table) : Bool :=
  (cs.length == m + 1) && cs.all (rowOK n)

def evalTable (m n : ℕ) (cs : Table) (x y : ℝ) : ℝ :=
  blend x m (cs.map (fun row => blend y n (row.map (fun c : ℚ => (c : ℝ)))))

theorem evalTable_pos {m n : ℕ} {cs : Table} {x y : ℝ}
    (hx : 0 ≤ x) (hx1 : x ≤ 1) (hy : 0 ≤ y) (hy1 : y ≤ 1)
    (hok : tableOK m n cs = true) : 0 < evalTable m n cs x y := by
  simp only [tableOK, Bool.and_eq_true, beq_iff_eq] at hok
  unfold evalTable
  apply blend_pos hx hx1 (by simpa using hok.1)
  intro b hb
  obtain ⟨row, hrow, rfl⟩ := List.mem_map.mp hb
  have ok := List.all_eq_true.mp hok.2 row hrow
  simp only [rowOK, Bool.and_eq_true, beq_iff_eq] at ok
  apply blend_pos hy hy1 (by simpa using ok.1)
  intro c hc
  obtain ⟨rat, hrat, rfl⟩ := List.mem_map.mp hc
  exact_mod_cast (of_decide_eq_true (List.all_eq_true.mp ok.2 rat hrat) : (0 : ℚ) < rat)

def beta : ℝ := 1 / 8
def delta : ℝ := 1 / 1875
def betaNumer (s : ℝ) : ℝ := beta + 2 * delta * s
def cNumer (s : ℝ) : ℝ := s - beta - 4 * delta * s
def uNumer (s a w : ℝ) : ℝ := w * a * cNumer s
def vNumer (s t a w : ℝ) : ℝ := w * a * (s - betaNumer s) + t * (1 - w * a * betaNumer s)
def denom (s t a w : ℝ) : ℝ := s * vNumer s t a w

-- w = s^(r-3), sigma = 0 (even) or 1/2 (odd).
def numer (s t a sigma r w : ℝ) : ℝ :=
  let Bn := betaNumer s
  let Cn := cNumer s
  let U := uNumer s a w
  let V := vNumer s t a w
  let T := 1 - 2 * delta
  let h := t*t + 2*sigma*t
  let k := t*t + 2*t*(sigma+r-1)
  let b1n := 2*sigma*t*s*Bn - 2*a*t*beta
  let g := 2*t*(1+(1-s)*(t+2-sigma-r))
  (1-s)*t*a*Cn*h
    + U*(a*Bn*g-(1-s)*(t+1)*(b1n+a*Bn*k))
    + V*((1-s)*(b1n-s*(2*sigma*t*s*T-2*a*t))-2*t*s*a*(Bn-s*T))
    + s*U*((1-s)*a*h-2*t*s*a)

def xiRaw (s t a sigma r kpow : ℝ) : ℝ :=
  let B := beta / s + 2 * delta
  let C := 1 - beta / s - 4 * delta
  let A := a * (1 - B)
  let D := kpow - a * B
  let q := a*C/(A+t*D)
  let T := 1-2*delta
  let S := 1-q-2*delta
  let h := t*t+2*sigma*t
  let k := t*t+2*t*(sigma+r-1)
  let b1 := 2*sigma*t*s*B-2*a*t*beta/s
  let s1 := 2*sigma*t*s*T-2*a*t-a*q*h
  let g := 2*t*(1+(1-s)*(t+2-sigma-r))
  (1-s)*t*kpow*q*h + q*(a*B*g-(1-s)*(t+1)*(b1+a*B*k)) +
    (1-s)*(b1-s1)-2*t*s*a*(B-S)

theorem xiRaw_eq_ratio {s t a sigma r w : ℝ}
    (hs : s ≠ 0) (hw : w ≠ 0) (hQ : denom s t a w ≠ 0) :
    xiRaw s t a sigma r (1 / (s*w)) = numer s t a sigma r w / denom s t a w := by
  have hv : vNumer s t a w ≠ 0 := by
    intro hv
    apply hQ
    simp [denom, hv]
  have hden : a * (1 - (beta/s + 2*delta)) + t*(1/(s*w) - a*(beta/s + 2*delta))
      = vNumer s t a w/(s*w) := by
    unfold vNumer betaNumer
    field_simp;
    ring
  unfold xiRaw
  dsimp only
  rw [hden]
  unfold numer denom uNumer cNumer betaNumer
  dsimp only
  field_simp [hs, hw, hv];
  ring

def sigma (odd : Bool) : ℝ := if odd then 1/2 else 0
def aParity (odd : Bool) (s : ℝ) : ℝ := if odd then (1+s)/2 else 1
def source (x : ℝ) : ℝ := 129/1000 + (1/250)*x
def alphaAt (odd : Bool) (r : ℕ) (y : ℝ) : ℝ :=
  2*((r : ℝ)+sigma odd) +
    ((21/10)*((r : ℝ)+1+sigma odd)-2*((r : ℝ)+sigma odd))*y

def xinum (odd : Bool) (r : ℕ) (x y : ℝ) : ℝ :=
  let s := source x
  numer s (alphaAt odd r y) (aParity odd s) (sigma odd) r (s^(r-3))
def xiden (odd : Bool) (r : ℕ) (x y : ℝ) : ℝ :=
  let s := source x
  denom s (alphaAt odd r y) (aParity odd s) (s^(r-3))

end
end A119
