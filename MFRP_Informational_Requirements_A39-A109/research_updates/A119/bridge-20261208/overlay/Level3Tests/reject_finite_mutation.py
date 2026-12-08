from pathlib import Path
from tempfile import TemporaryDirectory
import subprocess

source=Path('PrecategoryFormal/A118A119Original.lean').read_text()
before='(a-1)*a^k+(1/M)*(1-a^M)'
after='(a-1)*a^k+(1/M)'
if source.count(before)!=1:
    raise SystemExit('Could not locate the unique finite node increment.')
prefix=source.split('def responseLevel',1)[0]
theorem=source.split('/-- The finite node increment',1)[1].split('/-- Formulation with',1)[0]
theorem=theorem[theorem.index('theorem node_increment'):]
mutated=prefix.replace(before,after)+theorem+'\nend\nend PrecategoryFormal.A118A119Original\n'
with TemporaryDirectory() as tmp:
    path=Path(tmp)/'MutatedFinite.lean'
    path.write_text(mutated)
    result=subprocess.run(['lake','env','lean',str(path)],capture_output=True,text=True)
    output=result.stdout+result.stderr
    print(output.replace(str(path),path.name),end='')
    if result.returncode==0 or 'unsolved goals' not in output:
        raise SystemExit('The mutation did not produce the expected rejection.')
print('PASS: Lean rejected dropping a^M from the original finite node increment.')
