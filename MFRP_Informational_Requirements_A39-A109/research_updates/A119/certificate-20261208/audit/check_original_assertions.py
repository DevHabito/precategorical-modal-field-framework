"""Red-team test of the published runner in separate temporary copies."""
from pathlib import Path
import json
import shutil
import subprocess
import sys
import tempfile

HERE=Path(__file__).resolve().parent
if __name__=='__main__':
    with tempfile.TemporaryDirectory() as tmp:
        d=Path(tmp)
        shutil.copyfile(HERE/'certify.py',d/'certify.py')
        rows=json.loads((HERE/'certificates.json').read_text())
        rows[0]['reciprocal']=[[0,0,'-1/1000000']]
        (d/'certificates.json').write_text(json.dumps(rows))
        normal=subprocess.run([sys.executable,'certify.py'],cwd=d,capture_output=True,text=True)
        optimized=subprocess.run([sys.executable,'-O','certify.py'],cwd=d,capture_output=True,text=True)
        if normal.returncode==0 or 'AssertionError' not in normal.stderr:
            raise SystemExit('expected rejection of broken witness in normal run')
        if optimized.returncode!=0 or 'PASS: 25 exact rectangles' not in optimized.stdout:
            raise SystemExit('original behavior changed; review reproduction')
        first=optimized.stdout.splitlines()[0]
        print('CONFIRMED: the original runner falsely passes an invalid witness under python -O.')
        print(first)
