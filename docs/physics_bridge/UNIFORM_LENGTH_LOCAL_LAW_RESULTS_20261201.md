# Uniform-length model: conditional interval law results

The [frozen protocol](UNIFORM_LENGTH_LOCAL_LAW_PROTOCOL_20261201.md) derives
the chain probabilities and the expected abundance of each interval size
from the endpoint marks. The [machine results](UNIFORM_LENGTH_LOCAL_LAW_RESULTS_20261201.json)
give the full statistics. No parameter was estimated from these data.

| Interior size | Predicted count per parent | Observed count per parent | Predicted pairs | Observed pairs | Predicted triples | Observed triples |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 8 | 206.75 | 205.88 | 5.728% | 5.718% | 0.0453% | 0.0470% |
| 16 | 71.24 | 72.25 | 6.758% | 6.844% | 0.0719% | 0.0729% |
| 32 | 18.10 | 18.61 | 7.673% | 7.647% | 0.1046% | 0.1059% |

The six one-axis conditional Monte Carlo comparisons were within 1.35
binomial standard errors of their predictions. All nine parent-level
residual means were within 1.1 descriptive standard errors of zero.
These are descriptive checks, not a joint equivalence test. The run
reproduced byte-for-byte on repeat. Rational computations independently
confirmed the one-axis identities at widths a/2 and 2a.

## Endpoint dependence is exact

If all four free widths are at most a, the pair fraction in expectation
is 1/648 (about 0.1543%) and the fully ordered triple fraction is
1/10935000. These are conditional expectations at any fixed admissible
count of interior events. If all widths equal 2a, the one-axis pair
probability for a specified direction is 7/27, so the four-axis unordered
pair fraction is 4802/531441 (about 0.9036%). The latter differs from
the former. Continuity gives different probabilities on neighborhoods
of these two regimes, both in the support of the model's endpoint marks.
For the present a, the associated inclusion probabilities are strictly
between zero and one. Thus both neighborhoods also have positive
conditional probability at any admissible interior cardinality.

Under uniform sampling in a flat Minkowski diamond, the interior between
fixed timelike-separated endpoints is itself a diamond. Conditional on
interior cardinality the interior marks are uniform there. Translations,
Lorentz transformations and dilation map this diamond's causal order and
normalized volume to the unit diamond. The corresponding interior order
law is independent of the endpoint separation. The expected pair
fraction in 3+1 is 0.10 (see section 4.1 of
[Surya's review](https://doi.org/10.1007/s41114-019-0023-1)).

The endpoint-sensitive law is therefore a concrete obstruction for this
specific generator, in addition to the measured difference in pooled
interval statistics. The widths are hidden marks of the model. We have
not inferred them from an unlabeled causal order or shown that all
relational generators share this obstruction. The construction uses
IID random intervals, a setting developed for interval orders by
[Janson](https://arxiv.org/abs/1104.1264).
