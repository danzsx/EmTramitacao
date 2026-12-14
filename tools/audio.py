"""Synthesize original instrumental loops and Foley with NumPy. Run from repository root."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
rng = np.random.default_rng(419)
out = Path('game/audio')
def timeline(length):
    return np.arange(round(rate*length))/rate

def emit(name,s,level=0.75):
    with wave.open(str(out/(name+'.wav')),'w') as f:
        f.setparams((1,2,rate,0,'NONE','not compressed'))
        f.writeframes(np.int16(s*32760*level/max(1e-8,np.abs(s).max())).tobytes())

def noise(t,n=1):
    return np.convolve(rng.normal(size=len(t)),np.ones(n)/np.sqrt(n),'same')
def tone(t,hz):
    return np.sin(np.pi*2*t*hz)
def note(m,length=3):
    t=timeline(length)
    f=440*2**((m-69)/12)
    p=sum(np.exp(-t*(.95+i*.38))*tone(t,f*i*(1+.00016*i*i))*(1./i**1.55) for i in range(1,8))
    return (p+.18*tone(t,f*1.002)*np.exp(-t*1.95))*(1-np.exp(-t*130))*np.minimum(1,(length-t)*6)

t=timeline(.48)
emit('stamp', (noise(t,3)*.56+tone(t,98-85*t)+.63*tone(t,222))*np.exp(-t*29)+np.roll(noise(t,2)*np.exp(-t*58),1750)*.34)
emit('paper',noise(t,6)*np.sin(t*6.54)**2*(.6+.3*tone(t,7))*.35+noise(t)*np.exp(-t*13)*.055)
emit('step',(noise(t,20)+tone(t,100))*np.exp(-t*22),.35)
emit('tick',note(76,.4)*np.exp(-timeline(.4)*16),.28)
emit('bell',note(76)+.45*note(88)+.24*note(83))
emit('chair',(.12*noise(t,10)+tone(t,133+tone(t,3)*27)*.23+tone(t,351+tone(t,3)*12)*.06)*np.sin(t*6.54)**2)
t=timeline(12)
emit('fan',(tone(t,60)+tone(t,121)*.15+noise(t,66)*.84+noise(t)*.06)*(.7+.2*tone(t,.5)),.19)
for name,shift in [('office',0),('water',-5)]:
    track=np.zeros(rate*48)
    chords=[[41,48,55,57,60,64],[40,47,55,59,62,67],[38,45,53,57,60,65],[36,43,52,55,59,64],
            [41,48,55,57,60,64],[40,47,54,56,62,64],[45,52,55,59,60,64],[43,50,53,57,60,62]]
    melody=[76,74,72,69,67,71,69,64,65,69,72,76,71,69,67,62]
    for k in range(16):
        c=chords[k%8]
        for i,pos in enumerate([0,.48,.77,1.5,1.98,2.31]):
            off=round((k*3+pos)*rate)
            ns=note(c[[0,2,4,1,3,5][i]]+shift)
            if name=='water': ns=ns[::-1]
            track[(off+np.arange(len(ns)))%len(track)]+=ns*[.6,.21,.25,.38,.24,.25][i]
        for beat,pitch in [(0,melody[k]),(1.14,melody[k]+(-3 if k%2==0 else 2)),(2.25,melody[(k+1)%16])]:
            if beat>0 and (k%3==0 or k>13): continue
            off=round((k*3+beat)*rate)
            ns=note(pitch+shift)
            track[(off+np.arange(len(ns)))%len(track)]+=ns*(.33 if beat==0 else .15)
    track+=np.roll(track,8732)*.17+np.roll(track,14522)*.09
    emit(name,track,.56)
