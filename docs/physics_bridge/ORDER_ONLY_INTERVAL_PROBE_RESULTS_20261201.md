# Order-only probe: inconclusive at the planned sample size

The [frozen protocol](ORDER_ONLY_INTERVAL_PROBE_PROTOCOL_20261201.md) tests
whether an independent probe occupancy predicts the internal pair fraction
at fixed measurement cardinality. The [machine results](ORDER_ONLY_INTERVAL_PROBE_RESULTS_20261201.json)
record band sizes, event-pair counts and all bootstrap contrasts.

| Internal count | Model | Intervals low/high | Pair fraction low | Pair fraction high | High minus low (pp) | Descriptive 95% bootstrap (pp) |
| ---: | --- | ---: | ---: | ---: | ---: | ---: |
| 8 | Minkowski | 530 / 284 | 9.33% | 10.59% | +1.26 | -0.08 to +2.64 |
| 8 | Uniform lengths | 461 / 257 | 7.11% | 7.09% | -0.02 | -1.10 to +1.05 |
| 16 | Minkowski | 95 / 58 | 9.48% | 10.60% | +1.12 | -0.64 to +2.95 |
| 16 | Uniform lengths | 92 / 54 | 7.21% | 8.07% | +0.86 | -0.89 to +2.60 |

The differences of contrasts also straddle zero at both settings. The
lower baseline internal densities of the generator remain visible; the
test addressed dependence within the generator at fixed cardinality.
This outcome neither detects such dependence from the probe nor
establishes independence. The control has zero conditional contrast
in the population under uniform sampling in a flat diamond.

A separate **post-test** diagnostic used the previous analytic local
law and hidden marks. Sample independent labeled endpoint pairs. Given
endpoints with interval mass q, weight the local expected pair fraction
by the binomial probability of exactly m measurement points and the
independent binomial probability of falling in each probe band. Average
numerators and weights separately. This estimates the population target
of the pooled contrast, without fitting to the order-only outcomes.
It predicts **+0.895 pp** at m=8 and **+0.643 pp** at m=16. Both values
are inside the observed candidate intervals, as is zero. The small
Monte Carlo errors of the post-test integration are not uncertainties
for the order-only contrast. The estimate suggests a positive contrast
too small for a clear separation in this run.
[Diagnostic data](ORDER_ONLY_PROBE_EFFECT_20261201.json).

Reproduce with:
- `node tools/order_only_interval_probe_20261201.js`
- `node tools/order_only_probe_effect_20261201.js`

A prospective replication can use the projected effect size to set
precision and make the probe contrast the single primary outcome.
