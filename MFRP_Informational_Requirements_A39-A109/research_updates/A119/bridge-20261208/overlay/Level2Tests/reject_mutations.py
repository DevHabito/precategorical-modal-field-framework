"""Verify that Lean rejects a wrong-sign and a wrong-positive witness."""
from pathlib import Path
import re
import subprocess
import tempfile

source=Path('A119/Even04.lean').read_text()
head=re.search(r'(private def even4Q : Table := \[\n  \[)([0-9]+(?:/[0-9]+)?)',source)
if head is None:
    raise SystemExit('Could not locate positive coefficient in even4Q.')
with tempfile.TemporaryDirectory() as tmp:
    path=Path(tmp)/'Mutated.lean'
    for title,mutation in [
        ('negative Bernstein coefficient',f'(-{head[2]})'),
        ('different positive Bernstein coefficient',f'({head[2]} + 1)'),
    ]:
        path.write_text(source[:head.start(2)]+mutation+source[head.end(2):])
        run=subprocess.run(['lake','env','lean',str(path)],capture_output=True,text=True)
        details=run.stdout+run.stderr
        if run.returncode==0 or 'unsolved goals' not in details:
            raise SystemExit(f'Mutation not rejected as expected: {title}\n{details}')
        print(f'PASS: Lean rejected {title}')
