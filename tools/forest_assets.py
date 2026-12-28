"""Generate seamless packed noise and the two-note whistle. No external samples."""
from pathlib import Path
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
from scipy.io.wavfile import write
folder=Path(__file__).resolve().parents[1]/'game'/'wild'
r=np.random.default_rng(5917)
sr=44100
def wave(hz):return np.sin(np.cumsum(hz)*(2*np.pi/sr))
def envelope(t,dt):return np.minimum(1,t/.052)**1.4*np.minimum(1,(dt-t)/.11)**1.1
def save(key,s):
    write(folder/(key+'.wav'),sr,(np.clip(s,-1,1)*32766).astype('int16'))
sound=np.zeros(int(sr*1.35))
for start,dt,base,glide in [(0,.325,1060,156),(.38,.75,1490,-256)]:
    t=np.arange(round(dt*sr))/sr
    f=base+glide*(1-np.exp(-6*t))+13*np.sin(35*t)-125*np.exp(-42*t)+r.normal(0,6,len(t))
    y=(.42*wave(f)+.029*wave(f*2)+r.normal(0,.01,len(t)))*envelope(t,dt)
    for k in range(3):
        j=round((start+.091*k)*sr)
        sound[j:j+len(y)]+=y*(.17**k)
save("call",sound)
for i,f in enumerate((293.66,369.99,439.99,587.33)):
    t=np.arange(0,1.7,1./sr)
    y=sum((.28/n)*wave(f*(n+.003*n*n)+.56*np.sin(12*t))*np.exp(-3.3*t*n) for n in (1,2,3,5))
    save("string%d"%i,y*np.minimum(1,t/.012))
n=1024
def field(scale,aspect=1):
    raw=gaussian_filter(r.normal(size=(n,n)),[scale*aspect,scale],mode="wrap")
    return raw/raw.std()
def norm(a):return np.uint8(np.clip(128+43*a,0,255))
mask=norm(field(41)+field(8)*.5+field(2)*.24)
vein=norm(field(3,5)*.8+field(1)*.52+field(.5)*.26)
gravel=norm(np.abs(field(4))*(-1.7)+field(1)*.47+field(.45)*.34+1.6)
Image.fromarray(np.stack([mask,vein,gravel],axis=-1)).save(folder/'lichen.png')
