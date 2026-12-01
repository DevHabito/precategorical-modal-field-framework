# Matched-density causal interval comparison in 3+1

This follow-up asks whether two coordinate-free generators reproduce the
order *inside* intervals after their whole-order pair fraction has been
matched. It does not test emergence of temporal orientation.

- Parent sizes: 256 and 512. Use 24 calibration parents at each size,
  64 fresh test parents per model and size, and separate deterministic streams.
- Reference: uniform samples in a flat Minkowski 3+1 causal diamond.
- Candidates: transitive percolation and the intersection of four
  independent rankings with each compatible direct bond retained with
  probability p before transitive closure. At p=1 the latter recovers the
  original four-ranking order.
- Fit each candidate separately at each parent size by bisection on its
  mean global pair fraction, targeting the analytic 3+1 value 0.10.
  Use common random numbers across calibration trials. Freeze both fitted
  values before evaluating the test parents. This deliberate size-by-size
  calibration tests shape after matching, not scale transfer of a fixed rule.
- An open interval consists of the vertices strictly between a comparable
  endpoint pair. Enumerate all endpoint pairs and count intervals by
  interior cardinality. For exactly 8, 16 and 32 interior elements,
  measure comparable pairs and three-element chains as fractions of all
  possible pairs and triples, respectively.
- Average interval statistics within each parent before averaging across
  parents. Report parents with eligible intervals and mean interval counts
  including zeros. Resample independent parent means, separately for
  candidate and reference, for descriptive 95 percent bootstrap intervals
  on contrasts. These intervals are unadjusted for multiple comparisons.
- Mark a size as density matched if the test global fractions differ
  by at most 0.01 absolute. Flag low coverage when fewer than 32 test
  parents contribute or the mean interval count is below half the reference
  for that cardinality. Report those contrasts, but do not use them as
  evidence of agreement. This test has no geometry acceptance threshold.

Reproduce with `node tools/matched_density_intervals_20261201.js`.
