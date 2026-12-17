import math, wave, struct, pathlib
p=pathlib.Path(__file__).parent/'assets';p.mkdir(exist_ok=True)
sr=22050
def write(name,duration,fn):
    with wave.open(str(p/name),'w') as w:
        w.setparams((1,2,sr,0,'NONE','not compressed'))
        w.writeframes(b''.join(struct.pack('<h',int(max(-1,min(1,fn(i/sr)))*32767)) for i in range(int(sr*duration))))
notes=[60,64,67,72,69,67,64,62,57,60,64,69,67,64,62,55,59,62,67,71,69,67,64,62,60,64,67,72,74,72,67,64]
def tone(t):
    beat=.48; idx=int(t/beat)%len(notes); local=t%beat; f=440*2**((notes[idx]-69)/12)
    env=min(1,local/.022)*math.exp(-local*5)
    root=[48,45,43,48][(idx//8)%4]; bass=440*2**((root-69)/12)
    return .2*env*(math.sin(2*math.pi*f*local)+.25*math.sin(4*math.pi*f*local))+.045*math.sin(2*math.pi*bass*t)*math.sin(math.pi*(t%(beat*8))/(beat*8))**2
write('music.wav',len(notes)*.48,tone)
write('chime.wav',.45,lambda t:.32*min(1,t/.01)*math.exp(-t*12)*(math.sin(2*math.pi*784*t)+.5*math.sin(2*math.pi*1176*t)))
# Set loop flag on music import after Godot first import using editor import configuration.
# Original action sound effects, synthesized deterministically.
import random
random.seed(71)
write('attack.wav',.24,lambda t: .44*math.exp(-t*16)*(math.sin(2*math.pi*(650*t-900*t*t))*.55+(random.random()*2-1)*.45))
write('defeat.wav',.45,lambda t: .35*math.exp(-t*7)*(math.sin(2*math.pi*(210*t-110*t*t))+.22*math.sin(2*math.pi*570*t)))
write('loot.wav',.75,lambda t: .20*math.exp(-(t%0.12)*12)*math.sin(2*math.pi*[523,659,784,1047,1319,1568][min(5,int(t/.12))]*t)*math.exp(-t*1.8))
