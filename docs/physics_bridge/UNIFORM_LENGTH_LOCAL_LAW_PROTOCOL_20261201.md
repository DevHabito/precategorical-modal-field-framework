# Conditional interval law for the uniform-length mark model

Keep the previous uniform-length parameter a, the same four independent
axes, and 512 events per parent. Enumerate comparable endpoint pairs in
64 new parents. Compare predicted and observed counts for exactly 8,
16 and 32 proper interior events and compare pooled motif fractions at
those same cardinalities. Freeze this procedure before generating data.

For endpoints X preceding Y, the free width on axis i is
w_i = start(Y_i) - end(X_i). Interior marks in each axis have shifted
start s >= 0, length 0 <= l <= a, and s+l <= w_i. Write

A(w) = [w^2 - (w-a)_+^2]/2.

The original start-length density is 1/a on its rectangular support,
so the probability that a fresh event lies in the full interval is
product_i[A(w_i)/a]. The interior count is binomial with N-2 trials
conditional on endpoints. The expected aggregate count of size-m
intervals is verified by summing the endpoint-specific binomial
probabilities; observations sharing endpoints are not treated as independent.

Conditional on an endpoint pair and its interior membership, the interior
marks are IID draws from the truncated rectangles, equivalently draws
from the truncated start-length triangles on each axis. For a specified
chain of k sampled interior elements on a single axis, write

B_k(w) = sum_{j=0}^k (-1)^j choose(k,j) (w-ja)_+^(2k)/(2k)!.

Before the upper bounds on lengths, the k lengths and k preceding gaps
are nonnegative with sum at most w, hence a 2k-dimensional simplex.
Inclusion-exclusion translates each selected length by a and gives B_k.
Divide by A(w)^k for the conditional probability of a specified chain.
All four axes must agree on a single chain permutation, so the expected
unordered k-chain fraction is k! product_i[B_k(w_i)/A(w_i)^k].

If all four widths are at most a, these probabilities are independent
of their values. At k=2 and k=3 they are respectively 1/648 and 1/10935000.
These statements apply to that explicit endpoint regime and do not say
that every interval of small observed cardinality lies in it.

As an independent conditional simulation, sample starts and lengths by
rejection in three one-axis widths a/2, 2a and 8a. Count the fraction
of specified chains among 200,000 independent trials for each width
and k in {2,3}. Compare with the analytical probability and report
binomial standard errors. Also check the two small-width identities.

For the parent audit, pool interval motif fractions in each cardinality
bin, weighting each interval equally. Compare observed totals with the
sum of their conditional predictions. Report the mean residual in totals
per parent and its descriptive standard error across independent parents.
The pooled ratio is descriptive; conditional expectations apply to each
endpoint pair, not to a randomly reweighted parent with a fixed bin count.

Run `node tools/uniform_length_local_law_20261201.js`.
