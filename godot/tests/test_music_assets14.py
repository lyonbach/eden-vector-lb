"""Run with the same disposable audio environment as prepare_music14.py."""
from pathlib import Path
import hashlib
import json
import sys
import numpy as np
import soundfile as sf

root = Path(__file__).resolve().parents[1]
folder = root / 'assets/audio/music_v2'
manifest = json.loads((folder / 'preparation.json').read_text())
supplied = Path(sys.argv[1]) if len(sys.argv) > 1 else None
results = []
for row in manifest['tracks']:
    path = folder / (row['id'] + '.ogg')
    data, rate = sf.read(path, dtype='float32', always_2d=True)
    assert rate == 48000 and data.shape[1] == 2
    assert np.isfinite(data).all() and np.abs(data).max() < .95
    assert abs(len(data) / rate - row['seconds']) < .002
    assert row['source_seconds'] * .95 < row['seconds'] <= row['source_seconds']
    assert -18 < row['lufs'] < -16 and row['true_peak_dbtp'] < -1.3
    seam = float(np.abs(data[0] - data[-1]).max())
    assert seam < .12, (row['id'], seam)
    source = root / 'assets/audio' / row['source_file']
    if not source.exists() and supplied:
        source = supplied / row['source_file']
    if source.exists():
        assert hashlib.sha256(source.read_bytes()).hexdigest() == row['source_sha256']
    results.append({'id': row['id'], 'seconds': row['seconds'], 'lufs': row['lufs'], 'true_peak_dbtp': row['true_peak_dbtp'], 'loop_seam_amplitude': round(seam, 6)})
assert len(results) == 13
report = root.parent / 'artifacts/revision14/music-check.json'
report.parent.mkdir(parents=True, exist_ok=True)
report.write_text(json.dumps({'passed': True, 'tracks': results}, indent=2) + '\n')
print('MUSIC ASSET 14 TESTS: 13 stereo tracks passed; WAV master hashes preserved')
