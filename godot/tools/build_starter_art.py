"""Distinct native SVG silhouettes for the defensive and assault starter hulls."""
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
DEFS='''<defs><linearGradient id="plate" x1="0" y1="0" x2=".7" y2="1"><stop stop-color="#dce7e4"/><stop offset=".35" stop-color="#8ea9b6"/><stop offset=".54" stop-color="#334d65"/><stop offset=".8" stop-color="#adc0c8"/><stop offset="1" stop-color="#243c54"/></linearGradient><linearGradient id="dark" x2=".4" y2="1"><stop stop-color="#526b83"/><stop offset="1" stop-color="#152b43"/></linearGradient><linearGradient id="glass" x2="1" y2=".6"><stop stop-color="#d4fff7"/><stop offset=".3" stop-color="#75c3e1"/><stop offset="1" stop-color="#102e4a"/></linearGradient></defs>'''

def specialize_starters():
 aegis='''<path d="M-105-48-76-89 1-83 74-46 103-19 103 19 74 46 1 83-76 89-105 48Z" fill="url(#dark)" stroke="#b1c4d3" stroke-width="2"/>
<path d="m-93-41 30-35 56 4 59 31-20 13-73-8Zm0 82 30 35 56-4 59-31-20-13-73 8Z" fill="url(#plate)" stroke="#d1dce0"/>
<path d="M-116-50h40v29h-40Zm0 71h40v29h-40Z" fill="#2a455e" stroke="#8ba8bd" stroke-width="2"/>
<path d="M-121-44h11v17h-11Zm0 71h11v17h-11Z" fill="#b3e7ff"/>
<path d="m-69-35 36-19 76 6 49 28v40L43 48l-76 6-36-19Z" fill="url(#plate)" stroke="#dfebec" stroke-width="2"/>
<path d="m-55-19 27-19 61 4 40 20v28L33 34l-61 4-27-19Z" fill="#1a344c" stroke="#7da7c5" stroke-width="2"/>
<path d="m-22-18 41-6 27 14v20L19 24l-41-6Z" fill="url(#glass)" stroke="#c5eaff"/>
<path d="M-44-10h12v20h-12ZM-63-61l30 6m-30 116 30-6M57-33l22 11m-22 55 22-11" fill="none" stroke="#a6d7ff" stroke-width="4"/>
<path d="M52-10h59v7H52Zm0 13h59v7H52Z" fill="#718b9c" stroke="#c8dbe1"/>
<path d="M-88-25v50m9-53v56m14-42v28M-20-45 6-43m-26 88 26-2" stroke="#1c344b" stroke-width="3"/>
<circle cx="-12" cy="0" r="7" fill="#8fc7f2" stroke="#d2f1ff" stroke-width="2"/>
<g fill="#e1f4ff"><circle cx="-72" cy="-65" r="2"/><circle cx="-72" cy="65" r="2"/><circle cx="38" cy="-40" r="2"/><circle cx="38" cy="40" r="2"/></g>'''
 ravager='''<path d="M-103-22-123-72-74-67-15-38 64-56 122-41 84-30 42-18 33 0 42 18 84 30 122 41 64 56-15 38-74 67-123 72-103 22Z" fill="url(#dark)" stroke="#c3b5a5" stroke-width="1.5"/>
<path d="m-89-53 20-4 47 24-16 13-40-8Zm0 106 20 4 47-24-16-13-40 8Z" fill="url(#plate)" stroke="#d4d8d5"/>
<path d="M-29-42 67-49 141-37 146-28 48-28-21-24Zm0 84L67 49l74-12 5-9H48l-69-4Z" fill="url(#plate)" stroke="#e2d9cc" stroke-width="1.5"/>
<path d="M36-39h104v5H36Zm0 73h104v5H36Z" fill="#ebaa6e"/>
<path d="M126-39h20v13h-20Zm0 65h20v13h-20Z" fill="#2e2f37" stroke="#ffd1a0"/>
<path d="m-98-14 65-16 65 15L85 0 32 15l-65 15-65-16Z" fill="url(#plate)" stroke="#dce4e0" stroke-width="1.5"/>
<path d="m-34-13 24-7 45 13 20 7-20 7-45 13-24-7Z" fill="#143046" stroke="#f0c090"/>
<path d="m-18-10 14-3 33 11 10 2-10 2L-4 13l-14-3Z" fill="url(#glass)" stroke="#f5d4ae"/>
<path d="M-112-12h28v24h-28Z" fill="#354955" stroke="#b3bdbc"/><path d="M-115-8h9V8h-9Z" fill="#ffc18c"/>
<path d="M-73-41l17 7m-17 7 17 7m-17 21 17-7m-17 21 17-7" stroke="#182f45" stroke-width="3"/>
<g fill="#ffd0a0"><circle cx="-87" cy="-48" r="2"/><circle cx="-87" cy="48" r="2"/><circle cx="59" cy="-45" r="1.5"/><circle cx="59" cy="45" r="1.5"/></g>'''
 for name,body in [('aegis',aegis),('ravager',ravager)]:
  (ROOT/'assets/ships'/f'{name}.svg').write_text('<svg xmlns="http://www.w3.org/2000/svg" width="1000" height="600" viewBox="-160 -100 330 200">'+DEFS+body+'</svg>\n')
if __name__=='__main__':specialize_starters()
