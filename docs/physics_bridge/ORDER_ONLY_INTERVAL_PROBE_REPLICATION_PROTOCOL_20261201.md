# Prospective replication of the order-only interval probe

Use the original probe design with 128 endpoint candidates, 256
measurement events and 512 probe events per independent parent.
Focus on exactly 8 measurement events, the original primary cardinality.
Keep the low probe band P <= 12 and high band P >= 20. Keep the model
parameter and estimators unchanged. Use 2,048 fresh parents per
model and 10,000 resamples of whole parents with separate seeds.

Primary contrast: high-minus-low inside the uniform-length model minus
high-minus-low inside Minkowski. Count evidence of a positive difference
if the lower endpoint of the 95 percent parent-bootstrap percentile
interval is above zero. Report both individual contrasts as descriptive
checks. In the pilot the difference had roughly 0.9 percentage points
standard error. As a rough planning approximation, 16 times more parents
reduces that to about 0.23 points, compared with the projected 0.895-point
effect. This is a precision heuristic, not a guarantee of detection.

No pilot parent is reused. The pilot's post-test latent-mark diagnostic
is a prediction to compare with, not an input to the order-only statistic.
This protocol and the replication flag are recorded before execution.
Run `node tools/order_only_interval_probe_20261201.js --replicate`.
