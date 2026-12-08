# A118 → A119: Level 2, verified in Lean 4

The reduced-core bridge is checked in **Lean 4.33.1** against the unchanged pinned Mathlib manifest. Its main theorem, `PrecategoryFormal.A118A119Bridge.critical_reduced_lower_bound`, proves

    x^2 * (3/2 - K*x) < reducedCore odd x s alpha r

in the certified source window and an admissible closed contact cell, when the A119 phase is zero and 0 < x ≤ 1/1000. Here K is the remainder constant from A118. The corollary gives strict positivity when K*x ≤ 3/2. This is a bound for the reduced collision core, not a threshold for the full finite-M model.

## What was checked

- The exact contact power and the two second-order coefficient definitions agree. The A118 leading coefficient equals (1-s) times the A119 phase.
- The analytic cutoff and the logarithm bound put the remaining critical cells inside the A118 remainder window. The imported Bernstein certificates prove the strict lower bound for the second-order coefficient.
- The combined project built with warnings treated as failures. The bundled `leanchecker` replayed the bridge. The exported theorems depend only on the standard Lean axioms `propext`, `Classical.choice`, and `Quot.sound`.
- The boundary tests, cutoff tests, exact remainder constant and nontrivial contact example passed. Dropping the factor s from the contact identity in a temporary source copy made Lean reject the proof.

## Original inputs and port

- [A118 base](https://github.com/DevHabito/precategorical-modal-field-framework/tree/4feb928c8596787cc904a9da292236b57a9b852b/formal/lean)
- [A119 source](https://github.com/DevHabito/precategorical-modal-field-framework/commit/a8da659d60427d36abf3a8f3b07aa8b5c438d43d)
- Mathlib commit `0df444a360eaa60ab8c11dca51a86af692955474`

The A118 source files and dependency manifest are unchanged. In the A119 port, the exponential-bounds module moved, additive congruence calls were made explicit, and two now-redundant tactic calls were removed. The bridge candidate needed a local identifier renamed because Lean reserves the lambda character there. None of these changes alter a definition, theorem statement, coefficient or hypothesis. The original bridge candidate is not the verification log.

## Reproduce

With Git, Python 3.12+ and Elan installed, run from this directory. The last argument to `prepare.py` must be a new destination.

```powershell
git clone --no-checkout https://github.com/DevHabito/precategorical-modal-field-framework.git a118-input
git -C a118-input fetch origin 4feb928c8596787cc904a9da292236b57a9b852b
python prepare.py a118-input a118-a119-level2
Set-Location a118-a119-level2/formal/lean
lean --version
lake exe cache get Mathlib
lake --wfail build PrecategoryFormal.A118A119Bridge
lake env leanchecker PrecategoryFormal.A118A119Bridge
lake env lean Level2Tests/Corners.lean
lake env lean Level2Tests/Cutoffs.lean
lake env lean Level2Tests/MutationWitness.lean
python Level2Tests/reject_mutation.py
```

The reproduction script reads the pinned Git tree and copies the overlay into a separate directory. It does not change the source checkout. The first dependency download needs internet access and several gigabytes of free disk space. The attached execution log records the tested Linux run; the PowerShell commands are equivalent instructions for a Windows terminal.

**Not covered:** the derivation from the original finite-size formula, all discarded finite-power contributions, or eventual contact-cell selection. The Level 3 proof that covers these steps is described in [README.md](README.md).
