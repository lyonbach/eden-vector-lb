"""Layered original arcade effects: filtered blasts, centered bass and stereo debris.

No recordings, external services or dependencies. Reproducible 44.1 kHz PCM.
"""
from pathlib import Path
import array
import math
import random
import shutil
import wave

RATE = 44100
ROOT = Path(__file__).resolve().parents[1] / 'assets/audio'


def save(name, left, right):
    peak = max(max(map(abs, left), default=1), max(map(abs, right), default=1), .001)
    gain = .84 / peak
    pcm = array.array('h')
    for i, (l, r) in enumerate(zip(left, right)):
        edge = min(1, i / 90, (len(left) - 1 - i) / 600)
        pcm.extend((int(l * gain * edge * 32767), int(r * gain * edge * 32767)))
    with wave.open(str(ROOT / f'{name}.wav'), 'wb') as out:
        out.setnchannels(2); out.setsampwidth(2); out.setframerate(RATE)
        out.writeframes(pcm.tobytes())


def blast(name, duration, size, seed):
    rng = random.Random(seed)
    left, right = [], []
    low = sub = side = phase = 0.0
    for i in range(int(duration * RATE)):
        t = i / RATE
        progress = t / duration
        noise = rng.uniform(-1, 1)
        cutoff = 170 + 2100 * math.exp(-t * 10 / size)
        alpha = 1 - math.exp(-math.tau * cutoff / RATE)
        low += alpha * (noise - low)
        sub += .014 * (low - sub)
        side += .15 * (rng.uniform(-1, 1) - side)
        phase += math.tau * (34 + 68 * math.exp(-t * 15 / size)) / RATE
        attack = 1 - math.exp(-t * 1800)
        body = low * 2.8 * math.exp(-t * 4.3 / size)
        thump = math.sin(phase) * .72 * math.exp(-t * 6.8 / size)
        crack = (noise - low) * .17 * math.exp(-t * 85)
        rumble = sub * 3.5 * math.exp(-t * 2.9 / size)
        after = 0.0
        for at, gain in [(0.055 * size, .65), (.14 * size, .40), (.29 * size, .22)]:
            age = t - at
            if age > 0: after += low * gain * (1 - math.exp(-age * 230)) * math.exp(-age * 18 / size)
        mono = (body + thump + crack + rumble + after) * attack * (1 - progress) ** 1.4
        width = side * .24 * (1 - math.exp(-t * 16)) * math.exp(-t * 5 / size)
        left.append(math.tanh(mono + width)); right.append(math.tanh(mono - width))
    save(name, left, right)


def pulse(name, seed, hybrid=False):
    rng = random.Random(seed)
    duration = .25 if hybrid else .18
    left, right = [], []
    phase = bass_phase = low = 0.0
    detune = rng.uniform(.96, 1.04)
    for i in range(int(duration * RATE)):
        t = i / RATE
        phase += math.tau * (120 + 510 * math.exp(-t * 38)) * detune / RATE
        bass_phase += math.tau * (65 + 80 * math.exp(-t * 70)) / RATE
        low += .18 * (rng.uniform(-1, 1) - low)
        envelope = (1 - math.exp(-t * 1700)) * math.exp(-t * (24 if hybrid else 34))
        body = (math.sin(phase) + .22 * math.sin(phase * 2)) * .52
        thump = math.sin(bass_phase) * .34
        transient = low * .34 * math.exp(-t * 90)
        value = math.tanh((body + thump) * envelope + transient)
        left.append(value); right.append(value)
    save(name, left, right)


def radio():
    rng = random.Random(17813)
    left, right = [], []
    for i in range(int(.32 * RATE)):
        t = i / RATE
        gate = math.exp(-t * 16) + (.6 * math.exp(-(t - .12) * 25) if t >= .12 else 0)
        value = (math.sin(math.tau * 620 * t) * .13 + rng.uniform(-1, 1) * .035) * gate
        left.append(value); right.append(value)
    save('radio', left, right)


def build():
    ROOT.mkdir(parents=True, exist_ok=True)
    for i in range(3):
        pulse(f'pulse_{i+1}', 500 + i)
        blast(f'explosion_small_{i+1}', .62, .7, 710 + i)
        blast(f'explosion_medium_{i+1}', 1.0, 1.1, 810 + i)
    for i in range(2):
        blast(f'explosion_large_{i+1}', 1.45, 1.5, 910 + i)
        blast(f'explosion_boss_{i+1}', 2.1, 2.0, 1010 + i)
    pulse('hybrid', 17813, True)
    blast('nova', 1.8, 1.9, 17813)
    blast('impact', .22, .35, 456)
    radio()
    shutil.copyfile(ROOT / 'pulse_1.wav', ROOT / 'pulse.wav')
    shutil.copyfile(ROOT / 'explosion_medium_1.wav', ROOT / 'explosion.wav')
    print('Layered stereo pulse, blast variants, impact and radio generated.')


if __name__ == '__main__':
    build()
