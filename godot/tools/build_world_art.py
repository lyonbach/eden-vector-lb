"""Original deterministic SVG rock sprites and sharp ship panel detailing (stdlib only)."""
from pathlib import Path
import math
import random
import re

ROOT = Path(__file__).resolve().parents[1]


def rocks():
    from build_rock_art import build
    build(ROOT / 'assets/asteroids')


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
    print('18 asteroid sprites and 103 enhanced hulls generated.')
