extends Node
## Corre as 4 copas até o fim com as regras reais e confere pontos, troféus, tarefas e carreira.
const Sim := preload("res://tests/sim.gd")
func _ready() -> void:
	Jogo.sem_salvar = true; Jogo.dia_teste = "2026-12-26"
	for id in ["relampago", "chuva", "caos", "noite"]:
		Jogo.d = Jogo.novo(); Jogo.d.liga = 8; Jogo.d.pontos = 30; for s in Dados.SLOTS: Jogo.d.equip[s] = Jogo.nova_peca(4, s)
		Jogo.virar_dia(); Jogo._copa_vira(); Jogo.d.copa.p = 11
		var c: Corrida = Sim.new().correr(Pista.new(Dados.pista("neon" if id == "noite" else "baia")), Dados.forca_rivais(8), 8, 2, 5, {"copa": id, "chefe": "", "sede": ["arranque", "mao"], "rel": {"Kira Sato": {"v": 0, "d": 3, "h": -3}, "Bigode": {"v": 0, "d": 1, "h": 3}}})
		var r := Jogo.concluir_corrida(c)
		print("%s: voltas %d fim %.0fs pos %d chuva %.2f cartas %d | copa %s -> %s | carreira %d/%d | rivais %s" % [id, c.voltas, c.eu.fim, c.eu.colocacao, c.chuva, c.eu.cartas.size(), r.copa, Jogo.d.copa, Jogo.d.liga, Jogo.d.pontos, Jogo.d.rel])
		assert(c.eu.fim > 0 and c.voltas == (2 if id == "relampago" else 3) and not r.copa.is_empty() and Jogo.d.copa.p > 11 and Jogo.d.copa.t >= 1 and Jogo.d.liga * 100 + Jogo.d.pontos >= 830)
	Jogo.d = Jogo.novo(); Jogo.d.liga = 8; var cont := {}
	for k in 14: # humor ao longo de corridas normais com um jogador agressivo
		var c: Corrida = Sim.new().correr(Pista.new(Dados.PISTAS[k % 12]), Dados.forca_rivais(8), 8, 2, 50 + k, {"rel": Jogo.d.rel}); Jogo._lembrar(c)
	for r in Jogo.d.rel.values(): cont[int(r.h)] = cont.get(int(r.h), 0) + 1
	print("humor depois de 14 corridas ", cont); get_tree().quit()
