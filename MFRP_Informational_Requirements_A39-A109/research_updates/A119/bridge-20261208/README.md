# A118 → A119: finite A115 cofactor, verified in Lean 4

**December 8, 2026.** This extends the Level 2 result from the reduced collision core to the full finite A115 adjacent cofactor at the actual A117 ceiling-selected index. It is a theorem about the frozen two-active-band comparison, not an unrestricted linear-program optimum or a physical claim.

## Start here

The second-order bound from A119 applies first to a simplified expression.
**Level 2** checks that this is the same coefficient used in the A118 expansion.
**Level 3** shows that the finite expression has the same sign for sufficiently
large sizes: the terms omitted from the reduced expression decay faster than
the positive term, and the original index rule eventually selects the stated cell.
Start with the theorem below; running Lean is optional.

## Main theorem

`PrecategoryFormal.A118A119Original.eventually_original_fixed_parity` states: fix the parity and a source value in the A119 window. Fix a deficit r ≥ 4 and a point in its A117 **half-open cell**, where the leading phase is zero. For sufficiently large M of the selected parity, let h = floor(M/2), and choose k by the original logarithmic ceiling plus one. Then the adjacent pair is admissible and the original finite comparison J is strictly positive. This is eventual positivity, not a claim for every M or an optimal numerical threshold.

## The three links

1. **Finite error.** `A118A119Finite.finite_core_error` specializes the earlier A115 geometric error theorem to x = 1/M and q = k/M. Exact identities connect the finite powers to the exponentials in the reduced core. The error is bounded by 728·(8^18)^2·(99/100)^M. The Level 2 bound then transfers by geometric decay faster than M^-2.
2. **Actual index.** `A118A119Contact.eventually_select_contact` proves the original A117 ceiling rule. Instead of a Taylor expansion, it uses (y−1)/y ≤ log y < y−1 for y > 1. The strict inequality places an exact upper-edge resonance in the preceding cell. This selection is pointwise for fixed parameters; it is not a uniform threshold across parameters approaching an excluded left edge.
3. **Original expression.** `A118A119Original.fullNormalized_eq_finiteJ` computes the exact equality with J/τ^(h+k), retaining the original a^M terms in the node and central-response formulas. `node_increment` separately verifies that the node increment is the exact finite difference.

## Verification

Lean 4.33.1 and Mathlib commit `0df444a360eaa60ab8c11dca51a86af692955474` are pinned. The [A118 source](https://github.com/DevHabito/precategorical-modal-field-framework/tree/4feb928c8596787cc904a9da292236b57a9b852b/formal/lean) and [A119 source](https://github.com/DevHabito/precategorical-modal-field-framework/commit/a8da659d60427d36abf3a8f3b07aa8b5c438d43d) are the same checkpoints as in [Level 2](LEVEL2.md). The main statements use the standard Lean axioms only. The tests verify exact boundary resonances for both parities, the finite normalization, and rejection of an edited node increment that drops a^M.

With Git, Python 3.12+ and Elan, run from this directory:

```powershell
git clone --no-checkout https://github.com/DevHabito/precategorical-modal-field-framework.git a118-input
git -C a118-input fetch origin 4feb928c8596787cc904a9da292236b57a9b852b
python prepare.py a118-input a118-a119-level3
Set-Location a118-a119-level3/formal/lean
lean --version
lake exe cache get Mathlib
lake --wfail build PrecategoryFormal.A118A119Original
lake env leanchecker PrecategoryFormal.A118A119Bridge
lake env leanchecker PrecategoryFormal.A118A119Original
lake env lean Level2Tests/Corners.lean
lake env lean Level2Tests/Cutoffs.lean
lake env lean Level2Tests/MutationWitness.lean
python Level2Tests/reject_mutation.py
python Level2Tests/reject_mutations.py
lake env lean Level3Tests/Resonances.lean
python Level3Tests/reject_finite_mutation.py
```

`prepare.py` writes to a new directory and does not change the source repository. The compilation and controls in the verification log were run on Linux. See [build-diagnostics](build-diagnostics) for the intermediate Lean build output (local paths replaced by `<workspace>`) and [verification.log](verification.log) and [level2-verification.log](level2-verification.log) for the successful runs. [publication-check.log](publication-check.log) records the final rerun, including the test of a wrong but still positive Bernstein coefficient.
