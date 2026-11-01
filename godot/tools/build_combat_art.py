"""Original layered SVG combat hulls. Run independently of the player's ship art."""
from pathlib import Path
import random
ROOT = Path(__file__).resolve().parents[1] / 'assets/enemies'
ROOT.mkdir(exist_ok=True)

def hull(name, pieces, accent, seed):
    rng = random.Random(seed)
    svg = ['<svg xmlns="http://www.w3.org/2000/svg" width="720" height="520" viewBox="-180 -130 360 260"><defs><linearGradient id="metal" x2=".4" y2="1"><stop stop-color="#a3adb2"/><stop offset=".25" stop-color="#516675"/><stop offset=".52" stop-color="#1b2939"/><stop offset=".75" stop-color="#66737c"/><stop offset="1" stop-color="#182532"/></linearGradient><linearGradient id="panel"><stop stop-color="#152230"/><stop offset="1" stop-color="#4c5969"/></linearGradient></defs>']
    for index, path in enumerate(pieces):
        svg.append(f'<path d="{path}" fill="url(#metal)" stroke="#a5b6bd" stroke-width="1.3" stroke-linejoin="bevel"/>')
        svg.append(f'<clipPath id="p{index}"><path d="{path}"/></clipPath><g clip-path="url(#p{index})">')
        for n in range(32):
            x, y = rng.randint(-165, 140), rng.randint(-120, 110)
            svg.append(f'<path d="M{x} {y}h{rng.randint(12,42)}l8 8h-18" fill="none" stroke="#0a1522" stroke-width="2.6"/><path d="M{x+1} {y+3}h18" stroke="#c2d4dc" stroke-opacity=".35" stroke-width=".6"/>')
        for n in range(12):
            x, y = rng.randint(-145, 130), rng.randint(-100, 100)
            svg.append(f'<rect x="{x}" y="{y}" width="16" height="5" rx="1" fill="{accent}" opacity=".8"/><path d="M{x} {y+8}h20m-20 4h20" stroke="#07101c" stroke-width="2"/>')
        svg.append('</g>')
    svg.append(f'<path d="M-64-10-22-18 9 0-22 18-64 10z" fill="#061624" stroke="{accent}" stroke-width="1.5"/><path d="M-57-5-24-10-6 0-24 10-57 5z" fill="{accent}" opacity=".7"/><path d="M-130 0h40" stroke="{accent}" stroke-width="4"/><path d="M-128-2h35" stroke="#f2faff" stroke-width="1"/>')
    svg.append('</svg>')
    (ROOT / (name + '.svg')).write_text(''.join(svg))

regular = {
'drone': ['M-146 0-60-35 58-28 118 0 58 28-60 35z', 'M-22-22 58-84 105-70 60-14z', 'M-22 22 58 84 105 70 60 14z'],
'interceptor': ['M-170 0-30-22 140 0-30 22z', 'M-38-15 105-108 148-86 52-2z', 'M-38 15 105 108 148 86 52 2z'],
'carrier': ['M-130-42 98-48 152-25 152 25 98 48-130 42-165 0z', 'M-75-44-30-104 137-98 154-57 72-47z', 'M-75 44-30 104 137 98 154 57 72 47z'],
'scavenger': ['M-120-20 32-43 132-23 148 29 28 43-120 20z', 'M-135-26-160-70-100-94 100-74 100-49-101-60z', 'M-135 26-160 70-100 94 100 74 100 49-101 60z'],
'bulwark': ['M-142-65-75-106 0-100 100-60 135 0 100 60 0 100-75 106-142 65-110 0z', 'M-145-66-165-44-140 0-165 44-145 66-112 42-96 0-112-42z'],
'sniper': ['M-172-7-70-12-28-35 132-28 157 0 132 28-28 35-70 12-172 7z', 'M-24-29 70-66 122-54 97-20z', 'M-24 29 70 66 122 54 97 20z']}
for i, (name, paths) in enumerate(regular.items()): hull(name, paths, ['#ff9b70','#f8759e','#a78aff','#e8c46d','#78cbe4','#f56b77'][i], i+17813)
# Deliberately different silhouettes: salvage barge, split-wing interceptor, segmented organism,
# mining hammer, twin cathedral. Their center mass matches the shared collision circle.
bosses = [
['M-160-49-80-67 86-56 163-23 163 39 88 61-83 52-160 27z', 'M-98-65-39-122 134-112 152-76 46-58z', 'M-70 53-25 97 153 112 146 71 49 53z', 'M-169-31-123-42-111 42-164 54-176 31z'],
['M-172 0-23-41 156-23 122 0 156 23-23 41z', 'M-54-24 31-125 164-99 112-63 19-13z', 'M-54 24 31 125 164 99 112 63 19 13z'],
['M-165 0-128-55-67-77-15-40 62-66 141-41 175 0 141 41 62 66-15 40-67 77-128 55z', 'M-73-67-27-121 16-98 5-54z', 'M-73 67-27 121 16 98 5 54z', 'M75-45 132-105 155-72 141-32z', 'M75 45 132 105 155 72 141 32z'],
['M-100-32 144-34 169 0 144 34-100 32z', 'M-110-123-53-108-36-25-36 25-53 108-110 123-147 102-133 0-147-102z', 'M-85-111-55-103-61-58-95-55z', 'M-85 111-55 103-61 58-95 55z'],
['M-150-76-88-120 99-105 160-74 132-32-80-28z', 'M-150 76-88 120 99 105 160 74 132 32-80 28z', 'M-79-32-30-57 52-30 99 0 52 30-30 57-79 32-128 0z', 'M-16-108 28-128 65-106 18-82z', 'M-16 108 28 128 65 106 18 82z']]
for i, paths in enumerate(bosses): hull('boss-'+str(i), paths, ['#ffa46e','#89d4ff','#d49cff','#f4d06b','#ff739d'][i], 222+i)
print('6 enemy hulls and 5 distinct boss hulls generated.')
