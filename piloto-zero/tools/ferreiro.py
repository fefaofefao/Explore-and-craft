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
# ---------- atalhos da tela inicial ----------
def cofre(j):
    A='#3f63ff/esm'; j.cx((0,.05,.06),(1.36,1.0,1.36),A,.12); j.cx((0,-.46,.06),(1.12,.08,1.12),'#1f2f9a/esm',.05); j.cx((0,-.52,.06),(1.0,.10,1.0),'#5f85ff/esm',.07)
    for a in(-1,1):
        j.cx((a*.44,.05,-.70),(.26,.7,.16),'#1c2350/esm',.04); j.cx((-.60,-.52,.06+a*.32),(.12,.14,.24),OU,.04)
    j.toro((0,-.60,.06),.33,.055,OU); j.cil((0,-.60,.06),.29,.10,'y',AC,.03); j.cil((0,-.70,.06),.11,.12,'y',OU,.03)
    for k in range(3):
        a=math.radians(90+120*k); c=(math.cos(a),math.sin(a)); j.cano([(c[0]*.06,-.72,.06+c[1]*.06),(c[0]*.25,-.72,.06+c[1]*.25)],.035,OU); j.esfera((c[0]*.27,-.72,.06+c[1]*.27),.065,'#ff4b4b/pedra',1)
    for x,y,z,r in((.50,-.72,-.62,12),(.24,-.86,-.66,-10),(.62,-.92,-.68,4)): j.cil((x,y,z),.21,.10,'y','#ffb010/ouro',.025,rot=(74,0,r)); j.cil((x,y-.03,z+.01),.14,.11,'y','#ffd873/ouro',.02,rot=(74,0,r))
    j.r.scale=(.92,)*3; j.r.location=(0,0,.09); return (16,-24)
def presente(j):
    R='#ff4b4b/esm'; j.cx((0,0,-.28),(1.14,1.14,.86),R,.06); j.cx((0,0,.26),(1.28,1.28,.28),'#ff6b5f/esm',.07)
    j.cx((0,0,-.28),(.28,1.17,.87),OU,.02); j.cx((0,0,-.28),(1.17,.28,.87),OU,.02); j.cx((0,0,.265),(.30,1.31,.29),OU,.03); j.cx((0,0,.265),(1.31,.30,.29),OU,.03)
    for m in(-1,1):
        t=np.linspace(0,2*np.pi,22); j.cano([(m*(.30-.30*math.cos(a)),-.05,.42+.26*math.sin(a)+.18*(1-math.cos(a))/2) for a in t],.085,'#ffd257'); j.cano([(0,-.1,.44),(m*.20,-.34,.46),(m*.34,-.52,.43)],.07,'#ffd257')
    j.esfera((0,-.06,.47),.14,'#ffe9a0',.9); return (22,-32)
def alvo(j):
    for l in(-1,1): j.cano([(l*.18,.25,.2),(l*.58,.42,-.98)],.06,'#8a4a1f/fosco')
    for k,(r,c) in enumerate(((.86,'#fff4dc/apagada'),(.80,'#f0263a/apagada'),(.60,'#fff4dc/apagada'),(.41,'#f0263a/apagada'),(.21,'#ffc52e/apagada'))): j.cil((0,.12-.035*k,.12),r,.12,'y',c,.02,n=96)
    j.toro((0,.08,.12),.86,.055,'#2a2140/esm'); P=np.array([(.02,-.10,.14),(.62,-.86,.66)]); j.cano(P,.045,AC)
    d=P[1]-P[0]; d/=np.linalg.norm(d); u=np.cross(d,[0,0,1]); u/=np.linalg.norm(u); w=np.cross(u,d)
    for q in(u,w,-u,-w):
        b=P[1]-d*.02; v=[b+q*.03,b-d*.34+q*.03,b-d*.20+q*.24,b+d*.16+q*.24]; bm=bmesh.new(); vs=[bm.verts.new(x) for x in v]; bm.faces.new(vs); me=bpy.data.meshes.new('f'); bm.to_mesh(me); bm.free(); o=j.poe(me,'#b8f01f/apagada',(0,0,0),0,suave=False); s_=o.modifiers.new('s','SOLIDIFY'); s_.thickness=.03; s_.offset=0
    return (8,-20)
def passe(j):
    for m in(-1,1): j.placa([(-.20,-.98),(0,-.84),(.20,-.98),(.20,0),(-.20,0)],.06,.07,'#7a2fff/esm',.02,rot=-m*20,pos=(m*.16,-.02))
    j.placa(reg(14,.80,90,.70),-.04,.14,OU,.035,pos=(0,.20)); j.placa(reg(72,.61),-.08,.10,'#ff3f85/esm',.02,pos=(0,.20)); j.toro((0,-.08,.20),.585,.04,'#ffe9a0'); j.placa(reg(5,.44,90,.21),-.17,.12,'#ffe88a/apagada',.03,pos=(0,.19)); return (8,-18)
def sede_i(j):
    j.cx((0,0,-.74),(1.72,1.36,.10),'#7bd13a/apagada',.03); j.cx((0,.06,-.26),(1.34,.96,.90),'#fff1dc/apagada',.04); j.cx((0,.02,.26),(1.50,1.14,.18),'#12c4b4/esm',.05); j.cx((-.30,.16,.52),(.62,.62,.40),'#fff1dc/apagada',.04); j.cx((-.30,.14,.76),(.74,.74,.12),'#12c4b4/esm',.04)
    j.cx((-.30,-.17,.54),(.42,.05,.18),'#58d8ff/pedra',.02); j.cx((.02,-.42,-.32),(.86,.08,.72),'#2a2140/esm',.03)
    for k in range(4): j.cx((.02,-.475,-.06-k*.155),(.76,.05,.11),'#8f9bc4/fosco',.02)
    j.cx((.02,-.50,.13),(.92,.10,.12),'#ff4b4b/esm',.03); j.cano([(.52,.2,.3),(.52,.2,1.02)],.035,AC); j.placa([(0,0),(.40,-.14),(0,-.30)],.18,.04,'#ff4b4b/esm',.01,pos=(.53,1.02)); return (22,-30)
def engrenagem(j):
    for k in range(8): j.placa([(-.17,.52),(.17,.52),(.12,.92),(-.12,.92)],-.04,.26,AC,.045,rot=k*45)
    j.placa(reg(72,.68),-.06,.30,AC,.05); j.placa(reg(72,.50),-.10,.12,'#8a7fe8/esm',.03); j.placa(reg(72,.24),-.16,.12,'#1a0f2e/borr',.03); j.toro((0,-.16,0),.25,.05,OU); return (8,-18)
def trofeu(j):
    j.cx((0,0,-.80),(.86,.70,.24),'#3a2470/esm',.05); j.cx((0,-.36,-.80),(.42,.05,.12),'#ffe9a0',.02); j.cil((0,0,-.62),.30,.12,'z',OU,.03,.24); j.cil((0,0,-.44),.10,.32,'z',OU,.02,.08); j.esfera((0,0,-.36),.135,OU,1)
    j.cil((0,0,-.14),.14,.24,'z',OU,.03,.42); j.cil((0,0,.28),.42,.62,'z',OU,.02,.56); j.toro((0,0,0),.55,.055,'#ffe9a0',1.).rotation_euler=(math.pi/2,0,0); bpy.context.scene.collection.objects[-1].location=(0,0,.59)
    j.cil((0,0,.575),.50,.03,'z','#a35a08',.01)
    for m in(-1,1): j.cano([(m*.46,0,.44),(m*.78,0,.46),(m*.88,0,.26),(m*.74,0,.02),(m*.36,0,-.06)],.065,OU)
    j.placa(reg(5,.27,90,.13),-.58,.12,'#fff1c9',.02,pos=(0,.26)); return (12,-16)
P=dict(engrenagem=engrenagem,cofre=cofre,presente=presente,alvo=alvo,passe=passe,sede=sede_i,trofeu=trofeu,pneus=pneus,asa_t=asa_t,asa_d=asa_d,motor=motor,carro=carro,moeda=moeda,gema=gema,ficha=ficha,caixa_azul=caixa('#1f7fff','#d9dfee'),caixa_roxa=caixa('#8a2fff','#ffd257'),caixa_ouro=caixa('#ff9d00','#fff0c0'))
if __name__=='__main__':
    p=argparse.ArgumentParser(); p.add_argument('--tam',type=int,default=320); p.add_argument('--am',type=int,default=48); p.add_argument('--saida',default=os.path.join(AQ,'..','assets','itens')); p.add_argument('nomes',nargs='*'); o=p.parse_args(); os.makedirs(o.saida,exist_ok=True)
    for n in o.nomes or P:
        j=Peca(o.tam,o.am); r=P[n](j)
        if len(r)>2: bpy.context.scene.camera.rotation_euler=(math.pi/2,math.radians(r[2]),0)
        j.tira(os.path.join(o.saida,n+'.png'),o.tam,r[:2],*{'moeda':(1.45,1.35),'gema':(1.2,1.2),'ficha':(1.15,1.1)}.get(n,(1.,1.)))
