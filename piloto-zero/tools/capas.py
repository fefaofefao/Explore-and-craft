"""Acabamento das capas: python tools/capas.py <pasta das fotos de tests/capas.tscn>  ->  assets/capas"""
import sys,os,math,random
from PIL import Image,ImageDraw,ImageFilter
src=sys.argv[1]; out=os.path.join(os.path.dirname(__file__),'..','assets','capas'); os.makedirs(out,exist_ok=True); INK=(26,15,46)
def corta(im,w,h,cy=.5):
    W,H=im.size; r=w/h
    if W/H>r: nw=int(H*r); im=im.crop(((W-nw)//2,0,(W+nw)//2,H))
    else: nh=int(W/r); t=int((H-nh)*cy); im=im.crop((0,t,W,t+nh))
    return im.resize((w,h),Image.LANCZOS)
def camada(w,h): im=Image.new('RGBA',(w*2,h*2),(0,0,0,0)); return im,ImageDraw.Draw(im)
def poe(im,c): return Image.alpha_composite(im.convert('RGBA'),c.resize(im.size,Image.LANCZOS)).convert('RGB')
def raio(d,x,y,s,cor):
    p=[(0,-1),(-.5,.15),(-.08,.12),(-.3,1),(.5,-.2),(.08,-.16),(.35,-1)]; q=[(x+a*s,y+b*s) for a,b in p]
    d.polygon(q,fill=cor); d.line(q+[q[0],q[1]],fill=INK+(255,),width=9,joint='curve')
def estrela(d,x,y,s,cor,n=11,g=None):
    g=g or random; q=[(x+math.cos(math.pi*i/n)*s*(1 if i%2 else g.uniform(.52,.66)),y+math.sin(math.pi*i/n)*s*(1 if i%2 else .6)) for i in range(2*n)]
    d.polygon(q,fill=cor); d.line(q+[q[0],q[1]],fill=INK+(255,),width=9,joint='curve')
W,H=1040,440
for n in[n for n in('relampago','chuva','caos','noite') if os.path.exists(f'{src}/copa_{n}.png')]:
    random.seed(4); im=corta(Image.open(f'{src}/copa_{n}.png').convert('RGB'),W,H,.55); c,d=camada(W,H); w,h=W*2,H*2
    if n=='relampago':
        for i in range(34): a=random.uniform(0,2*math.pi); r=random.uniform(.62,.8)*w; e=random.uniform(.006,.016); cx,cy=w*.55,h*.55; d.polygon([(cx+math.cos(a)*r*.62,cy+math.sin(a)*r*.36),(cx+math.cos(a-e)*w,cy+math.sin(a-e)*w),(cx+math.cos(a+e)*w,cy+math.sin(a+e)*w)],fill=(255,246,230,235))
        raio(d,w*.90,h*.24,150,(255,194,26,255)); raio(d,w*.80,h*.16,84,(200,255,46,255))
    if n=='chuva':
        for i in range(150): x,y=random.uniform(-50,w),random.uniform(-80,h); l=random.uniform(50,150); d.line([(x,y),(x-l*.28,y+l)],fill=(225,240,255,random.randint(90,190)),width=random.choice([3,4,6]))
    if n=='caos':
        estrela(d,w*.86,h*.24,150,(255,75,75,255)); estrela(d,w*.86,h*.24,92,(255,194,26,255)); estrela(d,w*.70,h*.13,84,(200,255,46,255))
    if n=='noite':
        d.ellipse([w*.80,h*.07,w*.80+190,h*.07+190],fill=(255,246,230,255)); d.ellipse([w*.80+48,h*.07-18,w*.80+220,h*.07+154],fill=(58,18,140,255))
        for i in range(26): x,y,s=random.uniform(w*.3,w),random.uniform(0,h*.35),random.uniform(4,9); d.polygon([(x,y-s*2),(x+s*.5,y-s*.5),(x+s*2,y),(x+s*.5,y+s*.5),(x,y+s*2),(x-s*.5,y+s*.5),(x-s*2,y),(x-s*.5,y-s*.5)],fill=(255,246,230,230))
    # sombra em retícula à esquerda, onde vai o texto
    g=26
    for yy in range(0,int(h/g/.88)+2):
        for xx in range(0,int(w*.56)//g+2):
            x=xx*g+(yy%2)*g/2; k=1-x/(w*.54); r=g*.80*max(0,min(1,k*1.2))
            if r>1.5: d.ellipse([x-r,yy*g*.88-r,x+r,yy*g*.88+r],fill=INK+(205,))
    poe(im,c).save(f'{out}/copa_{n}.webp',quality=88)
for f in sorted(os.listdir(src)):
    if f.startswith('p_') and f.endswith('.png'): corta(Image.open(f'{src}/{f}').convert('RGB'),760,480,.45).save(f'{out}/{f[:-4]}.webp',quality=86)
