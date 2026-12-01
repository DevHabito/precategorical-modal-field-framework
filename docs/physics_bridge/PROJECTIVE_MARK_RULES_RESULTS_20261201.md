# Projective mark rules with matched global density

We tested the [frozen protocol](PROJECTIVE_MARK_RULES_PROTOCOL_20261201.md)
on independent samples. The [machine output](PROJECTIVE_MARK_RULES_RESULTS_20261201.json)
gives the exact simulation settings and all descriptive summaries.
The gap is 0.0275075275; the uniform length support is [0, 0.0552769030].

| Parent N | Model | Global pair fraction | Mean height | Interior size | Eligible parents | Mean count | Interior pair fraction | Interior triple fraction |
| ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 256 | minkowski | 10.201% | 6.69 | 8 | 64 | 40.97 | 9.966% | 0.286% |
| 256 | minkowski | 10.201% | 6.69 | 16 | 64 | 12.44 | 10.025% | 0.282% |
| 256 | minkowski | 10.201% | 6.69 | 32 | 57 | 2.41 | 9.635% | 0.239% |
| 256 | fixedGap | 9.788% | 5.83 | 8 | 64 | 35.25 | 6.349% | 0.055% |
| 256 | fixedGap | 9.788% | 5.83 | 16 | 64 | 8.31 | 7.796% | 0.108% |
| 256 | fixedGap | 9.788% | 5.83 | 32 | 44 | 1.36 | 7.785% | 0.108% |
| 256 | uniformLength | 9.725% | 5.78 | 8 | 64 | 34.28 | 6.340% | 0.076% |
| 256 | uniformLength | 9.725% | 5.78 | 16 | 64 | 8.80 | 7.404% | 0.094% |
| 256 | uniformLength | 9.725% | 5.78 | 32 | 45 | 1.28 | 7.275% | 0.092% |
| 512 | minkowski | 9.992% | 8.08 | 8 | 64 | 220.62 | 9.895% | 0.254% |
| 512 | minkowski | 9.992% | 8.08 | 16 | 64 | 79.22 | 9.866% | 0.271% |
| 512 | minkowski | 9.992% | 8.08 | 32 | 64 | 21.45 | 10.079% | 0.289% |
| 512 | fixedGap | 9.988% | 6.88 | 8 | 64 | 205.34 | 5.364% | 0.030% |
| 512 | fixedGap | 9.988% | 6.88 | 16 | 64 | 71.28 | 6.788% | 0.062% |
| 512 | fixedGap | 9.988% | 6.88 | 32 | 64 | 18.02 | 7.713% | 0.104% |
| 512 | uniformLength | 9.960% | 7.05 | 8 | 64 | 201.77 | 5.883% | 0.040% |
| 512 | uniformLength | 9.960% | 7.05 | 16 | 64 | 70.20 | 6.842% | 0.077% |
| 512 | uniformLength | 9.960% | 7.05 | 32 | 64 | 17.50 | 7.728% | 0.107% |

## Structural interpretation

Unlike the diluted-bond rank model, both new laws restrict exactly.
The relation depends only on the retained marks, and each subset of
IID marks has the smaller IID law. Both have expected pair fraction
0.10 independent of N. The interval benchmark still distinguishes both
candidates from the flat reference. With 512 parent events both rules
produce fewer comparable pairs and three-element chains within intervals
at all three reported cardinalities. These differences are descriptive.

For fixed g and endpoint starts X and Y, the interior starts lie in a
box with widths L_i = Y_i - X_i - 2g. Conditional on the endpoints and
a positive interior cardinality, the interior marks are IID uniform in
that box, up to relabeling. For positive widths the exact pair probability
is prod_i(max(0, 1-g/L_i)^2)/8. In particular if one width is at most g,
the interior is an antichain. The fixed mark gap imposes a size-dependent
penalty on the inside of each interval without breaking restriction.

The fixed gap also enforces a hard height cap of 37. For any height k,
successive starts must differ by more than g on each axis, so 1 > (k-1)g.
The random-length model has no such finite support bound: for each k,
force starts into k small separated boxes and all assigned lengths below
the separation. This is a positive-probability event, but gives no
assertion about typical chain-height scaling. Both laws use numerical
marks and an oriented rule at their input, so the experiment says nothing
about emergence of temporal orientation.

An independent check on the global triple statistic follows by spacing
three ordered starts on one axis. For given first two lengths L1,L2 the
ordered simplex has volume (1-L1-L2)^3/6 (here L1+L2 < 1). Therefore the
global fully ordered triple fraction in expectation is
(E[(1-L1-L2)^3])^4/216. This gives 0.23477% for fixed lengths and
0.23560% for uniform lengths. At N=512 both measured values are 0.235%
to three decimal places. No triple or interval statistics were used in
choosing either model parameter.
