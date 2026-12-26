"""Monta o ícone do app com o retrato do Zero. uso: python3 tools/gera_icone_app.py (na raiz do projeto)"""
import numpy as np
from PIL import Image, ImageDraw
A='assets/'; N=1024
y,x=np.mgrid[0:N,0:N]; dx,dy=x-N*.5,y-N*.56; an=np.arctan2(dy,dx); r=np.hypot(dx,dy)/N
raio=(np.sin(an*14)>0)[...,None]; a=np.where(raio,np.array([255,196,26]),np.array([255,168,0])).astype(float)
g=22; px=(x+y)%(2*g)-g; py=(x-y)%(2*g)-g; pt=np.hypot(px,py)<np.clip((r-.30)*42,0,16); a=np.where(pt[...,None],np.array([255,90,60]),a)
bg=Image.fromarray(a.clip(0,255).astype('uint8')).convert('RGBA')
z=Image.open(A+'retratos/zero.png').convert('RGBA')
def frente(esc,base):
    w=int(N*esc); c=z.resize((w,w),Image.LANCZOS); o=Image.new('RGBA',(N,N)); al=c.split()[3]; k=max(6,int(w*.012)); s=Image.new('RGBA',(w,w),(26,15,46,255)); s.putalpha(al)
    p=((N-w)//2,int(base-w)); 
    for i in range(k,0,-2): o.alpha_composite(s,(p[0]+i,p[1]+i)) if p[1]+i>=0 else None
    o.alpha_composite(c,p); return o
# no ícone adaptável só o centro aparece sempre: rosto dentro dos 66% centrais, ombros vazam para fora
bg.resize((432,432),Image.LANCZOS).convert('RGB').save(A+'icon_fundo.png'); frente(.86,N*1.0).resize((432,432),Image.LANCZOS).save(A+'icon_frente.png')
full=Image.alpha_composite(bg,frente(1.0,N)); m=Image.new('L',(N,N)); d=ImageDraw.Draw(m); d.rounded_rectangle((0,0,N-1,N-1),220,fill=255); b=Image.new('RGBA',(N,N)); ImageDraw.Draw(b).rounded_rectangle((14,14,N-15,N-15),208,outline=(26,15,46,255),width=30); full.alpha_composite(b); full.putalpha(m)
full.resize((512,512),Image.LANCZOS).save(A+'icon.png'); full.resize((192,192),Image.LANCZOS).save(A+'icon_192.png')
