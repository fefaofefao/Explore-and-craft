extends Node
## Mede se algum elemento passa da largura da tela, em vários momentos da carreira. Uso: tools/cabe.sh
var ruins := 0
func _mede(m, onde: String) -> void:
	for i in 6: await get_tree().process_frame
	var w: float = m.ui.get_viewport().get_visible_rect().size.x
	var vistos := {}
	for raiz in [m.tela, m.janelas]:
		for c in raiz.find_children("*", "Control", true, false):
			if not c.is_visible_in_tree() or c.size.x < 2 or _cortado(c, raiz) or absf(c.get_global_transform().get_rotation()) > .001 or c.scale.x != 1.0: continue
			if not (c is Button or c is Label or c is TextureRect or c is BoxContainer): continue
			var x0: float = c.global_position.x; var x1: float = x0 + c.size.x
			if x0 < -2.0 or x1 > w + 2.0:
				var t: String = c.text if c is Label else (c.get_node("H/L").text if c.has_node("H/L") else c.get_class())
				if vistos.has(t): continue
				vistos[t] = 1; ruins += 1; print("PASSA  %s: \"%s\" de %d a %d (tela %d)" % [onde, t, x0, x1, w])
func _cortado(c: Control, raiz: Node) -> bool: # dentro de algo que corta de propósito (carrossel, roleta) ou enfeite de fundo
	var p := c.get_parent()
	while p != null and p != raiz:
		if p is Control and p.clip_contents and not (p is ScrollContainer and p.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED): return true
		p = p.get_parent()
	return false
func _ready() -> void:
	seed(3); Jogo.sem_salvar = true; Jogo.d = Jogo.novo(); for i in 3: Jogo._nova_missao()
	var m = load("res://src/main.tscn").instantiate(); add_child(m); for i in 30: await get_tree().process_frame
	var a := OS.get_cmdline_user_args(); var ests := [[0, 0, 1], [2, 19990, 9], [14, 987654, 17], [27, 12345678, 60]]
	if a.size() > 0: ests = [ests[int(a[0])]]
	for est in ests:
		Jogo.d.liga = est[0]; Jogo.d.moedas = est[1]; Jogo.d.gemas = est[1] / 7; Jogo.d.sort_nv = est[2]; Jogo.d.inv = []; Jogo.d.visto = ["inicio", "oficina", "desafios", "sede", "n160", "n170", "n1100"]; Jogo.d.seq = {"n": 28, "k": Jogo._dias(), "max": 88, "pego": 5}; Jogo.d.semanal = {"k": -1, "m": {}, "bau": false}; Jogo.d.nemesis = "Zé Relâmpago" if est[0] else ""; Jogo.d.corridas = est[0] * 40; for k in Dados.CONQUISTAS: Jogo.d.conq[k] = mini(est[0] / 5, 3)
		Jogo.d.titulo = "nemesis:2" if est[0] else ""; Jogo.d.vitorias = est[0] * 15; Jogo.d.nome = "WWWWWWWWWWWWWW" if est[0] else "Piloto Zero"
		var te := Dados.fusao_teto(est[0])
		if est[0]: for s in Dados.SLOTS: Jogo.d.equip[s] = Jogo.nova_peca(te, s); for i in 3: Jogo.d.inv.append(Jogo.nova_peca(maxi(1, te - i), s)); Jogo.d.inv.append(Jogo.nova_peca(maxi(1, te - i), s))
		for t in ["inicio", "garagem", "loja", "passe", "pilotos", "carreira", "desafios", "sede"]:
			m.mostrar(t); for i in 14: await get_tree().process_frame
			for j in m.janelas.get_children(): j.queue_free()
			await _mede(m, "%s liga %d" % [t, est[0]])
			if t == "garagem":
				m.tela.filtro = "pneus"; Jogo.d.ordem = "tipo"; m.tela._zera(); await _mede(m, "garagem por tipo liga %d" % est[0]); m.tela.filtro = ""
				var js := [func(): return Telas.Conjuntos.new(m), func(): return Telas.Reforco.new(m), func(): return Telas.Copia.new(m), func(): return Telas.Sobre.new(m), func(): return Telas.Ajustes.new(m), func(): return Carreira.ChancesP.new(m), func(): return Telas.Chances.new(m), func(): Telas.Perfil.aba = "rosto"; return Telas.Perfil.new(m), func(): Telas.Perfil.aba = "titulo"; return Telas.Perfil.new(m), func(): Telas.Perfil.aba = "num"; return Telas.Perfil.new(m), func(): return Telas.Ajustes.new(m), func(): return Telas.Pinturas.new(m)]
				if est[0]: js.append_array([func(): return Telas.Ficha.new(m, Jogo.d.inv[-1], false), func(): return Telas.Fusao.new(m), func(): return Telas.Fusao.new(m, Jogo.pares()[0]), func(): return Telas.FusaoTudo.new(m)])
				for k in js.size():
					m.popup(js[k].call()); for i in 40: await get_tree().process_frame
					await _mede(m, "janela %d liga %d" % [k, est[0]]); for j in m.janelas.get_children(): j.queue_free()
		for ab in ["copa", "metas", "pistas", "rivais"]:
			m.aba_desafios = ab; m.mostrar("desafios"); for i in 14: await get_tree().process_frame
			await _mede(m, "desafios %s liga %d" % [ab, est[0]])
		m.aba_desafios = "hoje"; Jogo.d.moedas = 99999; var ls := []; var ids := Dados.PILOTOS.keys()
		for i in 10: Jogo.d.pilotos[ids[i]] = {"e": 1 + i % 5, "c": 18}; ls.append({"id": ids[i], "novo": i == 0, "troco": 100 if i % 5 == 4 else 0})
		m.mostrar("pilotos"); for i in 14: await get_tree().process_frame
		await _mede(m, "pilotos com lote liga %d" % est[0]); var cr := Carreira.Contratado.new(ls, m); m.popup(cr); cr._i = 9; cr._prox(); for i in 60: await get_tree().process_frame
		await _mede(m, "resumo liga %d" % est[0]); cr.queue_free(); Carreira.Pilotos.subir_tudo(m); for i in 60: await get_tree().process_frame
		await _mede(m, "subiram liga %d" % est[0]); for j in m.janelas.get_children(): j.queue_free()
		for cp in ["", "noite"]:
			var pre := Telas.Preparar.new(m, cp); m.popup(pre); if cp == "": pre._pronto()
			for i in 20: await get_tree().process_frame
			await _mede(m, "preparar %s liga %d" % [cp, est[0]]); pre.queue_free()
	print("TUDO CABE" if ruins == 0 else "%d PASSAM" % ruins); get_tree().quit()
