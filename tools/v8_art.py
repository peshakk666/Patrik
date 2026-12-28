"""Deterministic seamless roof artwork and looped synthetic vehicle sounds."""
from pathlib import Path
import wave
import numpy as np
from PIL import Image, ImageDraw
ROOT=Path(__file__).resolve().parents[1]/'game'/'assets'
N=512

def roof_texture(name, base, shape, seed):
    rng=np.random.default_rng(seed)
    im=Image.new('RGB',(N*3,N*3),base)
    d=ImageDraw.Draw(im)
    w,h=(64,48) if shape=='shingles' else ((64,64) if shape=='slate' else (64,64))
    # Repeat a single tile pattern over a larger canvas and crop the center.
    rows=N//h; cols=N//w
    if N%h: h=64; rows=8
    shades=rng.integers(-19,20,size=(rows,cols)); moss=rng.random((rows,cols))
    def shade(c,k):return tuple(max(0,min(255,int(v+k))) for v in c)
    for j in range(-1,rows*3+1):
        y=j*h; offset=w//2 if j%2 else 0
        for i in range(-2,cols*3+2):
            x=i*w+offset; q=shades[j%rows,i%cols]; c=shade(base,q)
            if shape=='moss' and moss[j%rows,i%cols]>.56:c=tuple(int(a*.72+b*.28) for a,b in zip(c,(83,116,54)))
            if shape=='slate':
                d.polygon([(x+2,y+2),(x+w-2,y+2),(x+w-2,y+h-8),(x+w-10,y+h-2),(x+9,y+h-2),(x+2,y+h-8)],fill=c,outline=shade(c,-24),width=2)
            elif shape=='shingles':
                d.rounded_rectangle((x+1,y+1,x+w-2,y+h-2),radius=5,fill=c,outline=shade(c,-31),width=2)
                for k in (12,25,42,52):d.line((x+k,y+6,x+k+2,y+h-8),fill=shade(c,-8),width=1)
            else:
                d.rounded_rectangle((x+1,y+1,x+w-2,y+h-3),radius=8,fill=c,outline=shade(c,-34),width=2)
                d.rounded_rectangle((x+7,y+6,x+22,y+h-9),radius=5,fill=shade(c,13))
                d.line((x+w-8,y+9,x+w-8,y+h-12),fill=shade(c,-13),width=3)
            d.line((x+8,y+5,x+w-9,y+5),fill=shade(c,21),width=2)
            d.line((x+7,y+h-6,x+w-8,y+h-6),fill=shade(c,-26),width=3)
    im=im.crop((N,N,2*N,2*N)); a=np.asarray(im).astype(float)
    # Periodic low-frequency weathering and fine grain, not photographic noise.
    y,x=np.mgrid[:N,:N]; grain=rng.normal(0,1.8,(N,N))+3*np.sin(x*2*np.pi/N*5+np.sin(y*2*np.pi/N*3))+2*np.cos(y*2*np.pi/N*7)
    Image.fromarray(np.uint8(np.clip(a+grain[:,:,None],0,255))).save(ROOT/'materials'/f'v8_roof_{name}.png')

def flat_texture(name,base,seed,wood=False):
    rng=np.random.default_rng(seed); y,x=np.mgrid[:N,:N]; tau=2*np.pi
    if wood:
        f=7*np.sin(y*tau/N*17+2*np.sin(x*tau/N*2))+3*np.sin(y*tau/N*53)+rng.normal(0,1.5,(N,N)); f-=13*((y%128)<3)
    else:
        f=5*np.sin(x*tau/N*4+np.sin(y*tau/N*2))+4*np.cos(y*tau/N*6)+rng.normal(0,3,(N,N));f-=8*((x%128)<2);f-=5*((y%256)<2)
    Image.fromarray(np.uint8(np.clip(np.array(base)+f[:,:,None],0,255))).save(ROOT/'materials'/f'v8_roof_{name}.png')

def sounds():
    out=ROOT/'v8';out.mkdir(exist_ok=True);sr=22050;rng=np.random.default_rng(808)
    def time(s):return np.arange(int(sr*s))/sr
    def noise(n,lo,hi):
        z=rng.normal(size=n); sp=np.fft.rfft(z); fr=np.fft.rfftfreq(n,1/sr); filt=np.exp(-(fr/hi)**4)*(1-np.exp(-(fr/max(lo,1))**4));v=np.fft.irfft(sp*filt,n);return v/max(np.std(v),1e-8)
    def save(name,v,level=.72):
        v=np.asarray(v);v=v-np.mean(v);v=v/max(1e-8,np.max(np.abs(v)))*level
        with wave.open(str(out/(name+'.wav')),'wb') as f:f.setparams((1,2,sr,0,'NONE','not compressed'));f.writeframes(np.int16(v*32767).tobytes())
    t=time(4); tau=2*np.pi
    # integer-cycle oscillators and cyclic FFT noise create seamless loops.
    for name,f in [('idle',36),('rev',84),('diesel',28)]:
        pulse=sum((.55/k**.8)*np.sin(tau*f*k*t+.3*k) for k in range(1,11));mod=.84+.12*np.sin(tau*2*t)+.04*np.sin(tau*5*t)
        save(name,pulse*mod+.14*noise(len(t),50,1250)+.07*np.sin(tau*(f/2)*t),.70)
    save('tires_asphalt',noise(len(t),150,2400)*(.8+.2*np.sin(tau*3*t)),.55)
    save('tires_gravel',noise(len(t),80,3200)*(.58+.42*np.sin(tau*9*t)**2),.65)
    t=time(1.25);env=np.minimum(t/.04,1)*np.minimum((1.25-t)/.17,1);freq=18*t+32*t*t
    save('ignition',env*(.7*np.sin(tau*freq)+.25*np.sin(tau*freq*2)+.18*noise(len(t),80,1800)),.72)
    t=time(.7);env=np.minimum(t/.035,1)*np.minimum((.7-t)/.12,1);save('horn',env*(np.sin(tau*392*t)+.8*np.sin(tau*494*t)+.2*np.sin(tau*784*t)),.65)
    t=time(.65);env=np.minimum(t/.04,1)*np.exp(-5*t);save('brake',env*(.6*noise(len(t),400,3800)+.18*np.sin(tau*(1100*t-220*t*t))),.48)

def cloud_texture():
    rng=np.random.default_rng(882);n=512
    fy=np.fft.fftfreq(n)[:,None]*n;fx=np.fft.rfftfreq(n)[None,:]*n;rad=np.sqrt(fx*fx+fy*fy)
    a=np.zeros((n,n))
    for scale,weight in [(5,.53),(12,.26),(26,.13),(54,.06),(110,.02)]:
        f=np.fft.rfft2(rng.normal(size=(n,n)));band=np.exp(-((rad-scale)/(scale*.55))**2)
        v=np.fft.irfft2(f*band,s=(n,n));a+=v/v.std()*weight
    Image.fromarray(np.uint8(np.clip(.5+a*.28,0,1)*255),'L').save(ROOT/'materials'/'v8_cloud_noise.png')

if __name__=='__main__':
    for i,(name,base,shape) in enumerate([('red',(165,77,47),'tile'),('ochre',(179,118,65),'tile'),('slate',(70,86,101),'slate'),('moss',(126,100,62),'moss'),('shingles',(115,82,58),'shingles')]):roof_texture(name,base,shape,800+i)
    flat_texture('flat',(104,111,113),813);flat_texture('fascia',(93,73,55),814,True);sounds();cloud_texture()
