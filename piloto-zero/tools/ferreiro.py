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
def pneus(j):
    j.cil((0,0,0),.86,.74,'y','#1d1630/borr',.15); 
    for l in(-1,1): j.toro((0,l*.345,0),.70,.028,LI,.5); j.cil((0,l*.30,0),.56,.16,'y',AC,.03); j.cil((0,l*.35,0),.47,.08,'y',CARB,.02)
    for k in range(10): a=math.radians(36*k); j.cx((math.cos(a)*.28,-.38,math.sin(a)*.28),(.36,.07,.085),AC,.02,(0,-math.degrees(a),0))
    j.cil((0,-.41,0),.15,.12,'y',AC,.03); j.placa(reg(6,.10,0),-.54,.12,OU,.02)
    for k in range(28): a=2*math.pi*k/28; j.cx((math.cos(a)*.865,0,math.sin(a)*.865),(.02,.42,.035),'#352a50/borr',.008,(0,-math.degrees(a),0))
    return (14,-38)
def asa_t(j):
    for z,y,l,g,m in((.38,.10,.42,16,LI),(.12,-.16,.50,7,AC),(-.42,.0,.30,5,CARB)): j.cx((0,y,z),(1.72,l,.055),m,.022,(g,0,0))
    for l in(-1,1): j.placa([(-.46,-.62),(.40,-.62),(.46,.52),(-.34,.60)],0,.055,ES,.02).rotation_euler=(0,0,math.pi/2); o=j.r.children[-1]; o.location=(l*.86,0,0); j.cx((l*.892,.02,.42),(.012,.62,.07),VE,.004)
    for l in(-1,1): j.cx((l*.16,.05,-.32),(.05,.22,.80),CARB,.02,(-8,0,0))
    j.cx((0,.06,-.72),(.56,.42,.12),AC,.04); j.cx((0,.30,-.70),(.18,.10,.10),'#ff2a2a/pedra',.02); return (16,-32)
def asa_d(j):
    for i,(z,y,m) in enumerate(((-.34,-.34,CARB),(-.27,-.08,AC),(-.17,.14,LI))): 
        for l in(-1,1): j.cx((l*.56,y+.08,z+.02),(.84,.26,.045),m,.018,(8+i*7,-l*4,l*9))
    for l in(-1,1): o=j.placa([(-.48,-.16),(.36,-.16),(.40,.20),(.0,.30),(-.44,.02)],0,.05,ES,.02); o.rotation_euler=(0,0,math.pi/2); o.location=(l*1.0,-.02,-.22); j.cx((l*1.035,.05,-.10),(.012,.45,.05),VE,.004)
    V=Vol((-.45,-1.0,-.5),(.45,1.1,.75),.016); V.u(V.caps((0,-.62,-.24),(0,.80,.10),.10,.25)); V.u(V.elip((0,-.55,-.25),(.17,.30,.09)),.1); V.corta(V.Y-.52,.02); V.tira(np.maximum(np.maximum(np.abs(V.X)-.13,np.abs(V.Z-.04)-.12),.40-V.Y),.02); v,f=V.malha(); c=np.where((np.abs(v[:,0:1])<.055),hexa('#b8f01f'),hexa('#e9edf8')); c=np.where((v[:,1:2]>.505)|((np.abs(np.abs(v[:,0:1])-.07)<.014)),hexa('#241a3a'),c); objeto(v,f,c,mat('nariz',.25,verniz=1.),j.r)
    return (24,-32)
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
    V=Vol((-.75,-1.35,-.45),(.75,1.2,.85),.0155); cx=lambda c,t,r:np.sqrt(sum(np.maximum(np.abs(a-b)-(e-r),0)**2 for a,b,e in zip((V.X,V.Y,V.Z),c,t)))-r
    V.u(V.caps((0,-1.20,-.20),(0,-.35,-.02),.075,.20)); V.u(cx((0,.05,-.03),(.25,.55,.21),.12),.12); V.u(V.caps((0,.45,.02),(0,1.05,-.04),.22,.12),.12)   # bico, cockpit e tampa
    V.u(V.caps((0,.22,.44),(0,.95,.10),.13,.06),.08); V.u(cx((0,.18,.50),(.13,.10,.14),.07),.04)       # tomada de ar
    for l in(-1,1): V.u(cx((l*.47,.22,-.10),(.21,.46,.17),.09),.04); V.u(V.caps((l*.42,.55,-.12),(l*.22,1.0,-.14),.15,.06),.08); V.tira(cx((l*.48,-.24,-.07),(.14,.16,.10),.04),.015)
    V.tira(V.elip((0,-.10,.22),(.165,.30,.17)),.03); V.tira(cx((0,.09,.52),(.075,.08,.08),.04),.012); V.corta(-.27-V.Z,.02); v,f=V.malha(); x,y,z=v.T; ax=np.abs(x); c=np.tile(hexa('#f3f5fc'),(len(v),1)); li,pr=hexa('#b8f01f'),hexa('#241a3a')
    for m,q in((ax<.075+.03*(y+1.2),li),(np.abs(ax-(.095+.03*(y+1.2)))<.014,pr),((ax>.30)&(z<-.06),hexa('#ff4b4b')),((ax>.30)&(np.abs(z+.05)<.016),pr),(y<-1.10,hexa('#ff4b4b')),(z<-.235,pr),((ax<.17)&(np.abs(y+.10)<.31)&(z>.0)&(z<.165),pr),((ax>.28)&(y<-.10)&(y>-.23)&(z<.05),pr),((ax<.08)&(y<.16)&(y>.0)&(z>.42),pr)): c=np.where(m[:,None],q,c)
    objeto(v,f,c,mat('casco',.22,verniz=1.),j.r); j.cano([(-.19,.16,.27),(-.17,-.16,.37),(0,-.42,.35),(.17,-.16,.37),(.19,.16,.27)],.026,CARB); j.cano([(0,-.42,.35),(0,-.50,.16)],.020,CARB); j.esfera((0,.0,.24),.125,VE,1); j.cx((0,-.105,.25),(.17,.05,.06),'#140c22/pedra',.02)
    return (32,-46)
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
