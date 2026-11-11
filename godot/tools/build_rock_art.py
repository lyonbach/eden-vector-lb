"""Build deterministic asteroid surfaces without touching combat or loot RNG."""
from math import atan2, cos, sin, tau
from pathlib import Path
import random

PALETTES = {
    "carbon": ("#a39a89", "#323a44"), "metal": ("#b2a89b", "#3d3944"),
    "ice": ("#a6d7e7", "#24405e"), "shard": ("#88bce1", "#293e63"),
    "top": ("#9d9486", "#33383e"), "diamond": ("#9c9496", "#332f42"),
    "peanut": ("#a99a84", "#393732"), "bilobe": ("#9c8d7c", "#313338"),
    "cratered": ("#8f8d82", "#2a3038"), "ridge": ("#b3a28e", "#403c40"),
}


def points(seq):
    return " ".join(f"{x:.1f},{y:.1f}" for x, y in seq)


def shape(kind, a):
    if kind == "peanut":
        return .78 + .24 * cos(2*a), .86
    if kind == "bilobe":
        return .83 + .19 * cos(2*a) - .1 * cos(a), .90
    if kind in ("top", "diamond"):
        return .88 + .11 * cos(4*a), .88 if kind == "top" else 1.0
    if kind == "shard":
        return .87 + .12 * cos(2*a+.6), .84
    if kind == "ridge":
        return .92 + .09 * cos(3*a), .91
    return 1.0, 1.0


def sprite(kind, seed):
    rng = random.Random(seed)
    hi, lo = PALETTES[kind]
    phase, phase2 = rng.uniform(0, tau), rng.uniform(0, tau)
    count = 36
    angles = [tau*i/count for i in range(count)]
    edge = []
    for a in angles:
        r, sy = shape(kind, a)
        r *= 95 + 7*cos(3*a+phase) + 5*sin(5*a+phase2) + rng.uniform(-3, 3)
        edge.append((128+r*cos(a), 128+r*sin(a)*sy))
    clip = points(edge)
    yield f'''<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">
<defs><radialGradient id="surface" cx=".30" cy=".24" r=".82"><stop stop-color="{hi}"/><stop offset=".52" stop-color="{hi}" stop-opacity=".82"/><stop offset="1" stop-color="{lo}"/></radialGradient></defs>
<polygon points="{clip}" fill="{lo}"/><polygon points="{clip}" fill="url(#surface)"/>'''
    # Broken planes wrap the rim; upper left catches light and the opposite side falls away.
    for i, (x, y) in enumerate(edge):
        a = angles[i]
        other = edge[(i+1) % count]
        f = rng.uniform(.43, .81)
        inside = (128 + (x-128)*f + rng.uniform(-8, 8), 128 + (y-128)*f)
        lit = cos(a+2.28) > .13
        yield f'<polygon points="{points([(x,y),other,inside])}" fill="{hi if lit else lo}" opacity="{rng.uniform(.16,.51):.2f}"/>'
    # Keep interior marks within the contour without relying on SVG clip-path import.
    def inside(x, y):
        a = atan2(y-128, x-128) % tau
        ex, ey = edge[round(a/tau*count) % count]
        return (x-128)**2+(y-128)**2 < ((ex-128)**2+(ey-128)**2)*.63
    for _ in range(160):
        x, y = rng.uniform(41, 215), rng.uniform(41, 215)
        if not inside(x, y):
            continue
        r = rng.uniform(.6, 3.6)
        yield f'<polygon points="{points([(x-r,y),(x+r*.3,y-r*.65),(x+r,y+r*.18),(x,y+r*.62)])}" fill="{rng.choice([hi,lo,"#151c26"])}" opacity="{rng.uniform(.10,.43):.2f}"/>'
    for i in range(18):
        x, y = rng.uniform(63, 193), rng.uniform(63, 193)
        if not inside(x, y):
            continue
        r = rng.uniform(4, 12) if i > 2 else rng.uniform(12, 21 if kind == "cratered" else 16)
        rim = [(x+cos(a)*r*rng.uniform(.8,1.03),y+sin(a)*r*.62) for a in (tau*n/11 for n in range(11))]
        if not all(inside(px,py) for px,py in rim):
            continue
        yield f'<polygon points="{points(rim)}" fill="{lo}" opacity=".56"/><polyline points="{points(rim[:6])}" fill="none" stroke="{hi}" stroke-opacity=".53" stroke-width="1.25"/>'
    for _ in range(9):
        x, y = rng.uniform(52, 189), rng.uniform(53, 191)
        chain = [(x,y),(x+6,y+2),(x+11,y-3),(x+16,y+1),(x+23,y-1)]
        if all(inside(px,py) for px,py in chain):
            yield f'<polyline points="{points(chain)}" fill="none" stroke="{lo}" stroke-opacity=".52" stroke-width="1.1"/>'
    yield "</svg>"


def build(folder):
    folder.mkdir(parents=True, exist_ok=True)
    for i, kind in enumerate(PALETTES):
        for variant in range(3 if i < 4 else 1):
            name = kind if variant == 0 else f"{kind}-{variant+1}"
            (folder / f"{name}.svg").write_text("\n".join(sprite(kind, 17813+i*19+variant*151))+"\n")


if __name__ == "__main__":
    build(Path(__file__).resolve().parents[1] / "assets/asteroids")
