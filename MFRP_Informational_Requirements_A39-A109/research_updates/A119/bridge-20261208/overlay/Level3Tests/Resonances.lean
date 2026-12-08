import PrecategoryFormal.A118A119Original
open Filter
open PrecategoryFormal.A118A119Contact
open PrecategoryFormal.A118A119Original

private theorem smin : A119.sLo ≤ (13/100:ℝ) := by norm_num [A119.sLo]
private theorem smax : (13/100:ℝ) ≤ A119.sHi := by norm_num [A119.sHi]
private theorem logPos : 0 < A119.widthLog (13/100) :=
  (by norm_num : (0:ℝ)<2).trans (A119.log_window smin smax).1

-- At the left edge of the even r=5 cell, the ceiling still selects r=4.
example : ∀ᶠ M : ℕ in atTop, ∀ h : ℕ, M=2*h →
    contactIndex M (13/100) (A119.leftEdge false 5 (13/100)) = (h:ℤ)-4 := by
  have h := eventually_select_contact false 4 (13/100)
    (A119.leftEdge false 5 (13/100)) smin smax (by
      norm_num [A119.leftEdge,A119.sigma]
      linarith [logPos]) (by norm_num [A119.leftEdge,A119.rightEdge,A119.sigma])
  simpa using h

-- The same resonance orientation holds under the half-cell shift.
example : ∀ᶠ M : ℕ in atTop, ∀ h : ℕ, M=2*h+1 →
    contactIndex M (13/100) (A119.leftEdge true 5 (13/100)) = (h:ℤ)-4 := by
  have h := eventually_select_contact true 4 (13/100)
    (A119.leftEdge true 5 (13/100)) smin smax (by
      norm_num [A119.leftEdge,A119.sigma]
      linarith [logPos]) (by norm_num [A119.leftEdge,A119.rightEdge,A119.sigma])
  simpa using h

-- Omitting the length-M term gives a genuinely different number.
example : nodeD 8 2 (1/2) ≠ ((1/2:ℝ)-1)*(1/2)^2 + 1/8 := by
  norm_num [nodeD]

-- Check the untruncated normalization on a concrete finite input.
example :
    PrecategoryFormal.A118A119Finite.fullNormalized false 1000 500 497 (13/100) (7/50)
      = finiteJ false 1000 500 497 (13/100) (7/50)/(7/50:ℝ)^(500+497 : ℕ) :=
  fullNormalized_eq_finiteJ _ _ _ _ _ _ (by norm_num)
