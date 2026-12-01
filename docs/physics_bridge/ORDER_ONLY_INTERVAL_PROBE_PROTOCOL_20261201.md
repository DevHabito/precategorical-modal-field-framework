# Order-only test of conditional interval shape

Keep the uniform-length model and parameter from the prior local-law audit.
Use flat Minkowski 3+1 as a control. For each of 128 independent parents per
model with 896 IID events, randomly partition the order, independent of its
relations, into 128 endpoint candidates, 256 interior measurement events,
and 512 probe events. The diagnostic receives only an order matrix and that
partition.

Enumerate comparable endpoint pairs. Keep pairs with exactly m measurement
events strictly inside, for m=8 (primary) and m=16 (secondary). Define
low probe occupancy by P <= 1.5m and high occupancy by P >= 2.5m. Exclude
the middle band from the high-minus-low contrast. Measure pair fractions
inside the measurement intervals. Pool intervals within each band and use
4,000 independent-parent bootstrap replicates to describe uncertainty for
each model contrast and their difference. Resampling preserves dependence
between intervals from the same parent. No equivalence margin or tuning
uses these samples.

Conditional on an endpoint pair, the probe group and measurement group
are independent. Conditional on measurement cardinality, the interior
measurement marks are IID inside the interval, up to relabeling. In flat
Minkowski, all nondegenerate causal diamonds are similar by Poincare
transformations and dilation, hence the conditional mean pair fraction is
0.10 in either probe band. This is a population benchmark, not a claim that
finite sample contrasts are exactly zero. For the mark generator, probe
occupancy estimates the interval mass without access to the hidden mark
widths. Dependence on width does not by itself fix the magnitude or sign
of the probe contrast.

Check invariant diagnostics under an order reversal (keeping the same
partition), and verify that a hand-constructed chain is assigned to each
probe band at fixed measurement cardinality. Report the numbers of parents
and intervals that contribute in each band. Run
`node tools/order_only_interval_probe_20261201.js`.
