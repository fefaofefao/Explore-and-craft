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
## Marcas: toda peça tem uma. 2 ou 4 peças da mesma marca no carro ligam o bônus do conjunto.
const MARCAS := {
	"faisca": {"nome": "Faísca", "cor": Color("ff6a3d"), "icone": "raio", "b2": "Aceleração +10%", "b4": "Modo Ataque gasta 35% menos bateria"},
	"pluma": {"nome": "Pluma", "cor": Color("2fd0ff"), "icone": "c_curvas", "b2": "Curvas 1,5% mais rápidas", "b4": "Impulso em cada saída de curva"},
	"tita": {"nome": "Titã", "cor": Color("c9a45c"), "icone": "escudo_s", "b2": "Pneus gastam 20% menos", "b4": "Golpes duram 40% menos"},
	"coringa": {"nome": "Coringa", "cor": Color("ff6fc0"), "icone": "dado", "b2": "+1 troca de cartas por corrida", "b4": "Larga com uma carta Rara"},
}
## Acerto do carro, escolhido antes de cada corrida. Qual rende mais depende da pista e do dia.
const ACERTOS := {
	"baixa": {"nome": "Asa baixa", "desc": "Voa na reta", "lado": 1.0},
	"meio": {"nome": "Equilibrado", "desc": "Sem surpresa", "lado": 0.0},
	"alta": {"nome": "Asa alta", "desc": "Gruda na curva", "lado": -1.0},
}
## Condição do dia, sorteada a cada corrida.
const DIAS := {
	"normal": {"nome": "Dia normal", "desc": ""},
	"vento": {"nome": "Vento a favor", "desc": "Favorece asa baixa"},
	"suja": {"nome": "Pista suja", "desc": "Favorece asa alta"},
	"quente": {"nome": "Asfalto quente", "desc": "Pneus gastam 35% mais"},
	"energia": {"nome": "Ar carregado", "desc": "Cartas ativas voltam antes"},
}
## Sorteio mais caro nas ligas altas (as peças também saem melhores); vender nunca rende mais que sortear.
func custo_sorteio(n: int) -> int:
	return [50, 130, 260, 420, 600, 750][liga_idx(n)]

func sorteios_para_nivel(nv: int) -> int:
	return 8 + nv * 5

## Probabilidade (%) de cada grau (índice 0 = grau 1) conforme o nível de sorteio.
func probabilidades(nv: int, teto := 8) -> Array[float]:
	var centro := 0.6 + nv * 0.42
	var p: Array[float] = []
	var soma := 0.0
	for g in range(1, 9):
		var dist := g - centro
		var peso := exp(-dist * dist / (1.1 if dist > 0 else 1.9))
		if g > 2 + nv / 2 + 1 or g > teto:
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
	"mergulho": {"nome": "Mergulho", "tipo": "P", "desc": "Curvas mais rápidas quando está colado num rival", "txt": "Curvas +%d%%", "v": [8, 12, 17, 24]},
	"final": {"nome": "Volta final", "tipo": "P", "desc": "Guarda tudo para a última volta", "txt": "Velocidade +%d%% na última volta", "v": [6, 9, 14, 20]},
	"ladrao": {"nome": "Chupa-cabra", "tipo": "A", "desc": "Rouba a bateria do rival da frente e dá um impulso", "txt": "Rouba %d%% da bateria", "v": [25, 35, 48, 65], "cd": 15.0},
	"remendo": {"nome": "Remendo", "tipo": "A", "desc": "Renova os pneus sem parar no box", "txt": "Pneus +%d%%", "v": [12, 17, 24, 33], "cd": 17.0},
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
	"vampiro": {"nome": "VAMPIRO", "a": "ladrao", "b": "mergulho", "desc": "Cada ultrapassagem rouba 25% de bateria"},
	"finale": {"nome": "GRANDE FINAL", "a": "final", "b": "remendo", "desc": "Na última volta o pneu não gasta e a bateria enche"},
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
const LIGA_COR := [Color("e8843c"), Color("8fa3c4"), Color("ffc21a"), Color("17d4c2"), Color("4b8dff"), Color("ff4b8b")]
const LIGA_INFO := [
	{"titulo": "Piloto de Bairro", "lugar": "Kartódromo da Vila", "chefe": "Bigode", "fala": "Aqui na Vila quem manda é o bigode. Vai encarar?"},
	{"titulo": "Promessa da Região", "lugar": "Autódromo Municipal", "chefe": "Zé Relâmpago", "fala": "Você piscou? Então já me perdeu de vista!"},
	{"titulo": "Nome na Camisa", "lugar": "Circuito Nacional", "chefe": "Kira Sato", "fala": "Vi todas as suas corridas. Achei… fofo."},
	{"titulo": "Titular Absoluto", "lugar": "Copa Continental", "chefe": "Dom Ferraz", "fala": "Eu não corro atrás. Eu corro na frente."},
	{"titulo": "Estrela do Grid", "lugar": "Campeonato Mundial", "chefe": "O Conde", "fala": "Encantado. Prepare-se para perder com elegância."},
	{"titulo": "Lenda Viva", "lugar": "Salão das Lendas", "chefe": "", "fala": ""},
]
const DIV := ["V", "IV", "III", "II", "I"]
const PONTOS_DIV := 40
const PONTOS_POS := [13, 8, 5, 2, 0, -4, -7, -10]
const MOEDAS_POS := [140, 105, 80, 65, 50, 40, 32, 25]

func liga_nome(n: int) -> String:
	if n >= 25:
		return "Mestre " + str(n - 24)
	return LIGAS[n / 5] + " " + DIV[n % 5]

func liga_idx(n: int) -> int:
	return mini(n / 5, 5)

## O último degrau de cada liga (divisão I) só é vencido na Final, contra o chefe.
func tem_final(n: int) -> bool:
	return n < 25 and n % 5 == 4

## Força média dos rivais (na mesma escala da nota do carro), por degrau.
## Anda junto com o teto de peças da liga: ver peca_teto() e tests/economia.
const FORCA := [4.0, 20.5, 32.0, 42.0, 53.0, 60.0]
func forca_rivais(n: int) -> float:
	var t := n / 5
	if t >= 5: return minf(68.0, FORCA[5] + (n - 25) * 1.5)
	return lerpf(FORCA[t], FORCA[t + 1], (n % 5) / 5.0)

## Maior grau que o sorteio entrega nesta liga; a fusão chega a dois graus acima (Bronze 5, Prata 6 … Mestre 10).
func peca_teto(n: int) -> int:
	return mini(3 + liga_idx(n), 8)
func fusao_teto(n: int) -> int:
	return GRAU_MAX if n >= 25 else peca_teto(n) + 2
## Teto do que vem pronto (caixa, passe, olheiro): o último grau da liga só sai da fusão.
func premio_teto(n: int) -> int:
	return peca_teto(n) + 1
## Reforço: 5 níveis por peça, do grau 4 em diante. Fundir abre o grau seguinte e o reforço recomeça.
const REF_MAX := 5
const REF_MIN := 4
const REF_DIST := 3   # o material pode ser até 3 graus menor que a peça
const REF_TOTAL := [0, 0, 0, 0, 5, 5, 6, 7, 8, 10, 12]             # quanto a peça ganha no +5, por grau
const REF_MOEDAS := [0, 0, 0, 0, 30, 70, 130, 170, 220, 290, 400]  # preço do 1º nível, por grau
const REF_PRECO := [1.0, 1.5, 2.0, 3.0, 4.0]
const REF_PECAS := [1, 1, 1, 2, 2]                                 # peças gastas em cada nível
func ref_ganho(g: int, r: int) -> int:                              # o que a peça soma do nível r-1 para o r
	return roundi(REF_TOTAL[g] * r / 5.0) - roundi(REF_TOTAL[g] * (r - 1) / 5.0)

## O nível de sorteio também para no limite da liga.
func sorteio_max(n: int) -> int:
	return 3 + n

## Prêmio ao chegar em cada degrau da carreira.
func premio_liga(n: int) -> Dictionary:
	var p := {"moedas": 100 + n * 25, "gemas": 8, "ficha": 0, "peca": 0}
	if n % 5 == 0: p.gemas = 30; p.ficha = 1; p.peca = peca_teto(n)
	elif n % 5 == 2: p.ficha = 1
	elif n % 5 == 3: p.peca = peca_teto(n)
	return p

# ---------- PISTAS ----------
## pts: traçado visto de cima (metros). A largada é o primeiro ponto, rumo ao segundo.
const PISTAS := [
	{"id": "baia", "retas": 0.5, "liga": 0, "nome": "Baía Aurora", "tema": "costa", "bonus": "Vácuo mais forte", "efeito": "vacuo", "chuva": 0.35, "seed": 3, "relevo": 3.0,
		"pts": [[0,0],[80,0],[165,0],[235,18],[262,75],[225,120],[165,128],[150,170],[195,215],[175,268],[105,275],[62,225],[20,190],[-45,205],[-100,250],[-165,232],[-180,170],[-140,120],[-165,75],[-225,60],[-228,12],[-170,0],[-80,0]]},
	{"id": "serra", "retas": -0.7, "liga": 0, "nome": "Serra Nublada", "tema": "serra", "bonus": "Curvas valem mais", "efeito": "curvas", "chuva": 0.5, "seed": 8, "relevo": 9.0,
		"pts": [[0,0],[85,0],[170,0],[230,-20],[245,-75],[200,-110],[140,-95],[85,-110],[90,-165],[150,-190],[205,-215],[190,-270],[120,-285],[50,-262],[0,-215],[-40,-160],[-95,-130],[-150,-165],[-205,-160],[-225,-100],[-215,-35],[-165,0],[-80,0]]},
	{"id": "canion", "retas": 0.35, "liga": 0, "nome": "Cânion Rubro", "tema": "canion", "bonus": "Pneus gastam mais", "efeito": "gasto", "chuva": 0.08, "seed": 12, "relevo": 6.0,
		"pts": [[0,0],[90,0],[185,0],[265,8],[310,60],[290,120],[220,135],[150,120],[95,150],[120,205],[190,235],[180,290],[105,300],[20,275],[-50,235],[-75,175],[-130,150],[-205,165],[-250,120],[-245,45],[-185,3],[-90,0]]},
	{"id": "neon", "retas": -0.3, "liga": 5, "nome": "Neo Paulista", "tema": "neon", "bonus": "Cartas ativas recarregam rápido", "efeito": "ativas", "chuva": 0.45, "seed": 21, "relevo": 1.0,
		"pts": [[0,0],[80,0],[160,0],[215,0],[238,28],[238,90],[215,118],[150,120],[125,145],[125,195],[100,222],[30,222],[-20,215],[-45,180],[-45,130],[-75,102],[-140,102],[-170,128],[-172,180],[-200,205],[-245,190],[-255,130],[-252,50],[-225,8],[-165,0],[-80,0]]},
	{"id": "neve", "retas": -0.5, "liga": 10, "nome": "Lago de Gelo", "tema": "neve", "bonus": "Tração reduzida para todos", "efeito": "gelo", "chuva": 0.0, "seed": 33, "relevo": 5.0,
		"pts": [[0,0],[85,0],[175,0],[240,-25],[255,-90],[215,-140],[230,-200],[200,-255],[130,-262],[90,-210],[95,-150],[55,-108],[0,-125],[-20,-185],[-65,-235],[-135,-240],[-180,-195],[-165,-135],[-195,-85],[-235,-45],[-215,-5],[-160,0],[-80,0]]},
	{"id": "selva", "retas": 0.1, "liga": 3, "nome": "Trilha Esmeralda", "tema": "selva", "bonus": "Chuva quase certa", "efeito": "nada", "chuva": 0.85, "seed": 41, "relevo": 7.0,
		"pts": [[0,0],[90,0],[180,0],[250,22],[275,85],[240,140],[175,150],[110,130],[50,110],[5,140],[15,200],[70,235],[60,290],[-10,300],[-75,265],[-95,205],[-145,175],[-210,195],[-262,160],[-265,85],[-230,20],[-165,0],[-80,0]]},
	{"id": "campo", "retas": 0.6, "liga": 1, "nome": "Campos Dourados", "tema": "campo", "bonus": "Impulsos duram mais", "efeito": "impulso", "chuva": 0.25, "seed": 52, "relevo": 5.0,
		"pts": [[0,0],[95,0],[195,0],[285,-15],[345,-70],[350,-150],[295,-205],[215,-195],[140,-165],[60,-180],[10,-240],[-60,-285],[-145,-275],[-200,-215],[-185,-140],[-225,-80],[-235,-20],[-180,0],[-90,0]]},
	{"id": "porto", "retas": -0.2, "liga": 7, "nome": "Porto Ferrugem", "tema": "porto", "bonus": "Box bem mais rápido", "efeito": "box", "chuva": 0.55, "seed": 63, "relevo": 1.0,
		"pts": [[0,0],[80,0],[165,0],[225,8],[240,50],[240,110],[215,140],[155,145],[130,175],[135,235],[105,262],[45,262],[18,235],[18,180],[-10,150],[-70,150],[-98,178],[-98,235],[-130,262],[-200,255],[-222,215],[-222,130],[-222,50],[-205,10],[-160,0],[-80,0]]},
	{"id": "cereja", "retas": -0.6, "liga": 12, "nome": "Vale das Cerejeiras", "tema": "cereja", "bonus": "Bateria recarrega rápido", "efeito": "bateria", "chuva": 0.4, "seed": 74, "relevo": 7.0,
		"pts": [[0,0],[85,0],[170,0],[235,15],[265,65],[235,115],[180,135],[175,185],[215,230],[195,285],[130,300],[80,265],[85,205],[60,160],[5,165],[-20,215],[-10,275],[-60,310],[-125,295],[-145,235],[-120,180],[-145,130],[-205,120],[-245,75],[-225,15],[-165,0],[-80,0]]},
	{"id": "vulcao", "retas": 0.2, "liga": 15, "nome": "Vulcão Brasa", "tema": "vulcao", "bonus": "Modo Ataque mais forte", "efeito": "ataque", "chuva": 0.1, "seed": 85, "relevo": 8.0,
		"pts": [[0,0],[90,0],[180,0],[255,-20],[290,-80],[265,-145],[300,-205],[275,-270],[205,-290],[150,-245],[105,-195],[45,-215],[15,-275],[-50,-305],[-115,-270],[-120,-200],[-75,-150],[-100,-95],[-165,-95],[-225,-125],[-275,-85],[-260,-20],[-200,0],[-95,0]]},
	{"id": "parque", "retas": -0.4, "liga": 18, "nome": "Parque Faísca", "tema": "parque", "bonus": "+2 trocas de cartas", "efeito": "cartas", "chuva": 0.2, "seed": 96, "relevo": 3.0,
		"pts": [[0,0],[80,0],[160,0],[215,20],[225,75],[180,105],[125,90],[85,125],[110,180],[170,190],[195,240],[160,290],[95,285],[50,240],[20,190],[-30,200],[-45,255],[-100,285],[-155,255],[-150,195],[-105,150],[-120,95],[-175,90],[-220,60],[-215,10],[-160,0],[-80,0]]},
	{"id": "lua", "retas": 0.5, "liga": 22, "nome": "Mar da Lua", "tema": "lua", "bonus": "Voa na reta, desliza na curva", "efeito": "lua", "chuva": 0.0, "seed": 107, "relevo": 6.0,
		"pts": [[0,0],[100,0],[200,0],[300,20],[350,90],[330,170],[255,215],[165,205],[90,170],[10,180],[-40,235],[-20,310],[-70,365],[-155,350],[-205,285],[-195,205],[-240,140],[-285,80],[-255,15],[-185,0],[-95,0]]},
]

## Selos de pista: pódio, vitória e um desafio próprio de cada traçado. Os três juntos dão o domínio.
const SELO_GEMAS := [4, 6, 8]
const SELO_DESAFIO := {"baia": "Faça 8 ultrapassagens", "serra": "Vença com asa alta", "canion": "Pódio sem parar no box",
	"neon": "Desperte 2 fusões", "neve": "Largada perfeita e pódio", "selva": "Pódio com chuva",
	"campo": "Vença com asa baixa", "porto": "Pit stop perfeito e pódio", "cereja": "Responda 3 rádios e pódio", "vulcao": "Pódio com pneu abaixo de 30%", "parque": "Desperte 3 fusões", "lua": "Vença sem Rebobinar"}
func selo_nome(id: String, i: int) -> String: return ["Suba ao pódio", "Vença", SELO_DESAFIO[id]][i]

func pistas_abertas(n: int) -> Array:
	return PISTAS.filter(func(p): return p.liga <= n)

func pista(id: String) -> Dictionary:
	for p in PISTAS:
		if p.id == id:
			return p
	return PISTAS[0]

# ---------- PILOTOS CONTRATADOS ----------
const PIL_RAR := ["Comum", "Raro", "Épico", "Lendário"]
const PIL_COR := [Color("8fa3c4"), Color("2f9bff"), Color("a04bff"), Color("ffb01f")]
const PIL_CHANCE := [62.0, 27.0, 9.0, 2.0]
const PIL_CUSTO := 400
const PIL_GARANTIA := 10          # a cada 10 sorteios sai um Épico ou melhor
const ESTRELA_COPIAS := [2, 3, 5, 8]
const ESTRELA_MOEDAS := [200, 600, 1500, 4000]
## v = força da habilidade por estrela (1 a 5).
const PILOTOS := {
	"zero": {"nome": "Zero", "rar": 0, "hab": "equilibrio", "titulo": "Cabeça fria", "desc": "Todas as notas do carro +%d%%", "v": [2, 4, 6, 9, 12], "bio": "Aprendeu a guiar no colo do pai. Ganha 1 figurinha a cada degrau da carreira."},
	"tita": {"nome": "Tita Moraes", "rar": 0, "hab": "largada", "titulo": "Pé de chumbo", "desc": "Largada %d%% mais forte", "v": [25, 35, 45, 60, 80], "bio": "Nunca viu um sinal amarelo na vida."},
	"beto": {"nome": "Beto Graxa", "rar": 0, "hab": "borracha", "titulo": "Mão leve", "desc": "Pneus gastam %d%% menos", "v": [10, 14, 18, 23, 30], "bio": "Conversa com os pneus. Eles respondem."},
	"duda": {"nome": "Duda Vento", "rar": 0, "hab": "vacuo", "titulo": "Sombra", "desc": "Vácuo %d%% mais forte", "v": [30, 45, 60, 80, 110], "bio": "Vive grudada no carro da frente."},
	"yuki": {"nome": "Yuki Tanabe", "rar": 1, "hab": "curvas", "titulo": "Compasso", "desc": "Curvas %s%% mais rápidas", "v": [1.6, 2.2, 2.8, 3.6, 4.6], "bio": "Estudou arquitetura. Desenha curvas perfeitas."},
	"marta": {"nome": "Marta Trovão", "rar": 1, "hab": "bateria", "titulo": "Alta tensão", "desc": "Modo Ataque gasta %d%% menos bateria", "v": [14, 19, 25, 32, 40], "bio": "Já deu choque num volante."},
	"chico": {"nome": "Chico Chuva", "rar": 1, "hab": "chuva", "titulo": "Peixe na água", "desc": "Aderência na chuva +%d%%", "v": [7, 9, 11, 14, 17], "bio": "Torce para o céu fechar."},
	"lola": {"nome": "Lola Radical", "rar": 1, "hab": "toque", "titulo": "Dedo no gatilho", "desc": "Carta tocada na hora rende +%d%% além do bônus", "v": [15, 22, 30, 40, 55], "bio": "Só aceita música no volume máximo."},
	"dante": {"nome": "Dante Ferro", "rar": 2, "hab": "casca", "titulo": "Casca grossa", "desc": "Golpes duram %d%% menos e dão impulso no fim", "v": [25, 32, 40, 48, 60], "bio": "Três capotagens. Zero reclamações."},
	"nara": {"nome": "Nara Cobra", "rar": 2, "hab": "cobra", "titulo": "Bote certeiro", "desc": "Larga com a carta Foguete (%s)", "v": [0, 1, 1, 2, 3], "bio": "Paciência, paciência… e bote."},
	"iris": {"nome": "Doutora Íris", "rar": 2, "hab": "sabia", "titulo": "Plano B", "desc": "+%d troca(s) de cartas e mais cartas raras", "v": [1, 1, 2, 2, 3], "bio": "Engenheira aposentada. Aposentada, até parece."},
	"aurora": {"nome": "Aurora Voss", "rar": 3, "hab": "duas", "titulo": "Mangas cheias", "desc": "Larga com 2 cartas (%s)", "v": [0, 1, 1, 2, 3], "bio": "Ninguém sabe de onde veio. Todos sabem aonde vai."},
	"otto": {"nome": "Rei Otto", "rar": 3, "hab": "tempo", "titulo": "Eu mando no tempo", "desc": "+1 Rebobinar, que volta com impulso de %d%%", "v": [12, 15, 18, 22, 28], "bio": "A coroa é de plástico. O talento, não."},
	"fantasma": {"nome": "Fantasma", "rar": 3, "hab": "embalo", "titulo": "Sumiu", "desc": "Cada ultrapassagem dá impulso de %d%%", "v": [7, 9, 11, 13, 16], "bio": "Nunca tirou o capacete. Nem para dormir."},
}
## Ritmo: bônus geral na nota do carro. Pequeno de propósito: decisão vale mais que elenco.
func pil_ritmo(id: String, estrelas: int) -> float:
	return PILOTOS[id].rar * 1.5 + (estrelas - 1) * 1.5
func pil_desc(id: String, estrelas: int) -> String:
	var p: Dictionary = PILOTOS[id]; var v = p.v[estrelas - 1]
	if p.hab in ["cobra", "duas"]: return p.desc % RARIDADE[v]
	if p.hab == "curvas": return p.desc % str(v).replace(".", ",")
	return p.desc % v

# ---------- EQUIPES ----------
const CONTRATO := 8                # corridas por contrato
## Cada liga abre duas: uma paga mais fixo, a outra paga mais por resultado.
const EQUIPES := {
	"pai": {"nome": "Garagem do Pai", "liga": 0, "sal": 0, "meta": 0, "bonus": 0, "perk": "", "c1": Color("ff4b4b"), "c2": Color("fff6e6"), "c3": Color("c8ff2e"), "sig": "0", "lema": "Salário não tem. Tem almoço e carinho."},
	"posto": {"nome": "Posto Avenida", "liga": 2, "sal": 20, "meta": 6, "bonus": 15, "perk": "box", "c1": Color("1faa59"), "c2": Color("ffe14d"), "c3": Color("fff6e6"), "sig": "PA", "lema": "Completa e corre!"},
	"padaria": {"nome": "Padaria Estrela", "liga": 2, "sal": 8, "meta": 3, "bonus": 45, "perk": "largada", "c1": Color("ff8a1f"), "c2": Color("5a2a16"), "c3": Color("ffe9c2"), "sig": "PE", "lema": "Sai quentinho da largada."},
	"radio": {"nome": "Rádio Maré", "liga": 5, "sal": 35, "meta": 5, "bonus": 20, "perk": "bateria", "c1": Color("17c9b8"), "c2": Color("241640"), "c3": Color("ff4b8b"), "sig": "RM", "lema": "Sintonize na frente."},
	"turbina": {"nome": "Oficina Turbina", "liga": 5, "sal": 15, "meta": 2, "bonus": 90, "perk": "troca", "c1": Color("6b3bff"), "c2": Color("c8ff2e"), "c3": Color("ffffff"), "sig": "OT", "lema": "Se não fez barulho, não é nosso."},
	"cafe": {"nome": "Café Serrano", "liga": 10, "sal": 55, "meta": 5, "bonus": 30, "perk": "blindagem", "c1": Color("6b3a1a"), "c2": Color("ffe0b0"), "c3": Color("ff4b4b"), "sig": "CS", "lema": "Forte, encorpado e na pole."},
	"volt": {"nome": "Volt Energia", "liga": 10, "sal": 25, "meta": 2, "bonus": 130, "perk": "sorte", "c1": Color("ffe14d"), "c2": Color("1a0f2e"), "c3": Color("2f9bff"), "sig": "VE", "lema": "Quem dorme, larga em último."},
	"carmim": {"nome": "Escuderia Carmim", "liga": 15, "sal": 85, "meta": 4, "bonus": 45, "perk": "box", "c1": Color("c8102e"), "c2": Color("ffc21a"), "c3": Color("1a0f2e"), "sig": "EC", "lema": "Tradição desde ontem."},
	"kobalt": {"nome": "Kobalt GP", "liga": 15, "sal": 40, "meta": 2, "bonus": 190, "perk": "rebobina", "c1": Color("1f4fff"), "c2": Color("f4f0ff"), "c3": Color("ff8a1f"), "sig": "KG", "lema": "O segundo é o primeiro que perdeu."},
	"aurum": {"nome": "Casa Aurum", "liga": 20, "sal": 130, "meta": 3, "bonus": 80, "perk": "patrocinio", "c1": Color("1a0f2e"), "c2": Color("ffc21a"), "c3": Color("ffffff"), "sig": "CA", "lema": "Discretos como um troféu."},
	"nexo": {"nome": "Nexo Zero", "liga": 20, "sal": 60, "meta": 1, "bonus": 380, "perk": "bateria", "c1": Color("f4f0ff"), "c2": Color("ff4b8b"), "c3": Color("17d4c2"), "sig": "NZ", "lema": "Só existe um lugar."},
}

# ---------- RIVAIS ----------
func rival(nome: String) -> Dictionary:
	for r in RIVAIS:
		if r.nome == nome: return r
	return {}
const RIVAIS := [
	{"nome": "V. Fagundes", "foto": "fagundes", "cor": Color("2f6bff"), "cor2": Color("ffffff"), "estilo": "agressivo"},
	{"nome": "Kira Sato", "foto": "kira", "cor": Color("ff4fa0"), "cor2": Color("20242f"), "estilo": "tecnico"},
	{"nome": "Dom Ferraz", "foto": "ferraz", "cor": Color("ffb400"), "cor2": Color("1b1e28"), "estilo": "agressivo"},
	{"nome": "L. Petrov", "foto": "petrov", "cor": Color("e9edf5"), "cor2": Color("e0263a"), "estilo": "frio"},
	{"nome": "Maré Alta", "foto": "mare", "cor": Color("18c7c0"), "cor2": Color("0f2036"), "estilo": "tecnico"},
	{"nome": "Bigode", "foto": "bigode", "cor": Color("6b4a2f"), "cor2": Color("ffd27a"), "estilo": "frio"},
	{"nome": "N. Okafor", "foto": "okafor", "cor": Color("28a745"), "cor2": Color("f5f5f5"), "estilo": "tecnico"},
	{"nome": "Zé Relâmpago", "foto": "ze", "cor": Color("8a3ffc"), "cor2": Color("e6ff3a"), "estilo": "agressivo"},
	{"nome": "A. Lindqvist", "foto": "lindqvist", "cor": Color("76c7ff"), "cor2": Color("ffd400"), "estilo": "frio"},
	{"nome": "Rocha 77", "foto": "rocha", "cor": Color("5c6475"), "cor2": Color("ff6a2b"), "estilo": "agressivo"},
	{"nome": "Nina Braga", "foto": "nina", "cor": Color("ff7a3d"), "cor2": Color("203a7a"), "estilo": "tecnico"},
	{"nome": "O Conde", "foto": "conde", "cor": Color("15171f"), "cor2": Color("c9a45c"), "estilo": "frio"},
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

func pintura_equipe(eq: String) -> Dictionary:
	var e: Dictionary = EQUIPES[eq]
	return {"id": "equipe", "nome": "Da equipe", "c1": e.c1, "c2": e.c2, "c3": e.c3, "padrao": 1, "gemas": 0}

const PINTURA_LENDA := {"id": "lenda", "nome": "Lenda", "c1": Color("2a1048"), "c2": Color("ffc21a"), "c3": Color("ff4b8b"), "padrao": 5, "gemas": 0}
## A pintura de um rival é ganha no duelo de Rixa; o id é "r_" + nome.
func pintura_rival(nome: String) -> Dictionary:
	var r := rival(nome); var i := RIVAIS.find(r)
	return {"id": "r_" + nome, "nome": nome, "c1": r.cor, "c2": r.cor2, "c3": Color("fff6e6") if r.cor2.get_luminance() < .5 else Color("1a0f2e"), "padrao": 1 + i % 5, "gemas": 0}
func pintura(id: String) -> Dictionary:
	if id == "lenda": return PINTURA_LENDA
	if id.begins_with("r_"): return pintura_rival(id.substr(2))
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

# ---------- DESAFIOS DO DIA ----------
## Três por dia, uma de cada grupo. "q" é a meta; o prêmio em moedas cresce com a liga.
## Dias seguidos correndo: [dias, fichas, gemas]. Depois do último, o prêmio dele volta a cada 30 dias.
const SEQUENCIA := [[3, 0, 15], [7, 1, 20], [14, 2, 40], [30, 5, 100]]
## Desafio da semana de cada pista aberta. Todos feitos: baú da semana.
const SEMANAIS := [
	{"id": "podios", "txt": "Suba ao pódio %d vezes aqui", "q": 3}, {"id": "vitorias", "txt": "Vença %d corridas aqui", "q": 2}, {"id": "passar", "txt": "Ultrapasse %d carros aqui", "q": 15},
	{"id": "largadas", "txt": "Faça %d largadas perfeitas aqui", "q": 2}, {"id": "box", "txt": "Faça %d paradas perfeitas aqui", "q": 2}, {"id": "fusoes", "txt": "Desperte %d fusões de cartas aqui", "q": 3},
	{"id": "voltas", "txt": "Complete %d voltas aqui", "q": 9}]
const SEMANAL_GEMAS := 10
const SEMANAL_BAU := [2, 40]   # fichas, gemas
const DIARIAS := [
	[{"id": "corridas", "txt": "Termine %d corridas", "q": 3}, {"id": "passar", "txt": "Ultrapasse %d carros", "q": 12}, {"id": "radio", "txt": "Responda %d chamadas de rádio", "q": 5}],
	[{"id": "sorteios", "txt": "Sorteie %d peças", "q": 4}, {"id": "pecas", "txt": "Funda %d pares de peças", "q": 2}, {"id": "fusoes", "txt": "Desperte %d fusão de cartas", "q": 1}],
	[{"id": "podios", "txt": "Suba ao pódio %d vezes", "q": 2}, {"id": "box", "txt": "Faça %d pit stop perfeito", "q": 1}, {"id": "largadas", "txt": "Faça %d largadas perfeitas", "q": 2}, {"id": "vitorias", "txt": "Vença %d corrida", "q": 1}],
]
func premio_diaria(liga: int) -> int:
	return int(90 * (1.0 + 0.10 * liga))
## Presente por dia jogado. Faltar um dia não zera: continua de onde parou.
const PRESENTES := [["moedas", 150], ["gemas", 15], ["moedas", 300], ["peca", 0], ["gemas", 25], ["fichas", 1], ["gemas", 60]]

# ---------- COPA DO FIM DE SEMANA ----------
const COPAS := [
	{"id": "chuva", "nome": "Copa Temporal", "desc": "Chove do começo ao fim", "cor": Color("2f7bff"), "icone": "chuva"},
	{"id": "relampago", "nome": "Copa Relâmpago", "desc": "Só 2 voltas: tudo ou nada", "cor": Color("ff8a1f"), "icone": "raio"},
	{"id": "caos", "nome": "Copa do Caos", "desc": "Todo mundo larga com 2 cartas", "cor": Color("ff4b8b"), "icone": "dado"},
	{"id": "noite", "nome": "Copa da Madrugada", "desc": "Sempre em Neo Paulista, de noite", "cor": Color("6b3bff"), "icone": "estrela"},
]
const COPA_PONTOS := [10, 8, 6, 5, 4, 3, 2, 1]
const COPA_PREMIO := [60, 35, 20, 10, 10]   # gemas pela classificação final; do 6º em diante, 5
const COPA_TROFEUS := [
	{"nome": "Bronze", "p": 12, "cor": Color("e8843c"), "moedas": 200, "gemas": 0, "fichas": 0, "projeto": 0},
	{"nome": "Prata", "p": 28, "cor": Color("b9c2dc"), "moedas": 0, "gemas": 40, "fichas": 0, "projeto": 0},
	{"nome": "Ouro", "p": 48, "cor": Color("ffc21a"), "moedas": 0, "gemas": 0, "fichas": 1, "projeto": 0},
	{"nome": "Lenda", "p": 72, "cor": Color("ff4b8b"), "moedas": 0, "gemas": 80, "fichas": 0, "projeto": 1},
]

# ---------- CONQUISTAS ----------
## Três níveis cada; valem gemas.
const CONQ_GEMAS := [10, 25, 60]
const CONQUISTAS := {
	"corridas": {"nome": "Pé na estrada", "txt": "Termine %d corridas", "m": [10, 60, 250]},
	"vitorias": {"nome": "Lugar mais alto", "txt": "Vença %d corridas", "m": [3, 25, 100]},
	"podios": {"nome": "Champanhe", "txt": "Suba ao pódio %d vezes", "m": [8, 50, 200]},
	"passar": {"nome": "Com licença", "txt": "Ultrapasse %d carros", "m": [50, 400, 2000]},
	"largadas": {"nome": "Reflexo de gato", "txt": "Faça %d largadas perfeitas", "m": [5, 30, 120]},
	"box": {"nome": "Relojoeiro", "txt": "Faça %d pit stops perfeitos", "m": [3, 20, 80]},
	"fusoes": {"nome": "Alquimista", "txt": "Desperte %d fusões de cartas", "m": [5, 40, 200]},
	"pecas": {"nome": "Mãos de graxa", "txt": "Funda %d pares de peças", "m": [10, 80, 300]},
	"nemesis": {"nome": "Acerto de contas", "txt": "Vença seu Nêmesis %d vezes", "m": [3, 20, 80]},
	"molhada": {"nome": "Anfíbio", "txt": "Suba ao pódio na chuva %d vezes", "m": [2, 12, 50]},
	"radio": {"nome": "Na escuta", "txt": "Responda %d chamadas de rádio", "m": [20, 150, 600]},
	"pilotos": {"nome": "Caça-talentos", "txt": "Contrate %d pilotos", "m": [4, 8, 14]},
	"copas": {"nome": "Rei do sábado", "txt": "Ganhe %d troféus da Copa", "m": [2, 12, 40]},
}

# ---------- SEDE DA EQUIPE ----------
## Cada degrau da carreira dá 1 ponto de projeto. Não dá para ter tudo cedo: a escolha é o seu estilo.
## O último item de cada ramo é uma especialização, e só uma fica ligada.
const SEDE_CUSTO := [1, 2, 2, 3, 3]
const SEDE := {
	"pista": {"nome": "Pista", "cor": Color("ff4b4b"), "icone": "bandeira", "nos": [
		["arranque", "Arranque", "Largada 20% mais forte"], ["esteira", "Esteira", "Vácuo 20% mais forte"], ["trilho", "Trilho", "Curvas 1,2% mais rápidas"],
		["mao", "Carta na manga", "Larga com uma carta Comum"], ["dono", "Dono da pista", "Cada ultrapassagem dá impulso de 6%"]]},
	"box": {"nome": "Boxes", "cor": Color("17b8a8"), "icone": "chave", "nos": [
		["borracha", "Borracha boa", "Pneus gastam 10% menos"], ["macaco", "Macaco rápido", "Pit stop 15% mais curto"], ["casco", "Casco duro", "Golpes duram 15% menos"],
		["replay", "Replay", "+1 Rebobinar por corrida"], ["muralha", "Muralha", "Escudo na largada e a cada volta"]]},
	"negocio": {"nome": "Negócios", "cor": Color("ffb01f"), "icone": "loja", "nos": [
		["cofrao", "Cofre maior", "O cofre rende 40% mais"], ["logo", "Patrocínio", "+8% de moedas por corrida"], ["pechincha", "Pechincha", "Sortear peça custa 6% menos"],
		["agente", "Bom agente", "Salário da equipe 30% maior"], ["olheiro", "Olheiro", "12% de chance de a peça sorteada vir um grau acima"]]},
}
const SEDE_ICONE := {"arranque": "rapido", "esteira": "vento", "trilho": "rota", "mao": "cartas", "dono": "trofeu", "borracha": "pneus", "macaco": "chave", "casco": "carro", "replay": "rebobinar", "muralha": "escudo_s", "cofrao": "cofre", "logo": "estrela", "pechincha": "etiqueta", "agente": "piloto", "olheiro": "olho"}
const SEDE_REFAZ := 40

# ---------- RIVAIS COM MEMÓRIA ----------
## Humor vai de -3 (furioso) a 3 (respeito). Furioso mira em você; quem respeita mira nos outros.
func humor_nome(h: int) -> String:
	return "Furioso" if h <= -2 else ("Irritado" if h == -1 else ("Neutro" if h == 0 else ("Simpático" if h == 1 else "Respeita você")))
func humor_cor(h: int) -> Color:
	return Color("d02a3a") if h <= -2 else (Color("d9761a") if h == -1 else (Color("75658f") if h == 0 else Color("168a45")))
## Falas: antes da corrida furioso, antes com respeito, quando você acerta, quando te passa, quando você passa.
const FALAS := {
	"V. Fagundes": ["Hoje eu te levo para a grama.", "Você corre feio. Gostei.", "Ah, é guerra?", "Sai da minha pista!", "Volta aqui!"],
	"Kira Sato": ["Anotei cada golpe seu. Todos.", "Você melhorou. Um pouco.", "Isso vai para a lista.", "Previsível.", "Calculei errado…"],
	"Dom Ferraz": ["Ninguém bate no Dom e janta tranquilo.", "Depois da corrida, churrasco!", "Meu carro novo!", "Com licença, realeza passando.", "Essa eu deixei."],
	"L. Petrov": ["Eu não esqueço.", "Bom piloto. Fim da frase.", "Hm.", "Tchau.", "Hm. Rápido."],
	"Maré Alta": ["A maré vai te engolir.", "Bora fazer uma corrida bonita?", "Mexeu com o mar!", "Olha a onda!", "Boa remada!"],
	"Bigode": ["Meu bigode está tremendo de raiva.", "Você me lembra eu, com menos bigode.", "No bigode não!", "Aprende com o velho.", "Essas crianças…"],
	"N. Okafor": ["Vou te dar uma aula. Bem dura.", "Aprendi vendo você correr.", "Isso foi falta!", "Nota dez para mim.", "Boa linha, admito."],
	"Zé Relâmpago": ["Raio cai duas vezes, sim!", "Você é ligado no 220 também!", "Curto-circuito!", "ZÁS!", "Fui desligado?!"],
	"A. Lindqvist": ["Frio é o prato que eu sirvo.", "Você merece o pódio. Atrás de mim.", "Que grosseria.", "Neve não faz barulho.", "Inesperado."],
	"Rocha 77": ["Vou passar por cima.", "Tu é duro na queda. Respeito.", "Nem senti. Mentira, senti.", "Pedra rolando!", "Me lascou!"],
	"Nina Braga": ["Fiz um mapa da sua derrota.", "Quando quiser, troco dados com você.", "Golpe baixo!", "Curva perfeita, obrigada.", "Como você fez isso?"],
	"O Conde": ["Um duelo, então. Ao amanhecer.", "Raro encontrar tal elegância.", "Que ultraje!", "Permita-me.", "Bravo, bravo."],
}

# ---------- DUELOS ----------
## Três duelos por rival, sempre na pista de casa dele. Não valem pontos de carreira: ninguém cai por desafiar.
const DUELOS := [
	{"nome": "Amistoso", "meta": "Chegue na frente", "gemas": 10, "liga": 0, "f": 1.15, "cor": Color("e8843c")},
	{"nome": "Rixa", "meta": "Chegue na frente e no pódio", "gemas": 20, "liga": 10, "f": 1.28, "cor": Color("b9c2dc")},
	{"nome": "Lenda", "meta": "Vença a corrida", "gemas": 40, "liga": 25, "f": 1.4, "cor": Color("ffc21a")},
]
const DUELO_ENCONTROS := 3   # corridas juntos antes do primeiro duelo
## Títulos do perfil. Cada medalha de conquista (bronze, prata, ouro) libera um: comum, épico e lendário.
const TITULOS := {
	"vitorias": ["Faro de Vitória", "Máquina de Vencer", "O Inevitável"],
	"podios": ["Banho de Champanhe", "Rei do Pódio", "Deus do Olimpo"],
	"corridas": ["Sangue de Gasolina", "Cria do Asfalto", "Imortal das Pistas"],
	"passar": ["Sai da Frente!", "Tsunami", "Passou, Nem Vi"],
	"largadas": ["Gatilho Rápido", "Raio Humano", "Antes da Luz Verde"],
	"box": ["Dois Segundos", "Bruxo do Box", "Senhor do Tempo"],
	"fusoes": ["Cientista Maluco", "Alquimista Sombrio", "Big Bang"],
	"pecas": ["Mão na Graxa", "Doutor Motor", "Frankenstein"],
	"nemesis": ["Acerto de Contas", "Pesadelo do Nêmesis", "Sem Piedade"],
	"molhada": ["Filho da Tempestade", "Tubarão", "Netuno"],
	"radio": ["Na Escuta", "Voz do Comando", "Cérebro da Equipe"],
	"pilotos": ["Olheiro", "Chefe da Gangue", "Poderoso Chefão"],
	"copas": ["Terror do Sábado", "Papa-Taças", "Lenda da Copa"],
}
## Fora das medalhas: [nome, nível, como ganhar]
const TITULOS_EXTRA := {
	"liga1": ["Fera da Região", 1, "Chegue à liga Prata"], "liga2": ["Moleque de Ouro", 1, "Chegue à liga Ouro"], "liga3": ["Titã Continental", 2, "Chegue à liga Platina"],
	"liga4": ["Astro Mundial", 2, "Chegue à liga Diamante"], "liga5": ["Lenda Viva", 3, "Chegue à liga Mestre"],
	"selos1": ["Cria da Pista", 1, "Domine 1 pista (3 selos)"], "selos6": ["Dono do Mapa", 3, "Domine 6 pistas"], "selos12": ["Dono do Mundo", 3, "Domine as 12 pistas"],
	"duelo1": ["Bom de Briga", 2, "Vença o Amistoso dos 12 rivais"], "duelo2": ["Caçador de Cabeças", 3, "Vença a Rixa dos 12 rivais"], "duelo3": ["Dono do Salão", 3, "Vença a Lenda dos 12 rivais"],
}
const TITULO_NIVEL := ["Equipe", "Comum", "Épico", "Lendário"]
const TITULO_COR := [Color("fff6e6"), Color("c8ff2e"), Color("a64bff"), Color("ffc21a")]
## Rostos do perfil: todos livres. Vazio = acompanha o piloto titular.
const ROSTOS := ["zero", "tita", "beto", "duda", "yuki", "marta", "chico", "lola", "dante", "nara", "iris", "aurora", "otto", "fantasma", "pai", "livia", "fagundes", "kira", "ferraz", "petrov", "mare", "bigode", "okafor", "ze", "lindqvist", "rocha", "nina", "conde"]
const ROSTO_CORES := [Color("ff4b4b"), Color("ff8a1f"), Color("ffc21a"), Color("c8ff2e"), Color("1faa59"), Color("17d4c2"), Color("2f7bff"), Color("6b3bff"), Color("ff4b8b"), Color("2a1c44")]
const ESTILO_TXT := {"agressivo": ["Agressivo", "Usa cartas de ataque e arrisca na freada"], "tecnico": ["Técnico", "Forte nas curvas, erra pouco"], "frio": ["Frio", "Poupa pneu e cresce no fim"]}
const FICHA := {
	"V. Fagundes": ["serra", "Aprendeu a dirigir no caminhão da família. Ainda freia como se levasse carga."],
	"Kira Sato": ["cereja", "Analista de dados que cansou de ver os outros errarem. Anota tudo num caderno rosa."],
	"Dom Ferraz": ["vulcao", "Herdeiro de uma rede de churrascarias. O capacete é folheado a ouro; o ego também."],
	"L. Petrov": ["lua", "Fala uma palavra por entrevista. O recorde é três, no dia do primeiro pódio."],
	"Maré Alta": ["baia", "Surfa de manhã e corre de tarde. Diz que uma curva é só uma onda parada."],
	"Bigode": ["campo", "Quarenta anos de Kartódromo da Vila. Ensinou metade do grid, e lembra disso a cada volta."],
	"N. Okafor": ["selva", "Professor de física. Corrige a sua trajetória pelo rádio, com nota."],
	"Zé Relâmpago": ["serra", "Eletricista. Jura que foi atingido por dois raios e que os dois ajudaram."],
	"A. Lindqvist": ["neve", "Cresceu dirigindo em lago congelado. Acha asfalto seco fácil demais."],
	"Rocha 77": ["porto", "Ex-piloto de demolição. Setenta e sete é o número de carros que já destruiu."],
	"Nina Braga": ["parque", "Desenha labirintos de parque. Conhece um atalho para tudo, menos para a paciência."],
	"O Conde": ["neon", "Ninguém sabe o nome verdadeiro. Chega de cartola e sai antes do amanhecer."],
}
## Fala no pódio: quando vence você, quando perde para você.
## Narrador: aparece na última volta, na troca de líder, no safety car e no replay. %s = nome do outro piloto.
const NARRA := {
	"ultima": ["Última volta! Agora ninguém respira.", "Abriu a última. Quem tem bala, gasta agora!", "Última volta, minha gente! Segura o coração."],
	"ponta": ["Temos liderança nova! Olha a torcida!", "Tomou a ponta de %s! Que momento!", "Passou para primeiro! É festa na arquibancada."],
	"passou": ["%s já era! Que manobra!", "Cabia? Não cabia. Mas passou!", "%s ficou só olhando as lanternas.", "Que coragem em cima de %s!"],
	"levou": ["%s passou! Dá tempo de responder.", "Opa, %s achou espaço ali.", "%s chegou chegando!"],
	"perdeu": ["%s toma a ponta! E agora?", "Mudou o líder: é %s na frente."],
	"cola": ["Vai ser na linha, colado em %s!", "Meio carro para %s. Meio carro!"],
	"folga": ["Pista livre. É só trazer para casa!", "Lá na frente não tem mais ninguém!"],
	"safety": ["%s rodou! Safety car na pista.", "Deu ruim para %s. Entra o safety car!"],
	"relarga": ["Bandeira verde! Vale tudo de novo!", "Relargou! Quem dormiu, ficou."],
	"replay": ["Olha isso de novo, que coisa linda!", "Repara: não tinha espaço nenhum ali.", "%s nem viu de onde veio.", "Essa vai para o quadro na parede."],
}
const FALA_PODIO := {
	"V. Fagundes": ["Carga entregue. No prazo!", "Hoje faltou estrada."],
	"Kira Sato": ["Exatamente como estava na planilha.", "Vou precisar de um caderno novo."],
	"Dom Ferraz": ["Garçom, champanhe para a mesa do Dom!", "Aproveite. O troféu eu compro igual."],
	"L. Petrov": ["Bom.", "Hm. Parabéns."],
	"Maré Alta": ["Surfei essa do começo ao fim!", "Que onda você pegou!"],
	"Bigode": ["O velho ainda tem lenha!", "Fui eu que te ensinei essa, hein?"],
	"N. Okafor": ["Aula encerrada. Tem prova na próxima.", "Nota dez. Sem recuperação."],
	"Zé Relâmpago": ["Duzentos e vinte na veia!", "Caiu o disjuntor…"],
	"A. Lindqvist": ["Um dia fresco de trabalho.", "Você me fez suar. Raro."],
	"Rocha 77": ["Passou o trator!", "Setenta e oito: o meu orgulho."],
	"Nina Braga": ["O mapa estava certo.", "Me ensina esse caminho?"],
	"O Conde": ["Uma noite impecável.", "Tiro a cartola para você."],
}

# ---------- VITRINE DO DIA ----------
const VITRINE := [[-1, 28], [-1, 28], [0, 70]]   # [grau em relação ao teto da liga, gemas]
