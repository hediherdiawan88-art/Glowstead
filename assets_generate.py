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
# Original seasonal variations: warmer acoustic spring, bright summer, gentle
# autumn, cold bells in winter, and a faster low-register combat arrangement.
for k,(melody,beat,root) in enumerate([
    ([72,76,79,81,79,76,74,72,69,72,76,79,76,74,72,67],.46,48),
    ([67,71,74,79,81,79,74,71,72,76,79,84,81,79,76,74],.36,48),
    ([69,72,76,74,72,69,67,64,65,69,72,76,74,72,69,65],.60,45),
    ([72,79,84,86,84,79,76,72,74,81,86,89,86,81,78,74],.64,43),
    ([48,55,60,63,58,55,62,65,50,57,62,65,60,57,55,62],.28,36)
]):
    def phrase(t):
        idx=int(t/beat)%len(melody);local=t%beat
        f=440*2**((melody[idx]-69)/12)
        env=min(1,local/.018)*math.exp(-local*(5 if k!=3 else 2.4))
        bass=440*2**((root+(idx//4%3)*3-69)/12)
        return .22*env*(math.sin(2*math.pi*f*local)+.24*math.sin(2*math.pi*f*2*local))+.065*math.sin(2*math.pi*bass*t)*math.sin(math.pi*(t%(beat*4))/(beat*4))**2
    write('village_music_%d.wav'%k,len(melody)*beat,phrase)
write('step.wav',.10,lambda t:.22*math.exp(-t*42)*(random.random()*2-1))
# Layered original arcade combat audio: bass impact, metallic harmonics, hiss and magic tails.
def punch(t):
    return .64*math.exp(-t*19)*math.sin(2*math.pi*(95*t-42*t*t))+.27*math.exp(-t*28)*(random.random()*2-1)+.17*math.exp(-t*12)*math.sin(2*math.pi*860*t)
write('hit.wav',.32,punch)
write('critical.wav',.64,lambda t:.55*math.exp(-t*10)*math.sin(2*math.pi*(145*t-65*t*t))+.18*math.exp(-t*16)*(random.random()*2-1)+.23*math.exp(-t*5)*math.sin(2*math.pi*(1300*t-650*t*t)))
write('enemy_hit.wav',.40,lambda t:.57*math.exp(-t*12)*math.sin(2*math.pi*(82*t-35*t*t))+.26*math.exp(-t*17)*(random.random()*2-1))
write('spell.wav',.80,lambda t:.28*math.exp(-t*4)*math.sin(2*math.pi*(260*t+560*t*t))+.32*math.exp(-t*6)*math.sin(2*math.pi*(120*t-40*t*t))+.12*math.exp(-t*7)*(random.random()*2-1))
