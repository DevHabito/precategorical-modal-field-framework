"""Prepare a fresh Level 2 and Level 3 workspace from the pinned commit and this overlay."""
import argparse
import hashlib
import io
import json
from pathlib import Path
import shutil
import subprocess
import tarfile

A118 = '4feb928c8596787cc904a9da292236b57a9b852b'
MATHLIB = '0df444a360eaa60ab8c11dca51a86af692955474'
HERE = Path(__file__).resolve().parent

def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('repository', type=Path)
    cli.add_argument('destination', type=Path)
    args = cli.parse_args()
    repo = args.repository.resolve(strict=True)
    dest = args.destination.resolve()
    if dest.exists():
        raise SystemExit('Destination must be new; nothing was changed.')
    archive = subprocess.check_output(
        ['git','-C',str(repo),'archive','--format=tar',A118,'formal/lean'])
    dest.mkdir(parents=True, exist_ok=False)
    with tarfile.open(fileobj=io.BytesIO(archive)) as tf:
        tf.extractall(dest, filter='data')
    project = dest/'formal'/'lean'
    manifest = project/'lake-manifest.json'
    pins = {p['name']:p['rev'] for p in json.loads(manifest.read_text())['packages']}
    if pins.get('mathlib') != MATHLIB or (project/'lean-toolchain').read_text().strip() != 'leanprover/lean4:v4.33.1':
        raise SystemExit('Pinned toolchain or dependency mismatch.')
    original = hashlib.sha256(manifest.read_bytes()).hexdigest()
    for source in sorted((HERE/'overlay').rglob('*')):
        if source.is_file():
            target = project/source.relative_to(HERE/'overlay')
            target.parent.mkdir(parents=True,exist_ok=True)
            shutil.copyfile(source,target)
    with (project/'lakefile.toml').open('a',encoding='utf-8') as f:
        f.write('\n[[lean_lib]]\nname = "A119"\n')
    if hashlib.sha256(manifest.read_bytes()).hexdigest() != original:
        raise SystemExit('Dependency manifest changed unexpectedly.')
    print('Prepared:',project)
    print('Original manifest SHA-256:',original)

if __name__=='__main__':
    main()
