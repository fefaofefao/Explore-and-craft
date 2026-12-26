"""Monta o ícone do app a partir da foto do carro (tests/telas.tscn -- pasta icone)."""
import sys, numpy as np
from PIL import Image, ImageDraw, ImageFilter
car=Image.open(sys.argv[1]).convert('RGBA'); car=car.crop(car.getbbox())
A='assets/'; N=864
def fundo():
    y,x=np.mgrid[0:N,0:N]/N
    a=np.array([20,32,78]);b=np.array([8,12,30]); t=np.clip(np.hypot(x-.5,y-.42)*1.5,0,1)[...,None]
    im=Image.fromarray((a*1.6*(1-t)+b*t).clip(0,255).astype('uint8')).convert('RGBA'); d=ImageDraw.Draw(im,'RGBA')
    for k,c in enumerate([(216,255,62,255),(150,200,20,255),(90,130,12,180)]):   # faixas de velocidade
        x0=250+k*120; d.polygon([(x0+230,-10),(x0+300,-10),(x0-190,N+10),(x0-260,N+10)],fill=c)
    return im
def frente(esc):
    w=int(N*esc); c=car.resize((w,int(car.height*w/car.width)),Image.LANCZOS); o=Image.new('RGBA',(N,N)); p=((N-w)//2,(N-c.height)//2+10)
    s=Image.new('RGBA',(N,N)); s.paste((0,0,0,170),(p[0],p[1]+22),c.split()[3]); o=Image.alpha_composite(o,s.filter(ImageFilter.GaussianBlur(14))); o.alpha_composite(c,p); return o
bg=fundo(); fg=frente(.62)
bg.resize((432,432),Image.LANCZOS).convert('RGB').save(A+'icon_fundo.png'); fg.resize((432,432),Image.LANCZOS).save(A+'icon_frente.png')
full=Image.alpha_composite(bg,frente(.93)); m=Image.new('L',(N,N)); ImageDraw.Draw(m).rounded_rectangle((0,0,N-1,N-1),190,fill=255); full.putalpha(m); full.resize((512,512),Image.LANCZOS).save(A+'icon.png'); full.resize((192,192),Image.LANCZOS).save(A+'icon_192.png')
