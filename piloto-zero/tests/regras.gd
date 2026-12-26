extends Node
## Regras novas: selos, domínio, títulos, presente do parceiro, melhor decisão, rebobinar, salvar e carregar.
var ruins := 0
func ok(t: String, c: bool) -> void:
	if not c: ruins += 1
	print("ok   " if c else "RUIM ", t)
func nova(pista: String) -> Corrida: return Corrida.new(Pista.new(Dados.pista(pista)), Jogo.dados_piloto(), Jogo.d.liga, 11)
func termina(c: Corrida, pos: int) -> Dictionary:
	c.largou = true; var k := 1; c.eu.colocacao = pos
	for o in c.carros:
		if o.jogador: continue
		if k == pos: k += 1
		o.colocacao = k; k += 1
	c.ordem.sort_custom(func(a, b): return a.colocacao < b.colocacao); return Jogo.concluir_corrida(c)
func _ready() -> void:
	Jogo.sem_salvar = true; Jogo.d = Jogo.novo(); for i in 3: Jogo._nova_missao()
	var c := nova("canion"); var g: int = Jogo.d.gemas; var r := termina(c, 1); ok("cânion: vitória sem box dá os 3 selos", r.selos == [0, 1, 2] and Jogo.d.pistas.canion == 7); ok("gemas dos selos e da vitória", Jogo.d.gemas == g + 18 + r.gemas)
	ok("repetir não paga de novo", termina(nova("canion"), 1).selos.is_empty()); ok("domínio dá 1 troca a mais", nova("canion").trocas == nova("baia").trocas + 1)
	c = nova("canion"); Jogo.d.pistas = {}; c.paradas = 1; ok("com box, sem o desafio", termina(c, 2).selos == [0])
	c = nova("serra"); c.acerto = "alta"; ok("serra com asa alta", termina(c, 1).selos == [0, 1, 2]); c = nova("baia"); c.ultrapassagens = 8; ok("baía: 8 ultrapassagens em 6º", termina(c, 6).selos == [2])
	c = nova("neon"); c.fusoes_feitas = 2; ok("neon", termina(c, 8).selos == [2]); c = nova("neve"); c.largada_boa = true; ok("neve", termina(c, 3).selos == [0, 2]); c = nova("selva"); c.choveu = true; ok("selva", termina(c, 3).selos == [0, 2])
	ok("total de selos", Jogo.selos_total() == 1 + 3 + 1 + 1 + 2 + 2)
	ok("nome de rival recusado", Jogo.batizar("bigode") != "" and Jogo.d.nome == "Piloto Zero"); ok("nome curto recusado", Jogo.batizar(" a ") != ""); ok("nome aceito", Jogo.batizar("  Ana Turbo ") == "" and Jogo.d.nome == "Ana Turbo")
	Jogo.d.conq = {"box": 1}; ok("título só de medalha ganha", Jogo.titulos() == ["box"])
	# presente do parceiro, dos dois jeitos
	for sim in [true, false]:
		c = nova("baia"); c.largar(.5); c.usa_radio = true; for i in 60 * 14: c.passo(1 / 60.0); if not c.oferta.is_empty(): c.escolher(0)
		c.radio = {}; c.chuva_ini = -1; c._ordenar(); var a: Corrida.Carro = c.carros[0] if not c.carros[0].jogador else c.carros[1]; a.s = c.eu.s + 15; for o in c.carros: if o != a and o != c.eu: o.s = c.eu.s - 200
		c._ordenar(); c.humor[a.nome] = 3; c._radio_feitos = {}; c._radio_cd = 0.0; c.auto = false; c._radio(.1); ok("parceiro oferece ajuda", c.radio.get("id", "") == "presente")
		var n := c.eu.cartas.size(); c.responder(sim); ok("ajuda entregue", a.lento_t > 1.0 and c.eu.boost_t > 1.0 if sim else c.eu.cartas.size() == n + 1); ok("uma vez por corrida", c._achar_radio().get("id", "") != "presente")
	# decisão e rebobinar
	c = nova("baia"); c.tempo = 50; c.eu.colocacao = 6; c._decidiu("Carta X"); c.eu.colocacao = 3; ok("melhor decisão conta posições", c.melhor_decisao() == {"txt": "Carta X", "g": 3}); c._fotografar(); c.paradas = 2; c.tempo = 58; c._decidiu("Depois"); c.restaurar(c.fotos[0]); ok("rebobinar apaga o que veio depois", c.decisoes.size() == 1 and c.paradas == 0)
	# ida e volta pelo arquivo (números viram decimais no JSON)
	Jogo.d.titulo = "box"; Jogo.d.pistas = {"baia": 7}; var j = JSON.parse_string(JSON.stringify(Jogo.d)); Jogo.d = Jogo.novo(); for k in j: Jogo.d[k] = Jogo._tipo(Jogo.d.get(k), j[k])
	for k in Jogo.d.pistas: Jogo.d.pistas[k] = int(Jogo.d.pistas[k])
	ok("selos sobrevivem ao salvar", Jogo.dados_piloto().dominadas == ["baia"] and Jogo.titulo_nome() == "Relojoeiro")
	print("TUDO CERTO" if ruins == 0 else "%d RUINS" % ruins); get_tree().quit()
