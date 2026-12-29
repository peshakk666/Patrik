"""Deterministic procedural foley for the VI campaign. No input samples."""
from pathlib import Path
import numpy as np
import wave
RATE=24000
rng=np.random.default_rng(744)
out=Path(__file__).resolve().parents[1]/'game'/'veil'
def time(n):
    return np.arange(round(n*RATE))/RATE
def osc(hz,t):
    return np.sin(2*np.pi*hz*t)
def save(name,v):
    with wave.open(str(out/(name+'.wav')),'wb') as w:
        w.setparams((1,2,RATE,0,'NONE','NONE'))
        w.writeframes((v/np.max(np.abs(v))*27600).astype('<i2').tobytes())
def air(t,n):
    return np.convolve(rng.normal(size=len(t)),np.hanning(n)/np.sqrt(n),'same')
def crow():
    t=time(1.95)
    v=0*t
    for start,length,base,rise in [(0,.18,487,110),(.195,.17,530,126),(.39,.28,670,87),(.69,1.08,615,-82)]:
        u=np.clip((t-start)/length,0,1)
        hz=base+rise*u-138*np.exp(-18*u)+12*osc(17,t)+4*air(t,10)-90*u**6
        ph=np.cumsum(hz)*2*np.pi/RATE
        v+=np.minimum(1,u*19)*(1-u**4)*(.51*np.sin(ph)+.36*np.sin(2*ph)+.23*np.sin(3*ph)+.12*np.sin(5*ph)+.07*air(t,6))
    return v
if __name__=='__main__':
    save('crow',crow())
    t=time(6)
    save('breath',.34*osc(73,t)+.3*osc(73.5,t)+.15*osc(110,t)+.075*osc(220,t)+.7*air(t,73)*np.sin(np.pi*t/3)**4)
    t=time(.92)
    save('scratch', (air(t,12)+.5*air(t,3))*sum(np.exp(-((t-a)/.071)**2) for a in [.19,.49,.79]))
    t=time(3)
    save('overtone',sum((osc(f,t)+.5*osc(f*2.002,t)+.13*osc(f*5,t))*np.exp(-2.2*(t-s))*np.clip(130*(t-s),0,1) for f,s in [(432,0),(648,.31),(863,.92)]))
    t=time(4)
    save('rain',air(t,7)+.7*air(t,29)+rng.normal(size=len(t))*.42)
    # Two distinct distances, and two different materials in the stone chamber.
    def strike(t, start, frequency, duration):
        u=np.maximum(t-start,0)
        return np.minimum(u*500,1.)*np.exp(-u/duration)*(
            .5*osc(frequency,u)+.23*osc(2.41*frequency,u)+.21*air(t,10))
    t=time(3.2)
    save('knock',sum(strike(t,s,f,.09)+.26*strike(t,s+.218,f*.987,.18)
                     for s,f in [(0,490),(.37,490),(.74,487),(1.54,198),(2.12,198)]))
    save('path',sum(strike(t,s,109,.07)+air(t,6)*np.exp(-((t-s)/.08)**2)*.28
                    for s in [.15,.93,1.63]))
    water=.17*air(t,24)+.36*air(t,51)
    for i in range(50):
        u=np.maximum(0,t-rng.uniform(.09,3.))
        water+=np.minimum(u*240,1.)*np.exp(-21*u)*osc(rng.uniform(300,1200)+875*u,u)*.15
    save('brook',water*np.sin(np.pi*t/3.2)**.78)
