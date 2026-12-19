"""Original loop for Glowstead's dragon; does not sample or copy any recording."""
import math, random, array, wave
from pathlib import Path
RATE=22050
BEAT=60/126
SIZE=round(RATE*BEAT*64)
LEFT=array.array('f',[0])*SIZE
RIGHT=array.array('f',[0])*SIZE
def note(at, length, midi, vol, pan, kind):
    offset=round(at*BEAT*RATE)
    n=round(length*BEAT*RATE)
    f=440*2**((midi-69)/12)
    rng=random.Random(41+offset)
    for i in range(n):
        t=i/RATE
        env=min(1,t/.022,(n-i)/(.06*RATE))
        a=t*math.tau*f
        if kind=="drum":
            value=(math.sin(a+7*(1-math.exp(-24*t)))+.30*rng.uniform(-1,1))*math.exp(-13*t)
        elif kind=="ost":
            value=(math.sin(a)+.36*math.sin(2*a)+.18*math.sin(3*a))*math.exp(-5*t)
        else:
            value=(math.sin(a)+.51*math.sin(a*1.003)+.20*math.sin(a*2.005))*min(1,t/.22)
        idx=(offset+i)%SIZE
        LEFT[idx]+=value*env*vol*(1-pan*.45)
        RIGHT[idx]+=value*env*vol*(1+pan*.45)
for bar,bass in enumerate([38,38,34,36,38,41,34,33,38,38,34,36,38,41,34,33]):
    at=bar*4
    for j, semitone in enumerate([0,7,0,3,0,10,7,3]):
        note(at+j*.5,.46,bass+semitone,.11,-.24 if j%2 else .24,"ost")
    for tone in [bass-12,bass+12,bass+19]:
        note(at,4.18,tone,.038,.05,"pad")
    for beat in [0,1.5,2.5,3.25]:
        note(at+beat,.55,30+(2 if beat==2.5 else 0),.17,0,"drum")
    if bar>=4:
        for beat,interval in [(0,19),(1.25,22),(2.5,17),(3.5,15)]:
            note(at+beat,.72,bass+interval,.045,.35,"ost")
out=array.array('h')
for l,r in zip(LEFT,RIGHT):
    out.extend((int(23000*math.tanh(l)),int(23000*math.tanh(r))))
with wave.open(str(Path(__file__).parent/'assets/crossover/ember_gate.wav'),'wb') as wav:
    wav.setparams((2,2,RATE,0,'NONE','not compressed'))
    wav.writeframes(out.tobytes())
