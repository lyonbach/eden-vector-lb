"""Verify the dynamics, bass body and audibility of rock and hull detonations."""
from hashlib import sha256
from pathlib import Path
import wave

import numpy as np
from scipy.signal import butter, sosfilt

ROOT = Path(__file__).resolve().parents[1] / "assets/audio"
SPEAKER = butter(2, [165, 4400], fs=44100, btype="bandpass", output="sos")
names = ("rock_small", "rock_medium", "rock_large", "explosion_small", "explosion_medium", "explosion_large", "explosion_boss")
results = {}
for name in names:
    rock = name.startswith("rock_")
    folder = ROOT / "rock_sfx" if rock else ROOT
    count = 2 if name in ("explosion_large", "explosion_boss") else 3
    results[name] = []
    hashes = set()
    for variant in range(1, count + 1):
        with wave.open(str(folder / f"{name}_{variant}.wav")) as wav:
            rate = wav.getframerate()
            channels = wav.getnchannels()
            assert rate == 44100 and channels == (1 if rock else 2)
            raw = wav.readframes(wav.getnframes())
            data = np.frombuffer(raw, "<i2").reshape(-1, channels).mean(axis=1) / 32768
        hashes.add(sha256(raw).hexdigest())
        assert data[0] == data[-1] == 0
        assert .65 < np.max(np.abs(data)) < .90
        assert np.argmax(np.abs(data)) / rate < .05, (name, variant, "slow leading edge")
        power = np.abs(np.fft.rfft(data))**2
        freq = np.fft.rfftfreq(data.size, 1/rate)
        low = power[(freq >= 90) & (freq <= 400)].sum() / power.sum()
        assert low > .50 and power.max() / power.sum() < .075, (name, variant, low)
        energy = np.cumsum(data * data)
        decay = np.searchsorted(energy, energy[-1] * .9) / rate
        phone = sosfilt(SPEAKER, data)
        assert np.sqrt(np.mean(phone[:int(rate * .12)] ** 2)) > .055, (name, variant, "silent on speaker")
        results[name].append((len(data)/rate, decay, float(low)))
    assert len(hashes) == count
for group in (names[:3], names[3:]):
    lengths = [results[name][0][0] for name in group]
    decays = [np.median([x[1] for x in results[name]]) for name in group]
    assert all(a < b for a,b in zip(lengths,lengths[1:]))
    assert all(a < b for a,b in zip(decays,decays[1:])), (group, decays)
    print("Blast group:", [(name, round(seconds, 2)) for name, seconds in zip(group, decays)])
print("BLAST AUDIO TESTS: 19 distinct cues, clean edges, fast attacks, bounded levels and phone speaker body")
