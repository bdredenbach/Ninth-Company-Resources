#!/usr/bin/env bash
# Run from a full Git clone. All writes go to a new directory or normal tool caches.
set -euo pipefail
cd "$(dirname "$0")"
base=e36ce82b4f6e85235663b5533aa3080f2d4b7ae6
expected_tree=e5a63c35991f23516d13417f40d2f2f263a614bc
case "${1:-check}" in
  check) [[ $# -le 1 ]] || exit 2 ;;
  build) [[ $# -eq 2 && -n "$2" ]] || { echo "Pass a new output directory" >&2; exit 2; } ;;
  *) echo "Usage: bash rebuild.sh [check | build NEW_DIRECTORY]" >&2; exit 2 ;;
esac
actual=$(git rev-parse --verify "$base^{tree}")
[[ "$actual" == "$expected_tree" ]] || { echo "Source tree mismatch" >&2; exit 1; }
git fsck --full --no-dangling "$base"
for file in 'Ninth-Company-0.59.5-cinematics.zip.001' \
            'Ninth-Company-0.59.5-cinematics.zip.002' \
            'Ninth-Company-0.59.5-cinematics.zip.003' \
            'Ninth-Company-0.59.5-core.zip.001' \
            'Ninth-Company-0.59.5-core.zip.002' \
            'Ninth-Company-0.59.5-core.zip.003' \
            'Ninth-Company-0.59.5-core.zip.004' \
            'Ninth-Company-0.59.5-world.zip.001' \
            'Ninth-Company-0.59.5-world.zip.002' \
            'Ninth-Company-0.59.5-world.zip.003' \
            'Ninth-Company-0.59.5-world.zip.004' \
            'Ninth-Company-0.59.5-world.zip.005' \
            'Ninth-Company-0.59.5-world.zip.006' \
            'Ninth-Company-0.59.5-world.zip.007' \
            'Ninth-Company-0.59.5-world.zip.008' \
            'Ninth-Company-0.59.5-world.zip.009' \
            'Ninth-Company-0.59.5-world.zip.010' \
            'Ninth-Company-0.59.5-world.zip.011' \
            'Ninth-Company-0.59.5-world.zip.012' \
            'Ninth-Company-0.59.5-world.zip.013' \
            'Ninth-Company-0.59.5-world.zip.014' \
            'Ninth-Company-0.59.5-world.zip.015' \
            'Ninth-Company-0.59.5-world.zip.016' \
            'Ninth-Company-0.59.5-world.zip.017' \
            'Ninth-Company-0.59.5-world.zip.018' \
            'Ninth-Company-0.59.5-world.zip.019' \
            'Ninth-Company-0.59.5-world.zip.020' \
            'Ninth-Company-0.59.5-world.zip.021' \
            'Ninth-Company-0.59.5-world.zip.022' \
            'Ninth-Company-0.59.8-cinematics.delta.zip' \
            'Ninth-Company-0.59.8-cinematics.zip.003'
do
  [[ "$(git cat-file -t "$base:$file")" == blob && "$(git cat-file -s "$base:$file")" -gt 0 ]] || {
    echo "Required file missing or empty: $file" >&2
    exit 1
  }
done
echo "Verified pinned Git source for Ninth-Company-Resources at $base"
[[ "${1:-check}" == build ]] || exit 0
out=$2
[[ "$out" == /* ]] || out="$PWD/$out"
mkdir -- "$out"
git archive --format=tar "$base" | tar -xf - -C "$out"
cd "$out"
python3 - <<'PY'
from pathlib import Path
import hashlib, shutil, zipfile
out = Path('assembled')
out.mkdir()
for stem, n in [('core', 4), ('world', 22), ('cinematics', 3), ('cinematics598', 3)]:
    update = stem == 'cinematics598'
    part = 'cinematics' if update else stem
    dest = out / ('Ninth-Company-0.59.' + ('8' if update else '5') + '-' + part + '.zip')
    with dest.open('xb') as stream:
        for i in range(1, n+1):
            v = '8' if update and i == 3 else '5'
            src = Path(f'Ninth-Company-0.59.{v}-{part}.zip.{i:03d}')
            with src.open('rb') as f:
                shutil.copyfileobj(f, stream)
    with zipfile.ZipFile(dest) as z:
        bad = z.testzip()
        if bad is not None:
            raise SystemExit('Failed CRC for ' + bad)
    h = hashlib.sha256()
    with dest.open('rb') as f:
        for b in iter(lambda: f.read(1024*1024), b''):
            h.update(b)
    print(h.hexdigest(), dest)
PY
echo "Recovery output: $PWD"
