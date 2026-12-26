"""Emblemas das ligas, logos das equipes e logotipo do jogo em quadrinho (assets/emblemas/*.png).
uso: python3 tools/gera_emblemas.py [folha.png]"""
import os, sys, math, json, subprocess, tempfile
AQ=os.path.dirname(os.path.abspath(__file__)); RA=os.path.join(AQ,'..'); OUT=os.path.join(RA,'assets','emblemas'); os.makedirs(OUT,exist_ok=True)
from gera_retratos import p,l,esc,cla,K
import base64
F=base64.b64encode(open(RA+'/assets/fonts/grande.woff2','rb').read()).decode()
def poly(cx,cy,r,n,rot=-90,r2=None):
    o=[]; m=n*(2 if r2 else 1)
    for i in range(m):
        a=math.radians(rot+360*i/m); q=r2 if r2 and i%2 else r; o.append(f'{cx+q*math.cos(a):.1f},{cy+q*math.sin(a):.1f}')
    return 'M'+' L'.join(o)+'Z'
def c(x,y,r,f,s=10): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{f}" stroke="{K}" stroke-width="{s}"/>'
def duas(d,cor,i):  # forma com metade direita sombreada
    return f'<clipPath id="{i}"><path d="{d}"/></clipPath>'+p(d,cor,14)+f'<g clip-path="url(#{i})"><path d="M256,0 H520 V520 H256Z" fill="{esc(cor,.8)}"/></g>'+p(d,'none',14)
def asa(m,cor,k,y=250):
    o=''
    for i in range(k):
        yy=y-60+i*44; w=200-i*34
        o=p(f'M{256+m*90},{yy} L{256+m*(90+w*.72)},{yy-46} Q{256+m*(110+w*.8)},{yy+4} {256+m*(80+w*.5)},{yy+34} L{256+m*90},{yy+44}Z',cor if i%2==0 else cla(cor,.35),11)+o
    return o
def liga(i):
    B,P_,O,T,D,M='#e8843c','#a9bbdb','#ffc21a','#17d4c2','#4b8dff','#ff4b8b'
    if i==0: # porca de roda
        return duas(poly(256,256,176,6,0),B,'a')+p(poly(256,256,132,6,0),cla(B,.35),9)
    if i==1: # escudo com pistões cruzados
        s=''.join(f'<g transform="rotate({r} 256 256)">{p("M232,40 h48 v60 h-48Z",cla(P_,.5),10)}{p("M244,100 h24 v320 h-24Z",esc(P_),10)}{l("M232,60 h48 M232,78 h48",6)}</g>' for r in (-45,45))
        return s+duas('M96,112 Q176,120 256,76 Q336,120 416,112 Q424,340 256,446 Q88,340 96,112Z',P_,'b')+p('M136,150 Q200,152 256,122 Q312,152 376,150 Q374,316 256,396 Q138,316 136,150Z',cla(P_,.45),9)
    if i==2: # roda alada
        return asa(-1,O,3)+asa(1,O,3)+c(256,256,150,K)+c(256,256,128,O,0)+c(256,256,112,cla(O,.4),9)
    if i==3: # escudo com asas e raio
        return asa(-1,cla(T,.5),4,236)+asa(1,cla(T,.5),4,236)+duas('M256,54 L404,120 L380,330 L256,458 L132,330 L108,120Z',T,'c')+p('M256,104 L362,150 L344,312 L256,404 L168,312 L150,150Z',cla(T,.45),9)
    if i==4: # diamante com louros
        lo=''.join(f'<g transform="rotate({m*(28+k*21)} 256 262)">{p("M256,40 Q292,66 256,112 Q220,66 256,40Z","#c8ff2e" if k%2 else "#ffc21a",9)}</g>' for m in (-1,1) for k in range(1,6))
        return lo+duas('M150,120 L362,120 L430,214 L256,440 L82,214Z',D,'d')+p('M150,120 L200,214 L256,120 L312,214 L362,120 M82,214 H430 M200,214 L256,440 L312,214',cla(D,.4),9)+p('M200,214 L256,120 L312,214 L256,440Z',cla(D,.55),9)
    return ''.join(f'<g transform="rotate({k*30} 256 270)">{p("M236,120 L256,14 L276,120Z","#ffc21a" if k%2 else "#fff6e6",9)}</g>' for k in range(12))+c(256,270,168,K)+c(256,270,150,M,0)+c(256,270,126,'#fff6e6',9)+p('M146,150 L128,40 L200,88 L256,18 L312,88 L384,40 L366,150 Q256,112 146,150Z','#ffc21a',12)+''.join(c(x,y,12,'#17d4c2',7) for x,y in ((190,118),(256,104),(322,118)))
DIV=['V','IV','III','II','I']
def tx(t,x,y,s,f,st=0): return f'<text x="{x}" y="{y}" font-family="G" font-size="{s}" text-anchor="middle" fill="{f}" stroke="{K}" stroke-width="{st}" paint-order="stroke" stroke-linejoin="round">{t}</text>'
def emblema(i,dv):
    y={0:256,1:250,2:256,3:246,4:268,5:270}[i]; q=DIV[dv] if i<5 else '0'
    s={0:150,1:130,2:128,3:124,4:120,5:190}[i]; s=s*(.86 if q=='III' else 1)
    o=liga(i)
    if i<5: # tachinhas: uma por divisão vencida
        for k in range(5):
            x=256+(k-2)*46; o+=c(x,474-abs(k-2)*7,15,'#c8ff2e' if k<=dv else '#fff6e6',8)
    return o+tx(q,250,y+s*.35,s,K)
def logo_eq(e):
    f={0:poly(256,256,214,40),1:'M56,96 H456 L416,416 H96Z',2:'M256,36 L456,130 L420,380 L256,476 L92,380 L56,130Z',3:poly(256,256,222,12,-90,186)}[e['f']]
    return duas(f,e['c1'],'e')+p('M20,330 L492,190 V290 L20,430Z',e['c2'],0,x='clip-path="url(#e)"')+p(f,'none',16)+tx(e['sig'],250,256+e.get('s',200)*.34,e.get('s',200),'#fff6e6' if e['c1'].lower()!='#f4f0ff' else '#ff4b8b',26)
EQ={'pai':dict(sig='0',c1='#ff4b4b',c2='#ffc21a',f=0,s=300),'posto':dict(sig='PA',c1='#1faa59',c2='#ffe14d',f=2),'padaria':dict(sig='PE',c1='#ff8a1f',c2='#5a2a16',f=0),'radio':dict(sig='RM',c1='#17c9b8',c2='#241640',f=1,s=180),'turbina':dict(sig='OT',c1='#6b3bff',c2='#c8ff2e',f=3,s=180),
 'cafe':dict(sig='CS',c1='#6b3a1a',c2='#ffb870',f=0),'volt':dict(sig='VE',c1='#ffd21a',c2='#1a0f2e',f=3,s=180),'carmim':dict(sig='EC',c1='#c8102e',c2='#ffc21a',f=2),'kobalt':dict(sig='KG',c1='#1f4fff',c2='#ff8a1f',f=1,s=180),'aurum':dict(sig='CA',c1='#33244e',c2='#ffc21a',f=2),'nexo':dict(sig='NZ',c1='#f4f0ff',c2='#17d4c2',f=0)}
def svg(b,w=512,h=512,v=None): return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="{v or f"0 0 {w} {h}"}">{b}</svg>'
def logo():
    # PILOTO + o zero como número de porta de carro
    fx=''.join(p(f'M{60+i*26},{250+i*42} H{196-i*2} l-10,24 H{48+i*26}Z',x,8) for i,x in enumerate(('#ff4b4b','#ffc21a','#17d4c2')))
    sm=lambda t,x,y,s,f:f'<text x="{x+9}" y="{y+11}" font-family="G" font-size="{s}" fill="{K}" stroke="{K}" stroke-width="34" stroke-linejoin="round">{t}</text><text x="{x}" y="{y}" font-family="G" font-size="{s}" fill="{f}" stroke="{K}" stroke-width="26" paint-order="stroke" stroke-linejoin="round">{t}</text>'
    return svg('<g transform="rotate(-4 450 200)">'+fx+sm('PILOTO',60,190,190,'#fff6e6')+sm('ZER',214,356,220,'#c8ff2e')+f'<g transform="translate(9,11)">{c(738,276,104,K,16)}</g>'+c(738,276,104,'#ff4b4b',16)+c(738,276,78,'#fff6e6',12)+tx('0',732,334,166,K)+'</g>',900,420)
if __name__=='__main__':
    a=[]
    for i in range(5):
        for d in range(5): a.append([f'liga_{i*5+d}',svg(emblema(i,d)),256,256])
    a.append(['liga_25',svg(emblema(5,0)),256,256])
    for k,e in EQ.items(): a.append(['eq_'+k,svg(logo_eq(e)),256,256])
    a.append(['logo',logo(),900,420])
    d=tempfile.mkdtemp(); json.dump(a,open(d+'/a.json','w'))
    open(d+'/a.js','w').write("""const {chromium}=require('playwright');const fs=require('fs');(async()=>{const [,,j,out,folha,F]=process.argv;const f=fs.readFileSync(F,'utf8');const a=JSON.parse(fs.readFileSync(j));const b=await chromium.launch();const p=await b.newPage();
const css='<style>@font-face{font-family:G;src:url(data:font/woff2;base64,'+f+')}body{margin:0;background:transparent}svg{display:block}</style>';
await p.setContent(css+'<span style="font-family:G">.</span>');await p.evaluate(()=>document.fonts.ready);
for(const [n,s,w,h] of a){await p.setViewportSize({width:w,height:h});await p.evaluate(([s,w,h])=>{document.body.innerHTML=s;const e=document.body.firstChild;e.style.width=w+'px';e.style.height=h+'px'},[s,w,h]);await p.screenshot({path:out+'/'+n+'.png',omitBackground:true})}
if(folha!='-'){await p.setViewportSize({width:1600,height:1130});await p.evaluate((a)=>{document.body.style='background:#fff6e6;margin:0';document.body.innerHTML=a.map(([n,s],i)=>{for(const q of 'abcde')s=s.replaceAll('id="'+q+'"','id="'+q+i+'"').replaceAll('url(#'+q+')','url(#'+q+i+')');return '<div style="display:inline-block;zoom:'+(n=='logo'?1:.38)+'">'+s+'</div>'}).join('')},a);await p.screenshot({path:folha})}
await b.close()})()""")
    open(d+'/f','w').write(F)
    subprocess.run(['node',d+'/a.js',d+'/a.json',OUT,(sys.argv[1:2] or ['-'])[0],d+'/f'],check=True)
