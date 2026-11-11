"""Create game blasts from the CC0 recordings listed in ROCK_AUDIO_SOURCES.md."""
import argparse
from pathlib import Path
import wave

import numpy as np
import soundfile as sf
from scipy.signal import butter, sosfilt

RATE = 44100
OUT = Path(__file__).resolve().parents[1] / "assets/audio/rock_sfx"
DURATIONS = (.39, .70, 1.12)
PEAKS = (.68, .79, .89)


def band(x, lo, hi):
    return sosfilt(butter(2, [lo, hi], btype="bandpass", fs=RATE, output="sos"), x)


def clip(data, anchor, length, rate=1.0):
    target = np.arange(round(length * RATE)) * rate + round(anchor * RATE)
    return np.interp(target, np.arange(len(data)), data, left=0., right=0.)


def fade(x, attack, tail):
    t = np.arange(len(x)) / RATE
    return x * np.minimum(t / attack, 1) * np.minimum((len(x) / RATE - t) / tail, 1)**2


def onset(data, start, end, fraction=.17):
    first, last = round(start * RATE), round(end * RATE)
    portion = np.abs(data[first:last])
    first += np.flatnonzero(portion > np.max(portion) * fraction)[0]
    return max(0., first / RATE - .003)


def unit(signal):
    return signal / max(.00001, np.max(np.abs(signal)))


def mix(sources, size, variant):
    d = DURATIONS[size]
    far = sources["784660"]
    snap = sources["543540"]
    gravel = sources["179341"]
    stone = sources["567701"]
    far_at = onset(far, 2.24, 2.49, .13)
    snap_at = onset(snap, 0., .16) if variant != 1 else onset(snap, .40, .64)
    st_at = onset(stone, *[(1.42, 1.68), (12.32, 12.54), (16.43, 16.7)][variant])
    gr_at = onset(gravel, *[(.38,.60), (2.22,2.52), (11.26,11.58)][variant])
    pitch = [1.035, 1.0, .955][variant]
    crack = fade(unit(band(clip(snap, snap_at, d, pitch), 360, 4400)), .0018, .10)
    body = unit(band(clip(far, far_at, d, [1.28, 1.06, .84][size] * pitch), [115, 93, 70][size], [1100, 710, 480][size]))
    rocks = unit(band(clip(stone, st_at, d, [1.22, .94, .79][size] * pitch), 260, 3900))
    debris = unit(band(clip(gravel, gr_at, d, pitch), 220, 4200))
    t = np.arange(len(body)) / RATE
    delay = round(RATE * [.028,.064,.091][size])
    debris = np.r_[np.zeros(delay), debris[:-delay]]
    rock_delay = round(RATE*.012)
    rocks = np.r_[np.zeros(rock_delay), rocks[:-rock_delay]]
    body *= np.exp(-t * [6.0, 3.8, 2.2][size])
    transient = crack * np.exp(-t * [17., 21., 27.][size])
    result = .60 * body + [.63,.56,.42][size] * transient + [.40,.35,.30][size] * rocks * np.exp(-t*6.0)
    result += [.18,.21,.22][size] * debris * np.exp(-t * [5.2,3.7,2.6][size])
    # Body continues on small speakers; a recorded, filtered tail is never a sustained note.
    result += [.04,.09,.16][size] * unit(band(clip(far, far_at+.08, d, .69*pitch), 100, 305)) * (1-np.exp(-t*22))*np.exp(-t*3.1)
    return unit(fade(np.tanh(1.22*result), .0025, d*.28)) * PEAKS[size]


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("source_directory", type=Path, help="Mono 44.1 kHz WAV decodes of the four CC0 previews")
    opts = p.parse_args()
    sources = {}
    for id in ("784660", "543540", "179341", "567701"):
        sources[id], rate = sf.read(opts.source_directory / f"{id}.wav")
        assert rate == RATE and sources[id].ndim == 1
    for size, key in enumerate(("small", "medium", "large")):
        for variant in range(3):
            signal = mix(sources, size, variant)
            with wave.open(str(OUT / f"rock_{key}_{variant+1}.wav"), "wb") as wav:
                wav.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
                wav.writeframes(np.rint(signal * 32767).astype("<i2").tobytes())
