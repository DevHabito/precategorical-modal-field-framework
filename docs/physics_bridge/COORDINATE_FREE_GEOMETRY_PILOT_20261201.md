# Coordinate-free geometry pilot

Research question: which relational generators, given counting measure,
produce stable order statistics resembling a flat four-dimensional causal diamond?

This exploratory benchmark extends the approach of A11 to 3+1 across three
cardinalities. A11 already used transitive percolation and included 4D as a
diagnostic. Here we keep the fitted bond probability fixed across sizes and
include the intersection of four independent rankings.

## Design

- Positive control: independent uniform points in a flat 3+1 Alexandrov
  interval, conditional on sample size. Positions are used only to construct
  this control's order.
- Fixed transitive percolation: connect each label pair in its forward
  direction with probability p, then take transitive closure. Fit p to a
  pair fraction of 0.10 using 12 calibration replicates at N=128 and a
  fixed seed. Freeze p=0.02648773193359375 for all tests.
- Four rankings: intersect four independent uniform total orders. Relabel
  by the first order and sample three independent permutations in that
  labeling. The rankings supply order structure by construction.
- Use counting measure and 32 new samples per model and size. Diagnostics
  are comparable unordered pairs divided by all pairs, fully ordered
  triples divided by all triples, and the largest chain length. Deterministic
  chain and antichain checks validate the metric conventions.

Reproduce with `node tools/coordinate_free_geometry_pilot_20261201.js`.
The program outputs seeds, settings, means and descriptive quantiles.

## Observed means

| Model | N | Comparable pair fraction | Three-element chain fraction | Longest chain |
| --- | ---: | ---: | ---: | ---: |
| minkowski | 128 | 0.10408 | 0.00308 | 5.22 |
| minkowski | 256 | 0.10099 | 0.00299 | 6.69 |
| minkowski | 512 | 0.09896 | 0.00275 | 8.16 |
| percolation | 128 | 0.09106 | 0.00388 | 8.56 |
| percolation | 256 | 0.24253 | 0.01896 | 16.00 |
| percolation | 512 | 0.50353 | 0.11178 | 29.13 |
| rankings | 128 | 0.12433 | 0.00466 | 5.69 |
| rankings | 256 | 0.11971 | 0.00428 | 7.22 |
| rankings | 512 | 0.12555 | 0.00467 | 8.63 |

## Exact reference checks

For four rankings the expected pair fraction is 1/8 and the expected triple
fraction is 1/216. Conditional on the order in the first ranking, each of
the other three rankings must agree on all elements of the chosen subset.
For a subset of size j this occurs with probability (1/j!)^3.

For fixed p > 0, the mean pair fraction in transitive percolation tends
to one. For labels i < j, each intermediate vertex gives an independent
two-edge path with probability p^2. Thus the probability that i and j are
incomparable is at most (1-p)(1-p^2)^(j-i-1). Summing over pairs bounds the
expected incomparable fraction by 2(1-p)/((N-1)p^2). This conclusion
concerns fixed p and leaves scale-dependent continuum limits open.

## Boundary and next test

The percolation calibration does not transfer across sizes. The rankings
remain closer in chain height and exhibit stable motif fractions, but both
fractions differ from the positive-control values. The pilot uses whole
finite orders at different sizes and gives no test of internal scale,
a volume calibration or a derivation of temporal orientation. There is no
formal pass threshold, and quantiles describe sample spread rather than
confidence intervals on the means.

A prospective comparison can match density on a separate calibration set
and then compare the distribution of interval sizes and three-element
chains inside intervals of fixed cardinality. Record interval coverage as
well, so a generator cannot appear successful merely by producing few
usable intervals.

References: [Rideout and Sorkin, classical sequential growth](https://arxiv.org/abs/gr-qc/9904062);
[Rideout and Sorkin, continuum limit](https://arxiv.org/abs/gr-qc/0003117).
