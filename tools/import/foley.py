"""Cut recordings into mono spot effects and cross-faded Ogg Vorbis ambience."""
from pathlib import Path
import sys
import numpy as np
import subprocess
from scipy.io import wavfile
from scipy.signal import butter,sosfilt,resample_poly
from fractions import Fraction

DEST=Path(__file__).resolve().parents[2]/'assets/audio'
ROOT=Path(sys.argv[1])
RATE=48000
clips={}
for name in ['courtyard','steps','grating','splash','site']:
    sr,pcm=wavfile.read(ROOT/(name+'.wav'))
    assert sr==RATE
    clips[name]=pcm.astype('f')/32768

def crop(name,a,b):
    return clips[name][int(a*RATE):int(b*RATE)]
def print_clip(name,data,loop=False,stereo=False,volume=.75,hp=36,lp=17200,speed=1):
    audio=data if stereo else data.mean(axis=1)
    audio=sosfilt(butter(2,[hp,lp],btype='bandpass',fs=RATE,output='sos'),audio,axis=0)
    if speed!=1:
        frac=Fraction(speed).limit_denominator(100)
        audio=resample_poly(audio,frac.denominator,frac.numerator,axis=0)
    if loop:
        n=min(int(.823*RATE),int(.203*len(audio)))
        a=np.arange(n)*np.pi/(2*n)
        if stereo:a=a[:,None]
        mix=audio[-n:]*np.cos(a)+audio[:n]*np.sin(a)
        audio=np.concatenate([mix,audio[n:-n]])
    else:
        attack=min(int(.004*RATE),len(audio)//6)
        sustain=min(int(.051*RATE),len(audio)//4)
        audio[:attack]*=np.linspace(0,1,attack)
        audio[-sustain:]*=np.linspace(1,0,sustain)
    audio=audio*volume/max(.000001,np.max(np.abs(audio)))
    bits=np.int16(np.rint(32767*audio))
    out=DEST/(name+'.wav')
    if loop:
        subprocess.run(['ffmpeg','-loglevel','error','-y','-f','s16le','-ar',str(RATE),'-ac',str(2 if stereo else 1),'-i','pipe:0','-codec:a','libvorbis','-q:a','5',str(out.with_suffix('.ogg'))],input=bits.tobytes(),check=True)
    else:wavfile.write(out,RATE,bits)

for key,source,peaks,time,vol in [
 ('concrete','steps',[.14,1.14,2.14],.54,.69),('asphalt','steps',[5.08,6.08,7.06],.583,.735),
 ('metal','grating',[.056,1.111,3.144],.803,.67),('wood','steps',[12,13,14],.631,.64),
 ('tile','steps',[15.96,16.92,17.92],.647,.61),('wet','splash',[1.08,2.37,3.06],.669,.718),
 ('soil','steps',[21.2,22.18,23.16],.662,.69)]:
    for i,peak in enumerate(peaks):
        a=max(0,peak-(.195 if key in ('soil','metal','wet') else .098))
        print_clip('step_%s_%d'%(key,i+1),crop(source,a,a+time),volume=vol,hp=48)
for key,a,b,vol,speed in [('open',.371,1.78,.69,.918),('close',3.526,4.51,.67,.936),
                         ('switch',6.083,6.485,.61,1),('torch',6.902,7.347,.558,1.17),
                         ('power',7.612,8.436,.76,.681),('ui',6.927,7.124,.49,1.69),
                         ('blocked',10.35,11.54,.52,1.13),('gear',.31,.723,.58,1.113)]:
    print_clip(key,crop('site',a,b),volume=vol,speed=speed)
# Only the unvoiced ranges from the location track are used.
print_clip('wind',crop('courtyard',0,24),True,True,volume=.458,hp=49)
print_clip('indoor',crop('courtyard',1,19),True,True,.272,52,890,.806)
print_clip('drip',crop('site',13.307,18.91),True,False,.477,191)
print_clip('drain',crop('site',13.81,18.93),True,False,.492,81,8211,.68)
print_clip('hum',crop('site',19.34,23.96),True,False,.21,42,2100)
print_clip('hall',crop('site',25.38,35.9),True,False,.54,54,6800,.737)
print_clip('ping',crop('site',26.12,35.51),True,False,.415,153,7821,1.22)
