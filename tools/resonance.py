"""Original 22.05 kHz ambience and foley for ELOHIM."""
from pathlib import Path
import numpy as np
from scipy.signal import butter,sosfilt
from scipy.io.wavfile import write
out=Path(__file__).resolve().parents[1]/"game/echo/sound"
rng=np.random.default_rng(744)
rate=22050
def clock(s):return np.arange(int(rate*s))/rate
def noise(t,f):return sosfilt(butter(2,f,fs=rate,output='sos'),rng.normal(size=t.size))
def save(name,v):
 v[:200]*=np.linspace(0,1,200)
 v[-200:]*=np.linspace(1,0,200)
 write(out/(name+'.wav'),rate,np.int16(v*28000/np.max(np.abs(v))))
t=clock(16)
hum=sum(np.sin(np.pi*2*t*f+np.sin(.78*t+i))*(.55+.45*np.sin(.39*t+i))/(1+i*.36) for i,f in enumerate([73.42,110.,147.,220.01,293.65,329.62,440.03,659.3]))
save('veil',hum*np.sin(np.pi*t/16)**1.4)
bell=sum(np.sin(np.pi*2*t*f)*np.exp(-t*(.36+i*.15))/(i+1) for i,f in enumerate([293.7,587.4,880.,1161.,1422.]))
whisper=(noise(t,2300)-noise(t,900))*(.12+.05*np.sin(t*21))*np.exp(-((t-10)**2)/.67)
save('bell',bell+np.roll(bell,rate//2)*.21+whisper)
t=clock(7)
flame=noise(t,260)*.81+noise(t,1200)*.071
for a in rng.uniform(.03,6.9,158):
 q=t-a
 flame+=(q>0)*np.exp(-np.maximum(q,0)*rng.uniform(90,480))*rng.uniform(.14,.83)*np.sin(q*rng.uniform(2800,12400))
save('fire',flame)
# One dry foot contact per clip. Keep the attack and never repeat the waveform as an echo.
t=clock(.32)
def grain(start,attack,decay):
 a=np.maximum(t-start,0)
 return (1-np.exp(-a/attack))*np.exp(-a/decay)
for key,f in [('rock',1680),('leaf',4050),('trail',1030)]:
 for i in range(4):
  contact=.01+rng.uniform(0,.006)
  thump=noise(t,178)*grain(contact,.005,.041)*1.6
  grit=noise(t,f)*grain(contact+.004,.004,.024)*(.44 if key=='rock' else .17)
  roll=noise(t,630)*grain(contact+rng.uniform(.042,.073),.017,.041)*.29
  if key!='rock':
   for j in range(23):
    pos=rng.uniform(.02,.16)
    grit+=noise(t,f)*grain(pos,.002,rng.uniform(.003,.011))*rng.uniform(.02,.091)
  a=thump+grit+roll
  a=sosfilt(butter(2,68,fs=rate,btype="highpass",output='sos'),a)
  save(key+str(i),a)
