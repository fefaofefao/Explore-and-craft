"""Modela o monoposto em alta e exporta assets/carro/carro.glb. Coordenadas do jogo: x direita, y cima, frente em -z.
Cor do vértice: R = parte/16, G = sombra de contato gravada. Precisa de: pip install bpy numpy scipy
uso: python tools/carroceiro.py [saida.glb]"""
import sys, os, math
import numpy as np, bpy, bmesh
from scipy.interpolate import PchipInterpolator
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
AQ=os.path.dirname(os.path.abspath(__file__))
ESC,PINT,ASAT,ASAD,MOTOR,LADO,CASCO,VIS,METAL,LUZ,DET,LUVA=range(12)
V=lambda *a:np.array(a,float)
class Peca:
    def __init__(s): s.v=[]; s.f=[]; s.p=[]; s.n=0
    def bota(s,v,f,p):
        v=np.asarray(v,float); s.v.append(v); s.f+= [tuple(int(i)+s.n for i in q) for q in f]; s.p+= list(p) if np.ndim(p) else [p]*len(f); s.n+=len(v)
    # ---- casco por seções: chaves [z, cx, meia largura, y baixo, y alto, expoente de cima, expoente de baixo]
    def loft(s,ch,p,aneis=40,seg=32,mexe=None,tampa=(1,1),parte=None,boca=None):
        ch=np.array(ch,float); z=ch[:,0]; I=[PchipInterpolator(z,ch[:,k]) for k in range(1,7)]
        t=np.linspace(0,1,aneis); zs=np.interp(t,np.linspace(0,1,len(z)*8-7),np.concatenate([np.linspace(a,b,8,endpoint=False) for a,b in zip(z[:-1],z[1:])]+[[z[-1]]]))
        vs=[]
        def anel(zz,k=1.,rec=0.):
            cx,w,y0,y1,nt,nb=[float(i(zz)) for i in I]; a=np.linspace(0,2*np.pi,241); c,q=np.sin(a),np.cos(a); n=np.where(q>0,nt,nb)
            x=w*np.sign(c)*np.abs(c)**(2/n); y=(y1-y0)/2*np.sign(q)*np.abs(q)**(2/n); d=np.r_[0,np.cumsum(np.hypot(np.diff(x),np.diff(y)))]; u=np.linspace(0,d[-1],seg+1)[:-1]
            return np.stack([cx+np.interp(u,d,x)*k,(y0+y1)/2+np.interp(u,d,y)*k,np.full(seg,zz+rec)],1)
        if boca: # entrada de ar: a pele dobra para dentro e escurece
            for k,r in boca[::-1]: vs.append(anel(zs[0],k,r))
        ini=len(vs)
        for zz in zs: vs.append(anel(zz))
        v=np.concatenate(vs); n=len(vs)
        if mexe is not None: v=mexe(v)
        f=[];pp=[]
        for i in range(n-1):
            for j in range(seg):
                a=i*seg+j;b=i*seg+(j+1)%seg; f.append((a,b,b+seg,a+seg)); pp.append(ESC if i<ini-1 else p)
        if tampa[0]: f.append(tuple(range(seg))[::-1]); pp.append(ESC if boca else p)
        if tampa[1]: f.append(tuple(range((n-1)*seg,n*seg))); pp.append(p)
        if parte is not None:
            c=np.array([v[list(q)].mean(0) for q in f]); pp=parte(c,np.array(pp))
        s.bota(v,f,pp)
    def bm(s,b,p,M=None):
        if M is not None: b.transform(M)
        bmesh.ops.recalc_face_normals(b,faces=b.faces); b.verts.index_update(); s.bota([tuple(x.co) for x in b.verts],[tuple(x.index for x in f.verts) for f in b.faces],p); b.free()
    def caixa(s,c,t,p,rot=(0,0,0),r=.01,seg=2):
        b=bmesh.new(); bmesh.ops.create_cube(b,size=1); bmesh.ops.scale(b,vec=t,verts=b.verts); r=min(r,min(t)*.48)
        if r>0: bmesh.ops.bevel(b,geom=b.edges[:],offset=r,segments=seg,profile=.5,affect='EDGES')
        from mathutils import Euler; s.bm(b,p,Matrix.Translation(c)@Euler(rot).to_matrix().to_4x4())
    def placa(s,pts,esp,p,plano='x',em=0.,r=.006,curva=None):
        """contorno 2D extrudado; plano x: pts=(z,y); plano y: pts=(x,z)"""
        b=bmesh.new(); mk=(lambda a:(em,a[1],a[0])) if plano=='x' else (lambda a:(a[0],em,a[1])); vs=[b.verts.new(mk(a)) for a in pts]; f=b.faces.new(vs)
        q=bmesh.ops.extrude_face_region(b,geom=[f]); d=(esp,0,0) if plano=='x' else (0,esp,0); bmesh.ops.translate(b,vec=d,verts=[x for x in q['geom'] if isinstance(x,bmesh.types.BMVert)])
        if r: bmesh.ops.bevel(b,geom=b.edges[:],offset=min(r,abs(esp)*.45),segments=1,affect='EDGES')
        if curva:
            for x in b.verts: x.co=curva(x.co)
        s.bm(b,p)
    def tubo(s,P,r,p,seg=8,chato=1.,suave=0):
        P=np.array(P,float)
        if suave: u=np.arange(len(P)); w=np.linspace(0,len(P)-1,suave); P=np.stack([PchipInterpolator(u,P[:,k])(w) for k in range(3)],1)
        r=np.interp(np.linspace(0,1,len(P)),np.linspace(0,1,np.size(r)),np.atleast_1d(r)); T=np.gradient(P,axis=0); T/=np.linalg.norm(T,axis=1)[:,None]; vs=[]
        for a,t,q in zip(P,T,r):
            up=V(0,1,0) if abs(t[1])<.92 else V(0,0,1); e=np.cross(t,up); e/=np.linalg.norm(e); g=np.cross(e,t)
            for k in range(seg): an=2*np.pi*k/seg; vs.append(a+(e*math.cos(an)+g*math.sin(an)*chato)*q)
        n=len(P); f=[(i*seg+j,i*seg+(j+1)%seg,(i+1)*seg+(j+1)%seg,(i+1)*seg+j) for i in range(n-1) for j in range(seg)]+[tuple(range(seg))[::-1],tuple(range((n-1)*seg,n*seg))]; s.bota(vs,f,p)
    def elip(s,c,r,p,n=24,m=16,parte=None,mexe=None):
        vs=[];f=[]
        for i in range(m+1):
            a=np.pi*i/m
            for j in range(n): b=2*np.pi*j/n; vs.append(V(c[0]+r[0]*math.sin(a)*math.sin(b),c[1]+r[1]*math.cos(a),c[2]-r[2]*math.sin(a)*math.cos(b)))
        for i in range(m):
            for j in range(n): f.append((i*n+j,(i+1)*n+j,(i+1)*n+(j+1)%n,i*n+(j+1)%n))
        v=np.array(vs); v=mexe(v) if mexe else v; c_=np.array([v[list(q)].mean(0) for q in f]); s.bota(v,f,parte(c_) if parte else p)
    def asa(s,est,p,seg=14):
        """aerofólio varrido: estações [x, y, z (bordo de ataque), corda, ângulo, espessura]"""
        E_=np.array(est,float); n=len(E_); u=np.linspace(0,1,seg//2+1)**1.4; vs=[]
        for x,y,z,c,an,e in E_:
            t=e*(2.6*np.sqrt(np.maximum(u,0))*(1-u)**.9+.10*(1-u*.6)); cam=-.10*np.sin(u*np.pi)*c; up=np.stack([u*c,cam+t*.5],1); lo=np.stack([u*c,cam-t*.5],1)[::-1]; q=np.concatenate([up,lo[:-1]])
            for a,b in q: vs.append(V(x,y+b*math.cos(an)+a*math.sin(an),z+a*math.cos(an)-b*math.sin(an)))
        k=len(q); f=[(i*k+j,i*k+(j+1)%k,(i+1)*k+(j+1)%k,(i+1)*k+j) for i in range(n-1) for j in range(k)]+[tuple(range(k))[::-1],tuple(range((n-1)*k,n*k))]; s.bota(vs,f,p)
    def torno(s,perf,p,n=40,eixo=0.,cx=0.,cy=0.,cz=0.):
        """perfil [x, raio, parte] girado no eixo x"""
        vs=[];f=[];pp=[]; k=len(perf)
        for i in range(n):
            a=2*np.pi*i/n
            for q in perf: vs.append(V(cx+q[0],cy+q[1]*math.cos(a),cz+q[1]*math.sin(a)))
        for i in range(n):
            for j in range(k-1): f.append((i*k+j,i*k+j+1,((i+1)%n)*k+j+1,((i+1)%n)*k+j)); pp.append(perf[j][2])
        s.bota(vs,f,pp)

E_F,E_T,XF,XT,R=-1.62,1.38,.86,.84,.37
def corpo():
    m=Peca()
    def furo(v): # abertura do cockpit: afunda a pele
        x,y,z=v.T; d=np.hypot(x/.235,(z-.02)/np.where(z<.02,.50,.40)); k=np.clip((1.05-d)/.13,0,1); k=k*k*(3-2*k); top=y>.52; v=v.copy(); v[:,1]=np.where(top,y+.035*np.exp(-((d-1.12)/.12)**2)-k*.24,y); return v
    def pt(c,pp): d=np.hypot(c[:,0]/.235,(c[:,2]-.02)/np.where(c[:,2]<.02,.50,.40)); return np.where((d<1.0)&(c[:,1]>.40),ESC,pp)
    # monocoque e bico
    m.loft([[-2.60,0,.085,.205,.285,2.3,2.2],[-2.50,0,.115,.19,.33,2.5,2.3],[-2.2,0,.140,.19,.405,2.7,2.4],[-1.75,0,.165,.19,.50,3.0,2.6],[-1.2,0,.215,.16,.605,3.2,3.0],[-.75,0,.285,.12,.665,3.2,3.4],[-.35,0,.345,.10,.70,3.0,3.8],[.1,0,.37,.09,.71,3.0,4],[.5,0,.37,.09,.73,2.8,4],[1.0,0,.30,.10,.62,2.5,3.2],[1.6,0,.17,.15,.48,2.3,2.6],[2.0,0,.085,.24,.40,2.2,2.2]],PINT,72,40,furo,parte=pt)
    # capô do motor com tomada de ar
    m.loft([[.44,0,.135,.70,1.02,2.6,2.2],[.56,0,.175,.60,1.06,2.6,2.4],[.85,0,.19,.50,1.02,2.4,2.4],[1.25,0,.155,.42,.86,2.2,2.2],[1.65,0,.105,.36,.67,2.1,2],[2.02,0,.055,.32,.50,2,2]],PINT,30,28,boca=[(.80,.02),(.74,.10),(.5,.22)])
    m.placa([(.98,.90),(1.02,.985),(1.25,.97),(1.72,.90),(1.93,.78),(1.96,.50),(1.6,.60)],.022,PINT,em=-.011,r=.007)
    m.loft([[.52,0,.10,1.03,1.082,2.4,2.4],[.64,0,.125,1.02,1.092,2.4,2.4],[.95,0,.115,.95,1.028,2.4,2.4],[1.3,0,.05,.83,.865,2.2,2.2]],MOTOR,14,18)
    for k in range(4): # guelras
        for l in(-1,1): m.caixa((l*.185,.80-k*.028,1.02+k*.085),(.022,.075,.028),ESC,(.5,0,l*.35),.006,1)
    for l in(-1.,1.):
        # laterais com entrada de ar, cintura e queda para trás
        m.loft([[-.46,l*.575,.195,.335,.605,3.4,3.2],[-.36,l*.585,.232,.27,.632,3.4,3.2],[-.1,l*.59,.250,.20,.640,3.3,3],[.3,l*.565,.245,.16,.605,3.0,3],[.75,l*.47,.215,.13,.515,2.7,2.8],[1.2,l*.335,.155,.13,.415,2.4,2.4],[1.62,l*.21,.085,.15,.33,2.2,2.2]],PINT,34,30,boca=[(.88,.015),(.83,.09),(.6,.24)])
        for k in(-1,0,1): m.caixa((l*.575+k*.09,.47,-.37),(.008,.22,.05),ESC,r=.002,seg=1)
        # lâmina lateral, na cor do grau
        m.placa([(-.30,.37),(-.26,.455),(.55,.43),(.80,.36),(.72,.315),(-.1,.31)],.018*l,LADO,em=l*.822,r=.006,curva=lambda c:Vector((c.x-l*(.45*max(0,c.z-.05)**1.6),c.y,c.z)))
        m.placa([(l*.44,-.18),(l*.72,-.18),(l*.70,.12),(l*.47,.16)],.012,LADO,'y',.632,r=.004)
        # defletores
        m.placa([(-.98,.085),(-.94,.20),(-.78,.36),(-.60,.41),(-.50,.385),(-.52,.085)],.014*l,ESC,em=l*.70,r=.005,curva=lambda c,l=l:Vector((c.x-l*.55*max(0,-.55-c.z)**1.2,c.y,c.z)))
        m.tubo([(l*(.707-.55*max(0,-.55-z)**1.2),y,z) for y,z in((.20,-.94),(.36,-.78),(.41,-.60),(.385,-.50))],.010,DET,6,suave=10)
        # assoalho com borda recortada
        m.placa([(l*.10,-.90),(l*.52,-.90),(l*.80,-.58),(l*.88,-.2),(l*.88,.55),(l*.80,.62),(l*.80,.78),(l*.66,1.02),(l*.52,1.12),(l*.10,1.7)],.028,ESC,'y',.070,r=.008)
        for k in range(3): m.caixa((l*.885,.115,-.05+k*.24),(.012,.075,.16),ESC,(0,l*.12,0),.005,1)
        # espelhos
        m.loft([[-.47,l*.565,.078,.775,.845,3,3],[-.44,l*.565,.092,.765,.855,3,3],[-.40,l*.565,.088,.768,.852,3,3]],PINT,6,18); m.caixa((l*.565,.81,-.396),(.150,.060,.008),METAL,r=.003,seg=1)
        m.tubo([(l*.33,.70,-.36),(l*.44,.755,-.40),(l*.51,.80,-.43)],.011,ESC,6,.6); m.tubo([(l*.50,.63,-.36),(l*.55,.77,-.42)],.009,ESC,6,.6)
        # suspensão em lâmina, tirante e duto de freio
        for z,xw,y0,y1,xb in((E_F,XF,.27,.47,.13),(E_T,XT,.22,.42,.15)):
            for yi,yo in((y0,.255),(y1,.475)):
                for dz in(-.30,.24): m.tubo([(l*xb,yi,z+dz),(l*(xw-.13),yo,z+(.02 if dz>0 else -.03))],[.026,.021],ESC,8,.42)
            m.tubo([(l*xb,y1+.02,z+.05),(l*(xw-.15),.25,z)],.015,METAL,8); m.tubo([(l*xb,(y0+y1)/2,z-.16),(l*(xw-.12),.36,z-.13)],.014,ESC,6,.6)
            m.torno([[-.05,.0,ESC],[-.05,.20,ESC],[-.03,.225,ESC],[.06,.225,ESC],[.06,.0,ESC]],ESC,20,cx=l*(xw-.11),cy=R,cz=z); m.caixa((l*(xw-.18),.40,z-.12),(.06,.17,.12),ESC,(.2,l*.2,0),.02,2)
            m.torno([[-.012,.0,METAL],[-.012,.165,METAL],[.012,.165,METAL],[.012,0,METAL]],METAL,20,cx=l*(xw-.02),cy=R,cz=z)
        for k in range(1,4): m.caixa((l*k*.145,.20,1.86),(.014,.20-.02*k,.46),ESC,(-.24,0,0),.005,1) # difusor
    m.caixa((0,.24,1.84),(1.02,.018,.50),ESC,(-.30,0,0),.007,1); m.caixa((0,.19,1.86),(.014,.2,.46),ESC,(-.24,0,0),.005,1)
    # piloto: ombros, cinto, braços, luvas e volante
    m.elip((0,.60,.14),(.225,.10,.16),CASCO,20,10,lambda c:np.full(len(c),LUVA))
    for l in(-1,1): m.tubo([(l*.17,.60,.08),(l*.18,.60,-.10),(l*.125,.665,-.27)],[.055,.05,.038],PINT,10,suave=8); m.elip((l*.115,.678,-.30),(.038,.045,.045),LUVA,12,8)
    m.caixa((0,.675,-.325),(.20,.105,.028),ESC,(.35,0,0),.02,2); m.caixa((0,.69,-.306),(.075,.045,.012),LUZ,(.35,0,0),.004,1)
    m.tubo([(math.sin(t)*.243,.728-.03*max(0,-math.cos(t+np.pi)*0+math.cos(t)),.02-math.cos(t)*(.50 if math.cos(t)>0 else .40)) for t in np.linspace(-2.0,2.0,34)],.017,ESC,8)
    # apoio de cabeça e aro acolchoado
    a=np.linspace(-2.2,2.2,26); m.tubo([(math.sin(t)*.235,.735-.0*abs(t),.06+math.cos(t)*.30) for t in a],.036,ESC,10)
    # capacete
    def cp(v): # queixo e nuca
        x,y,z=(v-V(0,.90,.10)).T; v=v.copy(); v[:,2]-=np.where((z<0)&(y<0),.055*np.clip(-y/.17,0,1)*np.clip(-z/.18,0,1),0); v[:,0]*=1-.10*np.clip(-y/.17,0,1); return v
    def cor(c):
        x,y,z=(c-V(0,.90,.10)).T; o=np.full(len(c),CASCO); az=np.arctan2(np.abs(x),-z); o[(y<-.075)]=PINT; o[(y>-.052)&(y<.066)&(az<1.40)]=VIS; return o
    m.elip((0,.90,.10),(.158,.170,.186),CASCO,40,30,cor,cp)
    m.tubo([(math.sin(t)*.163,.967,.10-math.cos(t)*.191*.965) for t in np.linspace(-1.42,1.42,20)],.009,DET,6); m.tubo([(math.sin(t)*.160,.845,.10-math.cos(t)*.196) for t in np.linspace(-1.42,1.42,20)],.008,ESC,6)
    for l in(-1,1): m.torno([[-.008,0,METAL],[-.008,.024,METAL],[.008,.020,METAL],[.008,0,METAL]],METAL,14,cx=l*.158,cy=.905,cz=.125)
    m.caixa((0,1.066,.17),(.05,.022,.15),DET,(.12,0,0),.01,2); m.caixa((0,.80,-.105),(.07,.022,.02),ESC,r=.006,seg=1)
    # halo
    H=[(math.sin(t)*.285,.965-.085*abs(math.sin(t))**2.2,.36-max(0,math.cos(t))**.8*.70) for t in np.linspace(-np.pi/2,np.pi/2,23)]; H=[(-.27,.76,.52)]+H+[(.27,.76,.52)]
    m.tubo(H,.025,ESC,10,.85); m.tubo([(math.sin(t)*.288,.996-.085*abs(math.sin(t))**2.2,.36-max(0,math.cos(t))**.8*.705) for t in np.linspace(-.85,.85,15)],.010,DET,6)
    m.tubo([(0,.955,-.335),(0,.85,-.42),(0,.70,-.53)],[.022,.024,.034],ESC,10,suave=8)
    # câmera, antenas, escape, luz de chuva
    m.caixa((0,1.135,.60),(.030,.07,.035),ESC,r=.008,seg=1); m.loft([[.53,0,.105,1.155,1.195,2.4,2.4],[.57,0,.115,1.148,1.202,2.6,2.6],[.66,0,.095,1.152,1.198,2.4,2.4]],DET,6,16)
    m.tubo([(0,.455,1.88),(0,.47,2.04),(0,.485,2.18)],[.062,.062,.070],METAL,18); m.tubo([(0,.4845,2.165),(0,.4855,2.186)],[.052,.054],ESC,16)
    m.caixa((0,.30,2.09),(.115,.115,.035),LUZ,r=.012,seg=2); m.caixa((0,.30,2.05),(.15,.15,.08),ESC,r=.012,seg=1)
    # reforço em volta do bico
    for l in(-1,1): m.tubo([(l*.155,.40,-1.95),(l*.18,.47,-1.6),(l*.25,.56,-1.1)],[.004,.012,.004],DET,6,suave=10)
    return m
def asa_d(d):
    m=Peca(); X=[.0,.13,.30,.52,.74,.90,.97]
    def arco(x): return .030*math.exp(-(x/.16)**2)+.018*max(0,x-.5)**1.2
    n=[1,2,3,4][d]; lg=[.80,.93,.96,.98][d]; k=lg/.97
    for l in(-1.,1.): m.caixa((l*.085,.185,-2.52),(.018,.15,.22),ESC,(0,0,0),.006,1)
    E=[[x*k*l,.105+arco(x),-2.80+.20*(x/.97)**1.7,.30-.05*x,.05,.026] for l,xs in((-1,X[:0:-1]),(1,X)) for x in xs]; m.asa(E,ASAD if d==0 else PINT,16)
    for j in range(n):
        for l in(-1.,1.):
            xs=np.linspace(.15,.97,9); p=ASAD if (j%2==0 or d<2) else PINT
            es=[[x*k*l,.155+arco(x)+j*(.052-.014*x),-2.60+.20*(x/.97)**1.7+j*(.105-.010*j),(.165-.05*x)*(1-.05*j),.26+j*.14-.10*x,.019] for x in xs]; m.asa(es if l>0 else es[::-1],p,12)
    for l in(-1.,1.):
        h=[.19,.24,.28,.31][d]; f=lambda c,l=l:Vector((c.x+l*.05*max(0,c.y-.12)*2-l*.10*max(0,-2.45-c.z)**1.1,c.y,c.z))
        m.placa([(-2.70,.075),(-2.68,.13),(-2.50,.08+h),(-2.22,.09+h),(-2.12,.06+h*.75),(-2.14,.075)],.018*l,ASAD if d<1 else PINT,em=l*lg*1.0,r=.006,curva=f)
        m.placa([(l*(lg-.05),-2.62),(l*(lg+.055),-2.55),(l*(lg+.055),-2.18),(l*(lg-.05),-2.16)],.014,ESC,'y',.070,r=.005)
        if d>=2: m.asa([[x*l,.335+.25*(x-.6)**2,-2.44+.18*(x-.6),.15,.30,.016] for x in(np.linspace(.62,lg-.01,5) if l>0 else np.linspace(.62,lg-.01,5)[::-1])],DET,10)
        if d>=3: m.asa([[x*l,.43-.7*(x-.13)**2,-2.22+.35*(x-.13),.15,.22,.018] for x in(np.linspace(.13,.42,6) if l>0 else np.linspace(.13,.42,6)[::-1])],ASAD,10); m.tubo([(l*(lg+.018),.12+h*.55,-2.42),(l*(lg+.025),.12+h*.6,-2.16)],.010,DET,6)
    return m
def asa_t(t):
    m=Peca(); w=[.50,.60,.63,.66][t]; y=[.80,.90,.93,.97][t]; xs=np.linspace(-w,w,11)
    for l in(-1.,1.): m.tubo([(l*.07,.42,1.90),(l*.07,.62,1.87),(l*.07,y-.03,1.93),(l*.07,y+.005,2.04)],[.030,.026,.020,.014],ESC,8,1.6,suave=9)
    q=lambda x:-.035*(1-(x/w)**2)
    m.asa([[x,y+q(x),1.93-.04*(1-(x/w)**2),.30,.12,.036] for x in xs],ASAT,16)
    m.asa([[x,y+.075+q(x)*.6,2.17-.03*(1-(x/w)**2),.19,.62,.026] for x in xs],ASAT if t<2 else PINT,14)
    if t>=1: m.caixa((0,y+.075,2.12),(.035,.05,.13),METAL,(-.3,0,0),.012,2)
    if t>=2: m.asa([[x,.56+.03*(x/w)**2,1.98,.19,.32,.022] for x in np.linspace(-w*.98,w*.98,9)],ASAT,12)
    if t>=3: m.asa([[x,.50+.03*(x/w)**2,1.90,.16,.22,.020] for x in np.linspace(-w*.98,w*.98,9)],DET,12)
    b=[.62,.50,.42,.40][t]
    for l in(-1.,1.):
        f=lambda c,l=l:Vector((c.x-l*.16*max(0,.68-c.y)**1.3*1.6,c.y,c.z))
        m.placa([(1.86,y-.02),(1.90,y+.09),(2.05,y+.155+.01*t),(2.34,y+.165+.01*t),(2.38,y+.08),(2.34,b+.12),(2.22,b),(2.00,b),(1.92,b+.16)],.020*l,ASAT if t<2 else PINT,em=l*w,r=.007,curva=f)
        for k in range(3 if t else 0): m.caixa((l*(w+.012),y+.10-k*.045,2.27),(.012,.012,.11),ESC,(.12,0,0),.004,1)
        if t>=3:
            m.tubo([(l*(w+.022),y+.03,1.90),(l*(w+.022),y+.06,2.34)],.011,DET,6)
            m.asa([[x*l,.985-.9*(x-.17)**2,.98+.25*(x-.17),.15,.20,.016] for x in(np.linspace(.13,.46,6) if l>0 else np.linspace(.13,.46,6)[::-1])],ASAT,10)
    return m
def roda(larg,frente):
    """parte 0 borracha, 1 faixa colorida, 2 aro, 3 fundo do aro, 4 porca"""
    m=Peca(); h=larg/2; B=0
    meio=[[-h*.98,.262,B],[-h*1.03,.285,B],[-h*1.05,.312,B],[-h*1.0,.340,B],[-h*.90,.357,B],[-h*.76,.3665,B],[-h*.60,.3695,B],[-h*.40,.370,B],[-h*.375,.366,B],[-h*.345,.366,B],[-h*.32,.370,B],[0,.3705,B]]
    pf=meio+[[-a,b,c] for a,b,c in meio[-2::-1]]; m.torno(pf,B,36)
    for l in(-1,1):
        q=[[l*h*.98,.262,2],[l*h*1.0,.252,2],[l*h*.96,.240,2],[l*h*.80,.232,2],[l*h*.30,.226,3],[l*h*.22,.0,3]]; m.torno(q,2,36)
        for k in range(9): # raios duplos
            a=2*np.pi*k/9
            for da in(-.10,.10):
                P=[(l*h*.62,math.cos(a+da*.35)*.055,math.sin(a+da*.35)*.055),(l*h*.72,math.cos(a+da*.8)*.14,math.sin(a+da*.8)*.14),(l*h*.86,math.cos(a+da*1.5)*.236,math.sin(a+da*1.5)*.236)]; m.tubo(P,[.017,.013,.014],2,5,suave=4)
        m.torno([[l*h*.30,.075,2],[l*h*.66,.068,2],[l*h*.72,.055,2],[l*h*.72,.034,4],[l*h*.92,.028,4],[l*h*.94,.0,4]],2,16)
    return m

def malha(m,nome,ang=38):
    me=bpy.data.meshes.new(nome); v=np.concatenate(m.v); vb=np.stack([v[:,0],-v[:,2],v[:,1]],1); me.from_pydata(vb.tolist(),[],m.f); me.validate(clean_customdata=False)
    a=me.attributes.new('parte','INT','FACE'); a.data.foreach_set('value',np.array(m.p[:len(me.polygons)],np.int32))
    b=bmesh.new(); b.from_mesh(me); bmesh.ops.recalc_face_normals(b,faces=b.faces); b.to_mesh(me); b.free()
    me.polygons.foreach_set('use_smooth',np.ones(len(me.polygons),bool)); me.set_sharp_from_angle(angle=math.radians(ang)); o=bpy.data.objects.new(nome,me); bpy.context.scene.collection.objects.link(o); return o
def direcoes(n=56):
    i=np.arange(n)+.5; z=1-i/n; a=i*2.399963; r=np.sqrt(1-z*z); return np.stack([r*np.cos(a),r*np.sin(a),z],1)
def grava(o,arv,forca=1.,chao=True):
    """sombra de contato por canto de face + número da parte"""
    me=o.data; n=len(me.loops); vi=np.empty(n,np.int32); me.loops.foreach_get('vertex_index',vi); co=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); nr=np.empty(len(me.vertices)*3); me.vertices.foreach_get('normal',nr); nr=nr.reshape(-1,3); D=direcoes(); ao=np.ones(len(co))
    for i,(p,q) in enumerate(zip(co,nr)):
        if not q.any(): continue
        M=np.array(Vector(q).to_track_quat('Z','Y').to_matrix()); d=D@M.T; p0=Vector(p+q*.006); s=0.
        for e in d:
            h=arv.ray_cast(p0,Vector(e),.9)
            if h[0] is not None: s+=1-(h[3]/.9)**.6*.8
            elif chao and e[2]<-.02 and p[2]/-e[2]<1.2: s+=.55
        ao[i]=1-s/len(d)
    ao=np.clip(ao,0,1)**1.15
    pf=np.empty(len(me.polygons),np.int32); me.attributes['parte'].data.foreach_get('value',pf); tot=np.empty(len(me.polygons),np.int32); me.polygons.foreach_get('loop_total',tot); pl=np.repeat(pf,tot)
    c=np.ones((n,4),np.float32); c[:,0]=pl/16; c[:,1]=1-(1-ao[vi])*forca; c[:,2]=0; a=me.color_attributes.new('Color','BYTE_COLOR' if 0 else 'FLOAT_COLOR','CORNER'); a.data.foreach_set('color',c.ravel()); me.color_attributes.active_color=a; me.attributes.remove(me.attributes['parte'])
def arvore(obs):
    v=[];f=[]
    for o,desl in obs:
        n=len(v); v+=[x.co+Vector(desl) for x in o.data.vertices]; f+=[tuple(i+n for i in p.vertices) for p in o.data.polygons]
    return BVHTree.FromPolygons(v,f)
if __name__=='__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True); O={'corpo':malha(corpo(),'corpo')}
    for i in range(4): O[f'asa_d{i}']=malha(asa_d(i),f'asa_d{i}'); O[f'asa_t{i}']=malha(asa_t(i),f'asa_t{i}')
    O['roda_f']=malha(roda(.34,True),'roda_f'); O['roda_t']=malha(roda(.43,False),'roda_t')
    def leve(o,nome,q): # cópia com menos triângulos, para rivais e para a sombra
        n=o.copy(); n.data=o.data.copy(); n.name=nome; bpy.context.scene.collection.objects.link(n); bpy.ops.object.select_all(action='DESELECT'); bpy.context.view_layer.objects.active=n; n.select_set(True)
        d=n.modifiers.new('d','DECIMATE'); d.ratio=q; bpy.ops.object.modifier_apply(modifier='d'); return n
    L={n+'_l':leve(o,n+'_l',.20 if n=='corpo' else (.22 if 'roda' in n else .30)) for n,o in O.items()}
    ps=[leve(O['corpo'],'s0',.055),leve(O['asa_d2'],'s1',.14),leve(O['asa_t2'],'s2',.14)]
    for l in(-1,1):
        for n,x,z in(('roda_f',XF,E_F),('roda_t',XT,E_T)): r=leve(O[n],'s',.05); r.location=(l*x,-z,R); ps.append(r)
    bpy.ops.object.select_all(action='DESELECT')
    for r in ps: r.select_set(True)
    bpy.context.view_layer.objects.active=ps[0]; bpy.ops.object.join(); ps[0].name='sombra'
    rd=[(O['roda_f'],(l*XF,-E_F,R)) for l in(-1,1)]+[(O['roda_t'],(l*XT,-E_T,R)) for l in(-1,1)]
    A=[(o,arvore([(O['corpo'],(0,0,0))]+([(o,(0,0,0))] if n!='corpo' else [(O['asa_d2'],(0,0,0)),(O['asa_t2'],(0,0,0))])+rd) if 'asa' in n or n=='corpo' else arvore([(o,(0,0,0))])) for n,o in O.items()]
    A+=[(L[n+'_l'],a) for (o,a),n in zip(list(A),list(O))]+[(ps[0],A[0][1])]; O.update(L); O['sombra']=ps[0]
    for o,a in A: grava(o,a,1.,'roda' not in o.name)
    m=bpy.data.materials.new('m'); tot=0
    for n,o in O.items(): o.data.materials.append(m); o.data.calc_loop_triangles(); print(n,len(o.data.vertices),'v',len(o.data.loop_triangles),'tri')
    saida=sys.argv[1] if len(sys.argv)>1 else os.path.join(AQ,'..','assets','carro','carro.glb'); os.makedirs(os.path.dirname(saida),exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=saida,export_format='GLB',export_vertex_color='ACTIVE',export_all_vertex_colors=False,export_materials='PLACEHOLDER',export_animations=False,export_texcoords=False)
    print('ok',os.path.getsize(saida)//1024,'KB')
