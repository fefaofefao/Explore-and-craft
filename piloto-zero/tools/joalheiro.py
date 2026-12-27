"""Emblemas das ligas e distintivos das equipes em metal, esmalte e pedras (Blender/Cycles).
uso: python tools/joalheiro.py [--tam 512] [--am 64] [--saida pasta] [liga_0 ... eq_posto ...]"""
import os, sys, math, argparse, tempfile
AQ=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,AQ)
from escultor import bpy, np, hexa, mat, luz, contorno, limpa, Vector, Euler
from gera_emblemas import EQ
import bmesh
DIV=['V','IV','III','II','I']
def fonte():
    d=os.path.join(tempfile.gettempdir(),'kanit_pz.ttf')
    if not os.path.exists(d):
        from fontTools.ttLib import TTFont; f=TTFont(os.path.join(AQ,'..','assets','fonts','grande.woff2')); f.flavor=None; f.save(d+str(os.getpid())); os.replace(d+str(os.getpid()),d)
    return bpy.data.fonts.load(d)
def M(nome,c,**k): return mat(nome,cor=hexa(c),**k)
class Joia:
    def __init__(s,tam,am):
        limpa(); sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.samples=am; sc.cycles.use_denoising=True; sc.cycles.max_bounces=8; sc.render.film_transparent=True; sc.render.resolution_x=sc.render.resolution_y=tam; sc.render.image_settings.color_mode='RGBA'; sc.view_settings.view_transform='Standard'
        w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; nt=w.node_tree; bg=nt.nodes['Background']  # estúdio com faixas claras para o metal refletir
        tc=nt.nodes.new('ShaderNodeTexCoord'); sp=nt.nodes.new('ShaderNodeSeparateXYZ'); ma=nt.nodes.new('ShaderNodeMapRange'); ma.inputs[1].default_value=-1; ma.inputs[2].default_value=1; r=nt.nodes.new('ShaderNodeValToRGB')
        nt.links.new(tc.outputs['Generated'],sp.inputs[0]); nt.links.new(sp.outputs['Z'],ma.inputs[0]); nt.links.new(ma.outputs[0],r.inputs[0]); nt.links.new(r.outputs[0],bg.inputs[0]); e=r.color_ramp.elements
        e[0].position=0; e[0].color=(.10,.05,.16,1); e[1].position=1; e[1].color=(1,1,1,1)
        for p,c in((.26,(.60,.34,.40,1)),(.38,(.12,.07,.18,1)),(.45,(.62,.55,.62,1)),(.53,(1.0,.97,.93,1)),(.62,(.42,.45,.66,1)),(.74,(1.25,1.22,1.18,1)),(.86,(.40,.46,.72,1))): q=e.new(p); q.color=c
        bg.inputs[1].default_value=1.0
        c=bpy.data.cameras.new('c'); c.type='ORTHO'; c.ortho_scale=2.24; o=bpy.data.objects.new('c',c); sc.collection.objects.link(o); o.location=(0,-6,.0); o.rotation_euler=(math.pi/2,0,0); sc.camera=o
        luz((-2.4,-3.2,3),(0,0,0),150,1.4,(1,.95,.88)); luz((2.8,-2.4,-.8),(0,0,0),55,1.6,(.6,.7,1)); luz((0,-5,.8),(0,0,0),45,.8,(1,1,1))
        s.r=bpy.data.objects.new('r',None); sc.collection.objects.link(s.r); s.f=fonte()
        s.m={}
    def mt(s,k):
        if k in s.m: return s.m[k]
        c,t=k.split('/') if '/' in k else (k,'metal')
        s.m[k]=M(k,c,**{'metal':dict(met=1.,rug=.19),'fosco':dict(met=1.,rug=.42),'ouro':dict(met=.45,rug=.26,verniz=.6),'esm':dict(rug=.32,verniz=1.),'pedra':dict(rug=.06,verniz=1.,emi=.28),'apagada':dict(rug=.35,verniz=.6),'borr':dict(rug=.7)}[t])
        if t=='esm' and k!='#fff4dc/esm': # raios gravados sob o esmalte
            nt=s.m[k].node_tree; N=nt.nodes.new; b=nt.nodes['Principled BSDF']; tc=N('ShaderNodeTexCoord'); sp=N('ShaderNodeSeparateXYZ'); at=N('ShaderNodeMath'); at.operation='ARCTAN2'; mu=N('ShaderNodeMath'); mu.operation='MULTIPLY'; mu.inputs[1].default_value=16; si=N('ShaderNodeMath'); si.operation='SINE'; ra=N('ShaderNodeMapRange'); ra.inputs[1].default_value=-.25; ra.inputs[2].default_value=.25; mx=N('ShaderNodeMix'); mx.data_type='RGBA'
            le=N('ShaderNodeVectorMath'); le.operation='LENGTH'; m2=N('ShaderNodeMix'); m2.data_type='RGBA'; h=hexa(c)
            for a,x in((tc.outputs['Object'],sp.inputs[0]),(sp.outputs['Z'],at.inputs[0]),(sp.outputs['X'],at.inputs[1]),(at.outputs[0],mu.inputs[0]),(mu.outputs[0],si.inputs[0]),(si.outputs[0],ra.inputs[0]),(ra.outputs[0],mx.inputs[0]),(tc.outputs['Object'],le.inputs[0]),(le.outputs['Value'],m2.inputs[0]),(mx.outputs[2],m2.inputs[6])): nt.links.new(a,x)
            mx.inputs[6].default_value=(*h,1); mx.inputs[7].default_value=(*np.minimum(h*1.75+.02,1),1); m2.inputs[7].default_value=(*(h*.35),1); nt.links.new(m2.outputs[2],b.inputs['Base Color'])
        return s.m[k]
    def placa(s,P,y,esp,m,chan=.03,rot=0,pos=(0,0),esc=1.,seg=4,pai=None):
        """contorno 2D (x,z) extrudado em y, com chanfro"""
        bm=bmesh.new(); vs=[bm.verts.new((x*esc,0,z*esc)) for x,z in P]; f=bm.faces.new(vs); bm.normal_update()
        if f.normal.y>0: f.normal_flip()
        e=bmesh.ops.extrude_face_region(bm,geom=[f]); bmesh.ops.translate(bm,vec=(0,esp,0),verts=[g for g in e['geom'] if isinstance(g,bmesh.types.BMVert)]); bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
        me=bpy.data.meshes.new('p'); bm.to_mesh(me); bm.free(); return s.poe(me,m,(pos[0],y,pos[1]),chan,seg,rot)
    def poe(s,me,m,loc,chan=0,seg=4,rot=0,suave=True):
        o=bpy.data.objects.new('o',me); bpy.context.scene.collection.objects.link(o); me.materials.append(s.mt(m)); o.location=loc; o.rotation_euler=(0,math.radians(rot),0); o.parent=s.r
        if chan: b=o.modifiers.new('b','BEVEL'); b.width=chan; b.segments=seg; b.limit_method='ANGLE'; b.angle_limit=math.radians(20); b.harden_normals=True
        if suave:
            for p in me.polygons: p.use_smooth=True
        return o
    def aro(s,P,larg,y,esp,m,chan=.02,**k): # moldura: placa com miolo rebaixado
        s.placa(P,y,esp,m,chan,**k)
    def esfera(s,c,r,m,achata=.7):
        bm=bmesh.new(); bmesh.ops.create_uvsphere(bm,u_segments=40,v_segments=24,radius=r); me=bpy.data.meshes.new('e'); bm.to_mesh(me); bm.free(); o=s.poe(me,m,c); o.scale=(1,achata,1); return o
    def toro(s,c,R,r,m,ex=1.):
        a=np.linspace(0,2*np.pi,97)[:-1]; b=np.linspace(0,2*np.pi,25)[:-1]; A,B=np.meshgrid(a,b,indexing='ij'); v=np.stack([(R+r*np.cos(B))*np.cos(A),r*ex*np.sin(B),(R+r*np.cos(B))*np.sin(A)],-1).reshape(-1,3); f=[[i*24+j,i*24+(j+1)%24,((i+1)%96)*24+(j+1)%24,((i+1)%96)*24+j] for i in range(96) for j in range(24)]
        me=bpy.data.meshes.new('t'); me.from_pydata(v.tolist(),[],f); bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bm.to_mesh(me); bm.free(); return s.poe(me,m,c)
    def texto(s,t,x,z,tam,y,m,esp=.05,chan=.014,borda=None):
        for k in((1,0) if borda else (0,)):
            c=bpy.data.curves.new('t','FONT'); c.body=t; c.font=s.f; c.size=tam; c.space_character=1.34 if set(t)=={'I'} and len(t)>1 else 1.; c.align_x='CENTER'; c.extrude=esp*(1 if not k else .7); c.bevel_depth=chan; c.bevel_resolution=3; c.offset=.05*tam if k else 0; o=bpy.data.objects.new('t',c); bpy.context.scene.collection.objects.link(o); c.materials.append(s.mt(borda if k else m)); o.rotation_euler=(math.pi/2,0,0); o.location=(x-.03*tam,y+(.03 if k else 0),z-.265*tam); o.parent=s.r
    def pedra(s,c,r,m,n=8,base='#ffb629'): # lapidação simples em garra
        s.toro((c[0],c[1]+.01,c[2]),r*1.08,r*.24,base); v=[(0,-r*.55,0)]; 
        bm=bmesh.new(); a=[bm.verts.new((math.cos(2*math.pi*i/n)*r*.55,-r*.62,math.sin(2*math.pi*i/n)*r*.55)) for i in range(n)]; b=[bm.verts.new((math.cos(2*math.pi*(i+.5)/n)*r,-r*.12,math.sin(2*math.pi*(i+.5)/n)*r)) for i in range(n)]; bm.faces.new(a)
        for i in range(n): j=(i+1)%n; bm.faces.new((a[i],a[j],b[i])); bm.faces.new((b[i],b[j],a[j]))
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces); me=bpy.data.meshes.new('g'); bm.to_mesh(me); bm.free(); s.poe(me,m,c,0,suave=False)
    def tira(s,arq,tam,rot=(4,-5),gama=1.16,sat=1.12):
        s.r.rotation_mode='ZYX'; s.r.rotation_euler=(math.radians(rot[0]),0,math.radians(rot[1])); bpy.context.scene.render.filepath=arq; bpy.ops.render.render(write_still=True); contorno(arq,tam*.012,gama,sat)
def reg(n,r,rot=90,r2=None): return [((r2 if r2 and i%2 else r)*math.cos(math.radians(rot+360*i/(n*(2 if r2 else 1)))),(r2 if r2 and i%2 else r)*math.sin(math.radians(rot+360*i/(n*(2 if r2 else 1))))) for i in range(n*(2 if r2 else 1))]
def bez(*p,n=14): t=np.linspace(0,1,n)[:,None]; p=[np.array(q,float) for q in p]; return ((1-t)**2*p[0]+2*t*(1-t)*p[1]+t*t*p[2]).tolist()
def escudo(k=1.):
    d=bez((0,.86),(.30,.72),(.70,.72))+bez((.72,.70),(.78,-.35),(0,-.92)); return [(x*k,z*k) for x,z in d+[(-x,z) for x,z in d[::-1][1:-1]]]
def pena(l,g): return bez((0,-g),(l*.55,-g*1.15),(l,g*1.5))+bez((l*.97,g*1.6),(l*.45,g*1.3),(0,g))
def chave():
    c=[(.075,-.62),(.075,.52)]; a=[(.20*math.cos(t)+0,.70+.20*math.sin(t)) for t in np.linspace(-1.0,1.05,10)]; b=[(.075,.86),(.075,.70),(0,.64)]; d=c+a+b; return d+[(-x,z) for x,z in d[::-1][1:]]
def asas(j,m1,m2,n,z0=.16,x0=.42,l0=.62,esc=1.):
    for m in(-1,1):
        for i in range(n):
            P=[(x*m,z) for x,z in pena((l0-i*.10)*esc,.095*esc)]; j.placa(P,.10+i*.035,.05,m1 if i%2==0 else m2,.022,rot=-m*(-34+i*20) if 0 else m*(-36+i*19),pos=(m*(x0-.02*i),z0-.12*i*esc))
def liga(j,i,d):
    B=['#d9763a','#cfd8ee','#ffb629','#c9f3ee','#ffb629','#ffb629'][i]; dk=['#7a3518','#6d7ba6','#a35a08','#4fa79e','#a35a08','#a35a08'][i]
    ny=-.13; q=DIV[d] if i<5 else '0'; tz=0.; tt=1.02; yf=-.12
    if i==0:
        for m in(-1,1): j.placa(chave(),.12,.08,'#b9bfd2/fosco',.02,rot=m*45,esc=1.18)
        j.placa(reg(6,.80,0),-.02,.16,B,.055); j.placa(reg(6,.645,0),-.06,.10,dk,.02); j.placa(reg(6,.60,0),-.085,.08,'#a3263f/esm',.012)
        for k in range(6): a=math.radians(60*k); j.placa(reg(6,.075,15),-.09,.09,'#ffd9b0',.016,pos=(.70*math.cos(a),.70*math.sin(a)))
    elif i==1:
        for m in(-1,1):
            j.placa([(-.06,-1.0),(.06,-1.0),(.06,.62),(-.06,.62)],.13,.09,'#8b95b5',.02,rot=m*45); j.placa([(-.17,.60),(.17,.60),(.17,.98),(-.17,.98)],.10,.14,B,.03,rot=m*45)
            for z in(.70,.79): j.placa([(-.18,z),(.18,z),(.18,z+.035),(-.18,z+.035)],.085,.16,'#3a4266/fosco',.006,rot=m*45)
            j.placa(reg(24,.13),.10,.12,B,.03,pos=(m*.70,-.70))
        j.placa(escudo(.95),-.02,.16,B,.055); j.placa(escudo(.79),-.055,.10,dk,.02); j.placa(escudo(.745),-.08,.08,'#25408f/esm',.012); tz=.08; tt=.98
    elif i==2:
        asas(j,B,'#ffe08a',4,.34,.42,.74,1.12)
        j.toro((0,.03,0),.63,.155,'#1b1426/borr',.8); j.toro((0,-.06,0),.60,.035,'#fff1c9'); j.placa(reg(64,.54),-.05,.12,B,.03); j.placa(reg(64,.435),-.085,.08,'#8a1230/esm',.012)
        for k in range(20): a=2*math.pi*k/20; j.placa([(-.022,-.03),(.022,-.03),(.022,.03),(-.022,.03)],-.10,.07,'#3a2e4a/borr',.008,rot=-math.degrees(a)+90,pos=(.72*math.cos(a),.72*math.sin(a)))
        tt=.84
    elif i==3:
        asas(j,B,'#7fe6db',5,.34,.40,.64); P=[(0,.90),(.58,.60),(.50,-.38),(0,-.90),(-.50,-.38),(-.58,.60)]
        j.placa(P,-.02,.16,B,.055); j.placa([(x*.84,z*.84) for x,z in P],-.055,.10,dk,.02); j.placa([(x*.79,z*.79) for x,z in P],-.08,.08,'#0c7f86/esm',.012)
        for x,z in((.52,.54),(-.52,.54),(0,-.80)): j.pedra((x,-.09,z),.085,'#17e0ff/pedra',6,'#ffffff')
        tz=.08; tt=.92
    elif i==4:
        for m in(-1,1):
            for k in range(6):
                a=math.radians(-66+k*24); c=(m*.86*math.cos(a),.90*math.sin(a)-.02)
                for v in(-1,1): j.placa([(x*m,z) for x,z in bez((0,0),(.18,.14),(.02,.37))+bez((.0,.36),(-.14,.14),(-.01,.01))],.06+(.03 if v>0 else 0),.045,B if k%2 else '#ffe08a',.016,rot=-(math.degrees(a)*1+(-8 if v<0 else 34))*1*m if 0 else m*(-math.degrees(a)*1.0-(-22 if v<0 else 26)),pos=(c[0]-m*.03*v,c[1]))
        A=[(-.40,.60),(.40,.60),(.70,.20),(0,-.82),(-.70,.20)]; j.placa([(x*1.10,z*1.10) for x,z in A],.03,.12,B,.04)
        bm=bmesh.new(); V=lambda x,z,y:bm.verts.new((x,y,z)); mesa=[V(x*.60,z*.60+.02,-.22) for x,z in A]; bor=[V(x,z,-.03) for x,z in A]; mei=[V((A[k][0]+A[(k+1)%5][0])*.42,(A[k][1]+A[(k+1)%5][1])*.42,-.16) for k in range(5)]; bm.faces.new(mesa)
        for k in range(5): n=(k+1)%5; bm.faces.new((mesa[k],mesa[n],mei[k])); bm.faces.new((mesa[k],mei[k],bor[k])); bm.faces.new((mei[k],mesa[n],bor[n])); bm.faces.new((mei[k],bor[n],bor[k]))
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces); me=bpy.data.meshes.new('g'); bm.to_mesh(me); bm.free(); j.poe(me,'#2f86ff/pedra',(0,-.04,0),0,suave=False); yf=-.30; tz=.10; tt=.86
    else:
        for k in range(16): a=k*22.5; j.placa([(-.10,.60),(.10,.60),(0,1.04 if k%2==0 else .88)],.10,.06,B if k%2==0 else '#fff1c9',.02,rot=a)
        j.placa(reg(72,.72),-.02,.16,B,.05); j.placa(reg(72,.60),-.055,.10,'#fff1c9',.02); j.placa(reg(72,.545),-.08,.08,'#c4135a/esm',.012)
        C=[(-.46,.0),(.46,.0),(.60,.46),(.28,.20),(0,.56),(-.28,.20),(-.60,.46)]; j.placa(C,-.20,.14,B,.03,pos=(0,.44))
        for x,z in((-.60,.92),(0,1.02),(.60,.92)): j.esfera((x,-.14,z*.98),.065,B,1)
        for x,c in((-.26,'#17e0c6/pedra'),(0,'#ff2f5a/pedra'),(.26,'#17e0c6/pedra')): j.pedra((x,-.21,.535),.062,c,6)
        tz=-.12; tt=1.15
    j.texto(q,0,tz,tt*(.80 if q=='III' else 1.05 if q in('V','I','0') else .95),yf-.02,'#fff4dc/esm',.05,.016,'#1a0f2e/borr')
    if i<5:
        for k in range(5):
            x=(k-2)*.215; z=-.86-.05*(1-abs(k-2)/2)+.03; j.pedra((x,-.24,z),.082,'#a8ff1f/pedra' if k<=d else '#3a2c55/apagada',8,B)
        if d==4: j.placa(reg(5,.20,90,.095),-.22,.10,'#ffd257',.022,pos=(0,.86 if i in(1,3) else .80))
def equipe(j,k):
    e=EQ[k]; f=e['f']; P={0:reg(72,.90),1:[(-.88,.74),(.88,.74),(.70,-.76),(-.70,-.76)],2:[(x*1.16,z*1.03) for x,z in escudo(.98)],3:reg(12,.95,90,.80)}[f]
    metal='#ffb629' if k in('aurum','carmim','pai','turbina','posto') else '#d5dcef'
    j.placa(P,0,.16,metal,.05); Q=[(x*.86,z*.86) for x,z in P]; j.placa(Q,-.05,.10,e['c1']+'/esm',.012)
    # faixa diagonal recortada na forma
    from skimage.measure import points_in_poly
    a=math.radians(17); n=60; up=[];dn=[]
    for x in np.linspace(-1,1,n):
        zs=np.linspace(-.42,-.16,2)+x*math.tan(a); 
        if all(points_in_poly([[x,z] for z in zs],np.array(Q)*.985)): up.append((x,zs[1])); dn.append((x,zs[0]))
    if len(up)>3: j.placa(up+dn[::-1],-.062,.06,e['c2']+'/esm',.006)
    s=e.get('s',200)/512*3.1; j.texto(e['sig'],0,.02,s,-.13,('#fff4dc' if e['c1'].lower()!='#f4f0ff' else '#ff4b8b')+'/esm',.05,.014,'#1a0f2e/borr')
def faz(nome,saida,tam,am):
    j=Joia(tam,am); arq=os.path.join(saida,nome+'.png')
    if nome.startswith('liga_'): n=int(nome[5:]); liga(j,n//5,n%5)
    else: equipe(j,nome[3:])
    j.tira(arq,tam)
if __name__=='__main__':
    p=argparse.ArgumentParser(); p.add_argument('--tam',type=int,default=512); p.add_argument('--am',type=int,default=64); p.add_argument('--saida',default=os.path.join(AQ,'..','assets','emblemas')); p.add_argument('nomes',nargs='*'); o=p.parse_args(); os.makedirs(o.saida,exist_ok=True)
    for n in o.nomes or ['liga_%d'%i for i in range(26)]+['eq_'+k for k in EQ]: faz(n,o.saida,o.tam if n.startswith('liga') else o.tam//2,o.am)
