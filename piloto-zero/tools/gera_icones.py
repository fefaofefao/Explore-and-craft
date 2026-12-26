"""Gera os ícones SVG do jogo (assets/icons)."""
import os, math
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'icons')
os.makedirs(OUT, exist_ok=True)

def grad(i, a, b, x2=0, y2=1):
    return f'<linearGradient id="{i}" x1="0" y1="0" x2="{x2}" y2="{y2}"><stop offset="0" stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient>'
def salva(n, corpo, defs=''):
    open(f'{OUT}/{n}.svg', 'w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128"><defs>{defs}</defs>{corpo}</svg>')
def P(d, f='#fff', extra=''): return f'<path d="{d}" fill="{f}" {extra}/>'
def T(d, w=9, c='#fff', extra=''): return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" {extra}/>'
def C(x, y, r, f='#fff', extra=''): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{f}" {extra}/>'
def R(x, y, w, h, r=4, f='#fff', extra=''): return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{f}" {extra}/>'
def pol(cx, cy, r, n, rot=-90, r2=None):
    p = []
    m = n * (2 if r2 else 1)
    for i in range(m):
        a = math.radians(rot + 360 * i / m); q = r2 if (r2 and i % 2) else r
        p.append(f'{cx+q*math.cos(a):.1f},{cy+q*math.sin(a):.1f}')
    return 'M' + ' L'.join(p) + 'Z'

# --- símbolos brancos (recebem cor no jogo) ---
gear = ''.join(f'<rect x="55" y="10" width="18" height="26" rx="5" fill="#fff" transform="rotate({a} 64 64)"/>' for a in range(0, 360, 45))
salva('engrenagem', gear + '<path fill-rule="evenodd" fill="#fff" d="M64 24a40 40 0 1 0 .01 0ZM64 47a17 17 0 1 1 -.01 0Z"/>')
salva('voltar', T('M78 26 L40 64 L78 102', 14))
salva('mais', T('M64 28V100M28 64H100', 16))
salva('x', T('M34 34L94 94M94 34L34 94', 14))
salva('check', T('M26 68L52 94L102 36', 15))
salva('chave', P('M104 34 L88 50 L76 48 L74 36 L90 20 C76 14 60 22 56 36 C54 43 55 49 57 54 L22 88 C15 95 16 104 22 108 C28 114 36 113 41 107 L75 72 C92 78 114 62 108 38Z'))
salva('loja', T('M44 46V36a20 20 0 0 1 40 0V46', 9) + P('M24 44H104L98 104a8 8 0 0 1-8 7H38a8 8 0 0 1-8-7Z'))
salva('passe', T('M34 18V112', 10) + P('M40 22H106L90 45L106 68H40Z') )
salva('trofeu', P('M36 18H92V48C92 68 80 78 70 81V94H86V108H42V94H58V81C48 78 36 68 36 48Z') + T('M36 28H18C18 48 26 58 40 60M92 28H110C110 48 102 58 88 60', 8))
salva('radio', T('M22 70V60a42 42 0 0 1 84 0V70', 10) + R(14, 62, 24, 36, 9) + R(90, 62, 24, 36, 9) + T('M102 98C102 110 88 114 70 113', 7) + C(66, 113, 8))
salva('rebobinar', P('M62 28V100L14 64Z') + P('M114 28V100L66 64Z'))
salva('box', T('M20 104V52L64 22L108 52V104', 11) + C(64, 80, 24, 'none', 'stroke="#fff" stroke-width="10"') + C(64, 80, 6))
salva('raio', P('M74 8L26 72H58L48 120L102 50H68Z'))
salva('gota', P('M64 10C64 10 26 56 26 82a38 38 0 0 0 76 0C102 56 64 10 64 10Z'))
salva('sol', C(64, 64, 24) + ''.join(f'<rect x="59" y="10" width="10" height="20" rx="5" fill="#fff" transform="rotate({a} 64 64)"/>' for a in range(0, 360, 45)))
nuv = 'M36 82a22 22 0 0 1 2-44A30 30 0 0 1 95 44A20 20 0 0 1 94 82Z'
salva('nuvem', P(nuv, extra='transform="translate(0,6)"'))
salva('chuva', P(nuv, extra='transform="translate(0,-8)"') + T('M42 88L36 106M66 88L60 112M90 88L84 106', 8))
salva('cadeado', T('M42 56V40a22 22 0 0 1 44 0V56', 10) + R(28, 54, 72, 56, 10))
salva('estrela', P(pol(64, 68, 54, 5, -90, 24)))
salva('nemesis', '<path fill-rule="evenodd" fill="#fff" d="M64 12C34 12 18 34 18 60C18 76 26 86 38 92V110H54V98H58V110H70V98H74V110H90V92C102 86 110 76 110 60C110 34 94 12 64 12ZM43 50a12 12 0 1 1 -.01 0ZM85 50a12 12 0 1 1 -.01 0ZM64 72L72 86H56Z"/>')
salva('rapido', P('M16 30L62 64L16 98Z') + P('M64 30L110 64L64 98Z'))
salva('auto', R(24, 42, 80, 62, 16) + T('M64 40V22', 8) + C(64, 18, 9) + C(47, 70, 9, '#10162a') + C(81, 70, 9, '#10162a') + T('M50 90H78', 6, '#10162a') + R(10, 60, 10, 26, 5) + R(108, 60, 10, 26, 5))
salva('dado', '<g transform="rotate(-10 64 64)">' + R(24, 24, 80, 80, 18) + ''.join(C(x, y, 8, '#10162a') for x, y in [(44, 44), (84, 44), (64, 64), (44, 84), (84, 84)]) + '</g>')
salva('som', P('M18 48H40L68 22V106L40 80H18Z') + T('M84 46a26 26 0 0 1 0 36M98 32a46 46 0 0 1 0 64', 9))
salva('musica', T('M46 96V30L98 20V86', 9) + C(34, 96, 15) + C(86, 86, 15))
salva('vibra', R(42, 22, 44, 84, 9) + T('M26 44V84M12 54V74M102 44V84M116 54V74', 8))
salva('lixo', P('M30 40H98L92 110H36Z') + R(22, 24, 84, 12, 5) + R(50, 12, 28, 14, 5))
salva('escudo_s', P('M64 10L108 26V60C108 90 88 110 64 118C40 110 20 90 20 60V26Z'))
salva('relogio', '<path fill-rule="evenodd" fill="#fff" d="M64 12a52 52 0 1 0 .01 0ZM64 26a38 38 0 1 1 -.01 0Z"/>' + T('M64 40V66L82 78', 9))
salva('pincel', P('M108 14C112 18 112 24 108 30L72 76L54 60L96 16C100 12 105 11 108 14Z') + P('M48 66L66 82C64 104 44 114 16 110C30 102 26 88 32 76C36 68 42 66 48 66Z'))
salva('fundir', P(pol(32, 36, 22, 6)) + P(pol(96, 36, 22, 6)) + T('M40 62L56 80M88 62L72 80', 8) + P(pol(64, 98, 26, 6)))
salva('info', C(64, 28, 10) + R(54, 48, 20, 60, 8))
salva('seta_cima', P('M64 14L110 66H82V112H46V66H18Z'))
salva('equipar', P('M64 12L104 34V60H88L64 46L40 60H24V34Z') + P('M64 58L104 82V108L64 86L24 108V82Z'))
# --- peças ---
salva('motor', T('M36 42H72L84 56H98V92H78L68 100H42L34 90V62ZM50 42V28M36 28H66M98 66H112V84H98M34 72H18M18 60V86', 8))
salva('asa_t', T('M14 28H114V52M14 28V52M22 44H106M54 46V102M74 46V102M44 104H84', 8.5))
salva('asa_d', T('M64 16V74M52 24V74M76 24V74M12 78H116M12 66V98H34M116 66V98H94M34 90H94', 8.5))
salva('pneus', C(64, 64, 48, 'none', 'stroke="#fff" stroke-width="11"') + C(64, 64, 25, 'none', 'stroke="#fff" stroke-width="7"') + C(64, 64, 7) + T('M64 44V52M83 58L75 61M76 80L71 74M52 80L57 74M45 58L53 61', 6))
salva('carro', T('M56 10H72L76 44L92 56V94L78 100V114H50V100L36 94V56L52 44Z', 8) + T('M58 60H70V78H58Z', 7) + R(16, 26, 13, 26, 4) + R(99, 26, 13, 26, 4) + R(10, 80, 16, 30, 4) + R(102, 80, 16, 30, 4))

# --- moeda e gema ---
salva('moeda', C(64, 66, 54, '#9a5b00') + C(64, 62, 54, 'url(#a)') + C(64, 62, 41, 'url(#b)') + '<g transform="rotate(14 64 62)"><path fill-rule="evenodd" fill="#fff3bd" d="M64 32C48 32 44 44 44 62C44 80 48 92 64 92C80 92 84 80 84 62C84 44 80 32 64 32ZM64 44C70 44 72 50 72 62C72 74 70 80 64 80C58 80 56 74 56 62C56 50 58 44 64 44Z"/></g>' + T('M28 44a40 40 0 0 1 26 -22', 5, '#fff8d8'),
      grad('a', '#ffe06a', '#f0a010') + grad('b', '#eb9a10', '#ffc93a'))
salva('gema', P('M34 20H94L120 52L64 116L8 52Z', 'url(#a)') + P('M34 20L46 52H8Z', '#8df3ff') + P('M94 20L82 52H120Z', '#3fbcff') + P('M46 52H82L64 20Z', '#e8fdff') + P('M46 52H82L64 116Z', 'url(#b)') + P('M34 20H64L46 52Z', '#b9f8ff') + P('M64 20H94L82 52Z', '#79dcff'),
      grad('a', '#31c9ff', '#1462e8') + grad('b', '#5fdcff', '#2a86ff'))

salva('piloto', '<path fill-rule="evenodd" fill="#fff" d="M64 12C32 12 14 36 14 66V88C14 106 26 114 44 114H92C106 114 114 104 114 90V66C114 36 96 12 64 12ZM46 52H112V78H58C48 78 42 72 42 64C42 56 44 52 46 52Z"/>')
salva('rota', T('M30 108C30 84 98 92 98 68C98 46 40 58 40 34', 13) + C(30, 108, 12) + P('M40 4C26 4 18 14 18 25C18 38 40 54 40 54C40 54 62 38 62 25C62 14 54 4 40 4Z'))
salva('bandeira', T('M24 14V116', 10) + R(28, 18, 84, 62, 4) + ''.join(R(28 + x * 21, 18 + y * 20.6, 21, 20.6, 0, '#1a0f2e') for x in range(4) for y in range(3) if (x + y) % 2))
salva('video', '<path fill-rule="evenodd" fill="#fff" d="M22 24H106A12 12 0 0 1 118 36V92A12 12 0 0 1 106 104H22A12 12 0 0 1 10 92V36A12 12 0 0 1 22 24ZM52 42V86L88 64Z"/>')
O_ = 'stroke="#1a0f2e" stroke-width="9" stroke-linejoin="round"'
salva('moeda', C(64, 64, 55, '#ffc21a', O_) + C(64, 64, 36, '#ffe68a', 'stroke="#d18400" stroke-width="7"') + '<path fill-rule="evenodd" fill="#1a0f2e" transform="rotate(14 64 64)" d="M64 40C52 40 49 50 49 64C49 78 52 88 64 88C76 88 79 78 79 64C79 50 76 40 64 40ZM64 51C67 51 68 56 68 64C68 72 67 77 64 77C61 77 60 72 60 64C60 56 61 51 64 51Z"/>')
salva('gema', P('M34 18H94L120 52L64 114L8 52Z', '#17d4c2', O_) + P('M40 25H88L80 50H48Z', '#c9fff5') + P('M48 53H80L64 100Z', '#7df0e4') + T('M15 52H113', 5, '#1a0f2e'))
salva('ficha', '<g transform="rotate(-14 64 64)">' + P('M10 34H118V54A11 11 0 0 0 118 76V96H10V76A11 11 0 0 0 10 54Z', '#ff4b8b', O_) + T('M88 40V92', 5, '#1a0f2e', 'stroke-dasharray="7 11"') + P(pol(50, 66, 22, 5, -90, 10), '#fff6e6') + '</g>')

# --- cartas (coloridas) ---
esc = 'opacity=".35"'
salva('c_curvas', T('M20 112C20 58 48 38 108 36', 30, '#2b3350') + T('M20 112C20 58 48 38 108 36', 24, '#4a5578') + T('M4 108C4 44 38 20 108 18', 9, '#fff') + T('M4 108C4 44 38 20 108 18', 9, '#ff4b4b', 'stroke-dasharray="12 16"') + T('M30 104C32 72 52 54 88 52', 9, '#d8ff3e') + P('M82 34L112 52L82 72Z', '#d8ff3e'))
salva('c_motor', C(64, 70, 50, '#26304f') + T('M27 92a44 44 0 1 1 74 0', 11, 'url(#a)') + T('M64 70L92 42', 9, '#fff') + C(64, 70, 10, '#fff') + T('M48 104H80', 8, '#ff5a36'), grad('a', '#42e6ff', '#ff3d5a', 1, 0))
salva('c_acel', P('M78 4L22 72H56L44 124L108 48H72Z', 'url(#a)') + P('M78 4L22 72H40L84 10Z', '#fff7b8', 'opacity=".7"'), grad('a', '#ffe95a', '#ff9a14'))
salva('c_vacuo', T('M12 40H76a17 17 0 1 0-17-17M12 64H98a16 16 0 1 1-16 16M12 88H58a14 14 0 1 1-14 14', 11, 'url(#a)'), '<linearGradient id="a" gradientUnits="userSpaceOnUse" x1="10" y1="0" x2="110" y2="0"><stop offset="0" stop-color="#2a86ff"/><stop offset="1" stop-color="#9df4ff"/></linearGradient>')
salva('c_embalo', P('M64 6L112 54H86L64 32L42 54H16Z', '#d8ff3e') + P('M64 42L112 90H86L64 68L42 90H16Z', '#8be32b') + P('M64 78L108 122H82L64 104L46 122H20Z', '#3fae3a'))
salva('c_borracha', C(64, 64, 56, '#1c2133') + C(64, 64, 56, 'none', 'stroke="#ff4b4b" stroke-width="5" stroke-dasharray="52 36" transform="scale(.8) translate(16 16)"') + C(64, 64, 30, '#c9d2e8') + C(64, 64, 22, '#5c6788') + P(pol(64, 64, 13, 6), '#ffc02e'))
salva('c_regen', R(18, 36, 84, 58, 12, '#26304f') + R(102, 52, 12, 26, 4, '#26304f') + R(27, 45, 16, 40, 4, '#3dff9e') + R(48, 45, 16, 40, 4, '#3dff9e') + R(69, 45, 16, 40, 4, '#1c9d63') + P('M70 26L46 68H62L56 104L86 58H68Z', '#fff'))
salva('c_azarao', P('M64 118C24 118 14 84 30 58C36 70 44 70 46 62C40 38 56 18 76 6C72 28 92 38 100 58C114 90 100 118 64 118Z', 'url(#a)') + P('M64 118C46 118 38 102 48 86C54 78 62 74 64 60C78 72 88 84 84 100C82 112 74 118 64 118Z', '#ffe667'), grad('a', '#ff3d6e', '#ff8a1e'))
salva('c_fuga', P('M16 44L36 64L64 24L92 64L112 44L102 100H26Z', 'url(#a)') + R(26, 104, 76, 12, 4, '#ffb01f') + C(64, 84, 8, '#ff3d5a') + C(42, 86, 5, '#42e6ff') + C(86, 86, 5, '#42e6ff') + C(16, 40, 7, '#ffe06a') + C(64, 19, 8, '#ffe06a') + C(112, 40, 7, '#ffe06a'), grad('a', '#ffe06a', '#ff9d14'))
salva('c_anfibio', P('M64 6C64 6 22 54 22 80a42 42 0 0 0 84 0C106 54 64 6 64 6Z', 'url(#a)') + T('M42 78a22 22 0 0 0 16 22', 8, '#e6fbff') + T('M44 60H84M50 74H90M44 88H80', 0.01, '#fff'), grad('a', '#8cf0ff', '#1b6bff'))
salva('c_nitro', '<g transform="rotate(38 64 64)">' + R(42, 30, 44, 78, 18, 'url(#a)') + R(54, 12, 20, 22, 5, '#c9d2e8') + R(48, 8, 32, 10, 5, '#7c88a8') + R(42, 56, 44, 24, 0, '#fff') + R(49, 38, 8, 62, 4, '#9fe0ff', esc) + '</g>' + T('M56 74L66 58V72H74L62 88V74Z', 4, '#1b6bff'), grad('a', '#3fb8ff', '#1340d8'))
salva('c_foguete', '<g transform="rotate(45 64 64)">' + P('M50 92L64 126L78 92Z', '#ffb01f') + P('M56 92L64 112L72 92Z', '#fff3bd') + P('M44 66L24 94L46 90ZM84 66L104 94L82 90Z', '#d1263c') + P('M64 0C86 20 88 52 82 94H46C40 52 42 20 64 0Z', 'url(#a)') + P('M64 0C75 10 80 22 83 34H45C48 22 53 10 64 0Z', '#ff3d5a') + C(64, 52, 10, '#2b6bff', 'stroke="#fff" stroke-width="5"') + '</g>', grad('a', '#ffffff', '#aebad6', 1, 0))
salva('c_emp', C(64, 64, 54, 'none', 'stroke="#7b4dff" stroke-width="7" stroke-dasharray="60 24"') + C(64, 64, 38, 'none', 'stroke="#c46bff" stroke-width="7" stroke-dasharray="40 19"') + C(64, 64, 22, 'url(#a)') + P('M68 46L52 68H62L58 84L78 60H67Z', '#fff'), grad('a', '#ff7bf2', '#6a2bff'))
salva('c_oleo', P('M22 96C6 84 20 66 38 70C40 54 66 50 74 64C92 54 114 64 106 80C126 88 116 110 96 106C86 120 60 122 50 110C36 116 20 110 22 96Z', 'url(#b)') + P('M42 88C50 80 64 82 70 88', 'none', 'stroke="#d9c8ff" stroke-width="7" stroke-linecap="round"') + P('M64 4C64 4 46 28 46 40a18 18 0 0 0 36 0C82 28 64 4 64 4Z', 'url(#a)') + T('M55 40a9 9 0 0 0 7 9', 4, '#fff'), grad('a', '#a98bff', '#4a35a8') + grad('b', '#5a4a9e', '#2b2352'))
salva('c_escudo', P('M64 6L114 24V60C114 94 92 114 64 124C36 114 14 94 14 60V24Z', '#0e7fc4') + P('M64 18L103 32V61C103 87 86 103 64 112Z', '#58e0ff') + P('M64 18L25 32V61C25 87 42 103 64 112Z', '#28b4f5') + T('M46 62L60 78L86 46', 10, '#fff'))
salva('c_ima', '<g transform="rotate(45 64 64)">' + P('M20 28H48V70a16 16 0 0 0 32 0V28H108V70a44 44 0 0 1-88 0Z', 'url(#a)') + R(20, 22, 28, 22, 2, '#eef2fb') + R(80, 22, 28, 22, 2, '#eef2fb') + '</g>' + T('M92 8L88 20M112 24L100 28M120 48L108 46', 6, '#ffe95a'), grad('a', '#ff4b5f', '#c4123a'))
salva('alvo', C(64, 64, 50, 'none', 'stroke="#fff" stroke-width="13"') + C(64, 64, 25, 'none', 'stroke="#fff" stroke-width="12"') + C(64, 64, 8))
salva('sede', P('M14 116V52L42 34V52L70 34V52L98 34V20h16v96ZM30 74v14h16V74ZM56 74v14h16V74ZM82 74v14h16V74Z', '#fff', 'fill-rule="evenodd"'))
print(len(os.listdir(OUT)), 'arquivos')
