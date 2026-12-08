# A119: Lean 4 Bernstein certificate

This formalizes the finite portion of A119 over the real numbers. The lower bound is **strictly greater than 3/2** throughout the 25 closed rectangles: 9 even cases with r = 4–12 and 16 odd cases with r = 4–19. It therefore includes the boundary, not only interior samples.

## Proof layout

- `A119/Core.lean` proves that a strictly positive triangular Bernstein sum stays positive on the closed unit interval. Here the recursive sum uses the usual Bernstein weights with the positive binomial factors absorbed into the coefficients. The proof is applied twice for a rectangle. This file also proves the symbolic rational identity relating the original substituted expression to P/Q.
- The 25 case modules supply rational coefficient tables for Q and P − (3/2)Q. Lean checks the sign of every coefficient and checks, by exact ring normalization, that each table represents the corresponding original polynomial. This does not trust Python or assume the coefficients represent the right formula merely because they are positive.
- `A119.lean` assembles the cases and transports the proof by affine changes of variables. It states the result directly for each A117 cell with a supplied logarithm bound. The critical substitution is also exposed explicitly: supply the equation relating q to A, D and C, and the same bound applies to the pre-substitution formula.
- The original input is the [A119 snapshot](https://github.com/DevHabito/precategorical-modal-field-framework/blob/1c1a50d9b58ec024c1725ffad5f4b34e327d1853/MFRP_Informational_Requirements_A39-A109/research_updates/A119/A119_GLOBAL_CRITICAL_XI_POSITIVITY_THEOREM_20260915.md). The proof is for its formulas and hypotheses, not a proof of the upstream asymptotic expansions. The large-r exclusion and the analytic logarithm certificate are not formalized here. The bounds on parity/r and on the logarithm are visible premises where used.

## Reproduce

With [Lean/Elan](https://lean-lang.org/install/manual/) and Python 3 on PATH, run in the extracted directory:

```sh
lake exe cache get Mathlib.Data.Real.Basic Mathlib.Tactic.NormNum Mathlib.Tactic.Linarith Mathlib.Tactic.Ring Mathlib.Tactic.FieldSimp Mathlib.Tactic.IntervalCases Mathlib.Tactic.Positivity
lake --wfail build
lake env lean tests/Corners.lean
python tests/reject_mutations.py
```

The toolchain and Mathlib revisions are pinned. The build prints the axioms of the three exported theorems; no extra project axioms or admitted proofs are intended. The corner test invokes the actual exported theorem, and the mutation tests check that Lean rejects a wrong-sign coefficient and a different but still positive coefficient.

The Python generator is optional. To recreate the Lean tables using the pinned A119 expression, install SymPy 1.14.0 and run `python generate.py`. Then run the Lean build again; the generator is not part of the trusted proof.
