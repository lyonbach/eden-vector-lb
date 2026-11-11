"""Synthesize original rock blasts and quiet impact cues; no music input."""
from pathlib import Path
import wave

import numpy as np
from scipy.signal import butter, sosfilt

RATE = 44100
OUT = Path(__file__).resolve().parents[1] / "assets/audio/rock_sfx"


def band(x, low, high):
    return sosfilt(butter(2, [low, high], btype="bandpass", fs=RATE, output="sos"), x)


def cue(kind, variant):
    rng = np.random.default_rng(17813 + variant * 23)
    duration, frequency, decay, peak = {
        "rock_small": (.245, 285, 21, .59),
        "rock_medium": (.39, 194, 14, .69),
        "rock_large": (.57, 126, 9.3, .80),
        "hit_rock": (.083, 418, 60, .47),
        "hit_hull": (.101, 671, 47, .48),
    }[kind]
    t = np.arange(round(duration * RATE)) / RATE
    white = rng.normal(0, 1, t.shape)
    frequency *= 1 + (variant - 2) * .037
    phase = 2 * np.pi * frequency * (t + .025 * (1 - np.exp(-t * 31)) / 31)
    env = np.exp(-t * decay)
    if kind.startswith("rock"):
        body = (.65 * np.sin(phase) + .18 * np.sin(phase * 1.38) + .10 * np.sin(phase * .82)) * env
        rumble = band(white, 95, 365) * .76 * env
        crack = band(white, 590, 2900) * .28 * np.exp(-t * 115)
        debris = band(white, 380, 1400) * .13 * np.exp(-t * decay * 1.7) * (1 - np.exp(-t * 60))
        signal = body + rumble + crack + debris
    elif kind == "hit_rock":
        signal = (.38*np.sin(phase)+.93*band(white, 330, 2450))*env
    else:
        signal = (.52*np.sin(phase)+.26*np.sin(phase*1.83)+.12*np.sin(phase*2.67))*env
        signal += .44*band(white, 1250, 4000)*np.exp(-t*180)
    signal *= np.minimum(1, t / .0025)**1.6 * np.minimum(1, (duration - t) / .022)**2
    return signal / np.max(np.abs(signal)) * peak


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for kind in ("rock_small", "rock_medium", "rock_large", "hit_rock", "hit_hull"):
        for variant in (1, 2, 3):
            with wave.open(str(OUT / f"{kind}_{variant}.wav"), "wb") as wav:
                wav.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
                wav.writeframes(np.rint(cue(kind, variant) * 32767).astype("<i2").tobytes())
