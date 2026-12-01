# Projective mark rules with matched global density

Each event receives four independent start marks uniformly distributed
on [0,1]. On each mark, it has an interval starting at that mark. One
event precedes another when its four intervals all end strictly before
the other event's corresponding starts. These are internal numerical
marks, not spacetime positions. Each individual mark defines an interval
order in the sense used in the literature on semiorders and interval orders.

Compare fixed interval lengths g and lengths independently uniform on
[0,a], with independent marks across events and axes. Each relation uses
only two events, and the rule is transitive because lengths are nonnegative.
Consequently restriction with retained marks is exact, and unconditionally
uniform deletion has the same law as a fresh sample at the smaller size.

For either law a specified direction on one axis has probability
E[(1-L)^2]/2, by integrating two independent uniform start marks. Across
four independent axes and both possible directions, the global pair
fraction in expectation is E[(1-L)^2]^4 / 8. Set it to 0.10 analytically
using (1-g)^2 or 1-a+a^2/3. Fix both lengths before any test. This density
calibration holds at all sample sizes.

Compare with Minkowski 3+1 at parent sizes 256 and 512, with 64 independent
parents per size and model. Record global pair fraction, global triple-chain
fraction, and mean largest chain. Repeat the previous audit's three exact
open-interval cardinalities 8, 16 and 32, and its within-parent motif means,
eligible parent count, and mean interval abundance. These are exploratory
descriptive comparisons, with no pass threshold and no fitted interval
statistics. Verify pairwise deletion consistency and transitivity on
sample inputs, plus the univariate exact density equation.

The fixed positive gap bounds every chain by ceil(1/g), independently of
sample size. Uniform lengths extending down to zero avoid this specific
obstruction: any prescribed finite chain has positive probability, by
separating starts and choosing lengths short enough. This does not specify
an asymptotic height law.

Run `node tools/projective_mark_rules_20261201.js`.
