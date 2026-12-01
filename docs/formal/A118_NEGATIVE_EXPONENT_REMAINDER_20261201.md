# A118 uniform collision-power bound on the negative exponential range

Base revision: `dc40d07e7268071ee6c76e2714aeb6c658d50511`.
Evidence: analytic derivation with exact rational checks of the constants.
The [arithmetic module](../../formal/lean/PrecategoryFormal/A118NegativeExponentConstants.lean)
compiled in Lean 4.33.1 and passed `leanchecker` locally. The separate
[Python audit](../../audits/a118_negative_exponent_remainder_20261201.py)
checks the constants using `Fraction`.

Let `x` be real with `0 < x <= 1/1000`, `8 <= alpha <= 45`, and
`0 <= b <= 37/2`. These include both shifts `b = sigma` and
`b = sigma + r - 1` from the reduced A115–A118 model. Define

\[
L=\left(-\frac1{2x}+b\right)\log(1+2\alpha x),\quad
A=\alpha^2+2b\alpha,\quad B=-\frac43\alpha^3-2b\alpha^2.
\]

Then the following bound is uniform in all three parameters:

\[
\left|e^L-e^{-\alpha}(1+Ax)\right|
\le \frac{140921}{20}x^2 < 7047x^2.
\]

## Proof

Put `z = 2 alpha x`. The exact decomposition and cubic log enclosure in
[A118CollisionExponentBridge.lean](../../formal/lean/PrecategoryFormal/A118CollisionExponentBridge.lean)
give

\[
|L+\alpha-Ax-Bx^2|
\le \left(\frac{8\alpha^4}{1-z}+\frac83b\alpha^3\right)x^3.
\]

Indeed, the coefficient of the log remainder has absolute value at most
`1/(2x)` since `0 <= 2bx <= 37/1000`. Also `1-z >= 91/100`. Substitution
of the upper bounds for `alpha` and `b` gives a cubic constant less than
41,000,000. Since `|B| <= 196425` and `x <= 1/1000`, it follows that
`|L + alpha - Ax| <= 238000 x^2`.

Write `T = -alpha + Ax`. From `(alpha + 2b)x <= 82/1000` we obtain
`T <= -918 alpha/1000 <= -918/125`. Consequently
`L <= T + 238000/1000000 <= -3553/500 < -7`. The points `-alpha`, `T`,
and `L` all lie in `(-infinity,-7]`. On this interval the first and
second derivatives of the exponential are bounded by `exp(-7) < 1/1000`.
For the last inequality, the sum of the exponential series at 7 through
degree 11 already exceeds 1000. The degree-10 partial sum is below 1000
and is insufficient for this comparison.

The mean value theorem between `L` and `T`, and first-order Taylor
expansion between `-alpha` and `T`, give

\[
|e^L-e^T|\le \frac{238000}{1000}x^2,\qquad
|e^T-e^{-\alpha}(1+Ax)|\le \frac{3690^2}{2000}x^2,
\]

where `0 <= A <= 3690`. Adding the two bounds proves the claim. At `x=0`
the continuous extension has zero error, so the non-strict bound applies
there as well.

## Transfer to the reduced cofactor

With `H = 8^18`, the existing source bracket has coefficient bounds
`46H` and `768` on the two collision powers. Its rational jet has an
independently verified error below `10^10 x^2`. The new collision bound
therefore gives a bracket error below
`[10^10 + 7047(46H + 768)] x^2`. Using the existing geometric envelope,
one obtains the following mixed bound for the original normalized
reduced cofactor on the domain of the previous analytic proof:

\[
\left|\frac{J}{\tau^{h+k}}-\frac{\Lambda_p}{M}-\frac{\Xi_p}{M^2}\right|
<\frac{10^{10}+7047(46H+768)}{M^3}+750H^2(99/100)^M.
\]

The bound retains the geometric term explicitly. It uses the hypotheses,
coefficient identification, and geometric estimate in the
[source remainder proof](A115_A118_EXPLICIT_UNIFORM_CUBIC_REMAINDER_20261110.md).
The real-variable estimates are formalized in
[A118NegativeExponentTaylor.lean](../../formal/lean/PrecategoryFormal/A118NegativeExponentTaylor.lean).
The theorem `collision_power_remainder` proves the bound for every real
input in the stated domain. The theorem `weighted_collision_errors`
proves that the two power errors contribute at cubic order when multiplied
by the outer factor `x`, given bounds on their weights.

The [bracket weights module](../../formal/lean/PrecategoryFormal/A118CollisionBracketWeights.lean)
identifies the two weights by subtracting the actual `collisionBracket`
expressions. On the frozen parameter window it bounds their absolute values
by `7H` and `51`. It also proves `0 <= (1/s)^(r-1) <= H` for the allowed
contact indices. The theorem `bracket_power_replacement` combines these
bounds with the real collision-power estimates, for both offsets
`sigma` and `sigma + r - 1`, giving a uniform bound of
`(140921/20)(7H + 51)x^3` on this part of the reduced cofactor error.
The module compiled and passed the separate `leanchecker` locally.
These new bounds reduce the constant for the power replacement by more
than a factor of six relative to the earlier `46H + 768` weight sum.

The [rational jet certificate](../../formal/lean/PrecategoryFormal/A118RationalJetCertificate.lean)
checks the 53 even and 95 odd monomials against the source expression
after clearing the positive denominator `tau^2` and factoring out `x^2`.
It proves the absolute monomial bound for real inputs and checks both
constant sums by exact arithmetic. The theorem `reduced_cofactor_error`
combines the resulting `10^10 x^2` bracket bound with the power
replacement theorem and identifies the coefficient with `xiPublished`.
The reduced core has cubic remainder bounded by
`[(140921/20)(7H + 51) + 10^10] x^3`.

The original finite cofactor still needs the Lean proof of the geometric
envelope that compares it with this reduced core.
