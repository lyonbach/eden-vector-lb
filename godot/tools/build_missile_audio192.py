"""Short ignition punches. No sustained air/noise tail; source music/impacts untouched."""
from pathlib import Path
import math, wave, array, json
ROOT=Path(__file__).resolve().parents[1]/'assets/audio'
RATE=32000
rows=[]
for variant in [1,2]:
 duration=.18+(variant-1)*.01;signal=[];phases=[0.,0.,0.]
 for i in range(round(duration*RATE)):
  t=i/RATE;attack=1-math.exp(-t*700);tail=min(1,max(0,(duration-t)/.022))
  value=0.
  for j,(start,end,weight,decay) in enumerate([(225,125,.38,32),(390,265,.16,45),(760,500,.055,68)]):
   frequency=(end+(start-end)*math.exp(-t*32))*(1.0 if variant==1 else .96)
   phases[j]+=2*math.pi*frequency/RATE
   value+=math.sin(phases[j])*weight*math.exp(-t*decay)
  signal.append(value*attack*tail)
 peak=max(map(abs,signal));gain=.64/peak
 pcm=array.array('h',(round(x*gain*32767) for x in signal));name=f'missile_ignition192_{variant}.wav'
 with wave.open(str(ROOT/name),'wb') as w:w.setparams((1,2,RATE,0,'NONE',''));w.writeframes(pcm.tobytes())
 energy=[x*x for x in signal];total=sum(energy);elapsed=0.;t95=0.
 for i,e in enumerate(energy):
  elapsed+=e
  if elapsed>=total*.95:t95=i/RATE;break
 late=signal[round(.14*RATE):];late_rms=math.sqrt(sum(x*x for x in late)/max(1,len(late)))*gain
 rows.append({'file':name,'duration':duration,'peak':.64,'rms_dbfs':20*math.log10(math.sqrt(total/len(signal))*gain),'energy95_seconds':t95,'tail_after140ms_dbfs':20*math.log10(max(1e-9,late_rms))})
print(json.dumps(rows,indent=2))
