"""Verify original music bytes and non-destructive Godot import settings."""
from pathlib import Path
import hashlib
import json
import sys
import wave

root = Path(__file__).resolve().parents[1]
folder = root / 'assets/audio'
manifest = json.loads((folder / 'original_music.json').read_text())
supplied = Path(sys.argv[1]) if len(sys.argv) > 1 else None
results = []
for row in manifest['tracks']:
    path = folder / row['file']
    assert hashlib.sha256(path.read_bytes()).hexdigest() == row['sha256']
    with wave.open(str(path)) as source:
        assert (source.getnframes(), source.getframerate(), source.getnchannels(), source.getsampwidth()) == (row['frames'], row['sample_rate'], row['channels'], row['sample_width'])
        assert hashlib.sha256(source.readframes(source.getnframes())).hexdigest() == row['pcm_sha256']
    settings = Path(str(path) + '.import').read_text()
    for setting in ['compress/mode=0', 'edit/trim=false', 'edit/normalize=false', 'force/8_bit=false', 'force/mono=false', 'force/max_rate=false', 'edit/loop_mode=0']:
        assert setting in settings, (row['id'], setting)
    if supplied and (supplied / row['source_file']).exists():
        assert hashlib.sha256((supplied / row['source_file']).read_bytes()).hexdigest() == row['sha256']
    results.append({'id': row['id'], 'seconds': row['frames'] / row['sample_rate'], 'original_sha256': row['sha256']})
assert len(results) == 13
assert not (folder / 'music_v2').exists()
report = root.parent / 'artifacts/revision142/original-music-check.json'
report.parent.mkdir(parents=True, exist_ok=True)
report.write_text(json.dumps({'passed': True, 'tracks': results}, indent=2) + '\n')
print('ORIGINAL MUSIC TESTS: 13 original WAV files and PCM hashes match; no destructive import processing')
