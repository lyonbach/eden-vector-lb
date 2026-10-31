"""Original, deterministic fleet hulls for the 100 galaxy rewards; no external assets."""
from pathlib import Path
import colorsys

ROOT = Path(__file__).resolve().parents[1] / 'assets/ships'


def build():
    ROOT.mkdir(parents=True, exist_ok=True)
    for generation in range(1, 101):
        family = (generation - 1) % 5
        rgb = colorsys.hsv_to_rgb((.43 + generation * .087) % 1, .40, .96)
        accent = '#' + ''.join(f'{int(v * 255):02x}' for v in rgb)
        span = [66, 85, 74, 56, 80][family]
        nose = [137, 109, 151, 146, 124][family]
        plates = []
        for side in [-1, 1]:
            plates.append(f'<path d="M-101,{side*22} -70,{side*span} -23,{side*(span-8)} 53,{side*27} 94,{side*19} 12,{side*15} -31,{side*32}Z" fill="url(#wing)" stroke="#819ead"/>')
            plates.append(f'<path d="M-69,{side*(span-10)} -25,{side*(span-20)} 16,{side*30} -41,{side*38}Z" fill="url(#metal)" stroke="#d5e0dc" stroke-width=".5"/>')
            plates.append(f'<path d="M-53,{side*(span-15)} -24,{side*(span-21)} -9,{side*(span-28)} -36,{side*(span-21)}Z" fill="{accent}"/>')
            plates.append(f'<path d="M-111,{side*34-9} h53 l20,9 -20,9 h-53Z" fill="url(#metal)" stroke="#a3becb"/><path d="M-112,{side*34-5} h15 v10 h-15Z" fill="{accent}"/>')
            if family in [1, 4]:
                plates.append(f'<path d="M-15,{side*50} 35,{side*64} 70,{side*42} 34,{side*32}Z" fill="url(#metal)" stroke="#9eb6bf"/>')
            if family in [2, 3]:
                plates.append(f'<path d="M5,{side*27} {nose-2},{side*23} {nose+12},{side*13} 24,{side*14}Z" fill="url(#metal)" stroke="#9db5bd"/><path d="M85,{side*20} h22" stroke="{accent}" stroke-width="2"/>')
        ribs = ''.join(f'<path d="M{x},-42 v15 M{x},27 v15" stroke="#11283c" stroke-width="2.6"/>' for x in range(-91, -45, 8))
        serial = ''.join(f'<rect x="{-60+i*6}" y="12" width="3" height="3" fill="{accent}"/>' for i in range(2 + generation % 7))
        svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="660" height="400" viewBox="-160 -100 330 200">
<defs><linearGradient id="metal" x2=".25" y2="1"><stop stop-color="#d8e2de"/><stop offset=".29" stop-color="#7797aa"/><stop offset=".55" stop-color="#2c465d"/><stop offset=".79" stop-color="#afc5c9"/><stop offset="1" stop-color="#314b61"/></linearGradient><linearGradient id="wing" x2=".6" y2="1"><stop stop-color="#5a778c"/><stop offset="1" stop-color="#10283f"/></linearGradient><linearGradient id="glass" x2=".5" y2="1"><stop stop-color="#e0fff6"/><stop offset=".3" stop-color="{accent}"/><stop offset="1" stop-color="#0f354c"/></linearGradient></defs>
{''.join(plates)}{ribs}
<path d="M-104,-20 -46,-31 27,-18 {nose},0 27,18 -46,31 -104,20Z" fill="url(#metal)" stroke="#c4d3d2"/>
<path d="M-80,-9 -33,-23 31,-10 {nose-22},0 31,10 -33,23 -80,9Z" fill="#27465d"/>
<path d="M-42,-15 -19,-24 31,-11 61,0 20,7 -39,0Z" fill="#091c30" stroke="#aecbcf"/>
<path d="M-30,-14 -16,-18 30,-8 47,-1 18,3 -30,-3Z" fill="url(#glass)" stroke="#c9f1e7" stroke-width=".5"/>
<path d="M-4,-15 -11,0 M24,-8 19,3" stroke="#dbfff1" stroke-width=".7"/>
<path d="M47,-8 {nose-3},0 47,8 68,0Z" fill="#a4bcc5"/><path d="M72,0 H{nose-2}" stroke="{accent}" stroke-width="2"/>
<path d="M-62,19 -21,11 2,16 -32,24Z" fill="{accent}"/>{serial}
<path d="M-91,-16 -60,-22 M-91,16 -76,18 M34,14 63,7" stroke="#e0ece5" stroke-width=".7"/>
</svg>'''
        (ROOT / f'relic_{generation:03d}.svg').write_text(svg)
    print('100 original reward hulls generated.')


if __name__ == '__main__':
    build()
