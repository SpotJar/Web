#!/usr/bin/env python3
"""Convert native simulator captures to the website's WebP/JPEG pairs.

Usage: python3 tools/export_screenshots.py /path/to/captures [--features]
Input: app-{spot-list,spot-map,trip-days,shake-jar,spot-swipe}-{de,en}.png
With --features: app-feature-{spot-list,trip-days,packing-list}-{de,en}.png
Requires macOS sips and cwebp. Raw screenshots remain outside the repository.
"""
from pathlib import Path
import subprocess
import sys
import tempfile

source = Path(sys.argv[1])
output = Path(__file__).resolve().parent.parent / 'img'
if sys.argv[2:] == ['--features']:
    prefix = 'app-feature'
    names = ['spot-list', 'trip-days', 'packing-list']
elif not sys.argv[2:]:
    prefix = 'app'
    names = ['spot-list', 'spot-map', 'trip-days', 'shake-jar', 'spot-swipe']
else:
    sys.exit('Usage: python3 tools/export_screenshots.py /path/to/captures [--features]')
inputs = [source / f'{prefix}-{name}-{lang}.png' for lang in ['de', 'en'] for name in names]
missing = [str(p) for p in inputs if not p.is_file()]
if missing:
    sys.exit('Missing captures:\n' + '\n'.join(missing))
with tempfile.TemporaryDirectory() as temp:
    for png in inputs:
        resized = Path(temp) / png.name
        subprocess.run(['sips', '--resampleWidth', '560', str(png), '--out', str(resized)], check=True, stdout=subprocess.DEVNULL)
        subprocess.run(['sips', '-s', 'format', 'jpeg', '-s', 'formatOptions', '86', str(resized), '--out', str(output / (png.stem + '.jpg'))], check=True, stdout=subprocess.DEVNULL)
        subprocess.run(['cwebp', '-quiet', '-q', '86', str(resized), '-o', str(output / (png.stem + '.webp'))], check=True)
        print(png.stem)
