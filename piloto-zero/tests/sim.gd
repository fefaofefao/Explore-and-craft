extends Node
## Roda corridas sem tela e mede duração, desgaste e equilíbrio.
## uso: godot --headless --path . res://tests/sim.tscn -- pista|equilibrio
func _ready() -> void:
	Jogo.sem_salvar = true
	Jogo.d = Jogo.novo()
	var modo: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "pista"
	if modo == "pista": _pistas()
	else: _equilibrio(int(OS.get_cmdline_user_args()[1]), int(OS.get_cmdline_user_args()[2]))
	get_tree().quit()

func _pistas() -> void:
	for def in Dados.PISTAS:
		var t0 := Time.get_ticks_msec()
		var p := Pista.new(def)
		var ms := Time.get_ticks_msec() - t0
		var mk := 0.0; var vm := 999.0; var sep := 999.0
		for i in p.n:
			mk = maxf(mk, absf(p.curva[i])); vm = minf(vm, p.vcurva[i])
			for j in range(i + 14, p.n):
				if p.n - j + i < 14: continue
				sep = minf(sep, p.pos[i].distance_to(p.pos[j]))
		var c := correr(p, 8.0, 3, 0, 5)
		print("%-18s L=%4d curv_max=%.3f(r=%.0f) vmin=%.0f separ=%.0f  ms=%d corrida=%.1fs melhor=%.1f" % [def.nome, p.L, mk, 1.0 / mk, vm, sep, ms, c.eu.fim, c.melhor_volta])

func correr(p: Pista, forca: float, liga: int, estilo: int, semente: int, extra := {}) -> Corrida:
	var a := {}
	for s in Dados.SLOTS: a[s] = forca
	var c := Corrida.new(p, {"safety": .3, "attr": a}.merged(extra), liga, semente)
	c.eu.composto = "chuva" if c.chuva > 0.5 and estilo > 0 else "duro"
	c.auto = estilo == 0
	c.usa_radio = estilo == 2
	c.largar(0.4 if estilo < 2 else 0.9)
	var guarda := 0
	while c.eu.fim < 0.0 and guarda < 20000:
		guarda += 1
		c.passo(1.0 / 60.0)
		if not c.oferta.is_empty():
			c.escolher([c.oferta_auto(), randi() % 3, c.melhor_oferta()][estilo])
		if estilo == 2:
			if guarda % 30 == 0:
				if c.eu.bateria > 0.5: c.eu.modo = 2
				for id in c.eu.recarga: c.tocar_ativa(id)
			if not c.radio.is_empty(): c.responder(c.radio.id in ["chuva", "aposta", "motor", "mergulho", "pneu"])
			if c.eu.box_fase == 2 and c.eu.box_t > 1.0 and c.eu.box_t < 1.02: c.box_toque(0.9)
			if c.pode_rebobinar() and c.eu.lento_t > 0.6 and c.eu.colocacao > 2: c.rebobinar()
		c.eventos.clear()
	c.encerrar()
	return c

func _equilibrio(liga: int, estilo: int) -> void:
	var ps: Array[Pista] = []
	for def in Dados.PISTAS: ps.append(Pista.new(def))
	if true:
		var f := Dados.forca_rivais(liga)
		if true:
			for mult in [0.6, 1.0, 1.4]:
				var soma := 0.0; var v := 0; var ultra := 0.0; var box := 0; var pn := 0.0; var fus := 0.0
				var N := 24
				for k in N:
					var c := correr(ps[k % ps.size()], f * mult, liga, estilo, 100 + k)
					soma += c.eu.colocacao; ultra += c.ultrapassagens; pn += c.eu.pneu; fus += c.fusoes_feitas
					if c.eu.colocacao == 1: v += 1
				print("liga %2d estilo %s carro x%.1f: pos média %.1f vitórias %2d%% ultrap %.1f pneu final %.2f fusões %.1f" % [liga, ["auto", "aleat", "bom"][estilo], mult, soma / N, v * 100 / N, ultra / N, pn / N, fus / N])
