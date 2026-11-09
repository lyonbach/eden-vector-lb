"""100 original silhouettes: 20 hull architectures x 5 structural configurations."""
from pathlib import Path
import colorsys
import random

ROOT = Path(__file__).resolve().parents[1] / 'assets/ships'
# Each outline is designed separately; later configurations alter the structure,
# not just paint. All shapes face right in the game's shared 330 x 200 frame.
HULLS = [
['-120,-15 -38,-31 148,0 -38,31 -120,15', '-90,-26 -35,-84 45,-54 102,-13 -18,-21', '-90,26 -35,84 45,54 102,13 -18,21'],
['-116,-24 -48,-32 28,-20 64,0 28,20 -48,32 -116,24', '-67,-26 -37,-69 139,-46 155,-27 25,-25', '-67,26 -37,69 139,46 155,27 25,25'],
['-75,-29 27,-25 92,0 27,25 -75,29 -109,0', '-112,-18 -78,-76 47,-86 117,-41 105,-25 36,-60 -54,-54 -83,-12', '-112,18 -78,76 47,86 117,41 105,25 36,60 -54,54 -83,12'],
['-128,-24 -10,-39 126,-18 146,9 82,33 -103,28', '-81,-36 -49,-84 79,-71 92,-46', '-125,25 -102,66 -32,81 48,59 41,33'],
['-93,-17 71,-21 125,0 71,21 -93,17', '-126,-53 -43,-75 101,-62 139,-43 80,-30 -100,-31', '-126,53 -43,75 101,62 139,43 80,30 -100,31'],
['-98,-23 -35,-38 126,0 -35,38 -98,23', '-104,-23 -131,-84 -55,-68 61,-25 -8,-18', '-104,23 -131,84 -55,68 61,25 -8,18'],
['-141,-12 -27,-27 160,0 -27,27 -141,12', '-70,-23 -21,-64 3,-48 74,-15', '-70,23 -21,64 3,48 74,15'],
['-116,-6 -84,-60 -2,-88 105,-65 46,-42 -16,-30 62,0 -16,30 46,42 105,65 -2,88 -84,60 -116,6'],
['-130,-32 -73,-66 48,-59 116,-31 137,0 116,31 48,59 -73,66 -130,32', '-66,-64 -16,-89 45,-75 63,-53', '-66,64 -16,89 45,75 63,53'],
['-90,-18 66,-19 128,0 66,19 -90,18', '-108,-57 -55,-85 7,-69 46,-24 -18,-20', '-108,57 -55,85 7,69 46,24 -18,20', '-136,-13 -102,-28 -60,-17 -64,17 -102,28 -136,13'],
['-125,-17 22,-27 151,0 22,27 -125,17', '-89,-31 -57,-65 127,-57 147,-39 27,-27', '-89,31 -57,65 127,57 147,39 27,27'],
['-94,-21 -15,-35 104,0 -15,35 -94,21', '-127,-37 -84,-86 41,-78 131,-32 83,-26 24,-54 -53,-55 -101,-24', '-127,37 -84,86 41,78 131,32 83,26 24,54 -53,55 -101,24'],
['-118,0 -29,-46 116,0 -29,46', '-65,-46 4,-90 83,-51 40,-35 -3,-57 -35,-35', '-65,46 4,90 83,51 40,35 -3,57 -35,35'],
['-109,-21 119,-26 149,0 119,26 -109,21', '-117,-83 -55,-68 -25,-22 -25,22 -55,68 -117,83 -137,54 -117,0 -137,-54'],
['-126,0 -96,-28 -55,-35 -24,-21 22,-31 61,-21 136,0 61,21 22,31 -24,21 -55,35 -96,28', '-82,-29 -55,-79 -24,-62 -29,-22', '-42,29 -8,78 24,55 16,24'],
['-105,-20 46,-29 121,0 46,29 -105,20', '-123,-62 -39,-81 95,-61 44,-42 -70,-42', '-123,62 -39,81 95,61 44,42 -70,42', '-53,-38 -26,-48 3,-30 -12,-22', '-53,38 -26,48 3,30 -12,22'],
['-116,0 -69,-21 -33,-83 10,-77 45,-27 129,0 45,27 10,77 -33,83 -69,21', '-88,-33 -113,-75 -72,-66 -42,-22', '-88,33 -113,75 -72,66 -42,22'],
['-139,-36 -88,-58 63,-55 133,-31 146,0 133,31 63,55 -88,58 -139,36', '-105,-59 -68,-78 79,-70 101,-52', '-105,59 -68,78 79,70 101,52'],
['-128,-24 -61,-38 29,-19 83,0 29,19 -61,38 -128,24', '-61,-33 101,-91 153,-65 39,-16', '-61,33 101,91 153,65 39,16'],
['-118,-22 -33,-34 49,-20 100,0 49,20 -33,34 -118,22', '-118,-68 -40,-86 121,-54 145,-30 62,-35 -52,-48 -98,-42', '-118,68 -40,86 121,54 145,30 62,35 -52,48 -98,42']]

def build():
    ROOT.mkdir(parents=True, exist_ok=True)
    for generation in range(1, 101):
        family, variant = (generation - 1) % 20, (generation - 1) // 20
        rng = random.Random(17813 + generation)
        accent = '#' + ''.join(f'{int(v*255):02x}' for v in colorsys.hsv_to_rgb((.43+generation*.087)%1,.55,.95))
        sx, sy = 1 - variant * .022, 1 - variant * .025
        pieces=[]
        for index, points in enumerate(HULLS[family]):
            coordinates=[]
            for point in points.split():
                x,y=map(float,point.split(','))
                # The later five configurations stretch separate panels in different directions.
                if index: x += variant * (3 if index % 2 else -4); y += (1 if y>0 else -1)*variant*1.7
                coordinates.append(f'{x*sx:.1f},{y*sy:.1f}')
            poly=' '.join(coordinates)
            pieces.append(f'<polygon points="{poly}" fill="#07121d" opacity=".7" transform="translate(3 4)"/><polygon points="{poly}" fill="url(#metal)" stroke="#c4d7df" stroke-width="1.2"/><clipPath id="p{index}"><polygon points="{poly}"/></clipPath><g clip-path="url(#p{index})">')
            for n in range(24):
                x,y=rng.randint(-133,125),rng.randint(-85,80)
                pieces.append(f'<path d="M{x} {y}h{rng.randint(12,36)}l9 7-17 3" fill="none" stroke="#081b2d" stroke-width="2.4"/><path d="M{x} {y+2}h17" stroke="#e5eef2" stroke-opacity=".65" stroke-width=".55"/>')
            for n in range(7):
                x,y=rng.randint(-100,80),rng.randint(-65,65)
                pieces.append(f'<path d="M{x} {y}h17l8 4h-18z" fill="{accent}"/><path d="M{x} {y+7}h17" stroke="#081b2d" stroke-width="2"/>')
            pieces.append('</g>')
        # Structural variants add different propulsion pods, split nose booms or dorsal spines.
        if variant in [1,3]:
            for sign in [-1,1]:
                y=sign*(63+family%3*5)
                pieces.append(f'<path d="M-115 {y-7}h55l20 7-20 7h-55z" fill="url(#metal)" stroke="#a7c3cf"/><path d="M-115 {y-4}h10v8h-10z" fill="{accent}"/>')
        if variant in [2,4]:
            for sign in [-1,1]:
                y=sign*(12+family%4*3)
                pieces.append(f'<path d="M-5 {y-4} 151 {y-4} 158 {y} 151 {y+4}-5 {y+4}z" fill="url(#metal)" stroke="#8babbc"/><path d="M98 {y}h55" stroke="{accent}" stroke-width="2"/>')
        if variant==3:
            pieces.append(f'<path d="M-149-17-128-91-77-88-63-56-96-24-96 24-63 56-77 88-128 91-149 17z" fill="url(#metal)" stroke="#a7c7d2"/><path d="M-136-58-117-75-95-73M-136 58-117 75-95 73" fill="none" stroke="{accent}" stroke-width="3"/>')
        if variant==4:
            collars = [
                'M25-52 65-83 130-74 153-36 136-29 110-56 72-61 43-36z M25 52 65 83 130 74 153 36 136 29 110 56 72 61 43 36z',
                'M-151-87-89-72-56-35-96-29z M-151 87-89 72-56 35-96 29z',
                'M-122-75 92-91 151-64 127-44-85-52z M-80 50 85 59 132 74-24 82z',
                'M-8-16 102-26 158-11 164 0 158 11 102 26-8 16 53 0z',
                'M-24-56 76-86 136-64 111-43 41-41z M-24 56 76 86 136 64 111 43 41 41z']
            pieces.append(f'<path d="{collars[family%5]}" fill="url(#metal)" stroke="#a7c7d2"/>')
        if variant>=3:
            pieces.append(f'<path d="M-118-10-69-19-18-8 75 0-18 8-69 19-118 10z" fill="#213d52" stroke="#b6c8ca"/>')
        canopy_x = 8 if family in [1,3,4,13,17] else -10
        pieces.append(f'<path d="M{canopy_x-38}-10 {canopy_x-15}-20 {canopy_x+26}-10 {canopy_x+50} 0 {canopy_x+6} 11 {canopy_x-38} 6z" fill="#071724" stroke="#bedbe2"/><path d="M{canopy_x-30}-8 {canopy_x-13}-14 {canopy_x+22}-6 {canopy_x+33} 0 {canopy_x+4} 5 {canopy_x-30} 2z" fill="url(#glass)"/><path d="M{canopy_x-7}-12v17" stroke="#e3ffff" stroke-width=".8"/>')
        for sign in [-1,1]:
            for n in range(3):
                pieces.append(f'<rect x="{-102+n*8}" y="{sign*16-4}" width="4" height="8" fill="#071522"/><path d="M{-102+n*8} {sign*16-3}v6" stroke="{accent}" stroke-width="1.5"/>')
        art=f'''<svg xmlns="http://www.w3.org/2000/svg" width="660" height="400" viewBox="-160 -100 330 200"><defs><linearGradient id="metal" x2=".3" y2="1"><stop stop-color="#d4e0e3"/><stop offset=".28" stop-color="#8299aa"/><stop offset=".48" stop-color="#193248"/><stop offset=".53" stop-color="#4c6c80"/><stop offset=".74" stop-color="#9ab0bc"/><stop offset="1" stop-color="#253c52"/></linearGradient><linearGradient id="glass" x2=".4" y2="1"><stop stop-color="#e5fff9"/><stop offset=".4" stop-color="{accent}"/><stop offset="1" stop-color="#18495d"/></linearGradient></defs>{''.join(pieces)}</svg>'''
        (ROOT/f'relic_{generation:03d}.svg').write_text(art)
    print('100 structurally distinct reward hulls: 20 architectures × 5 configurations.')

if __name__ == '__main__': build()
