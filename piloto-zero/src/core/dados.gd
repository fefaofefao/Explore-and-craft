extends Node
## Conteúdo e balanceamento do jogo: peças, cartas, fusões, pistas, ligas.

## Enquanto for true, moedas e gemas são grátis nos botões "+" e na loja.
## Trocar para false antes de publicar na Play Store.
const MODO_TESTE := true

# ---------- PEÇAS ----------
const SLOTS := ["motor", "asa_t", "asa_d", "pneus", "carro"]
const SLOT_INFO := {
	"motor": {"nome": "Motor", "attr": "Velocidade", "icone": "motor"},
	"asa_t": {"nome": "Asa traseira", "attr": "Aceleração", "icone": "asa_t"},
	"asa_d": {"nome": "Asa dianteira", "attr": "Curvas", "icone": "asa_d"},
	"pneus": {"nome": "Pneus", "attr": "Durabilidade", "icone": "pneus"},
	"carro": {"nome": "Carroceria", "attr": "Vácuo", "icone": "carro"},
}
const GRAU_MAX := 10
const GRAU_VALOR := [0, 5, 8, 12, 17, 23, 30, 38, 47, 58, 72]
const GRAU_NOME := ["", "Básico", "Comum", "Incomum", "Raro", "Elite", "Épico", "Heroico", "Lendário", "Mítico", "Singular"]
const GRAU_COR := [
	Color("6b7390"), Color("aab2c8"), Color("7fd45a"), Color("2fc79a"), Color("3aa8ff"), Color("5f6bff"),
	Color("b15cff"), Color("ff4fb0"), Color("ffb01f"), Color("ff5a36"), Color("5ff6ff"),
]
## Talentos: aparecem em peças de grau 3 ou mais.
const TALENTOS := {
	"largada": {"nome": "Largada relâmpago", "desc": "Largada 40% mais forte"},
	"sorte": {"nome": "Mão boa", "desc": "Cartas raras aparecem mais"},
	"rebobina": {"nome": "Relógio extra", "desc": "+1 Rebobinar por corrida"},
	"box": {"nome": "Equipe veloz", "desc": "Pit stop 30% mais rápido"},
	"bateria": {"nome": "Bateria densa", "desc": "Modo Ataque gasta 25% menos"},
	"blindagem": {"nome": "Blindagem", "desc": "Golpes duram 35% menos"},
	"patrocinio": {"nome": "Logo premium", "desc": "+15% de moedas na corrida"},
	"troca": {"nome": "Segunda chance", "desc": "+1 troca de cartas por corrida"},
}
const CUSTO_SORTEIO := 50

func sorteios_para_nivel(nv: int) -> int:
	return 8 + nv * 5

## Probabilidade (%) de cada grau (índice 0 = grau 1) conforme o nível de sorteio.
func probabilidades(nv: int) -> Array[float]:
	var centro := 0.6 + nv * 0.42
	var p: Array[float] = []
	var soma := 0.0
	for g in range(1, 9):
		var dist := g - centro
		var peso := exp(-dist * dist / (1.1 if dist > 0 else 1.9))
		if g > 2 + nv / 2 + 1:
			peso = 0.0
		p.append(peso)
		soma += peso
	for i in p.size():
		p[i] = p[i] / soma * 100.0
	return p

# ---------- CARTAS ----------
const RARIDADE := ["Comum", "Raro", "Épico", "Lendário"]
const RAR_COR := [Color("b9c2dc"), Color("45b4ff"), Color("c46bff"), Color("ffc02e")]
## v = valor por raridade. tipo P = passiva, A = ativa (cd em segundos).
const CARTAS := {
	"curvas": {"nome": "Curva limpa", "tipo": "P", "desc": "Entra e sai das curvas mais rápido", "txt": "Curvas +%d%%", "v": [4, 6, 9, 13]},
	"motor": {"nome": "Giro alto", "tipo": "P", "desc": "Aumenta a velocidade máxima", "txt": "Velocidade +%d%%", "v": [2, 3, 5, 7]},
	"acel": {"nome": "Arrancada", "tipo": "P", "desc": "Recupera a velocidade depois de frear", "txt": "Aceleração +%d%%", "v": [18, 28, 42, 60]},
	"vacuo": {"nome": "Sombra", "tipo": "P", "desc": "Vácuo mais forte atrás de rivais", "txt": "Vácuo +%d%%", "v": [50, 80, 120, 180]},
	"embalo": {"nome": "Embalo", "tipo": "P", "desc": "Cada ultrapassagem dá impulso por 2,5 s", "txt": "Impulso +%d%%", "v": [8, 12, 17, 24]},
	"borracha": {"nome": "Borracha dura", "tipo": "P", "desc": "Os pneus gastam bem menos", "txt": "Desgaste −%d%%", "v": [18, 26, 36, 50]},
	"regen": {"nome": "Regeneração", "tipo": "P", "desc": "A bateria recarrega sozinha mais rápido", "txt": "Recarga +%d%%", "v": [40, 65, 100, 150]},
	"azarao": {"nome": "Azarão", "tipo": "P", "desc": "Mais rápido enquanto está do 5º para trás", "txt": "Velocidade +%d%%", "v": [4, 6, 9, 13]},
	"fuga": {"nome": "Fuga", "tipo": "P", "desc": "Mais rápido enquanto está no pódio", "txt": "Velocidade +%d%%", "v": [3, 4, 6, 9]},
	"anfibio": {"nome": "Anfíbio", "tipo": "P", "desc": "Anda melhor no molhado, com qualquer pneu", "txt": "Aderência na chuva +%d%%", "v": [8, 11, 15, 20]},
	"nitro": {"nome": "Nitro", "tipo": "A", "desc": "Explosão de velocidade por 2 s", "txt": "Velocidade +%d%%", "v": [18, 24, 32, 42], "cd": 14.0},
	"foguete": {"nome": "Foguete", "tipo": "A", "desc": "Atinge o carro logo à frente", "txt": "Freia o alvo em %d%%", "v": [32, 40, 50, 62], "cd": 16.0},
	"emp": {"nome": "Pulso", "tipo": "A", "desc": "Desacelera todos os carros por perto", "txt": "Lentidão %d%%", "v": [14, 18, 24, 32], "cd": 18.0},
	"oleo": {"nome": "Óleo", "tipo": "A", "desc": "Deixa uma mancha que faz rodar", "txt": "Escorregão de %d%%", "v": [35, 44, 54, 66], "cd": 15.0},
	"escudo": {"nome": "Escudo", "tipo": "A", "desc": "Bloqueia o próximo golpe e dá impulso", "txt": "Impulso ao bloquear +%d%%", "v": [10, 14, 19, 26], "cd": 13.0},
	"ima": {"nome": "Ímã", "tipo": "A", "desc": "Puxa você e segura o rival da frente", "txt": "Tração +%d%%", "v": [14, 19, 26, 35], "cd": 16.0},
}
## Fusões: ter as duas cartas desperta um poder extra.
const FUSOES := {
	"estilingue": {"nome": "ESTILINGUE", "a": "curvas", "b": "acel", "desc": "Toda saída de curva vira um impulso"},
	"hipervacuo": {"nome": "HIPERVÁCUO", "a": "nitro", "b": "vacuo", "desc": "O vácuo recarrega o Nitro 3× mais rápido"},
	"tempestade": {"nome": "TEMPESTADE", "a": "foguete", "b": "emp", "desc": "O Foguete atinge os 3 carros à frente"},
	"espelho": {"nome": "ESPELHO", "a": "escudo", "b": "oleo", "desc": "O Escudo devolve o golpe a quem atacou"},
	"cacador": {"nome": "CAÇADOR", "a": "ima", "b": "embalo", "desc": "Ultrapassar adianta as ativas em 5 s"},
	"perpetuo": {"nome": "MOTO PERPÉTUO", "a": "regen", "b": "motor", "desc": "Modo Ataque gasta metade da bateria"},
	"casca": {"nome": "CASCA GROSSA", "a": "borracha", "b": "anfibio", "desc": "Os pneus nunca passam de 50% de desgaste"},
	"fenix": {"nome": "FÊNIX", "a": "azarao", "b": "fuga", "desc": "Os dois bônus valem em qualquer posição"},
}

func fusao_de(a: String, b: String) -> String:
	for f in FUSOES:
		if (FUSOES[f].a == a and FUSOES[f].b == b) or (FUSOES[f].a == b and FUSOES[f].b == a):
			return f
	return ""

# ---------- PNEUS DE CORRIDA ----------
const COMPOSTOS := {
	"macio": {"nome": "Macio", "desc": "Rápido, gasta logo", "cor": Color("ff4b4b"), "grip": 1.045, "gasto": 0.30},
	"duro": {"nome": "Duro", "desc": "Aguenta a corrida toda", "cor": Color("f3f5fa"), "grip": 1.0, "gasto": 0.17},
	"chuva": {"nome": "Chuva", "desc": "Só rende no molhado", "cor": Color("38b6ff"), "grip": 0.93, "gasto": 0.26},
}

# ---------- LIGAS ----------
const LIGAS := ["Bronze", "Prata", "Ouro", "Platina", "Diamante", "Mestre"]
const LIGA_COR := [Color("d98a4e"), Color("c3cfe2"), Color("ffc93c"), Color("4fe0c8"), Color("6fb1ff"), Color("ff5c8a")]
const DIV := ["V", "IV", "III", "II", "I"]
const PONTOS_DIV := 40
const PONTOS_POS := [20, 14, 10, 7, 3, 0, -3, -6]
const MOEDAS_POS := [140, 105, 80, 65, 50, 40, 32, 25]

func liga_nome(n: int) -> String:
	if n >= 25:
		return "Mestre " + str(n - 24)
	return LIGAS[n / 5] + " " + DIV[n % 5]

func liga_idx(n: int) -> int:
	return mini(n / 5, 5)

## Força média dos rivais (na mesma escala da nota do carro).
func forca_rivais(n: int) -> float:
	return 3.0 + n * 1.55 + pow(n, 1.55) * 0.12

# ---------- PISTAS ----------
## pts: traçado visto de cima (metros). A largada é o primeiro ponto, rumo ao segundo.
const PISTAS := [
	{"id": "baia", "nome": "Baía Aurora", "tema": "costa", "bonus": "Vácuo mais forte", "efeito": "vacuo", "chuva": 0.35, "seed": 3, "relevo": 3.0,
		"pts": [[0,0],[80,0],[165,0],[235,18],[262,75],[225,120],[165,128],[150,170],[195,215],[175,268],[105,275],[62,225],[20,190],[-45,205],[-100,250],[-165,232],[-180,170],[-140,120],[-165,75],[-225,60],[-228,12],[-170,0],[-80,0]]},
	{"id": "serra", "nome": "Serra Nublada", "tema": "serra", "bonus": "Curvas valem mais", "efeito": "curvas", "chuva": 0.5, "seed": 8, "relevo": 9.0,
		"pts": [[0,0],[85,0],[170,0],[230,-20],[245,-75],[200,-110],[140,-95],[85,-110],[90,-165],[150,-190],[205,-215],[190,-270],[120,-285],[50,-262],[0,-215],[-40,-160],[-95,-130],[-150,-165],[-205,-160],[-225,-100],[-215,-35],[-165,0],[-80,0]]},
	{"id": "canion", "nome": "Cânion Rubro", "tema": "canion", "bonus": "Pneus gastam mais", "efeito": "gasto", "chuva": 0.08, "seed": 12, "relevo": 6.0,
		"pts": [[0,0],[90,0],[185,0],[265,8],[310,60],[290,120],[220,135],[150,120],[95,150],[120,205],[190,235],[180,290],[105,300],[20,275],[-50,235],[-75,175],[-130,150],[-205,165],[-250,120],[-245,45],[-185,3],[-90,0]]},
	{"id": "neon", "nome": "Neo Paulista", "tema": "neon", "bonus": "Cartas ativas recarregam rápido", "efeito": "ativas", "chuva": 0.45, "seed": 21, "relevo": 1.0,
		"pts": [[0,0],[80,0],[160,0],[215,0],[238,28],[238,90],[215,118],[150,120],[125,145],[125,195],[100,222],[30,222],[-20,215],[-45,180],[-45,130],[-75,102],[-140,102],[-170,128],[-172,180],[-200,205],[-245,190],[-255,130],[-252,50],[-225,8],[-165,0],[-80,0]]},
	{"id": "neve", "nome": "Lago de Gelo", "tema": "neve", "bonus": "Tração reduzida para todos", "efeito": "gelo", "chuva": 0.0, "seed": 33, "relevo": 5.0,
		"pts": [[0,0],[85,0],[175,0],[240,-25],[255,-90],[215,-140],[230,-200],[200,-255],[130,-262],[90,-210],[95,-150],[55,-108],[0,-125],[-20,-185],[-65,-235],[-135,-240],[-180,-195],[-165,-135],[-195,-85],[-235,-45],[-215,-5],[-160,0],[-80,0]]},
	{"id": "selva", "nome": "Trilha Esmeralda", "tema": "selva", "bonus": "Chuva quase certa", "efeito": "nada", "chuva": 0.85, "seed": 41, "relevo": 7.0,
		"pts": [[0,0],[90,0],[180,0],[250,22],[275,85],[240,140],[175,150],[110,130],[50,110],[5,140],[15,200],[70,235],[60,290],[-10,300],[-75,265],[-95,205],[-145,175],[-210,195],[-262,160],[-265,85],[-230,20],[-165,0],[-80,0]]},
]

func pista(id: String) -> Dictionary:
	for p in PISTAS:
		if p.id == id:
			return p
	return PISTAS[0]

# ---------- PILOTOS ----------
const RIVAIS := [
	{"nome": "V. Fagundes", "cor": Color("2f6bff"), "cor2": Color("ffffff"), "estilo": "agressivo"},
	{"nome": "Kira Sato", "cor": Color("ff4fa0"), "cor2": Color("20242f"), "estilo": "tecnico"},
	{"nome": "Dom Ferraz", "cor": Color("ffb400"), "cor2": Color("1b1e28"), "estilo": "agressivo"},
	{"nome": "L. Petrov", "cor": Color("e9edf5"), "cor2": Color("e0263a"), "estilo": "frio"},
	{"nome": "Maré Alta", "cor": Color("18c7c0"), "cor2": Color("0f2036"), "estilo": "tecnico"},
	{"nome": "Bigode", "cor": Color("6b4a2f"), "cor2": Color("ffd27a"), "estilo": "frio"},
	{"nome": "N. Okafor", "cor": Color("28a745"), "cor2": Color("f5f5f5"), "estilo": "tecnico"},
	{"nome": "Zé Relâmpago", "cor": Color("8a3ffc"), "cor2": Color("e6ff3a"), "estilo": "agressivo"},
	{"nome": "A. Lindqvist", "cor": Color("76c7ff"), "cor2": Color("ffd400"), "estilo": "frio"},
	{"nome": "Rocha 77", "cor": Color("5c6475"), "cor2": Color("ff6a2b"), "estilo": "agressivo"},
	{"nome": "Nina Braga", "cor": Color("ff7a3d"), "cor2": Color("203a7a"), "estilo": "tecnico"},
	{"nome": "O Conde", "cor": Color("15171f"), "cor2": Color("c9a45c"), "estilo": "frio"},
]

# ---------- PINTURAS ----------
const PINTURAS := [
	{"id": "zero", "nome": "Zero", "c1": Color("e8261c"), "c2": Color("f7f8fb"), "c3": Color("d8ff3e"), "padrao": 1, "gemas": 0},
	{"id": "limao", "nome": "Limão", "c1": Color("c8f51e"), "c2": Color("15181f"), "c3": Color("ffffff"), "padrao": 2, "gemas": 40},
	{"id": "oceano", "nome": "Oceano", "c1": Color("0b4fd6"), "c2": Color("25d3ff"), "c3": Color("ffffff"), "padrao": 3, "gemas": 60},
	{"id": "ipanema", "nome": "Ipanema", "c1": Color("0c9f52"), "c2": Color("ffdf1b"), "c3": Color("1d3fb8"), "padrao": 1, "gemas": 80},
	{"id": "chiclete", "nome": "Chiclete", "c1": Color("ff5fae"), "c2": Color("7ff0ff"), "c3": Color("ffffff"), "padrao": 4, "gemas": 100},
	{"id": "papaia", "nome": "Papaia", "c1": Color("ff7a14"), "c2": Color("1677ff"), "c3": Color("14161c"), "padrao": 2, "gemas": 120},
	{"id": "sombra", "nome": "Sombra", "c1": Color("14161d"), "c2": Color("ff2f55"), "c3": Color("8d96aa"), "padrao": 5, "gemas": 200},
	{"id": "aurora", "nome": "Aurora", "c1": Color("5b2bff"), "c2": Color("19f0b5"), "c3": Color("ffe34d"), "padrao": 3, "gemas": 300},
	{"id": "ouro", "nome": "Campeão", "c1": Color("ffc23a"), "c2": Color("ffffff"), "c3": Color("1a1a22"), "padrao": 5, "gemas": 600},
]

func pintura(id: String) -> Dictionary:
	for p in PINTURAS:
		if p.id == id:
			return p
	return PINTURAS[0]

# ---------- PASSE E MISSÕES ----------
const PASSE_XP := 100
const PASSE_NIVEIS := 30

func premio_passe(nv: int) -> Dictionary:
	if nv % 10 == 0:
		return {"tipo": "peca", "qtd": mini(4 + nv / 10, 8)}
	if nv % 5 == 0:
		return {"tipo": "peca", "qtd": mini(3 + nv / 10, 7)}
	if nv % 2 == 0:
		return {"tipo": "gemas", "qtd": 20 + nv * 2}
	return {"tipo": "moedas", "qtd": 150 + nv * 30}

const MISSOES := {
	"corridas": {"txt": "Termine %d corridas", "meta": 3, "xp": 60},
	"podios": {"txt": "Suba ao pódio %d vezes", "meta": 2, "xp": 80},
	"passar": {"txt": "Ultrapasse %d carros", "meta": 15, "xp": 70},
	"fusoes": {"txt": "Desperte %d fusões de cartas", "meta": 2, "xp": 90},
	"sorteios": {"txt": "Sorteie %d peças", "meta": 5, "xp": 50},
	"nemesis": {"txt": "Vença seu Nêmesis %d vezes", "meta": 2, "xp": 100},
	"box": {"txt": "Faça %d pit stop perfeito", "meta": 1, "xp": 80},
	"radio": {"txt": "Responda %d chamadas de rádio", "meta": 6, "xp": 60},
}
