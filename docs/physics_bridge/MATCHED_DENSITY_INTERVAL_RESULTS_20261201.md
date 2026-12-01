# Matched-density interval comparison in 3+1

The design and diagnostics were frozen before execution in the
[protocol](MATCHED_DENSITY_INTERVAL_PROTOCOL_20261201.md). The complete
[JSON result](MATCHED_DENSITY_INTERVAL_RESULTS_20261201.json) records the
histograms, calibration values and parent bootstrap contrasts.

Both candidate families passed the global density tolerance at both sizes.
The percolation interiors have much higher motif fractions than the reference.
The ranking interiors are closer at 32 elements for N=512, but they are
less abundant and the smaller intervals retain a systematic motif discrepancy.

| Parent N | Model | Test global pair fraction | Interior size | Mean intervals per parent | Eligible parents | Interior pairs | Interior triples | Coverage flag |
| ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| 256 | minkowski | 10.169% | 8 | 41.34 | 64 | 9.917% | 0.275% | — |
| 256 | minkowski | 10.169% | 16 | 10.67 | 64 | 10.151% | 0.282% | — |
| 256 | minkowski | 10.169% | 32 | 1.86 | 49 | 9.694% | 0.248% | — |
| 256 | percolation | 9.584% | 8 | 53.92 | 64 | 62.510% | 36.706% | — |
| 256 | percolation | 9.584% | 16 | 4.72 | 56 | 43.842% | 15.969% | low |
| 256 | percolation | 9.584% | 32 | 0.06 | 4 | 27.823% | 5.852% | low |
| 256 | rankings | 10.004% | 8 | 37.30 | 64 | 12.948% | 0.476% | — |
| 256 | rankings | 10.004% | 16 | 8.50 | 64 | 11.923% | 0.411% | — |
| 256 | rankings | 10.004% | 32 | 0.98 | 36 | 10.701% | 0.365% | — |
| 512 | minkowski | 10.102% | 8 | 221.97 | 64 | 10.145% | 0.310% | — |
| 512 | minkowski | 10.102% | 16 | 80.45 | 64 | 10.257% | 0.312% | — |
| 512 | minkowski | 10.102% | 32 | 23.03 | 64 | 10.078% | 0.296% | — |
| 512 | percolation | 10.334% | 8 | 404.22 | 64 | 67.642% | 44.618% | — |
| 512 | percolation | 10.334% | 16 | 66.84 | 64 | 44.535% | 17.025% | — |
| 512 | percolation | 10.334% | 32 | 4.72 | 57 | 29.878% | 6.929% | low |
| 512 | rankings | 9.765% | 8 | 209.31 | 64 | 12.710% | 0.492% | — |
| 512 | rankings | 9.765% | 16 | 64.48 | 64 | 11.167% | 0.391% | — |
| 512 | rankings | 9.765% | 32 | 13.95 | 64 | 9.899% | 0.304% | — |

At N=512, the four-ranking model with bond retention yields 13.95 of the
32-element intervals per parent versus 23.03 in Minkowski, a ratio of
about 0.606. Each of the 64 test parents in both ensembles contributes.
The descriptive bootstrap intervals for the two motif differences include
zero at that cardinality. This is not an equivalence test, and there is
still a substantial difference in interval abundance. At 8 and 16
elements the two motif contrasts remain positive in the same ensemble.

Percolation yields many more 8-element intervals at N=512, but their
mean interior pair fraction is 67.64% versus 10.14% for Minkowski.
At 32 elements its coverage falls below the prespecified requirement.
The comparison is not explained by a failure to match global density.

The experiment uses independent finite parent orders and recalibrates
candidate probabilities by size. It does not demonstrate a fixed law with
a continuum limit. Bootstrap intervals describe conditional contrasts
among parents with qualifying intervals. The interval histogram diagnoses
coverage separately, and we do not claim a joint equivalence test.
