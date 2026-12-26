"""Escultor 3D dos personagens: formas por distância (SDF) viram malha e são renderizadas no Cycles.
Precisa de: pip install bpy numpy scipy scikit-image   (Blender como módulo do Python)
uso: python tools/escultor.py [--tam 512] [--am 96] [--saida pasta] [nomes...]"""
import sys, os, math, argparse
import numpy as np
from scipy.ndimage import map_coordinates
from skimage import measure
AQ=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,AQ)
from gera_retratos import G
F=np.float32
def hexa(c):
    c=c.lstrip('#'); v=np.array([int(c[i:i+2],16)/255 for i in (0,2,4)])
    return np.where(v<=.04045,v/12.92,((v+.055)/1.055)**2.4)
def mist(a,b,t): t=np.clip(t,0,1)[...,None] if np.ndim(t) else t; return a*(1-t)+b*t
def passo(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def smin(a,b,k):
    if np.ndim(k)==0 and k<=0: return np.minimum(a,b)
    h=np.maximum(k-np.abs(a-b),0)/k; return np.minimum(a,b)-h*h*k*.25
def smax(a,b,k): return -smin(-a,-b,k)
class Vol:
    def __init__(s,lo,hi,h=.022):
        s.lo=np.array(lo,F); s.h=h; s.n=[int((b-a)/h)+2 for a,b in zip(lo,hi)]
        s.ax=[s.lo[i]+np.arange(s.n[i],dtype=F)*h for i in range(3)]
        s.X,s.Y,s.Z=np.meshgrid(*s.ax,indexing='ij',sparse=True); s.d=np.full(s.n,9,F); s.id=None; s.sem=[]
    def u(s,d,k=0): s.d=smin(s.d,d.astype(F),k); return s
    def tira(s,d,k=0): s.d=smax(s.d,-d.astype(F),k); return s
    def corta(s,d,k=0): s.d=smax(s.d,d.astype(F),k); return s
    def elip(s,c,r):
        q=[(a-b)/e for a,b,e in zip((s.X,s.Y,s.Z),c,r)]; k0=np.sqrt(q[0]**2+q[1]**2+q[2]**2); k1=np.sqrt((q[0]/r[0])**2+(q[1]/r[1])**2+(q[2]/r[2])**2)
        return k0*(k0-1)/np.maximum(k1,1e-4)
    def bola(s,c,r): return np.sqrt((s.X-c[0])**2+(s.Y-c[1])**2+(s.Z-c[2])**2)-r
    def caps(s,a,b,ra,rb):
        a=np.array(a,F); b=np.array(b,F); ba=b-a; px,py,pz=s.X-a[0],s.Y-a[1],s.Z-a[2]
        t=np.clip((px*ba[0]+py*ba[1]+pz*ba[2])/max(ba@ba,1e-8),0,1); return np.sqrt((px-ba[0]*t)**2+(py-ba[1]*t)**2+(pz-ba[2]*t)**2)-(ra+(rb-ra)*t)
    def fio(s,pts,rr,k=.03,cor=None,suave=True):
        """mecha: cadeia de pontos com raio variável; só mexe no bloco em volta de cada trecho"""
        pts=np.array(pts,float); rr=np.array(rr,float)
        if 2<len(pts)<9 and suave: # curva suave (Catmull-Rom) entre os pontos dados
            u=np.arange(len(pts)); w=np.linspace(0,len(pts)-1,(len(pts)-1)*4+1); E=np.vstack([2*pts[0]-pts[1],pts,2*pts[-1]-pts[-2]]); i=np.minimum(w.astype(int),len(pts)-2); t=(w-i)[:,None]; a,b,c,d=E[i],E[i+1],E[i+2],E[i+3]
            pts=.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3); rr=np.interp(w,u,rr)
        pts=pts.astype(F); rr=rr.astype(F)
        if s.id is None: s.id=np.full(s.n,-1,np.int16)
        n=len(s.sem); s.sem.append((pts.mean(0),cor))
        for i in range(len(pts)-1):
            a,b=pts[i],pts[i+1]; m=max(rr[i],rr[i+1])+k+s.h*3
            I=[(max(0,int((min(a[j],b[j])-m-s.lo[j])/s.h)),min(s.n[j],int((max(a[j],b[j])+m-s.lo[j])/s.h)+2)) for j in range(3)]
            if any(q[1]<=q[0] for q in I): continue
            sl=tuple(slice(*q) for q in I); px=s.X[sl[0]]-a[0]; py=s.Y[:,sl[1]]-a[1]; pz=s.Z[:,:,sl[2]]-a[2]; ba=b-a
            t=np.clip((px*ba[0]+py*ba[1]+pz*ba[2])/max(ba@ba,1e-8),0,1); d=np.sqrt((px-ba[0]*t)**2+(py-ba[1]*t)**2+(pz-ba[2]*t)**2)-(rr[i]+(rr[i+1]-rr[i])*t)
            o=s.d[sl]; s.id[sl]=np.where(d<o,n,s.id[sl]); s.d[sl]=smin(o,d,k)
        return s
    def malha(s):
        d=np.pad(s.d,1,constant_values=1); v,f,_,_=measure.marching_cubes(d,0,spacing=(s.h,)*3); return v-s.h+s.lo,f[:,::-1]
    def amostra(s,v): return map_coordinates(s.d,((v-s.lo)/s.h).T,order=1,mode='nearest')
    def dono(s,v): # índice da mecha de cada vértice
        i=np.clip(((v-s.lo)/s.h).round().astype(int),0,np.array(s.n)-1); return s.id[i[:,0],i[:,1],i[:,2]]

# ---------------------------------------------------------------- cena
import bpy
from mathutils import Euler, Vector
def limpa():
    bpy.ops.wm.read_factory_settings(use_empty=True)
def mat(nome,rug=.5,sss=0.,met=0.,verniz=0.,cor=None,emi=0.,tecido=0.,alfa=1.,aniso=0.,sheen=0.):
    m=bpy.data.materials.new(nome); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']
    if cor is None:
        a=nt.nodes.new('ShaderNodeAttribute'); a.attribute_name='cor'; nt.links.new(a.outputs['Color'],b.inputs['Base Color'])
    else: b.inputs['Base Color'].default_value=(*cor,1)
    b.inputs['Roughness'].default_value=rug; b.inputs['Metallic'].default_value=met; b.inputs['Coat Weight'].default_value=verniz; b.inputs['Coat Roughness'].default_value=.06; b.inputs['Sheen Weight'].default_value=sheen
    if sss: b.inputs['Subsurface Weight'].default_value=sss; b.inputs['Subsurface Radius'].default_value=(1,.35,.2); b.inputs['Subsurface Scale'].default_value=.11
    if emi: b.inputs['Emission Color'].default_value=(*(cor if cor is not None else (1,1,1)),1); b.inputs['Emission Strength'].default_value=emi
    b.inputs['Alpha'].default_value=alfa
    if tecido:
        n=nt.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=26; n.inputs['Detail'].default_value=4; bp=nt.nodes.new('ShaderNodeBump'); bp.inputs['Strength'].default_value=tecido; bp.inputs['Distance'].default_value=.05
        nt.links.new(n.outputs[0],bp.inputs['Height']); nt.links.new(bp.outputs[0],b.inputs['Normal'])
    return m
def objeto(v,f,cor,m,pai=None):
    me=bpy.data.meshes.new('m'); me.from_pydata([],[],[]) if len(v)==0 else None
    me.vertices.add(len(v)); me.vertices.foreach_set('co',np.asarray(v,F).ravel()); me.loops.add(len(f)*3); me.loops.foreach_set('vertex_index',np.asarray(f,np.int32).ravel())
    me.polygons.add(len(f)); me.polygons.foreach_set('loop_start',np.arange(0,len(f)*3,3,dtype=np.int32)); me.update(calc_edges=True); me.polygons.foreach_set('use_smooth',np.ones(len(f),bool))
    if cor is not None:
        c=np.ones((len(v),4),F); c[:,:3]=cor; a=me.color_attributes.new('cor','FLOAT_COLOR','POINT'); a.data.foreach_set('color',c.ravel())
    o=bpy.data.objects.new('o',me); bpy.context.scene.collection.objects.link(o); me.materials.append(m)
    if pai: o.parent=pai
    return o
def esfera(n=140):
    t=np.linspace(0,np.pi,n); p=np.linspace(0,2*np.pi,n*2,endpoint=False); T,P=np.meshgrid(t,p,indexing='ij')
    v=np.stack([np.sin(T)*np.cos(P),-np.cos(T),np.sin(T)*np.sin(P)],-1).reshape(-1,3)  # polo em -y (olhar)
    i=np.arange((n-1)*n*2).reshape(n-1,n*2); a=i; b=np.roll(i,-1,1); c=a+n*2; d=b+n*2
    return v,np.concatenate([np.stack([a,b,c],-1).reshape(-1,3),np.stack([b,d,c],-1).reshape(-1,3)])
def luz(pos,alvo,e,tam,cor):
    l=bpy.data.lights.new('l','AREA'); l.energy=e; l.size=tam; l.color=cor; o=bpy.data.objects.new('l',l); bpy.context.scene.collection.objects.link(o); o.location=pos; o.rotation_euler=(Vector(alvo)-Vector(pos)).to_track_quat('-Z','Y').to_euler(); return o
def estudio(tam,am,centro=(0,0,-.17),larg=4.12):
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.device='CPU'; s.cycles.samples=am; s.cycles.use_denoising=True; s.cycles.denoiser='OPENIMAGEDENOISE'; s.cycles.use_adaptive_sampling=True; s.cycles.max_bounces=6
    s.render.film_transparent=True; s.render.resolution_x=s.render.resolution_y=tam; s.render.image_settings.file_format='PNG'; s.render.image_settings.color_mode='RGBA'
    s.view_settings.view_transform='Standard'; s.view_settings.look='None'
    w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.62,.66,.9,1); w.node_tree.nodes['Background'].inputs[1].default_value=.42
    c=bpy.data.cameras.new('c'); c.lens=85; c.sensor_width=36; o=bpy.data.objects.new('c',c); s.collection.objects.link(o); dist=larg*85/36; o.location=(centro[0],centro[1]-dist,centro[2]+.35); o.rotation_euler=(Vector(centro)-o.location).to_track_quat('-Z','Y').to_euler(); s.camera=o
    luz((-3.2,-4.6,3.6),(0,0,0),330,2.2,(1,.93,.84)); luz((3.8,-3.4,.4),(0,0,-.2),70,3,(.78,.82,1)); luz((3.0,2.6,2.2),(0,0,.1),430,1.4,(.75,.85,1)); luz((-3.2,2.8,1.0),(0,0,0),300,1.4,(1,.55,.75))

# ---------------------------------------------------------------- pessoa
OLHO=np.array([.365,-.665,.03]); RO=.262
class Pessoa:
    def __init__(s,q,semente=1):
        s.q=q; s.rng=np.random.default_rng(semente); s.pele=hexa(q['p']); s.hc=hexa(q.get('h','#2a1838')); s.c1,s.c2=[hexa(c) for c in q['c']]; s.a=q.get('a',[])
        s.fem=bool(q.get('cil')) ; g=q.get('g',-3)
        s.cab=bpy.data.objects.new('cab',None); bpy.context.scene.collection.objects.link(s.cab); s.cab.location=(0,.1,-.9); s.cab.rotation_euler=Euler((math.radians(-2),math.radians(-g*1.1),math.radians(g*4.2)))
        s.raiz=bpy.data.objects.new('r',None); bpy.context.scene.collection.objects.link(s.raiz); s.raiz.parent=s.cab; s.raiz.location=(0,-.1,.9)
        s.M=dict(pele=mat('pele',.42,.28,verniz=.08),cab=mat('cab',.46,verniz=.10,sheen=.2),olho=mat('olho',.05,verniz=1.),suit=mat('suit',.62,tecido=.16,sheen=.25),brilho=mat('brilho',.18,verniz=1.),ouro=mat('ouro',.2,met=1.,cor=hexa('#ffb629')),metal=mat('metal',.25,met=1.,cor=hexa('#dfe4f2')),fosco=mat('fosco',.6),luz=mat('luz',.3,cor=(1,1,1),emi=2.2),vidro=mat('vidro',.03,verniz=1.,cor=hexa('#120a24')),lente=mat('lente',.02,verniz=1.,cor=(.8,.92,1),alfa=.07))
    def bota(s,vol,cor,m,cabeca=True):
        v,f=vol.malha(); c=cor(v) if callable(cor) else np.tile(cor,(len(v),1)); return objeto(v,f,c,s.M[m],s.raiz if cabeca else None)
    def surf(s,x,z,fora=0.):
        """y da frente do rosto em (x,z)"""
        x=np.atleast_1d(np.asarray(x,float)); z=np.atleast_1d(np.asarray(z,float))*np.ones_like(x); H=s.H
        ys=np.arange(-1.45,.3,.01); P=np.stack([np.repeat(x,len(ys)),np.tile(ys,len(x)),np.repeat(z,len(ys))],1); d=H.amostra(P).reshape(len(x),-1)
        return ys[np.argmax(d<0,1)]-fora
    def noRosto(s,x,z,fora=0.): x=np.asarray(x,float); z=np.asarray(z,float); return np.stack([x,s.surf(x,z,fora),z*np.ones_like(x)],1)
    # ---- rosto
    def rosto(s):
        q=s.q; r=q.get('r','fino'); jw,jh,ch,qx={'fino':(.60,.66,.17,.0),'redondo':(.76,.62,.2,.0),'quadrado':(.72,.64,.24,.18),'largo':(.80,.66,.27,.24)}[r]
        if s.fem: jw*=.95; ch*=.9; qx*=.6
        H=s.H=Vol((-1.1,-1.25,-1.75),(1.1,1.1,1.25),.0155)
        H.u(H.elip((0,.06,.24),(.88,.96,.90))); H.u(H.elip((0,-.14,-.36),(jw,.70,jh)),.34)
        for m in(-1,1):
            H.u(H.bola((m*.44,-.52,-.26),.27),.26)
            if qx: H.u(H.bola((m*(jw-.14),-.2,-.62),qx),.3)
        H.u(H.bola((0,-.70,-.80),ch*1.06),.24)
        H.u(H.caps((-.3,-.80,.30),(.3,-.80,.30),.10,.10),.28)
        if 'capacete' in q: pass
        H.u(H.caps((0,.24,-.6),(0,.24,-1.8),.30 if s.fem else .38,.34 if s.fem else .46),.07)
        # olhos: cova, globo e pálpebras com abertura
        o=q.get('o',''); ab,bx,inc={'':(38,31,-4),'meia':(15,29,-3),'fogo':(23,25,12),'sorri':(-6,13,0)}[o]
        if s.fem and o=='': ab+=4
        s.lid=(ab,bx,inc)
        for m in(-1,1):
            H.tira(H.bola((m*OLHO[0],OLHO[1]-.20,OLHO[2]+.04),.24),.20); H.tira(H.bola((m*OLHO[0],OLHO[1],OLHO[2]),RO+.004),.02)
        for m in(-1,1):
            i=math.radians(inc)*m; px=H.X-m*OLHO[0]; py=H.Y-OLHO[1]; pz=H.Z-OLHO[2]; x=px*math.cos(i)-pz*math.sin(i); z=px*math.sin(i)+pz*math.cos(i)
            th=np.arctan2(z,-py+1e-6); rr=np.sqrt(py*py+z*z); mid=math.radians((ab-bx)/2); me=math.radians((ab+bx)/2); abert=rr*np.sin(np.clip(np.abs(th-mid)-me,-1.5,1.5))  # <0 dentro da abertura
            esf=np.sqrt(x*x+py*py+z*z)-(RO+.036); H.u(smax(esf,-abert,.022),np.where(pz<0,.13,.05))
        # nariz
        n=q.get('n','reto'); lar,pon,cai={'reto':(.085,.105,0),'largo':(.13,.14,-.01),'fino':(.065,.078,.03),'gancho':(.09,.115,-.06)}[n]
        if s.fem: lar*=.86; pon*=.84; cai+=.03
        H.u(H.caps((0,-.80,.14),(0,-1.03 if n!='gancho' else -1.07,-.17+cai),.062,pon),.10)
        if n=='gancho': H.u(H.bola((0,-.98,.0),.075),.1)
        for m in(-1,1): H.u(H.bola((m*lar,-.93,-.20+cai),.07),.06)
        for m in(-1,1): H.tira(H.bola((m*lar*.8,-.985,-.268+cai),.035),.03)
        # orelhas
        for m in(-1,1):
            e=H.elip((m*.90,.06,-.04),(.10,.17,.23)); H.u(smax(e,-H.elip((m*1.0,-.02,-.03),(.07,.09,.13)),.05),.05)
        s.boca()
        def cor(v):
            x,y,z=v.T; b=np.tile(s.pele,(len(v),1)); ver=s.pele*np.array([1.05,.62,.60])
            for m in(-1,1): b=mist(b,ver,.55*np.exp(-(((x-m*.5)/.2)**2+((z+.24)/.15)**2))*(y<-.2)*(1.6 if q.get('blush') or s.fem else 1)); b=mist(b,ver,.5*(np.abs(x)>.86)*(np.abs(z)<.3))
            b=mist(b,ver,.55*np.exp(-(x/.16)**2-((z+.2)/.13)**2)*(y<-.9))
            if s.fem:
                som=mist(s.pele,s.c2 if q.get('b')=='batom' else s.pele*np.array([.75,.4,.5]),.6)
                for m in(-1,1): b=mist(b,som,.75*np.exp(-(((x-m*.37)/.2)**2+((z-.19)/.085)**2))*(y<-.4))
            tem_barba=q.get('cab')=='raspado' or q['h'] in('#8a4a22','#1a0f2e','#4a2a16','#140a1c') and not s.fem
            if tem_barba and 'barba' not in s.a and q.get('r')!='redondo' and 'cartola' not in s.a: b=mist(b,s.pele*.55+s.hc*.1,.42*passo(-.30,-.52,z)*passo(-1.05,-.85,z)*(y<.15))
            if q.get('cab') in('raspado','moicano','trancas'): b=mist(b,s.hc if q['cab']!='moicano' else s.hc*.35,.8*s.couro(x,y,z,.02))
            lab=hexa('#c4123f') if q.get('b')=='batom' else s.pele*np.array([.86,.44,.42]) if s.fem else s.pele*np.array([.80,.5,.47])
            b=mist(b,lab,passo(.012,-.012,s.labio(x,z))*(y<-.45)*(z<-.3))
            b=mist(b,hexa('#4a0a20'),s.dentro(v))
            if 'sardas' in s.a:
                R=np.random.default_rng(5)
                for _ in range(22):
                    cx=R.uniform(-.55,.55); cz=R.uniform(-.30,-.10)-.0; b=mist(b,s.pele*np.array([.62,.42,.36]),passo(.026,.012,np.hypot(x-cx,z-cz))*(y<-.4)*.8)
            if 'pintura' in s.a:
                for m in(-1,1): u=(x*m-.5)*.98-(z+.29)*.18; w=(z+.29)+(x*m-.5)*.18; b=mist(b,s.c2,passo(.008,-.008,np.maximum(np.abs(u)-.17,np.abs(w)-.045))*(y<0)); b=mist(b,s.c1,passo(.008,-.008,np.maximum(np.abs(u)-.13,np.abs(w+.09)-.026))*(y<0))
            if 'cicatriz' in s.a: t=(z-.05)/.42; b=mist(b,hexa('#c2566a')*.9+.1*s.pele,(np.abs(x-.44-.05*t)<.018)*(np.abs(t)<1)*(y<0)*.9)
            if 'rugas' in s.a:
                for m in(-1,1):
                    for k in(-1,0,1): b=mist(b,s.pele*.55,.55*passo(.014,.004,np.abs(z-.0-k*.055*(1+(x*m-.68)*4)))*(x*m>.66)*(x*m<.80)*(y<0))
                for zz in(.50,.60): b=mist(b,s.pele*.6,.4*passo(.016,.004,np.abs(z-zz-.03*np.cos(x*5)))*(np.abs(x)<.4)*(y<0))
            return b
        s.bota(H,cor,'pele'); s.olhos()
    def couro(s,x,y,z,mg=0):
        """1 onde nasce cabelo (acima da linha do cabelo)"""
        lin=.62-.30*passo(.30,.72,np.abs(x))-1.05*passo(-.35,.35,y); return passo(-.03-mg,.03+mg,z-lin)
    def curva(s,x):
        a,b,c=s.bc; return s.zm+a*x*x+b*x
    def boca(s):
        b=s.q.get('b','canto'); H=s.H; s.zm=-.50; s.tb=b
        s.bw,s.bc,s.ba={'canto':(.24,(.75,.22,0),0),'riso':(.29,(.85,.02,0),.23),'reta':(.17,(-.3,.04,0),0),'serio':(.20,(-.9,0,0),0),'dentes':(.30,(.7,.05,0),.17),'batom':(.19,(.9,.10,0),0),'sopro':(.09,(0,0,0),.09)}[b]
        x=np.linspace(-s.bw,s.bw,15); y0=float(s.surf(0,s.zm)[0]); s.y0=y0; z=s.curva(x); P=s.noRosto(x,z)
        gr=(.062 if s.fem else .05)*(1.2 if b in('batom','sopro') else 1); t=np.abs(x/s.bw)
        if not s.ba:
            for i in range(14):
                r=lambda k:gr*(1-.75*t[k]**2)
                H.u(H.caps(P[i]+(0,.022,-.042),P[i+1]+(0,.022,-.042),r(i),r(i+1)),.05); H.u(H.caps(P[i]+(0,.03,.032),P[i+1]+(0,.03,.032),r(i)*.8,r(i+1)*.8),.05)
            for i in range(14): H.tira(H.caps(P[i]+(0,-.012,0),P[i+1]+(0,-.012,0),.018,.018),.035)
        else:
            for i in range(14):  # lábios em volta da abertura
                lo=lambda k:s.ba*(1-t[k]**2)**.8
                H.u(H.caps(P[i]+(0,.02,.03),P[i+1]+(0,.02,.03),gr*.85,gr*.85),.06); H.u(H.caps(P[i]+(0,.03,-lo(i)-.02),P[i+1]+(0,.03,-lo(i+1)-.02),gr,gr),.07)
            H.tira(np.maximum(s.f2d(H.X,H.Z),H.Y-(y0+.30)),.03)
            T=Vol((-.45,y0-.08,s.zm-.45),(.45,y0+.5,s.zm+.3),.011); arco=np.abs(np.sqrt((T.X/1.15)**2+(T.Y-(y0+.50))**2)-.425)-.03
            f=s.f2d(T.X,T.Z)-.035; zc=s.zm+s.bc[0]*T.X**2+s.bc[1]*T.X
            if b=='dentes': fr=np.minimum(np.abs(T.Z-(zc-.085)),9); d=np.maximum(np.maximum(arco,f),.006-fr)
            else: d=np.maximum(np.maximum(arco,f),(zc-.085)-T.Z)
            sul=np.abs(((T.X/.078)+.5)%1-.5)*.078; d=smax(d,-(np.maximum(sul-.002,0)+np.maximum(arco+.03,0)*0+ (T.Y-(y0+.055))*.0)+.0035,.012); T.u(d); s.bota(T,hexa('#fbf6ee'),'olho')
            if b=='riso': T=Vol((-.4,y0-.1,s.zm-.45),(.4,y0+.5,s.zm+.1),.016); T.u(np.maximum(T.elip((0,y0+.26,s.zm-s.ba*1.05),(.17,.2,.10)),s.f2d(T.X,T.Z)-.03)); s.bota(T,hexa('#e8566e'),'pele')
    def f2d(s,x,z):
        zc=s.zm+s.bc[0]*x*x+s.bc[1]*x; bx=s.ba*np.maximum(1-(x/s.bw)**2,0)**.8; return np.maximum(np.maximum(z-zc,(zc-bx)-z),np.abs(x)-s.bw)
    def labio(s,x,z):
        t=np.clip(np.abs(x/s.bw),0,1.4); zc=s.curva(x); e=.08 if s.fem else .062
        if s.ba: return np.maximum(s.f2d(x,z)-e*.95,np.abs(x)-s.bw-.03)
        k=np.maximum(1-t**2.2,0); cu=.018*np.exp(-(x/.035)**2); return np.maximum(np.maximum(z-zc-(e*.95*k-cu*(e/.08)),zc-z-e*1.25*k),(np.abs(x)-s.bw*.97)*.6)
    def dentro(s,v):
        if not s.ba: return np.exp(-((v[:,2]-s.curva(v[:,0]))/.011)**2)*(np.abs(v[:,0])<s.bw)*(v[:,1]<-.4)*.75
        return (s.f2d(v[:,0],v[:,2])<.004)*(v[:,1]>s.surf0(v)+.03)*1.
    def surf0(s,v): return s.y0+.35*v[:,0]**2
    def olhos(s):
        v,f=esfera(); iris=hexa(s.q.get('i','#3a1d12')); ang=np.degrees(np.arccos(np.clip(-v[:,1],-1,1))); az=np.arctan2(v[:,2],v[:,0]); fib=.5+.5*np.sin(az*23)*np.sin(az*37+1)
        c=np.tile(hexa('#f7f4f6'),(len(v),1)); ir=mist(iris*.6,np.minimum(iris*2.3+.02,1),passo(-.8,.9,-v[:,2]*4)*.8+.25*fib)
        c=mist(c,iris*.12,passo(33.5,32,ang)); c=mist(c,ir,passo(30,28,ang)); c=mist(c,hexa('#07030e'),passo(15.5,14,ang))
        ab,bx,inc=s.lid; olha=math.radians(2+ (4 if ab<12 else 0))
        for m in(-1,1):
            o=objeto(v*RO,f,c,s.M['olho'],s.raiz); o.location=(m*OLHO[0],OLHO[1],OLHO[2]); o.rotation_euler=Euler((olha,0,math.radians(-m*3-s.q.get('g',-3)*1.6)))
            for (dx,dz,r) in((-.085,.085,.030),(.07,-.075,.014)):
                y=-math.sqrt(RO*RO-dx*dx-dz*dz); 
                if ab<18 and dz>0: dz=.03; y=-math.sqrt(RO*RO-dx*dx-dz*dz)
                b=objeto(v*np.array([r,r*.35,r]),f,None,s.M['luz'],s.raiz); b.location=(m*OLHO[0]+dx,OLHO[1]+y-.002,OLHO[2]+dz)
            # linha dos cílios
            L=Vol((m*OLHO[0]-.42,-1.12,-.3),(m*OLHO[0]+.42,-.5,.45),.010); i=math.radians(inc)*m; a=math.radians(ab); R=RO+.030; ph=np.radians(np.linspace(-80,80,19)); pts=np.stack([np.sin(ph)*R,-np.cos(ph)*math.cos(a)*R,np.cos(ph)*math.sin(a)*R],1); X=pts[:,0]*math.cos(i)+pts[:,2]*math.sin(i); Z=-pts[:,0]*math.sin(i)+pts[:,2]*math.cos(i); pts=np.stack([X+m*OLHO[0],pts[:,1]+OLHO[1],Z+OLHO[2]],1)
            g=.024 if s.fem else .012; L.fio(pts,g*np.cos(ph*.95)**.6,.01)
            if s.fem:
                for k,am in((2,1.),(4,.85),(6,.6)) if m<0 else ((16,1.),(14,.85),(12,.6)): e=pts[k]; L.fio([e,e+np.array([m*.05*am,-.03,.03]),e+np.array([m*.085*am,-.03,.085*am])],[.016,.011,.003],.01)
            s.bota(L,hexa('#170b1c'),'fosco')
    def sobrancelha(s):
        t=s.q.get('s','reta'); c=hexa(s.q.get('sc',s.q.get('h','#2a1838')))
        for m in(-1,1):
            k='alta' if t=='ironica' and m>0 else 'reta' if t=='ironica' else t
            zi,zm,ze,g={'reta':(.36,.41,.35,.050),'brava':(.27,.40,.42,.055),'alta':(.42,.51,.40,.046),'grossa':(.33,.41,.35,.072)}[k]
            if s.fem: g*=.72
            x=np.linspace(.13,.62,12); u=(x-.13)/.49; z=(1-u)**2*zi+2*u*(1-u)*(zm+.05)+u*u*ze; r=g*(np.minimum(1,.55+u*3))*(1-u**3*.8)
            V=Vol((-.75 if m<0 else .05,-1.2,.1),(-.05 if m<0 else .75,-.3,.72),.011); P=s.noRosto(m*x,z,.005)
            for j in range(-1,2): V.fio(P+np.array([0,.012*abs(j),j*g*.45]),r*.62,.012)
            for j in range(9): # fios
                a=j; b=min(j+3,11); V.fio([P[a]+(0,-.012,-g*.5+.02*(j%3)),P[b]+(0,-.02,g*(.35+.12*(j%3)))],[.016,.004],.008)
            s.bota(V,lambda v:np.tile(c,(len(v),1)),'cab')
    # ---- cabelo
    def novo_cab(s,lo=(-1.75,-1.45,-2.1),hi=(1.75,1.7,2.0)): return Vol(lo,hi,.021)
    def touca(s,V,g=.06,cor=True):
        """camada de base colada ao couro"""
        e=V.elip((0,.06,.24),(.88+g,.96+g,.90+g)); X,Y,Z=np.broadcast_arrays(V.X,V.Y,V.Z); lin=.60-.30*passo(.30,.72,np.abs(V.X))-1.05*passo(-.35,.35,V.Y); V.u(np.maximum(e,(lin-V.Z)*.75))
    def pt(s,az,el,g=0.): # ponto na cabeça: az 0=frente, + p/ direita da imagem; el 90=topo
        a,e=math.radians(az),math.radians(el); return np.array([math.sin(a)*math.cos(e)*(.88+g),.06-math.cos(a)*math.cos(e)*(.96+g),.24+math.sin(e)*(.90+g)])
    def caida(s,V,azs,comp,vol=.10,r=.13,onda=0.,parte=0.,ponta=.25,abre=0.,frente=True):
        """mechas que saem do repartido e caem em volta da cabeça"""
        for i,az in enumerate(azs):
            j=s.rng.normal(0,1,4); pts=[]; top=s.pt(az,84,vol); top[0]+=parte*.6; el=78; P=[top]
            for el in (62,42,22,4): P.append(s.pt(az+j[0]*2,el,vol+.02*j[1]*.5+(.03 if el<30 else 0)))
            z=P[-1][2]; b=P[-1].copy(); n=6
            for k in range(1,n+1):
                f=k/n; b2=b.copy(); b2[2]=z-comp*f*(1+.05*j[2]); d=np.array([math.sin(math.radians(az)),-math.cos(math.radians(az)),0]); b2+=d*(abre*f-.10*math.sin(f*3)*(0 if abre else 1)); b2+=np.array([d[1],-d[0],0])*onda*math.sin(f*9+i*1.3)+d*onda*.7*math.cos(f*9+i*1.3); P.append(b2)
            R=np.interp(np.linspace(0,1,len(P)),[0,.25,.7,1],[r*.75,r,r*.92,r*ponta]); s_c=.5+.5*math.sin(i*2.4)
            V.fio(P,R,.022,s_c,False) if 0 else V.fio(np.array(P)[[0,2,4,6,8,10]] if len(P)>10 else P,R[[0,2,4,6,8,10]] if len(P)>10 else R,.022,s_c)
    def cabelo(s):
        t=s.q.get('cab',''); 
        if not t or t=='raspado' or 'cap' in s.q: return
        V=s.novo_cab(); W=None; R=s.rng; chapeu=any(a in s.a for a in('bone','bone_tras','bandana','cartola'))
        def mecha(P,r0,pt=.15,k=.035,V=V): n=len(P); V.fio(P,np.interp(np.linspace(0,1,n),[0,.35,.75,1],[r0*.8,r0,r0*.72,r0*pt]),k*.7,R.random())
        def arco(a,b,alt,n=7): a=np.array(a,float); b=np.array(b,float); return [a+(b-a)*u+np.array(alt)*4*u*(1-u) for u in np.linspace(0,1,n)]
        if t in('curto','topete','grisalho'):
            s.touca(V,.05)
            for az in np.arange(-172,180,15):  # lados e nuca penteados para trás/baixo
                if abs(az)<58: continue
                for el in(8,30,50): p=s.pt(az,el+12,.07); sg=np.sign(az); mecha([p,s.pt(az+sg*9,el+2,.09),s.pt(az+sg*18,el-12,.05)],.10,.2)
        if t=='curto' and not chapeu:
            for x in np.linspace(-.62,.62,9):
                for y0,h in((-.62,.17),(-.25,.2),(.15,.17),(.5,.1)):
                    e=.24+.9*math.sqrt(max(0,1-(x/.92)**2-((y0-.06)/1.0)**2)); j=R.normal(0,.03,2); mecha([(x,y0+.15,e-.04),(x*1.02+j[0],y0-.02,e+h*.7),(x*1.05+.10+j[0],y0-.2,e+h+j[1])],.135,.2)
        if t=='topete':
            for k,y0 in enumerate((.55,.25,-.05,-.32)):
                for x in np.linspace(-.6,.6,8): e=.24+.92*math.sqrt(max(0,1-(x/.92)**2-((y0-.06)/1.02)**2)); mecha([(x,y0+.0,e-.05),(x*1.02,y0+.05,e+.14),(x*1.06+.08,y0+.36,e+.13),(x*1.05+.12,y0+.62,e-.12)],.14,.2)
            for i,x in enumerate(np.linspace(-.60,.58,16)): # topete da frente: sobe e joga para o lado
                h=.26+.13*math.sin(i*1.3+1)-.22*(x+.05)**2; mecha([(x*.95,-.50,.82-abs(x)*.3),(x-.08,-.86,.96-abs(x)*.22),(x-.04,-.93,1.06+h*.7-abs(x)*.12),(x+.20,-.66,1.12+h),(x+.50,-.22,1.02+h*.75),(x+.68,.12,.98+h*.2)],.10,.06,.022)
        if t=='afro':
            pts=[]; n=230
            for i in range(n):
                y=1-2*(i+.5)/n; a=i*2.399963; d=np.array([math.cos(a)*math.sqrt(1-y*y),math.sin(a)*math.sqrt(1-y*y),y]); p=np.array([0,.22,.42])+d*np.array([1.16,1.02,1.02])*(1+.05*math.sin(i*7.1))
                if p[1]<-.42 and p[2]<.62+.12*math.cos(p[0]*3): continue
                if p[2]<-.45 or (abs(p[0])<.86 and p[1]<-.55 and p[2]<.70): continue
                pts.append(p)
            V.u(np.maximum(V.elip((0,.22,.42),(1.10,.98,.98)),(.58-.95*passo(-.5,.0,V.Y)-V.Z)*.8))
            for p in pts: V.fio([p,p+R.normal(0,.05,3)],[.17,.15],.035,R.random())
            for i in range(420): # cachinhos
                p=pts[i%len(pts)]+R.normal(0,.10,3); c=np.array([0,.22,.42]); u=(p-c)/np.linalg.norm(p-c); q=c+u*np.array([1.31,1.17,1.17]); 
                if q[1]<-.45 and q[2]<.66: continue
                V.fio([q,q+R.normal(0,.05,3)],[.062,.05],.018,R.random())
        if t in('longo','onda','chanel'):
            comp,vol,on,ab={'longo':(1.75,.13,.04,.12),'onda':(1.05,.15,.07,.22),'chanel':(.62,.14,0,.07)}[t]
            s.touca(V,.06); az=[a for a in np.arange(-176,180,5 if t!='chanel' else 6) if abs(a)>58]; s.caida(V,az,comp,vol,  .088 if t!='chanel' else .088,on,0,.3 if t!='chanel' else .75,ab)
            if t=='chanel': # franja reta
                for x in np.linspace(-.66,.66,17): e=1.12-.30*x*x; mecha([(x*.35,-.1,1.22),(x*.75,-.62,e-.02),(x*.98,-.97+.35*x*x,.80-.1*abs(x)),(x*1.03,-1.02+.42*x*x,.47-.05*abs(x))],.085,.7,.025)
            else:
                for i,x in enumerate(np.linspace(0,1,17)): # risca de lado, franja varrendo a testa
                    mecha([(-.30+.05*x,-.30-.05*i*.3,1.17),(-.05+.45*x,-.80+.10*x,1.02-.06*x),(.32+.40*x,-.86+.28*x,.74+.02*x),(.66+.24*x,-.60+.35*x,.36+.05*x),(.84+.14*x,-.36+.40*x,-.10)],.088,.35)
                for i,x in enumerate(np.linspace(0,1,11)): mecha([(-.34,-.28+.1*x,1.17),(-.60-.05*x,-.62+.16*x,.88),(-.84-.05*x,-.40+.2*x,.42),(-.93-.03*x,-.26+.2*x,-.10)],.085,.35)
        if t in('rabo','trancas'):
            s.touca(V,.055)
            for i,x in enumerate(np.linspace(-.80,.80,15 if t=='rabo' else 11)): # tudo puxado para trás
                q=[]
                for y in(-.80+.62*abs(x)**2.2,-.45,-.05,.35,.70):
                    y=max(y,-.80+.62*abs(x)**2.2); xx=x*(1-.28*max(y,0)); e=math.sqrt(max(.02,1-(xx/.93)**2-((y-.06)/1.01)**2)); q.append((xx,y,max(.24+.96*e,.62-.5*max(0,abs(x)-.5))))
                if t=='rabo': q[-1]=(x*.25,.68,1.0); mecha(q,.085,.7,.02)
                else:
                    V.fio(q,[.05,.075,.075,.075,.06],.012,R.random())
                    for w in np.linspace(.05,.95,17): g=w*4; a=int(g); p=np.array(q[a])+(np.array(q[min(a+1,4)])-np.array(q[a]))*(g-a); u=p-np.array([0,.06,.24]); u/=np.linalg.norm(u); V.fio([p+u*.03+(.028*(-1)**int(w*18.9),-.03,0),p+u*.03+(-.028*(-1)**int(w*18.9),.03,0)],[.045,.045],.012,R.random())
            for az in np.arange(100,261,14.): mecha([s.pt(az,-14,.05),s.pt(az,22,.08),(math.sin(math.radians(az))*.4,.86,.72)],.13,.6)
        if t=='rabo':
            for i in range(16): j=R.normal(0,.07,3); mecha([(.12,.74,1.02),(.45+j[0]*.4,.98,1.30+j[1]),(1.0+j[0],.98,1.0+j[1]),(1.24+j[0],.92,.35+j[1]),(1.16+j[0],.84,-.35+j[1]),(1.0+j[0]*2,.8,-.95+j[1]*2.5)],.15,.1)
            W=Vol((-.2,.4,.7),(.6,1.2,1.45),.018); W.u(W.caps((.10,.74,1.03),(.26,.82,1.15),.19,.19)); s.bota(W,s.c1,'fosco')
        if t=='trancas':
            for m in(-1,1):
                for i in range(9):
                    z=.02-i*.20; x=m*(.98+.05*math.sin(i*.5)); y=.0-.03*i
                    for k in(-1,1): V.fio([(x+k*.085,y-.02,z+.11),(x+k*.02,y-.09,z),(x-k*.05,y-.03,z-.11)],[.07,.10,.06],.02,.5+.4*k)
                V.fio([(m*.80,.1,.42),(m*.96,.02,.1)],[.14,.12],.03,.5)
                B=Vol((m*1.02-.25,-.55,-1.85),(m*1.02+.25,.05,-1.45),.014); B.u(B.elip((m*1.01,-.28,-1.66),(.13,.13,.09))); s.bota(B,None if 0 else hexa('#ffb629'),'ouro')
        if t=='moicano':
            for i,y in enumerate(np.linspace(-.72,.85,9)):
                e=.24+.93*math.sqrt(max(0,1-((y-.06)/1.0)**2)); d=np.array([0,(y-.0)*.55,1.]); d/=np.linalg.norm(d)
                for x in(-.13,0,.13): j=R.normal(0,.04,2); b=np.array([x,y,e-.08]); mecha([b,b+d*.3+(x*.2,0,0),b+d*(.62+.1*math.sin(i*2))+(x*.1+j[0],.1+j[1],0)],.15,.08)
        if t=='espeto':
            s.touca(V,.06)
            for i in range(84):
                y=1-1.25*(i+.5)/84; a=i*2.399963; r=math.sqrt(max(0,1-y*y)); d=np.array([math.cos(a)*r,math.sin(a)*r,y]); p=np.array([0,.06,.24])+d*np.array([.90,.98,.92])
                if p[1]<-.35 and p[2]<.66: continue
                if p[2]<-.2 and p[1]<.1: continue
                L=.46+.22*R.random(); u=d+np.array([0,0,.35]); u/=np.linalg.norm(u); mecha([p-d*.05,p+d*L*.45+(0,0,.03),p+u*L*1.1+(.06,.04,0)],.19,.03)
            for i,x in enumerate(np.linspace(-.62,.62,8)): mecha([(x,-.62,.90-abs(x)*.25),(x*1.1,-.98,.80-abs(x)*.12),(x*1.12+(-1)**i*.05,-1.03+abs(x)*.35,.50-.10*(i%2))],.125,.05)
        if chapeu: # nada de cabelo atravessando o chapéu
            cz=.42; V.corta(np.minimum((V.Z-cz-.02)*1.,V.elip((0,.06,.24),(.95,1.03,.97))),.03)
        s.poe_cab(V)
    def poe_cab(s,V,base=None):
        b=s.hc if base is None else base
        def cor(v):
            i=V.dono(v); sem=np.array([.5 if x[1] is None else x[1] for x in V.sem]+[.5]); u=sem[np.clip(i,-1,len(V.sem)-1)]; lum=.72+.62*u; c=b*lum[:,None]; ang=np.arctan2(v[:,0],v[:,1]-.1); c=c*(1+.16*np.sin(ang*70+v[:,2]*3+u*9)*np.sin(ang*31+u*5))[:,None]
            c=mist(c,np.minimum(b*1.7+.03,1),.35*passo(.6,1.5,v[:,2])); return mist(c,b*.55,.5*passo(-.2,-1.4,v[:,2]))
        s.bota(V,cor,'cab')
    # ---- acessórios
    def domo(s,g,cz,cor,m='fosco',inc=0.):
        V=Vol((-1.2,-1.3,.0),(1.2,1.3,1.5),.02); e=V.elip((0,.06,.24),(.88+g,.96+g,.90+g)); V.u(smax(e,cz+inc*V.Y-V.Z,.05)); return V
    def tubo(s,P,r,cor,m,h=.012,k=.01,cabeca=True):
        P=np.array(P,float); r=np.ones(len(P))*r; mg=r.max()+.06; V=Vol(P.min(0)-mg,P.max(0)+mg,h); V.fio(P,r,k); return s.bota(V,cor,m,cabeca)
    def anel(s,c,R,r,cor,m,n=40,ax='y',h=.012):
        a=np.linspace(0,2*np.pi,n); z=np.zeros(n); P={'y':np.stack([np.cos(a)*R,z,np.sin(a)*R],1),'z':np.stack([np.cos(a)*R,np.sin(a)*R,z],1),'x':np.stack([z,np.cos(a)*R,np.sin(a)*R],1)}[ax]+np.array(c); return s.tubo(P,r,cor,m,h)
    def acessorios(s):
        a=s.a; c1,c2=s.c1,s.c2; PRE=hexa('#170f26')
        if 'bone' in a or 'bone_tras' in a:
            tr='bone_tras' in a; V=s.domo(.115,.40,c1,inc=-.10 if not tr else .0)
            costura=lambda v:mist(np.tile(c1,(len(v),1)),c1*.55,np.maximum.reduce([passo(.018,.006,np.abs(np.sin(np.arctan2(v[:,0],v[:,1]-.06)*3))*np.hypot(v[:,0],v[:,1]-.06)/3)])*(v[:,2]>.5))
            V.u(V.bola((0,.06,1.27),.06),.02); s.bota(V,costura,'fosco')
            B=Vol((-1.05,-1.95,.1),(1.05,1.95,.9),.018); m=1 if tr else -1; cy=m*.72; zz=.42 if tr else .46+0*B.Y
            q=(((B.X)/.80)**2+((B.Y-cy)/.86)**2)**.5-1; sup=B.Z-(zz-.16*(B.X/.8)**2-.12*np.abs(B.Y-cy)); d=np.maximum(np.maximum(q*.78,np.abs(sup)-.035),-(m*B.Y-.62)); B.u(d); B.d=B.d-.012; s.bota(B,c2 if not tr else c1*.8,'fosco')
            if not tr:
                E=Vol((-.4,-1.4,.45),(.4,-.5,1.25),.013); n=np.array([0,-.80,.60]); c=np.array([0,-.80,.86]); u=(E.X)*0+(E.Y-c[1])*n[1]+(E.Z-c[2])*n[2]; rr=np.sqrt((E.X-c[0])**2+(E.Y-c[1])**2+(E.Z-c[2])**2-np.minimum(u*u,(E.X-c[0])**2+(E.Y-c[1])**2+(E.Z-c[2])**2)); E.u(np.maximum(rr-.24,np.abs(u)-.06)); E.d-=.01
                tv=np.array([0,.60,.80]); s.bota(E,lambda v:mist(np.tile(hexa('#fff6e6'),(len(v),1)),PRE,passo(.030,.018,np.abs(np.hypot(v[:,0]/.62,((v-c)@tv))-.115))),'fosco')
            else:
                E=Vol((-.4,-1.3,.35),(.4,-.6,.85),.014); E.u(np.maximum(E.elip((0,-.62,.40),(.30,.52,.27)),.40-E.Z)); s.bota(E,s.pele,'pele')
        if 'bandana' in a:
            V=s.domo(.10,.42,c2,inc=-.04)
            R=np.random.default_rng(2); D=[s.pt(az,el,.10) for az in range(-80,90,26) for el in (24,44,64)]
            def cor(v):
                c=np.tile(c2,(len(v),1)); br=hexa('#fff6e6')
                for i,p in enumerate(D): r=np.linalg.norm(v-p-np.array([.06*(i%3),0,0]),axis=1); c=mist(c,br,passo(.075,.062,r)); c=mist(c,c1,passo(.034,.026,r))
                return mist(c,c1,passo(.055,.045,np.abs(v[:,2]-.49+.04*v[:,1])))
            s.bota(V,cor,'fosco'); K=Vol((.5,-.2,-.1),(1.7,.9,.9),.018); K.u(K.bola((.92,.36,.42),.13)); 
            for P in([(.95,.36,.42),(1.2,.34,.36),(1.42,.3,.12)],[(.95,.36,.40),(1.12,.4,.2),(1.2,.36,-.06)]): K.fio(P,[.08,.13,.05],.04)
            s.bota(K,c2,'fosco')
        if 'coroa' in a:
            V=Vol((-1.0,-1.1,.6),(1.0,1.1,1.75),.014); r=np.sqrt((V.X/.74)**2+((V.Y-.05)/.80)**2)*.77; an=np.arctan2(V.X,-(V.Y-.05)); al=1.12+.40*(np.abs(((an/(2*np.pi)*8+.5)%1)-.5)*-2+1)**1.3; d=np.maximum(np.maximum(np.abs(r-.75-(V.Z-.85)*.10)-.035,V.Z-al),.80-V.Z); V.u(d); V.d-=.012; V.u(np.maximum(np.abs(r-.765)-.055,np.abs(V.Z-.86)-.06),.02); s.bota(V,None if 0 else hexa('#ffb629'),'ouro')
            for i,k in enumerate(range(-3,4)):
                t=k*2*np.pi/8; p=np.array([math.sin(t)*.79,.05-math.cos(t)*.85,1.05]); J=Vol(p-.13,p+.13,.011); J.u(J.bola(p,.066)); s.bota(J,hexa(['#ff2f5a','#17d4c2','#8a3ffc'][i%3]),'brilho'); p2=np.array([math.sin(t)*.83,.05-math.cos(t)*.90,1.53]); J=Vol(p2-.13,p2+.13,.012); J.u(J.bola(p2,.065)); s.bota(J,None if 0 else hexa('#ffb629'),'ouro')
        if 'cartola' in a:
            V=Vol((-1.4,-1.5,.35),(1.4,1.6,1.95),.02); r=np.sqrt(V.X**2+((V.Y-.05)/1.06)**2); V.u(np.maximum(r-(.80+.12*(V.Z-.9)**2),np.maximum(V.Z-1.72,.5-V.Z))); V.d-=.03; b=np.maximum(r-1.24,np.abs(V.Z-(.60+.16*(np.abs(V.X)/1.2)**3))-.02); V.u(b-.02,.06); s.bota(V,lambda v:mist(np.tile(hexa('#1c1430'),(len(v),1)),c2,((v[:,2]>.72)&(v[:,2]<.94)&(np.hypot(v[:,0],v[:,1])<1.0))*1.),'fosco')
        if 'fone' in a:
            t=np.linspace(-1.35,1.35,24); s.tubo(np.stack([np.sin(t)*1.10,np.full(24,.05),.18+np.cos(t)*1.13],1),.075,c1,'brilho')
            for m in(-1,1):
                V=Vol((m*1.05-.35,-.5,-.55),(m*1.05+.35,.6,.5),.016); r=np.sqrt(((V.Y-.05)/.9)**2+(V.Z+.03)**2); V.u(np.maximum(r-.33,np.abs(V.X-m*1.02)-.10)); V.d-=.03; s.bota(V,lambda v:mist(np.tile(c1,(len(v),1)),PRE,(np.abs(v[:,0])<.98)*1.),'brilho')
                s.anel((m*1.155,.05,-.03),.2,.025,hexa('#fff6e6'),'brilho',ax='x')
            s.tubo([(-1.08,-.1,-.25),(-1.05,-.5,-.48),(-.75,-.9,-.60),(-.42,-1.02,-.62)],.03,PRE,'brilho'); E=Vol((-.6,-1.25,-.8),(-.2,-.85,-.45),.012); E.u(E.elip((-.38,-1.04,-.62),(.11,.075,.075))); s.bota(E,PRE,'fosco')
        if 'goggle' in a:
            V=Vol((-1.15,-1.35,.3),(1.15,1.2,1.05),.018); e=V.elip((0,.06,.24),(1.0,1.08,1.02)); V.u(np.maximum(np.abs(e)-.03,np.abs(V.Z-.70)-.10)); s.bota(V,PRE,'fosco')
            for m in(-1,1):
                c=np.array([m*.33,-.93,.74]); V=Vol(c-.45,c+.45,.014); r=np.sqrt(((V.X-c[0])/1.12)**2+(V.Z-c[2])**2); y=V.Y-c[1]-.35*(np.abs(V.X)-.3); V.u(np.maximum(np.abs(r-.24)-.04,np.abs(y)-.13)); V.d-=.02; s.bota(V,c2,'brilho'); L=Vol(c-.4,c+.4,.014); r=np.sqrt(((L.X-c[0])/1.12)**2+(L.Z-c[2])**2); y=L.Y-c[1]-.35*(np.abs(L.X)-.3)-.6*(r**2); L.u(np.maximum(r-.24,np.abs(y+.06)-.02)); s.bota(L,lambda v:mist(np.tile(hexa('#1fb6ff'),(len(v),1)),hexa('#ff4b8b'),passo(.55,.95,v[:,2])),'brilho')
        if 'oculos' in a:
            for m in(-1,1):
                V=Vol((m*.40-.42,-1.25,-.35),(m*.40+.42,-.45,.40),.013); u=(V.X-m*.40)*m; z=V.Z-.03; q=(np.abs(u/.33)**3+np.abs((z+.02)/(.25-.05*u))**3)**(1/3)-1; y=V.Y-(-1.03+.34*(np.abs(V.X)-.2)**2+.15*np.abs(V.X)); V.u(np.maximum(q*.24,np.abs(y)-.012)); V.d-=.012; s.bota(V,lambda v:mist(np.tile(hexa('#1a0b2e'),(len(v),1)),hexa('#ff7a1f'),passo(.02,-.25,v[:,2])*.75),'brilho')
                F_=Vol((m*.40-.45,-1.25,-.38),(m*.40+.45,-.45,.45),.013); u=(F_.X-m*.40)*m; z=F_.Z-.03; q=(np.abs(u/.33)**3+np.abs((z+.02)/(.25-.05*u))**3)**(1/3)-1; y=F_.Y-(-1.03+.34*(np.abs(F_.X)-.2)**2+.15*np.abs(F_.X)); F_.u(np.maximum(np.abs(q*.24)-.018,np.abs(y)-.028)); F_.d-=.008; s.bota(F_,c1,'ouro')
                s.tubo([(m*.73,-.84,.10),(m*.92,-.5,.09),(m*.98,0,.04)],.024,c1,'ouro')
            s.tubo([(-.10,-1.02,.12),(0,-1.06,.15),(.10,-1.02,.12)],.024,c1,'ouro')
        if 'redondo_oc' in a or 'monoculo' in a:
            for m in((-1,1) if 'redondo_oc' in a else (1,)):
                c=(m*.37,-1.0,.03); s.anel(c,.30,.030 if 'redondo_oc' in a else .036,PRE,'brilho' if 'redondo_oc' in a else 'ouro'); v,f=esfera(60); o=objeto(v*np.array([.29,.012,.29]),f,None,s.M['lente'],s.raiz); o.location=c
                if 'redondo_oc' in a: s.tubo([(m*.67,-.98,.08),(m*.90,-.6,.08),(m*.96,-.05,.05)],.024,PRE,'brilho')
            if 'redondo_oc' in a: s.tubo([(-.08,-1.02,.06),(0,-1.07,.10),(.08,-1.02,.06)],.026,PRE,'brilho')
            else: s.tubo([(.66,-.98,-.05),(.80,-.92,-.5),(.72,-.95,-1.0),(.5,-1.0,-1.35)],.014,PRE,'ouro')
        for t in('bigode','bigodao'):
            if t in a:
                V=Vol((-.95,-1.4,-1.0),(.95,-.3,.1),.014); lg=t=='bigodao'
                for m in(-1,1):
                    for k in range(9):
                        u=k/8; b=np.array([m*(.03+.05*u),0,-.335-.03*u]); x=np.array([.04,.16,.32,.46 if not lg else .44,.60 if not lg else .50]); z=np.array([-.335,-.355-.05*u,-.40-.09*u,-.41-.10*u+(0 if not lg else -.16),(-.30-.05*u) if not lg else -.74+.04*u]); y=s.surf(m*np.minimum(x,.5),np.full(5,-.40))-np.array([.05,.09,.09,.06,.05])-.02*math.sin(k*2); V.fio(np.stack([m*x,y,z],1),[.05,.075,.07,.05,.008 if not lg else .03],.018,R_(k))
                s.poe_cab(V)
        if 'barba' in a:
            V=Vol((-1.15,-1.35,-1.35),(1.15,.45,.25),.018); X,Y,Z=np.meshgrid(*V.ax,indexing='ij'); d=map_coordinates(s.H.d,[(X-s.H.lo[0])/s.H.h,(Y-s.H.lo[1])/s.H.h,(Z-s.H.lo[2])/s.H.h],order=1,mode='nearest').astype(F)
            lim=np.maximum(Z-(-.30+.55*np.maximum(np.abs(X)-.42,0)),Y-.05); V.u(smax(smax(d-.075*passo(.02,-.16,lim)+.01,lim,.05),-(Z+1.08),.05))
            for i in range(150):
                x=s.rng.uniform(-.78,.78); z=s.rng.uniform(-.86,-.36); y=float(s.surf(x,z)[0]); 
                if y>.0 or (abs(x)<.30 and z>-.42) : continue
                p=np.array([x,y,z]); V.fio([p+(0,.02,.05),p+(x*.08,-.05,-.08),p+(x*.12,-.05,-.24-.10*(1-abs(x)))],[.06,.07,.012],.02,s.rng.random())
            b=np.maximum(s.f2d(V.X,V.Z)-.05,V.Y+.4) if s.ba else np.maximum(np.maximum(np.abs(V.Z-s.zm+.01)-.075,np.abs(V.X)-.23),V.Y+.4); V.tira(b,.03)
            for m in(-1,1):
                for k in range(6): u=k/5; x=np.array([.03,.15,.30,.42]); z=np.array([-.35,-.36-.03*u,-.41-.05*u,-.55-.05*u]); V.fio(np.stack([m*x,s.surf(m*x,z)-.05,z],1),[.045,.06,.06,.03],.02,R_(k))
            s.poe_cab(V)
        if 'cavanha' in a:
            V=Vol((-.4,-1.2,-1.25),(.4,-.3,-.5),.013)
            for i in range(26): x=s.rng.uniform(-.15,.15); z=s.rng.uniform(-.88,-.66); p=np.array([x,float(s.surf(x,z)[0]),z]); V.fio([p+(0,.02,.03),p+(0,-.05,-.06),p+(-x*.5,-.03,-.20)],[.04,.05,.008],.02,s.rng.random())
            s.poe_cab(V)
        if 'curativo' in a:
            x=np.linspace(.40,.68,8); P=s.noRosto(x,-.23+(x-.5)*.25,.004); s.tubo(P,.045,hexa('#f3c9a0'),'fosco'); s.tubo(P[3:5]+(0,-.012,0),.040,hexa('#fff1dc'),'fosco')
        if 'brinco' in a:
            for m in(-1,1): s.anel((m*.95,-.02,-.36),.11,.024,hexa('#ffb629'),'ouro',ax='y')
    # ---- capacete
    def capacete(s):
        V=Vol((-1.45,-1.6,-1.35),(1.45,1.5,1.5),.02); c1,c2=s.c1,s.c2
        V.u(V.elip((0,.05,.12),(1.12,1.24,1.16))); V.u(V.elip((0,-.32,-.52),(.86,.98,.62)),.3); V.corta(-.98-V.Z,.08); vis=np.maximum(np.maximum(V.Z-.42,-.20-V.Z),V.Y-.10); V.tira(vis-.02,.05)
        V.u(np.maximum(np.maximum(np.abs(V.X)-.30,np.abs(V.Z+.66)-.09),V.Y+.6)*0+9)
        for z in(-.52,-.64,-.76): V.tira(np.maximum(np.maximum(np.abs(V.Z-z)-.022,np.abs(V.X)-.32),V.Y+1.0),.02)
        def cor(v):
            x,y,z=v.T; c=np.tile(c1,(len(v),1)); c=mist(c,c2,((np.abs(x)<.26)&(z>.40))*1.); c=mist(c,hexa('#170f26'),((np.abs(np.abs(x)-.29)<.03)&(z>.40))*1.); c=mist(c,c2,(np.abs(x)>.55+.5*(z+.6))*(z<-.25)*(y<.6)*1.); return mist(c,hexa('#170f26'),((np.abs(z+.64)<.19)&(np.abs(x)<.36)&(y<-.8))*.0)
        s.bota(V,cor,'brilho')
        L=Vol((-1.45,-1.6,-.5),(1.45,.6,.7),.018); e=L.elip((0,.05,.12),(1.135,1.255,1.175)); e2=L.elip((0,-.32,-.52),(.875,.995,.635)); L.u(np.maximum(np.abs(smin(e,e2,.3))-.018,np.maximum(np.maximum(L.Z-.40,-.18-L.Z),L.Y-.12))); s.bota(L,lambda v:mist(np.tile(hexa('#1b0f3d'),(len(v),1)),hexa('#19d8c6'),passo(.0,.45,v[:,2])*.55+.0),'brilho')
        for m in(-1,1): J=Vol((m*1.12-.2,-.1,-.1),(m*1.12+.2,.35,.35),.013); J.u(np.maximum(np.sqrt((J.Y-.12)**2+(J.Z-.12)**2)-.11,np.abs(J.X-m*1.1)-.06)); J.d-=.015; s.bota(J,hexa('#dfe4f2'),'metal')
        N=Vol((-.7,-.6,-1.9),(.7,.8,-.8),.02); N.u(N.caps((0,.14,-.8),(0,.2,-1.8),.46,.5)); s.bota(N,hexa('#170f26'),'fosco')
    # ---- macacão
    def corpo(s):
        c1,c2=s.c1,s.c2; f=s.fem; V=Vol((-1.9,-.9,-2.75),(1.9,1.0,-.95),.0135); lg=1.18 if f else 1.42
        V.u(V.elip((0,.16,-2.35),(lg*.86,.66,.95))); 
        for m in(-1,1): V.u(V.caps((m*.42,.16,-1.50),(m*(lg-.12),.18,-1.98),.27 if f else .33,.32 if f else .40),.30); V.u(V.caps((m*(lg-.10),.18,-2.0),(m*(lg+.14),.12,-3.0),.32 if f else .40,.30),.15)
        V.u(V.caps((0,.17,-1.2),(0,.17,-1.7),.44 if f else .53,.62),.18)
        V.tira(V.caps((0,.10,-.9),(0,.17,-1.6),.40 if f else .48,.40 if f else .50),.03); V.corta(V.Z-(-1.20+.18*V.Y),.05)
        X,Y,Z=V.X,V.Y,V.Z
        V.tira(np.maximum(np.abs(X)-.012,np.maximum(Y+.15,Z+1.15)),.02)
        br=hexa('#fff6e6'); PRE=hexa('#170f26'); mo=s.q.get('m',0); R=np.random.default_rng(3)
        def cor(v):
            x,y,z=v.T; c=np.tile(c1,(len(v),1)); ax=np.abs(x); vi=PRE if c2.mean()>.25 else br
            if mo==0:
                u=ax-.80-.28*(-z-1.7); c=mist(c,c2,passo(.17,.16,np.abs(u))); c=mist(c,vi,passo(.030,.022,np.abs(np.abs(u)-.20)))
            elif mo==1:
                u=z+2.02+.42*ax; c=mist(c,c2,passo(.15,.14,np.abs(u))); c=mist(c,vi,passo(.028,.02,np.abs(np.abs(u)-.19)))
            else: c=mist(c,c2,passo(-.01,.01,-x+.0)); 
            c=mist(c,c2 if mo!=2 else c1*.6+.05,passo(-1.36,-1.33,z)*(y<.9)*.95)
            for (px,pz,pw,ph,co) in((.52,-1.80,.20,.085,br),(-.50,-1.84,.15,.11,br),(-.50,-1.84,.07,.05,c1 if mo!=2 else s.c1)): c=mist(c,co,passo(.008,-.008,np.maximum(np.abs(x-px)-pw,np.abs(z-pz+.12*(x-px))-ph))*(y<-.05))
            for k in range(5): c=mist(c,PRE,((np.abs(x-.40-k*.06)<.020)&(np.abs(z+1.80+.12*(x-.52))<.045-.012*(k%2))&(y<-.05))*1.)
            return c
        s.bota(V,cor,'suit',False); s.tubo([(0,-.36,-1.42),(0,-.44,-1.6),(0,-.50,-1.9),(0,-.53,-2.4)],.020,None if 0 else PRE,'metal',cabeca=False)
        P=Vol((-.08,-.62,-1.66),(.08,-.40,-1.46),.008); P.u(np.maximum(np.maximum(np.abs(P.X)-.028,np.abs(P.Z+1.56)-.055),np.abs(P.Y+.485)-.012)); P.d-=.008; s.bota(P,PRE,'metal',False)
        a=np.linspace(0,2*np.pi,40); r=.47 if f else .56; s.tubo(np.stack([np.sin(a)*r,.17-np.cos(a)*r*1.02,-1.25+.18*(.17-np.cos(a)*r)],1),.04,c2 if mo!=2 else PRE,'suit',h=.016,cabeca=False)
        if not s.q.get('cap'): # gola preta à prova de fogo
            N=Vol((-.75,-.7,-1.9),(.75,.95,-.95),.02); r1=.36 if f else .455; N.u(N.caps((0,.13,-1.0),(0,.2,-1.9),r1,r1+.06)); N.corta(N.Z-(-1.10+.2*N.Y),.05); s.bota(N,br*.85 if s.pele.mean()<.3 or mo==2 else PRE,'suit',False)
    def faz(s):
        s.corpo()
        if s.q.get('cap'): s.capacete(); return
        s.rosto(); s.sobrancelha(); s.cabelo(); s.acessorios()
def R_(k): return .5+.5*math.sin(k*2.7)

def contorno(arq,larg,gama=1.,sat=1.):
    """traço de tinta em volta da figura, para casar com a interface de quadrinho"""
    from skimage import io; from scipy.ndimage import distance_transform_edt as dt
    im=io.imread(arq).astype(float)/255; a=im[...,3]; dn=dt(a<.5); b=np.clip(larg+.5-dn,0,1); b[a>.5]=1; ink=np.array([26,15,46])/255; o=np.zeros_like(im); al=np.maximum(a,b); o[...,:3]=(im[...,:3]*a[...,None]+ink*(al-a)[...,None])/np.maximum(al,1e-4)[...,None]; o[...,3]=al
    c=o[...,:3]; l=c.mean(-1,keepdims=True); c=np.clip(l+(c-l)*1.12,0,1); o[...,:3]=np.where(a[...,None]>.5,c,o[...,:3]); c=o[...,:3]**(1/gama); l=c.mean(-1,keepdims=True); o[...,:3]=np.clip(l+(c-l)*sat,0,1); io.imsave(arq,(o*255+.5).astype(np.uint8),check_contrast=False)
def retrato(nome,saida,tam=512,am=96,q=None):
    limpa(); estudio(tam,am); Pessoa(q or G[nome],sum(map(ord,nome))).faz(); arq=os.path.join(saida,nome+'.png'); bpy.context.scene.render.filepath=arq; bpy.ops.render.render(write_still=True); contorno(arq,tam*.008,1.07,1.05)
if __name__=='__main__':
    p=argparse.ArgumentParser(); p.add_argument('--tam',type=int,default=512); p.add_argument('--am',type=int,default=96); p.add_argument('--saida',default=os.path.join(AQ,'..','assets','retratos')); p.add_argument('nomes',nargs='*'); o=p.parse_args(); os.makedirs(o.saida,exist_ok=True)
    for n in o.nomes or G: retrato(n,o.saida,o.tam,o.am)
