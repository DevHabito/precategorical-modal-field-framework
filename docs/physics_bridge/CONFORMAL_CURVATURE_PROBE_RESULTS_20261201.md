# Order-only probe on a curved conformal control

The [frozen protocol](CONFORMAL_CURVATURE_PROBE_PROTOCOL_20261201.md)
compares the same coordinate diamond in flat space and in the conformal
metric with beta=1. Both samples are uniform in their own physical
volume. The [machine output](CONFORMAL_CURVATURE_PROBE_RESULTS_20261201.json)
records all seeds, support and moment checks, band counts and bootstrap
estimates. This mode labels the curved control as candidate in the
shared output schema.

| Model | Low-band intervals | High-band intervals | Low pair fraction | High pair fraction | High minus low (pp) | Parent-bootstrap 95% (pp) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Minkowski 3+1 | 8,049 | 4,356 | 10.176% | 9.814% | -0.362 | -0.717 to +0.007 |
| Conformal curved control | 9,780 | 5,539 | 10.282% | 10.269% | -0.012 | -0.335 to +0.296 |

The primary curved-minus-flat difference of contrasts is **+0.349 pp**,
with descriptive 95 percent interval **-0.140 to +0.823 pp**. The
comparison is inconclusive. The curved control produced 15,319 eligible
intervals across the two bands versus 12,405 for the flat sample, about
23.5 percent more. This is a descriptive count difference, not a
separately tested outcome.

The sampler's time mean was 0.271961 versus quadrature 0.272101. The
normalized second radial moment was 0.601193 versus the uniform-ball
value 0.6; all sampled points lay in the parent coordinate diamond.
At fixed coordinates both metrics give identical order, by construction.
Any statistical differences come from the volume measure used to draw
the events.

The order-only contrast previously distinguished the marked generator
from the uniform flat reference. This run does not show that the
contrast is a curvature estimator, nor that it is invariant under
curvature. It concerns one metric, one parent region and one interior
cardinality. Interval counts and conditional pair fractions probe
different aspects of the sampled geometry.
