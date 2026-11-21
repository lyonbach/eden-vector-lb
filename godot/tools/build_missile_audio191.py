"""A short pressure/ejection transient followed by a restrained rocket-motor whoosh.
Only the launch cue changes; existing music and impact/explosion masters are untouched.
"""
from pathlib import Path
import math, random, wave, array, json
ROOT=Path(__file__).resolve().parents[1]/'assets/audio'
RATE=32000

def read(name):
 with wave.open(str(ROOT/name)) as w:
  assert w.getsampwidth()==2
  values=array.array('h',w.readframes(w.getnframes()));channels=w.getnchannels();rate=w.getframerate()
 return [sum(values[i:i+channels])/(channels*32768) for i in range(0,len(values),channels)],rate

def sample(data,rate,t):
 x=t*rate;i=int(x)
 if i<0 or i>=len(data)-1:return 0.0
 return data[i]*(1-(x-i))+data[i+1]*(x-i)

rows=[]
for variant in [1,2]:
 duration=.54+(variant-1)*.025;rng=random.Random(19100+variant);body,br=read('explosion_medium_'+str(variant)+'.wav')
 signal=[];low=0.;sub=0.;pressure=0.;phase=0.
 for i in range(int(duration*RATE)):
  t=i/RATE;n=rng.uniform(-1,1)
  cutoff=1900-850*min(1,t/.40)
  low+=(1-math.exp(-2*math.pi*cutoff/RATE))*(n-low)
  sub+=(1-math.exp(-2*math.pi*145/RATE))*(n-sub)
  attack=1-math.exp(-t*70)
  jet=(low-sub)*attack*math.exp(-t*5.8)*.90
  raw=sample(body,br,t*.92)
  pressure+=.11*(raw-pressure)
  phase+=2*math.pi*(125-45*min(1,t/.15))/RATE
  eject=math.sin(phase)*math.exp(-t*24)*.12
  # The low recorded transient seats the launch; filtered air supplies the tail.
  value=jet+(pressure*.28+eject)*(1-math.exp(-t*450))
  tail=min(1,max(0,(duration-t)/.075));signal.append(value*tail)
 rms=math.sqrt(sum(x*x for x in signal)/len(signal));peak=max(map(abs,signal));gain=min(.145/max(rms,1e-9),.74/max(peak,1e-9))
 pcm=array.array('h',(round(max(-.98,min(.98,x*gain))*32767) for x in signal))
 name='missile_departure191_'+str(variant)+'.wav'
 with wave.open(str(ROOT/name),'wb') as w:w.setparams((1,2,RATE,0,'NONE',''));w.writeframes(pcm.tobytes())
 rows.append({'file':name,'seconds':duration,'rms_dbfs':20*math.log10(rms*gain),'peak':peak*gain,'mean':sum(pcm)/(32768*len(pcm)),'bytes':len(pcm)*2})
print(json.dumps(rows,indent=2))
