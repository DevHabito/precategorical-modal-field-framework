# Restriction of closed orders versus closure after restriction

Take 64 independent parents of size 512 per model. Take independent
uniform subsets of sizes 128 and 256 from each parent. Compare on the
same surviving labels:

1. Close the full direct-bond graph and inherit the induced order.
2. Restrict the direct bonds to those labels and close only those bonds.

Method 2 has the same marginal law as a fresh sample of that smaller
size at fixed probability. Indeed, the subset of the first rank retains
its relative order, restrictions of the other independent ranks are
uniform, and the surviving independent bond draws still have their
original probability. The paired comparison directly identifies
relations that exist only through paths using deleted vertices.

Factors: fixed transitive percolation and diluted four rankings, each
using its 512-event calibration probability from the previous audit.
Include full four rankings and Minkowski 3+1 as consistency controls.
For Minkowski, direct input is its causal relation, already transitive.
Its induced sample also has the unconditional law of a fresh uniform
sample in the same diamond. For each model, generate an independent fresh
order at each smaller size as a descriptive check of the claimed marginal.
Do not refit or condition on measured density.

Primary measure: fraction of comparable retained pairs absent in the
reconstructed order, reported as pooled loss and percentage-point loss
among all retained pairs. This is a discrepancy between the two
finite-order laws at these probabilities, not a continuum-limit test.
Secondary measures: global triple-chain fraction and number of open
intervals of exact interior cardinalities 8, 16 and 32. Report parent-level
means and a descriptive paired percentile bootstrap interval on the
pair-fraction gap using 2,000 resamples. Interval counts need not be
monotone because shrinking intervals can move between cardinalities.

Validation: each reconstructed relation must be present in the inherited
order, controls must have zero lost pairs, and the 3-node path witness
must lose the relation of its endpoints when deleting the middle vertex
before closure. Check each recorded parent closure against a separate
forward-intermediate closure implementation.

Run `node tools/resolution_restriction_20261201.js`.
