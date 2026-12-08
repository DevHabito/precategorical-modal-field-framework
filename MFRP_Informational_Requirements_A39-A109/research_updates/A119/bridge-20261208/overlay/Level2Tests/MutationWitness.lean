import PrecategoryFormal.A118A119Bridge

-- At a concrete source point, s*z and the mutated z are different.
example : ((13/100 : ℚ) * (1/(13/100 : ℚ))^(4-1 : ℕ)) ≠
    (1/(13/100 : ℚ))^(4-1 : ℕ) := by norm_num

-- This instantiates the actual bridge lemma with a nontrivial exact input.
example : (13/100 : ℝ) * (1/(13/100 : ℝ))^(4-1 : ℕ) =
    (13/100 : ℝ)^((2 : ℤ)-(4 : ℤ)) :=
  PrecategoryFormal.A118A119Bridge.source_power _ _ (by norm_num) (by decide)

-- Exact value of the inherited uniform remainder constant.
example : PrecategoryFormal.A118A119Bridge.remainderK =
    (17770249366682981857819 : ℝ)/20 := by
  norm_num [PrecategoryFormal.A118A119Bridge.remainderK]
