# Python audit reproduction

The scripts were checked with Python 3.12 and SymPy 1.14.0. NumPy 2.3.5 is needed only to search again for a Chebyshev reciprocal. The baseline, the saved Chebyshev witnesses, and the independent audit do not depend on numerical sampling.

From this directory:

```sh
python -m pip install -r requirements.txt
python baseline/a119_global_critical_xi_positivity_audit.py
cmp baseline/reference.json baseline/A119_EXACT_AUDIT_RESULTS_20260915.json
python certify.py
python audit.py
python red_audit.py --output reproduced.json
cmp reproduced.json red_audit_exact.json
python -O red_audit.py --output optimized.json
cmp optimized.json red_audit_exact.json
python check_original_assertions.py
```

Run the historical suite without `-O`. The last command reproduces an earlier false pass in a temporary directory; the independent verifier uses explicit checks and rejects invalid input in either mode. The generated output files need not be added to Git.
