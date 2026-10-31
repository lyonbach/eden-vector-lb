"""Galaxy Miner original synthwave/chiptune score. No recordings or external libraries.

16-bar arrangements: shared memorable eight-note theme, six galaxy harmonies,
four-on-the-floor kick, backbeat snare, syncopated bass, stereo arps and delay.
"""
from pathlib import Path
import array
import math
import random
import wave

ROOT = Path(__file__).resolve().parents[1] / 'assets/audio'
RATE = 22050
THEME = [0, 7, 12, 10, 7, 3, 5, 7, 0, 7, 14, 12, 10, 7, 5, 3]


def pitch(note):
    return 440 * 2 ** ((note - 69) / 12)


def synth(dst, at, note, length, gain, pan=0, voice='lead'):
    start = int(at * RATE); total = int(length * RATE); freq = pitch(note)
    phase = 0
    for i in range(total):
        index = (start + i) % len(dst[0]); t = i / RATE
        phase += freq / RATE
        if voice == 'bass':
            value = math.sin(phase * math.tau) * .65 + (2 * (phase % 1) - 1) * .35
            envelope = min(1, t / .004) * math.exp(-t * 8)
        elif voice == 'pad':
            value = math.sin(phase * math.tau) + .25 * math.sin(phase * math.tau * 1.004)
            envelope = min(1, t / .12) * min(1, (length - t) / .25) * .7
        else:
            # Band-limited additive lead: five harmonics, no harsh raw square aliasing.
            value = math.sin(phase * math.tau) + .30 * math.sin(phase * math.tau * 2) + .14 * math.sin(phase * math.tau * 3) + .08 * math.sin(phase * math.tau * 5)
            envelope = min(1, t / .008) * min(1, (length - t) / .045) * math.exp(-t * 1.7)
        value *= gain * envelope
        dst[0][index] += value * (1 - pan * .5)
        dst[1][index] += value * (1 + pan * .5)


def drum(dst, at, kind, gain, seed):
    rng = random.Random(seed); start = int(at * RATE)
    duration = .25 if kind == 'kick' else .18 if kind == 'snare' else .045
    phase = 0; filtered = 0
    for i in range(int(duration * RATE)):
        index = (start + i) % len(dst[0]); t = i / RATE
        noise = rng.uniform(-1, 1); filtered = .8 * filtered + .2 * noise
        if kind == 'kick':
            frequency = 45 + 115 * math.exp(-t * 42)
            phase += frequency / RATE
            value = math.sin(phase * math.tau) * math.exp(-t * 18) + noise * math.exp(-t * 160) * .18
        elif kind == 'snare': value = (noise - filtered) * math.exp(-t * 22) + .4 * math.sin(t * 180 * math.tau) * math.exp(-t * 25)
        else: value = (noise - filtered) * math.exp(-t * 100)
        for side in range(2): dst[side][index] += value * gain


def build_track(name, bpm, key, variant, calm=False):
    beat = 60 / bpm; beats = 64; duration = beat * beats
    dst = [array.array('f', [0]) * int(duration * RATE) for _ in range(2)]
    progression = [[0, -5, 3, -2], [0, 3, -2, -5], [0, -2, -5, 5], [0, 5, 3, -2], [0, -5, -2, 3], [0, 3, 5, -2]][variant % 6]
    for bar in range(16):
        root = key + progression[(bar // 2) % 4]
        for chord in [0, 3, 7]: synth(dst, bar * beat * 4, root + 12 + chord, beat * 3.9, .035, chord / 12 - .3, 'pad')
        for step in range(8):
            at = (bar * 4 + step * .5) * beat
            synth(dst, at, root + (12 if step in [3, 7] else 0), beat * .40, .17 if not calm else .10, 0, 'bass')
            arp = [0, 7, 12, 15, 19, 12, 7, 15][(step + variant) % 8]
            synth(dst, at, root + 24 + arp, beat * .32, .045, -.7 if step % 2 else .7)
            motif = THEME[(bar * 8 + step + (variant % 3) * 2) % len(THEME)]
            if bar % 4 < 3 or step % 2 == 0:
                note = key + 24 + motif
                synth(dst, at, note, beat * (.8 if step in [2, 6] else .43), .10 if name == 'menu' else .075, -.12)
                synth(dst, at + beat * .75, note, beat * .32, .027, .7)
        for step in range(4):
            at = (bar * 4 + step) * beat
            drum(dst, at, 'kick', .40 if not calm else .18, bar * 20 + step)
            if step in [1, 3]: drum(dst, at, 'snare', .19 if not calm else .07, bar * 100 + step)
            for half in [0, .5]: drum(dst, at + half * beat, 'hat', .075 if half else .045, bar * 1000 + step * 9 + int(half * 4))
        if bar % 4 == 3:
            for fill in range(4): drum(dst, (bar * 4 + 3 + fill * .25) * beat, 'snare', .09 + fill * .018, bar * 10000 + fill)
    peak = max(max(map(abs, side)) for side in dst)
    gain = .82 / max(peak, .1)
    out = array.array('h')
    fade = int(RATE * .008)
    for i in range(len(dst[0])):
        edge = min(1, i / fade, (len(dst[0]) - 1 - i) / fade)
        out.extend(int(max(-.9, min(.9, dst[side][i] * gain * edge)) * 32767) for side in [0, 1])
    with wave.open(str(ROOT / (name + '.wav')), 'wb') as wav:
        wav.setnchannels(2); wav.setsampwidth(2); wav.setframerate(RATE); wav.writeframes(out.tobytes())
    print(f'{name}: {bpm} BPM / {duration:.1f}s / stereo', flush=True)


def weapon_effects():
    from build_assets import RATE as fx_rate, tone, hiss, write
    for name, start, end, duration in [('plasma',560,140,.32), ('magma',170,38,.55), ('microwave',1300,360,.42), ('side_plasma',720,200,.24)]:
        dst = [0.0] * int(duration * fx_rate)
        tone(dst,0,start,duration,.38,end,'triangle')
        tone(dst,.02,start*.5,duration-.02,.16,end*.5)
        hiss(dst,0,duration,.22 if name == 'magma' else .06)
        write(name,dst)


def build():
    weapon_effects()
    if (ROOT / 'music_sources.json').exists():
        print('Imported music preserved; synthesized score generation skipped.', flush=True)
        return
    build_track('menu', 128, 45, 0)
    build_track('hangar', 112, 45, 3, True)
    for variant, key in enumerate([45, 42, 47, 40, 44, 48]): build_track(f'sector_{variant}', 134 + variant * 2, key, variant)
    build_track('boss', 152, 42, 4)
    build_track('belt', 148, 40, 2)


if __name__ == '__main__': build()
