# A119: all-depth phase exclusion in Lean 4

The finite Bernstein certificate is now connected to the analytic cutoff. All proofs concern the A119 formulas in the frozen source window and take the location of the A117 cell as a premise. They do not formalize the earlier derivation of the asymptotic coefficients from the original model.

- `A119/Cutoff.lean` checks the exact rational inequalities at even r=13 and odd r=20. It proves by induction that the magnitude envelope `(m+σ) sHi^m` does not increase for larger m. At the same time, the positive term in the lower estimate does not decrease.
- `A119/Global.lean` proves the logarithm and square-root bounds, rewrites the right endpoint of the phase, and proves that the phase elsewhere in the cell is at least its right-endpoint value. This last step uses `1+x ≤ exp(x)` instead of differentiation.
- `deep_no_critical` proves that the phase is strictly positive throughout all excluded closed cells.
- `all_critical_lower_bound` proves that the second-order coefficient is strictly greater than 3/2 whenever the phase is zero in the stated cell, uniformly for all natural r ≥ 4 and both parities. It uses the finite certificate in the remaining cells.

## Reproduce

With Lean/Elan installed, use the pinned toolchain and dependency manifest in this directory:

```sh
lake exe cache get Mathlib.Data.Real.Basic Mathlib.Tactic.NormNum Mathlib.Tactic.Linarith Mathlib.Tactic.Ring Mathlib.Tactic.FieldSimp Mathlib.Tactic.IntervalCases Mathlib.Tactic.Positivity Mathlib.Tactic.GCongr Mathlib.Tactic.LinearCombination Mathlib.Analysis.SpecialFunctions.Pow.Real Mathlib.Data.Complex.ExponentialBounds
lake --wfail build A119.Global
lake env lean tests/Cutoffs.lean
```

The checked build reports only `propext`, `Classical.choice` and `Quot.sound` for the exported theorems. The tests instantiate each first excluded cutoff and an even cell at r=10,000. See `verification-global.log`. The original finite test log remains in `verification.log`.
