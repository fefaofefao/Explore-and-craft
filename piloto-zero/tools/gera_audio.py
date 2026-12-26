"""Sintetiza todos os sons e músicas do jogo (assets/audio). Nada de terceiros."""
import os, sys, subprocess
import numpy as np
from scipy.signal import butter, sosfilt
from scipy.io import wavfile
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'audio'); os.makedirs(OUT, exist_ok=True)
SR = 44100; rng = np.random.default_rng(7)
t_ = lambda d: np.arange(int(SR*d))/SR
def filt(x, f, tipo='low', o=2): return sosfilt(butter(o, f, tipo, fs=SR, output='sos'), x)
def env(n, a=.005, d=None, k=5.0):
    t = np.arange(n)/SR; e = np.minimum(1, t/a)*np.exp(-k*t/(d or n/SR)); e[-200:] *= np.linspace(1,0,200); return e
def wav(n, x, g=.8):
    x = x/ (np.abs(x).max()+1e-9)*g; wavfile.write(f'{OUT}/{n}.wav', SR, (x*32767).astype(np.int16))
def saw(f, t, ph=0): return 2*((f*t+ph)%1)-1
def sweep(f0, f1, d): 
    t=t_(d); f=f0*(f1/f0)**(t/d); return np.sin(2*np.pi*np.cumsum(f)/SR)
def ruido(d): return rng.standard_normal(int(SR*d))

def sfx():
    # motor: laço de 1 s com harmônicos inteiros (emenda perfeita)
    t=t_(1.0); x=np.zeros(SR)
    for h,a in [(1,.8),(2,1),(3,.75),(4,.6),(5,.35),(6,.5),(8,.28),(10,.2),(12,.16),(16,.1)]:
        x+=a*np.sin(2*np.pi*95*h*t+h*h*.7)*(1+.25*np.sin(2*np.pi*(8+h)*t))
    x=np.tanh(x*.9)
    r=np.fft.rfft(rng.standard_normal(SR)); f=np.fft.rfftfreq(SR,1/SR); r*=((f>300)&(f<2600)); x+=np.fft.irfft(r)*.10/np.std(np.fft.irfft(r))*.5
    wav('motor',x,.7)
    N=SR*2; r=np.fft.rfft(rng.standard_normal(N)); f=np.fft.rfftfreq(N,1/SR); r*=1/(1+(f/3200)**2)*(f>250); wav('chuva',np.fft.irfft(r),.6)
    n=int(SR*.07); wav('clique', (np.sin(2*np.pi*1400*t_(.07)[:n])+.4*np.sin(2*np.pi*2600*t_(.07)[:n]))*env(n,.001,k=7),.5)
    x=sweep(320,1200,.28)*env(int(SR*.28),.01,k=3)+filt(ruido(.28),3000,'high')*.25*env(int(SR*.28),.05,k=4); wav('carta',x,.6)
    d=.55; x=filt(ruido(d),[500,3500],'band')*np.sin(np.pi*np.linspace(0,1,int(SR*d)))**2; wav('vento',x,.55)
    d=1.1; x=filt(ruido(d),900)*env(int(SR*d),.002,k=5)*2+sweep(120,32,d)*env(int(SR*d),.002,k=4)*1.4; wav('explosao',np.tanh(x*1.6),.85)
    d=.8; m=np.sin(2*np.pi*37*t_(d)); x=np.sin(2*np.pi*(700-600*t_(d)/d)*t_(d)+6*m)*env(int(SR*d),.005,k=4); wav('emp',x,.6)
    d=1.5; x=filt(ruido(d),[300,4500],'band')*np.minimum(1,t_(d)/.12)*np.exp(-1.8*t_(d))+.5*sweep(90,340,d)*np.exp(-2*t_(d)); wav('nitro',x,.75)
    d=.6; x=sum(np.sin(2*np.pi*f*t_(d)) for f in (660,990,1320))*env(int(SR*d),.03,k=4); wav('escudo',x,.5)
    d=.5; x=filt(sweep(500,110,d)+.3*ruido(d),1500)*env(int(SR*d),.01,k=4); wav('oleo',x,.6)
    d=.7; x=np.sign(np.sin(2*np.pi*(90+240*t_(d))*t_(d)))*.5+sweep(180,900,d); wav('ima',filt(x,2500)*env(int(SR*d),.05,k=3),.5)
    d=.42; x=np.concatenate([np.sin(2*np.pi*1320*t_(.08))*env(int(SR*.08),.002,k=2),np.sin(2*np.pi*1980*t_(d-.08))*env(int(SR*(d-.08)),.002,k=5)]); wav('moeda',x,.45)
    d=.22; wav('bip',np.sin(2*np.pi*620*t_(d))*env(int(SR*d),.003,k=2.5),.6)
    d=.7; wav('largada',(np.sin(2*np.pi*1240*t_(d))+.4*np.sin(2*np.pi*2480*t_(d)))*env(int(SR*d),.003,k=3),.6)
    def notas(ns,dn,dt,forma='sq'):
        o=np.zeros(int(SR*(dn*len(ns)+dt)))
        for i,nn in enumerate(ns):
            for q in (nn if isinstance(nn,tuple) else (nn,)):
                f=440*2**((q-69)/12); t=t_(dt); y=(np.sin(2*np.pi*f*t)+.5*np.sin(4*np.pi*f*t)+.3*saw(f*1.004,t))*env(len(t),.005,k=4)
                a=int(SR*dn*i); o[a:a+len(y)]+=y
        return filt(o,5000)
    wav('vitoria',notas([67,72,76,79,(72,76,79,84)],.12,1.4),.7); wav('derrota',notas([67,64,60,(55,59,62)],.17,.9),.5)
    wav('fusao',notas([72,76,79,83,88,(84,88,91)],.06,1.0)+0,.65); wav('subiu',notas([60,67,72,76,(79,84),(72,79,84,88)],.13,1.5),.7)
    wav('peca',notas([(72,79),(76,84)],.09,.6),.55); wav('perfeito',notas([84,91],.07,.5),.55); wav('erro',notas([(50,51),(46,47)],.12,.25),.5)
    d=.32; x=filt(ruido(d),[900,2600],'band')*env(int(SR*d),.002,k=3)*.6; b=np.sin(2*np.pi*900*t_(.06)); x[:len(b)]+=b; x[int(SR*.09):int(SR*.09)+len(b)]+=np.sin(2*np.pi*1200*t_(.06)); wav('radio',x,.5)
    d=1.5; t=t_(d); x=saw(1,np.cumsum(500+350*np.sin(2*np.pi*7*t)-150*t)/SR)+.7*ruido(d)*(np.sin(2*np.pi*22*t)>0); wav('rebobina',filt(x,[400,3800],'band')*np.sin(np.pi*t/d)**.5,.55)
    d=.65; t=t_(d); x=np.sign(np.sin(2*np.pi*(150+60*np.sin(2*np.pi*9*t))*t))*.6+filt(ruido(d),2000,'high')*.5; wav('pistola',filt(x,3800)*np.minimum(1,t/.02)*np.minimum(1,(d-t)/.05),.5)
    d=2.6; x=filt(ruido(d),[500,2400],'band')*np.sin(np.pi*t_(d)/d)**.7*(1+.3*np.sin(2*np.pi*5*t_(d))); wav('torcida',x,.5)
    d=.4; x=filt(ruido(d),[1500,6000],'band')*env(int(SR*d),.001,k=6); wav('batida',x+filt(ruido(d),300)*env(int(SR*d),.001,k=8)*3,.5)

def musica(nome, bpm, prog, arp, forte, voltas=2):
    b=60/bpm; comp=len(prog)*4*b*voltas; N=int(SR*comp); L=np.zeros(N+SR*2); R=np.zeros(N+SR*2); Dr=np.zeros(N+SR*2); Bx=np.zeros(N+SR*2)
    def poe(buf,y,t0,g=1): a=int(SR*t0); buf[a:a+len(y)]+=y*g
    kick=np.sin(2*np.pi*np.cumsum(45+140*np.exp(-t_(.3)*32))/SR)*np.exp(-t_(.3)*11)
    sn=(filt(ruido(.2),1200,'high')*.6+np.sin(2*np.pi*190*t_(.2)))*np.exp(-t_(.2)*20); hh=filt(ruido(.05),7000,'high')*np.exp(-t_(.05)*70)
    side=np.ones(N+SR*2)
    passo=b/4
    for v in range(voltas):
      for c,(raiz,notas) in enumerate(prog):
        t0=(v*len(prog)+c)*4*b
        f=440*2**((raiz-69)/12)
        for i in range(8 if forte else 4):     # baixo
            dn=4*b/(8 if forte else 4); t=t_(dn*.92); y=filt(saw(f,t)+saw(f*1.006,t)+np.sin(2*np.pi*f*t),700 if forte else 450)*np.minimum(1,t/.004)*np.exp(-t*3); poe(Bx,y,t0+i*dn,.34)
        t=t_(4*b); e=np.minimum(1,t/.3)*np.minimum(1,(4*b-t)/.3)
        for k,q in enumerate(notas):           # colchão
            fq=440*2**((q-69)/12); y=filt(saw(fq,t)+saw(fq*1.007,t,.3)+saw(fq*.994,t,.6),1300+500*(v%2))*e*.055; poe(L,y,t0,1.2 if k%2 else .7); poe(R,y,t0,.7 if k%2 else 1.2)
        for i in range(16):                    # arpejo
            p=arp[i%len(arp)]
            if p is None or (v==0 and not forte and i%4): continue
            q=notas[p%len(notas)]+12*(1+p//len(notas)); fq=440*2**((q-69)/12); t=t_(passo*2.2)
            y=(np.sign(np.sin(2*np.pi*fq*t))*.35+np.sin(2*np.pi*fq*t))*np.exp(-t*13)*np.minimum(1,t/.003)
            y=filt(y,3800); poe(L if i%2 else R,y,t0+i*passo,.16); poe(R if i%2 else L,y,t0+i*passo+b*.75,.06)
        for i in range(4):                     # bateria
            if forte or i%2==0:
                poe(Dr,kick,t0+i*b,.75); a=int(SR*(t0+i*b)); m=int(SR*b*.6); side[a:a+m]=np.minimum(side[a:a+m],np.linspace(.35,1,m))
            if i%2==1: poe(Dr,sn,t0+i*b,.30 if forte else .18)
            for h in range(4 if forte else 2): poe(Dr,hh,t0+i*b+h*b/(4 if forte else 2),.14 if h%2 else .08)
    L=L*side+Bx*side+Dr; R=R*side+Bx*side+Dr
    L[:SR*2]+=L[N:N+SR*2]; R[:SR*2]+=R[N:N+SR*2]      # cauda volta ao começo: laço sem corte
    x=np.tanh(np.stack([L[:N],R[:N]],1)*1.1); x=x/np.abs(x).max()*.85
    tmp=f'{OUT}/{nome}.tmp.wav'; wavfile.write(tmp,SR,(x*32767).astype(np.int16))
    subprocess.run(['ffmpeg','-y','-loglevel','error','-i',tmp,'-c:a','libvorbis','-q:a','3',f'{OUT}/{nome}.ogg'],check=True); os.remove(tmp)
sfx()
Am=(45,[57,60,64,67]);F=(41,[57,60,65,69]);Cc=(48,[55,60,64,67]);G=(43,[55,59,62,67]);Dm=(38,[57,62,65,69]);Em=(40,[55,59,64,67])
musica('menu',96,[F,G,Am,Em,F,G,Cc,Cc],[0,None,2,1,3,None,2,4,None,3,2,None,5,3,2,1],False)
musica('corrida',146,[Am,Am,F,G,Am,Cc,Dm,Em],[0,2,3,4,2,3,5,3,0,2,3,4,6,5,3,2],True)
print(sorted(os.listdir(OUT)))
