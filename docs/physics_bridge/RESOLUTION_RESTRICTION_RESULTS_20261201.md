# Results of the paired resolution restriction test

The [protocol](RESOLUTION_RESTRICTION_PROTOCOL_20261201.md) was fixed before
execution. Each comparison takes a new uniform subset of an independently
generated 512-event parent. Both methods use the same surviving labels and
the same retained direct-bond draws. The [full machine output](RESOLUTION_RESTRICTION_RESULTS_20261201.json)
also includes triple-chain fractions and interval counts.

| Model | Retained | Inherited pairs | Reconstructed pairs | Independent fresh pairs | Fraction of inherited pairs lost | Descriptive 95% gap in percentage points |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| minkowski | 128 | 9.393% | 9.393% | 9.956% | 0.00% | 0.000 to 0.000 |
| minkowski | 256 | 10.135% | 10.135% | 9.876% | 0.00% | 0.000 to 0.000 |
| fullRankings | 128 | 12.230% | 12.230% | 12.706% | 0.00% | 0.000 to 0.000 |
| fullRankings | 256 | 12.407% | 12.407% | 12.426% | 0.00% | 0.000 to 0.000 |
| percolation | 128 | 10.566% | 1.807% | 1.802% | 82.90% | 8.385 to 9.161 |
| percolation | 256 | 10.229% | 3.134% | 3.194% | 69.36% | 6.805 to 7.387 |
| rankings | 128 | 10.092% | 8.949% | 8.767% | 11.33% | 1.091 to 1.195 |
| rankings | 256 | 10.243% | 9.622% | 9.579% | 6.06% | 0.598 to 0.644 |

The independent draws are a descriptive marginal check. The exact
coupling gives reconstruction as a subrelation of inheritance on every
sample. For the two fixed interior probabilities, the discrepancy also
has a finite mathematical witness. With a retained pair and a deleted
intermediate vertex in compatible order, retain the two path bonds and
omit all other direct bonds. That event has positive probability. In
the rankings model, the compatible relative orders also have positive
probability. Thus the fixed-probability laws are not projectively
consistent for these finite sizes: the coupled pair count is always
ordered and is strictly ordered with positive probability. This
argument applies to 2 <= retained size < parent size and 0 < p < 1.

Full four rankings and Minkowski are exact consistency controls. Their
direct input orders are already transitive, and their smaller restrictions
are distributed as fresh samples. The control result does not imply that
four rankings reproduce Minkowski. The prior interval benchmark tested
that separate question.

These are fixed-parameter finite comparisons. Running couplings and
continuum limits require different tests. Random restriction of a closed
causal set as a coarse graining is described by
[Rideout and Sorkin](https://arxiv.org/abs/gr-qc/0003117).
