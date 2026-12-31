"""Loopable stream/leaf spectra, bubble resonances and wet timber foley, no voice input."""
import wave
from pathlib import Path
import numpy as np
from scipy.signal import butter,sosfilt

OUT=Path(__file__).resolve().parents[1]/'game/lany'
rate=24000
rng=np.random.default_rng(4450164)

def noise(n,a,b):
    v=sosfilt(butter(3,[a,b],fs=rate,btype='band',output='sos'),rng.normal(size=n))
    return v/v.std()

def write(name,s,x=.82):
    with wave.open(str(OUT/(name+'.wav')),'wb') as f:
        f.setparams((1,2,rate,0,'NONE',''))
        f.writeframes((s*(32760*x/max(abs(s)))).astype('<i2').tobytes())

def bubbles(seconds,n):
    total=int(rate*seconds)
    s=np.zeros(total)
    for i in range(n):
        pos=rng.integers(0,total)
        a=rng.uniform(.25,1.1)
        t=np.arange(int(rate*rng.uniform(.025,.135)))/rate
        v=np.sin(2*np.pi*rng.uniform(330,2600)*t*(1+.69*t))*np.exp(-5*t/t[-1])*np.minimum(1,t*2400)
        s[(pos+np.arange(len(v)))%total]+=v*a
    return s

if __name__=="__main__":
    n=rate*7
    t=np.arange(n)/rate
    for name in ['proud','pad','listi']:
        e=np.exp(.1*noise(n,1,7))
        if name=='proud':v=(.26*noise(n,180,930)+.16*noise(n,900,5200))*e+bubbles(7,870)
        if name=='pad':v=.49*noise(n,67,415)+(.38*noise(n,410,4600)+.16*noise(n,2100,8700))*e+bubbles(7,1510)*.31
        if name=='listi':v=(.38*noise(n,250,650)+.3*noise(n,1800,6800))*(1+.34*np.sin(t*2.7)+.21*np.cos(t*7.4))*e
        k=rate//2
        v[:k]=v[:k]*np.linspace(0,1,k)+v[-k:]*np.linspace(1,0,k)
        write(name,v[:-k])
    t=np.arange(rate)/rate
    write('splash',(bubbles(1,280)+.8*noise(rate,110,2200))*np.exp(-t*6)*np.minimum(1,t*70))
    t=np.arange(rate//4)/rate
    write('drevo',(.51*noise(len(t),175,1300)+np.sin(t*1130)+.64*np.sin(t*1721))*np.exp(-t*31)*np.minimum(1,t*410),.61)
