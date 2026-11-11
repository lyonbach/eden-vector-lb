"""Check the audible distinction and headroom of the original combat cues."""
from pathlib import Path
import wave
import numpy as np

root = Path(__file__).resolve().parents[1] / "assets/audio/rock_sfx"
frequencies, durations, rms_levels = [], [], []
for name in ("rock_small", "rock_medium", "rock_large", "hit_rock", "hit_hull"):
    peaks = []
    for variant in range(1, 4):
        with wave.open(str(root / f"{name}_{variant}.wav")) as wav:
            rate = wav.getframerate()
            assert rate == 44100 and wav.getnchannels() == 1
            data = np.frombuffer(wav.readframes(wav.getnframes()), "<i2") / 32768
        assert data[0] == 0 and abs(data[-1]) < .0001
        assert .4 < np.max(np.abs(data)) < .85
        power = np.abs(np.fft.rfft(data))**2
        freq = np.fft.rfftfreq(data.size, 1 / rate)
        peaks.append(float(freq[power.argmax()]))
        if name.startswith("rock"):
            fraction = power[(freq >= 100) & (freq <= 400)].sum() / power.sum()
            assert fraction > .75, (name, variant, fraction)
    assert len(set(peaks)) == 3, (name, peaks)
    frequencies.append(peaks[1])
    durations.append(data.size / rate)
    rms_levels.append(np.sqrt(np.mean(data**2)))
assert frequencies[0] > frequencies[1] > frequencies[2] and frequencies[4] - frequencies[3] > 180
assert durations[0] < durations[1] < durations[2] and max(durations[3:]) < .12
assert rms_levels[0] < rms_levels[1] < rms_levels[2]
print("COMBAT AUDIO:", [round(x) for x in frequencies], "Hz; all rock blasts concentrate >75% power in 100–400 Hz")
