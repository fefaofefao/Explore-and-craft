extends Node
## Joga e fotografa: telas.tscn -- <pasta> <roteiro> [pista]
## Os quadros não fotografados não são desenhados (precisa de --fixed-fps).
var m; var pasta: String
func foto(n: String) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 4: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [pasta, n]); print("foto ", n)
	RenderingServer.render_loop_enabled = false
func esp(s: float) -> void: await get_tree().create_timer(s).timeout
func _ready() -> void:
	seed(5)
	RenderingServer.render_loop_enabled = false
	var a := OS.get_cmdline_user_args(); pasta = a[0]; DirAccess.make_dir_recursive_absolute(pasta)
	Jogo.sem_salvar = true; Jogo.d = Jogo.novo(); Jogo.d.missoes = [{"id": "corridas", "p": 3}, {"id": "podios", "p": 1}, {"id": "passar", "p": 6}]
	for s in Dados.SLOTS: Jogo.d.equip[s] = Jogo.nova_peca([2, 5, 4, 3, 6][Dados.SLOTS.find(s)], s)
	for i in 11: Jogo.d.inv.append(Jogo.nova_peca(1 + i % 8))
	Jogo._arrumar(); Jogo.d.visto = ["inicio"]; Jogo.d.moedas = 4520; Jogo.d.gemas = 230; Jogo.d.liga = 3; Jogo.d.pontos = 22; Jogo.d.passe_xp = 560; Jogo.d.passe_pego = [1, 2]; Jogo.d.nemesis = "Kira Sato"; Jogo.d.equipe = "posto"; Jogo.d.contrato = {"r": 5, "ok": 2, "aum": 0}; Jogo.d.pilotos = {"zero": {"e": 2, "c": 3}, "lola": {"e": 1, "c": 2}, "nara": {"e": 3, "c": 0}, "beto": {"e": 1, "c": 1}}; Jogo.d.piloto = "lola"
	m = load("res://src/main.tscn").instantiate(); m.ultima_pista = a[2] if a.size() > 2 else "baia"
	add_child(m); await esp(1.0)
	await call(a[1]); get_tree().quit()
func menus() -> void:
	await foto("inicio"); m.mostrar("garagem"); await esp(1.2); await foto("garagem")
	m.tela._sortear(5); await esp(1); await foto("revelar"); m.janelas.get_child(0).fechar(); m.popup(Telas.Chances.new(m)); await esp(.6); await foto("chances"); m.janelas.get_child(-1).fechar()
	m.popup(Telas.Ficha.new(m, Jogo.d.inv[0], false)); await esp(.6); await foto("ficha"); m.janelas.get_child(-1).fechar(); m.popup(Telas.Pinturas.new(m)); await esp(.6); await foto("pinturas"); m.janelas.get_child(-1).fechar()
	m.mostrar("loja"); await esp(.6); await foto("loja"); m.mostrar("passe"); await esp(.6); await foto("passe"); m.popup(Telas.Ajustes.new(m)); await esp(.6); await foto("ajustes")
func fusao() -> void:
	Jogo.d.inv.append(Jogo.nova_peca(3, "motor")); Jogo.d.inv.append(Jogo.nova_peca(3, "motor")); Jogo.d.inv.append(Jogo.nova_peca(2, "motor")); Jogo.d.inv.append(Jogo.nova_peca(1, "motor")); Jogo.d.inv.append(Jogo.nova_peca(1, "motor"))
	Jogo.d.equip.asa_t = Jogo.nova_peca(4, "asa_t"); Jogo.d.equip.asa_t.mk = "pluma"; Jogo.d.equip.pneus.mk = "pluma"; Jogo.d.inv.append(Jogo.nova_peca(4, "asa_t")); Jogo._arrumar()
	m.mostrar("garagem"); await esp(1.2); await foto("f_garagem"); m.popup(Telas.Fusao.new(m)); await esp(.6); await foto("f_lista"); var f = m.janelas.get_child(0); f.par = Jogo.pares().filter(func(p): return p[0].g == 3 and p[0].slot == "motor")[0]; f._m(); await esp(.6); await foto("f_projeto")
	f._faz(Jogo.projetos(f.par[0], f.par[1])[1]); await esp(.8); await foto("f_ok"); m.janelas.get_child(-1).fechar(); m.popup(Telas.Conjuntos.new(m)); await esp(.6); await foto("f_conj"); m.janelas.get_child(-1).fechar(); m.popup(Telas.Ficha.new(m, Jogo.d.equip.asa_t, true)); await esp(.6); await foto("f_ficha"); m.janelas.get_child(-1).fechar()
	m.forcar_pista = "serra"; await esp(.2); m.preparar(); await esp(3.4); await foto("f_preparar"); m.janelas.get_child(0).queue_free(); Jogo.d.liga = 9; Jogo.d.final = true; await esp(.2); m.preparar(); await esp(3.4); await foto("f_final")
func desafios() -> void:
	Jogo.dia_teste = "2026-12-26"; Jogo.d.liga = 7; Jogo.d.stats = {"corridas": 31, "vitorias": 4, "passar": 60, "box": 3, "radio": 12}; Jogo.d.conq = {"corridas": 1}; Jogo.virar_dia(); Jogo.d.dia.m[0].p = 99; Jogo.d.dia.m[1].p = 1; Jogo.d.sede = ["arranque", "borracha", "macaco"]
	Jogo.d.rel = {"Kira Sato": {"v": 4, "d": 7, "h": -3}, "Bigode": {"v": 6, "d": 2, "h": 2}, "Zé Relâmpago": {"v": 3, "d": 3, "h": -1}, "Maré Alta": {"v": 2, "d": 1, "h": 0}}; Jogo.d.copa = {"k": "", "p": 0, "t": 0}; Jogo._copa_vira(); Jogo.d.copa.p = 31; Jogo.d.copa.t = 2
	m.mostrar("inicio"); await esp(1.0); await foto("d_inicio"); m.mostrar("desafios"); await esp(.8); await foto("d_hoje")
	for q in ["copa", "metas", "rivais"]: m.tela.aba = q; m.tela._m(); await esp(.5); await foto("d_" + q)
	m.mostrar("sede"); await esp(.8); await foto("d_sede"); m.tela.sel = ["negocio", 4]; m.tela._m(); await esp(.3); await foto("d_sede2")
	m.preparar(Jogo.copa_info().id); await esp(3.6); await foto("d_preparar"); m.janelas.get_child(0)._ir(); await esp(1.5); m.tela.falar("Kira Sato", Dados.FALAS["Kira Sato"][2]); await esp(.4); await foto("d_fala")
func rodada2() -> void:
	Jogo.dia_teste = "2026-12-26"; Jogo._copa_vira(); Jogo.d.piloto = "lola"
	for i in 4: Jogo.d.copa.p += [10, 6, 8, 5][i]; Jogo.d.copa.n = i + 1; for r in Dados.RIVAIS: Jogo.d.copa.r[r.nome] = int(Jogo.d.copa.r.get(r.nome, 0)) + Dados.COPA_PONTOS.pick_random()
	m.aba_desafios = "copa"; m.mostrar("desafios"); await esp(.8); m.tela._sc.scroll_vertical = 900; await foto("r_copa")
	Jogo.dia_teste = "2026-12-28"; m.mostrar("inicio"); await esp(1.4); await foto("r_fimcopa"); print("copa paga ", Jogo.d.copa, " ", Jogo.d.copa_fim); for j in m.janelas.get_children(): j.queue_free()
	Jogo.d.rel = {"Kira Sato": {"v": 1, "d": 3, "h": -2, "c": 1}}; m.forcar_pista = "baia"; await esp(.3); m.preparar(); await esp(3.6); await foto("r_preparar"); m.janelas.get_child(0)._ir(); await esp(2)
	var h = m.tela; h.sim.largar(.9); h.v.perseguir(); h.painel.visible = false; h._limpa_largada() if h.has_method("_limpa_largada") else null
	for q in [h.sim.eu] + h.sim.carros.filter(func(c): return not c.jogador): q.s = h.sim.pista.L * h.sim.voltas - 40.0 - 9.0 * h.sim.carros.find(q)
	h.sim.eu.s = h.sim.pista.L * h.sim.voltas - 38.0; h.sim.eu.v = 60.0
	for i in 60:
		await get_tree().process_frame
		if h._estado == "cartas": h._pegar(0)
	for i in 900:
		await get_tree().process_frame
		if h._estado == "cartas": h._pegar(0)
		if h._pod: break
	await esp(1.9); await foto("r_podio"); await esp(3.4); await foto("r_resultado"); h._rivais_falam([["Kira Sato", "conta"], ["Bigode", "amigo"]]); await esp(1.4); await foto("r_rival")
func novas() -> void:
	m.mostrar("pilotos"); await esp(.8); await foto("pilotos"); m.tela._sorteia(1, true); await esp(.9); await foto("contratado"); m.janelas.get_child(-1).queue_free()
	m.mostrar("carreira"); await esp(4.5); await foto("carreira"); m.popup(Carreira.Promocao.new([Jogo._sobe(), Jogo._sobe()])); await esp(2.6); await foto("subiu"); m.janelas.get_child(-1)._prox(); await esp(2.6); await foto("nova_liga"); m.janelas.get_child(-1).queue_free()
	Jogo.d.proposta = true; m.mostrar("inicio"); await esp(1.0); m.popup(Carreira.Propostas.new(m)); await esp(.7); await foto("propostas"); m.janelas.get_child(-1).queue_free()
	m._abertura(); await esp(1.6); await foto("dialogo")
func corrida() -> void:
	var a := OS.get_cmdline_user_args()
	m.forcar_pista = m.ultima_pista; m.preparar(); await esp(1.0); await foto("roleta"); await esp(2.4); await foto("preparar")
	var pr = m.janelas.get_child(0)
	if a.size() > 3 and a[3] == "chuva": pr.sim.chuva_ini = 8.0; pr.sim.chuva_fim = 90.0
	pr._ir(); await esp(3.0); await foto("contagem")
	var h: Hud = m.tela; var tirou := {}; var g := 0; var alvo_box := false
	while h._res == null and g < 16000:
		g += 1
		if h._estado == "contagem" and h._verde: h._tocar_largada()
		if h._estado == "cartas":
			if not tirou.has("cartas") or (h.sim.eu.portao == 5 and not tirou.has("cartas2")):
				await esp(.5); await foto("cartas" if not tirou.has("cartas") else "cartas2"); if tirou.has("cartas"): tirou.cartas2 = 1
				tirou.cartas = 1
			h._pegar(h.sim.melhor_oferta())
		if h._radio_no and not tirou.has("radio"): tirou.radio = 1; await esp(.4); await foto("radio"); h._responder(true)
		if h._estado == "corrida":
			var eu := h.sim.eu
			if not tirou.has("corrida") and h.sim.tempo > 2.6: tirou.corrida = 1; await foto("corrida")
			if eu.boost_t > 0.5 and h.sim.tempo > 9 and not tirou.has("nitro"): tirou.nitro = 1; await foto("impulso")
			if not eu.fusoes.is_empty() and not tirou.has("fusao"): tirou.fusao = 1; await esp(.5); await foto("fusao")
			if h.sim.chuva > .9 and not tirou.has("chuva"): tirou.chuva = 1; await foto("chuva")
			if h.sim.tempo > 22 and not alvo_box and h.sim.pode_box(): alvo_box = true; h._abrir_box(); await esp(.4); await foto("escolha_box"); h.sim.pedir_box("macio"); if h.camada.has_node("Comp"): h.camada.get_node("Comp").queue_free()
			if h._box_no and not tirou.has("box"): tirou.box = 1; await esp(.3); await foto("box"); h._toque_pit()
			if h.sim.tempo > 62 and not tirou.has("reb") and h.sim.pode_rebobinar(): tirou.reb = 1; h._rebobinar(); await esp(.5); await foto("rebobinar")
			if h.sim.tempo > 50 and not tirou.has("meio"): tirou.meio = 1; await foto("meio")
		if h._estado == "fim" and not tirou.has("fim"): tirou.fim = 1; await esp(.6); await foto("chegada")
		await get_tree().process_frame
	await esp(2.0); await foto("resultado"); print("tempo ", h.sim.eu.fim, " pos ", h.sim.eu.colocacao)

## Duas corridas seguidas no automático, passando pelas trocas de tela.
func fluxo() -> void:
	Jogo.d.auto = true; Jogo.d.vel2 = true
	m.preparar()
	for k in 2:
		await esp(3.5); m.janelas.get_child(0)._ir()
		await esp(1.0)
		while m.nome_tela != "corrida" or m.tela._res == null: await get_tree().process_frame
		await esp(1.0); print("corrida ", k + 1, " pos ", m.tela.sim.eu.colocacao, " moedas ", Jogo.d.moedas, " nos ", Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
		if k == 0: m.tela.sair.emit("corrida")
	m.tela.sair.emit("garagem"); await esp(1.0); print(m.nome_tela); m.tela._fundir(); await esp(.3); m.mostrar("inicio"); await esp(1.0); print(m.nome_tela)
	# salvar e carregar de volta
	Jogo.sem_salvar = false; Jogo.salvar(); Jogo.salvar(); var a := JSON.stringify(Jogo.d.equip) + str(Jogo.d.moedas); Jogo.carregar(); print("salvo ok: ", a == JSON.stringify(Jogo.d.equip) + str(Jogo.d.moedas))
	for f in ["", ".bak"]: DirAccess.remove_absolute(Jogo.ARQ + f)
	Jogo.sem_salvar = true
func icone() -> void:
	var sv := SubViewport.new(); sv.size = Vector2i(864, 864); sv.transparent_bg = true; sv.own_world_3d = true; sv.msaa_3d = Viewport.MSAA_8X; sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(sv)
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_CLEAR_COLOR; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("c9d6ff"); e.ambient_light_energy = .55; we.environment = e; sv.add_child(we)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-50, 30, 0); l.light_energy = 1.25; l.shadow_enabled = true; sv.add_child(l)
	Jogo.d.equip.asa_t.g = 1; Jogo.d.equip.asa_d.g = 1; Jogo.d.equip.motor.g = 1; Jogo.d.equip.carro.g = 1; Jogo.d.equip.pneus.g = 1
	var c := Carro3D.new(); sv.add_child(c); c.do_jogador(); c.formato(8, 8); c.pneu(Color("d8ff3e")); c.rotation.y = 2.5
	var cam := Camera3D.new(); sv.add_child(cam); cam.position = Vector3(0, 3.4, 8.6); cam.look_at(Vector3(0, .35, 0)); cam.fov = 37
	RenderingServer.render_loop_enabled = true
	for i in 6: await get_tree().process_frame
	sv.get_texture().get_image().save_png(pasta + "/carro_icone.png"); print("ok")
## Final contra o chefe com carro forte: duelo, resultado e cerimônia.
func final() -> void:
	Jogo.d.liga = 9; Jogo.d.pontos = 40; Jogo.d.final = true; for s in Dados.SLOTS: Jogo.d.equip[s] = Jogo.nova_peca(9, s)
	m.mostrar("inicio"); await esp(1.0); await foto("final_inicio"); m.preparar(); await esp(3.6); await foto("final_duelo"); m.janelas.get_child(0)._ir(); await esp(3.0); Jogo.d.auto = true;
	var h: Hud = m.tela; var g := 0
	while h._res == null and g < 14000:
		g += 1
		if h._estado == "contagem" and h._verde: h._tocar_largada()
		if h._estado == "cartas": h._pegar(h.sim.melhor_oferta())
		if h._radio_no: h._responder(true)
		if h._box_no: h._toque_pit()
		await get_tree().process_frame
	await esp(.8); await foto("final_resultado"); print("pos ", h.sim.eu.colocacao, " liga ", Jogo.d.liga); await esp(4.0); await foto("final_cerimonia")
func sede() -> void:
	Jogo.d.liga = 12; Jogo.d.sede = ["arranque", "borracha", "cofrao"]; m.mostrar("sede"); await esp(1.6); await foto("s_pouco")
	Jogo.d.liga = 60; for r in Dados.SEDE: for i in 5: if not Dados.SEDE[r].nos[i][0] in Jogo.d.sede: Jogo.d.sede.append(Dados.SEDE[r].nos[i][0])
	m.fundo.atualizar(); m.tela._m(); await esp(1.4); await foto("s_tudo")
	m.tela.visible = false; m.fundo.cam.v_offset = 0; await foto("s_zoom")
func rodada3() -> void:
	Jogo.dia_teste = "2026-12-26"; Jogo._copa_vira(); Jogo.d.conq = {"corridas": 1, "vitorias": 2, "passar": 1}; Jogo.d.titulo = "passar:1"; Jogo.d.pistas = {"baia": 7, "serra": 3, "canion": 1}; Jogo.d.recordes = {"serra": 31.24}; Jogo.d.corridas = 84; Jogo.d.vitorias = 21; Jogo.d.podios = 47; Jogo.d.stats = {"passar": 412}
	for q in ["pistas", "copa"]: m.aba_desafios = q; m.mostrar("desafios"); await esp(.8); await foto("t_" + q)
	m.popup(Telas.Perfil.new(m)); await esp(.6); await foto("t_perfil"); m.janelas.get_child(0).queue_free(); await esp(.2)
	m.mostrar("garagem"); await esp(1.0); var p: Dictionary = Jogo.d.inv.filter(func(x): return x.slot == "asa_t")[0]; m.popup(Telas.Ficha.new(m, p, false)); await esp(.5); await foto("t_ficha"); m.janelas.get_child(0).queue_free(); m.tela.provar(p); await esp(1.6); await foto("t_prova")
	m.mostrar("inicio"); await esp(1.2); m.preparar(); await esp(.7); await foto("t_roleta"); await esp(2.8); await foto("t_preparar"); m.janelas.get_child(0).queue_free(); await esp(.2)
	m.preparar(Jogo.copa_info().id); await esp(3.6); await foto("t_prepcopa")
func rodada4() -> void:
	Jogo.d.liga = 26; Jogo.d.rel = {"Bigode": {"v": 9, "d": 4, "h": 1}, "Kira Sato": {"v": 5, "d": 7, "h": -2, "c": 1}, "O Conde": {"v": 2, "d": 2, "h": 0}, "Zé Relâmpago": {"v": 1, "d": 1, "h": 0}}
	Jogo.d.duelos = {"Bigode": 2, "Kira Sato": 1}; Jogo.d.pinturas.append("r_Bigode"); Jogo.d.trofeus = [6, 3, 2, 1]; Jogo.d.gemas = 500
	m.aba_desafios = "rivais"; m.mostrar("desafios"); await esp(.9); await foto("q_rivais")
	for n in ["Kira Sato", "Bigode"]: m.popup(Desafios.FichaRival.new(m, n)); await esp(.6); await foto("q_" + n.left(4)); m.janelas.get_child(0).queue_free(); await esp(.2)
	m.popup(Telas.Pinturas.new(m)); await esp(.6); await foto("q_pinturas"); m.janelas.get_child(0).queue_free(); await esp(.2); m.popup(Telas.Perfil.new(m)); await esp(.6); await foto("q_perfil"); m.janelas.get_child(0).queue_free(); await esp(.2)
	m.mostrar("loja"); await esp(.8); await foto("q_loja"); m.tela.find_children("*", "Button", true, false).filter(func(b): return b.size.y < 80 and b.global_position.y > 400)[0].pressed.emit(); await esp(1.2); await foto("q_comprou"); m.janelas.get_child(0).queue_free(); await esp(.2); await foto("q_loja2")
	m.mostrar("sede"); await esp(1.2); await foto("q_sede"); m.mostrar("inicio"); await esp(1.0); await foto("q_inicio")
	m.preparar("", {"nome": "Kira Sato", "nv": 2}); await esp(.9); await foto("q_duelo")
func duelo() -> void:
	Jogo.d.liga = 12; Jogo.d.rel = {"Kira Sato": {"v": 5, "d": 7, "h": -2}}; m.mostrar("inicio"); await esp(.6); m.preparar("", {"nome": "Kira Sato", "nv": 2}); await esp(.5); m.janelas.get_child(0)._ir(); await esp(1.5)
	for q in [2, 5]:
		var h: Hud = m.tela; h.sim.largou = true; var k := 1; var o := h.sim.carros.filter(func(c): return not c.jogador); o.sort_custom(func(a, b): return a.nome > b.nome)
		if q == 5: var kk: Array = o.filter(func(c): return c.nome == "Kira Sato"); o.erase(kk[0]); o.push_front(kk[0])
		else: var kk: Array = o.filter(func(c): return c.nome == "Kira Sato"); o.erase(kk[0]); o.push_back(kk[0])
		h.sim.eu.colocacao = q; h.sim.eu.fim = 90 + q
		for c in o:
			if k == q: k += 1
			c.colocacao = k; c.fim = 90.0 + k; k += 1
		h.sim.ordem.sort_custom(func(a, b): return a.colocacao < b.colocacao); h.set_process(false); h.v.podio()
		if q == 2: h._podio(); await esp(2.6); await foto("q_podio"); h._sai_podio()
		else: h._resultado()
		await esp(1.4); await foto("q_res%d" % q)
		if q == 2: m._sair("corrida"); await esp(1.0); print("proxima e corrida comum: ", m.janelas.get_child(0).due.is_empty()); m.janelas.get_child(0).queue_free(); await esp(.2); m.preparar("", {"nome": "Kira Sato", "nv": 3}); await esp(.5); m.janelas.get_child(0)._ir(); await esp(1.5)
	m._sair("revanche"); await esp(1.4); print("revanche: ", m.janelas.get_child(0).due)
func revista() -> void:
	Jogo.d.liga = 9
	for q in ["loja", "passe", "pilotos", "carreira"]: m.mostrar(q); await esp(1.1); await foto("v_" + q)
	m.popup(Telas.Ajustes.new(m)); await esp(.6); var nv = m.janelas.find_children("*", "Control", true, false).filter(func(x): return x is Desenhos.Nivel); nv[1]._vai(60); nv[1].soltou.emit(); await foto("v_ajustes"); print("motor ", Jogo.d.vol_motor, " bus ", AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Rival"))); m.janelas.get_child(0).queue_free(); await esp(.2)
	m.popup(Telas.Chances.new(m)); await esp(.6); await foto("v_chances"); m.janelas.get_child(0).queue_free(); await esp(.2); m.popup(Carreira.Propostas.new(m)); await esp(.6); await foto("v_propostas")
func niveis() -> void:
	for n in [0, 1, 2]: Mundo.detalhe = n; m.mostrar("garagem"); await esp(1.2); await foto("k_nivel%d" % n); m.mostrar("inicio"); await esp(.8); await foto("k_ini%d" % n)
func oficina() -> void:
	for l in [0, 5, 10, 15, 20, 25]: Jogo.d.liga = l; m.mostrar("inicio"); await esp(.3); m.mostrar("garagem"); await esp(1.1); await foto("o_%d" % l)
	Jogo.d.liga = 9; m.mostrar("carreira"); await esp(1.0); await foto("o_estrada"); m.popup(Control.new()) if false else null
	var pr := Carreira.Promocao.new([{"n": 10, "moedas": 350, "gemas": 30, "ficha": 1, "peca": 5}]); m.janelas.add_child(pr); await esp(3.0); await foto("o_promo")
func estrada() -> void:
	for l in [6, 11]: Jogo.d.liga = l; Jogo.d.rota_vista = l; m.mostrar("inicio"); await esp(.3); m.mostrar("carreira"); await esp(1.6); await foto("e_%d" % l)
func rodada5() -> void:
	Jogo.d.semana = {"k": 1, "n": 14, "v": 5, "p": 9, "u": 71, "moedas": 5230, "liga0": 2, "riv": {"Bigode": [9, 2], "Kira Sato": [3, 8]}, "pis": {"serra": 6, "baia": 4}, "rec": ["serra", 31.42]}
	m.mostrar("inicio"); await esp(1.8); await foto("w_jornal"); m.janelas.get_child(0).queue_free(); await esp(.3); print("jornal lido ", Jogo.d.jornal.is_empty(), " gemas ", Jogo.d.gemas)
	Jogo.d.jornal = {"k": 2, "n": 5, "v": 0, "p": 1, "u": 11, "moedas": 730, "liga0": 3, "liga1": 3, "riv": {"O Conde": [1, 4]}, "pis": {"neon": 3}}; m.mostrar("inicio"); await esp(1.8); await foto("w_jornal2"); m.janelas.get_child(0).queue_free(); await esp(.3)
	m.popup(Telas.Perfil.new(m)); await esp(.6); await foto("w_perfil"); m.popup(Desafios.Jornal.new(m, 1)); await esp(1.2); await foto("w_antiga"); for q in m.janelas.get_children(): q.queue_free()
	await esp(.3)
	Jogo.d.recordes = {"baia": 30.5, "serra": 31.4, "canion": 30.0, "neon": 33.0, "neve": 32.0, "selva": 31.0}; m.preparar(); await esp(3.4); await foto("w_prep"); m.janelas.get_child(0).queue_free(); await esp(.3)
	m.mostrar("loja"); await esp(.8); m.provar_vitrine(2); await esp(2.4); await foto("w_provar"); var bs: Array = m.tela.find_children("*", "Button", true, false); bs[-1].pressed.emit(); await esp(1.0); await foto("w_comprou"); print("comprou ", Jogo.d.vitrine.ok, " gemas ", Jogo.d.gemas)
func replay() -> void:
	Jogo.d.recordes = {"baia": 90.0, "serra": 90.0, "canion": 90.0, "neon": 90.0, "neve": 90.0, "selva": 90.0}
	Jogo.d.auto = true; m.mostrar("inicio"); await esp(.5); m.preparar(); await esp(3.4); m.janelas.get_child(0)._ir(); await esp(1.5)
	var h: Hud = m.tela; var t := 0
	while h._estado != "replay" and t < 400:
		await esp(.5); t += 1
		if h.sim.volta_alvo < 89 and h.sim.delta < INF and h.sim.eu.s > h.sim.pista.L * 1.3 and not has_meta("vr"): set_meta("vr", 1); await foto("y_volta")
	print("lance ", h.sim.lance.get("nome", "nenhum"), " pos ", h.sim.lance.get("pos", 0), " quadros ", h.sim.lance.get("q", []).size()); var s0 := []
	for c in h.sim.carros: s0.append(h.v._rep_volta[c.id][0])
	for i in 6: await esp(.9 if i else .5); if h._estado == "replay": await foto("y_%d" % i)
	while h._estado == "replay": await esp(.1)
	var igual := true; for c in h.sim.carros: if c.s < s0[c.id] - .01: igual = false
	print("estado devolvido ", igual, " pos final ", h.sim.eu.colocacao); await esp(1.4); await foto("y_depois"); await esp(6.0); await foto("y_res")
func garagem() -> void: # estado parecido com o do print do jogador
	if OS.has_environment("CURTA"): get_window().size = Vector2i(720, 1280); await esp(.3)   # celular 16:9
	Jogo.d.liga = 2; Jogo.d.sort_nv = 9; Jogo.d.inv = []; Jogo.d.equip = {}; Jogo.d.moedas = 19990; Jogo.d.gemas = 37; Jogo.d.vagas = 25
	for s in Dados.SLOTS: Jogo.d.equip[s] = Jogo.nova_peca(3 if s in ["asa_d", "motor"] else 4, s)
	for q in [[4, "pneus"], [4, "asa_t"], [4, "motor"], [4, "carro"], [3, "asa_d"], [3, "asa_d"], [3, "motor"], [2, "pneus"], [2, "carro"], [2, "carro"], [2, "pneus"], [2, "asa_t"], [1, "motor"], [1, "motor"], [1, "carro"]]: Jogo.d.inv.append(Jogo.nova_peca(q[0], q[1]))
	Jogo._arrumar(); m.mostrar("garagem"); await esp(1.2); await foto("g_grau"); Jogo.d.ordem = "tipo"; m.tela._zera(); await esp(.3); await foto("g_tipo"); Telas.Garagem.filtro = "motor"; m.tela._zera(); await esp(.3); await foto("g_filtro"); Telas.Garagem.filtro = ""; Jogo.d.ordem = "grau"; m.tela._zera()
	var n0: int = Jogo.d.inv.size(); m.tela._fundir(); await esp(1.2); await foto("g_tudo"); var bs = m.janelas.get_child(0).find_children("*", "Button", true, false)
	for b in bs: if b.has_node("H/L") and b.get_node("H/L").text == "Força": b.pressed.emit(); break
	await esp(1.2); await foto("g_forca"); bs = m.janelas.get_child(0).find_children("*", "Button", true, false)
	for b in bs: if b.has_node("H/L") and b.get_node("H/L").text == "Desfazer": b.pressed.emit(); break
	await esp(.5); print("desfez ", Jogo.d.inv.size() == n0); m.tela._fundir(); await esp(.5); m.janelas.get_child(0).fechar(); await esp(.3); await foto("g_depois")
	m.tela._sortear(10); await esp(1.4); await foto("g_sorteio")
func perfil() -> void:
	Jogo.d.conq = {"vitorias": 3, "podios": 2, "passar": 1, "box": 1, "pecas": 2, "corridas": 3}; Jogo.d.stats = {"vitorias": 120, "podios": 90, "corridas": 260, "nemesis": 2, "radio": 20}; Jogo.d.titulo = "vitorias:3"; Jogo.d.recordes = {"baia": 30.5, "serra": 31.4}; Jogo.d.corridas = 260; Jogo.d.vitorias = 120; Jogo.d.podios = 90; Jogo.d.rosto = "conde"; Jogo.d.rosto_cor = 7
	m.mostrar("inicio"); await esp(.6)
	for k in ["rosto", "titulo", "num"]: Telas.Perfil.aba = k; m.popup(Telas.Perfil.new(m)); await esp(.6); await foto("p_" + k); m.janelas.get_child(0).fechar(); await esp(.5)
	await foto("p_inicio")
## O mapa não pode sair do lugar quando entra uma notícia comprida.
func mapa() -> void:
	Jogo.d.auto = true; m.preparar(); await esp(3.4); m.janelas.get_child(0)._ir(); await esp(1.5); var h: Hud = m.tela; while h._estado != "corrida": await esp(.3)
	await esp(1.0); for c in h.feed.get_children(): c.queue_free()
	await esp(.1); var a := h.mapa.get_global_rect(); h.noticia("Zé Relâmpago", UI.TXT, "c_foguete", "TEMPESTADE PERFEITA", UI.LIMA); await esp(.4); var b := h.mapa.get_global_rect(); await foto("mapa"); print("mapa parado: ", a.is_equal_approx(b) and b.end.x <= 720.0, " ", a, " ", b)
## Sorteio de pilotos: moeda, figurinha e novo não podem parecer a mesma coisa.
func contratados() -> void:
	var f := func(id, novo, troco): return {"id": id, "novo": novo, "troco": troco}
	for k in Dados.PILOTOS: Jogo.d.pilotos[k] = {"e": 5, "c": 0}
	m.popup(Carreira.Contratado.new([f.call("tita", false, 100)])); await esp(1.0); await foto("k_max"); m.janelas.get_child(0).queue_free(); await esp(.2)
	m.popup(Carreira.Contratado.new([f.call("beto", false, 0)])); await esp(1.0); await foto("k_fig"); m.janelas.get_child(0).queue_free(); await esp(.2)
	m.popup(Carreira.Contratado.new([f.call("tita", false, 100), f.call("chico", false, 0), f.call("beto", false, 0), f.call("iris", false, 500), f.call("fantasma", false, 1500), f.call("tita", false, 100), f.call("yuki", true, 0), f.call("marta", false, 200), f.call("beto", false, 0), f.call("beto", false, 0)])); await esp(.4)
	var c = m.janelas.get_child(0); while c._i < 10: c._prox(); await esp(.1)
	await esp(1.0); await foto("k_resumo")
## Corrida com fantasma, safety car, relargada e cartas novas.
func pista_nova() -> void:
	Jogo.d.corridas = 30; Jogo.d.tutorial = true; m.preparar(); await esp(3.4); var pr = m.janelas.get_child(0); pr.sim.sc_volta = 2; pr.sim.chuva_ini = -1.0; pr.sim.chuva = 0.0; pr._ir(); await esp(1.5)
	var h: Hud = m.tela; var tirou := {}; var g := 0; var s := h.sim; s.dar_carta(s.eu, {"id": "ladrao", "rar": 2}); s.dar_carta(s.eu, {"id": "remendo", "rar": 1})
	while h._res == null and g < 16000:
		g += 1; await get_tree().process_frame
		if h._estado == "contagem" and h._verde: h._tocar_largada()
		if h._estado == "cartas":
			if not tirou.has("c"): tirou.c = 1; s.oferta = [{"id": "mergulho", "rar": 1, "fusao": "vampiro", "lv": 1}, {"id": "final", "rar": 3, "fusao": "finale", "lv": 1}, {"id": "remendo", "rar": 0, "fusao": "", "lv": 2}] as Array[Dictionary]; h._desenha_cartas(); await esp(.5); await foto("n_cartas")
			h._pegar(1 if s.oferta.size() > 1 else 0); continue
		if s.oferta.is_empty() and h._estado == "corrida":
			var x := s.fantasma_em()
			if s.radio.get("id", "") == "safety" and not tirou.has("r"): tirou.r = 1; await esp(.5); await foto("n_radio"); h._responder(false)
			elif h._radio_no: h._responder(true)
			if x.x < INF and x.x - s.eu.s > 6 and x.x - s.eu.s < 40 and not tirou.has("f"): tirou.f = 1; await foto("n_fantasma")
			if s.sc_fase == 1 and s.sc_s - s.eu.s < 45.0 and not tirou.has("sc"): tirou.sc = 1; await foto("n_safety")
			if s.sc_fase == 1 and s.sc_volta * s.pista.L - s.eu.s < 60 and not tirou.has("s2"): tirou.s2 = 1; await foto("n_safety2")
			if s.sc_fase == 2 and not tirou.has("b"): tirou.b = 1; await esp(.3); await foto("n_espera")
			if s.sc_fase == 3 and h._b_rel and h._b_rel.has_meta("v"): await foto("n_verde"); h._relargada()
			if is_instance_valid(h._balao) and int(s.eu.s / s.pista.L) == s.voltas - 1 and not tirou.has("n"): tirou.n = 1; await esp(.3); await foto("n_narra")
		if h._estado == "replay" and not tirou.has("p"): tirou.p = 1; await esp(.8); await foto("n_replay")
	print("fim ", s.eu.colocacao, " fant ", Jogo.d.fantasmas.keys(), " ", tirou.keys())
## Sequência de dias, desafio da semana, estrelas em lote.
func rodada6() -> void:
	Jogo.d.moedas = 3000; Jogo.d.liga = 11; Jogo.d.seq = {"n": 7, "k": Jogo._dias(), "max": 7, "pego": 1}; Jogo.virar_semanal(); var ks: Array = Jogo.d.semanal.m.keys(); Jogo.d.semanal.m[ks[0]].ok = true; Jogo.d.semanal.m[ks[1]].p = 1
	for q in [["lola", 1, 9], ["rei", 2, 6], ["beto", 3, 30], ["zero", 2, 1]]: if Dados.PILOTOS.has(q[0]): Jogo.d.pilotos[q[0]] = {"e": q[1], "c": q[2]}
	m.mostrar("inicio"); await esp(1.0); await foto("s_inicio"); m.mostrar("desafios"); await esp(.8); await foto("s_hoje")
	m.aba_desafios = "pistas"; m.mostrar("desafios"); await esp(.8); await foto("s_pistas"); m.mostrar("sede"); await esp(.8); await foto("s_sede"); m.mostrar("loja"); await esp(.6); await foto("s_loja")
	m.popup(Telas.Ajustes.new(m)); await esp(.5); await foto("s_ajustes"); m._limpa(); m.mostrar("pilotos"); await esp(.8); await foto("s_pilotos")
	var ids := Dados.PILOTOS.keys(); var r := []; for i in 10: var id: String = ["zero", "beto", "lola"][i % 3] if i > 1 else ids[i]; (r.append({"id": id, "novo": i == 0, "troco": 0}))
	for x in r: if not Jogo.d.pilotos.has(x.id): Jogo.d.pilotos[x.id] = {"e": 1, "c": 1}
	var c := Carreira.Contratado.new(r, m); m.popup(c); c._i = 9; c._prox(); await esp(1.2); await foto("s_resumo"); c.queue_free()
	Carreira.Pilotos.subir_tudo(m); await esp(.8); await foto("s_subiram"); print("seq ", Jogo.d.seq, " semanal ", Jogo.d.semanal.m.size())
## Tela inicial: atalhos com poucos e com todos os avisos, e a coleta do cofre.
func inicio() -> void:
	Jogo.copa_forcada = true; Jogo.d.moedas = 19111; Jogo.d.gemas = 101; Jogo.d.nome = "Kiko Ziko"; Jogo.d.liga = 4; Jogo.d.nemesis = "Zé Relâmpago"; Jogo.d.seq = {"n": 7, "k": Jogo._dias(), "max": 7, "pego": 1}; Jogo.d.cofre_t = Time.get_unix_time_from_system() - 20000
	m.mostrar("inicio"); await esp(1.2); await foto("i_cheio"); m.tela._coletar(); await esp(.42); await foto("i_moedas"); await esp(1.0)
	Jogo.d.nemesis = ""; Jogo.d.liga = 0; Jogo.copa_forcada = false; Jogo.d.seq.n = 0; Jogo.d.moedas = 12345678; Jogo.d.gemas = 987654; Jogo.d.pontos = 5; m.mostrar("inicio"); await esp(1.0); await foto("i_novo")
	m.mostrar("loja"); await esp(.8); await foto("i_loja")
## Barra de baixo com cada aba aberta.
func barra() -> void:
	for q in ["inicio", "loja", "garagem", "pilotos", "carreira", "desafios"]: m.mostrar(q); await esp(1.0); await foto("b_" + q)
func travou() -> void:
	m.popup(Telas.Travou.new(m, "1.10.3 · Android 15 · Modelo\nAdreno (TM) 830 · tela 1440x3200 · nível 3 · baia · 2x false · auto true\nCongelou na etapa: simulação, aos 41 s\n" + "\n".join(range(14).map(func(i): return "%3d s · 58 q/s · uso 612 · livre 3900 · vídeo 140 · nós 560 · nível 3" % (i * 3))))); await esp(.6); await foto("travou")

## Pausa, volta de ligação, prêmio garantido no pódio e o botão Voltar.
func pausa() -> void:
	m.popup(Telas.Perfil.new(m)); await esp(.5); m.janelas.get_child(-1)._le.text = "Teste Um"; m.notification(NOTIFICATION_WM_GO_BACK_REQUEST); await esp(.6); print("nome pelo Voltar: ", Jogo.d.nome == "Teste Um", " janelas ", m.janelas.get_child_count())
	m.forcar_pista = "baia"; m.preparar(); await esp(3.4); m.janelas.get_child(0)._ir(); await esp(3.0); var h: Hud = m.tela
	while h._estado != "corrida": await get_tree().process_frame
	await esp(1.0); await foto("sem_pausa"); m.propagate_notification(NOTIFICATION_APPLICATION_PAUSED); m.propagate_notification(NOTIFICATION_APPLICATION_RESUMED)
	await get_tree().process_frame; var t := h.sim.tempo; await foto("pausa"); print("janela de pausa: ", h._pausa != null and h._pausa.is_inside_tree()); for i in 60: await get_tree().process_frame
	print("parou: ", h.sim.tempo == t and get_tree().paused); h._continuar(); await esp(.5); print("seguiu: ", h.sim.tempo > t)
	var n: int = Jogo.d.corridas; Jogo.d.auto = true; h.sim.auto = true; h.sim.eu.s = h.sim.pista.L * h.sim.voltas - 60.0; for c in h.sim.carros: if not c.jogador: c.s = h.sim.eu.s - 40.0 - c.id * 8.0
	while h._estado != "fim": await get_tree().process_frame
	await esp(.3); m.propagate_notification(NOTIFICATION_APPLICATION_PAUSED); print("prêmio na hora: ", Jogo.d.corridas == n + 1, " pausada ", get_tree().paused); m.propagate_notification(NOTIFICATION_APPLICATION_RESUMED)
	var g := 0
	while h._res == null and g < 3000: g += 1; await get_tree().process_frame
	await esp(1.5); await foto("depois"); print("uma vez só: ", Jogo.d.corridas == n + 1, " pos ", h.sim.eu.colocacao)

func reforco() -> void:
	Jogo.d.liga = 6; Jogo.d.inv = []; Jogo.d.equip = {}; Jogo.d.moedas = 1350
	for i in 5: Jogo.d.equip[Dados.SLOTS[i]] = Jogo.nova_peca([5, 5, 6, 3, 4][i], Dados.SLOTS[i])
	for i in 14: Jogo.d.inv.append(Jogo.nova_peca([1, 2, 2, 3, 3][i % 5]))
	for i in 3: var p: Dictionary = Jogo.d.equip[Dados.SLOTS[i]]; p["r"] = [5, 2, 1][i]; p.v += [5, 2, 1][i]
	Jogo._arrumar(); m.mostrar("garagem"); await esp(1.2); await foto("garagem"); m.popup(Telas.Reforco.new(m)); await esp(.6); await foto("reforco")
	m.janelas.get_child(0)._pe.get_child(1).pressed.emit(); await esp(1.0); await foto("tudo"); m.janelas.get_child(0).fechar(); await esp(.3); await foto("depois")
	m.popup(Telas.Ficha.new(m, Jogo.d.equip[Dados.SLOTS[1]], true)); await esp(.6); await foto("ficha")

func novo12() -> void:
	Jogo.d.liga = 6; m.mostrar("inicio"); await esp(1.0)
	m.popup(Telas.Ajustes.new(m)); await esp(.5); await foto("ajustes"); m.janelas.get_child(0).queue_free(); await esp(.1)
	var j := Telas.Copia.new(m); m.popup(j); await esp(.5); await foto("copia"); j._j = JSON.parse_string(JSON.stringify(Jogo.d)); j._m(); await esp(.5); await foto("copia2"); j.queue_free(); await esp(.1)
	m.popup(Telas.Sobre.new(m)); await esp(.5); await foto("sobre"); m.janelas.get_child(0).queue_free(); await esp(.1)
	var c := Corrida.new(Desenhos.Cartao.pista(Dados.pista("cereja")), Jogo.dados_piloto(), 6, 5); c.auto = true; c.largar(.6)
	while c.tempo < 45.0:
		c.passo(1 / 60.0)
		if not c.oferta.is_empty(): c.escolher(0)
	var g := {"c": c.guardar(), "copa": "", "duelo": {}}
	m.popup(Telas.Retomar.new(m, g)); await esp(.5); await foto("retomar"); m.janelas.get_child(0).queue_free()
	Jogo.d.auto = false; m.retomar(g); await esp(1.6); await foto("voltou"); m._sair("pilotos"); await esp(1.2); await foto("pilotos"); m.popup(Carreira.ChancesP.new(m)); await esp(.5); await foto("chances")
	m.mostrar("desafios"); await esp(.8)
func aulas() -> void:
	Hud.aula_teste = true; Jogo.d.auto = false; Jogo.d.vel2 = false; m.forcar_pista = "campo"; m.preparar(); await esp(3.4); m.janelas.get_child(0)._ir()
	var n := 0; var h: Hud
	for i in 900:
		await esp(.1); h = m.tela as Hud
		if h == null: continue
		if h._lic and h._lic_t > .7: n += 1; await foto("aula%d" % n); h._lic.get_child(-1).get_child(1).pressed.emit()
		elif h._estado == "cartas" and not h._lic and n > 1: h._pegar(0)
		if not h.sim.radio.is_empty(): h.sim.responder(false, true)
		if h.sim.largou and h.sim.eu.pneu > .6 and h.sim.tempo > 14.0: h.sim.eu.pneu = .5; h.sim.eu.modo = 2
		if n >= 6: break
	print("aulas ", n)
## Fotos para a página da loja: telas.tscn -- <pasta> vitrine_loja <pista> <segundo ou cartas ou menus>
func vitrine_loja() -> void:
	var a := OS.get_cmdline_user_args(); Jogo.d.liga = 22; Jogo.d.nome = "Você"; Jogo.d.auto = false; Jogo.d.nemesis = ""; Jogo.d.corridas = 60; Jogo.d.recordes = {"baia": 30.5}
	for s in Dados.SLOTS: Jogo.d.equip[s] = Jogo.nova_peca([9, 8, 9, 8, 9][Dados.SLOTS.find(s)], s); Jogo.d.equip[s].r = [5, 2, 3, 4, 1][Dados.SLOTS.find(s)]; Jogo.d.equip[s].v += Jogo.d.equip[s].r
	if a[3] == "menus":
		Jogo.d.inv = []
		for i in 13: Jogo.d.inv.append(Jogo.nova_peca([8, 8, 7, 7, 6, 6, 6, 5, 5, 4, 4, 3, 2][i]))
		for k in Dados.PILOTOS.keys().slice(0, 10): Jogo.d.pilotos[k] = {"e": 2 + hash(k) % 3, "c": 1}
		Jogo._arrumar(); m.mostrar("garagem"); await esp(1.4); await foto("garagem"); m.mostrar("pilotos"); await esp(1.0); await foto("pilotos"); m.mostrar("carreira"); await esp(1.2); await foto("carreira"); return
	m.forcar_pista = a[2]; m.preparar(); await esp(3.4); m.janelas.get_child(0).sim.sc_volta = 0; m.janelas.get_child(0)._ir()
	while not m.tela is Hud: await esp(.1)
	var h: Hud = m.tela; h.sim.usa_radio = false; h.sim.chuva_ini = 999.0; h.sim.chuva = 0.0
	var empurra := {"campo": 45.0, "lua": 14.0, "vulcao": 14.0, "porto": 45.0, "cereja": 30.0}
	var foi := false
	for i in 4000:
		await esp(.05)
		if h.sim.largou and not foi and h.sim.tempo > 2.0: foi = true; h.sim.eu.s += empurra.get(a[2], 0.0)   # briga pela frente, para a foto
		if h._estado == "cartas":
			if a[3] == "cartas" and h.sim.eu.portao >= 2: await esp(.4); await foto("cartas"); return
			h._pegar(0)
		if a[3] != "cartas" and h._estado == "corrida" and h.sim.tempo > float(a[3]):
			h._modo(2)
			var perto := h.sim.carros.filter(func(c): return not c.jogador and c.s - h.sim.eu.s > 5.0 and c.s - h.sim.eu.s < 30.0).size()
			if perto >= 2 or h.sim.tempo > float(a[3]) + 9.0: await foto("corrida_" + a[2]); return
