"""Rebuild original vector ships and synthesized sound assets using Python's standard library."""
from pathlib import Path
import array
import math
import random
import shutil
import wave

ROOT = Path(__file__).resolve().parents[1]
RATE = 22050


def ships():
    for name, accent in [('kestrel', '#79edcb'), ('aegis', '#a6c4f1'), ('ravager', '#ecb284')]:
        wing = {
            'kestrel': '-98,-22 -78,-78 -43,-67 18,-27 68,-19 18,27 -43,67 -78,78 -98,22',
            'aegis': '-110,-24 -85,-88 -26,-90 50,-40 78,-24 78,24 50,40 -26,90 -85,88 -110,24',
            'ravager': '-98,-24 -87,-74 42,-54 112,-26 66,-20 66,20 112,26 42,54 -87,74 -98,24',
        }[name]
        fins = ''
        if name == 'ravager':
            fins = '<path d="M23-16 130-15 150-8 48-8zM23 16 130 15 150 8 48 8z" fill="url(#metal)" stroke="#b4c8cb" stroke-width=".7"/>'
        if name == 'aegis':
            fins = '<path d="m-71-66 39-7 33 25-24 8zm0 132 39 7 33-25-24-8z" fill="#587d90" stroke="#bbd5db" stroke-width=".8"/><path d="m-45-60 16 8m-16 112 16-8" stroke="'+accent+'" stroke-width="4"/>'
        text = f'''<svg xmlns="http://www.w3.org/2000/svg" width="1000" height="600" viewBox="-160 -100 330 200">
<defs><linearGradient id="metal" x1="0" y1="0" x2=".3" y2="1"><stop stop-color="#d2ded9"/><stop offset=".29" stop-color="#809ba7"/><stop offset=".52" stop-color="#334e61"/><stop offset=".76" stop-color="#a9bdc0"/><stop offset="1" stop-color="#304a5c"/></linearGradient><linearGradient id="wing" x2=".5" y2="1"><stop stop-color="#577281"/><stop offset="1" stop-color="#142c40"/></linearGradient><linearGradient id="glass" x2=".6" y2="1"><stop stop-color="#b9fff0"/><stop offset=".24" stop-color="{accent}"/><stop offset=".57" stop-color="#377d91"/><stop offset="1" stop-color="#0c263d"/></linearGradient></defs>
<polygon points="{wing}" fill="url(#wing)" stroke="#9bb3bc" stroke-width=".8"/>
<path d="m-81-30 14-31 26 8 46 28zm0 60 14 31 26-8 46-28z" fill="url(#metal)" stroke="#aac5cc" stroke-width=".6"/>
<path d="m-64-58 12 5-7 5-11-3zm0 116 12-5-7-5-11 3z" fill="{accent}"/>
<path d="m-107-38 52-4 30 16-16 13-65-2zm0 76 52 4 30-16-16-13-65 2z" fill="url(#metal)" stroke="#b6cbd0" stroke-width=".7"/>
<path d="M-104-33h13v13h-13zm0 53h13v13h-13z" fill="#112b40"/>
<path d="M-86-34v13m6-13v13m6-13v13m6-13v13m6-13v13m-24 15v13m6-13v13m6-13v13m6-13v13m6-13v13" stroke="#1c3548" stroke-width="2.3"/>
<path d="m-20-28 75 6 25-5-77-9zm0 56 75-6 25 5-77 9z" fill="#8fa8b3" stroke="#c8d5d6" stroke-width=".5"/>
<path d="M52-26h33v4H52zm0 48h33v4H52z" fill="#c4d0c5"/>
<path d="m-92-19 66-12 64 13 98 17-98 20-64 13-66-13z" fill="url(#metal)" stroke="#d6e2d9" stroke-width="1"/>
<path d="m-76-12 50-12 63 13 80 10-74 5-87 9-32-8z" fill="#486b7e"/>
<path d="m-41-15 24-8 55 12 33 9-44 5-64-6z" fill="#0b2235" stroke="#b7d1d4" stroke-width="1"/>
<path d="m-28-14 16-4 47 10 16 5-30 2-47-5z" fill="url(#glass)" stroke="#c6fce8" stroke-width=".6"/>
<path d="m-7-16-5 13m40-6-5 9" stroke="#c9f5ec" stroke-width=".6"/>
<path d="m-68-4 21-4 3 8-24 5z" fill="#17354a"/>
<path d="m-34 15 24-5 12 4-26 7z" fill="{accent}"/>
<path d="m37 10 49-7m-165-13 24-4M-37 25l26-5" fill="none" stroke="#d8e4d6" stroke-width=".8"/>
<path d="M-81-5h8m-8 3h8" stroke="{accent}" stroke-width="1"/>
<g fill="#d9e6d9"><circle cx="-83" cy="16" r="1.1"/><circle cx="-30" cy="25" r="1.1"/><circle cx="38" cy="15" r="1.1"/><circle cx="-88" cy="-38" r="1"/><circle cx="-88" cy="38" r="1"/></g>{fins}</svg>'''
        (ROOT / 'assets/ships' / f'{name}.svg').write_text(text)
    shutil.copyfile(ROOT.parent / 'assets/mark.svg', ROOT / 'assets/mark.svg')


def write(name, values):
    pcm = array.array('h', (int(math.tanh(v) * 29000) for v in values))
    with wave.open(str(ROOT / 'assets/audio' / (name + '.wav')), 'wb') as out:
        out.setnchannels(1); out.setsampwidth(2); out.setframerate(RATE); out.writeframes(pcm.tobytes())


def tone(dst, at, frequency, duration, gain, end=None, kind='sine'):
    phase = 0.0; start = int(at * RATE); n = int(duration * RATE)
    for i in range(min(n, len(dst) - start)):
        t = i / RATE; ratio = i / max(1, n)
        f = frequency * ((end / frequency) ** ratio) if end else frequency
        phase += math.tau * f / RATE
        value = math.sin(phase)
        if kind == 'triangle': value = math.asin(value) * 2 / math.pi
        if kind == 'saw': value = (phase / math.tau % 1) * 2 - 1
        env = min(1.0, t / .006) * math.exp(-ratio * 5) * min(1.0, (n - i) / (RATE * .015))
        dst[start + i] += value * gain * env


def hiss(dst, at, duration, gain, seed=17813):
    rng = random.Random(seed); start = int(at * RATE); n = int(duration * RATE); last = 0.0
    for i in range(min(n, len(dst) - start)):
        last = last * .4 + rng.uniform(-1, 1) * .6
        dst[start + i] += last * gain * (1 - i / n) ** 2


def effects():
    for name, duration in [('pulse', .12), ('laser', .28), ('side_pulse', .18), ('side_laser', .24), ('pickup', .14), ('impact', .25), ('explosion', .38), ('upgrade', .65), ('nova', 1.2), ('missile', .4), ('repair', .6), ('warning', .6)]:
        a = [0.0] * int(RATE * duration)
        if name == 'pulse': tone(a, 0, 460, .10, .26, 130, 'triangle')
        elif name == 'laser':
            tone(a, 0, 1900, .25, .5, 180, 'triangle'); tone(a, 0, 740, .2, .11, 100, 'saw')
        elif name == 'side_pulse':
            tone(a, 0, 680, .10, .23, 240, 'triangle'); tone(a, .045, 860, .10, .17, 330, 'triangle')
        elif name == 'side_laser':
            tone(a, 0, 2400, .21, .31, 440, 'triangle'); tone(a, .025, 1200, .18, .10, 260)
        elif name == 'pickup': tone(a, 0, 1046, .12, .25, 1760)
        elif name == 'impact': hiss(a, 0, .18, .6); tone(a, 0, 110, .23, .55, 36)
        elif name == 'explosion': hiss(a, 0, .36, .85); tone(a, 0, 100, .3, .65, 24)
        elif name == 'upgrade':
            for i, f in enumerate([330, 440, 660, 880]): tone(a, i * .09, f, .25, .4, kind='triangle')
        elif name == 'nova': hiss(a, 0, .45, .8); tone(a, 0, 42, 1.15, .8, 160, 'saw'); tone(a, .1, 1100, .9, .3, 90)
        elif name == 'missile': hiss(a, 0, .32, .5); tone(a, 0, 150, .38, .25, 550)
        elif name == 'repair': tone(a, 0, 180, .5, .4, 700, 'triangle'); tone(a, .12, 360, .45, .2, 1200)
        elif name == 'warning': tone(a, 0, 220, .16, .25); tone(a, .3, 220, .16, .25)
        write(name, a)


def music(name, bpm, roots, active):
    beat = 60 / bpm; duration = beat * 32
    a = [0.0] * int(duration * RATE)
    notes = [0, 7, 12, 15, 19, 12, 7, 10]
    for step in range(64):
        at = step * beat * .5; root = roots[(step // 16) % 4]
        tone(a, at, root * 4 * 2 ** (notes[step % 8] / 12), .4, .055 if active else .08)
        if step % 2 == 0:
            tone(a, at, root, beat * .75, .20 if active else .10, kind='triangle')
            if active: tone(a, at, 115, .16, .48, 28)
        if step % 4 == 2 and active: hiss(a, at, .11, .13, step)
        if active: hiss(a, at, .035, .055, step + 500)
        if step % 8 == 0:
            for semitone in [0, 3, 7]: tone(a, at, root * 4 * 2 ** (semitone / 12), beat * 3.8, .05)
    # A short edge fade prevents clicks when the loop restarts.
    for i in range(min(300, len(a))): a[i] *= i / 300; a[-1 - i] *= i / 300
    write(name, a)


if __name__ == '__main__':
    ships(); effects()
    from build_sound_fx import build as build_sound_fx
    from build_campaign_assets import build as build_campaign_assets
    build_sound_fx(); build_campaign_assets()
    for args in [('menu', 78, [55, 43.65, 65.4, 49], False), ('hangar', 74, [55, 65.4, 43.65, 49], False), ('sector_0', 94, [55, 55, 65.4, 49], True), ('sector_1', 102, [49, 58.27, 43.65, 55], True), ('sector_2', 106, [41.2, 49, 55, 43.65], True), ('boss', 112, [55, 51.91, 43.65, 49], True)]:
        music(*args)
    print('Original fleet, music and layered sound assets generated.')
