"""Peças do carro, moeda, gema, ficha e caixas em 3D (assets/itens/*.png).
uso: python tools/ferreiro.py [--tam 320] [--am 48] [--saida pasta] [nomes...]"""
import os, sys, math, argparse
AQ=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,AQ)
from joalheiro import Joia, reg, bez, bpy, bmesh, np, hexa
from escultor import Vol, objeto, smin, mat
AC='#d9dfee'; ES='#2a2140/esm'; CARB='#231a38/apagada'; LI='#b8f01f/esm'; VE='#ff4b4b/esm'; OU='#ffb629'
class Peca(Joia):
    def cx(s,c,t,m,ch=.03,rot=(0,0,0)):
        bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1); 
        for v in bm.verts: v.co.x*=t[0]; v.co.y*=t[1]; v.co.z*=t[2]
        me=bpy.data.meshes.new('c'); bm.to_mesh(me); bm.free(); o=s.poe(me,m,c,ch); o.rotation_euler=[math.radians(a) for a in rot]; return o
    def cil(s,c,r,l,eixo,m,ch=.03,r2=None,rot=None,n=64):
        bm=bmesh.new(); bmesh.ops.create_cone(bm,cap_ends=True,segments=n,radius1=r,radius2=r if r2 is None else r2,depth=l); me=bpy.data.meshes.new('c'); bm.to_mesh(me); bm.free(); o=s.poe(me,m,c,ch); o.rotation_euler=[math.radians(a) for a in (rot or {'x':(0,90,0),'y':(90,0,0),'z':(0,0,0)}[eixo])]; return o
    def cano(s,P,r,m):
        P=np.array(P,float); V=Vol(P.min(0)-r-.08,P.max(0)+r+.08,.012); V.fio(P,np.ones(len(P))*r,.0); v,f=V.malha(); return objeto(v,f,None,s.mt(m),s.r)
def do_carro(j,q,esc,centro=None,cores={}):
    """usa as mesmas malhas do carro do jogo (carroceiro.py), para o ícone ser a peça de verdade"""
    v=np.concatenate(q.v)[:,[0,2,1]]; p=np.array(q.p); c=(v.min(0)+v.max(0))/2 if centro is None else np.array(centro); v=(v-c)*esc
    C={0:CARB,1:'#f0202c/apagada',2:'#b8f01f/apagada',3:'#b8f01f/apagada',4:'#ffb629/apagada',5:'#fff6e6/apagada',6:'#fff6e6/apagada',7:'#1fd6d0/pedra',8:AC,9:'#ff2a2a/pedra',10:'#b8f01f/apagada',11:CARB}; C.update(cores)
    for k in np.unique(p):
        f=[t for t,a in zip(q.f,p) if a==k]; us=np.unique(np.concatenate([np.array(t) for t in f])); m=-np.ones(len(v),int); m[us]=np.arange(len(us))
        bm=bmesh.new(); vs=[bm.verts.new(v[a]) for a in us]
        for t in f:
            try: bm.faces.new([vs[m[a]] for a in t])
            except ValueError: pass
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces); me=bpy.data.meshes.new('q'); bm.to_mesh(me); bm.free(); o=j.poe(me,C[int(k)],(0,0,0)); b=o.modifiers.new('e','EDGE_SPLIT'); b.split_angle=math.radians(40)
def filtra(q,fica):
    """tira da malha os pedaços que não interessam ao ícone"""
    n=0; k=[]
    for v in q.v: k.append(fica(v.min(0),v.max(0))); n+=len(v)
    d=np.concatenate([np.full(len(v),a) for v,a in zip(q.v,k)]); m=np.cumsum(d)-1; z=[(tuple(int(m[i]) for i in f),p) for f,p in zip(q.f,q.p) if d[f[0]]]
    q.v=[v for v,a in zip(q.v,k) if a]; q.f=[a for a,_ in z]; q.p=[b for _,b in z]; return q
def pneus(j):
    import carroceiro as K
    j.toro((0,-.555,0),.735,.024,'#ff2a3a/apagada',.5)
    q=K.roda(.43,False); v=np.concatenate(q.v); q.v=[v[:,[2,1,0]]]   # eixo da roda virado para a câmera
    do_carro(j,q,.92/np.abs(v[:,1]).max(),(0,0,0),{0:'#1d1630/borr',1:'#f0202c/apagada',2:AC,3:'#3a3050/fosco',4:'#ffb629'}); return (10,-36)
def asa_t(j):
    import carroceiro as K
    do_carro(j,filtra(K.asa_t(3),lambda a,b:a[2]>1.5),1.36,None,{1:'#f0202c/apagada'}); return (16,-30)
def asa_d(j):
    import carroceiro as K
    do_carro(j,filtra(K.asa_d(3),lambda a,b:not(b[0]-a[0]<.4 and b[2]>-2.0)),1.0); return (34,-24)
def motor(j):
    j.cx((0,0,-.22),(.80,1.10,.62),'#4a4468/fosco',.07); j.cx((0,0,-.58),(.62,1.0,.16),CARB,.04)
    for l in(-1,1):
        j.cx((l*.40,0,.20),(.42,1.12,.36),VE,.06,(0,l*34,0)); j.cx((l*.49,0,.33),(.12,.98,.06),AC,.02,(0,l*34,0))
        for k in range(4):
            y=-.40+k*.27; j.cano([(l*.52,y,.02),(l*.86,y,-.06),(l*.92,y+.03,-.34),(l*.80,y+.16,-.58)],.068,OU if 0 else '#e9c9a0'); j.cil((l*.52,y,.375),.035,.05,'z','#2a2140/borr',.01,rot=(0,l*34,0))
    for k in range(4): 
        for l in(-1,1): j.cil((l*.13,-.40+k*.27,.46),.060,.26,'z',AC,.012,.115); j.cil((l*.13,-.40+k*.27,.585),.085,.02,'z','#140c22/borr',.004)
    j.cil((0,-.60,-.18),.23,.10,'y',AC,.03); j.cil((0,-.66,-.18),.12,.06,'y',LI,.02); j.cil((.24,-.60,-.42),.13,.09,'y',AC,.02); j.cil((-.25,-.60,-.42),.13,.09,'y',AC,.02); return (20,-34)
def carro(j):
    import carroceiro as K
    q=filtra(K.corpo(),lambda a,b:not(b[2]-a[2]<.62 and abs(a[0]+b[0])>.5 and (a[2]+b[2]<-2.6 or a[2]+b[2]>2.0))); v=np.concatenate(q.v)
    for i,f in enumerate(q.f):
        c=v[list(f)].mean(0)
        if q.p[i]==K.PINT and abs(c[0])<.085 and c[1]>.32: q.p[i]=5
    do_carro(j,q,.53); return (34,-52)
def moeda(j):
    j.placa(reg(96,.92),-.02,.22,'#ffb010/ouro',.05); j.placa(reg(96,.75),-.05,.10,'#d07800/ouro',.02); j.placa(reg(96,.71),-.07,.08,'#ffc52e/ouro',.012); j.texto('0',.02,.10,1.95,-.10,'#fff3c4/esm',.07,.012); j.texto('0',.05,.05,1.95,-.04,'#a85c00',.05,.012); return (6,-16)
def gema(j):
    A=[(-.50,.58),(.50,.58),(.92,.14),(0,-.88),(-.92,.14)]; bm=bmesh.new(); V=lambda x,z,y:bm.verts.new((x,y,z)); mesa=[V(x*.58,z*.55+.05,-.30) for x,z in A]; bor=[V(x,z,0) for x,z in A]; mei=[V((A[k][0]+A[(k+1)%5][0])*.42,(A[k][1]+A[(k+1)%5][1])*.42,-.21) for k in range(5)]; tr=bm.verts.new((0,.35,0)); bm.faces.new(mesa)
    for k in range(5): n=(k+1)%5; bm.faces.new((mesa[k],mesa[n],mei[k])); bm.faces.new((mesa[k],mei[k],bor[k])); bm.faces.new((mei[k],mesa[n],bor[n])); bm.faces.new((mei[k],bor[n],bor[k])); bm.faces.new((bor[k],bor[n],tr))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces); me=bpy.data.meshes.new('g'); bm.to_mesh(me); bm.free(); j.poe(me,'#07bda9/pedra',(0,0,0),0,suave=False); return (8,-14)
def ficha(j):
    n=[]; R=.13
    for sx,sz in((1,1),(-1,1),(-1,-1),(1,-1)): pass
    P=[(-.95,-.52),(.95,-.52)]+[(.95-.15*math.sin(t),-.15*math.cos(t)) for t in np.linspace(0.15,math.pi-.15,10)]+[(.95,.52),(-.95,.52)]+[(-.95+.15*math.sin(t),.15*math.cos(t)) for t in np.linspace(.15,math.pi-.15,10)]
    j.placa(P,0,.10,'#ff3f85/esm',.03); j.placa([(x*.86,z*.78) for x,z in P],-.02,.05,'#ffd1e2/apagada',.01); j.placa([(x*.83,z*.74) for x,z in P],-.03,.05,'#e02a6e/esm',.01); j.placa(reg(5,.36,90,.17),-.10,.08,'#ffd257',.02,pos=(-.10,0)); 
    for k in range(5): j.placa(reg(16,.032),-.05,.04,'#ffffff/apagada',.006,pos=(.52,-.32+k*.16))
    return (8,-16,14)
def caixa(c,c2):
    def f(j):
        j.cx((0,0,-.12),(1.10,1.10,.84),c+'/esm',.06); j.cx((0,0,.42),(1.18,1.18,.26),c+'/esm',.07); 
        for a in(-1,1):
            for b in(-1,1): j.cx((a*.53,b*.53,-.10),(.16,.16,.94),c2,.035); j.cx((a*.55,b*.55,.42),(.18,.18,.30),c2,.04)
        j.cx((0,0,.30),(1.22,1.22,.05),c2,.015); j.placa(reg(6,.24,0),-.68,.10,c2,.03,pos=(0,.22)); j.texto('0',0,.22,.40,-.72,'#1a0f2e/borr',.03,.01); 
        for l in(-1,1): j.cx((l*.0,l*.0,-.50),(1.16,1.16,.10),c2,.03)
        return (24,-36)
    return f
P=dict(pneus=pneus,asa_t=asa_t,asa_d=asa_d,motor=motor,carro=carro,moeda=moeda,gema=gema,ficha=ficha,caixa_azul=caixa('#1f7fff','#d9dfee'),caixa_roxa=caixa('#8a2fff','#ffd257'),caixa_ouro=caixa('#ff9d00','#fff0c0'))
if __name__=='__main__':
    p=argparse.ArgumentParser(); p.add_argument('--tam',type=int,default=320); p.add_argument('--am',type=int,default=48); p.add_argument('--saida',default=os.path.join(AQ,'..','assets','itens')); p.add_argument('nomes',nargs='*'); o=p.parse_args(); os.makedirs(o.saida,exist_ok=True)
    for n in o.nomes or P:
        j=Peca(o.tam,o.am); r=P[n](j)
        if len(r)>2: bpy.context.scene.camera.rotation_euler=(math.pi/2,math.radians(r[2]),0)
        j.tira(os.path.join(o.saida,n+'.png'),o.tam,r[:2],*{'moeda':(1.45,1.35),'gema':(1.2,1.2),'ficha':(1.15,1.1)}.get(n,(1.,1.)))
