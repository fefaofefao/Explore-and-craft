extends Node
## Mede o tempo de prova sozinho (sem cartas) para cada acerto e pista, e o ganho de cada conjunto.
func t(p: Pista, meu: Dictionary, ac: String, dia: String) -> float:
	var f := Dados.forca_rivais(7); var a := {}; for s in Dados.SLOTS: a[s] = f
	meu.attr = a; var c := Corrida.new(p, meu, 7, 5); c.acerto = ac; c.dia = dia; c.usa_radio = false; c.chuva = 0; c.chuva_ini = -1
	c.eu.composto = "duro"; c.eu.s = 0.0; for o in c.carros: if o != c.eu: o.s = -9000.0; o.fim = 1.0
	c.largar(.5); var g := 0
	while c.eu.fim < 0 and g < 20000:
		g += 1; c.passo(1 / 60.0); c.oferta.clear(); c.eventos.clear()
	return c.eu.fim
func _ready() -> void:
	Jogo.sem_salvar = true
	var q_ := OS.get_cmdline_user_args()
	if q_.size() > 1:
		var s = preload("res://tests/sim.gd").new(); var ps := []; var soma := 0.0; var v := 0; var N := 30; var ini := int(q_[2]) if q_.size() > 2 else 0
		for def in Dados.PISTAS: ps.append(Pista.new(def))
		for k in N:
			var c = s.correr(ps[k % ps.size()], Dados.forca_rivais(7), 7, 2, 500 + ini + k, {"marcas": {q_[0]: int(q_[1])}}); soma += c.eu.colocacao; if c.eu.colocacao == 1: v += 1
		print("%s %s: posição média %.2f, vitórias %d em %d" % [q_[0], q_[1], soma / N, v, N]); get_tree().quit(); return
	for def in Dados.PISTAS:
		var p := Pista.new(def); var l := "%-8s" % def.id; var b := t(p, {}, "meio", "normal"); l += " base %.1f " % b
		for q in [["baixa", "normal"], ["alta", "normal"], ["baixa", "vento"], ["alta", "suja"]]: l += " %s/%s %+.2f" % [q[0], q[1], t(p, {}, q[0], q[1]) - b]
		for q in [["faisca", 2], ["pluma", 2], ["pluma", 4]]: l += "  %s%d %+.2f" % [q[0], q[1], t(p, {"marcas": {q[0]: q[1]}}, "meio", "normal") - b]
		print(l, "  retas %.3f" % p.retas)
	get_tree().quit()
