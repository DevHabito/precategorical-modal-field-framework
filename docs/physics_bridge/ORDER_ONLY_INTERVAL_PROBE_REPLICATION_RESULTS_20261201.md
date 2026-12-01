# Independent replication of the order-only interval probe

The [frozen replication protocol](ORDER_ONLY_INTERVAL_PROBE_REPLICATION_PROTOCOL_20261201.md)
uses 2,048 fresh parents per model with one primary cardinality, m=8,
and the same low and high probe bands as the pilot. All counts,
seeds and bootstrap settings appear in the
[machine results](ORDER_ONLY_INTERVAL_PROBE_REPLICATION_RESULTS_20261201.json).

| Model | Low-band intervals | High-band intervals | Low pair fraction | High pair fraction | High minus low (pp) | Descriptive 95% parent-bootstrap (pp) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Minkowski 3+1 | 8,053 | 4,257 | 10.076% | 10.277% | +0.202 | -0.153 to +0.556 |
| Uniform-length marks | 7,418 | 3,629 | 6.191% | 7.188% | +0.997 | +0.709 to +1.288 |

The primary difference of contrasts is **+0.796 pp**, with a
parent-bootstrap interval of **+0.338 to +1.252 pp**. It meets the
prospective criterion. The candidate's contrast is compatible with
the earlier latent-mark prediction of **+0.895 pp**, which was computed
independently of this replication and not passed to the statistic.
The Minkowski contrast is compatible with its population value of zero.

The test receives only the order and an independent random partition
into endpoint, measurement and probe sets. In the tested generator,
an independent order-based occupancy proxy detects conditional
variation at fixed measurement cardinality. The experiment does not
recover hidden widths from individual intervals or establish a
universal criterion for spacetime emergence. It compares one model
with a flat uniform reference and estimates a pooled contrast; the
bootstrap resamples entire parents rather than treating overlapping
intervals as IID.

Reproduce with `node tools/order_only_interval_probe_20261201.js --replicate`.
The original command without the flag returns the unchanged pilot data.
