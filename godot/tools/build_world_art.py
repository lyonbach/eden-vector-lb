"""Original deterministic SVG rock sprites and sharp ship panel detailing (stdlib only)."""
from pathlib import Path
import math
import random
import re

ROOT = Path(__file__).resolve().parents[1]


def rocks():
    folder = ROOT / 'assets/asteroids'
    folder.mkdir(exist_ok=True)
    for index, kind in enumerate(['carbon', 'metal', 'ice', 'shard', 'top', 'diamond', 'peanut', 'bilobe']):
        rng = random.Random(17813 + index)
        points = []
        for n in range(32):
            angle = n * math.tau / 32
            radius = rng.uniform(89, 102)
            if kind in ['peanut', 'bilobe']: radius *= .72 + .28 * math.cos(angle * 2)
            if kind in ['diamond', 'top']: radius *= .83 + .17 * abs(math.cos(angle * 2))
            if kind == 'shard': radius *= .65 + .35 * abs(math.cos(angle))
            points.append((128 + math.cos(angle) * radius, 128 + math.sin(angle) * radius))
        polygon = ' '.join(f'{x:.1f},{y:.1f}' for x, y in points)
        colors = {'ice': ('#b4c4d0', '#3b627d'), 'metal': ('#9a9993', '#3c3b42'), 'carbon': ('#6d6c6b', '#222b32')}
        light, dark = colors.get(kind, ('#a39787', '#3b3d43'))
        art = [f'<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 256 256"><defs><radialGradient id="rock" cx=".28" cy=".2" r=".85"><stop stop-color="{light}"/><stop offset="1" stop-color="{dark}"/></radialGradient><clipPath id="clip"><polygon points="{polygon}"/></clipPath><radialGradient id="crater" cx=".62" cy=".7"><stop stop-color="#0c1420" stop-opacity=".7"/><stop offset=".75" stop-color="#121924" stop-opacity=".3"/><stop offset="1" stop-color="#d2c4a0" stop-opacity=".15"/></radialGradient></defs><polygon points="{polygon}" fill="url(#rock)" stroke="#c0b8a3" stroke-opacity=".5" stroke-width="1.3"/><g clip-path="url(#clip)">']
        for n in range(32):
            x, y = points[n]; nx, ny = points[(n + 1) % 32]
            inner = (128 + rng.uniform(-30, 30), 128 + rng.uniform(-30, 30))
            art.append(f'<polygon points="{x},{y} {nx},{ny} {inner[0]},{inner[1]}" fill="{rng.choice([light,dark,"#ffffff","#080e18"])}" opacity="{rng.uniform(.03,.16):.2f}"/>')
        for n in range(105):
            x, y = rng.uniform(30, 226), rng.uniform(30, 226)
            radius = rng.uniform(1.2, 5) if n > 25 else rng.uniform(5, 16)
            art.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{radius:.1f}" fill="url(#crater)"/><path d="M{x-radius:.1f} {y:.1f}a{radius:.1f} {radius:.1f} 0 0 1 {radius*1.6:.1f} {-radius*.75:.1f}" fill="none" stroke="#e4d3b2" stroke-opacity=".18" stroke-width=".8"/>')
        for n in range(12):
            x, y = rng.uniform(50, 200), rng.uniform(50, 200)
            art.append(f'<path d="M{x:.1f} {y:.1f}l-8 9 5 6-9 10" fill="none" stroke="#0c1723" stroke-opacity=".25" stroke-width="1"/>')
        art.append('</g></svg>')
        (folder / f'{kind}.svg').write_text(''.join(art))


def ships():
    for path in (ROOT / 'assets/ships').glob('*.svg'):
        art = path.read_text()
        art = re.sub(r'<!-- detail06 -->.*?<!-- /detail06 -->', '', art, flags=re.S)
        rng = random.Random(path.stem)
        panels = ['<!-- detail06 --><g stroke-linejoin="miter">']
        for side in [-1, 1]:
            for n in range(7):
                x = -75 + n * 19; y = side * (14 + (6 - n) * 3.5)
                panels.append(f'<path d="M{x} {y}l11 {side*4} -9 {side*3} -10 {-side*3}z" fill="#192f41" stroke="#d5e3e5" stroke-opacity=".6" stroke-width=".45"/>')
                panels.append(f'<path d="M{x} {y}l8 {side*2}" stroke="#ffffff" stroke-width=".6" stroke-opacity=".7"/>')
            for n in range(5):
                x = -88 + n * 5
                panels.append(f'<path d="M{x} {side*42}l3 {side*10}" stroke="#081725" stroke-width="2"/>')
        panels.append('<path d="M-10-7 120 0-10 7 38 0z" fill="#d2e3e7" opacity=".45"/><path d="M-120-49-75-61-40-20M-120 49-75 61-40 20" fill="none" stroke="#82dfff" stroke-opacity=".5" stroke-width=".8"/></g><!-- /detail06 -->')
        path.write_text(art.replace('</svg>', ''.join(panels) + '</svg>'))


if __name__ == '__main__':
    rocks(); ships()
    print('8 detailed asteroid archetypes and 103 enhanced hulls generated.')
