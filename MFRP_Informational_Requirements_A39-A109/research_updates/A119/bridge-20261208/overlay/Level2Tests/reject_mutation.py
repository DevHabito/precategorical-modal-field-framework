from pathlib import Path
import subprocess
import tempfile

src = Path('PrecategoryFormal/A118A119Bridge.lean').read_text()
before = '    s*(1/s)^(r-1) = s^((2 : ℤ)-(r : ℤ)) := by'
after = '    (1/s)^(r-1) = s^((2 : ℤ)-(r : ℤ)) := by'
if src.count(before) != 1:
    raise SystemExit('Cannot isolate the source-power theorem signature.')
with tempfile.TemporaryDirectory() as temp:
    candidate = Path(temp) / 'Mutated.lean'
    # Keep the theorem proof unchanged. Remove s only in the statement.
    prefix = src.split('/-- The coefficient comparison',1)[0]
    candidate.write_text(prefix.replace(before,after)+'\nend\nend PrecategoryFormal.A118A119Bridge\n')
    run = subprocess.run(['lake','env','lean',str(candidate)],capture_output=True,text=True)
    contents = run.stdout+run.stderr
    print(contents,end='')
    if run.returncode == 0 or not any(s in contents for s in ['unsolved goals','Tactic `rewrite` failed','tactic \'rewrite\' failed','Tactic `rfl` failed']):
        raise SystemExit('The mutation was not rejected with a classified proof error.')
    print('PASS: the Lean kernel did not accept the proof after removing the factor s.')
