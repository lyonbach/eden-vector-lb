"""Validate codec-only conversion against the original WAVs, plus export exclusions."""
from pathlib import Path
import json
import numpy as np
import soundfile as sf

godot = Path(__file__).resolve().parents[1]
source = godot / "assets/audio"
manifest = json.loads((source / "original_music.json").read_text())
presets = (godot / "export_presets.cfg").read_text()
results = []
for row in manifest["tracks"]:
    wav, ogg = source / row["file"], source / "music_ogg" / f'{row["id"]}.ogg'
    assert presets.count("assets/audio/" + row["file"]) == 2, "Exclude source WAV on iOS and Android"
    assert sf.info(ogg).format == "OGG" and sf.info(ogg).subtype == "VORBIS"
    original, sample_rate = sf.read(wav, dtype="float32", always_2d=True)
    decoded, ogg_rate = sf.read(ogg, dtype="float32", always_2d=True)
    assert original.shape == decoded.shape == (row["frames"], row["channels"])
    assert sample_rate == ogg_rate == row["sample_rate"]
    rms = lambda x: np.sqrt(np.mean(x*x))
    level = float(20*np.log10(rms(decoded)/rms(original)))
    snr = float(20*np.log10(rms(original)/rms(original-decoded)))
    assert abs(level) <= .10 and snr >= 21, (ogg.name, level, snr)
    assert ogg.stat().st_size < wav.stat().st_size*.30
    results.append(dict(track=row["id"], frames=len(original), rate=sample_rate, level_db=round(level, 4),
                        snr_db=round(snr, 2), wav_bytes=wav.stat().st_size, ogg_bytes=ogg.stat().st_size))
report = godot.parent / "artifacts/polish16/music-ogg.json"
report.parent.mkdir(parents=True, exist_ok=True)
report.write_text(json.dumps(results, indent=2)+"\n")
sizes = [sum(row[key] for row in results) for key in ("wav_bytes", "ogg_bytes")]
print("OGG conversion:", len(results), "tracks; max level delta", max(abs(row["level_db"]) for row in results), "dB;", *sizes, "bytes")
