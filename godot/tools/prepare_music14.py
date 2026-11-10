"""Prepare looped Vorbis game copies; never modifies the supplied WAV masters.
Requires numpy, scipy, soundfile, pyloudnorm and imageio-ffmpeg in a disposable env.
"""
from pathlib import Path
import argparse,json,hashlib,subprocess,gc
import numpy as np
import soundfile as sf
import pyloudnorm as pyln
from scipy import signal
import imageio_ffmpeg

def true_peak(data,rate):
    peak=0.0
    for at in range(0,len(data),rate*8):
        part=data[max(0,at-64):min(len(data),at+rate*8+64)]
        peak=max(peak,float(np.max(np.abs(signal.resample_poly(part,4,1)))))
    return 20*np.log10(max(peak,1e-12))

def tempo(data,rate):
    mono=np.mean(data,axis=1)[::240]
    _,_,z=signal.stft(mono,rate/240,nperseg=128,noverlap=96)
    flux=np.maximum(0,np.diff(np.abs(z),axis=1)).sum(axis=0)
    env_rate=rate/240/32
    corr=signal.correlate(flux-flux.mean(),flux-flux.mean(),mode='full')[len(flux)-1:]
    lo,hi=int(env_rate*60/180),int(env_rate*60/75)
    lag=lo+int(np.argmax(corr[lo:hi+1]));return round(60*env_rate/lag,1)

def process(source,out,id):
    data,rate=sf.read(source,dtype='float32',always_2d=True)
    assert rate==48000 and data.shape[1]==2
    original=len(data)/rate
    # Remove only digital silence; retain the complete arrangement.
    block=rate//20
    energy=np.array([np.sqrt(np.mean(data[a:a+block]**2)) for a in range(0,len(data),block)])
    active=np.flatnonzero(energy>10**(-48/20))
    start=max(0,int(active[0]*block)-rate//10);end=min(len(data),int((active[-1]+1)*block)+rate//10)
    data=data[start:end]
    bpm=tempo(data,rate)
    overlap=int(rate*min(1.2,max(.65,120/bpm)))
    phase=np.linspace(0,np.pi/2,overlap,endpoint=False)[:,None]
    join=data[-overlap:]*np.cos(phase)+data[:overlap]*np.sin(phase)
    data=np.concatenate((data[overlap:-overlap],join)).astype('float32')
    loud=pyln.Meter(rate).integrated_loudness(data)
    peak=true_peak(data,rate)
    gain=min(-17.0-loud,-2.5-peak)
    data*=10**(gain/20)
    temp=out/(id+'.tmp.wav');sf.write(temp,data,rate,subtype='FLOAT')
    target=out/(id+'.ogg')
    subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(),'-hide_banner','-loglevel','error','-y','-i',str(temp),'-c:a','libvorbis','-q:a','4',str(target)],check=True)
    temp.unlink()
    decoded,_=sf.read(target,dtype='float32',always_2d=True)
    row={'id':id,'source_file':source.name,'source_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),'source_seconds':round(original,3),'seconds':round(len(decoded)/rate,3),'sample_rate':rate,'channels':2,'tempo_estimate':bpm,'gain_db':round(gain,2),'lufs':round(pyln.Meter(rate).integrated_loudness(decoded),2),'true_peak_dbtp':round(true_peak(decoded,rate),2),'loop_overlap_seconds':round(overlap/rate,3),'bytes':target.stat().st_size}
    assert row['true_peak_dbtp'] < -1.3
    print(json.dumps(row),flush=True)
    del data,decoded;gc.collect()
    return row

def main():
    parser=argparse.ArgumentParser();parser.add_argument('--user-dir',type=Path,required=True);args=parser.parse_args()
    root=Path(__file__).resolve().parents[1];out=root/'assets/audio/music_v2';out.mkdir(exist_ok=True)
    items=[(root/'assets/audio'/f'{id}.wav',id) for id in ['menu','hangar','boss','belt']+[f'sector_{i}' for i in range(6)]]
    items += [(args.user_dir/(title+'.wav'),id) for title,id in [('Digital Dojo','digital_dojo'),('Sector 7 Glitch','sector_7_glitch'),('Hyperspace','hyperspace')]]
    rows=[process(source,out,id) for source,id in items]
    (out/'preparation.json').write_text(json.dumps({'target_lufs':-17,'true_peak_ceiling':-1.3,'method':'full arrangement, silence trim, equal-power wrap overlap, constant loudness gain with true-peak headroom, Vorbis q4','tracks':rows},indent=2)+'\n')
if __name__=='__main__':main()
