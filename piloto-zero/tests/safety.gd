extends Node
## Safety car, fantasma e cartas novas na simulação, sem tela.
var ruins := 0
func ok(t: String, v: bool) -> void:
	if not v: ruins += 1; print("RUIM ", t)
func _ready() -> void:
	Jogo.sem_salvar = true; Jogo.d = Jogo.novo(); var ps := []; for q in Dados.PISTAS: ps.append(Pista.new(q))
	var viu := 0; var espera := 0.0; var sp0 := 0.0; var sp1 := 0.0; var fant := 0; var relarg := 0
	for k in 18:
		var a := {}; for s in Dados.SLOTS: a[s] = Dados.forca_rivais(8)
		var c := Corrida.new(ps[k % ps.size()], {"attr": a, "safety": 1.0}, 8, 40 + k); c.auto = k % 2 == 0; c.usa_radio = k % 2 == 1; c.largar(.5); var g := 0; var t0 := 0.0; var ord0 := []; var troca := 0
		while c.eu.fim < 0.0 and g < 20000:
			g += 1; c.passo(1.0 / 60.0)
			if not c.oferta.is_empty(): c.escolher(c.melhor_oferta())
			if not c.radio.is_empty(): c.responder(c.radio.id != "safety" or k % 4 == 1)
			if k == 7 and c.sc_fase == 1 and c.rebobinas > 0 and c.tempo - t0 > 2.0 and c.pode_rebobinar(): c.rebobinar(); ok("rebobinar tira o safety", c.sc_fase == 0)
			for e in c.eventos:
				if e.t == "safety": viu += 1; t0 = c.tempo; var pi := c.carros.filter(func(o): return o.box_fase == 0); sp0 += (pi.map(func(o): return o.s).max() - pi.map(func(o): return o.s).min())
				if e.t == "relarga": relarg += 1; espera = maxf(espera, c.tempo - t0); var pi := c.carros.filter(func(o): return o.box_fase == 0); sp1 += (pi.map(func(o): return o.s).max() - pi.map(func(o): return o.s).min()); if not c.auto: c.relargar(.9)
			c.eventos.clear()
			if c.fantasma_em().x < INF: fant += 1; ok("fantasma perto", absf(c.fantasma_em().x - c.eu.s) < c.pista.L)
			if c.safety():
				var os := c.ordem.filter(func(o): return o.box_fase == 0 and o.box_pedido == "" and o.roda_t <= 0.0); var li: Corrida.Carro = os[0]
				if c.sc_fase == 1 and li.s > c.sc_s: troca += 1
		ok("corrida %d termina" % k, c.eu.fim > 0.0 and c.eu.fim < 170.0); ok("líder não passa o safety", troca == 0)
		if c.sc_volta > 0: ok("rastro cobre a volta", c.rastro_melhor.size() / 2 * Corrida.RASTRO >= c.melhor_volta - .5)
	print("safety %d relargadas %d espera máx %.1f s pelotão %.0f m -> %.0f m, quadros com fantasma %d" % [viu, relarg, espera, sp0 / viu, sp1 / relarg, fant])
	# cartas novas
	var c := Corrida.new(ps[0], {}, 0, 9); c.largar(.5); for i in 400: c.passo(1 / 60.0); c.oferta.clear(); c.eventos.clear()
	c.eu.pneu = .4; c.dar_carta(c.eu, {"id": "remendo", "rar": 2}); c.usar(c.eu, "remendo", false); ok("remendo", absf(c.eu.pneu - .64) < .001)
	var o: Corrida.Carro = c.ordem[0] if c.ordem[0] != c.eu else c.ordem[1]; for q in c.carros: if q != o and q != c.eu: q.s = c.eu.s - 50.0
	o.s = c.eu.s + 30.0; o.bateria = .8; o.escudo_t = 0.0; c.eu.bateria = .1; c.dar_carta(c.eu, {"id": "ladrao", "rar": 0}); c.usar(c.eu, "ladrao", false); ok("chupa-cabra", absf(o.bateria - .55) < .001 and absf(c.eu.bateria - .35) < .001)
	c.dar_carta(c.eu, {"id": "mergulho", "rar": 0}); ok("fusão vampiro", c.eu.tem("vampiro"))
	print("%d RUINS" % ruins if ruins else "SAFETY CERTO"); get_tree().quit()
