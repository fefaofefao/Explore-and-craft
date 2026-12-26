"""Equipe do box em 3D: assets/carro/equipe.glb (agachado com pistola, placa e macaco).
Usa as mesmas partes e o mesmo shader do carro, então veste a pintura do jogador. uso: python tools/mecanicos.py"""
import os, sys, math
AQ=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,AQ)
import numpy as np, bpy
import carroceiro as K
from escultor import Vol
ROUPA,FAIXA,PRETO,METAL=K.LADO,K.DET,K.ESC,K.METAL
def boneco(quadril,peito,cabeca,pernas,bracos):
    m=K.Peca(); q,p,c=map(np.array,(quadril,peito,cabeca)); lo,hi=(-.62,-.02,-1.05),(.62,1.75,.62)
    V=Vol(lo,hi,.034); V.u(V.caps(q,p,.165,.215)); V.u(V.elip(p+[0,.07,0],(.27,.15,.17)),.06)
    for j,(joelho,pe) in enumerate(pernas):
        l=-1 if j==0 else 1; V.u(V.caps(q+[l*.10,-.03,0],joelho,.135,.105),.06); V.u(V.caps(joelho,pe+np.array([0,.10,0]),.10,.085),.04)
    for j,(cot,mao) in enumerate(bracos):
        l=-1 if j==0 else 1; V.u(V.caps(p+[l*.23,.08,0],cot,.105,.085),.05); V.u(V.caps(cot,mao,.08,.065),.03)
    v,f=V.malha(); c0=v[f].mean(1); t=np.clip(((c0-q)@(p-q))/((p-q)@(p-q)),-1,2); perto=np.linalg.norm(c0-(q+(p-q)*t[:,None]),axis=1)<.30
    m.bota(v,f.tolist(),np.where(perto&(np.abs(t-.80)<.13),FAIXA,np.where(perto&(np.abs(t-.02)<.09),PRETO,ROUPA)).tolist())
    B=Vol(lo,hi,.034)
    for joelho,pe in pernas: # bota aponta para onde o pé vai
        pe=np.array(pe,float); d=np.array([0,0,-.11]) if pe[2]<.25 else np.array([0,-.02,-.03]); B.u(B.caps(pe+[0,.075,.03],pe+d+[0,.065,0],.085,.08)); B.u(B.caps(pe+[0,.09,.02],pe+[0,.17,.01],.095,.098),.02)
    for cot,mao in bracos:
        cot,mao=np.array(cot,float),np.array(mao,float); e=(mao-cot)/np.linalg.norm(mao-cot); B.u(B.caps(mao-e*.07,mao+e*.03,.085,.095))
    B.corta(-B.Y,0); v,f=B.malha(); m.bota(v,f.tolist(),PRETO)
    m.elip(c,(.235,.245,.262),K.CASCO,24,16); m.elip(c+[0,.012,-.050],(.212,.108,.235),K.VIS,22,12); m.elip(c+[0,-.135,-.13],(.13,.07,.14),PRETO,16,10)
    for l in(-1,1): m.elip(c+[l*.225,-.01,.03],(.045,.095,.095),PRETO,14,10)   # fone de ouvido
    m.tubo([c+[-.24,-.05,-.02],c+[-.23,-.13,-.16],c+[-.08,-.15,-.27]],.014,PRETO,6,suave=7)
    return m
def agachado():
    m=boneco((0,.40,.12),(0,.80,-.10),(0,1.20,-.20),[((-.25,.52,-.32),(-.24,.0,-.26)),((.22,.12,-.16),(.23,.02,.30))],[((-.36,.66,-.34),(-.13,.55,-.62)),((.37,.68,-.32),(.10,.60,-.60))])
    m.tubo([(0,.56,-.50),(0,.56,-.55),(0,.56,-.82),(0,.56,-.90)],[.05,.09,.085,.06],K.ASAD,14); m.tubo([(0,.56,-.90),(0,.56,-1.0)],.045,METAL,10); m.caixa((0,.42,-.60),(.07,.24,.09),PRETO,(.12,0,0),.02,2)
    m.tubo([(0,.31,-.58),(.05,.14,-.40),(.30,.03,-.10),(.55,.02,.40)],.022,K.DET,7,suave=16); return m
def placa():
    m=boneco((0,.78,.04),(0,1.10,.0),(0,1.52,-.03),[((-.16,.42,-.05),(-.18,.0,.0)),((.16,.42,-.05),(.18,.0,.0))],[((-.40,1.02,-.20),(-.10,1.12,-.40)),((.40,1.14,-.20),(.10,1.30,-.42))])
    m.tubo([(0,.86,-.42),(0,1.75,-.44)],.022,METAL,8); m.caixa((0,2.02,-.45),(.86,.56,.05),PRETO,(0,0,0),.05,3); m.caixa((0,2.02,-.478),(.76,.46,.02),K.DET,(0,0,0),.03,2)
    for x in(-.17,.17): m.caixa((x,2.02,-.492),(.10,.30,.012),PRETO,(0,0,0),.004,1)  # símbolo de espera
    return m
def macaco():
    m=boneco((0,.76,.16),(0,1.03,-.06),(0,1.42,-.18),[((-.20,.42,-.14),(-.22,.0,-.14)),((.18,.42,.12),(.20,.0,.26))],[((-.36,.84,-.26),(-.12,.74,-.54)),((.36,.84,-.26),(.12,.74,-.54))])
    m.tubo([(-.22,.74,-.56),(.22,.74,-.56)],.026,PRETO,8); m.tubo([(0,.74,-.56),(0,.16,-.86)],.028,METAL,8); m.caixa((0,.12,-.98),(.30,.10,.40),K.ASAD,(0,0,0),.03,2)
    for x in(-.17,.17): m.tubo([(x-.03,.07,-.86),(x+.03,.07,-.86)],.07,PRETO,12)
    return m
if __name__=='__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True); mt=bpy.data.materials.new('m'); O=[K.malha(f(),n,50) for n,f in (('agachado',agachado),('placa',placa),('macaco',macaco))]
    for o in O:
        d=o.modifiers.new('d','DECIMATE'); d.ratio=.30; bpy.context.view_layer.objects.active=o; bpy.ops.object.modifier_apply(modifier='d')
    for o in O: K.grava(o,K.arvore([(o,(0,0,0))]),1.,True); o.data.materials.append(mt); print(o.name,sum(len(p.vertices)-2 for p in o.data.polygons),'tri')
    bpy.ops.export_scene.gltf(filepath=os.path.join(AQ,'..','assets','carro','equipe.glb'),export_format='GLB',export_vertex_color='ACTIVE',export_all_vertex_colors=False,export_materials='PLACEHOLDER',export_animations=False,export_texcoords=False)
