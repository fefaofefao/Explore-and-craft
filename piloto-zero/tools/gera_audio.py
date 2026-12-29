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

def sfx_corrida():
    """laços que mudam com a corrida: motor em alta, pneu cantando, multidão e troca de marcha"""
    g=np.random.default_rng(21); t=t_(1.0); f=np.fft.rfftfreq(SR,1/SR)
    x=np.zeros(SR)
    for h,a in [(1,.35),(2,.7),(3,.8),(4,.9),(6,1),(8,.7),(9,.5),(12,.6),(15,.35),(18,.32),(24,.2),(30,.12)]: x+=a*np.sin(2*np.pi*95*h*t+h*1.9)*(1+.18*np.sin(2*np.pi*(11+h)*t+h))
    x=np.tanh(x*.8); r=np.fft.irfft(np.fft.rfft(g.standard_normal(SR))*((f>900)&(f<6000))); wav('motor_alto',x+r/np.std(r)*.12,.7)
    r=np.fft.irfft(np.fft.rfft(g.standard_normal(SR))*np.exp(-((f-1150)/260)**2)); y=sum(a*np.sin(2*np.pi*q*t+5*np.sin(2*np.pi*7*t)) for q,a in((980,1),(1310,.7),(1965,.35))); wav('pneu',y*(.7+.3*np.sin(2*np.pi*23*t))*.5+r/np.std(r)*.6,.5)
    N=SR*4; T=np.arange(N)/SR; F=np.fft.rfftfreq(N,1/SR); x=np.zeros(N)
    for k in range(7): # várias "vozes" de ruído, cada uma subindo e descendo no seu tempo (períodos inteiros: emenda perfeita)
        c=420+260*k; r=np.fft.irfft(np.fft.rfft(g.standard_normal(N))*np.exp(-((F-c)/(110+30*k))**2),N); x+=r/np.std(r)*(1/(1+k*.35))*(.65+.35*np.sin(2*np.pi*(k%4+1)/4*T+k*1.3))
    for k in range(26): # assobios e gritos soltos
        d=g.uniform(.15,.4); n=int(SR*d); a=int(g.integers(0,N-n)); q=g.uniform(700,1700); u=np.arange(n)/SR; x[a:a+n]+=np.sin(2*np.pi*(q*u+q*.35*u*u/d))*np.sin(np.pi*u/d)**2*g.uniform(.2,.6)
    wav('multidao',x,.55)
    n=int(SR*.09); u=np.arange(n)/SR; wav('marcha',(filt(g.standard_normal(n),[300,2600],'band')*1.6+np.sin(2*np.pi*150*u))*np.exp(-u*45),.6)

def sfx_cartas():
    """assinatura curta de cada carta: um gesto que lembra o que ela faz + duas notas na tonalidade da música"""
    g=np.random.default_rng(33)
    def nota(m,d,g_=1.,k=6.,forma=0): t=t_(d); f=440*2**((m-69)/12); y=np.sin(2*np.pi*f*t)+(.35*np.sign(np.sin(2*np.pi*f*t)) if forma else .3*np.sin(4*np.pi*f*t)); return y*np.minimum(1,t/.004)*np.exp(-t*k)*g_
    def soma(*p): # (som, início)
        n=max(int(SR*a)+len(y) for y,a in p); x=np.zeros(n)
        for y,a in p: i=int(SR*a); x[i:i+len(y)]+=y
        e=int(SR*.02); x[-e:]*=np.linspace(1,0,e); return x
    def rd(d,lo,hi,k=6.,a=.01): t=t_(d); return filt(g.standard_normal(len(t)),[lo,hi],'band')*np.minimum(1,t/a)*np.exp(-k*t)
    def varre(a,b,d,k=4.): t=t_(d); return sweep(a,b,d)*np.minimum(1,t/.01)*np.exp(-k*t)
    P={
     'curvas':(rd(.45,900,4000,5,.12),0,varre(500,900,.2),0,varre(900,600,.25),.18,nota(76,.4),.12),
     'motor':(np.tanh(3*varre(70,210,.45,2)),0,nota(69,.4,.7,6,1),.18,nota(76,.4,.7,6,1),.28),
     'acel':(varre(180,1300,.32,2),0,rd(.35,1500,7000,7),.05,nota(81,.35),.24),
     'vacuo':(rd(.6,250,1600,3,.25)*1.6,0,nota(64,.5,.8),.1,nota(71,.5,.8),.22),
     'embalo':(nota(69,.2,1,9),0,nota(72,.2,1,9),.09,nota(76,.2,1,9),.18,nota(81,.4),.27),
     'borracha':(varre(160,90,.18,9)*1.5,0,varre(200,110,.18,9)*1.4,.13,nota(57,.45,.9),.24,nota(64,.4,.7),.24),
     'regen':(varre(300,1200,.5,1)*(.5+.5*np.sign(np.sin(2*np.pi*14*t_(.5))))*.7,0,nota(79,.4),.38),
     'azarao':(nota(57,.25,1,7),0,nota(60,.25,1,7),.12,nota(69,.5,1.2,5,1),.26),
     'fuga':(rd(.4,2000,8000,6,.1),0,nota(76,.25),.04,nota(83,.5),.16),
     'anfibio':(varre(400,1100,.10,12),0,varre(500,1400,.10,12),.11,varre(350,900,.12,10),.22,nota(74,.4,.8),.26),
     'nitro':(rd(.6,300,5000,4,.06)*1.8,0,varre(100,420,.5,2),0,nota(81,.35,.8,6,1),.22),
     'foguete':(rd(.5,700,6000,5,.02)*1.4,0,varre(900,2400,.4,4)*.6,0,nota(69,.35,.9,7,1),.2),
     'emp':(np.sin(2*np.pi*300*t_(.45)+8*np.sin(2*np.pi*55*t_(.45)))*np.exp(-6*t_(.45)),0,nota(63,.4,.8,6,1),.14),
     'oleo':(varre(420,120,.16,8),0,varre(300,80,.22,7),.14,nota(58,.4,.9),.24),
     'escudo':(nota(76,.6,1,4),0,nota(83,.6,.8,4),.02,nota(88,.6,.6,4),.04,rd(.1,3000,9000,30,.001),0),
     'ima':(np.sin(2*np.pi*(120+500*t_(.5)**2)*t_(.5))*(1+.8*np.sin(2*np.pi*30*t_(.5)))*np.exp(-2.5*t_(.5))*.7,0,nota(66,.4,.9),.26),
     'mergulho':(varre(1200,240,.34,3),0,rd(.3,500,3000,7,.03)*1.3,.16,nota(71,.4),.28),
     'final':(nota(69,.18,1,9,1),0,nota(69,.18,1,9,1),.11,nota(76,.55,1.2,4,1),.22,rd(.5,2500,9000,5,.05)*.5,.22),
     'ladrao':(varre(900,1700,.12,9),0,varre(1700,300,.34,3)*.9,.10,nota(58,.35,.9,7,1),.32),
     'remendo':(rd(.12,1500,6000,20,.002)*1.4,0,rd(.12,1500,6000,20,.002)*1.4,.13,nota(74,.25,1,8),.25,nota(81,.45),.34)}
    s1=np.concatenate([nota(m,.17,1.,5) for m in (76,71,76,71)]); wav('safety',s1+rd(.68,200,900,2)*.15,.6)
    for n,p in P.items(): wav('carta_'+n,soma(*[(p[i]/np.abs(p[i]).max()*(.9 if i==0 else .6),p[i+1]) for i in range(0,len(p),2)]),.62)

def sfx_ambiente():
    """um laço de 8 s por tipo de pista, para o cenário ter voz própria"""
    g=np.random.default_rng(51); N=SR*8; f=np.fft.rfftfreq(N,1/SR); u=np.arange(N)/SR
    def cama(lo,hi,q=1.): r=np.fft.rfft(g.standard_normal(N)); r*=1/(1+(lo/np.maximum(f,1))**4)/(1+(f/hi)**(2*q)); x=np.fft.irfft(r); return x/np.abs(x).max()   # ruído periódico: laço sem corte
    def onda(k,p=0): return .5+.5*np.sin(2*np.pi*k*u/8+p)                       # k ciclos inteiros por laço
    def poe(x,y,t,v): i=(int(t*SR)+np.arange(len(y)))%N; np.add.at(x,i,y*v)
    def pio(f0,f1,d,k=5,vib=0): t=t_(d); fr=f0*(f1/f0)**(t/d)*(1+vib*np.sin(2*np.pi*28*t)); return np.sin(2*np.pi*np.cumsum(fr)/SR)*np.minimum(1,t/.012)*np.exp(-t*k)*np.minimum(1,(d-t)/.01)
    P={}
    x=cama(180,1100)*(.15+.85*onda(2)**2)+cama(900,5000)*.35*onda(2,-.7)**3                    # mar e gaivotas
    for t in(1.3,1.65,5.9): poe(x,pio(1500,950,.32,3,.03),t,.16)
    P['costa']=x
    x=cama(120,520)*(.35+.65*onda(1))*.8
    for i in range(9): f0=g.uniform(2600,4200); t=g.uniform(0,8); [poe(x,pio(f0,f0*g.uniform(.8,1.25),.09,9),t+j*.13,.13) for j in range(g.integers(2,5))]
    P['serra']=x
    x=cama(90,380)*(.25+.75*onda(2,1)**2)+np.sin(2*np.pi*np.cumsum(np.round(410+60*np.sin(2*np.pi*u/8))+0)/SR)*0+cama(520,640,3)*.5*onda(1)**3; P['canion']=x      # vento assobiando
    x=cama(50,240)*.9
    for i in range(3): t=np.arange(int(SR*1.6))/SR; poe(x,filt(g.standard_normal(len(t)),[200,1400],'band')*np.sin(np.pi*t/1.6)**2,g.uniform(0,8),.5)
    for t in(2.1,2.42): t2=t_(.2); poe(x,(np.sign(np.sin(2*np.pi*440*t2))+np.sign(np.sin(2*np.pi*554*t2)))*np.sin(np.pi*t2/.2),t,.03)
    P['neon']=x
    P['neve']=cama(300,900,2)*(.2+.8*onda(1)**2)+cama(1500,4000)*.25*onda(3,2)
    x=cama(3800,6500,3)*.16*(.6+.4*np.sign(np.sin(2*np.pi*11*u)))+cama(150,700)*.3
    for i in range(12): f0=g.uniform(1100,3200); t=g.uniform(0,8); [poe(x,pio(f0,f0*g.uniform(.7,1.6),.14,7,.02),t+j*.2,.20) for j in range(g.integers(1,5))]
    for t in(3.2,3.42,3.6): poe(x,pio(520,380,.18,6,.08),t,.25)
    P['selva']=x
    x=cama(200,900)*(.2+.6*onda(1)**2)*.7+cama(4200,7000,3)*.10*(.5+.5*np.sign(np.sin(2*np.pi*7*u)))                                   # campo: brisa, grilos e passarinho
    for i in range(6): f0=g.uniform(1800,2900); t=g.uniform(0,8); [poe(x,pio(f0,f0*1.2,.12,7,.02),t+j*.17,.15) for j in range(g.integers(2,4))]
    P['campo']=x
    x=cama(140,800)*(.2+.7*onda(2)**2)                                                       # porto: marola, apito de navio e metal
    t=t_(1.8); poe(x,(np.sin(2*np.pi*98*t)+.6*np.sin(2*np.pi*147*t)+.3*np.sin(2*np.pi*196*t))*np.sin(np.pi*t/1.8)**.6,2.4,.16)
    for q in(.7,5.3,5.8): t=t_(.5); poe(x,(np.sin(2*np.pi*620*t)+.7*np.sin(2*np.pi*1490*t))*np.exp(-t*11),q,.10)
    P['porto']=x
    x=cama(250,1200)*(.15+.55*onda(1)**2)*.7                                                 # cerejeiras: vento leve e sino de vento
    for i in range(9): t=t_(1.4); f0=[1047,1175,1397,1568,1760][g.integers(0,5)]; poe(x,(np.sin(2*np.pi*f0*t)+.4*np.sin(2*np.pi*f0*2.76*t)*np.exp(-t*6))*np.exp(-t*3.4)*np.minimum(1,(1.4-t)/.05),g.uniform(0,8),.09)
    P['cereja']=x
    x=cama(28,120)*(.5+.5*onda(2)**2)*1.1+cama(60,300)*.4*onda(1,2)                          # vulcão: ronco e estalos
    for i in range(26): t=t_(.07); poe(x,filt(g.standard_normal(len(t)),[700,4200],'band')*np.exp(-t*60),g.uniform(0,7.9),.35)
    P['vulcao']=x
    x=cama(300,1500)*(.3+.3*onda(3))*.55                                                     # parque: gente ao longe e realejo
    for j,m in enumerate([67,72,76,72,65,72,77,72,67,71,74,71,64,67,72,67]): t=t_(.42); f0=440*2**((m-69)/12); poe(x,(np.sin(2*np.pi*f0*t)+.35*np.sin(2*np.pi*2*f0*t)+.2*np.sin(2*np.pi*3*f0*t))*np.minimum(1,t/.02)*np.minimum(1,(.42-t)/.08),j*.5,.055)
    P['parque']=x
    x=cama(45,160)*(.4+.3*onda(1))*.7+cama(1900,2300,4)*.05*onda(2)**4                       # lua: zumbido da base e bipes de rádio
    for q in(1.2,1.42,5.6): t=t_(.11); poe(x,np.sin(2*np.pi*1420*t)*np.sin(np.pi*t/.11),q,.10)
    P['lua']=x
    for n,x in P.items():
        x=x/np.abs(x).max()*.6; tmp=f'{OUT}/amb_{n}.tmp.wav'; wavfile.write(tmp,SR,(x*32767).astype(np.int16)); subprocess.run(['ffmpeg','-y','-loglevel','error','-i',tmp,'-c:a','libvorbis','-q:a','2',f'{OUT}/amb_{n}.ogg'],check=True); os.remove(tmp)

def sfx_vinhetas():
    """duelo (tensão, tambores e metais), pódio (fanfarra) e jornal (prensa)"""
    def nota(n,d,k=3.,br=.6): f=440*2**((n-69)/12); t=t_(d); y=sum(saw(f*q,t) for q in(.997,1.,1.004))/3; return filt(y,900+5200*br*1.0)*np.minimum(1,t/.018)*np.exp(-t*k)
    def tambor(f=70,d=.5): t=t_(d); return np.sin(2*np.pi*np.cumsum(f*(1+1.6*np.exp(-t*34)))/SR)*np.exp(-t*7)+.18*filt(rng.standard_normal(len(t)),1800)*np.exp(-t*24)
    def monta(d,ev): 
        o=np.zeros(int(SR*d))
        for t,y,g in ev: a=int(SR*t); y=y[:len(o)-a]; o[a:a+len(y)]+=y*g
        return np.tanh(o*1.1)
    def ac(ns,d,k=3.,br=.6): return sum(nota(n,d,k,br) for n in ns)/len(ns)**.6
    ev=[(t,tambor(),1.) for t in(0,.18,.36,.9)]+[(0,ac((38,45,50),.5,5,.3),.8),(.36,ac((38,45,50,53),.5,5,.3),.8),(.9,ac((34,46,53,58,62),1.3,1.7,.7),1.)]+[(.54+i*.06,tambor(120,.2),.35+.08*i) for i in range(6)]
    wav('duelo',monta(2.2,ev),.72)
    ev=[(0,ac((60,64,67),.22,7),.8),(.15,ac((60,64,67),.22,7),.8),(.30,ac((60,64,67),.22,7),.8),(.45,ac((67,72,76),.5,3),.9),(.80,ac((65,69,74),.3,5),.85),(1.0,ac((67,72,76,79,84),1.6,1.5,.9),1.)]+[(t,tambor(90,.4),.7) for t in(0,.45,1.0)]
    wav('podio',monta(2.6,ev),.6)
    x=np.concatenate([(filt(rng.standard_normal(int(SR*.09)),[300,2600],'band')*np.exp(-t_(.09)*30)+.5*np.sin(2*np.pi*95*t_(.09))*np.exp(-t_(.09)*25)) for _ in range(6)]); d=.5; f=filt(rng.standard_normal(int(SR*d)),[1500,7000],'band')*np.sin(np.pi*t_(d)/d)**2*.35
    wav('jornal',np.concatenate([x,f]),.5)

def musica(nome, bpm, prog, arp, forte, voltas=2, solo=None):
    b=60/bpm; comp=len(prog)*4*b*voltas; N=int(SR*comp); L=np.zeros(N+SR*2); R=np.zeros(N+SR*2); Dr=np.zeros(N+SR*2); Bx=np.zeros(N+SR*2)
    def poe(buf,y,t0,g=1): a=int(SR*t0); buf[a:a+len(y)]+=y*g
    kick=np.sin(2*np.pi*np.cumsum(45+140*np.exp(-t_(.3)*32))/SR)*np.exp(-t_(.3)*11)
    sn=(filt(ruido(.2),1200,'high')*.6+np.sin(2*np.pi*190*t_(.2)))*np.exp(-t_(.2)*20); hh=filt(ruido(.05),7000,'high')*np.exp(-t_(.05)*70)
    side=np.ones(N+SR*2); L2,R2,Dr2=np.zeros(N+SR*2),np.zeros(N+SR*2),np.zeros(N+SR*2)   # camada de tensão
    AL,AR,AD=(L2,R2,Dr2) if solo else (L,R,Dr)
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
            y=filt(y,3800); poe(AL if i%2 else AR,y,t0+i*passo,.16); poe(AR if i%2 else AL,y,t0+i*passo+b*.75,.06)
        for i in range(4):                     # bateria
            if forte or i%2==0:
                poe(Dr,kick,t0+i*b,.75); a=int(SR*(t0+i*b)); m=int(SR*b*.6); side[a:a+m]=np.minimum(side[a:a+m],np.linspace(.35,1,m))
            if i%2==1: poe(AD,sn,t0+i*b,.30 if forte else .18)
            for h in range(4 if forte else 2): poe(AD if h%2 else Dr,hh,t0+i*b+h*b/(4 if forte else 2),.14 if h%2 else .08)
        if solo and c==len(prog)-1:            # virada
            for i in range(6): t=t_(.22); poe(Dr2,np.sin(2*np.pi*np.cumsum((210-i*22)*np.exp(-t*4))/SR)*np.exp(-t*13),t0+(10+i)*passo,.42)
    if solo:                                   # melodia por cima da camada de tensão
        comp16=16*passo
        for v in range(voltas):
            for c,m in enumerate(solo):
                for pos,nota,dur in m:
                    t=t_(dur*passo); fq=440*2**((nota-69)/12); vib=np.cumsum(fq*(1+.006*np.sin(2*np.pi*5.5*t)*np.minimum(1,t/.25)))/SR
                    y=filt(2*(vib%1)-1+.6*np.sign(np.sin(2*np.pi*vib*1.004)),2600)*np.minimum(1,t/.01)*np.minimum(1,(t[-1]-t)/.03)*np.exp(-t*.9)
                    t0=(v*len(solo)+c)*comp16+pos*passo; poe(L2,y,t0,.085); poe(R2,y,t0,.085); poe(L2,y,t0+b*.75,.028); poe(R2,y,t0+b*1.5,.022)
        for q in (L2,R2): q*=.6+.4*side
        cam=[(L*side+Bx*side+Dr,R*side+Bx*side+Dr,'_base'),(L2+Dr2,R2+Dr2,'_forca')]; pico=0; ok=[]
        for l,r,suf in cam:
            l[:SR*2]+=l[N:N+SR*2]; r[:SR*2]+=r[N:N+SR*2]; x=np.tanh(np.stack([l[:N],r[:N]],1)); ok.append((x,suf))
        pico=np.abs(ok[0][0]+ok[1][0]).max()
        for x,suf in ok:
            tmp=f'{OUT}/{nome}.tmp.wav'; wavfile.write(tmp,SR,(x/pico*.9*32767).astype(np.int16)); subprocess.run(['ffmpeg','-y','-loglevel','error','-i',tmp,'-c:a','libvorbis','-q:a','3',f'{OUT}/{nome}{suf}.ogg'],check=True); os.remove(tmp)
        return
    L=L*side+Bx*side+Dr; R=R*side+Bx*side+Dr
    L[:SR*2]+=L[N:N+SR*2]; R[:SR*2]+=R[N:N+SR*2]      # cauda volta ao começo: laço sem corte
    x=np.tanh(np.stack([L[:N],R[:N]],1)*1.1); x=x/np.abs(x).max()*.85
    tmp=f'{OUT}/{nome}.tmp.wav'; wavfile.write(tmp,SR,(x*32767).astype(np.int16))
    subprocess.run(['ffmpeg','-y','-loglevel','error','-i',tmp,'-c:a','libvorbis','-q:a','3',f'{OUT}/{nome}.ogg'],check=True); os.remove(tmp)
if sys.argv[1:]==['cartas']: sfx_cartas(); sys.exit()
if sys.argv[1:]==['vinhetas']: sfx_vinhetas(); sys.exit()
if sys.argv[1:]==['ambiente']: sfx_ambiente(); sys.exit()
sfx(); sfx_corrida(); sfx_cartas(); sfx_ambiente()
Am=(45,[57,60,64,67]);F=(41,[57,60,65,69]);Cc=(48,[55,60,64,67]);G=(43,[55,59,62,67]);Dm=(38,[57,62,65,69]);Em=(40,[55,59,64,67])
musica('menu',96,[F,G,Am,Em,F,G,Cc,Cc],[0,None,2,1,3,None,2,4,None,3,2,None,5,3,2,1],False)
SOLO=[[(0,76,3),(3,74,3),(6,72,2),(8,69,6)],[(0,69,2),(2,72,2),(4,74,4),(8,76,8)],[(0,77,3),(3,76,3),(6,74,2),(8,72,6)],[(0,74,3),(3,71,3),(6,67,2),(8,74,8)],
      [(0,76,3),(3,79,3),(6,81,8)],[(0,79,3),(3,76,3),(6,72,2),(8,76,8)],[(0,77,2),(2,76,2),(4,74,4),(8,69,2),(10,72,2),(12,74,4)],[(0,76,4),(4,71,4),(8,68,8)]]
musica('corrida',146,[Am,Am,F,G,Am,Cc,Dm,Em],[0,2,3,4,2,3,5,3,0,2,3,4,6,5,3,2],True,2,SOLO)
print(sorted(os.listdir(OUT)))
