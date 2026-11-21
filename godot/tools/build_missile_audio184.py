"""Additive one-shot cues from the approved explosions; music and original FX stay intact."""
from pathlib import Path
import math,random,wave,array,json
ROOT=Path(__file__).resolve().parents[1]/'assets/audio'
RATE=44100

def read(name):
 with wave.open(str(ROOT/name)) as w:
  assert w.getsampwidth()==2
  a=array.array('h',w.readframes(w.getnframes()));channels=w.getnchannels();rate=w.getframerate()
 return [sum(a[i:i+channels])/(channels*32768) for i in range(0,len(a),channels)],rate

def at(data,rate,t,pitch=1):
 x=t*rate*pitch;i=int(x)
 if i<0 or i>=len(data)-1:return 0.
 return data[i]*(1-(x-i))+data[i+1]*(x-i)

def save(name,signal):
 maximum=max(abs(x) for x in signal);gain=.78/max(.001,maximum);a=array.array('h')
 for i,x in enumerate(signal):
  fade=min(1,i/220,(len(signal)-1-i)/700);v=max(-.95,min(.95,x*gain*max(0,fade)));sample=round(v*32767);a.extend([sample,sample])
 with wave.open(str(ROOT/name),'wb') as w:w.setparams((2,2,RATE,0,'NONE',''));w.writeframes(a.tobytes())
 return {'file':name,'seconds':round(len(signal)/RATE,3),'peak':round(max(map(abs,a))/32768,3),'bytes':len(a)*2}

out=[]
for variant in [1,2]:
 rng=random.Random(18400+variant);base,rate=read(Path('missile.wav'));signal=[];low=0.;band=0.
 for i in range(int(RATE*.36)):
  t=i/RATE;noise=rng.uniform(-1,1);low+=.09*(noise-low);band+=.32*(noise-band)
  env=(1-math.exp(-t*200))*math.exp(-t*11)
  jet=(band-low)*env*.85;body=math.sin(2*math.pi*(145*t+45*t*t))*math.exp(-t*18)*.12
  signal.append(at(base,rate,t,.94+variant*.035)*.45+jet+body)
 out.append(save(f'missile_launch_{variant}.wav',signal))
 rock,rr=read(Path(f'rock_sfx/rock_medium_{variant}.wav'));blast,br=read(Path(f'explosion_medium_{variant}.wav'));signal=[];low=0.
 for i in range(int(RATE*1.0)):
  t=i/RATE;x=at(rock,rr,t,.82)*.35+at(blast,br,t,.9)*.85;low+=.16*(x-low)
  pressure=math.sin(2*math.pi*(85*t+24*(1-math.exp(-t*12))))*math.exp(-t*9)*.1
  signal.append(low*.85+x*.25+pressure)
 out.append(save(f'explosion_missile_{variant}.wav',signal))
 source,sr=read(Path(f'explosion_large_{variant}.wav'));signal=[];low=0.
 for i in range(int(RATE*1.18)):
  t=i/RATE;x=at(source,sr,t,.78);low+=.12*(x-low)
  signal.append(low*.8+x*.22+math.sin(2*math.pi*72*t)*math.exp(-t*7)*.08)
 out.append(save(f'explosion_boss_rupture_{variant}.wav',signal))
print(json.dumps(out,indent=2))
