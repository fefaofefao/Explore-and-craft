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
	Jogo.d.conq = {"box": 1}; ok("título só de medalha ganha", Jogo.titulos().filter(func(k): return ":" in k) == ["box:1"])
	# presente do parceiro, dos dois jeitos
	for sim in [true, false]:
		c = nova("baia"); c.largar(.5); c.usa_radio = true; for i in 60 * 14: c.passo(1 / 60.0); if not c.oferta.is_empty(): c.escolher(0)
		c.radio = {}; c.chuva_ini = -1; c._ordenar(); var a: Corrida.Carro = c.carros[0] if not c.carros[0].jogador else c.carros[1]; a.s = c.eu.s + 15; for o in c.carros: if o != a and o != c.eu: o.s = c.eu.s - 200
		c._ordenar(); c.humor[a.nome] = 3; c._radio_feitos = {}; c._radio_cd = 0.0; c.auto = false; c._radio(.1); ok("parceiro oferece ajuda", c.radio.get("id", "") == "presente")
		var n := c.eu.cartas.size(); c.responder(sim); ok("ajuda entregue", a.lento_t > 1.0 and c.eu.boost_t > 1.0 if sim else c.eu.cartas.size() == n + 1); ok("uma vez por corrida", c._achar_radio().get("id", "") != "presente")
	# decisão e rebobinar
	c = nova("baia"); c.tempo = 50; c.eu.colocacao = 6; c._decidiu("Carta X"); c.eu.colocacao = 3; ok("melhor decisão conta posições", c.melhor_decisao() == {"txt": "Carta X", "g": 3}); c._fotografar(); c.paradas = 2; c.tempo = 58; c._decidiu("Depois"); c.restaurar(c.fotos[0]); ok("rebobinar apaga o que veio depois", c.decisoes.size() == 1 and c.paradas == 0)
	# duelos: metas por nível, prêmio único, sem mexer na carreira nem na Final
	Jogo.d.liga = 4; Jogo.d.final = true; Jogo.d.pontos = 40; Jogo.d.rel = {}; ok("duelo pede 3 corridas juntos", Jogo.trava_duelo("Bigode") != ""); Jogo.d.rel = {"Bigode": {"v": 1, "d": 2, "h": 0}, "Kira Sato": {"v": 3, "d": 0, "h": 0}}
	ok("duelo abre", Jogo.trava_duelo("Bigode") == ""); ok("rival convida para pista ainda fechada", Jogo.trava_duelo("Kira Sato") == "" or not Jogo.trava_duelo("Kira Sato").begins_with("Abre em"))
	var due := func(nome: String, nv: int, pos: int, frente: bool) -> Dictionary:
		var dp := Jogo.dados_piloto(); dp["chefe"] = nome; dp["duelo"] = nv; var cc := Corrida.new(Pista.new(Dados.pista(Dados.FICHA[nome][0])), dp, Jogo.d.liga, 5); cc.largou = true
		var ri: Corrida.Carro = cc.carros.filter(func(o): return o.nome == nome)[0]; var ls := cc.carros.filter(func(o): return o != ri and o != cc.eu)
		if frente: ls.push_back(ri)
		else: ls.push_front(ri)
		ls.insert(pos - 1, cc.eu); for i in 8: ls[i].colocacao = i + 1
		cc.ordem.assign(ls); return Jogo.concluir_corrida(cc)
	var g2: int = Jogo.d.gemas; r = due.call("Bigode", 1, 5, true); ok("amistoso em 5º na frente vale", r.duelo.ok and r.duelo.g == 10 and Jogo.d.gemas - g2 >= 10 and Jogo.d.duelos.Bigode == 1)
	ok("a Final continua esperando", Jogo.d.final and Jogo.d.liga == 4 and Jogo.d.pontos == 40 and not r.era_final and r.pts == 0); ok("rixa trava até Ouro", Jogo.trava_duelo("Bigode") == "Abre em Ouro V")
	Jogo.d.liga = 12; Jogo.d.final = false; ok("rixa em 4º não vale", not due.call("Bigode", 2, 4, true).duelo.ok); ok("atrás do rival não vale", not due.call("Bigode", 2, 3, false).duelo.ok); r = due.call("Bigode", 2, 3, true); ok("rixa dá a pintura", r.duelo.pint and "r_Bigode" in Jogo.d.pinturas and Dados.pintura("r_Bigode").nome == "Bigode")
	ok("repetir não paga", due.call("Bigode", 2, 1, true).duelo.g == 0); Jogo.d.liga = 25; ok("lenda exige vitória", not due.call("Bigode", 3, 2, true).duelo.ok); for q in Dados.RIVAIS: Jogo.d.duelos[q.nome] = 3
	Jogo.d.duelos.Bigode = 2; r = due.call("Bigode", 3, 1, true); ok("12 lendas: pintura e título", r.duelo.lenda and "duelo3" in Jogo.titulos() and Jogo.titulo_nome("duelo3") == "Dono do Salão")
	# vitrine
	Jogo.d.gemas = 100; var vi := Jogo.ver_vitrine(); var ni: int = Jogo.d.inv.size(); ok("vitrine: 3 peças de tipos diferentes", vi.p.size() == 3 and vi.p[0].slot != vi.p[1].slot and vi.p[1].slot != vi.p[2].slot); ok("compra", Jogo.comprar_vitrine(0) == "" and Jogo.d.gemas == 72 and Jogo.d.inv.size() == ni + 1); ok("não compra duas vezes", Jogo.comprar_vitrine(0) != "" and Jogo.d.gemas == 72); ok("sem gemas não compra a terceira depois da segunda", Jogo.comprar_vitrine(1) == "" and Jogo.comprar_vitrine(2) == "Gemas insuficientes")
	# lance do replay: guarda o melhor, some se for rebobinado, não muda a corrida
	c = nova("baia"); c.largou = true; c.tempo = 10.0; var alvo_o: Corrida.Carro = c.carros[0] if not c.carros[0].jogador else c.carros[1]
	for i in 15: c.tempo += .1; c._fotografar()
	c.eu.colocacao = 4; c._gravar_lance(alvo_o); for i in 20: c.tempo += .1; c._fotografar()
	ok("lance guardado", c.lance.get("pos", 0) == 4 and c.lance.nome == alvo_o.nome and c.lance.q[0].t < c.lance.t - 1.0 and c.lance.q[-1].t >= c.lance.t + 1.4)
	c.eu.colocacao = 7; c._gravar_lance(alvo_o); ok("lance pior não troca", c._lance.is_empty()); c.eu.colocacao = 2; c._gravar_lance(alvo_o); for i in 20: c.tempo += .1; c._fotografar()
	ok("lance melhor troca", c.lance.pos == 2); var fo: Dictionary = c.fotos[0]; fo = fo.duplicate(); fo.tempo = c.lance.t - 1.0; c.restaurar(fo); ok("lance rebobinado some", c.lance.is_empty() and c.trilha.is_empty())
	# volta recorde: parciais, diferença ao vivo e volta desfeita pelo Rebobinar
	c = nova("baia"); c.usa_radio = false; c.auto = true; c.largar(.5); var vf := {}
	while c.eu.s < c.pista.L * 1.6 and c.tempo < 200.0:
		c.passo(1 / 60.0); if not c.oferta.is_empty(): c.escolher(0)
		if vf.is_empty() and c.eu.s > c.pista.L * .9: vf = c.fotos[-1]
	var sobe := true; for i in range(1, 40): if c.parc_melhor[i] <= c.parc_melhor[i - 1]: sobe = false
	ok("40 parciais em ordem", c.parc_melhor.size() == 40 and sobe and c.parc_melhor[39] < c.melhor_volta); ok("diferença ao vivo na volta 2", c.delta < 60.0 and absf(c.delta - (c.parc[c._pi] - c.parc_melhor[c._pi])) < .001)
	c.restaurar(vf); ok("volta rebobinada não vale", c.melhor_volta < 0.0 and c.volta_alvo < 0.0 and c.delta == INF)
	# jornal da semana
	Jogo.d.semana = {}; Jogo.d.jornal = {}; Jogo.dia_teste = "2026-12-21"; var na: String = Jogo.d.nome; Jogo.d.liga = 2; Jogo.d.pontos = 0
	termina(nova("baia"), 1); termina(nova("baia"), 2); Jogo.dia_teste = "2026-12-27"; termina(nova("neon"), 6); ok("semana vai de segunda a domingo", Jogo.d.semana.n == 3 and Jogo.d.semana.v == 1 and Jogo.d.semana.p == 2 and Jogo.d.semana.pis == {"baia": 2, "neon": 1} and Jogo.d.semana.moedas > 0 and Jogo.d.jornal.is_empty())
	Jogo.dia_teste = "2026-12-28"; Jogo.virar_semana(); ok("segunda sai o jornal", Jogo.d.jornal.n == 3 and Jogo.d.semana.n == 0 and Desafios.Jornal.manchete(Jogo.d.jornal, na).size() == 2)
	var js = JSON.parse_string(JSON.stringify(Jogo.d.jornal)); ok("jornal lido do arquivo", Desafios.Jornal.manchete(js, na) == Desafios.Jornal.manchete(Jogo.d.jornal, na) and Desafios.Jornal.rivais(js) == Desafios.Jornal.rivais(Jogo.d.jornal))
	var gj: int = Jogo.d.gemas; Jogo.ler_jornal(); Jogo.ler_jornal(); ok("edição vai para a coleção", Jogo.d.gazetas.size() == 1); ok("jornal paga uma vez", Jogo.d.gemas == gj + Jogo.JORNAL_GEMAS); termina(nova("baia"), 1); Jogo.dia_teste = "2027-01-04"; Jogo.virar_semana(); ok("menos de 3 corridas: sem jornal", Jogo.d.jornal.is_empty()); Jogo.dia_teste = ""
	# fundir tudo: cascata, teto da liga, depósito de fora, estilos e desfazer
	Jogo.d.liga = 0; Jogo.d.inv = []; Jogo.d.dep = []; Jogo.d.equip = {"motor": Jogo.nova_peca(2, "motor"), "pneus": Jogo.nova_peca(5, "pneus")}; Jogo.d.fusao_modo = "equil"
	for i in 8: Jogo.d.inv.append(Jogo.nova_peca(1, "asa_t"))
	for i in 3: Jogo.d.inv.append(Jogo.nova_peca(2, "motor"))
	Jogo.d.inv.append(Jogo.nova_peca(5, "pneus")); for i in 2: Jogo.d.dep.append(Jogo.nova_peca(1, "carro"))
	var re: Dictionary = Jogo.d.duplicate(true); var ft := Jogo.fundir_tudo("forca")
	ok("8 de grau 1 viram 1 de grau 4", Jogo.d.inv.filter(func(p): return p.slot == "asa_t").map(func(p): return p.g) == [4]); ok("4 motores viram 1 no carro", Jogo.d.equip.motor.g == 4 and Jogo.d.inv.filter(func(p): return p.slot == "motor").is_empty())
	ok("teto e depósito respeitados", Jogo.d.equip.pneus.g == 5 and Jogo.d.inv.filter(func(p): return p.slot == "pneus").size() == 1 and Jogo.d.dep.size() == 2); ok("conta certa", ft.usadas == 12 and ft.novas.size() == 2 and ft.depois > ft.antes and not Jogo.pode_fundir())
	var v1: int = Jogo.d.equip.motor.v; Jogo.desfazer(re); ok("desfazer volta tudo", Jogo.d == re and Jogo.pode_fundir()); Jogo.fundir_tudo("forca"); ok("refazer dá o mesmo", Jogo.d.equip.motor.v == v1); Jogo.desfazer(re)
	Jogo.d.equip.asa_d = Jogo.nova_peca(3, "asa_d"); Jogo.d.equip.asa_d.tal = "sorte"; Jogo.d.equip.asa_d.v = 40; var ou := Jogo.nova_peca(3, "asa_d"); ou.tal = ""; ou.v = 3; Jogo.d.inv.append(ou); Jogo.fundir_tudo("equil"); ok("equilibrado guarda o talento", Jogo.d.equip.asa_d.tal == "sorte" and Jogo.d.equip.asa_d.v > 40)
	# perfil: rosto livre, níveis de título e nomes sem repetição
	Jogo.d.conq = {"vitorias": 3, "box": 1}; Jogo.d.duelos = {}; Jogo.d.pistas = {}; Jogo.d.liga = 11; ok("3 medalhas, 3 títulos, mais raro primeiro", Jogo.titulos()[0] == "vitorias:3" and Jogo.titulos().size() == 6)
	var nms := []; for k in Dados.TITULOS: nms.append_array(Dados.TITULOS[k])
	for k in Dados.TITULOS_EXTRA: nms.append(Dados.TITULOS_EXTRA[k][0])
	var unicos := {}; for k in nms: unicos[k] = 1
	ok("%d títulos, nenhum repetido" % nms.size(), unicos.size() == nms.size() and nms.size() == Jogo.titulos_total())
	Jogo.d.piloto = "zero"; Jogo.d.rosto = "kira"; ok("rosto escolhido não troca o titular", Jogo.rosto() == "kira" and Jogo.d.piloto == "zero"); Jogo.d.rosto = "xx"; ok("rosto inválido volta ao titular", Jogo.rosto() == "zero"); Jogo.d.rosto = ""
	# sequência de dias
	Jogo.dia_teste = "2027-01-04"; Jogo.d.seq = {"n": 0, "k": 0, "max": 0, "pego": 0}; ok("1º dia conta", Jogo._dia_seguido() == 1 and Jogo._dia_seguido() == 0)
	Jogo.dia_teste = "2027-01-05"; Jogo._dia_seguido(); Jogo.dia_teste = "2027-01-06"; ok("3 dias seguidos", Jogo._dia_seguido() == 3 and Jogo.seq_pronta()); var gs: int = Jogo.d.gemas; ok("marco paga uma vez", Jogo.pegar_seq() == [3, 0, 15] and Jogo.d.gemas == gs + 15 and Jogo.pegar_seq().is_empty())
	Jogo.dia_teste = "2027-01-08"; ok("faltar um dia recua dois", Jogo.seq_viva() == 1 and Jogo._dia_seguido() == 2); Jogo.dia_teste = "2027-03-01"; ok("sumiu: recomeça do 1", Jogo._dia_seguido() == 1); Jogo.d.seq.max = 95; Jogo.d.seq.pego = 4; ok("depois de 30, a cada 30", Jogo.pegar_seq()[0] == 60 and Jogo.pegar_seq()[0] == 90 and not Jogo.seq_pronta())
	# desafio da semana
	Jogo.d.liga = 5; Jogo.d.final = false; Jogo.d.semanal = {"k": -1, "m": {}, "bau": false}; Jogo.virar_semanal(); ok("um desafio por pista aberta, sem repetir", Jogo.d.semanal.m.size() == Dados.pistas_abertas(5).size() and Jogo.d.semanal.m.values().map(func(x): return x.i).all(func(i): return Jogo.d.semanal.m.values().filter(func(x): return x.i == i).size() == 1))
	Jogo.d.semanal.m.baia = {"i": 1, "p": 0, "ok": false}; r = termina(nova("baia"), 1); ok("vitória conta", r.dsem.p == 1 and not r.dsem.ok); r = termina(nova("baia"), 2); ok("2º lugar não conta", r.dsem.is_empty()); r = termina(nova("baia"), 1); ok("completa e paga", r.dsem.ok and termina(nova("baia"), 1).dsem.is_empty())
	ok("baú fechado até fazer todos", not Jogo.abrir_bau_semana()); for k in Jogo.d.semanal.m: Jogo.d.semanal.m[k].ok = true
	var fi: int = Jogo.d.fichas; ok("baú da semana uma vez", Jogo.abrir_bau_semana() and Jogo.d.fichas == fi + 2 and not Jogo.abrir_bau_semana()); Jogo.dia_teste = "2027-03-08"; Jogo.virar_semanal(); ok("segunda renova", not Jogo.d.semanal.bau and not Jogo.semanal_pronta()); Jogo.dia_teste = ""
	# estrelas em lote
	Jogo.d.pilotos = {"zero": {"e": 1, "c": 6}, "lola": {"e": 1, "c": 2}, "beto": {"e": 5, "c": 0}}; Jogo.d.piloto = "zero"; Jogo.d.moedas = 850; var ec := Jogo.subir_estrelas(true); ok("conta sem gastar", ec.gasto == 800 and ec.total == 1000 and Jogo.d.moedas == 850 and Jogo.d.pilotos.zero.e == 1)
	ec = Jogo.subir_estrelas(); ok("titular primeiro, sem estourar as moedas", Jogo.d.moedas == 50 and Jogo.d.pilotos.zero == {"e": 3, "c": 1} and Jogo.d.pilotos.lola.e == 1); Jogo.d.moedas = 200; Jogo.subir_estrelas(); ok("o resto sobe depois", Jogo.d.pilotos.lola == {"e": 2, "c": 0} and Jogo.d.moedas == 0)
	# fantasma: só troca por volta melhor
	Jogo.d.fantasmas = {}; c = nova("baia"); c.melhor_volta = 30.0; for i in 240: c.rastro_melhor.append(float(i))
	termina(c, 4); ok("fantasma guardado", Jogo.d.fantasmas.baia.t == 30.0); c.melhor_volta = 31.0; termina(c, 4); ok("volta pior não troca", Jogo.d.fantasmas.baia.t == 30.0)
	for q in [["Adreno (TM) 610", 0], ["Adreno (TM) 619", 1], ["Adreno (TM) 740", 2], ["Mali-G52 MC2", 0], ["Mali-G57 MC2", 1], ["Mali-G710 MC10", 2], ["Mali-T830", 0], ["PowerVR Rogue GE8320", 0], ["Xclipse 940", 2]]: ok("gráfico inicial de " + q[0], load("res://src/main.gd").nivel_da_gpu(q[0]) == q[1])
	# ida e volta pelo arquivo (números viram decimais no JSON)
	Jogo.d.titulo = "box:1"; Jogo.d.pistas = {"baia": 7}; var j = JSON.parse_string(JSON.stringify(Jogo.d)); Jogo.d = Jogo.novo(); for k in j: Jogo.d[k] = Jogo._tipo(Jogo.d.get(k), j[k])
	for k in Jogo.d.pistas: Jogo.d.pistas[k] = int(Jogo.d.pistas[k])
	ok("selos sobrevivem ao salvar", Jogo.dados_piloto().dominadas == ["baia"] and Jogo.titulo_nome() == "Dois Segundos")
	# relógio do celular que voltou no tempo
	Jogo.d.cofre_t = Time.get_unix_time_from_system() + 86400.0 * 30; Jogo.cofre(); ok("cofre não fica preso no futuro", float(Jogo.d.cofre_t) <= Time.get_unix_time_from_system() + 1.0)
	Jogo.dia_teste = "2027-05-01"; Jogo._dia_seguido(); Jogo.dia_teste = "2027-03-20"; ok("sequência não fica presa no futuro", Jogo._dia_seguido() > 0)
	# cada liga libera um grau novo, e o último só sai da fusão
	ok("limites por liga", range(6).map(func(k): return Dados.fusao_teto(k * 5)) == [5, 6, 7, 8, 9, 10] and range(6).all(func(k): return Dados.premio_teto(k * 5) < Dados.fusao_teto(k * 5)))
	Jogo.d.liga = 4; Jogo.d.equip = {"motor": Jogo.nova_peca(4, "motor")}; Jogo.d.inv = [Jogo.nova_peca(4, "motor")]; Jogo.fundir_tudo("forca"); ok("Bronze funde até o grau 5", Jogo.d.equip.motor.g == 5 and Jogo.no_teto(Jogo.d.equip.motor))
	# reforço de peça
	Jogo.d.liga = 6; Jogo.d.moedas = 100000; Jogo.d.dep = [Jogo.nova_peca(3, "carro")]; Jogo.d.inv = []; Jogo.d.equip = {"motor": Jogo.nova_peca(5, "motor"), "pneus": Jogo.nova_peca(3, "pneus")}
	var mo: Dictionary = Jogo.d.equip.motor; mo.v = 23; Jogo.d.equip.pneus.v = 12
	ok("sem peça não reforça", not Jogo.reforcar(mo) and mo.v == 23 and Jogo.d.moedas == 100000)
	var bo := Jogo.nova_peca(3, "pneus"); bo.v = 14; Jogo.d.inv = [bo]; ok("não gasta peça melhor que a do carro", Jogo.ref_material(mo).is_empty())
	for i in 20: var fr := Jogo.nova_peca(1 if i < 8 else 2, "pneus"); fr.v = 5; Jogo.d.inv.append(fr)
	ok("reforça até +5 e para", Jogo.reforcar_tudo() == 5 and mo.r == 5 and mo.v == 28 and Jogo.trava_ref(mo) == "Reforço completo")
	ok("gasta 7 peças do grau certo e poupa o resto", Jogo.d.inv.size() == 14 and Jogo.d.inv.filter(func(q): return q.g == 1).size() == 8 and bo in Jogo.d.inv and Jogo.d.dep.size() == 1)
	ok("grau 3 não reforça", Jogo.trava_ref(Jogo.d.equip.pneus) == "Abre no grau 4")
	Jogo.d.inv.append(Jogo.nova_peca(5, "motor")); Jogo.fundir_tudo("heranca"); ok("fundir recomeça o reforço sem perder força", Jogo.d.equip.motor.g == 6 and Jogo.ref_nivel(Jogo.d.equip.motor) == 0 and Jogo.d.equip.motor.v > 28)
	ok("soma dos níveis bate com o total", range(4, 11).all(func(g): return range(1, 6).reduce(func(a, r): return a + Dados.ref_ganho(g, r), 0) == Dados.REF_TOTAL[g] and range(1, 6).all(func(r): return Dados.ref_ganho(g, r) > 0)))
	# corrida interrompida: a cópia tem de terminar igual à original
	for pq in ["lua", "porto", "neon", "cereja"]:
		var c1 := Corrida.new(Pista.new(Dados.pista(pq)), Jogo.dados_piloto(), 8, 77); c1.auto = true; c1.usa_radio = true; c1.largar(.6)
		var corre := func(q: Corrida, ate: float) -> void:
			while not q.acabou and q.tempo < ate:
				q.passo(1 / 60.0); q.eventos.clear()
				if not q.oferta.is_empty(): q.escolher(q.oferta_auto())
				if q.eu.box_fase == 2 and q.eu.box_t > 1.0: q.box_toque(.5)
				if not q.radio.is_empty(): q.responder(true)
		corre.call(c1, 41.0); var by := var_to_bytes(c1.guardar()); var c2 := Corrida.retomar(bytes_to_var(by), c1.pista)
		ok("cópia começa igual em " + pq, c2.tempo == c1.tempo and c2.eu.nome == c1.eu.nome and c2.ordem.map(func(q): return q.id) == c1.ordem.map(func(q): return q.id) and by.size() < 90000)
		var tq := Time.get_ticks_usec(); for i in 20: var_to_bytes(c1.guardar())
		print("     guardar: %.2f ms, %d bytes" % [(Time.get_ticks_usec() - tq) / 20000.0, by.size()])
		corre.call(c1, 200.0); corre.call(c2, 200.0)
		ok("corrida retomada termina igual em " + pq, c1.eu.fim > 0.0 and c1.carros.map(func(q): return [q.colocacao, q.fim]) == c2.carros.map(func(q): return [q.colocacao, q.fim]) and c1.ultrapassagens == c2.ultrapassagens)
	# código de progresso
	Jogo.d.nome = "Zé Açaí"; Jogo.d.moedas = 4321; Jogo.d.liga = 9; var cod := Jogo.codigo(); var nv: int = Jogo.d.equip.size(); ok("código cabe numa mensagem", cod.length() < 30000)
	ok("código cortado ou mexido não passa", Jogo.ler_codigo(cod.left(-3)).is_empty() and Jogo.ler_codigo(cod.replace("PZ1.", "PZ1.1")).is_empty() and Jogo.ler_codigo("oi").is_empty() and Jogo.ler_codigo("").is_empty())
	Jogo.d = Jogo.novo(); Jogo.d.q_nivel = 1; Jogo.importar(Jogo.ler_codigo("  " + cod.left(200) + "\n" + cod.substr(200) + " ")); ok("código devolve o progresso", Jogo.d.nome == "Zé Açaí" and Jogo.d.moedas == 4321 and Jogo.d.liga is int and Jogo.d.liga == 9 and Jogo.d.equip.size() == nv and Jogo.d.q_nivel == 1)
	# 12 pistas
	ok("12 pistas com tema, desafio e capa", Dados.PISTAS.size() == 12 and Dados.PISTAS.all(func(q): return Tema.T.has(q.tema) and Dados.SELO_DESAFIO.has(q.id) and ResourceLoader.exists("res://assets/capas/p_%s.webp" % q.id) and ResourceLoader.exists("res://assets/audio/amb_%s.ogg" % q.tema)))
	Jogo.d.liga = 25; Jogo.d.semanal = {"k": -1, "m": {}, "bau": false}; Jogo.virar_semanal(); ok("6 desafios por semana", Jogo.d.semanal.m.size() == 6)
	Jogo.d.ult_pistas = ["lua", "neve", "baia", "porto", "serra", "neon"]; ok("não repete as últimas pistas", range(200).all(func(_i): return not Jogo.sortear_pista("lua").id in ["lua", "neve", "baia", "porto", "serra"]))
	Jogo.d.liga = 0; Jogo.d.ult_pistas = ["baia", "serra"]; ok("no Bronze V só saem as abertas", range(60).all(func(_i): return Jogo.sortear_pista("baia").liga == 0))
	Jogo.d.pistas = {"baia": 7, "serra": 7}; ok("título das 12 não sai com 2", not Jogo._tem_extra("selos12") and Jogo._tem_extra("selos1"))
	print("TUDO CERTO" if ruins == 0 else "%d RUINS" % ruins); get_tree().quit()
