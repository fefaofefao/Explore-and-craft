"""Números do carro e letras do pneu (assets/carro/decalque.png e pneu.png). uso: python3 tools/gera_decalque.py (na raiz)"""
import io, glob, sys
from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFont
f=TTFont(glob.glob('assets/fonts/grande*.woff2')[0]); f.flavor=None; b=io.BytesIO(); f.save(b)
F=lambda t:ImageFont.truetype(io.BytesIO(b.getvalue()),t)
d=Image.new('L',(1024,256)); g=ImageDraw.Draw(d)
for i in range(10): g.text((i*102+51,64),str(i),255,F(124),anchor='mm')
g.text((256,192),'ZERO',255,F(150),anchor='mm'); g.text((768,192),'PZ',255,F(140),anchor='mm')
d.save('assets/carro/decalque.png')
p=Image.new('L',(1024,64)); g=ImageDraw.Draw(p); g.text((256,32),'ZERO',255,F(66),anchor='mm'); 
for k in range(4): x=560+k*110; g.polygon([(x+14,8),(x+84,8),(x+70,56),(x,56)],255)
p.save('assets/carro/pneu.png')
