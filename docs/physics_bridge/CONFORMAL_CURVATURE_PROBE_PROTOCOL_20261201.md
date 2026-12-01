# Curved conformal control for the order-only probe

Use the same parent coordinate diamond |eta| + |x| < 1 in four spacetime
dimensions. Compare Minkowski to the spatially flat conformal FLRW metric
g = exp(2 beta eta) g_flat at beta=1. Fix beta before running. This is a
constructed curved control, not a fit to a cosmological solution.

The positive conformal factor preserves causal cones and therefore preserves
the order at any fixed coordinates. The physical volume element, however,
is exp(4 beta eta) times coordinate volume. With conformal-time scale factor
exp(beta eta), the scalar curvature is 6 beta^2 exp(-2 beta eta) in the
usual FLRW convention. The experiment compares volume-uniform IID samples
conditional on N, not fixed coordinates with geometry-dependent edge rules.

The time marginal is proportional to exp(4 beta eta)(1-|eta|)^3. Its
maximum for beta>=0 is at max(0, 1 - 3/(4 beta)) with beta=0 handled
separately. Sample time by rejection and then sample the spatial ball
uniformly at radius 1-|eta|. Before analysis, check support, the time mean
against quadrature, and the normalized second radial moment against 3/5.

Run the same order-only protocol as the replication: 2,048 new parents
per model, random 128/256/512 endpoint/measurement/probe split, exactly
8 measurement events, probe bands <=12 and >=20, and 10,000 parent
bootstrap draws. Primary outcome is curved high-minus-low minus flat
high-minus-low. Use a two-sided descriptive 95% interval because no sign
is prespecified. Report both group contrasts and coverage. Do not interpret
a null as equivalence or a positive result as a universal curvature
measurement. We do not change beta in response to this run.

Run `node tools/order_only_interval_probe_20261201.js --curved`.
Curved chain abundance background:
[Roy, Sinha and Surya](https://arxiv.org/abs/1212.0631).
