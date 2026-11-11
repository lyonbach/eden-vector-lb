"""Pack CC0 detonations into the game's rock and hull one-shots.

Inputs are 44.1 kHz mono decodes named by Freesound ID. No stone impact,
drum, synthesized bass, or secondary percussion is mixed into a blast.
"""
import argparse
from pathlib import Path
import wave

import numpy as np
import soundfile as sf
from scipy.signal import butter, sosfilt

RATE = 44100
OUT = Path(__file__).resolve().parents[1] / "assets/audio"

# Windows bracket isolated pressure transients in the original recordings.
CUES = {
    "rock_small": (.46, .70, 80, 5800, .45, [
        ("336007", 2.54, 2.76, 1.08), ("336007", 5.29, 5.55, 1.14), ("336007", 6.04, 6.30, 1.07)]),
    "rock_medium": (.94, .81, 58, 4950, .75, [
        ("784660", 2.25, 2.43, 1.08), ("336007", .29, .55, .99), ("336007", 2.54, 2.76, .92)]),
    "rock_large": (1.63, .88, 43, 4150, 1.08, [
        ("784660", 2.25, 2.43, .93), ("784660", 2.25, 2.43, .84), ("784660", 2.25, 2.43, .88)]),
    "explosion_small": (.50, .73, 74, 6450, .45, [
        ("336007", 1.64, 1.90, 1.11), ("336007", 6.04, 6.30, 1.02), ("336007", 11.55, 11.85, 1.10)]),
    "explosion_medium": (.86, .80, 58, 5900, .69, [
        ("336007", .29, .55, 1.08), ("336007", 2.54, 2.76, .93), ("784660", 2.25, 2.43, 1.13)]),
    "explosion_large": (1.35, .83, 46, 5100, .94, [
        ("784660", 2.25, 2.43, .96), ("784660", 2.25, 2.43, .89)]),
    "explosion_boss": (2.03, .845, 38, 4650, 1.15, [
        ("784660", 2.25, 2.43, .81), ("784660", 2.25, 2.43, .76)]),
}


def band(x, low, high):
    return sosfilt(butter(2, [low, high], btype="bandpass", fs=RATE, output="sos"), x)


def onset(data, start, end):
    first, last = round(start * RATE), round(end * RATE)
    block = np.abs(data[first:last])
    # Locate the leading edge of the direct wave, not the RMS peak of its echo.
    peak = int(np.argmax(block))
    search = max(0, peak - round(.018 * RATE))
    crossing = np.flatnonzero(block[search:peak + 1] >= block[peak] * .18)[0]
    return max(0, first + search + crossing - round(.004 * RATE))


def render(source, window, duration, peak, low, high, low_body, rate):
    filtered = band(source, low, high)
    start = onset(filtered, *window)
    n = round(duration * RATE)
    clip = np.interp(start + np.arange(n) * rate, np.arange(len(filtered)), filtered, right=0)
    # Support the pressure body in a range a phone speaker can reproduce.
    clip += low_body * band(clip, 100, 350)
    t = np.arange(n) / RATE
    clip *= np.minimum(1., t/.003) * np.minimum(1., (duration-t)/min(.29, duration*.32))**2
    clip /= max(.00001, np.max(np.abs(clip)))
    clip = np.tanh(clip * .77) / np.tanh(.77) * peak
    clip[0] = clip[-1] = 0.
    return clip


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source_directory", type=Path)
    args = parser.parse_args()
    sources = {}
    for id in ("336007", "784660"):
        sources[id], rate = sf.read(args.source_directory / f"{id}.wav")
        assert rate == RATE and sources[id].ndim == 1
    for name, (length, peak, low, high, body, variants) in CUES.items():
        rock = name.startswith("rock_")
        for index, (id, start, end, speed) in enumerate(variants, 1):
            clip = render(sources[id], (start, end), length, peak, low, high, body, speed)
            pcm = np.rint(clip * 32767).astype("<i2")
            if not rock:
                pcm = np.repeat(pcm, 2)
            path = (OUT / "rock_sfx" if rock else OUT) / f"{name}_{index}.wav"
            with wave.open(str(path), "wb") as out:
                out.setparams((1 if rock else 2, 2, RATE, 0, "NONE", "not compressed"))
                out.writeframes(pcm.tobytes())
