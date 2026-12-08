# A119: from 6,400 interval boxes to a Lean 4 proof

**December 8, 2026.** On the A119 source window $129/1000 \le s \le 133/1000$, for either parity and every integer $r \ge 4$, a zero of the leading phase in its A117 cell forces the second-order coefficient to satisfy $\Xi > 3/2$. Lean uses the reduced phase and coefficient as defined in the proof. It does not derive the A115–A118 expansions from the original model or give a finite threshold for the eventual sign of $J_M$.

## What changed

The [September proof](../A119_GLOBAL_CRITICAL_XI_POSITIVITY_THEOREM_20260915.md) handled the large indices analytically and covered the remaining cases with exact interval arithmetic. The new proof keeps the same 25 closed rectangles, but no longer subdivides them. After the critical substitution the coefficient is $P/Q$. On each rectangle, Lean proves $Q>0$ and $P-(3/2)Q>0$ by checking the signs of rational Bernstein coefficients and verifying the resulting polynomial identities. It checks the exclusion of all larger indices separately: the phase stays positive from $r=13$ in the even family and $r=20$ in the odd family. These are parity-dependent cutoffs, not restrictions on whether $r$ itself is even or odd.

The Chebyshev approach remains an independent check. It bounds the absolute residual $1-PR$ on each rectangle by a sum of absolute coefficients, where $R$ approximates $1/P$. A bound below one proves nonvanishing; the exact sign at the center then determines the sign throughout the rectangle. The sampled values used to find $R$ are not part of the certificate.

## Test record

| Check | Observed result | Evidence |
| --- | --- | --- |
| September interval baseline | All 6,400 boxes passed; reproduced JSON matched the archived file byte for byte. Worst exact lower endpoints were approximately 1.785005 (even) and 1.351777 (odd). | [Reference](audit/baseline/reference.json), [run](audit/run.log) |
| Chebyshev reciprocal | 25/25 full rectangles passed, including the boundary. Twenty-two witnesses were constant; three had bidegree (1,1). The worst residual bound was 0.970124807078, odd $r=5$. Degree-zero candidates that did not certify the bound are recorded in the exact JSON. | [Exact witnesses](audit/certificates.json) |
| Independent formula and residual check | 25 symbolic identities, 25 recalculated bounds, 225 exact point comparisons, and the original deep-cell cutoff values. Six controls passed; three altered copies of a valid witness were rejected. | [Verifier and symbolic cross-check](audit/audit.py), [run](audit/run.log) |
| Adversarial audit | Reconstructed the original rational formula and all 25 residuals by a Laurent-polynomial route. Exact logarithm/square-root estimates and cutoff inequalities passed; 16 invalid records were rejected and four algebra controls passed. Normal and optimized runs produced identical exact output. | [Audit log](audit/red_audit.log), [exact output](audit/red_audit_exact.json) |
| Historical verifier failure | The earlier checker incorrectly printed PASS for an invalid witness under `python -O`, which removes asserts. Its reported residual was above one. Normal execution and the new audit rejected the bad data. | [Isolated reproduction](audit/check_original_assertions.py) |
| Bernstein test before Lean | On all 25 rectangles the coefficients of (Q) and (P-(3/2)Q) were strictly positive. The smallest coefficients in the unweighted Bernstein basis were approximately 1.01540495679 and 0.0658461491361, respectively. These values are polynomial coefficient bounds, not numerical estimates of `Xi`. | [Exact audit output](audit/red_audit_exact.json) |
| Lean finite proof | Two exact corner applications passed. Lean rejected both a negative coefficient and a positive replacement that no longer represented the original polynomial. | [Finite verification log](verification.log), [tests](tests/) |
| Lean analytic cutoff and combined result | The warning-free build checked both cutoffs, the first excluded cells and a distant example at $r=10,000$. The combined theorem imports the finite proof; neither theorem contains an admitted proof or a project-specific axiom. | [Global verification log](verification-global.log), [theorems](A119/Global.lean) |

The analytic step does not sample large $r$: it verifies the first cutoff in each family and proves that the negative envelope cannot grow thereafter. The checked declarations are `A119.deep_no_critical` and `A119.all_critical_lower_bound` in [Global.lean](A119/Global.lean). The latter takes the cell inequalities and a zero of the reduced phase as hypotheses.

## Reproduction

- [Lean 4 build and scope](GLOBAL.md): pinned Lean 4.19.0 and Mathlib, with commands for the complete reduced-domain result.
- [Finite proof and mutation tests](README.md): the original finite verification and optional witness generation.
- [Python audit commands](audit/README.md): run the interval baseline, Chebyshev verifier, and adversarial audit. Python is not in the trusted Lean proof.

The September source used for comparison is pinned at commit `1c1a50d9b58ec024c1725ffad5f4b34e327d1853`; the baseline Python blob is `5d2d3e671ced3348bfe82fd0ca39774faa1af5f6`.
