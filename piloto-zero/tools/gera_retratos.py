"""Ficha de cada personagem (G) e versão 2D em vetor, usada só como rascunho.
Os retratos do jogo saem de escultor.py, que lê estas mesmas fichas.
Cada pessoa é uma combinação de peças vetoriais; o Chromium do Playwright transforma em PNG.
uso: python3 tools/gera_retratos.py [folha.png]"""
import os, sys, subprocess, json, tempfile
AQ=os.path.dirname(os.path.abspath(__file__)); OUT=os.path.join(AQ,'..','rascunho')
K='#1a0f2e'
def esc(c,f=.72):
    c=c.lstrip('#'); r=[int(c[i:i+2],16) for i in (0,2,4)]
    return '#%02x%02x%02x'%tuple(int(v*f+ (1-f)*w*.55) for v,w in zip(r,(60,20,90)))
def cla(c,f=.35):
    c=c.lstrip('#'); r=[int(c[i:i+2],16) for i in (0,2,4)]
    return '#%02x%02x%02x'%tuple(int(v+(255-v)*f) for v in r)
def p(d,f='none',s=9,k=K,x=''): return f'<path d="{d}" fill="{f}" stroke="{k}" stroke-width="{s}" stroke-linejoin="round" stroke-linecap="round" {x}/>'
def l(d,s=7,k=K): return p(d,'none',s,k)
ROSTO={
 'quadrado':'M158,190 L160,268 Q164,304 204,332 L236,344 L276,344 L308,332 Q348,304 352,268 L354,190 Q352,104 256,104 Q160,104 158,190Z',
 'fino':'M162,190 L166,254 Q176,300 236,348 Q256,358 276,348 Q336,300 346,254 L350,190 Q348,106 256,106 Q164,106 162,190Z',
 'redondo':'M156,196 Q150,270 184,310 Q216,344 256,344 Q296,344 328,310 Q362,270 356,196 Q350,106 256,106 Q162,106 156,196Z',
 'largo':'M150,190 L150,276 Q156,314 206,338 L236,346 L276,346 L306,338 Q356,314 362,276 L362,190 Q356,102 256,102 Q156,102 150,190Z'}
def olho(cx,m,tipo,iris):
    g=f'<g transform="translate({cx},228) scale({m},1)">'
    if tipo=='meia': g+=p('M-30,-3 L28,-7 Q26,13 2,15 Q-22,14 -30,-3Z','#fff',5)+f'<path d="M-9,-5 L15,-6 Q16,12 3,12 Q-9,10 -9,-5Z" fill="{iris}"/>'+l('M-34,-3 L31,-8',11)
    elif tipo=='fogo': g+=p('M-30,-10 L28,4 Q22,18 0,17 Q-22,14 -30,-10Z','#fff',5)+f'<circle cx="4" cy="6" r="9.5" fill="{iris}"/>'+l('M-34,-12 L31,3',11)
    elif tipo=='sorri': g+=l('M-28,8 Q0,-22 28,6',10)
    else: g+=p('M-29,4 Q-8,-24 27,-6 Q28,16 0,19 Q-22,18 -29,4Z','#fff',5)+f'<circle cx="3" cy="1" r="13" fill="{iris}"/><circle cx="3" cy="1" r="6" fill="{K}"/><circle cx="8" cy="-5" r="4.5" fill="#fff"/>'+l('M-32,5 Q-8,-26 30,-8',9)
    return g+'</g>'
def sobr(tipo,c):
    d={'reta':'M-36,-32 L30,-38 L32,-25 L-32,-20Z','brava':'M-38,-46 L30,-28 L26,-14 L-36,-32Z','alta':'M-34,-40 Q0,-62 34,-38 L30,-28 Q0,-46 -30,-29Z','grossa':'M-40,-34 L34,-46 L36,-26 L-34,-16Z'}
    o=''
    for cx,m in ((212,1),(300,-1)):
        t=tipo
        if tipo=='ironica': t='alta' if m<0 else 'reta'
        o+=f'<g transform="translate({cx},228) scale({m},1)">{p(d[t],c,4)}</g>'
    return o
BOCA={'canto':l('M226,304 Q262,312 294,290',8)+l('M292,284 L300,294',6),
 'riso':p('M216,290 Q256,300 298,286 Q292,328 258,328 Q226,326 216,290Z','#7a1236',7)+'<path d="M223,295 Q256,304 291,291 L288,304 Q256,314 228,307Z" fill="#fff"/>',
 'reta':l('M232,306 L284,304',8),'serio':l('M228,310 Q256,298 288,310',8),
 'dentes':p('M218,292 L298,288 Q292,320 258,320 Q226,320 218,292Z','#fff',7)+l('M222,306 L294,303',4)+l('M240,292 V318 M258,292 V320 M276,290 V316',3.5),
 'batom':p('M224,304 Q240,292 256,299 Q272,291 292,300 Q274,322 256,321 Q238,320 224,304Z','#d1204f',6)+l('M228,305 Q256,309 288,301',4),
 'sopro':p('M246,300 a14,11 0 1 0 28,0 a14,11 0 1 0 -28,0Z','#7a1236',6)}
# cabelo: (atrás, frente)
def cab(t,c,sel=None):
    e=esc(c); h=cla(c,.3); a=f=''
    if t=='topete':
        f=p('M150,212 Q132,120 206,86 Q196,64 178,58 Q270,20 344,66 Q398,96 360,214 L346,178 Q344,146 316,136 Q250,160 196,140 Q168,160 166,206Z',c)+l('M226,92 Q280,62 330,92',7,h)+l('M214,116 Q276,96 338,122',5,e)
    elif t=='curto':
        f=p('M152,206 Q142,84 256,78 Q370,84 360,206 L346,180 L342,146 Q300,128 256,130 Q210,128 170,146 L166,180Z',c)+l('M200,100 Q250,86 300,98',6,h)
    elif t=='afro':
        a=''.join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}" stroke="{K}" stroke-width="18"/>' for x,y,r in BO)+''.join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}"/>' for x,y,r in BO)
        f=p('M156,190 Q150,140 178,150 Q180,118 212,130 Q232,106 256,126 Q284,106 302,130 Q334,118 336,150 Q364,142 356,192 Q340,166 328,160 Q306,148 256,150 Q204,148 184,160 Q168,168 156,190Z',c,0)+l('M150,92 Q170,58 214,46',8,h)+l('M132,150 Q132,130 142,112',7,h)
    elif t=='longo':
        a=p('M256,60 Q126,60 132,220 Q134,330 96,404 Q160,420 198,372 L314,372 Q352,420 416,404 Q378,330 380,220 Q386,60 256,60Z',c)
        f=p('M154,232 Q140,72 256,68 Q372,72 358,232 Q348,164 284,112 Q270,152 206,172 Q168,190 154,232Z',c)+l('M190,122 Q220,90 262,86',7,h)
    elif t=='chanel':
        a=p('M256,58 Q118,58 128,210 Q132,280 118,322 Q160,346 190,318 L322,318 Q352,346 394,322 Q380,280 384,210 Q394,58 256,58Z',c)
        f=p('M150,226 Q138,70 256,66 Q374,70 362,226 L350,182 Q256,160 162,182Z',c)+l('M182,112 Q222,84 272,86',7,h)+l('M206,120 L200,166 M256,116 V162 M306,120 L312,166',4,e)
    elif t=='rabo':
        a=p('M330,92 Q440,60 446,176 Q448,262 404,316 Q410,232 372,190 Q340,150 330,92Z',c)+l('M380,112 Q418,150 414,232',6,h)
        f=p('M154,214 Q138,76 256,72 Q374,76 358,214 L344,170 Q318,130 256,128 Q196,130 168,170Z',c)+l('M196,104 Q236,84 290,92',7,h)+f'<circle cx="344" cy="104" r="15" fill="#ff4b4b" stroke="{K}" stroke-width="7"/>'
    elif t=='moicano':
        f=p('M154,204 Q148,120 212,104 L300,104 Q364,120 358,204 L346,160 Q300,130 256,132 Q210,130 166,160Z',esc(c,.6))+p('M204,140 L188,82 L216,96 L214,40 L246,74 L262,20 L282,72 L318,42 L306,98 L334,84 L308,140 Q256,118 204,140Z',c)+l('M236,110 L240,82 M262,104 L264,62 M288,110 L296,82',5,h)
    elif t=='trancas':
        a=''
        for x,m in ((140,1),(372,-1)):
            for i in range(6): a+=f'<ellipse cx="{x-m*(i%2)*6}" cy="{216+i*34}" rx="23" ry="21" fill="{c}" stroke="{K}" stroke-width="8"/>'
            a+=f'<circle cx="{x}" cy="424" r="13" fill="#ffc21a" stroke="{K}" stroke-width="7"/>'
        f=p('M150,216 Q136,74 256,70 Q376,74 362,216 L346,168 Q312,132 256,130 Q200,132 166,168Z',c)+l('M256,74 V128 M212,82 L206,138 M300,82 L306,138 M176,104 L176,156 M336,104 L336,156',5,e)
    elif t=='espeto':
        f=p('M150,214 L128,148 L160,152 L140,92 L186,106 L190,46 L236,82 L270,30 L292,80 L346,50 L340,108 L388,102 L362,152 L388,156 L360,216 L342,172 L318,184 L300,146 L268,178 L240,146 L212,184 L188,152 L168,184Z',c)+l('M206,98 L226,116 M286,98 L300,82',6,h)
    elif t=='grisalho':
        f=p('M154,232 L150,170 Q150,130 176,116 L172,176 L166,230Z M358,232 L362,170 Q362,130 336,116 L340,176 L346,230Z',c)
    elif t=='raspado':
        f=f'<path d="M160,190 Q158,106 256,106 Q354,106 352,190 L342,158 Q300,138 256,138 Q212,138 170,158Z" fill="{c}" opacity=".6"/>'
    elif t=='onda':
        a=p('M256,62 Q120,64 136,214 Q112,250 140,290 Q112,330 150,360 L200,350 L312,350 L362,360 Q400,330 372,290 Q400,250 376,214 Q392,64 256,62Z',c)
        f=p('M154,224 Q134,70 262,64 Q378,72 360,226 Q352,176 318,150 Q292,176 236,150 Q180,150 154,224Z',c)+l('M194,112 Q236,78 300,94',7,h)
    return a,f
BO=[(256,110,84),(176,130,62),(336,130,62),(136,196,50),(376,196,50),(150,256,40),(362,256,40),(210,72,50),(302,72,50)]
def ace(t,q):
    c1,c2=q['c']; a=f=''
    if t=='fone':   f=l('M146,226 Q128,54 256,52 Q384,54 366,226',20)+l('M146,226 Q128,54 256,52 Q384,54 366,226',8,c1)+p('M120,204 h34 v66 h-34 q-16,-32 0,-66Z',c1)+p('M392,204 h-34 v66 h34 q16,-32 0,-66Z',c1)+l('M134,268 Q140,318 206,322',9)+f'<circle cx="212" cy="322" r="11" fill="{K}"/>'
    if t=='bone':   f=p('M146,186 Q136,62 256,58 Q376,62 366,186 Q312,154 256,154 Q200,154 146,186Z',c1)+p('M150,186 Q256,136 362,186 L402,212 Q256,162 110,212Z',c2)+f'<circle cx="256" cy="108" r="25" fill="#fff" stroke="{K}" stroke-width="7"/>'+l('M256,97 a8,11 0 1 0 .1,0Z',6)
    if t=='bone_tras': f=p('M148,178 Q140,62 256,58 Q372,62 364,178 Q256,146 148,178Z',c1)+p('M214,152 Q256,112 298,152 Q256,144 214,152Z','#f0b48a',6)+l('M176,104 Q206,78 250,76',7,cla(c1,.4))
    if t=='oculos': f=''.join(p(f'M{x-38},208 L{x+38},208 Q{x+36},256 {x},256 Q{x-36},254 {x-38},208Z',K,6)+f'<path d="M{x-24},216 L{x-2},216 L{x-18},242 Q{x-27},234 {x-24},216Z" fill="{c2}"/>' for x in (212,300))+l('M250,214 H262 M174,212 L154,204 M338,212 L358,204',9)
    if t=='redondo_oc': f=''.join(f'<circle cx="{x}" cy="230" r="37" fill="#fff" fill-opacity=".25" stroke="{K}" stroke-width="9"/>' for x in (212,300))+l('M249,226 Q256,220 263,226 M175,226 L154,216 M337,226 L358,216',8)
    if t=='goggle': f=p('M146,132 Q256,96 366,132 L364,178 Q312,186 276,170 Q256,164 236,170 Q200,186 148,178Z',c2)+p('M168,140 Q210,122 244,130 L238,160 Q200,172 168,166Z','#45d9ff',6)+p('M344,140 Q302,122 268,130 L274,160 Q312,172 344,166Z','#45d9ff',6)+l('M184,146 L204,142',6,'#fff')+l('M286,140 L306,140',6,'#fff')
    if t=='bandana': f=p('M150,186 Q140,74 256,70 Q372,74 362,186 Q256,140 150,186Z',c2)+''.join(f'<circle cx="{x}" cy="{y}" r="7" fill="#fff"/>' for x,y in ((200,118),(240,98),(286,104),(322,130),(262,134),(220,146),(300,146)))+p('M356,170 L416,150 L402,186 L424,216 L362,192Z',c2)
    if t=='bigode': f=p('M256,286 Q226,268 196,292 Q176,308 160,290 Q168,330 212,322 Q244,318 256,302 Q268,318 300,322 Q344,330 352,290 Q336,308 316,292 Q286,268 256,286Z',q['h'],7)
    if t=='bigodao': f=p('M256,284 Q220,262 186,288 L170,334 Q206,332 226,314 L256,304 L286,314 Q306,332 342,334 L326,288 Q292,262 256,284Z',q['h'],7)
    if t=='barba':  a=p('M160,232 L164,280 Q170,330 214,352 Q256,372 298,352 Q342,330 348,280 L352,232 L336,268 Q320,284 292,280 Q256,270 220,280 Q192,284 176,268Z',q['h'],8)
    if t=='cavanha':a=p('M234,322 Q256,314 280,322 L270,356 Q256,366 242,356Z',q['h'],7)
    if t=='cicatriz': f=l('M306,180 L322,276',6,'#c2485a')+l('M302,204 L322,200 M308,252 L330,248',5,'#c2485a')
    if t=='sardas': f=''.join(f'<circle cx="{x}" cy="{y}" r="4" fill="{esc(q["p"],.7)}"/>' for x,y in ((186,264),(200,272),(210,260),(302,260),(314,272),(328,264)))
    if t=='curativo': f=f'<g transform="rotate(-14 306 272)">{p("M280,262 h54 v20 h-54Z","#ffe0b8",6)}{l("M300,262 v20 M314,262 v20",4)}</g>'
    if t=='pintura': f=p('M176,258 L214,252 L212,266 L178,274Z',c2,5)+p('M336,258 L298,252 L300,266 L334,274Z',c2,5)
    if t=='brinco': f=''.join(f'<circle cx="{x}" cy="280" r="12" fill="#ffc21a" stroke="{K}" stroke-width="6"/>' for x in (150,362))
    if t=='coroa':  f=p('M176,112 L160,36 L212,74 L256,18 L300,74 L352,36 L336,112 Q256,86 176,112Z','#ffc21a')+''.join(f'<circle cx="{x}" cy="{y}" r="9" fill="#ff4b4b" stroke="{K}" stroke-width="5"/>' for x,y in ((206,90),(256,80),(306,90)))
    if t=='cartola':f=p('M176,128 L166,10 Q256,-8 346,10 L336,128Z',K)+p('M174,96 L338,96 L336,128 L176,128Z',c2)+p('M108,134 Q256,96 404,134 Q256,166 108,134Z',K)+l('M196,24 L202,84',7,'#6a5a8e')
    if t=='monoculo': f=f'<circle cx="300" cy="230" r="36" fill="#fff" fill-opacity=".3" stroke="#ffc21a" stroke-width="9"/>'+l('M330,252 Q346,320 330,372',5,'#ffc21a')
    if t=='rugas':  f=l('M176,262 Q184,272 196,274 M336,262 Q328,272 316,274 M222,176 H290',5,esc(q['p'],.62))
    return a,f
def capacete(q):
    c1,c2=q['c']
    return p('M256,60 Q116,62 122,226 L130,306 Q150,358 256,360 Q362,358 382,306 L390,226 Q396,62 256,60Z',c1)+p('M224,61 Q256,58 288,61 L280,180 L232,180Z',c2,0)+l('M224,63 L232,176 M288,63 L280,176',7)+p('M128,196 Q256,150 384,196 L380,258 Q256,286 132,258Z','#241640')+'<path d="M150,204 Q200,180 250,178 L214,254 Q178,254 150,246Z" fill="%s"/>'%c2+l('M190,196 L174,240',8,'#fff')+l('M210,316 H302 M222,334 H290',8)+f'<circle cx="150" cy="210" r="13" fill="#fff" stroke="{K}" stroke-width="7"/><circle cx="362" cy="210" r="13" fill="#fff" stroke="{K}" stroke-width="7"/>'
def macacao(q):
    c1,c2=q['c']; e=esc(c1)
    g=p('M26,520 Q30,424 130,394 L204,366 L308,366 L382,394 Q482,424 486,520Z',c1)
    g+=f'<clipPath id="mc"><path d="M26,520 Q30,424 130,394 L204,366 L308,366 L382,394 Q482,424 486,520Z"/></clipPath><g clip-path="url(#mc)"><path d="M300,360 L352,400 L330,520 L500,520 L500,380Z" fill="{e}"/>'
    m=q.get('m',0)
    if m==0: g+=p('M88,404 L142,388 L186,520 L118,520Z',c2,7)+p('M424,404 L370,388 L326,520 L394,520Z',c2,7)
    elif m==1: g+=p('M20,446 L256,496 L492,446 L492,484 L256,536 L20,484Z',c2,7)
    elif m==2: g+=p('M-10,360 L256,360 L256,530 L-10,530Z',c2,7)
    g+='</g>'+p('M26,520 Q30,424 130,394 L204,366 L308,366 L382,394 Q482,424 486,520')
    g+=l('M256,424 V520',7)
    g+=p('M196,344 L170,388 L250,434 L256,424 L262,434 L342,388 L316,344Z',cla(c1,.15))+l('M182,384 L250,424 M330,384 L262,424',5,c2)
    return g
def pessoa(q):
    o='<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">'
    ro=ROSTO[q.get('r','fino')]; h=q.get('h','#2a1838'); P=q['p']
    a,f=cab(q.get('cab',''),h); ac=[ace(t,q) for t in q.get('a',[])]
    gi=q.get('g',-3)
    o+=f'<g transform="translate(0,14) rotate({gi} 256 350)">{a}</g>'+f'<g transform="translate(0,6)">{macacao(q)}</g>'
    if q.get('cap'): return o+f'<g transform="translate(0,14) rotate({gi} 256 350)">{capacete(q)}</g></svg>'
    o+=f'<g transform="translate(0,14)">'+p('M212,300 L208,372 Q256,412 304,372 L300,300Z',esc(P,.8))+'</g>'
    o+=f'<g transform="translate(0,14) rotate({gi} 256 350)">'
    for x in (152,360): o+=f'<ellipse cx="{x}" cy="238" rx="20" ry="27" fill="{P if x<200 else esc(P,.85)}" stroke="{K}" stroke-width="9"/>'
    o+=p(ro,P)+f'<clipPath id="r"><path d="{ro}"/></clipPath><g clip-path="url(#r)"><path d="M322,90 L318,196 L342,232 L318,262 L328,296 L272,360 L390,380 L390,80Z" fill="{esc(P,.8)}"/><path d="M150,100 H362 V166 Q256,150 150,182Z" fill="{esc(P,.86)}"/></g>'+p(ro)
    o+=''.join(x[0] for x in ac)
    if q.get('blush'): o+=''.join(f'<ellipse cx="{x}" cy="270" rx="19" ry="10" fill="#ff5a6e" opacity=".38"/>' for x in (190,322))
    i=q.get('i','#3a1d12')
    o+=olho(212,1,q.get('o',''),i)+olho(300,-1,q.get('o',''),i)
    if q.get('cil'): o+=l('M178,226 L166,214 M184,216 L174,202 M334,226 L346,214 M328,216 L338,202',6)
    o+=l({'reto':'M258,238 L244,276 Q254,284 270,278','largo':'M236,268 Q240,284 256,282 Q274,284 278,268','fino':'M256,240 L250,274 L264,277','gancho':'M254,226 Q276,256 268,278 Q256,286 244,276'}[q.get('n','reto')],7)
    o+=BOCA[q.get('b','canto')]+f+sobr(q.get('s','reta'),q.get('sc',h))+''.join(x[1] for x in ac)
    return o+'</g></svg>'
PELE=['#ffd9b8','#f5bd8f','#dc9a66','#b8733f','#8a5130','#5f3522']
G={
 # pilotos contratáveis
 'zero':dict(p=PELE[2],r='fino',cab='topete',h='#4a2380',o='',s='ironica',b='dentes',c=['#ff4b4b','#c8ff2e'],a=['curativo'],i='#2a8f5a'),
 'tita':dict(p=PELE[4],r='redondo',cab='afro',h='#2b1430',s='alta',b='riso',c=['#ffc21a','#6b3bff'],a=['brinco'],cil=1,n='largo',m=1,g=4),
 'beto':dict(p=PELE[1],r='largo',cab='curto',h='#8a4a22',s='grossa',b='dentes',c=['#2f6bff','#ffc21a'],a=['bandana','barba'],n='largo',o='meia'),
 'duda':dict(p=PELE[0],r='fino',cab='rabo',h='#ff7a2f',s='reta',b='canto',c=['#17c9b8','#fff6e6'],a=['sardas'],cil=1,i='#1b8f6a',m=1,g=-5),
 'yuki':dict(p=PELE[0],r='fino',cab='chanel',h='#1f2a6b',s='reta',b='reta',c=['#f4f0ff','#ff4b8b'],o='meia',cil=1,n='fino',m=2,g=3),
 'marta':dict(p=PELE[3],r='quadrado',cab='moicano',h='#ffe14d',s='brava',b='dentes',c=['#6b3bff','#ffe14d'],o='fogo',a=['pintura'],sc='#3a2210',i='#e08a00',n='largo'),
 'chico':dict(p=PELE[3],r='redondo',cab='curto',h='#241428',s='alta',b='riso',c=['#1f9fff','#c8ff2e'],a=['goggle'],m=1,n='largo',blush=1,g=5),
 'lola':dict(p=PELE[1],r='fino',cab='onda',h='#e0245e',s='ironica',b='batom',c=['#1a0f2e','#ff4b8b'],o='meia',cil=1,i='#6b3bff',n='fino',a=['brinco'],g=-6),
 'dante':dict(p=PELE[2],r='largo',cab='raspado',h='#2a1838',s='grossa',b='serio',c=['#5a6072','#ff4b2b'],o='fogo',a=['cicatriz','barba'],n='gancho',m=2,sc='#2a1838'),
 'nara':dict(p=PELE[4],r='fino',cab='trancas',h='#2b1430',s='brava',b='canto',c=['#1faa59','#ffe14d'],o='fogo',cil=1,i='#d8a000',n='largo',g=4),
 'iris':dict(p=PELE[1],r='redondo',cab='onda',h='#f1f0ff',s='alta',b='canto',c=['#ff8a1f','#1a0f2e'],a=['redondo_oc','rugas'],i='#1f6fff',sc='#cfcbe6',m=2),
 'aurora':dict(p=PELE[0],r='fino',cab='longo',h='#7df0e4',s='ironica',b='canto',c=['#ff4b8b','#7df0e4'],o='',cil=1,i='#b03bff',n='fino',a=['pintura'],sc='#2f9e94',g=-5),
 'otto':dict(p=PELE[1],r='quadrado',cab='curto',h='#ffd35a',s='brava',b='riso',c=['#6b1fd0','#ffc21a'],a=['coroa','cavanha'],sc='#b97a14',i='#1f6fff',m=1),
 'fantasma':dict(p=PELE[0],cap=1,c=['#f4f0ff','#17d4c2'],m=2,g=-4),
 # família e equipe
 'pai':dict(p=PELE[2],r='largo',cab='grisalho',h='#b9b3c9',s='grossa',b='reta',c=['#2f6bff','#fff6e6'],a=['bone','bigode','rugas'],n='largo',o='sorri',m=1,g=3),
 'livia':dict(p=PELE[3],r='fino',cab='chanel',h='#3a1626',s='alta',b='riso',c=['#17c9b8','#1a0f2e'],a=['fone'],cil=1,n='fino',m=2),
 # rivais do grid
 'fagundes':dict(p=PELE[1],r='quadrado',cab='topete',h='#4a2a16',s='brava',b='canto',c=['#2f6bff','#ffffff'],o='fogo',n='gancho'),
 'kira':dict(p=PELE[0],r='fino',cab='espeto',h='#ff4fa0',s='brava',b='canto',c=['#ff4fa0','#20242f'],o='fogo',cil=1,i='#1a0f2e',n='fino',sc='#8a1f55',a=['pintura'],m=2,g=5),
 'ferraz':dict(p=PELE[2],r='largo',cab='curto',h='#1a0f2e',s='grossa',b='dentes',c=['#ffb400','#1b1e28'],a=['oculos','cavanha'],n='largo',m=1,g=-6),
 'petrov':dict(p=PELE[0],r='quadrado',cab='raspado',h='#c9c4d6',s='reta',b='serio',c=['#e9edf5','#e0263a'],o='meia',a=['cicatriz'],i='#3a8fd0',sc='#a8a2ba'),
 'mare':dict(p=PELE[4],r='redondo',cab='onda',h='#1a5f7a',s='alta',b='riso',c=['#18c7c0','#0f2036'],o='',cil=1,n='largo',a=['sardas'],m=1),
 'bigode':dict(p=PELE[1],r='largo',cab='grisalho',h='#6b3a1a',s='grossa',b='reta',c=['#8a4a22','#ffd27a'],a=['bigodao','bone_tras'],n='largo',o='meia',g=4),
 'okafor':dict(p=PELE[5],r='quadrado',cab='curto',h='#140a1c',s='reta',b='canto',c=['#28a745','#f5f5f5'],n='largo',o='meia',a=['cavanha'],m=2),
 'ze':dict(p=PELE[3],r='fino',cab='espeto',h='#e6ff3a',s='ironica',b='dentes',c=['#8a3ffc','#e6ff3a'],o='',sc='#3a2210',g=-7),
 'lindqvist':dict(p=PELE[0],r='fino',cab='longo',h='#ffe9a0',s='reta',b='reta',c=['#76c7ff','#ffd400'],o='meia',cil=1,i='#1f8fd0',n='fino',sc='#c9a24a',m=1),
 'rocha':dict(p=PELE[2],r='largo',cab='moicano',h='#ff6a2b',s='brava',b='serio',c=['#5c6475','#ff6a2b'],o='fogo',a=['barba'],n='gancho',sc='#8a3010'),
 'nina':dict(p=PELE[2],r='redondo',cab='trancas',h='#5a2a16',s='alta',b='riso',c=['#ff7a3d','#203a7a'],cil=1,a=['bone'],i='#5a7a1a',g=5),
 'conde':dict(p='#e9d8e6',r='fino',cab='curto',h='#1a0f2e',s='ironica',b='canto',c=['#15171f','#c9a45c'],o='meia',a=['cartola','monoculo','bigode'],n='gancho',m=0,g=-3),
}
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True)
    d=tempfile.mkdtemp(); js=[]
    for n,q in G.items(): js.append([n,pessoa(q)])
    json.dump(js,open(d+'/a.json','w'))
    open(d+'/a.js','w').write("""const {chromium}=require('playwright');const fs=require('fs');(async()=>{const [,,j,out,folha]=process.argv;const a=JSON.parse(fs.readFileSync(j));const b=await chromium.launch();const p=await b.newPage({viewport:{width:384,height:384}});
for(const [n,s] of a){await p.setContent('<style>body{margin:0;background:transparent}svg{width:384px;height:384px;display:block}</style>'+s);await p.screenshot({path:out+'/'+n+'.png',omitBackground:true})}
if(folha){const c=['#c8ff2e','#ff4b4b','#17d4c2','#ffc21a','#8f6bff','#ff8fc0'];await p.setViewportSize({width:1680,height:960});await p.setContent('<style>body{margin:0;display:grid;grid-template-columns:repeat(7,240px)}svg{width:240px;height:240px}</style>'+a.map(([n,s],i)=>'<div style="background:'+c[i%6]+'">'+s.replaceAll('"mc"','"mc'+i+'"').replaceAll('#mc)','#mc'+i+')').replaceAll('"r"','"r'+i+'"').replaceAll('#r)','#r'+i+')')+'</div>').join(''));await p.screenshot({path:folha})}
await b.close()})()""")
    subprocess.run(['node',d+'/a.js',d+'/a.json',OUT]+sys.argv[1:2],check=True)
