class_name Corrida
extends RefCounted
## Simulação da corrida. Não conhece nada de tela: dá para rodar sem janela nos testes.
## A visão lê o estado dos carros e consome a fila "eventos".

const POUPAR := 0
const NORMAL := 1
const ATAQUE := 2
const REBOBINAR_SEG := 7.0
const PASSO_FOTO := 0.1
const BOX_ENTRA := -150.0
const BOX_SAI := 80.0
const BOX_PARA := -45.0
const BOX_LATERAL := 13.0
const BOX_FAIXA := 10.1
const V_BOX := 38.0

class Carro extends RefCounted:
	var id := 0
	var nome := ""
	var cor := Color.WHITE
	var cor2 := Color.BLACK
	var jogador := false
	var estilo := ""
	var nota := 0.0
	# atributos (multiplicadores)
	var m_top := 1.0
	var m_acel := 1.0
	var m_curva := 1.0
	var m_gasto := 1.0
	var m_vacuo := 1.0
	# estado (entra na "foto" do rebobinar)
	var s := 0.0
	var d := 0.0
	var vd := 0.0
	var v := 0.0
	var pneu := 1.0
	var composto := "duro"
	var bateria := 1.0
	var modo := 1
	var cartas := {}
	var recarga := {}
	var fusoes := []
	var boost_t := 0.0
	var boost_f := 0.0
	var lento_t := 0.0
	var lento_f := 0.0
	var roda_t := 0.0
	var escudo_t := 0.0
	var bloqueio_t := 0.0
	var box_pedido := ""
	var box_fase := 0
	var box_t := 0.0
	var portao := 0
	var fim := -1.0
	var colocacao := 1
	var vacuo := 0.0
	var em_curva := 0.0
	var parado_t := 0.0
	var arrisca := false
	var vaga_box := BOX_PARA
	var freando := false

	const ESTADO := ["s", "d", "vd", "v", "pneu", "composto", "bateria", "modo", "boost_t", "boost_f", "lento_t", "lento_f",
		"roda_t", "escudo_t", "bloqueio_t", "box_pedido", "box_fase", "box_t", "portao", "fim", "colocacao", "vacuo", "em_curva", "parado_t"]

	func foto() -> Array:
		var o := []
		for k in ESTADO:
			o.append(get(k))
		o.append(cartas.duplicate(true))
		o.append(recarga.duplicate())
		o.append(fusoes.duplicate())
		return o

	func revelar(o: Array) -> void:
		for i in ESTADO.size():
			set(ESTADO[i], o[i])
		cartas = o[-3].duplicate(true)
		recarga = o[-2].duplicate()
		fusoes = o[-1].duplicate()

	func val(c: String) -> float:
		return cartas[c].val / 100.0 if cartas.has(c) else 0.0

	func tem(f: String) -> bool:
		return f in fusoes

var pista: Pista
var voltas := 3
var carros: Array[Carro] = []
var eu: Carro
var rng := RandomNumberGenerator.new()
var tempo := 0.0
var largou := false
var acabou := false
var eventos: Array[Dictionary] = []
var ordem: Array[Carro] = []
var oferta: Array[Dictionary] = []     # cartas esperando a escolha do jogador
var manchas: Array[Dictionary] = []    # óleo na pista
var _mid := 0
var _base := 10.0                      # nível médio dos rivais desta liga
var cruzou := PackedFloat32Array()     # hora em que o líder passou em cada amostra
var chuva := 0.0                       # 0 seco .. 1 molhado
var chuva_ini := -1.0
var chuva_fim := -1.0
var chance_chuva := 0.0
var fotos: Array[Dictionary] = []
var trilha := []          # posições leves dos últimos 2 s, para o replay
var lance := {}           # melhor ultrapassagem: {nome, pos, volta, t, nota, q: quadros}
var _lance := {}          # ainda gravando o que vem depois da manobra
var _foto_t := 0.0
var rebobinas := 1
var trocas := 1
var talentos := {}
var marcas := {}                       # peças de cada marca no carro do jogador
var acerto := "meio"
var dia := "normal"
var usa_radio := true
var radio := {}                        # chamada ativa
var _radio_cd := 9.0
var _troco := 0.0                      # impulso guardado do Dante
var _radio_feitos := {}
var aposta := {}
var ultrapassagens := 0
var melhor_volta := -1.0
var _volta_ini := 0.0
# diferença ao vivo para a volta recorde: tempo em 40 pontos da pista
const PARCIAIS := 40
var volta_alvo := -1.0; var parc_alvo := []
var parc := []; var parc_melhor := []; var _pi := -1
var delta := INF          # INF = ainda não há com o que comparar
func _parcial() -> void:
	if eu.s <= 0.0 or eu.fim >= 0.0: return
	if parc.is_empty(): parc.resize(PARCIAIS); parc.fill(0.0)
	var i := clampi(int(fmod(eu.s, pista.L) / pista.L * PARCIAIS), 0, PARCIAIS - 1)
	if i == _pi: return
	_pi = i; parc[i] = snappedf(tempo - _volta_ini, .01)
	delta = parc[i] - parc_alvo[i] if parc_alvo.size() == PARCIAIS else INF
# volta fantasma: posição a cada 0,25 s desde a linha de chegada, em pares [metros, lado]
const RASTRO := 0.25
var rastro := []; var rastro_melhor := []
var fantasma := []; var fantasma_t := -1.0
func _rastrear() -> void:
	if eu.s <= 0.0 or eu.fim >= 0.0: return
	var n := int(eu.s / pista.L)
	while rastro.size() / 2 * RASTRO <= tempo - _volta_ini: rastro.append(snappedf(eu.s - n * pista.L, .1)); rastro.append(snappedf(eu.d, .1))
## Onde o fantasma está agora (metros totais, lado), ou INF se não há o que mostrar. Aparece da 2ª volta em diante.
func fantasma_em() -> Vector2:
	var fora := Vector2(INF, 0.0); var n := int(maxf(eu.s, 0.0) / pista.L)
	if fantasma.size() < 8 or n < 1 or eu.fim >= 0.0 or n >= voltas or safety(): return fora
	var x := (tempo - _volta_ini) / RASTRO; var i := int(x)
	if i * 2 + 3 >= fantasma.size(): return fora
	return Vector2(n * pista.L + lerpf(fantasma[i * 2], fantasma[i * 2 + 2], x - i), lerpf(fantasma[i * 2 + 1], fantasma[i * 2 + 3], x - i))

# ---------- safety car ----------
## Entra perto do fim de uma volta: ninguém passa, o pelotão junta, os pneus descansam e o box custa pouco.
const SC_V := 46.0
var sc_volta := 0          # no fim de qual volta ele aparece; 0 = corrida sem safety car
var sc_fase := 0           # 0 ainda não, 1 na pista, 2 apagou as luzes, 3 relargou
var sc_s := 0.0; var sc_v := 0.0; var sc_t := 0.0
var _relargou := false
func safety() -> bool: return sc_fase == 1 or sc_fase == 2
func _safety(dt: float) -> void:
	if sc_volta == 0 or sc_fase == 3: return
	var li: Carro = null
	for c in carros: if c.box_fase == 0 and c.fim < 0.0 and (li == null or c.s > li.s): li = c
	if li == null: return
	if sc_fase == 0:
		if li.s < sc_volta * pista.L - 420.0: return
		if li.s > sc_volta * pista.L - 300.0: sc_volta = 0; return   # passou do ponto (box ou Rebobinar)
		sc_fase = 1; sc_s = li.s + 40.0; sc_v = li.v * .85; _relargou = false
		var al := ordem.filter(func(c): return not c.jogador and c.box_fase == 0 and c.nome != chefe)
		var cu: Carro = al[rng.randi_range(al.size() / 2, al.size() - 1)]; cu.roda_t = 1.0; cu.lento_t = 1.6; cu.lento_f = .5
		for c in carros: c.boost_t = 0.0
		aposta = {}
		ev("safety", {"c": cu})
		if usa_radio and not auto and radio.is_empty() and oferta.is_empty() and pode_box() and eu.box_pedido == "" and eu.pneu < .85 and sc_volta * pista.L + BOX_ENTRA - eu.s > 150.0:
			radio = {"id": "safety", "txt": "Safety car! Parar agora custa metade. Pneus em %d%%." % int(eu.pneu * 100), "a": "Box: pneu novo", "b": "Segurar a posição"}; ev("radio")
		return
	sc_v = move_toward(sc_v, minf(SC_V, pista.vcurva_em(sc_s)) if sc_fase == 1 else minf(78.0, pista.vcurva_em(sc_s)), 24.0 * dt); sc_s += sc_v * dt
	if sc_fase == 1:
		if sc_s > sc_volta * pista.L + 60.0: sc_fase = 2; sc_t = rng.randf_range(1.1, 2.2); ev("safety_sai")
	else:
		sc_t -= dt
		if sc_t > 0.0: return
		sc_fase = 3; sc_t = tempo; ev("relarga")
		for c in carros:
			if not c.jogador and c.box_fase == 0: var q := rng.randf_range(.1, .7); _impulso(c, .5 + q * 1.3, .05 + q * .11)
		if auto: relargar(.4)
## Velocidade atrás do safety car: cada um cola no carro da frente sem passar.
func _v_safety(c: Carro, fr: Carro, gap: float) -> float:
	if fr == null: return clampf(SC_V + (0.0 if sc_fase == 2 else (sc_s - c.s - 14.0) * .9), 10.0, 78.0)
	return clampf(fr.v + (gap - 10.0) * .9, 8.0, 80.0)
## O toque do jogador na relargada: antes da verde queima, depois vale a reação.
func relargar(q: float) -> void:
	if _relargou or sc_fase < 2: return
	_relargou = true
	if sc_fase == 2: eu.lento_t = .9; eu.lento_f = .22; return
	if talentos.has("largada"): q *= 1.3
	if "arranque" in sede: q *= 1.15
	if hab == "largada": q *= 1.0 + hv / 100.0
	_impulso(eu, .5 + q * 1.5, .06 + q * .13)
	if q > .8: largada_boa = true

var fusoes_feitas := 0
var voltou := false                    # usou Rebobinar
var radios_resp := 0
var box_perfeito := 0
var paradas := 0
var decisoes := []                     # {txt, t, pos, g}: o que mudou 12 s depois de cada escolha
var moedas_extra := 0
var auto := false
var nemesis := ""
var chefe := ""                        # rival da Final da liga ou do duelo
var chefe_f := 1.25                    # força dele em relação ao grid
var duelo := 0                         # nível do duelo (1 a 3); 0 = corrida comum
var hab := ""                          # habilidade do piloto e sua força
var hv := 0.0
var ef := ""
var copa := ""                         # regra da Copa do fim de semana
var sede := []                         # melhorias construídas na equipe do jogador
var humor := {}                        # nome do rival -> -3 (furioso) .. 3 (respeito)
var paz := {}                          # nome -> hora em que a trégua acaba
var golpes_dei := {}
var tregua_ok := {}
var quebrou_tregua := {}
var choveu := false
var largada_boa := false
var _fala_t := 0.0

func _init(def_pista: Pista, meu: Dictionary, liga: int, semente := 0, n_voltas := 3) -> void:
	pista = def_pista
	voltas = n_voltas
	ef = pista.info.efeito
	if semente != 0:
		rng.seed = semente
	else:
		rng.randomize()
	nemesis = meu.get("nemesis", ""); copa = meu.get("copa", ""); sede = meu.get("sede", [])
	for k in meu.get("rel", {}): humor[k] = int(meu.rel[k].h)
	if copa == "relampago": voltas = 2
	talentos = meu.get("talentos", {}); marcas = meu.get("marcas", {})
	rebobinas = 1 + int(talentos.get("rebobina", 0))
	trocas = 1 + int(talentos.get("troca", 0)) + (1 if conj("coringa", 2) else 0)
	chefe = meu.get("chefe", ""); duelo = int(meu.get("duelo", 0)); if duelo > 0: chefe_f = Dados.DUELOS[duelo - 1].f
	hab = meu.get("hab", ""); hv = float(meu.get("hv", 0))
	if hab == "tempo": rebobinas += 1
	if "replay" in sede: rebobinas += 1
	if pista.info.get("id", "") in meu.get("dominadas", []): trocas += 1   # quem domina a pista troca cartas uma vez a mais
	if ef == "cartas": trocas += 2
	if hab == "sabia": trocas += int(hv)
	var nomes := Dados.RIVAIS.duplicate()
	for i in range(nomes.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = nomes[i]; nomes[i] = nomes[j]; nomes[j] = t
	for i in nomes.size():
		if nomes[i].nome == nemesis:
			var t = nomes[0]; nomes[0] = nomes[i]; nomes[i] = t
	for i in nomes.size():
		if nomes[i].nome == chefe and i > 0:
			var t = nomes[1]; nomes[1] = nomes[i]; nomes[i] = t
	var minha_vaga := rng.randi_range(4, 7)
	var base := Dados.forca_rivais(liga)
	_base = base
	var k := 0
	for vaga in 8:
		var c := Carro.new()
		c.id = vaga
		if vaga == minha_vaga:
			c.jogador = true
			c.nome = meu.get("nome", "Você")
			c.cor = meu.get("cor", Color.RED)
			c.cor2 = meu.get("cor2", Color.WHITE)
			_atributos(c, meu.get("attr", {}))
			eu = c
		else:
			var r: Dictionary = nomes[k]
			k += 1
			c.nome = r.nome
			c.cor = r.cor
			c.cor2 = r.cor2
			c.estilo = r.estilo
			var f := maxf(0.0, base * rng.randf_range(0.78, 1.16) + rng.randf_range(-1.5, 1.5))
			if c.nome == nemesis:
				f = base * 1.18 + 1.0
			if c.nome == chefe: f = base * chefe_f + 1.0
			var a := {}
			for sl in Dados.SLOTS:
				a[sl] = f * rng.randf_range(0.8, 1.2)
			_atributos(c, a)
		c.arrisca = rng.randf() < 0.45
		c.vaga_box = -45.0 if c.jogador else [-105.0, -91.5, -78.0, -64.5, -31.5, -18.0, -4.5][k - 1]
		c.s = -(vaga * 8.0 + 7.0)
		c.d = -3.0 if vaga % 2 == 0 else 3.0
		c.colocacao = vaga + 1
		carros.append(c)
	ordem = carros.duplicate()
	cruzou.resize(pista.n * voltas + 2)
	cruzou.fill(-1.0)
	chance_chuva = clampf(float(pista.info.chuva) + rng.randf_range(-0.15, 0.15), 0.0, 0.95) if float(pista.info.chuva) > 0 else 0.0
	if rng.randf() < chance_chuva:
		var est := voltas * 34.0
		chuva_ini = rng.randf_range(0.0, est * 0.6) if rng.randf() > 0.3 else -1.0
		chuva_fim = maxf(chuva_ini, 0.0) + rng.randf_range(est * 0.35, est)
		if chuva_ini < 0.0:
			chuva_ini = 0.0
			chuva = 0.8
	if copa == "chuva": chance_chuva = 1.0; chuva_ini = 0.0; chuva_fim = 9999.0; chuva = 1.0
	if rng.randf() < float(meu.get("safety", 0.0)) and voltas > 1: sc_volta = rng.randi_range(1, voltas - 1)
	if rng.randf() < 0.7: dia = ["vento", "suja", "quente", "energia"][rng.randi() % 4]
	if conj("faisca", 2): eu.m_acel *= 1.10
	if conj("pluma", 2): eu.m_curva *= 1.015
	if conj("tita", 2): eu.m_gasto *= 0.8
	if "esteira" in sede: eu.m_vacuo *= 1.2
	if "trilho" in sede: eu.m_curva *= 1.012
	if "borracha" in sede: eu.m_gasto *= 0.9
	if "muralha" in sede: eu.escudo_t = 7.0
	match hab: # habilidades que valem desde a largada
		"borracha": eu.m_gasto *= 1.0 - hv / 100.0
		"vacuo": eu.m_vacuo *= 1.0 + hv / 100.0
		"curvas": eu.m_curva *= 1.0 + hv / 100.0
		"cobra": dar_carta(eu, {"id": "foguete", "rar": int(hv)})
		"duas":
			var ids := Dados.CARTAS.keys(); ids.erase("anfibio")
			for i in 2: dar_carta(eu, {"id": ids.pop_at(rng.randi_range(0, ids.size() - 1)), "rar": int(hv)})
	if conj("coringa", 4):
		var livres := Dados.CARTAS.keys().filter(func(k): return k != "anfibio" and not eu.cartas.has(k))
		dar_carta(eu, {"id": livres[rng.randi() % livres.size()], "rar": 1})
	if "mao" in sede: dar_carta(eu, {"id": _carta_livre(eu), "rar": 0})
	if copa == "caos":
		for c in carros:
			for i in 2: dar_carta(c, {"id": _carta_livre(c), "rar": rng.randi_range(0, 2)})
	fusoes_feitas = 0
	eventos.clear()
	for c in carros:
		if not c.jogador:
			if chuva > 0.5:
				c.composto = "chuva"
			else:
				c.composto = "macio" if c.estilo == "agressivo" or rng.randf() < 0.35 else "duro"

func _atributos(c: Carro, a: Dictionary) -> void:
	c.nota = 0.0
	# O que vale é a peça comparada com o nível da liga: assim cada melhoria pesa
	# igual no Bronze e no Diamante, e peças e rank andam juntos.
	var r := {}
	for sl in Dados.SLOTS:
		var v := float(a.get(sl, 0.0))
		c.nota += v / 5.0
		r[sl] = clampf(30.0 + _base * 0.25 + 42.0 * log((v + 1.0) / (_base + 1.0)), 0.0, 90.0)
	a = r
	c.m_top = 1.0 + float(a.get("motor", 0)) * 0.0021
	c.m_acel = 1.0 + float(a.get("asa_t", 0)) * 0.0075
	c.m_curva = 1.0 + float(a.get("asa_d", 0)) * 0.0024
	c.m_gasto = 1.0 / (1.0 + float(a.get("pneus", 0)) * 0.010)
	c.m_vacuo = 1.0 + float(a.get("carro", 0)) * 0.018

func _carta_livre(c: Carro) -> String:
	var livres := Dados.CARTAS.keys().filter(func(k): return k != "anfibio" and not c.cartas.has(k))
	return livres[rng.randi() % livres.size()]

## Para que lado a pista puxa hoje: +1 pede asa baixa (retas), -1 pede asa alta (curvas).
func favor(agua := 0.0) -> float:
	return clampf(pista.retas + {"vento": 0.6, "suja": -0.6}.get(dia, 0.0) - agua * 1.2, -1.5, 1.5)

## O jogador tem n peças ou mais da marca?
func conj(marca: String, n: int) -> bool:
	return int(marcas.get(marca, 0)) >= n

func ev(tipo: String, dados := {}) -> void:
	dados["t"] = tipo
	eventos.append(dados)

# ---------- largada ----------
func largar(qualidade: float) -> void:
	largou = true
	for c in carros:
		var q := qualidade if c.jogador else rng.randf_range(0.1, 0.75)
		if c.jogador and talentos.has("largada"):
			q *= 1.4
		if c.jogador and "arranque" in sede and q > 0.0: q *= 1.2
		if c.jogador and hab == "largada" and q > 0.0: q *= 1.0 + hv / 100.0
		if q < 0.0:
			c.lento_t = 0.8
			c.lento_f = 0.5
		else:
			c.boost_t = 0.6 + q * 1.6
			c.boost_f = 0.10 + q * 0.16
	ev("largou")

# ---------- passo ----------
func passo(dt: float) -> void:
	if not largou or acabou:
		return
	tempo += dt
	_fala_t -= dt
	if chuva > 0.5: choveu = true
	for q in decisoes: if q.g == null and tempo - q.t > 12.0: q.g = q.pos - eu.colocacao
	_clima(dt)
	_foto_t -= dt
	if _foto_t <= 0.0:
		_foto_t = PASSO_FOTO
		_ordenar()
		_fotografar()
	_safety(dt)
	for i in ordem.size():
		_mover(ordem[i], dt)
	_parcial(); _rastrear()
	_contatos()
	_manchas(dt)
	if usa_radio and eu.fim < 0.0 and not safety():
		_radio(dt)
	if not aposta.is_empty():
		aposta.t -= dt
		if ultrapassagens - aposta.base >= aposta.meta:
			moedas_extra += aposta.premio
			ev("aposta", {"ok": true, "premio": aposta.premio})
			aposta = {}
		elif aposta.t <= 0.0:
			ev("aposta", {"ok": false})
			aposta = {}

func _clima(dt: float) -> void:
	var alvo := 1.0 if chuva_ini >= 0.0 and tempo >= chuva_ini and tempo < chuva_fim else 0.0
	var antes := chuva
	chuva = move_toward(chuva, alvo, dt / 7.0)
	if antes < 0.25 and chuva >= 0.25:
		ev("chuva", {"on": true})
	elif antes > 0.25 and chuva <= 0.25:
		ev("chuva", {"on": false})

func _mover(c: Carro, dt: float) -> void:
	var L := pista.L
	c.boost_t = maxf(0.0, c.boost_t - dt)
	c.lento_t = maxf(0.0, c.lento_t - dt)
	if c.jogador and _troco > 0.0:
		_troco -= dt
		if _troco <= 0.0: _impulso(c, 1.5, 0.12)
	c.escudo_t = maxf(0.0, c.escudo_t - dt)
	c.bloqueio_t = maxf(0.0, c.bloqueio_t - dt)
	c.roda_t = maxf(0.0, c.roda_t - dt)
	if c.box_fase > 0:
		_box(c, dt)
		return
	var correndo := c.fim < 0.0
	# --- modo de pilotagem e bateria ---
	if not c.jogador or auto:
		_modo_auto(c)
	var sc := correndo and safety(); var ultima := correndo and int(maxf(c.s, 0.0) / L) >= voltas - 1
	var modo := c.modo if correndo and not sc else POUPAR
	var regen := (0.018 if ef == "bateria" else 0.010) * (1.0 + c.val("regen"))
	if ultima and c.tem("finale"): c.bateria += .06 * dt
	if modo == ATAQUE:
		var gasto := 0.058
		if c.tem("perpetuo"):
			gasto *= 0.5
		if c.jogador and talentos.has("bateria"):
			gasto *= 0.75
		if c.jogador and conj("faisca", 4): gasto *= 0.65
		if c.jogador and hab == "bateria": gasto *= 1.0 - hv / 100.0
		c.bateria -= gasto * dt
		if c.bateria <= 0.0:
			c.bateria = 0.0
			c.modo = NORMAL
			if c.jogador:
				ev("sem_bateria")
	elif modo == POUPAR:
		c.bateria += regen * 4.5 * dt
	else:
		c.bateria += regen * dt
	c.bateria = clampf(c.bateria, 0.0, 1.0)
	# --- vácuo ---
	var alvo_d := pista.linha_em(c.s + 10.0)
	var teto := 999.0
	var melhor_frente: Carro = null
	var gap_frente := 999.0
	for o in carros:
		if o == c or o.box_fase > 0:
			continue
		var g := o.s - c.s
		if g > 0.0 and g < gap_frente:
			gap_frente = g
			melhor_frente = o
	c.vacuo = 0.0
	if melhor_frente != null and gap_frente < 34.0 and gap_frente > 4.0:
		var lado := absf(melhor_frente.d - c.d)
		if lado < 2.6:
			c.vacuo = (1.0 - (gap_frente - 4.0) / 30.0) * (1.0 - lado / 2.6)
	# --- velocidade alvo ---
	var top := 80.0 * c.m_top
	var acel := 21.0 * c.m_acel
	var mc := c.m_curva
	if c.jogador:
		var lado: float = Dados.ACERTOS[acerto].lado
		if lado != 0.0:
			var ganho := lado * favor(chuva) - 0.2
			mc *= 1.0 + 0.020 * ganho; top *= 1.0 + 0.006 * ganho + 0.008 * lado
	top *= 1.0 + c.val("motor")
	if ultima: top *= 1.0 + c.val("final")
	if gap_frente < 22.0: mc *= 1.0 + c.val("mergulho")
	acel *= 1.0 + c.val("acel")
	mc *= 1.0 + c.val("curvas") * (1.4 if ef == "curvas" else 1.0)
	var fx := c.tem("fenix")
	if c.colocacao >= 5 or fx:
		top *= 1.0 + c.val("azarao")
	if c.colocacao <= 3 or fx:
		top *= 1.0 + c.val("fuga")
	if modo == ATAQUE:
		top *= 1.045
		acel *= 1.2
		mc *= 1.02
		if ef == "ataque": top *= 1.02; mc *= 1.015
	elif modo == POUPAR:
		top *= 0.955
		mc *= 0.985
	top *= 1.0 + 0.05 * c.vacuo * c.m_vacuo * (1.0 + c.val("vacuo")) * (1.6 if ef == "vacuo" else 1.0)
	# pneus e clima
	var comp: Dictionary = Dados.COMPOSTOS[c.composto]
	mc *= float(comp.grip) * (1.0 - 0.20 * clampf((0.5 - c.pneu) / 0.5, 0.0, 1.0))
	var anf := c.val("anfibio") + (hv / 100.0 if c.jogador and hab == "chuva" else 0.0)
	if c.composto == "chuva":
		mc *= 1.0 + 0.055 * chuva - 0.02 * (1.0 - chuva)
		top *= 1.0 - 0.02 * (1.0 - chuva)
	else:
		mc *= 1.0 - (0.17 - minf(anf, 0.15)) * chuva
		acel *= 1.0 - 0.15 * chuva
	if chuva > 0.0:
		mc *= 1.0 + anf * 0.5 * chuva
	if ef == "lua": top *= 1.05; mc *= 0.95
	if ef == "gelo":
		acel *= 0.8
		mc *= 0.95
	# equilíbrio leve: quem está muito longe do pelotão é puxado de volta
	if not c.jogador and eu.fim < 0.0:
		var dif := (c.s - eu.s) / 100.0
		top *= 1.0 - clampf(dif * 0.018, -0.018, 0.035)
	if c.boost_t > 0.0:
		top *= 1.0 + c.boost_f
		acel *= 2.2
		mc *= 1.0 + c.boost_f * 0.45
	if c.lento_t > 0.0:
		top *= 1.0 - c.lento_f
		mc *= 1.0 - c.lento_f * 0.8
	if c.roda_t > 0.0:
		top *= 0.45
	if c.bloqueio_t > 0.0:
		top *= 0.985
	if not correndo:
		top *= 0.75
	if sc and c.roda_t <= 0.0: top = _v_safety(c, melhor_frente, gap_frente); acel = 30.0
	var vc := pista.vcurva_em(c.s + c.v * 0.05) * mc
	var alvo := minf(top, vc)
	# --- tráfego: escolher lado ou seguir ---
	var perto := 7.0 + maxf(0.0, c.v - (melhor_frente.v if melhor_frente else 0.0)) * 0.9
	if not sc and melhor_frente != null and gap_frente < 15.0 + perto * 0.5:
		var o := melhor_frente
		if absf(o.d - c.d) < 2.7 and (alvo > o.v - 1.0):
			var esq := o.d - 2.9
			var dirr := o.d + 2.9
			var lim := Pista.MEIA - 1.3
			var ce := absf(esq - alvo_d) if esq > -lim else 99.0
			var cd := absf(dirr - alvo_d) if dirr < lim else 99.0
			for q in carros:
				if q != c and q != o and absf(q.s - c.s) < 7.0:
					if absf(q.d - esq) < 2.0: ce += 8.0
					if absf(q.d - dirr) < 2.0: cd += 8.0
			alvo_d = esq if ce < cd else dirr
			if o.bloqueio_t > 0.0:
				teto = o.v * 0.995
			elif gap_frente < 7.5 and absf(o.d - c.d) < 1.9:
				teto = o.v * 1.0
		elif gap_frente < 9.0 and absf(o.d - c.d) < 3.0:
			alvo_d = c.d
	for q in carros:
		if q != c and absf(q.s - c.s) < 5.5 and absf(q.d - alvo_d) < 2.3 and signf(q.d - c.d) == signf(alvo_d - c.d):
			alvo_d = q.d - signf(q.d - c.d) * 2.4
	if c.bloqueio_t > 0.0:
		for q in carros:
			if q != c and c.s - q.s > 0.0 and c.s - q.s < 14.0:
				alvo_d = q.d
	alvo = minf(alvo, teto)
	# --- entrada no box ---
	if c.box_pedido != "" and correndo:
		var r := fposmod(c.s, L) - L
		if r > BOX_ENTRA and r < BOX_ENTRA + 20.0 and int(c.s / L) < voltas - 1:
			c.box_fase = 1
			if c.jogador: paradas += 1
			ev("box_entra", {"c": c})
			return
	# --- integra ---
	c.freando = c.v > alvo + 1.5
	if c.v < alvo:
		var falta := 1.0 - clampf(c.v / maxf(top, 1.0), 0.0, 1.0)
		c.v = minf(alvo, c.v + acel * (0.10 + 1.0 * falta) * dt)
	else:
		c.v = maxf(alvo, c.v - Pista.FREIO * 1.35 * dt)
	var antes := c.s
	c.s += c.v * dt
	alvo_d = clampf(alvo_d, -Pista.MEIA + 1.3, Pista.MEIA - 1.3)
	var quer := clampf((alvo_d - c.d) * 2.2, -7.5, 7.5) * clampf(c.v / 25.0, 0.0, 1.0)
	c.vd = lerpf(c.vd, quer, 1.0 - exp(-6.0 * dt))
	c.d += c.vd * dt
	# --- desgaste ---
	if correndo and c.s > 0.0:
		var g := float(comp.gasto) / L * c.v * dt * c.m_gasto * (1.0 - c.val("borracha"))
		g *= [0.55, 1.0, 1.7][modo]
		if ultima and c.tem("finale"): g = 0.0
		if ef == "gasto": g *= 1.45
		if dia == "quente": g *= 1.35
		if c.composto == "chuva" and chuva < 0.4: g *= 1.8
		c.pneu = maxf(0.5 if c.tem("casca") else 0.0, c.pneu - g)
	# --- estilingue ---
	var k := absf(pista.curva_em(c.s))
	if k > 0.012:
		c.em_curva = 0.35
	elif c.em_curva > 0.0:
		c.em_curva -= dt
		if c.em_curva <= 0.0 and c.tem("estilingue"):
			_impulso(c, 1.4, 0.13)
			if c.jogador: ev("poder", {"nome": "ESTILINGUE"})
		elif c.em_curva <= 0.0 and c.jogador and conj("pluma", 4): _impulso(c, 0.45, 0.045)
	if not sc: _ativas(c, dt)
	_passagens(c, antes)

func _impulso(c: Carro, t: float, f: float) -> void:
	if safety(): return
	if ef == "impulso": t *= 1.35
	c.boost_f = maxf(f, c.boost_f if c.boost_t > 0.0 else 0.0)
	c.boost_t = maxf(c.boost_t, t)

func _modo_auto(c: Carro) -> void:
	if c.modo == ATAQUE:
		if c.bateria < 0.05: c.modo = NORMAL
	elif c.bateria > (0.45 if c.estilo == "agressivo" else 0.75) and c.pneu > 0.2:
		c.modo = ATAQUE
	elif c.pneu < 0.18 and c.estilo == "frio":
		c.modo = POUPAR
	elif c.modo == POUPAR and c.bateria > 0.5:
		c.modo = NORMAL

func _passagens(c: Carro, antes: float) -> void:
	var L := pista.L
	if c.s < 0.0:
		return
	# marca do líder (para calcular diferenças de tempo)
	var a := maxi(0, int(antes / pista.ds))
	var b := int(c.s / pista.ds)
	for i in range(a, b + 1):
		if i < cruzou.size() and cruzou[i] < 0.0:
			cruzou[i] = tempo
	if c.fim >= 0.0:
		return
	# portões de cartas
	var np := pista.portoes.size()
	var volta := c.portao / np
	if volta < voltas and c.s >= volta * L + pista.portoes[c.portao % np]:
		c.portao += 1
		if c.jogador:
			oferta = sortear_cartas(c)
			ev("portao")
		else:
			var o := sortear_cartas(c)
			var melhor := o[0]
			for q in o:
				if q.rar > melhor.rar: melhor = q
			dar_carta(c, melhor if rng.randf() < 0.6 else o[rng.randi_range(0, 2)])
	# voltas
	if int(antes / L) != int(c.s / L) and antes > 0.0 or (antes <= 0.0 and c.s > 0.0):
		var v := int(c.s / L)
		if c.jogador and v > 0:
			var tv := tempo - _volta_ini
			if melhor_volta < 0.0 or tv < melhor_volta: melhor_volta = tv; parc_melhor = parc.duplicate(); rastro_melhor = rastro
			if fantasma_t < 0.0 or tv < fantasma_t: fantasma = rastro; fantasma_t = tv
			rastro = []
			ev("volta", {"n": v + 1, "tempo": tv, "dif": tv - volta_alvo if volta_alvo > 0.0 else INF})
			if volta_alvo < 0.0 or tv < volta_alvo: volta_alvo = tv; parc_alvo = parc.duplicate()
			_volta_ini = tempo
			if "muralha" in sede and v < voltas: c.escudo_t = maxf(c.escudo_t, 7.0)
		if v >= voltas:
			c.fim = tempo - (c.s - voltas * L) / maxf(c.v, 1.0)
			ev("chegou", {"c": c})
			if c.jogador:
				_finalizar()

# ---------- cartas ----------
func sortear_cartas(c: Carro) -> Array[Dictionary]:
	var pool := []
	for id in Dados.CARTAS:
		if c.cartas.has(id) and c.cartas[id].lv >= 3:
			continue
		if id == "anfibio" and chance_chuva < 0.2 and chuva <= 0.0:
			continue
		pool.append(id)
	var saida: Array[Dictionary] = []
	var sorte := 0.0
	if c.jogador:
		sorte = 0.06 * int(talentos.get("sorte", 0)) + (0.05 if hab == "sabia" else 0.0)
		if c.colocacao >= 6: sorte += 0.05
	# a partir da 3ª carta, uma vaga tende a completar uma fusão
	if c.cartas.size() >= 2 and rng.randf() < 0.45:
		var cand := []
		for f in Dados.FUSOES:
			var A: String = Dados.FUSOES[f].a
			var B: String = Dados.FUSOES[f].b
			if c.cartas.has(A) != c.cartas.has(B):
				var falta := B if c.cartas.has(A) else A
				if falta in pool: cand.append(falta)
		if cand.size() > 0:
			var id: String = cand[rng.randi_range(0, cand.size() - 1)]
			pool.erase(id)
			saida.append(_carta(c, id, sorte))
	while saida.size() < 3:
		var id: String = pool.pop_at(rng.randi_range(0, pool.size() - 1))
		saida.append(_carta(c, id, sorte))
	# embaralha para a fusão não ficar sempre na esquerda
	var j := rng.randi_range(0, 2)
	var t := saida[0]; saida[0] = saida[j]; saida[j] = t
	return saida

func _carta(c: Carro, id: String, sorte: float) -> Dictionary:
	var r := rng.randf() - sorte
	var rar := 3 if r < 0.05 else (2 if r < 0.18 else (1 if r < 0.48 else 0))
	var fus := ""
	if not c.cartas.has(id):
		for o in c.cartas:
			var f := Dados.fusao_de(id, o)
			if f != "": fus = f
	return {"id": id, "rar": rar, "fusao": fus, "lv": (c.cartas[id].lv if c.cartas.has(id) else 0) + 1}

func dar_carta(c: Carro, q: Dictionary) -> void:
	var base: Dictionary = Dados.CARTAS[q.id]
	var v: float = base.v[q.rar]
	if c.cartas.has(q.id):
		c.cartas[q.id].lv += 1
		c.cartas[q.id].val += v * 0.7
		c.cartas[q.id].rar = maxi(c.cartas[q.id].rar, q.rar)
	else:
		c.cartas[q.id] = {"lv": 1, "val": v, "rar": q.rar}
		if base.tipo == "A":
			c.recarga[q.id] = 2.5
	ev("carta", {"c": c, "id": q.id, "rar": q.rar})
	for f in Dados.FUSOES:
		if not c.tem(f) and c.cartas.has(Dados.FUSOES[f].a) and c.cartas.has(Dados.FUSOES[f].b):
			c.fusoes.append(f)
			if c.jogador: fusoes_feitas += 1
			ev("fusao", {"c": c, "id": f})

func escolher(i: int) -> void:
	if oferta.is_empty(): return
	var q := oferta[i]
	oferta = []
	_decidiu("Carta " + Dados.CARTAS[q.id].nome)
	dar_carta(eu, q)

func trocar_cartas() -> bool:
	if trocas <= 0 or oferta.is_empty(): return false
	trocas -= 1
	oferta = sortear_cartas(eu)
	return true

func melhor_oferta() -> int:
	var m := 0
	var mp := -1.0
	for i in oferta.size():
		var p: float = oferta[i].rar * 1.0 + (2.5 if oferta[i].fusao != "" else 0.0) + (0.4 if oferta[i].lv > 1 else 0.0)
		if oferta[i].id in ["motor", "curvas"]: p += 0.8
		if p > mp: mp = p; m = i
	return m

## O automático acerta só parte das escolhas: quem decide leva vantagem.
func oferta_auto() -> int:
	return melhor_oferta() if rng.randf() < 0.45 else rng.randi_range(0, oferta.size() - 1)

# ---------- habilidades ativas ----------
func recarga_total(c: Carro, id: String) -> float:
	return float(Dados.CARTAS[id].cd) * (1.0 - 0.08 * (c.cartas[id].lv - 1)) * (0.7 if ef == "ativas" else 1.0) * (0.75 if dia == "energia" else 1.0)

func _ativas(c: Carro, dt: float) -> void:
	if c.fim >= 0.0: return
	for id in c.recarga:
		var vel := 1.0
		if id == "nitro" and c.tem("hipervacuo") and c.vacuo > 0.1: vel = 3.0
		c.recarga[id] -= dt * vel
		# jogador: a carta espera 5 s pelo toque antes de disparar sozinha
		var limite := (-5.0 if c.jogador and not auto else -0.4)
		if c.recarga[id] <= limite and _vale_usar(c, id):
			usar(c, id, false)

func _vale_usar(c: Carro, id: String) -> bool:
	var f := _na_frente(c, 95.0)
	match id:
		"foguete", "ima": return f != null
		"emp": 
			for o in carros:
				if o != c and absf(o.s - c.s) < 40.0 and o.box_fase == 0: return true
			return false
		"oleo":
			for o in carros:
				if o != c and c.s - o.s > 4.0 and c.s - o.s < 50.0: return true
			return false
		"ladrao": return f != null
		"remendo": return c.pneu < .88
		"nitro": return pista.vcurva_em(c.s + 60.0) > 60.0
	return true

func _na_frente(c: Carro, alcance: float) -> Carro:
	var m: Carro = null
	# rival furioso procura você primeiro; em trégua ou com respeito, prefere os outros
	if not c.jogador:
		var x0 := eu.s - c.s; var h: int = humor.get(c.nome, 0)
		if h <= -2 and not em_paz(c) and x0 > 0.0 and x0 < alcance * 0.7 and eu.box_fase == 0 and eu.fim < 0.0: return eu
		if h >= 2 or em_paz(c):
			for o in carros:
				var x := o.s - c.s
				if o != c and o != eu and x > 0.0 and x < alcance and o.box_fase == 0 and o.fim < 0.0 and (m == null or x < m.s - c.s): m = o
			return m
	var g := alcance
	for o in carros:
		var x := o.s - c.s
		if o != c and x > 0.0 and x < g and o.box_fase == 0 and o.fim < 0.0:
			g = x; m = o
	return m

func em_paz(c: Carro) -> bool:
	return float(paz.get(c.nome, -1.0)) > tempo

## Um rival fala com você: qual é o tipo de momento em Dados.FALAS. Uma fala por vez, com intervalo.
func _fala(c: Carro, qual: int) -> void:
	if c.jogador or _fala_t > 0.0 or not Dados.FALAS.has(c.nome): return
	_fala_t = 11.0
	ev("fala", {"c": c, "txt": Dados.FALAS[c.nome][qual]})

## Disparo manual do jogador: 40% mais forte que o automático.
func tocar_ativa(id: String) -> bool:
	if not eu.recarga.has(id) or eu.recarga[id] > 0.0 or eu.box_fase > 0 or eu.fim >= 0.0: return false
	if safety(): ev("sem_safety"); return false
	if id in ["foguete", "ima", "ladrao"] and _na_frente(eu, 95.0) == null:
		ev("sem_alvo")
		return false
	usar(eu, id, true)
	return true

func bonus_toque() -> float:
	return 1.4 + (hv / 100.0 if hab == "toque" else 0.0)

func usar(c: Carro, id: String, manual: bool) -> void:
	c.recarga[id] = recarga_total(c, id)
	var p := c.val(id) * (bonus_toque() if manual else 1.0)
	ev("usou", {"c": c, "id": id, "manual": manual})
	match id:
		"nitro": _impulso(c, 2.0, p)
		"remendo": c.pneu = minf(1.0, c.pneu + p); _impulso(c, 1.2, .08)
		"ladrao":
			var o := _na_frente(c, 95.0); _impulso(c, 1.6, .10)
			if o:
				if o.escudo_t <= 0.0: o.bateria = maxf(0.0, o.bateria - p); c.bateria = minf(1.0, c.bateria + p)
				golpe(c, o, id, .13, 1.6)
		"escudo": c.escudo_t = 7.0
		"foguete":
			var alvos := 3 if c.tem("tempestade") else 1
			var de := c
			for i in alvos:
				var o := _na_frente(de, 95.0)
				if o == null: break
				golpe(c, o, id, p, 1.5)
				de = o
		"emp":
			for o in carros:
				if o != c and absf(o.s - c.s) < 45.0 and o.box_fase == 0:
					golpe(c, o, id, p, 2.0)
		"oleo": _mid += 1; manchas.append({"id": _mid, "s": c.s - 5.0, "d": c.d, "dono": c, "t": 11.0, "p": p})
		"ima":
			var o := _na_frente(c, 95.0)
			_impulso(c, 2.4, p)
			if o: 
				golpe(c, o, id, p * 0.45, 2.0)

func golpe(de: Carro, em: Carro, id: String, forca: float, dur: float) -> void:
	if em.escudo_t > 0.0:
		_impulso(em, 1.8, em.val("escudo"))
		ev("bloqueou", {"de": de, "em": em, "id": id})
		if em.tem("espelho") and de != em:
			de.lento_t = dur; de.lento_f = clampf(forca, 0.0, 0.7)
			ev("golpe", {"de": em, "em": de, "id": "espelho"})
		else:
			em.escudo_t = 0.0
		return
	if em.jogador and talentos.has("blindagem"): dur *= 0.65
	if em.jogador and conj("tita", 4): dur *= 0.6
	if em.jogador and "casco" in sede: dur *= 0.85
	if em.jogador and hab == "casca": dur *= 1.0 - hv / 100.0; _troco = dur + 0.1
	em.lento_t = maxf(em.lento_t, dur)
	em.lento_f = clampf(forca, 0.0, 0.7)
	if id in ["foguete", "oleo"]:
		em.roda_t = 0.7 * (0.65 if em.jogador and talentos.has("blindagem") else 1.0)
	ev("golpe", {"de": de, "em": em, "id": id})
	if de.jogador and not em.jogador:
		golpes_dei[em.nome] = int(golpes_dei.get(em.nome, 0)) + 1
		if em_paz(em): paz.erase(em.nome); quebrou_tregua[em.nome] = true
		_fala(em, 2)

func _manchas(dt: float) -> void:
	for i in range(manchas.size() - 1, -1, -1):
		var m := manchas[i]
		m.t -= dt
		var gasta := false
		for c in carros:
			if c != m.dono and c.box_fase == 0 and absf(c.s - m.s) < 3.0 and absf(c.d - m.d) < 1.8:
				golpe(m.dono, c, "oleo", m.p, 1.2)
				gasta = true
				break
		if m.t <= 0.0 or gasta:
			manchas.remove_at(i)

func _contatos() -> void:
	for i in carros.size():
		var a := carros[i]
		if a.box_fase > 0: continue
		for j in range(i + 1, carros.size()):
			var b := carros[j]
			if b.box_fase > 0: continue
			var ds := a.s - b.s
			var dd := a.d - b.d
			if absf(ds) < 5.0 and absf(dd) < 2.1:
				var lado := signf(dd) if dd != 0.0 else 1.0
				var e := (2.1 - absf(dd)) * 0.18
				a.d = clampf(a.d + lado * e, -5.9, 5.9)
				b.d = clampf(b.d - lado * e, -5.9, 5.9)
				if absf(dd) < 1.5 and absf(ds) > 3.0:
					var tras := b if ds > 0.0 else a
					var fr := a if ds > 0.0 else b
					tras.v = minf(tras.v, maxf(fr.v, 12.0))
				if (a.jogador or b.jogador) and absf(a.v - b.v) > 3.0 and rng.randf() < 0.05:
					ev("faisca", {"a": a, "b": b})

# ---------- box ----------
func pedir_box(composto: String) -> void:
	eu.box_pedido = composto

func pode_box() -> bool:
	return eu.fim < 0.0 and eu.box_fase == 0 and int(maxf(eu.s, 0.0) / pista.L) < voltas - 1

func _box(c: Carro, dt: float) -> void:
	var L := pista.L
	var r := fposmod(c.s + L * 0.5, L) - L * 0.5   # distância até a linha (negativa = antes)
	var antes := c.s
	match c.box_fase:
		1:
			var falta := c.vaga_box - r
			var alvo := minf(V_BOX, sqrt(maxf(0.0, 2.0 * 26.0 * falta)) + 1.0)
			c.v = move_toward(c.v, alvo, 60.0 * dt)
			c.d = move_toward(c.d, BOX_LATERAL if falta < 17.0 else BOX_FAIXA, (9.0 if falta < 17.0 else 14.0) * dt)
			c.s += c.v * dt
			if falta < 0.4:
				c.v = 0.0
				c.box_fase = 2
				c.box_t = 0.0
				c.parado_t = 2.6 if not c.jogador else (3.4 if not auto else 2.5)
				if c.jogador: c.parado_t *= _f_box()
				ev("box_parou", {"c": c})
		2:
			c.box_t += dt
			if c.box_t >= c.parado_t:
				c.composto = c.box_pedido
				c.box_pedido = ""
				c.pneu = 1.0
				c.bateria = minf(1.0, c.bateria + 0.35)
				c.box_fase = 3
				ev("box_saiu", {"c": c})
		3:
			c.v = move_toward(c.v, V_BOX if r < 25.0 else 62.0, 34.0 * dt)
			c.s += c.v * dt
			if r <= 30.0: c.d = move_toward(c.d, BOX_FAIXA, 6.0 * dt)
			if r > 30.0:
				c.d = move_toward(c.d, 4.0, 9.0 * dt)
				if c.d <= 5.6:
					c.box_fase = 0
					c.vd = 0.0
	_passagens(c, antes)

func _f_box() -> float: return (0.7 if talentos.has("box") else 1.0) * (0.85 if "macaco" in sede else 1.0) * (0.6 if ef == "box" else 1.0)

## Minijogo do pit stop: precisao 1 = perfeito, 0 = ruim.
func box_toque(precisao: float) -> void:
	if eu.box_fase != 2: return
	eu.parado_t = maxf(eu.box_t + 0.05, lerpf(3.4, 1.7, precisao) * _f_box())
	if precisao > 0.85:
		box_perfeito += 1
		_impulso(eu, 0.0, 0.0)
	ev("box_toque", {"q": precisao})

func _ia_box(c: Carro) -> void:
	if c.box_pedido != "" or c.box_fase > 0 or c.fim >= 0.0: return
	var v := int(maxf(c.s, 0.0) / pista.L)
	if v >= voltas - 1: return
	var resto := voltas - c.s / pista.L
	if chuva > 0.7 and c.composto != "chuva" and chuva_fim - tempo > 28.0 and not c.arrisca and rng.randf() < 0.02:
		c.box_pedido = "chuva"
	elif chuva < 0.2 and c.composto == "chuva" and resto > 0.9 and rng.randf() < 0.05:
		c.box_pedido = "macio"
	elif sc_fase == 1 and c.arrisca and c.pneu < .62 and rng.randf() < .03: c.box_pedido = "macio" if chuva < .4 else "chuva"
	elif c.pneu < 0.22 and resto > 1.3 and rng.randf() < 0.05:
		c.box_pedido = "macio" if chuva < 0.4 else "chuva"

# ---------- ordem ----------
func _ordenar() -> void:
	var velha := {}
	for i in ordem.size(): velha[ordem[i]] = i
	ordem.sort_custom(func(a, b):
		if a.fim >= 0.0 and b.fim >= 0.0: return a.fim < b.fim
		if (a.fim >= 0.0) != (b.fim >= 0.0): return a.fim >= 0.0
		return a.s > b.s)
	for i in ordem.size():
		var c := ordem[i]
		c.colocacao = i + 1
		if tempo > 2.5:
			for j in range(i + 1, velha[c] + 1):
				var o := ordem[j] if j < ordem.size() else null
				if o != null and velha[o] < velha[c]:
					_ultrapassou(c, o)
		if not c.jogador or auto: _ia_box(c)

func _ultrapassou(c: Carro, o: Carro) -> void:
	if c.box_fase > 0 or o.box_fase > 0 or c.fim >= 0.0 or safety(): return
	if c.tem("vampiro"): c.bateria = minf(1.0, c.bateria + .25); o.bateria = maxf(0.0, o.bateria - .25)
	if c.val("embalo") > 0.0:
		_impulso(c, 2.5, c.val("embalo"))
	if c.jogador and hab == "embalo": _impulso(c, 2.5, hv / 100.0)
	if c.jogador and "dono" in sede: _impulso(c, 2.5, 0.06)
	if c.tem("cacador"):
		for id in c.recarga: c.recarga[id] -= 5.0
	if c.jogador:
		ultrapassagens += 1
		_gravar_lance(o)
		ev("passei", {"o": o}); if rng.randf() < 0.4: _fala(o, 4)
	elif o.jogador:
		ev("levei", {"o": c}); if rng.randf() < 0.6: _fala(c, 3)

func diferenca(c: Carro) -> float:
	if c.fim >= 0.0 and ordem[0].fim >= 0.0: return c.fim - ordem[0].fim
	if c == ordem[0]: return 0.0
	if c.s <= 0.0: return (ordem[0].s - c.s) / 40.0
	var i := int(c.s / pista.ds)
	if i < cruzou.size() and cruzou[i] >= 0.0: return maxf(0.0, tempo - cruzou[i])
	return (ordem[0].s - c.s) / maxf(c.v, 30.0)

# ---------- guardar a corrida no meio ----------
## Tudo o que a simulação sabe, sem objetos: carro vira o número dele. Serve para continuar depois que o celular fechou o jogo.
const FORA := ["pista", "carros", "eu", "rng", "eventos", "fotos", "trilha", "lance", "_lance", "fantasma"]
static func _vars(o: Object) -> Array: return o.get_property_list().filter(func(q): return q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE).map(func(q): return q.name)
static func _solta(x):
	if x is Carro: return {"#c": x.id}
	if x is Array: return Array(x).map(func(q): return _solta(q))
	if x is Dictionary:
		var o := {}
		for k in x: o[k] = _solta(x[k])
		return o
	return x
func _prende(x):
	if x is Dictionary and x.has("#c"): return carros[x["#c"]]
	if x is Array: return x.map(func(q): return _prende(q))
	if x is Dictionary:
		var o := {}
		for k in x: o[k] = _prende(x[k])
		return o
	return x
func guardar() -> Dictionary:
	var o := {"pista": pista.info.id, "eu": eu.id, "rng": [rng.seed, rng.state], "v": {}, "c": []}
	for k in _vars(self): if not k in FORA: o.v[k] = _solta(get(k))
	for c in carros:
		var q := {}
		for k in _vars(c): q[k] = _solta(c.get(k))
		o.c.append(q)
	return o
static func retomar(g: Dictionary, p: Pista) -> Corrida:
	var s := Corrida.new(p, {}, 0, 1, int(g.v.voltas))
	for i in 8: s._poe(s.carros[i], g.c[i])
	s.eu = s.carros[int(g.eu)]; s._poe(s, g.v); s.rng.seed = g.rng[0]; s.rng.state = g.rng[1]; s.eventos.clear(); return s
func _poe(o: Object, q: Dictionary) -> void:
	for k in q:
		var a = o.get(k); var n = _prende(q[k])
		if a is Array and a.is_typed(): a.assign(n)
		else: o.set(k, n)

# ---------- rebobinar ----------
func _fotografar() -> void:
	var f := {"sc": [sc_volta, sc_fase, sc_s, sc_v, sc_t, _relargou], "ras": [rastro, rastro.size(), rastro_melhor, fantasma, fantasma_t], "tempo": tempo, "chuva": chuva, "golpes": golpes_dei.duplicate(), "quebrou": quebrou_tregua.duplicate(), "ultra": ultrapassagens, "extra": moedas_extra, "paradas": paradas, "volta_ini": _volta_ini, "voltas": [melhor_volta, parc_melhor, volta_alvo, parc_alvo], "c": []}
	for c in carros: f.c.append(c.foto())
	fotos.append(f)
	if fotos.size() > int(REBOBINAR_SEG / PASSO_FOTO): fotos.pop_front()
	var q := {"t": tempo, "c": carros.map(func(c): return [c.s, c.d, c.v, c.vd, c.boost_t, c.boost_f, c.lento_t, c.escudo_t, c.freando])}
	trilha.append(q)
	if trilha.size() > 21: trilha.pop_front()
	if not _lance.is_empty():
		_lance.q.append(q)
		if tempo >= _lance.t + 1.5: lance = _lance; _lance = {}

## Guarda a manobra se ela vale mais que a melhor até agora: posição alta, volta final e rival marcado contam mais.
func _gravar_lance(o: Carro) -> void:
	var volta := clampi(int(maxf(eu.s, 0.0) / pista.L) + 1, 1, voltas)
	var nota := 9 - eu.colocacao + (4 if volta == voltas else 0) + (5 if o.nome == nemesis or o.nome == chefe else 0) + (3 if eu.colocacao == 1 else 0)
	if trilha.size() < 12 or nota < int(lance.get("nota", 0)) or (not _lance.is_empty() and nota <= int(_lance.nota)): return
	_lance = {"nome": o.nome, "id": o.id, "pos": eu.colocacao, "volta": volta, "t": tempo, "nota": nota, "q": trilha.duplicate()}

func pode_rebobinar() -> bool:
	return rebobinas > 0 and fotos.size() > 25 and eu.fim < 0.0 and oferta.is_empty() and largou

## Entrega as fotos à visão (que as toca de trás para frente) e volta o estado à mais antiga.
func rebobinar() -> Array[Dictionary]:
	var filme := fotos.duplicate()
	rebobinas -= 1; voltou = true
	restaurar(filme[0])
	fotos.clear()
	manchas.clear()
	radio = {}
	aposta = {}
	_radio_cd = 6.0
	var lider := int(ordem[0].s / pista.ds)
	for i in range(maxi(0, lider + 1), cruzou.size()): cruzou[i] = -1.0
	# vantagem de quem volta sabendo o que vem
	eu.bateria = minf(1.0, eu.bateria + 0.3)
	_impulso(eu, 1.5 if hab != "tempo" else 2.5, 0.10 if hab != "tempo" else hv / 100.0)
	eu.lento_t = 0.0
	eu.roda_t = 0.0
	return filme

func restaurar(f: Dictionary) -> void:
	tempo = f.tempo; sc_volta = f.sc[0]; sc_fase = f.sc[1]; sc_s = f.sc[2]; sc_v = f.sc[3]; sc_t = f.sc[4]; _relargou = f.sc[5]
	rastro = f.ras[0]; rastro.resize(f.ras[1]); rastro_melhor = f.ras[2]; fantasma = f.ras[3]; fantasma_t = f.ras[4]
	chuva = f.chuva
	ultrapassagens = f.ultra; golpes_dei = f.golpes.duplicate(); quebrou_tregua = f.quebrou.duplicate()
	moedas_extra = f.extra; paradas = f.paradas
	decisoes = decisoes.filter(func(q): return q.t <= tempo)
	for q in decisoes: if tempo - q.t < 12.0: q.g = null
	_volta_ini = f.volta_ini; _pi = -1; delta = INF
	melhor_volta = f.voltas[0]; parc_melhor = f.voltas[1]; volta_alvo = f.voltas[2]; parc_alvo = f.voltas[3]
	trilha.clear(); _lance = {}
	if not lance.is_empty() and lance.t > tempo: lance = {}   # manobra desfeita pelo Rebobinar
	for i in carros.size(): carros[i].revelar(f.c[i])
	ordem.sort_custom(func(a, b): return a.colocacao < b.colocacao)

# ---------- rádio ----------
func _radio(dt: float) -> void:
	if not radio.is_empty():
		return
	_radio_cd -= dt
	if _radio_cd > 0.0 or eu.box_fase > 0 or not oferta.is_empty() or auto: return
	var r := _achar_radio()
	if r.is_empty():
		_radio_cd = 1.0
		return
	_radio_cd = rng.randf_range(13.0, 19.0)
	_radio_feitos[r.id] = tempo
	radio = r
	ev("radio")

func _decidiu(txt: String) -> void:
	decisoes.append({"txt": txt, "t": tempo, "pos": eu.colocacao, "g": null})
## A escolha que mais rendeu posições. {} se nenhuma ajudou.
func melhor_decisao() -> Dictionary:
	var m := {}
	for q in decisoes:
		var g: int = q.g if q.g != null else q.pos - eu.colocacao
		if g > 0 and (m.is_empty() or g > m.g): m = {"txt": q.txt, "g": g}
	return m

func _pode(id: String, intervalo: float) -> bool:
	return not _radio_feitos.has(id) or tempo - _radio_feitos[id] > intervalo

func _achar_radio() -> Dictionary:
	if chuva_ini > tempo and chuva_ini - tempo < 12.0 and eu.composto != "chuva" and pode_box() and _pode("chuva", 99):
		return {"id": "chuva", "txt": "Radar mostra chuva em %d segundos. Entramos no box?" % int(chuva_ini - tempo + 3), "a": "Box: pneu de chuva", "b": "Arriscar no seco"}
	if chuva_ini >= 0.0 and chuva > 0.4 and chuva_fim - tempo < 10.0 and chuva_fim > tempo and eu.composto == "chuva" and pode_box() and _pode("seca", 99):
		return {"id": "seca", "txt": "A chuva está parando. Troco para o macio?", "a": "Box: macio", "b": "Ficar na pista"}
	if eu.pneu < 0.32 and pode_box() and eu.box_pedido == "" and _pode("pneu", 40):
		return {"id": "pneu", "txt": "Os pneus estão com %d%%. O que fazemos?" % int(eu.pneu * 100), "a": "Box nesta volta", "b": "Aguentar e poupar"}
	var i := eu.colocacao - 1
	if i > 0 and tempo > 12.0 and _pode("presente", 9999): # quem respeita você devolve o favor, uma vez por corrida
		var p := ordem[i - 1]
		if int(humor.get(p.nome, 0)) >= 2 and p.s - eu.s < 60.0 and p.box_fase == 0:
			return {"id": "presente", "txt": "Te devo uma! Quer passar ou prefere uma carta minha?", "a": "Quero passar", "b": "Quero a carta", "alvo": p, "foto": Dados.rival(p.nome).foto, "quem": p.nome.to_upper()}
	var ops := []
	if i > 0 and ordem[i - 1].s - eu.s < 28.0 and _pode("mergulho", 25):
		ops.append({"id": "mergulho", "txt": "%s abriu a porta na próxima curva!" % ordem[i - 1].nome, "a": "Mergulhar (65%)", "b": "Colar no vácuo", "alvo": ordem[i - 1]})
	if i < 7 and eu.s - ordem[i + 1].s < 22.0 and _pode("defesa", 25):
		ops.append({"id": "defesa", "txt": "%s vem colado atrás de você." % ordem[i + 1].nome, "a": "Fechar a porta", "b": "Ceder e carregar bateria", "alvo": ordem[i + 1]})
	if aposta.is_empty() and i > 1 and eu.s < (voltas - 0.7) * pista.L and _pode("aposta", 45):
		var m := 2 if i > 3 else 1
		ops.append({"id": "aposta", "txt": "Patrocinador aposta: passe %d %s em 25 s!" % [m, "carros" if m > 1 else "carro"], "a": "Valendo +%d" % (m * 60), "b": "Recusar", "m": m})
	for j in [i - 1, i + 1]:
		if j < 0 or j > 7 or tempo < 15.0 or not _pode("tregua", 60): continue
		var o := ordem[j]; var h: int = humor.get(o.nome, 0)
		if absf(o.s - eu.s) < 45.0 and h > -2 and Dados.FALAS.has(o.nome) and not em_paz(o):
			ops.append({"id": "tregua", "txt": "%s propõe trégua: 30 s sem golpes entre vocês." % o.nome, "a": "Aceitar", "b": "Recusar e acelerar", "alvo": o, "foto": Dados.rival(o.nome).foto, "quem": o.nome.to_upper()})
			break
	if eu.bateria > 0.7 and _pode("motor", 50):
		ops.append({"id": "motor", "txt": "Dá para liberar o mapa agressivo do motor.", "a": "Liberar (gasta pneu)", "b": "Manter e resfriar"})
	return ops[rng.randi_range(0, ops.size() - 1)] if ops.size() > 0 else {}

func responder(sim: bool, por_tempo := false) -> void:
	if radio.is_empty(): return
	var r := radio
	radio = {}
	if not por_tempo: radios_resp += 1; _decidiu(r.a if sim else r.b)
	var msg := ""
	match r.id:
		"safety":
			if sim: pedir_box("chuva" if chuva > 0.4 else "macio"); msg = "Box, box! O pelotão espera"
			else: msg = "Ficamos. Prepara a relargada!"
		"chuva":
			if sim: pedir_box("chuva"); msg = "Copiado, box no fim da volta"
			else: msg = "Vamos no seco. Segura firme!"
		"seca":
			if sim: pedir_box("macio"); msg = "Copiado, macios prontos"
			else: msg = "Ficamos na pista"
		"pneu":
			if sim: pedir_box("chuva" if chuva > 0.4 else "macio"); msg = "Box, box, box!"
			else: eu.modo = POUPAR; msg = "Modo Poupar ligado"
		"mergulho":
			if sim:
				if rng.randf() < 0.65:
					_impulso(eu, 2.2, 0.30); msg = "Que mergulho!"
				else:
					eu.lento_t = 1.0; eu.lento_f = 0.3; eu.pneu = maxf(0.0, eu.pneu - 0.12); msg = "Travou a roda! Pneu sofreu"
			else: _impulso(eu, 3.0, 0.07); eu.bateria = minf(1.0, eu.bateria + 0.08); msg = "Boa, paciência"
		"defesa":
			if sim: eu.bloqueio_t = 6.0; msg = "Porta fechada!"
			else: eu.bateria = minf(1.0, eu.bateria + 0.40); eu.lento_t = 0.7; eu.lento_f = 0.12; msg = "Bateria +40%. Agora é o troco!"
		"aposta":
			if sim: aposta = {"meta": r.m, "base": ultrapassagens, "t": 25.0, "premio": r.m * 60}; msg = "Aposta valendo!"
			else: msg = "Sem distrações, então"
		"tregua":
			if sim: paz[r.alvo.nome] = tempo + 30.0; tregua_ok[r.alvo.nome] = true; msg = "Trégua feita. Não acerte %s!" % r.alvo.nome
			else: _impulso(eu, 2.5, 0.06); msg = "Aqui é corrida!"
		"presente":
			if sim: r.alvo.lento_t = 1.6; r.alvo.lento_f = 0.22; _impulso(eu, 2.4, 0.12); msg = "Valeu, %s!" % r.alvo.nome
			else:
				var id := _carta_livre(eu); dar_carta(eu, {"id": id, "rar": 1}); msg = "Ganhou a carta %s!" % Dados.CARTAS[id].nome
		"motor":
			if sim: _impulso(eu, 5.0, 0.09); eu.pneu = maxf(0.0, eu.pneu - 0.08); msg = "Mapa agressivo ligado!"
			else: eu.bateria = 1.0; msg = "Bateria cheia"
	ev("radio_fim", {"msg": msg, "sim": sim})

# ---------- fim ----------
func _finalizar() -> void:
	_ordenar()
	ev("fim")

## Congela a classificação: quem não chegou recebe um tempo estimado.
func encerrar() -> void:
	acabou = true
	for c in carros:
		if c.fim < 0.0:
			c.fim = tempo + (voltas * pista.L - c.s) / 58.0
	_ordenar()
