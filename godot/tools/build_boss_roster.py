"""Original SVG portraits and capital ships: 100 stable captain identities, no remote assets."""
from pathlib import Path
import ast
import colorsys
import math
import random

ROOT=Path(__file__).resolve().parents[1]
PORTRAITS=ROOT/'assets/bosses/portraits'
SHIPS=ROOT/'assets/bosses/ships'

def poly(points,fill,stroke='#758c9f',width=1):
    return f'<polygon points="{points}" fill="{fill}" stroke="{stroke}" stroke-width="{width}" stroke-linejoin="round"/>'
def path(d,fill='none',stroke='#a0bcc8',width=1):
    return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{width}" stroke-linejoin="round"/>'
def circle(x,y,r,fill,stroke='none',width=1):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{width}"/>'

def portrait(n):
    species=n%20; variation=n//20; rng=random.Random(43177+n)
    accent='#'+''.join(f'{round(x*255):02x}' for x in colorsys.hsv_to_rgb((.05+n*.071)%1,.5,.92))
    skin=['#bf9980','#879da4','#74836c','#b3a48d','#688a79','#b38b75','#929a89','#968172','#9d877a','#819cac','#9a8780','#a9a095','#9d91ad','#819695','#8497a9','#a88e80','#8c7ca1','#a5a184','#9694a6','#b3a294'][species]
    hair=['#26394b','#b3b7b5','#673f3e','#bc9173','#222a36'][variation]
    # Separate species silhouettes, not one shared human head recoloured.
    heads=[
      '50,32 67,21 94,23 113,45 108,83 94,110 66,108 50,82',
      '48,31 65,20 104,27 115,49 109,99 82,113 53,95',
      '38,37 56,15 105,18 124,42 110,86 103,113 77,101 52,113 49,78',
      '56,23 86,18 110,37 112,70 100,94 83,112 63,96 49,64',
      '38,39 49,21 73,28 110,18 118,39 107,61 125,80 108,100 80,113 54,92',
      '49,28 81,15 111,29 119,61 108,101 82,115 51,96 40,57',
      '43,38 53,18 106,17 119,42 115,97 101,115 58,111 42,88',
      '35,49 48,24 75,16 106,25 124,51 114,83 129,104 95,109 78,117 46,101',
      '52,31 78,20 102,25 114,46 108,82 96,106 66,109 49,81',
      '36,54 44,30 64,17 94,17 119,34 125,60 109,81 95,99 63,97 49,77',
      '39,71 47,34 73,12 99,23 122,60 110,106 91,118 60,113',
      '48,34 65,17 102,23 116,50 106,82 98,113 68,114 49,87',
      '36,45 56,21 83,28 112,18 127,47 115,80 92,110 66,109 47,82',
      '42,31 117,31 121,94 99,111 58,110 39,88',
      '38,16 63,32 83,25 105,34 124,13 121,73 103,103 77,116 50,97 38,71',
      '46,39 63,22 99,20 116,45 109,79 99,106 79,118 58,99 43,73',
      '34,54 42,27 75,20 106,18 124,48 118,88 103,109 64,112 43,91',
      '40,43 62,20 102,24 119,48 111,77 91,91 80,115 62,96 44,80',
      '43,31 77,18 108,26 120,58 106,85 103,112 90,124 78,107 63,118 49,92',
      '50,28 73,18 101,24 116,46 112,77 98,100 80,111 61,95 46,66']
    xshift=(variation-2)*1.6
    a=[f'<svg xmlns="http://www.w3.org/2000/svg" width="384" height="384" viewBox="0 0 160 160"><defs><linearGradient id="bg" x2="1" y2="1"><stop stop-color="#182b42"/><stop offset="1" stop-color="#050b17"/></linearGradient><linearGradient id="face" x2="1" y2=".4"><stop stop-color="{skin}"/><stop offset="1" stop-color="#263b50"/></linearGradient></defs><rect width="160" height="160" fill="url(#bg)"/>']
    a.append(path(f'M8 26V8h31M121 8h31v28M8 131v21h32M123 152h29v-27',stroke=accent,width=1.4))
    for k in range(6):
        y=18+k*21
        a.append(path(f'M8 {y}h{rng.randint(4,18)}M141 {y+4}h12',stroke='#2b465b'))
    a.append(poly(f'16,160 22,{129-variation} 56,107 103,108 138,{128+variation} 148,160','#273f58','#6f8a9f',1.5))
    a.append(poly('44,160 55,119 79,130 105,118 116,160','#122638','#90a5ac'))
    for side in [-1,1]:
        x=80+side*49
        a.append(path(f'M{x-9} 132h18v9h-18z',accent,'#203c4e',.7))
    a.append(f'<g transform="translate({xshift} 0)">')
    a.append(poly(heads[species],'url(#face)','#a4b6b8',1.3))
    # Broad planes and linework preserve identity at the 80px radio portrait size.
    a.append(path('M80 34 80 64 70 78 86 82',stroke='#294153',width=2))
    eye_y=58+variation*1.5
    if species in [0,3,8,15,19]:
        a.append(path('M48 44 57 22 81 14 104 22 116 48 102 37 89 33 74 39 61 33z',hair,hair))
        if species==0: a.append(path('M99 36 91 91',stroke='#dfc7ac',width=2.7))
        if species==3: a.append(path('M48 42 44 82 55 104 60 56M107 32 118 65 109 97 104 52',hair,hair))
        if species==8: a.append(path('M52 80 64 93 82 89 103 81 99 107 82 122 61 108z','#b3b8b5','#788d9a'))
        if species==15: a.append(path('M48 52 113 47 115 62 48 66z','#142639',accent,2)); a.append(path('M53 72 67 83 97 81 108 76 102 112 78 129 56 109z',hair))
        if species==19: a.append(path('M97 28 114 39 114 67 102 59z','#334c60',accent)); a.append(circle(108,51,6,accent,'#e0f3ed',1))
    elif species==1:
        a.append(path('M50 38h61v15H50z','#162b40',accent,1.5))
        for j in range(3): a.append(circle(62+j*18,46,4,accent))
        a.append(path('M65 77h33v24H65z','#10283c','#8da6b1',1.5));a.append(path('M69 82h25m-25 6h25m-25 6h25',stroke=accent,width=2))
    elif species==2:
        for x in [52,103]: a.append(poly(f'{x},44 {x+14},56 {x+4},73 {x-10},60','#142938',accent,2))
        a.append(path('M63 80 54 99 74 111M96 79 106 99 86 112',stroke='#b8ad8a',width=6))
        a.append(path('M56 26 35 9M104 23 123 8',stroke=accent,width=3))
    elif species==4:
        a.append(path('M53 31 44 8 66 25M99 28 115 5 115 40',skin,'#9ab49c',2))
        a.append(path('M64 77 101 74 119 83 104 94 73 91z',skin,'#344b50',2))
        for j in range(5): a.append(poly(f'{77+j*6},87 {80+j*6},95 {82+j*6},87','#d6d8bd','#b1bba6',.5))
    elif species==5:
        a.append(path('M41 45 48 21 78 8 112 22 121 49 107 40 60 41z','#293e50',accent,2))
        a.append(path('M57 71 103 70 109 97 85 113 58 95z','#213b4d','#91a6ac',2));a.append(circle(82,86,13,'#102538',accent,2))
        for sign in [-1,1]: a.append(path(f'M{82+sign*17} 86q{sign*27} 5 {sign*22} 35',stroke='#7295a0',width=5))
    elif species==6:
        a.append(path('M44 47Q39 7 80 6Q123 7 116 47z','#24374e','#9ed1d8',2))
        for j in range(5): a.append(path(f'M{55+j*9} 41q-10-17 3-21q12 8 4 21',stroke='#d7a6bf',width=3))
        a.append(path('M42 49h77v17H42z','#263f50',accent,1.8))
        a.append(path('M68 85h27v22H68z','#193249','#88abb8'))
    elif species==7:
        a.append(path('M43 44 18 35 35 19 61 30M112 41 141 29 126 16 100 29',skin,'#bd9f84',2))
        for j in range(3): a.append(circle(57+j*23,59,7,'#102736',accent,2))
        a.append(path('M58 86 77 98 98 83M54 94 67 112M104 93 94 113',stroke='#c1ae9b',width=3))
    elif species==9:
        a.append(path('M35 57Q31 16 80 12Q125 15 128 58Q113 42 100 57Q80 41 60 57Q45 43 35 57z','#607f9a',accent,1.5))
        for j in range(6): a.append(path(f'M{48+j*13} 76q{(-1)**j*13} 20 0 {31+j%3*6}',stroke=accent,width=2))
    elif species==10:
        a.append(path('M29 111 35 51 70 7 100 13 132 67 129 123 102 99 106 52 78 30 52 53 54 96z','#14263c','#5b7389',2))
        a.append(path('M61 76 80 92 102 76 93 105 70 107z','#1a3045',accent,1.2))
    elif species==11:
        a.append(path('M54 79 67 86 94 84 106 75 102 102 92 117 70 118 55 102z','#a2a499','#607d87',1.5))
        for j in range(6): a.append(path(f'M{65+j*6} 94v15',stroke='#273b49',width=2))
        a.append(path('M60 58 69 44 78 63 73 75 60 71z','#162c3d'))
    elif species==12:
        a.append(path('M53 32 45 9 30 14M110 30 124 8 138 17',stroke=accent,width=3))
        for x in [56,103]: a.append(circle(x,60,16,'#172339',accent,2)); a.append(circle(x-3,56,6,'#b0d5dd'))
        a.append(path('M69 79 80 92 91 78 83 112 76 112z','#c3acb8'))
    elif species==13:
        a.append(circle(80,61,29,'#112a3e','#97b8c9',3)); a.append(circle(80,61,20,accent,'#d9f6ec',2));a.append(circle(76,57,9,'#efffff'))
        a.append(path('M55 97h51v8H55z','#102337',accent))
    elif species==14:
        a.append(poly('43,33 43,5 65,32',hair,accent));a.append(poly('99,33 125,4 120,45',hair,accent))
        a.append(path('M67 79 79 71 90 79 79 89z','#1b2e40',accent,1.5))
        for side in [-1,1]:
            a.append(path(f'M{80+side*19} 82l{side*20}-6m{-side*18} 11l{side*20} 3',stroke='#b2bdc3',width=1.2))
    elif species==16:
        for j in range(3):
            for side in [-1,1]: a.append(circle(80+side*(16+j*6),46+j*14,5,accent,'#d4daf2',1))
        a.append(path('M56 85 43 112M69 92 65 122M92 93 99 122M105 84 119 109',stroke='#c0a8c4',width=3))
    elif species==17:
        a.append(path('M67 63 96 62 111 78 84 106 67 86z','#a6a187','#d4c9a4',1.8))
        a.append(path('M46 39 27 14 69 28 80 9 103 29 132 19 116 49',skin,accent,2))
    elif species==18:
        for j in range(5): a.append(path(f'M{58+j*11} 78q{(-1)**j*15} 18 0 38t{(-1)**j*8} 8',stroke=skin,width=7))
        a.append(path('M55 36 77 25 107 36M51 43 79 33 113 45',stroke=accent,width=2))
    # Human/alien eyes remain readable, except deliberately non-humanoid lens faces.
    if species not in [1,2,7,12,13,16]:
        for side in [-1,1]:
            x=80+side*(20+variation)
            a.append(path(f'M{x-8} {eye_y-5}l16-2',stroke='#15293b',width=4))
            a.append(path(f'M{x-5} {eye_y+2}h10',stroke=accent,width=3))
    if species in [0,3,8,15,19]: a.append(path(f'M67 {91+variation}q13 5 26-2',stroke='#332f38',width=2))
    # Identity-specific implants, crests and asymmetry, kept away from the eyes.
    if variation==1: a.append(path('M34 73V36L27 26M31 73h10',stroke=accent,width=3));a.append(circle(27,24,4,accent))
    elif variation==2: a.append(path('M109 70 118 72 113 94 103 101',stroke=accent,width=4))
    elif variation==3: a.append(path('M60 20 73 3 94 19 88 30z','#6b7c90',accent,1.5));a.append(path('M47 85 62 71',stroke='#dfb3aa',width=2.5))
    elif variation==4:
        a.append(path('M42 46 33 62 36 96 49 111M118 45 129 63 123 100 110 112',stroke='#7c98ae',width=4))
        a.append(path('M56 31 67 38M99 34 107 43',stroke=accent,width=2))
    a.append('</g>')
    for y in range(5,160,5): a.append(path(f'M5 {y}h150',stroke='#6aacc0',width=.18))
    a.append('</svg>')
    return ''.join(a)

def ships():
    tree=ast.parse((ROOT/'tools/build_combat_art.py').read_text())
    templates=next(ast.literal_eval(node.value) for node in tree.body if isinstance(node,ast.Assign) and any(isinstance(t,ast.Name) and t.id=='bosses' for t in node.targets))
    templates += [
      ['M-155-24-95-63 21-56 150-18 170 0 150 18 21 56-95 63-155 24z','M-95-57-54-128 82-111 110-73 10-44z','M-95 57-54 128 82 111 110 73 10 44z'],
      ['M-155-16-62-32 125-28 168 0 125 28-62 32-155 16z','M-120-45-94-105 60-122 151-80 110-55-9-83-68-63z','M-120 45-94 105 60 122 151 80 110 55-9 83-68 63z'],
      ['M-171 0-92-34 91-30 156 0 91 30-92 34z','M-135-32-70-120-16-95 19-28z','M-135 32-70 120-16 95 19 28z','M20-30 127-112 163-81 87-18z','M20 30 127 112 163 81 87 18z'],
      ['M-159 0-113-66-25-97 76-77 150-31 173 0 150 31 76 77-25 97-113 66z','M-83-62-12-130 69-108 91-61z','M-83 62-12 130 69 108 91 61z'],
      ['M-145-28-96-48 71-41 174 0 71 41-96 48-145 28z','M-70-48-20-117 140-97 119-57z','M-70 48-20 117 140 97 119 57z','M-178-21-145-44-113-22-113 22-145 44-178 21z']]
    attachments=[ '',
      'M-151-97-77-115 71-95 136-65 82-52-23-72-121-56z M-151 97-77 115 71 95 136 65 82 52-23 72-121 56z',
      'M-13-51 175-61 190-43 51-31z M-13 51 175 61 190 43 51 31z',
      'M-189-20-150-133-103-124-88-79-139-21-139 21-88 79-103 124-150 133-189 20z',
      'M-150-92-60-137 63-123 148-72 125-50 49-89-50-100-124-66z M-150 92-60 137 63 123 148 72 125 50 49 89-50 100-124 66z',
      'M-157-56-65-136 143-115 168-91 43-78-48-62z',
      'M-113-111-66-135 24-118 63-72-24-60-91-79z M-113 111-66 135 24 118 63 72-24 60-91 79z',
      'M91-43 181-93 194-59 137-14z M91 43 181 93 194 59 137 14z',
      'M-194-86-162-110-113-51-127-10-127 10-113 51-162 110-194 86-164 0z',
      'M-164-61-95-119-43-111 9-50-74-30z M-164 61-95 119-43 111 9 50-74 30z']
    for n in range(100):
        family,config=n%10,n//10; rng=random.Random(19441+n)
        accent='#'+''.join(f'{round(x*255):02x}' for x in colorsys.hsv_to_rgb((.05+n*.071)%1,.5,.92))
        sx=1-config*.012; sy=1-config*.009
        a=[f'<svg xmlns="http://www.w3.org/2000/svg" width="720" height="520" viewBox="-200 -145 400 290"><defs><linearGradient id="metal" x2=".3" y2="1"><stop stop-color="#a2b5c3"/><stop offset=".3" stop-color="#486174"/><stop offset=".55" stop-color="#162b40"/><stop offset=".8" stop-color="#718b9f"/><stop offset="1" stop-color="#192d42"/></linearGradient></defs><g transform="scale({sx} {sy})">']
        pieces=templates[family]+([attachments[config]] if config else [])
        for j,d in enumerate(pieces):
            a.append(path(d,'url(#metal)','#9cafbb',1.3)); a.append(f'<clipPath id="h{j}"><path d="{d}"/></clipPath><g clip-path="url(#h{j})">')
            for k in range(24):
                x,y=rng.randint(-180,160),rng.randint(-125,120)
                a.append(path(f'M{x} {y}h{rng.randint(10,37)}l8 7-19 5',stroke='#0a1a2e',width=2.5))
                a.append(path(f'M{x+1} {y+2}h16',stroke='#afc4ce',width=.6))
            for k in range(9):
                x,y=rng.randint(-143,110),rng.randint(-104,102)
                a.append(path(f'M{x} {y}h19l8 5h-19z',accent,accent,.5))
            a.append('</g>')
        a.append(path('M-72-11-32-23 18 0-32 23-72 11z','#102337',accent,1.8))
        a.append(path('M-58-6-31-14-2 0-31 14-58 6z',accent,accent,.5))
        for sign in [-1,1]:
            x=-116+family*3; y=sign*(37+config*4)
            a.append(path(f'M{x} {y-5}h36v10h-36z','#14273b','#b1c5ca',1));a.append(path(f'M{x-8} {y}h28',stroke=accent,width=3))
        a.append('</g></svg>')
        (SHIPS/f'boss_{n+1:03d}.svg').write_text(''.join(a))

def build():
    PORTRAITS.mkdir(parents=True,exist_ok=True);SHIPS.mkdir(parents=True,exist_ok=True)
    for n in range(100): (PORTRAITS/f'captain_{n+1:03d}.svg').write_text(portrait(n))
    ships()
    print('100 original captain portraits and 100 original boss hull configurations generated.')
if __name__=='__main__':build()
