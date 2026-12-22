"""Compose the PHASE score entirely from oscillators and deterministic noise.
120 BPM, eight 4/4 bars in D minor. Placement is circular, including the reverb tails.
"""
from pathlib import Path
import os,sys,argparse,wave
import numpy as np
from scipy.signal import butter,sosfilt,fftconvolve,resample_poly
from scipy.ndimage import maximum_filter1d,uniform_filter1d
from film import ffmpeg
import subprocess as sp
from readback import loudness
S=48000
N=16*S
rng=np.random.default_rng(74192)
tau=2*np.pi
sin=np.sin;cos=np.cos;exp=np.exp
tone=np.zeros((N,2));drums=tone.copy();air=tone.copy();aux=tone.copy();sub=tone.copy()
def grid(d):return np.arange(round(S*d))/S
def pitch(note):return 440*2**((note-69)/12)
def smooth(x):
    x=np.clip(x,0.,1.)
    return x*x*(3.-2.*x)
def band(a,low,high,o=3):
    return sosfilt(butter(o,[low,high],btype='bandpass',fs=S,output='sos'),a,axis=0)
def noise(x,l,h):
    f=band(rng.normal(size=len(x)),l,h)
    return f/(np.std(f)+1e-6)
def place(dst,at,a,vol=1.,pan=0.,send=0.):
    if np.ndim(pan)>0:pan=np.clip(pan,-1,1)
    theta=(pan+1)*tau/8.
    seg=np.column_stack((a*np.cos(theta),a*np.sin(theta)))*vol
    n=len(seg);i=round(at*S)%N;k=min(n,N-i)
    for ar,m in [(dst,1.),(aux,send)]:
        if m:
            ar[i:i+k]+=m*seg[:k]
            if n>k:ar[:n-k]+=m*seg[k:]
def phase(f):return tau*np.cumsum(f)/S
def tap(at,v=1,f=1,p=0):
    x=grid(.095)
    s=noise(x,1800,12350)*.5+sin(4770*f*tau*x)*.36+sin(1330*f*tau*x)*.45
    place(drums,at,s*exp(-x*211)*smooth(x/.0004),v,p,.12)
def kick(at,v=1.,note=30,heavy=0):
    x=grid(.79+heavy*.24)
    freq=pitch(note)
    u=tau*(freq*x+112*.024*(1-exp(-x/.024))+352*.0025*(1-exp(-x/.0025)))
    env=exp(-x*(10.-2.2*heavy))*smooth(x/.00075)*smooth((x[-1]-x)/.108)
    y=sin(u)+.17*sin(u*2-.12)*exp(-x*17)+.09*sin(3.*u)*exp(-x*8)
    air=noise(x,980,6890)*exp(-x*288)
    s=np.tanh(1.68*y)*env+.28*air*smooth(x/.00023)
    place(drums,at,s,v,0,.034)
def snap(at,v,p=.08):
    x=grid(.37);u=phase(186.+85*exp(-x*59.))
    n=noise(x,1180,11730);vnoise=noise(x,511,2870)
    e=exp(-x*20)+.66*exp(-np.maximum(0.,x-.012)*89)*(x>.012)
    s=(.50*n+.27*vnoise)*e+.83*sin(u)*exp(-x*33)+.32*sin(u*1.79)*exp(-x*39)
    place(drums,at,np.tanh(s)*smooth(x/.00064),v,p,.23)
    tap(at-.009,v*.32,.52,p-.23)
def hat(at,v,p,d=.07):
    x=grid(.51)
    n=noise(x,6170,17140)
    plate=sin(8203*x*tau+1.25*sin(3704*x*tau))+sin(12657*x*tau+sin(2188*x*tau))
    place(drums,at,(.66*n+.26*plate)*smooth(x/.00062)*exp(-x*4./d),v,p,.26)
def mallet(at,note,v,p,d=.9,hard=.53):
    x=grid(d);f=pitch(note)
    z=tau*f*x
    a=sin(z+.41*hard*sin(3.01*z)*exp(-x*48.))
    a+=.38*sin(z*2.004+.083)*exp(-x*9/d)
    for h,w in [(3.88,.54),(6.18,.21),(9.14,.18),(13.46,.08)]:
        a+=hard*w*sin(z*h)*exp(-x*h*2/d)
    a*=smooth(x/.0019)*exp(-x*5.8/d)*smooth((x[-1]-x)/.04)
    place(tone,at,a,v,p,.43);place(tone,at+.188,a*.193,v,-p*.96,.41)
def bass(at,note,d,v,buzz=0.):
    x=grid(d+.145);f=pitch(note)
    u=tau*f*(x+.0018*(1-exp(-x*135.)))
    env=smooth(x/.016)*exp(-1.1*x)*smooth((x[-1]-x)/.15)
    sig=sin(u)+.38*sin(2*u+.12)+.19*sin(3*u)*exp(-x*1.1)
    subosc=sin(u*1.008)*.24
    sig=np.tanh((.97+buzz)*sig+subosc)
    if buzz:
        harmon=sum(((1./k)*sin(k*u+.2*sin(tau*(2.+.25*k)*x))) for k in range(2,14))
        sig=sig+.38*buzz*harmon*exp(-x*3.7)
    place(sub,at,sig*env,v)
def chord(at,notes,d,v):
    x=grid(d+.47)
    for i,n in enumerate(notes):
        pan=-.62+i*1.24/max(1,len(notes)-1)
        for side in (-1,1):
            f=pitch(n)*(1+.0019*side)
            z=tau*f*x+.223*sin(tau*x*(2.4+side*.19)+i)
            env=smooth(x/(.094+i*.03))*smooth((x[-1]-x)/.59)
            y=(sin(z)+.275*sin(2*z+.6)+.15*sin(3*z)+.071*sin(5*z+.07))*(.853+.146*cos(2*tau*x+i))
            place(tone,at,y*env,v*.35,pan*.66+.33*side,.43)
def drop(at,note,v,p):
    x=grid(.285);f=pitch(note)
    u=phase(f*(.58+.62*smooth(x/.063)+.026*sin(17*x)))
    sig=sin(u+.7*sin(2.01*u)*exp(-x*55))+.26*sin(1.987*u)*exp(-x*26)
    place(air,at,sig*exp(-x*26)*smooth(x/.0013)*smooth((.28-x)/.03),v,p,.48)
    tap(at,v*.144,1.2,p)
def rush(at,d,v,p,reverse=False,bass=1):
    x=grid(d)
    pos=x/d
    s=noise(x,254,2430)*.33+noise(x,61,379)*.416*bass
    s+=noise(x,3030,11045)*(.108*pos+.039)
    f0=rng.uniform(131,233)
    s+=.31*sin(phase(f0*(.47+pos**3*3.41)))*sin(tau*2*x)*bass
    env=smooth(pos/.61)*smooth((1.-pos)/.245)
    snd=s*env
    place(air,at,snd[::-1] if reverse else snd,v,p*(pos*2-1),.15)
def plate(at,note,v,p,reverse=False):
    x=grid(.5);a=np.zeros_like(x);f=pitch(note)
    for j,(mult,w)in enumerate(((1,.59),(2.73,.42),(3.992,.32),(6.93,.175),(9.23,.069))):
        u=tau*x*f*mult+.28*j
        a+=w*sin(u)*exp(-x*(12+j*6.))
    a+=.27*noise(x,1111,11850)*exp(-x*78.)
    a*=smooth(x/.00065)
    place(air,at,a[::-1] if reverse else a,v,p,.31)
# pitched bass and low chords
for at,notes,d,amp in [(0,[50,57,64,65],1.44,.114),(1.94,[46,53,57,60],1.69,.126),(3.94,[53,60,64,69],1.77,.108),(5.9,[48,55,62,64],1.85,.144),(8.9,[38,45,50,57],1.52,.164),(10.92,[46,53,57,62],1.63,.118),(12.91,[48,55,62,67],.82,.12),(13.92,[50,57,62,64],1.40,.123)]:
    chord(at,notes,d,amp)
for at,n,d,v,b in [(0,38,.56,.49,.16),(.755,33,.39,.34,.17),(1.245,38,.28,.44,.32),(1.95,34,.58,.55,.26),(2.745,34,.43,.51,.42),(3.465,41,.24,.38,.32),(4.06,41,.58,.39,0),(4.75,36,.29,.355,.12),(5.17,33,.48,.37,0),(5.95,36,.8,.45,.3),(6.99,36,.445,.51,.36),(7.5,43,.375,.38,.47),(7.96,45,.26,.493,.74),(9,26,.68,.83,1.27),(9.745,38,.24,.563,1.16),(10.132,33,.25,.47,.812),(10.47,36,.21,.565,.91),(11,34,.67,.565,.55),(11.746,41,.37,.42,.39),(12.26,38,.35,.45,.316),(12.976,36,.57,.41,.31),(14,38,.63,.56,.1),(14.75,33,.39,.388,.123),(15.5,45,.17,.323,.25)]:
    bass(at,n,d,v,b)
# microtimed sparse breakbeat
for i,v in [(0,1),(.747,.75),(1.246,.76),(1.87,.49),(2,1.11),(2.747,.92),(3.25,.67),(3.375,.41),(3.75,.865),(4,.86),(4.75,.69),(5.251,.655),(5.874,.6),(6.5,.914),(7.25,.803),(7.751,.73),(8.0,.94),(8.25,.66),(9,1.385),(9.378,.68),(9.75,1.026),(10.13,.687),(10.5,.95),(10.752,.5),(11,1.04),(11.752,.874),(12.255,.81),(12.88,.62),(13.25,.69),(13.624,.621),(14,.92),(14.753,.631),(15.25,.63)]:
    kick(i,v,30 if i<9 or i>10.98 else 26,1. if i==9 else 0)
for j,at in enumerate([.5,1.499,2.499,3.509,4.51,5.5,7.005,8.002,9.,9.51,10.507,11.501,12.502,13.5,14.509,15.505]):
    snap(at,.43 if at in (9.,9.51,10.507) else .314 if at not in (4.51,5.5,14.509) else .203,.115*(-1)**j)
for j in range(64):
    at=j*.25
    if (8.42<=at<9.) or (5.86<=at<=6.25) or 13.57<at<14 or j%4==0:continue
    hat(at+rng.uniform(-.004,.004),.067 if j%2 else .032,.38*(-1.)**(j//2),.22 if j%8==7 else .088)
    if j%4==3 or 9.<=at<11.:
        hat(at+.130,.046,.48*(-1)**j)
# four-note signature: D A F E. Reorchestrated through the different physical states.
for i,(at,n,d,v) in enumerate([
    (0.,74,1.46,.236),(.373,69,1.06,.226),(.75,65,1.18,.254),(1.245,64,.95,.18),(1.501,62,.69,.192),
    (2.,70,.66,.248),(2.378,65,.65,.181),(2.742,62,.53,.22),(3.002,69,.82,.158),(3.5,72,.71,.182),
    (4.,77,1.53,.248),(4.495,72,1.32,.172),(4.874,69,1.36,.195),(5.248,65,1.4,.211),(5.747,64,.97,.186),
    (6.5,60,.82,.23),(6.75,67,.68,.135),(7.,72,.715,.177),(7.25,76,.609,.155),(7.501,79,.43,.185),(7.752,81,.416,.154),(8.,84,.53,.134),
    (9.,62,1.1,.269),(9.375,57,.86,.208),(9.753,53,.7,.235),(10.135,52,.714,.16),(10.496,57,.65,.225),
    (11.,70,.86,.244),(11.374,74,.82,.183),(11.751,77,.95,.226),(12.251,81,1.17,.2),(12.745,77,.944,.18),
    (13.,76,.87,.151),(13.377,72,.61,.188),(13.627,67,.55,.132),(14.,74,1.55,.247),(14.372,69,1.21,.205),
    (14.752,65,1.01,.196),(15.25,64,.742,.148),(15.502,69,.86,.193),(15.748,72,.86,.136)]):
    mallet(at,n,v,.377*sin(i*1.785),d)
# shutter and cuttings
for j in range(4):
    tap(.137+.123*j,.096,1.+.128*j,.5-.25*j)
for p in [(1.43,62,.31,-.34),(1.475,69,.236,-.12),(1.998,53,.38,.1),(2.75,66,.175,.39),(3.51,65,.22,-.62),(6.5,60,.228,.512),(8.59,79,.142,.08),(9.,50,.48,0),(10.32,57,.29,.55),(11.,58,.289,-.24),(14.,74,.297,0),(15.5,69,.221,.13)]:
    plate(*p)
for j in range(38):
    z=j/37
    tx=2.088+1.302*z**1.673
    tap(tx,.119-.059*z,.592+.83*z,-.77+1.52*z)
    if j%3==0:plate(tx,47+j*.54,.081,.74-z*1.55)
for at,n,v,p in [(4.005,67,.208,-.66),(4.132,81,.111,-.35),(4.369,74,.159,.58),(4.876,77,.123,-.73),(5.038,69,.092,.71),(5.389,79,.119,.41),(5.865,65,.183,0),(6.036,53,.233,-.162)]:
    drop(at,n,v,p)
for args in [(.304,.655,.102,-.56),(1.246,.787,.246,-.86),(1.923,.49,.139,.79,True),(3.261,.855,.227,.88),(3.942,.56,.12,.77,True),(5.32,1.02,.234,-.81),(6.44,.793,.146,.9,True),(7.126,1.525,.213,.88),(8.88,.244,.119,-.31),(8.991,.956,.306,.69,True),(10.26,.734,.253,.88),(11.,.592,.182,-.61,True),(11.606,.729,.134,-.88),(12.321,.753,.111,.78),(13.04,.89,.186,-.74),(13.84,.43,.148,.71),(15.072,.854,.16,.78)]:
    rush(*args)
# Short granular glass, spreading out from the initial transient.
for j in range(72):
    x=grid(.063+rng.random()*.22);vt=rng.uniform(.021,.107)
    f=pitch(rng.choice([69,72,74,77,81,84,86,89,93,96]))*rng.uniform(.985,1.018)
    s=sin(phase(f*(1+.216*exp(-x*49.))))+.46*sin(tau*f*2.669*x)+.296*noise(x,3800,12000)
    at=9.002+.56*(j/71)**2.17
    place(air,at,s*smooth(x/.00054)*exp(-x/vt*2.3)*smooth((x[-1]-x)/.008),.054*(1.-.43*j/72),rng.uniform(-.95,.95),.37)
# Rising, bowed partials in the wire shot.
x=grid(1.99)
for j,f in enumerate((146.83,220.,293.66,440.,587.33,880.)):
    y=sin(phase(f*(.998+.003*sin(17.*x+j)+.514*(x/2)**3)))
    place(air,6.5,y*smooth(x/1.56)*smooth((1.99-x)/.21),.098/(1+j*.24),.7*sin(j+5.2*x),.28)
x=grid(1.28)
boom=sin(phase(28.+76*exp(-x*25.)))+.28*noise(x,33,124)
place(air,9.,boom*exp(-x*4.3)*smooth(x/.0028),.54,0.,.08)
# Reverse tails and syncopated echoes feed a short synthetic stereo room.
def circular_ir(x,imp):
    y=fftconvolve(x,imp)
    y[:len(imp)-1]+=y[len(x):]
    return y[:len(x)]
room=np.zeros_like(aux)
for ch in (0,1):
    x=grid(1.52)
    h=noise(x,386,5772)*exp(-6.1*x)*smooth((x-.017)/.046)
    h=h/np.linalg.norm(h)
    for j,z in enumerate((.053,.098,.148,.214)):h[int((z+ch*.013)*S)]+=.398-.06*j
    room[:,ch]=circular_ir(aux[:,ch],h)
    room[:,ch]+=.189*np.roll(aux[:,1-ch],round(S*.311))
# Compress the bass underneath the downbeats, keep the sub centered.
t=np.arange(N)/S
duck=np.zeros_like(t)
for a in (0,.75,1.25,2,2.75,3.75,4,4.75,5.25,6.5,7.25,8,9,9.375,9.75,10.5,11,11.75,12.25,13.25,14,14.75,15.25):
    duck+=np.exp(-np.mod(t-a+.003,16.)*19.)
duck=uniform_filter1d(duck,370,mode='wrap')
bus=drums+(tone+room*.74)*(1.-duck*.21)[:,None]+air+sub*(1.-duck*.875)[:,None]
bus*= (1.-.983*smooth((t-8.358)/.28)*smooth((8.998-t)/.054))[:,None]
bus=band(np.vstack((bus[-2*S:],bus)),24,17600,2)[2*S:]
# A restrained saturation stage and linked look-ahead ceiling with a wrapped window.
bus=1.04*np.tanh(bus*.96)
def master(drive):
    y=bus*drive
    peak=maximum_filter1d(np.abs(y).max(1),round(S*.054),mode='wrap')
    protect=uniform_filter1d(np.minimum(.799/(peak+1e-8),1.),round(S*.027),mode='wrap')
    return y*protect[:,None]
def write(path,data):
    with wave.open(str(path),'wb') as f:
        f.setnchannels(2);f.setsampwidth(2);f.setframerate(S)
        f.writeframes(np.round(np.clip(data,-.9999,.9999)*32767).astype('<i2').tobytes())
if __name__=='__main__':
    parser=argparse.ArgumentParser();parser.add_argument('out',type=Path)
    a=parser.parse_args()
    if a.out.exists():raise SystemExit('Choose a new output file to preserve existing mixes.')
    Path('work').mkdir(exist_ok=True)
    temp=Path('work')/('meter_'+a.out.stem+'.wav')
    drive=1.
    for j in range(4):
        wav=master(drive);write(temp,wav);meter=loudness(temp);print('drive',drive,'meter',meter)
        if abs(meter['i']+14.1)<.25:break
        drive*=10**((-14.1-meter['i'])*1.1/20.)
    a.out.parent.mkdir(exist_ok=True,parents=True);write(a.out,wav)
    print('Peak',abs(wav).max(),'RMS dBFS',20*np.log10(np.mean(wav**2)**.5),'boundary delta',wav[0]-wav[-1])
