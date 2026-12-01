# Conformal control: interval abundance difference replicates

The [prospective protocol](CONFORMAL_INTERVAL_ABUNDANCE_PROTOCOL_20261201.md)
uses 1,024 new parents per geometry with the same 128/256/512 split.
The [machine output](CONFORMAL_INTERVAL_ABUNDANCE_RESULTS_20261201.json)
records all seeds and statistics.

| Geometry | All size-8 intervals per parent | Eligible intervals per parent | Pooled share selected |
| --- | ---: | ---: | ---: |
| Minkowski | 9.857 | 6.002 | 60.888% |
| Conformal curved control | 11.879 | 7.229 | 60.860% |

The eligible count increases by **20.45%**, with a 95 percent parent
bootstrap interval **15.02% to 26.23%**, meeting the prospective
criterion. Before applying the bands, the descriptive increase is
20.51%. The near-equal selected shares indicate that the observed
count increase is already present without the probe-band filter.
This result concerns abundance. The previous interior-pair contrast
between these geometries remains inconclusive.

## Exact boundary of interpretation

On the same region D, let g_tilde = Omega^2 g with positive Omega,
using the same time orientation, in spacetime dimension d. The causal
relations of g and g_tilde on every fixed sample agree, and

dV(g_tilde) = Omega^d dV(g).

Thus, conditional on N, the sampling law uniform in g_tilde's volume is
exactly the law on g with density Omega^d / integral_D Omega^d dV(g)
relative to g's volume. Draw coordinates once from this common law.
Every labeled relation, and therefore every unlabeled order statistic,
agrees under the coupling. An independent random partition also agrees
if the same split is used. The argument is an identity of laws, not a
simulation result. For the present pair, the two explanations are a
volume-uniform curved sample and a flat sample weighted by exp(4 eta).

Distinguishing volume-uniform curved space from volume-uniform flat
space is compatible with this identity. Attributing the difference
to curvature from the order requires an assumption constraining
the sampling measure. No universal curvature detection claim follows.

Reproduce with `node tools/conformal_interval_abundance_20261201.js`.
