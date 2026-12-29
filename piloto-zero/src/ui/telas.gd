class_name Telas
## Telas fora da corrida: início, garagem, loja, passe, ajustes e preparação da corrida.

class Base extends Control:
	const NAV := [["loja", "Loja", "loja"], ["garagem", "Garagem", "chave"], ["inicio", "Corrida", "bandeira"], ["pilotos", "Pilotos", "piloto"], ["carreira", "Carreira", "rota"]]
	const NAV_ALT := 118.0
	var m            # Main
	var topo := 0.0
	func _init(main) -> void:
		m = main; topo = m.margem; set_anchors_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	func barra_topo() -> void:
		var h := UI.hb(9); h.set_anchors_preset(PRESET_TOP_WIDE); h.offset_left = 14; h.offset_right = -14; h.offset_top = topo + 4; add_child(h)
		var eq: Dictionary = Dados.EQUIPES[Jogo.d.equipe]
		# placa do piloto: retrato saltando da placa, nome e título
		var pl := Control.new(); pl.custom_minimum_size.y = 76; pl.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(pl)
		var fp := Panel.new(); fp.add_theme_stylebox_override("panel", _placa_topo()); fp.set_anchors_preset(PRESET_FULL_RECT); fp.offset_left = 30; fp.offset_top = 8; fp.offset_bottom = -8; fp.mouse_filter = MOUSE_FILTER_IGNORE; pl.add_child(fp)
		var ft := UI.quadro(Jogo.rosto(), Jogo.rosto_cor(), 76, 20); ft.size = Vector2(76, 76); pl.add_child(ft)
		pl.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == 1: Som.toca("clique", -6); m.popup(Perfil.new(m)))
		var vn := UI.vb(-7); vn.set_anchors_preset(PRESET_FULL_RECT); vn.offset_left = 84; vn.offset_right = -10; vn.alignment = BoxContainer.ALIGNMENT_CENTER; pl.add_child(vn)
		for q in [[Jogo.d.nome, 25, UI.TXT], [Jogo.titulo_nome() if Jogo.d.titulo != "" else eq.nome, 20, [UI.LIMA, UI.LIMA, Color("dcb0ff"), UI.OURO][Jogo.titulo_nivel()]]]:
			var l := UI.rot(q[0], q[1], q[2], UI.F_FOR); l.clip_text = true; l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; vn.add_child(l)
		# moedas e gemas: placa escura, objeto 3D na ponta e o + verde
		for t in ["moedas", "gemas"]:
			var b := Button.new(); b.set_meta("saldo", t); b.size_flags_vertical = SIZE_SHRINK_CENTER; b.custom_minimum_size = Vector2(0, 60); for k in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(k, StyleBoxEmpty.new())
			var fb := Panel.new(); fb.add_theme_stylebox_override("panel", _placa_topo()); fb.set_anchors_preset(PRESET_FULL_RECT); fb.offset_left = 16; fb.offset_top = 4; fb.offset_bottom = -4; fb.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(fb)
			var im := UI.item("moeda" if t == "moedas" else "gema", 58); im.position = Vector2(-4, 1); im.size = Vector2(58, 58); b.add_child(im)
			var l := UI.rot(UI.num(Jogo.d[t]), 27, UI.TXT, UI.F_NUM, 1); l.set_anchors_preset(PRESET_FULL_RECT); l.offset_left = 54; l.offset_right = -48 if Dados.MODO_TESTE else -14; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; b.add_child(l)
			if Dados.MODO_TESTE:
				var pm := Panel.new(); var em := UI.est(UI.LIMA, Color("7fb800"), 11, UI.TINTA, 3); em.labio = 4; pm.add_theme_stylebox_override("panel", em); pm.set_anchors_preset(PRESET_CENTER_RIGHT); pm.offset_left = -45; pm.offset_right = -8; pm.offset_top = -19; pm.offset_bottom = 19; pm.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(pm)
				var ip := UI.icone("mais", 25, UI.TINTA); ip.position = Vector2(6, 4); ip.size = Vector2(25, 25); pm.add_child(ip); b.pressed.connect(func(): Som.toca("clique", -6); UI._aperta(b); m.gratis(t))
			var larga := func(): b.custom_minimum_size.x = maxf(132.0, l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x + (110 if Dados.MODO_TESTE else 72))
			h.add_child(b); larga.call(); var ant := [Jogo.d[t]]
			var at := func():
				if ant[0] == Jogo.d[t]: return
				var tw := l.create_tween(); tw.tween_method(func(x): l.text = UI.num(int(x)); larga.call(), float(ant[0]), float(Jogo.d[t]), .4); ant[0] = Jogo.d[t]
				im.pivot_offset = Vector2(29, 29); var ti := im.create_tween(); ti.tween_property(im, "scale", Vector2(1.25, 1.25), .1); ti.tween_property(im, "scale", Vector2.ONE, .3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			Jogo.mudou.connect(at); l.tree_exiting.connect(func(): if Jogo.mudou.is_connected(at): Jogo.mudou.disconnect(at))
		var c := Button.new(); c.custom_minimum_size = Vector2(60, 60); c.size_flags_vertical = SIZE_SHRINK_CENTER; c.add_theme_stylebox_override("focus", StyleBoxEmpty.new()); for k in ["normal", "hover", "pressed"]: c.add_theme_stylebox_override(k, _placa_topo())
		var ie := UI.item("engrenagem", 52); ie.position = Vector2(4, 4); ie.size = Vector2(52, 52); c.add_child(ie); c.pressed.connect(func(): Som.toca("clique", -6); UI._aperta(c); m.popup(Ajustes.new(m))); h.add_child(c)
	static func _placa_topo() -> StyleBox:
		var e := UI.est(Color("4a3478"), Color("241640"), 17, UI.TINTA, 4); e.sombra = Vector2(2, 5); return e
	func titulo(t: String, cor := UI.LIMA, sub := "") -> void:
		var h := UI.hb(12); h.position = Vector2(18, topo + 88); add_child(h)
		var s := UI.selo(t, cor, 44, UI.TINTA, UI.F_GRA); h.add_child(s); s.rotation = -.02
		if sub != "": var l := UI.sombra(UI.rot(sub, 24, UI.TXT, UI.F_FOR), 8); l.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(l)
	## Barra fixa de baixo: as cinco áreas do jogo, sempre no mesmo lugar.
	func barra_nav(atual: String) -> void:
		var p := Panel.new(); p.add_theme_stylebox_override("panel", UI.est(Color("4a3478"), Color("1d1136"), 0, UI.TINTA, 0)); p.set_anchors_preset(PRESET_BOTTOM_WIDE); p.offset_top = -NAV_ALT; add_child(p); p.move_to_front.call_deferred()   # a aba aberta sobe por cima do conteúdo
		for q in [[0, 5, UI.TINTA], [5, 8, Color("7a5cb8")]]:   # contorno e fio de luz no alto da barra
			var f := ColorRect.new(); f.color = q[2]; f.set_anchors_preset(PRESET_TOP_WIDE); f.offset_top = q[0]; f.offset_bottom = q[1]; f.mouse_filter = MOUSE_FILTER_IGNORE; p.add_child(f)
		var h := UI.hb(0); h.set_anchors_preset(PRESET_FULL_RECT); h.offset_left = 6; h.offset_right = -6; p.add_child(h)
		var antes := ""
		for q in NAV:
			var on: bool = q[0] == atual
			var b := Button.new(); b.size_flags_horizontal = SIZE_EXPAND_FILL; b.size_flags_stretch_ratio = 1.3 if on else 1.0; b.size_flags_vertical = SIZE_EXPAND_FILL
			for k in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(k, StyleBoxEmpty.new())
			if on:   # aba aberta: placa lima que sobe da barra
				var fd := Panel.new(); var e := UI.est(Color("dcff6a"), Color("a4e000"), 22, UI.TINTA, 5); e.reticula = Color("8fc800"); e.topo = .6; fd.add_theme_stylebox_override("panel", e); fd.set_anchors_preset(PRESET_FULL_RECT); fd.offset_top = -10; fd.offset_bottom = -8; fd.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(fd)
			elif antes != "" and antes != atual:   # risco entre abas fechadas
				var r := ColorRect.new(); r.color = Color("5f4892", .7); r.position = Vector2(-1, 30); r.size = Vector2(2, 62); r.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(r)
			var tam := 98.0 if on else 74.0; var im := UI.item("nav_" + ("corrida" if q[0] == "inicio" else q[0]), tam); im.set_anchors_preset(PRESET_CENTER_TOP); im.offset_left = -tam * .5; im.offset_right = tam * .5; im.offset_top = -27 if on else 9; im.offset_bottom = im.offset_top + tam; im.pivot_offset = Vector2(tam * .5, tam * .8); b.add_child(im)
			var l := UI.sombra(UI.rot(q[1], 26, UI.TXT, UI.F_GRA, 1), 13) if on else UI.rot(q[1], 22, UI.TXT2, UI.F_FOR, 1); l.set_anchors_preset(PRESET_BOTTOM_WIDE); l.offset_top = -52 if on else -38; l.offset_bottom = -14 if on else -8; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; b.add_child(l)
			b.button_down.connect(func(): if not on: im.create_tween().tween_property(im, "scale", Vector2(.88, .88), .06))
			b.button_up.connect(func(): if not on: im.create_tween().tween_property(im, "scale", Vector2.ONE, .15))
			b.pressed.connect(func():
				if on: return
				Som.toca("clique", -6); m.mostrar(q[0]))
			h.add_child(b); antes = q[0]
			if on: im.scale = Vector2(.7, .7); im.create_tween().tween_property(im, "scale", Vector2.ONE, .32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			elif avisa(q[0]): UI.conta(b, Jogo.d.fichas if q[0] == "pilotos" else 0, 6.0); (b.get_child(-1) as Control).offset_right = -14
	static func avisa(n: String) -> bool:
		match n:
			"garagem":
				if Jogo.pode_fundir() or Jogo.pode_reforcar(): return true
				for p in Jogo.d.inv:
					if not Jogo.d.equip.has(p.slot) or p.v > Jogo.d.equip[p.slot].v: return true
			"pilotos":
				if Jogo.d.fichas > 0: return true
				for k in Jogo.d.pilotos:
					if Jogo.pode_estrela(k) and Jogo.d.moedas >= Dados.ESTRELA_MOEDAS[Jogo.d.pilotos[k].e - 1]: return true
			"carreira": return Jogo.d.rota_vista < Jogo.d.liga
		return false

# ================= INÍCIO =================
class Inicio extends Base:
	var _cofre: UI.Atalho
	var _t := 0.0
	func _ready() -> void:
		barra_topo()
		var lg := UI.emblema("logo", 0); lg.set_anchors_preset(PRESET_CENTER_TOP); lg.offset_left = -205; lg.offset_right = 205; lg.offset_top = topo + 84; lg.offset_bottom = topo + 278; add_child(lg)
		var le := UI.vb(12); le.position = Vector2(16, topo + 100); add_child(le)
		_cofre = UI.Atalho.new("Cofre", UI.item("cofre", 92), Color("3a7bff"), _coletar, Jogo.cofre() >= Jogo.cofre_max() * .5); le.add_child(_cofre)
		if Dados.MODO_TESTE: le.add_child(UI.Atalho.new("Ganhar", UI.item("presente", 92), Color("ffb51f"), func(): m.gratis("tudo")).estado("Grátis", UI.LIMA))
		var nd := Jogo.desafios_pendentes(); var bd := UI.Atalho.new("Desafios", UI.item("alvo", 92), Color("8fd420"), func(): m.mostrar("desafios"), nd > 0); le.add_child(bd)
		if nd > 0: UI.conta(bd, nd, 2)
		var sq := Jogo.seq_viva()
		if sq > 0: var hj: bool = Jogo.d.seq.k == Jogo._dias(); bd.estado("%d dia%s" % [sq, "" if sq == 1 else "s"] if hj else "Corra hoje", UI.TXT, UI.icone("fogo", 20, Color("ff8a1f") if hj else Color("9a88b8")))
		var ld := UI.vb(12); ld.set_anchors_preset(PRESET_TOP_RIGHT); ld.grow_horizontal = GROW_DIRECTION_BEGIN; ld.offset_right = -18; ld.offset_left = -18; ld.offset_top = topo + 100; add_child(ld)
		var n := Jogo.passe_pendente(); var bp := UI.Atalho.new("Passe", UI.item("passe", 92), Color("ff5c9a"), func(): m.mostrar("passe"), n > 0).estado("Nível %d" % Jogo.passe_nivel()); ld.add_child(bp); if n > 0: UI.conta(bp, n, 2)
		if Jogo.d.liga > 0:
			var ns := Jogo.projetos_livres(); var av: bool = ns > 0 and Jogo.sede_avisa(); var bs := UI.Atalho.new("Sede", UI.item("sede", 92), Color("14b8a6"), func(): m.mostrar("sede"), av).estado("%d ponto%s" % [ns, "" if ns == 1 else "s"] if ns > 0 else ""); ld.add_child(bs); if av: UI.conta(bs, ns, 2)
		if Jogo.copa_aberta(): ld.add_child(UI.Atalho.new("Copa", UI.item("trofeu", 92), Color("7a4bff"), func(): m.aba_desafios = "copa"; m.mostrar("desafios")).estado("até domingo", UI.OURO))
		if Jogo.d.nemesis != "":
			var qn := UI.foto(Dados.rival(Jogo.d.nemesis).foto, 92); ld.add_child(UI.Atalho.new("Nêmesis", qn, Color("ff4b4b"), func(): m.aba_desafios = "rivais"; m.mostrar("desafios")).estado(Jogo.d.nemesis, Color("ffb3ae")))
		# parte de baixo
		var vb := UI.vb(12); vb.set_anchors_preset(PRESET_BOTTOM_WIDE); vb.offset_left = 16; vb.offset_right = -22; vb.offset_bottom = -NAV_ALT - 16; vb.grow_vertical = GROW_DIRECTION_BEGIN; add_child(vb)
		vb.add_child(_equipe()); vb.add_child(_carreira())
		var fin: bool = Jogo.d.final
		var bc := UI.botao("DISPUTAR A FINAL" if fin else "CORRER!", "coral" if fin else "lima", func(): m.preparar(), "bandeira", 52, 124); vb.add_child(bc); UI.pulsa(bc, 1.015, .8)
		barra_nav("inicio"); _pinta_cofre()
	func _toque(p: Control, f: Callable) -> void:
		p.mouse_filter = MOUSE_FILTER_STOP
		p.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == 1: Som.toca("clique", -6); f.call())
	func _equipe() -> Control:
		var id: String = Jogo.d.equipe; var eq: Dictionary = Dados.EQUIPES[id]; var ha: bool = Jogo.d.proposta
		var p := UI.painel(UI.papel(UI.OURO if ha else UI.PAPEL, 18, 6, false), 12, 8); _toque(p, func(): m.popup(Carreira.Propostas.new(m)))
		var h := UI.hb(12); p.add_child(h); h.add_child(UI.emblema("eq_" + id, 66)); var v := UI.vb(-4); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(v)
		if ha:
			v.add_child(UI.rot("Chegou proposta de equipe!", 28, UI.INK, UI.F_FOR)); v.add_child(UI.rot("Toque para escolher onde correr", 22, UI.INK, UI.F_TXT))
		elif id == "pai":
			v.add_child(UI.rot(eq.nome, 27, UI.INK, UI.F_FOR)); v.add_child(UI.rot("Sem salário: seu pai banca a equipe" if Jogo.d.liga >= 2 else "Propostas a partir de %s" % Dados.liga_nome(2), 22, UI.INK2))
		else:
			v.add_child(UI.rot(eq.nome, 27, UI.INK, UI.F_FOR)); v.add_child(UI.rot("Meta: top %d vale +%d · faltam %d corridas" % [eq.meta, eq.bonus, Jogo.d.contrato.r], 22, UI.INK2))
			var hs := UI.hb(4); h.add_child(hs); hs.add_child(UI.rot("+%d" % Jogo.salario_atual(), 32, UI.INK, UI.F_NUM)); hs.add_child(UI.icone("moeda", 34))
		return p
	func _carreira() -> Control:
		var li: int = Jogo.d.liga; var inf: Dictionary = Dados.LIGA_INFO[Dados.liga_idx(li)]
		var p := UI.painel(UI.papel(UI.PAPEL, 22, 7), 14, 10); _toque(p, func(): m.mostrar("carreira"))
		var h := UI.hb(12); p.add_child(h)
		var em0 := UI.liga(li, 0); em0.custom_minimum_size = Vector2(142, 118); var cxe := Control.new(); cxe.custom_minimum_size = Vector2(142, 118); cxe.mouse_filter = MOUSE_FILTER_IGNORE; em0.position = Vector2(-14, -34); em0.size = Vector2(170, 170); cxe.add_child(em0); h.add_child(cxe)
		var v := UI.vb(4); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(v)
		v.add_child(UI.rot(inf.titulo.to_upper(), 22, UI.INK2, UI.F_FOR)); v.add_child(UI.rot(Dados.liga_nome(li), 38, UI.INK, UI.F_GRA))
		if Jogo.d.final:
			v.add_child(UI.rot("Vença %s para subir!" % inf.chefe, 25, UI.CORAL, UI.F_FOR)); h.add_child(UI.quadro(Dados.rival(inf.chefe).foto, UI.CORAL, 104))
		else:
			var b := Desenhos.Barra.new(24); b.v = Jogo.d.pontos / 40.0; b.cor = UI.LIMA; v.add_child(b)
			v.add_child(UI.rot(("%d de 40 pontos" % Jogo.d.pontos) + ("  ·  Lendas %d/12" % Jogo.duelos_feitos(3) if li >= 25 else ""), 22, UI.INK2, UI.F_FOR))
			var pr := Dados.premio_liga(li + 1); var vx := UI.vb(0); h.add_child(vx); vx.size_flags_vertical = SIZE_SHRINK_CENTER; vx.add_child(UI.rot("A SEGUIR", 18, UI.INK2, UI.F_FOR, 1)); var em := UI.liga(li + 1, 84); em.modulate = Color(1, 1, 1, .9); vx.add_child(em)
			vx.add_child(UI.rot("+ficha" if pr.ficha else ("+peça" if pr.peca else "+%d" % pr.moedas), 20, UI.INK, UI.F_FOR, 1))
		return p
	## Moedas saem do cofre e vão até o saldo.
	func _voam() -> void:
		var alvo := find_children("*", "Button", true, false).filter(func(b): return b.get_meta("saldo", "") == "moedas")[0] as Control; var de := _cofre.global_position + Vector2(59, 50); var ate := alvo.global_position + Vector2(25, 30)
		for i in 9:
			var c := UI.item("moeda", 46); c.size = Vector2(46, 46); add_child(c); c.global_position = de - Vector2(23, 23); var meio := de + Vector2(randf_range(0, 190), randf_range(-60, 130))
			var tw := c.create_tween(); tw.tween_interval(i * .035); tw.tween_property(c, "global_position", meio, .24).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); tw.tween_property(c, "global_position", ate - Vector2(23, 23), .34).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); tw.tween_callback(c.queue_free)
	func _pinta_cofre() -> void:
		var q := Jogo.cofre(); _cofre.estado("+%s" % UI.num(q) if q > 0 else "Enchendo", UI.OURO if q > 0 else UI.TXT2)
	func _coletar() -> void:
		var q := Jogo.coletar_cofre()
		if q > 0: Som.toca("moeda"); _voam(); m.toast("+%d moedas do cofre" % q, UI.OURO)
		else: m.toast("O cofre enche sozinho, até com o jogo fechado")
		_pinta_cofre()
	func _process(dt: float) -> void:
		_t += dt
		if _t > 2: _t = 0; _pinta_cofre()

# ================= GARAGEM =================
class Garagem extends Base:
	var of: Oficina
	var chips := {}
	var linhas: Control
	var corpo: VBoxContainer
	var aba := "inv"
	static var filtro := ""
	var _sc: ScrollContainer
	func _ready() -> void:
		of = m.fundo
		var ar := Control.new(); ar.set_anchors_preset(PRESET_FULL_RECT); ar.anchor_bottom = .44; add_child(ar)
		ar.gui_input.connect(func(e):
			if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index == 1): of.segurar(e.pressed)
			elif e is InputEventMouseMotion and e.button_mask & 1: of.arrastar(e.relative.x))
		barra_topo(); titulo("GARAGEM")
		var bp := UI.botao("Pintura", "azul", func(): m.popup(Pinturas.new(m)), "pincel", 25, 62); bp.set_anchors_preset(PRESET_TOP_RIGHT); bp.grow_horizontal = GROW_DIRECTION_BEGIN; bp.offset_top = topo + 92; bp.offset_right = -16; add_child(bp)
		linhas = Control.new(); linhas.set_anchors_preset(PRESET_FULL_RECT); linhas.mouse_filter = MOUSE_FILTER_IGNORE; add_child(linhas); linhas.draw.connect(_fios)
		var fd := Panel.new(); fd.set_anchors_preset(PRESET_FULL_RECT); fd.anchor_top = .425; fd.offset_top = 0; fd.offset_bottom = 60; fd.offset_left = -4; fd.offset_right = 4; fd.add_theme_stylebox_override("panel", UI.papel(UI.PAPEL, 26, 0, false)); add_child(fd)
		corpo = UI.vb(10); corpo.set_anchors_preset(PRESET_FULL_RECT); corpo.anchor_top = .425; corpo.offset_top = 14; corpo.offset_left = 20; corpo.offset_right = -20; corpo.offset_bottom = -NAV_ALT - 24; add_child(corpo); barra_nav("garagem")
		_montar()
	func _montar() -> void:
		for k in chips: chips[k].queue_free()
		chips = {}
		# três fichas de cada lado: o carro fica livre no meio e os fios não se cruzam
		var passo := clampf((get_viewport_rect().size.y * .425 - topo - 176 - 108) * .5, 100.0, 116.0)   # celular mais curto: fichas mais juntas
		for i in 6:
			var sl: String = ["asa_t", "carro", "conj", "motor", "pneus", "asa_d"][i]; var esq := i < 3
			var b := Button.new(); b.anchor_left = 0.0 if esq else 1.0; b.anchor_right = b.anchor_left
			b.offset_left = 14 if esq else -188; b.offset_right = b.offset_left + 174; b.offset_top = topo + 176 + (i % 3) * passo; b.offset_bottom = b.offset_top + 98
			var p = Jogo.d.equip.get(sl); var g: int = p.g if p else 0; var cor: Color = Dados.GRAU_COR[g]
			for k in ["normal", "hover", "pressed"]: var e := UI.est(UI.PAPEL, UI.PAPEL, 14, UI.TINTA, 4); e.sombra = Vector2(3, 5); b.add_theme_stylebox_override(k, e)
			b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
			var v := UI.vb(1); v.set_anchors_preset(PRESET_FULL_RECT); v.offset_left = 10; v.offset_right = -10; v.offset_top = 5; v.offset_bottom = -6; b.add_child(v)
			v.add_child(_corta(UI.rot("Conjuntos" if sl == "conj" else Dados.SLOT_INFO[sl].nome, 20, UI.INK2, UI.F_FOR))); var h := UI.hb(8); v.add_child(h)
			if sl == "conj":
				var mc := Jogo.marcas(); var tem := false
				for k in mc: if mc[k] >= 2: tem = true; var hm := UI.hb(3); h.add_child(hm); hm.add_child(marca(k, 34)); hm.add_child(UI.rot("%d/4" % mini(mc[k], 4), 23, UI.INK, UI.F_NUM))
				if not tem: h.add_child(UI.rot("Nenhum ativo", 21, UI.INK, UI.F_FOR))
				b.pressed.connect(func(): Som.toca("clique", -6); m.popup(Conjuntos.new(m)))
			else:
				h.add_child(_ic(Dados.SLOT_INFO[sl].icone, cor if g else Color("cbbfd6")))
				if p:
					var vv := UI.vb(-8); vv.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(vv); vv.add_child(UI.rot("+%d" % p.v, 29, UI.INK, UI.F_NUM)); vv.add_child(UI.rot("Grau %d" % g, 20, cor.darkened(.35), UI.F_FOR))
					b.pressed.connect(func(): Som.toca("clique", -6); m.popup(Ficha.new(m, p, true)))
					if g >= Dados.REF_MIN: var pi := Desenhos.Pinos.new(Jogo.ref_nivel(p), 10); pi.position = Vector2(150, 22); b.add_child(pi)
				else:
					h.add_child(UI.rot("Vazio", 23, UI.INK2, UI.F_FOR)); b.pressed.connect(func(): m.toast("Sorteie uma peça para este espaço", UI.INK2))
			add_child(b); chips[sl] = b
		var rola := _sc.scroll_vertical if is_instance_valid(_sc) else 0
		for c in corpo.get_children(): corpo.remove_child(c); c.queue_free()
		# nota e as duas ações do dia a dia
		var h1 := UI.hb(10); corpo.add_child(h1)
		var vn := UI.vb(-8); vn.size_flags_horizontal = SIZE_EXPAND_FILL; h1.add_child(vn); var riv := Dados.forca_rivais(Jogo.d.liga)
		vn.add_child(UI.rot(UI.dec(Jogo.nota()), 46, UI.INK, UI.F_GRA)); vn.add_child(_corta(UI.rot("Nota · rivais %s" % UI.dec(riv), 21, Color("168a45") if Jogo.nota() >= riv else Color("d02a3a"), UI.F_FOR)))
		h1.add_child(UI.botao("Melhores", "verde", func():
			var n: int = Jogo.equipar_melhores()
			if n > 0: Som.toca("pistola"); m.toast("%d peças equipadas" % n if n > 1 else "1 peça equipada", UI.VERDE); of.atualizar(); _montar()
			else: m.toast("Você já usa as melhores", UI.INK2), "equipar", 22, 74))
		h1.add_child(UI.botao("Fundir", "roxo" if Jogo.pode_fundir() else "escuro", _fundir, "fundir", 22, 74))
		h1.add_child(UI.botao("Reforçar", "ouro" if Jogo.pode_reforcar() else "escuro", func(): m.popup(Reforco.new(m)), "seta_cima", 22, 74))
		# onde estou olhando
		var ha := UI.hb(8); corpo.add_child(ha)
		for q in [["inv", "Inventário %d/%d" % [Jogo.d.inv.size(), Jogo.d.vagas]], ["dep", "Depósito %d/10" % Jogo.d.dep.size()]]:
			var b := UI.botao(q[1], "tinta" if aba == q[0] else "escuro", func(): aba = q[0]; _zera(), "", 23, 54); b.size_flags_horizontal = SIZE_EXPAND_FILL; ha.add_child(b)
		ha.add_child(UI.botao("Por grau" if Jogo.d.ordem == "grau" else "Por tipo", "escuro", func(): Jogo.d.ordem = "tipo" if Jogo.d.ordem == "grau" else "grau"; Jogo.salvar(); _zera(), "ordenar", 23, 54))
		var todas: Array = Jogo.d[aba]; var hf := UI.hb(7); corpo.add_child(hf)
		for sl in [""] + Dados.SLOTS:
			var n := todas.filter(func(p): return sl == "" or p.slot == sl).size(); var on: bool = filtro == sl
			var b := UI.botao("Todas" if sl == "" else "", "lima" if on else "escuro", func(): filtro = sl; _zera(), "", 23, 56); b.size_flags_horizontal = SIZE_EXPAND_FILL; b.size_flags_stretch_ratio = 1.15 if sl == "" else 1.0
			var hh: HBoxContainer = b.get_node("H"); hh.add_theme_constant_override("separation", 3); hh.offset_left = 4; hh.offset_right = -4
			if sl != "": hh.add_child(UI.icone(Dados.SLOT_INFO[sl].icone, 44)); hh.add_child(UI.rot(str(n), 22, UI.INK if n else Color("b3a3bd"), UI.F_NUM))
			hf.add_child(b)
		_sc = ScrollContainer.new(); _sc.size_flags_vertical = SIZE_EXPAND_FILL; _sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; _sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; corpo.add_child(_sc)
		var vl := UI.vb(9); vl.size_flags_horizontal = SIZE_EXPAND_FILL; vl.mouse_filter = MOUSE_FILTER_PASS; _sc.add_child(vl)
		if Jogo.d.ordem == "tipo" or filtro != "":
			for sl in Dados.SLOTS:
				var l := todas.filter(func(p): return p.slot == sl)
				if (filtro != "" and filtro != sl) or (l.is_empty() and filtro == ""): continue
				var eq = Jogo.d.equip.get(sl); var ht := UI.hb(8); vl.add_child(ht); ht.add_child(UI.rot(Dados.SLOT_INFO[sl].nome, 25, UI.INK, UI.F_GRA)); var fi := ColorRect.new(); fi.color = Color("e0cfb2"); fi.custom_minimum_size.y = 3; fi.size_flags_horizontal = SIZE_EXPAND_FILL; fi.size_flags_vertical = SIZE_SHRINK_CENTER; fi.mouse_filter = MOUSE_FILTER_IGNORE; ht.add_child(fi)
				ht.add_child(UI.rot("no carro: grau %d  +%d" % [eq.g, eq.v] if eq else "nada no carro", 21, UI.INK2, UI.F_FOR))
				if l.is_empty(): var av := UI.rot("Nenhuma peça deste tipo aqui", 23, UI.INK2, UI.F_TXT, 1); av.custom_minimum_size.y = 90; av.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; vl.add_child(av)
				else: vl.add_child(_grade(l, 0))
		else: vl.add_child(_grade(todas, Jogo.d.vagas if aba == "inv" else 10))
		if rola > 0: _rola(rola)
		# sorteio
		var hb := UI.hb(10); corpo.add_child(hb)
		for q in [["Sortear", "lima", 1], ["Sortear 10", "ouro", 10]]:
			var b := UI.custo(UI.botao(q[0], q[1], _sortear.bind(q[2]), "", 30, 86), "moeda", UI.num(Jogo.custo_sorteio() * q[2]), UI.TINTA); b.size_flags_horizontal = SIZE_EXPAND_FILL; b.size_flags_stretch_ratio = 1.0 if q[2] == 1 else 1.2; hb.add_child(b)
		var h4 := UI.hb(12); corpo.add_child(h4); var vx := UI.vb(3); vx.size_flags_horizontal = SIZE_EXPAND_FILL; vx.size_flags_vertical = SIZE_SHRINK_CENTER; h4.add_child(vx)
		var need := Dados.sorteios_para_nivel(Jogo.d.sort_nv); var trav: bool = Jogo.d.sort_nv >= Dados.sorteio_max(Jogo.d.liga)
		var hs := UI.hb(8); vx.add_child(hs); hs.add_child(UI.rot("Sorteio nível %d" % Jogo.sort_nivel(), 22, UI.INK, UI.F_FOR))
		var ls := _corta(UI.rot("máximo por agora: suba na carreira" if trav else "faltam %d sorteios" % (need - Jogo.d.sort_xp), 20, UI.INK2, UI.F_TXT, 2)); ls.size_flags_horizontal = SIZE_EXPAND_FILL; hs.add_child(ls)
		var ba := Desenhos.Barra.new(10); ba.v = 1.0 if trav else float(Jogo.d.sort_xp) / need; ba.cor = UI.OURO; vx.add_child(ba)
		h4.add_child(UI.botao("Chances", "escuro", func(): m.popup(Chances.new(m)), "", 22, 52))
	## Texto que encolhe com reticências em vez de empurrar o resto da tela.
	static func _corta(l: Label) -> Label: l.clip_text = true; l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; return l
	func _zera() -> void: _sc.scroll_vertical = 0; _montar()
	func _rola(y: int) -> void:
		var sc := _sc; await get_tree().process_frame
		if is_instance_valid(sc): sc.scroll_vertical = y
	func _grade(lista: Array, vagas: int) -> GridContainer:
		var g := GridContainer.new(); g.columns = 5; g.size_flags_horizontal = SIZE_EXPAND_FILL; g.mouse_filter = MOUSE_FILTER_PASS; g.add_theme_constant_override("h_separation", 9); g.add_theme_constant_override("v_separation", 9)
		var mais: bool = vagas > 0 and aba == "inv" and Jogo.d.vagas < 40; var n := maxi(vagas, lista.size())
		for i in n + (1 if mais else 0) + (0 if vagas else posmod(-lista.size(), 5)):
			var t: Control
			if i < lista.size():
				var p: Dictionary = lista[i]; t = tile(p); t.pressed.connect(func(): Som.toca("clique", -6); m.popup(Ficha.new(m, p, false)))
			elif mais and i == n:
				t = UI.botao("", "escuro", func():
					if Jogo.mais_vagas(): Som.toca("moeda"); _montar()
					else: Som.toca("erro", -6); m.toast("Gemas insuficientes", UI.CORAL), "", 22, 128); t.get_node("H").queue_free()
				var v := UI.vb(0); v.set_anchors_preset(PRESET_FULL_RECT); v.alignment = BoxContainer.ALIGNMENT_CENTER; t.add_child(v); v.add_child(UI.rot("+5", 34, UI.INK, UI.F_GRA, 1)); v.add_child(UI.rot("espaços", 20, UI.INK2, UI.F_FOR, 1))
				var hg := UI.hb(4, 1); v.add_child(hg); hg.add_child(UI.icone("gema", 26)); hg.add_child(UI.rot(str(Jogo.custo_vagas()), 23, UI.INK, UI.F_NUM))
			elif vagas: t = Panel.new(); t.add_theme_stylebox_override("panel", UI.est(UI.PAPEL2, UI.PAPEL2, 14, Color("d9c5a5"), 3))
			else: t = Control.new()   # completa a fileira, para as peças não esticarem
			t.mouse_filter = MOUSE_FILTER_PASS; t.custom_minimum_size = Vector2(0, 128); t.size_flags_horizontal = SIZE_EXPAND_FILL; g.add_child(t)
		return g
	func _ic(n: String, cor: Color) -> Control:
		var p := UI.painel(UI.est(cor, cor, 11, UI.TINTA, 3), 5, 5); p.mouse_filter = MOUSE_FILTER_IGNORE; p.size_flags_vertical = SIZE_SHRINK_CENTER; p.add_child(UI.icone(n, 44, UI.TINTA)); return p
	func _fios() -> void:
		for s in Dados.SLOTS:
			if not chips.has(s): continue
			var b: Control = chips[s]; var q := of.ponto(s); var esq := b.position.x < size.x * .5
			var a := b.position + Vector2(b.size.x if esq else 0.0, b.size.y * .5); var me := a + Vector2(16 if esq else -16, 0)
			var cor: Color = Dados.GRAU_COR[Jogo.d.equip[s].g if Jogo.d.equip.has(s) else 0]
			linhas.draw_polyline(PackedVector2Array([a, me, q]), UI.TINTA, 7, true); linhas.draw_polyline(PackedVector2Array([a, me, q]), cor, 3, true); linhas.draw_circle(q, 10, UI.TINTA, true, -1, true); linhas.draw_circle(q, 6.5, cor, true, -1, true)
	func _process(_dt: float) -> void: linhas.queue_redraw()
	func _sortear(n: int) -> void:
		if Jogo.inv_cheio(): Som.toca("erro", -6); m.toast("Inventário cheio: funda ou venda peças", UI.CORAL); return
		var r: Array = Jogo.sortear(n)
		if r.is_empty(): Som.toca("erro", -6); m.toast("Moedas insuficientes", UI.CORAL); return
		_montar(); m.popup(Revelar.new(m, r, "Peça nova!" if r.size() == 1 else "%d peças novas" % r.size()))
	## Provador: a peça aparece no carro antes de você decidir.
	func provar(p: Dictionary, loja := -1) -> void:   # loja >= 0: peça da vitrine, ainda não comprada
		of.provar(p); Som.toca("carta", -6)
		var esc := [linhas, corpo] + chips.values(); for c in esc: c.visible = false
		var w := Control.new(); w.set_anchors_preset(PRESET_FULL_RECT); add_child(w); w.mouse_filter = MOUSE_FILTER_STOP; var cor: Color = Dados.GRAU_COR[p.g]; var inf: Dictionary = Dados.SLOT_INFO[p.slot]
		w.gui_input.connect(func(e): if e is InputEventMouseMotion and e.button_mask & 1: of.arrastar(e.relative.x))
		var pn := UI.painel(UI.papel(UI.PAPEL, 24, 8), 22, 18); pn.set_anchors_preset(PRESET_HCENTER_WIDE); pn.anchor_top = .5; pn.anchor_bottom = .5; pn.offset_top = 0; pn.offset_left = 22; pn.offset_right = -28; w.add_child(pn); var v := UI.vb(12); pn.add_child(v)
		var h := UI.hb(16); v.add_child(h); var t := tile(p); t.custom_minimum_size = Vector2(120, 122); t.mouse_filter = MOUSE_FILTER_IGNORE; h.add_child(t); var x := UI.vb(0); x.size_flags_horizontal = SIZE_EXPAND_FILL; x.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(x)
		x.add_child(UI.rot("Provando: " + inf.nome, 30, UI.INK, UI.F_GRA)); x.add_child(UI.rot("Grau %d · %s" % [p.g, Dados.GRAU_NOME[p.g]], 25, cor.darkened(.3), UI.F_FOR))
		var eq = Jogo.d.equip.get(p.slot); var dif: int = p.v - (eq.v if eq else 0); x.add_child(UI.rot("%s %+d com ela" % [inf.attr, dif], 25, Color("168a45") if dif > 0 else (Color("d02a3a") if dif < 0 else UI.INK2), UI.F_FOR))
		if loja >= 0: var pr := UI.rot("Arraste para girar o carro", 21, UI.INK2, UI.F_TXT, 1); v.add_child(pr)
		var sai := func(): of.provar(); w.queue_free(); for c in esc: if is_instance_valid(c): c.visible = true
		var hb := UI.hb(10); v.add_child(hb); var b1 := UI.botao("Voltar", "escuro", sai if loja < 0 else func(): m.mostrar("loja"), "", 30, 92); b1.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(b1)
		if loja >= 0:
			var bc := UI.custo(UI.botao("", "ouro", func():
				var er := Jogo.comprar_vitrine(loja)
				if er != "": Som.toca("erro", -6); m.toast(er, UI.CORAL); return
				Som.toca("moeda"); sai.call(); _montar(); m.popup(Revelar.new(m, [Jogo.d.inv.filter(func(x): return x.uid == p.uid)[0]], "Vitrine do dia")), "", 34, 92), "gema", str(Dados.VITRINE[loja][1]), UI.TINTA, 34); bc.size_flags_horizontal = SIZE_EXPAND_FILL; bc.size_flags_stretch_ratio = 1.5; hb.add_child(bc); UI.pop.call_deferred(pn, 0.0, .9); return
		var b2 := UI.botao("Equipar", "lima", func(): sai.call(); Jogo.equipar(p); Som.toca("pistola"); mudou(), "equipar", 34, 92); b2.size_flags_horizontal = SIZE_EXPAND_FILL; b2.size_flags_stretch_ratio = 1.5; hb.add_child(b2); UI.pop.call_deferred(pn, 0.0, .9)
	func _fundir() -> void:
		if Jogo.pode_fundir(): m.popup(FusaoTudo.new(m)); return
		Som.toca("erro", -6); m.toast("Grau %d é o máximo desta liga. Suba para fundir mais" % Dados.fusao_teto(Jogo.d.liga) if not Jogo.pares().is_empty() else "Nenhum par: precisa de 2 do mesmo tipo e grau", UI.INK2)
	## Medalhinha da marca da peça.
	static func marca(k: String, tam := 34.0) -> Control:
		var i: Dictionary = Dados.MARCAS[k]; var c := Control.new(); c.custom_minimum_size = Vector2(tam, tam); c.size = Vector2(tam, tam); c.mouse_filter = MOUSE_FILTER_IGNORE; c.size_flags_vertical = SIZE_SHRINK_CENTER
		c.draw.connect(func(): c.draw_circle(Vector2(tam, tam) * .5, tam * .5, UI.TINTA, true, -1, true); c.draw_circle(Vector2(tam, tam) * .5, tam * .5 - 3, i.cor, true, -1, true))
		var ic := UI.icone(i.icone, tam * .62, UI.TINTA); ic.position = Vector2(tam, tam) * .19; ic.size = Vector2(tam, tam) * .62; c.add_child(ic); return c
	func mudou() -> void: of.atualizar(); _montar()
	static func tile(p: Dictionary) -> Button:
		var cor: Color = Dados.GRAU_COR[p.g]; var b := Button.new()
		for k in ["normal", "hover", "pressed"]:
			var e := UI.est(cor, cor, 15, UI.TINTA, 4); e.reticula = Color(cor.darkened(.14), 1); e.topo = .5
			if p.g >= 8: e.brilho = UI.LIMA; e.brilho_t = 7
			b.add_theme_stylebox_override(k, e)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var i := UI.icone(Dados.SLOT_INFO[p.slot].icone, 60, UI.TINTA); i.set_anchors_preset(PRESET_CENTER); i.offset_left = -48; i.offset_right = 48; i.offset_top = -54; i.offset_bottom = 38; b.add_child(i)
		var l := UI.sombra(UI.rot(str(p.g), 25, UI.TXT, UI.F_GRA), 9); l.position = Vector2(9, -3); b.add_child(l)
		var v := UI.sombra(UI.rot("+%d" % p.v, 25, UI.TXT, UI.F_NUM, 1), 8); v.set_anchors_preset(PRESET_BOTTOM_WIDE); v.offset_top = -34; v.offset_bottom = -4; b.add_child(v)
		if p.tal != "": var s := UI.icone("estrela", 26, UI.PAPEL); s.set_anchors_preset(PRESET_TOP_RIGHT); s.offset_left = -34; s.offset_right = -10; s.offset_top = 14; s.offset_bottom = 38; b.add_child(s)
		if Jogo.ref_nivel(p) > 0: var pi := Desenhos.Pinos.new(Jogo.ref_nivel(p), 8); pi.set_anchors_preset(PRESET_TOP_RIGHT); pi.offset_left = -23; pi.offset_right = -9; pi.offset_top = 41; pi.offset_bottom = 41 + pi.custom_minimum_size.y; b.add_child(pi)
		var mk := marca(p.mk, 34); mk.set_anchors_preset(PRESET_BOTTOM_LEFT); mk.position = Vector2(6, -40); b.add_child(mk)
		if not Jogo.parceiras(p).is_empty() and not Jogo.no_teto(p):
			var fu := UI.painel(UI.est(UI.LIMA, UI.LIMA, 9, UI.TINTA, 3), 7, 0); fu.add_child(UI.rot("×2", 17, UI.TINTA, UI.F_FOR, 1)); fu.set_anchors_preset(PRESET_CENTER_TOP); fu.grow_horizontal = GROW_DIRECTION_BOTH; fu.offset_left = 0; fu.offset_right = 0; fu.offset_top = 7; fu.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(fu)
		var eq = Jogo.d.equip.get(p.slot)
		if (eq == null or p.v > eq.v) and p in Jogo.d.inv: var s := UI.icone("seta_cima", 24, UI.TINTA); s.set_anchors_preset(PRESET_BOTTOM_RIGHT); s.offset_left = -30; s.offset_right = -8; s.offset_top = -30; s.offset_bottom = -8; b.add_child(s)
		return b

# ================= JANELAS =================
class Janela extends Control:
	var m; var vb: VBoxContainer; var pn: PanelContainer
	func _init(main) -> void:
		m = main; set_anchors_preset(PRESET_FULL_RECT)
	func abrir(t: String, larg := 40.0) -> void:
		var f := ColorRect.new(); f.color = Color(.10, .06, .18, .82); f.set_anchors_preset(PRESET_FULL_RECT); add_child(f)
		f.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: fechar())
		pn = UI.painel(null, 26, 24); pn.set_anchors_preset(PRESET_HCENTER_WIDE); pn.anchor_top = .5; pn.anchor_bottom = .5; pn.offset_left = larg; pn.offset_right = -larg; pn.grow_vertical = GROW_DIRECTION_BOTH; add_child(pn)
		vb = UI.vb(16); pn.add_child(vb)
		var h := UI.hb(10); vb.add_child(h); var l := UI.rot(t, 38, UI.INK, UI.F_GRA); l.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(l)
		var b := UI.botao("", "coral", fechar, "x", 24, 56); b.custom_minimum_size.x = 60; h.add_child(b)
		UI.pop.call_deferred(pn, 0.0, .85)
	func fechar() -> void: queue_free()

## A última corrida não terminou: mostra a caixa-preta para o jogador mandar.
class Travou extends Janela:
	func _init(main, txt: String) -> void:
		super(main); abrir("O jogo travou", 30)
		for q in [["Sua última corrida parou no meio. Seu progresso está salvo e, no Auto, os gráficos começam um nível mais leves hoje.", 25, UI.INK], [txt, 17, UI.INK2]]:
			var l := UI.rot(q[0], q[1], q[2], UI.F_TXT); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; vb.add_child(l)
		vb.add_child(UI.botao("Copiar relatório", "lima", func(): DisplayServer.clipboard_set("PILOTO ZERO\n" + txt); m.toast("Copiado! Agora é só colar na conversa", UI.LIMA), "", 28, 84))

## A corrida que o celular interrompeu.
class Retomar extends Janela:
	func _init(main, g: Dictionary) -> void:
		super(main); abrir("Corrida pela metade", 40); var def: Dictionary = Dados.pista(g.c.pista); var eu: Dictionary = g.c.c[int(g.c.eu)]
		var ca := Desenhos.Cartao.new(def, 8); ca.custom_minimum_size = Vector2(0, 230); vb.add_child(ca)
		vb.add_child(UI.rot(def.nome, 36, UI.INK, UI.F_GRA, 1)); vb.add_child(UI.rot("Você estava em %dº, na volta %d de %d" % [eu.colocacao, clampi(int(maxf(eu.s, 0.0) / Desenhos.Cartao.pista(def).L) + 1, 1, g.c.v.voltas), g.c.v.voltas], 27, UI.INK2, UI.F_FOR, 1))
		vb.add_child(UI.botao("Continuar a corrida", "lima", func(): fechar(); m.retomar(g), "bandeira", 34, 108))
		vb.add_child(UI.botao("Desistir dela", "escuro", func(): Jogo.esquecer_corrida(); fechar(), "", 25, 66))

## Leva o progresso para outro celular num texto, sem conta e sem internet.
class Copia extends Janela:
	var _j := {}
	func _init(main) -> void: super(main); _m()
	func _txt(t: String, tam := 24, cor := UI.INK2) -> void: var l := UI.rot(t, tam, cor, UI.F_FOR); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; vb.add_child(l)
	func _m() -> void:
		for c in get_children(): remove_child(c); c.queue_free()
		abrir("Cópia do progresso", 40)
		if _j.is_empty():
			_txt("Guarde o código numa mensagem para você mesmo. Se trocar de celular ou reinstalar, cole aqui e tudo volta.")
			vb.add_child(UI.botao("Copiar meu código", "lima", func(): DisplayServer.clipboard_set(Jogo.codigo()); Som.toca("moeda"); m.toast("Copiado! Cole numa mensagem e guarde", UI.LIMA), "", 30, 92))
			vb.add_child(UI.botao("Colar um código", "azul", func():
				_j = Jogo.ler_codigo(DisplayServer.clipboard_get())
				if _j.is_empty(): Som.toca("erro", -6); m.toast("Copie o código inteiro e tente de novo", UI.CORAL); return
				_m(), "", 30, 92))
			_txt("O código vale para o momento em que foi copiado. Copie outro de vez em quando.", 21); return
		_txt("O progresso deste celular vai ser trocado:", 26, UI.INK)
		for q in [["Agora", Jogo.d], ["No código", _j]]:
			var p := UI.painel(UI.est(UI.PAPEL2, UI.PAPEL2, 16, UI.TINTA, 3), 16, 10); vb.add_child(p); var v := UI.vb(0); p.add_child(v); v.add_child(UI.rot("%s: %s" % [q[0], str(q[1].get("nome", "")).left(14)], 27, UI.INK, UI.F_GRA))
			v.add_child(UI.rot("%s  ·  %d corridas  ·  %s moedas" % [Dados.liga_nome(int(q[1].get("liga", 0))), int(q[1].get("corridas", 0)), UI.num(int(q[1].moedas))], 23, UI.INK2, UI.F_FOR))
		vb.add_child(UI.botao("Trocar pelo do código", "coral", func(): Jogo.importar(_j); Som.toca("vitoria", -4); fechar(); m.toast("Progresso recuperado!", UI.LIMA); m.recomecar(), "", 29, 92)); vb.add_child(UI.botao("Cancelar", "escuro", fechar, "", 25, 66))

class Sobre extends Janela:
	func _init(main) -> void:
		super(main); abrir("Sobre", 30); vb.add_child(UI.rot("Piloto Zero " + str(ProjectSettings.get_setting("application/config/version")), 28, UI.INK, UI.F_FOR))
		var sc := ScrollContainer.new(); sc.custom_minimum_size.y = 760; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; vb.add_child(sc)
		var l := UI.rot("O jogo funciona sem internet e não coleta dados: o progresso fica neste celular e, se você usa o backup do Android, na sua própria conta.\n\nPilotos, equipes e marcas são inventados.\n\nFeito com Godot Engine. Fontes sob a licença SIL Open Font License 1.1.\n\n" + Engine.get_license_text().replace("\n\n", "¶").replace("\n", " ").replace("¶", "\n\n") + "\n\nComponentes de terceiros do motor:\n" + "\n".join(Engine.get_copyright_info().map(func(q): return "%s: %s (%s)" % [q.name, ", ".join(q.parts[0].copyright), q.parts[0].license])), 20, UI.INK2, UI.F_TXT); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.size_flags_horizontal = SIZE_EXPAND_FILL; sc.add_child(l)

## Quem você é: um cartão que já mostra a escolha, e três abas (rosto, título, números).
class Perfil extends Janela:
	const ALT := 640.0
	static var aba := "rosto"
	var _le: LineEdit; var _av: Label; var _y := 0; var _sc: ScrollContainer
	func _init(main) -> void: super(main); _m()
	func _nome() -> void:
		if not is_instance_valid(_le) or _le.text == Jogo.d.nome: return
		var er := Jogo.batizar(_le.text); _av.text = er if er != "" else "Nome salvo!"; _av.add_theme_color_override("font_color", Color("ffb3b3") if er != "" else UI.LIMA)
		if er != "": _le.text = Jogo.d.nome
	func _troca() -> void: _nome(); _y = _sc.scroll_vertical; Jogo.salvar(); _m()
	func _m() -> void:
		var antes := get_child_count() > 0
		for c in get_children(): remove_child(c); c.queue_free()
		abrir("Seu piloto", 30); var d: Dictionary = Jogo.d; var eq: Dictionary = Dados.EQUIPES[d.equipe]
		if antes: pn.scale = Vector2.ONE
		# cartão
		var ca := Panel.new(); var cor := Jogo.rosto_cor(); var e := UI.est(cor, cor.darkened(.22), 20, UI.TINTA, 5); e.reticula = Color(cor.darkened(.2), 1); ca.add_theme_stylebox_override("panel", e); ca.custom_minimum_size.y = 226; ca.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW; vb.add_child(ca)
		var ft := UI.foto(Jogo.rosto(), 236); ft.position = Vector2(2, -6); ft.size = Vector2(236, 236); ca.add_child(ft)
		var v := UI.vb(9); v.set_anchors_preset(PRESET_FULL_RECT); v.offset_left = 244; v.offset_right = -18; v.offset_top = 14; v.offset_bottom = -12; v.alignment = BoxContainer.ALIGNMENT_CENTER; ca.add_child(v)
		_le = LineEdit.new(); _le.text = d.nome; _le.max_length = 14; _le.custom_minimum_size.y = 68; _le.add_theme_font_override("font", UI.F_GRA); _le.add_theme_font_size_override("font_size", 34); _le.add_theme_color_override("font_color", UI.INK); _le.add_theme_color_override("caret_color", UI.INK); _le.select_all_on_focus = true
		for k in ["normal", "focus"]: var es := UI.est(Color.WHITE, Color.WHITE, 12, UI.TINTA if k == "normal" else UI.AZUL, 4); es.margens(14, 6); _le.add_theme_stylebox_override(k, es)
		v.add_child(_le); _av = UI.sombra(UI.rot("Toque no nome para mudar", 20, UI.TXT, UI.F_FOR), 8); v.add_child(_av)
		_le.text_submitted.connect(func(_t): _nome()); _le.focus_exited.connect(_nome)
		var nv := Jogo.titulo_nivel(); var tt := UI.placa(Jogo.titulo_nome() if nv else eq.nome, nv, 26); tt.size_flags_horizontal = SIZE_SHRINK_BEGIN; v.add_child(tt)
		var lg := UI.sombra(UI.rot("%s · %s" % [Dados.liga_nome(d.liga), eq.nome], 20, UI.TXT, UI.F_FOR), 8); lg.clip_text = true; v.add_child(lg)
		# abas
		var ha := UI.hb(8); vb.add_child(ha)
		for q in [["rosto", "Rosto"], ["titulo", "Títulos %d/%d" % [Jogo.titulos().size(), Jogo.titulos_total()]], ["num", "Números"]]:
			var b := UI.botao(q[1], "tinta" if aba == q[0] else "escuro", func(): _troca_aba(q[0]), "", 25, 62); b.size_flags_horizontal = SIZE_EXPAND_FILL; b.size_flags_stretch_ratio = 1.3 if q[0] == "titulo" else 1.0; ha.add_child(b)
		_sc = ScrollContainer.new(); _sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; _sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; _sc.custom_minimum_size.y = minf(ALT, Jogo.get_viewport().get_visible_rect().size.y - 640.0); vb.add_child(_sc)
		var x := UI.vb(12); x.size_flags_horizontal = SIZE_EXPAND_FILL; x.mouse_filter = MOUSE_FILTER_PASS; _sc.add_child(x)
		match aba:
			"rosto": _rosto(x)
			"titulo": _titulos(x)
			"num": _numeros(x)
		if _y > 0: _rola(_sc, _y)
	func _troca_aba(k: String) -> void: aba = k; _troca(); _y = 0; _sc.scroll_vertical = 0
	func _rola(sc: ScrollContainer, y: int) -> void:
		await Jogo.get_tree().process_frame
		if is_instance_valid(sc): sc.scroll_vertical = y
	func _sub(x: Control, t: String, nota := "") -> void:
		var h := UI.hb(8); h.mouse_filter = MOUSE_FILTER_PASS; x.add_child(h); h.add_child(UI.rot(t, 25, UI.INK, UI.F_GRA)); h.add_child(UI.mola()); if nota != "": h.add_child(UI.rot(nota, 20, UI.INK2, UI.F_TXT))
	func _rosto(x: VBoxContainer) -> void:
		_sub(x, "Cor de fundo"); var hc := UI.hb(6); x.add_child(hc)
		for i in range(-1, Dados.ROSTO_CORES.size()):
			var c: Color = Dados.EQUIPES[Jogo.d.equipe].c1 if i < 0 else Dados.ROSTO_CORES[i]; var on: bool = Jogo.d.rosto_cor == i; var b := Button.new(); b.custom_minimum_size.y = 54; b.size_flags_horizontal = SIZE_EXPAND_FILL
			for k in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, UI.est(c, c, 12, UI.TINTA, 6 if on else 3))
			b.add_theme_stylebox_override("focus", StyleBoxEmpty.new()); b.mouse_filter = MOUSE_FILTER_PASS
			if i < 0: var ch := UI.icone("chave", 26, UI.TINTA); ch.set_anchors_preset(PRESET_FULL_RECT); b.add_child(ch)
			if on: var ck := UI.icone("check", 30, UI.TXT if c.get_luminance() < .3 else UI.TINTA); ck.set_anchors_preset(PRESET_FULL_RECT); if i >= 0: b.add_child(ck)
			b.pressed.connect(func(): Som.toca("clique", -6); Jogo.d.rosto_cor = i; _troca()); hc.add_child(b)
		_sub(x, "Escolha seu rosto", "não muda a habilidade"); var g := GridContainer.new(); g.columns = 5; g.mouse_filter = MOUSE_FILTER_PASS; g.add_theme_constant_override("h_separation", 9); g.add_theme_constant_override("v_separation", 9); x.add_child(g)
		for id in [""] + Dados.ROSTOS:
			var on: bool = Jogo.d.rosto == id; var c := Jogo.rosto_cor(); var b := Button.new(); b.custom_minimum_size = Vector2(0, 118); b.size_flags_horizontal = SIZE_EXPAND_FILL; b.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW; b.mouse_filter = MOUSE_FILTER_PASS
			for k in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, UI.est(c if on else UI.PAPEL2, c if on else UI.PAPEL2, 16, UI.TINTA, 7 if on else 3))
			b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
			var f := UI.foto(id if id != "" else Jogo.d.piloto, 0); f.set_anchors_preset(PRESET_FULL_RECT); f.offset_left = 4; f.offset_right = -4; f.offset_top = 6; f.offset_bottom = -4; b.add_child(f)
			if id == "": var s := UI.selo("TITULAR", UI.LIMA, 16); s.set_anchors_preset(PRESET_CENTER_BOTTOM); s.grow_horizontal = GROW_DIRECTION_BOTH; s.grow_vertical = GROW_DIRECTION_BEGIN; s.offset_bottom = -7; b.add_child(s)
			b.pressed.connect(func(): Som.toca("carta", -6); Jogo.d.rosto = id; _troca()); g.add_child(b)
	func _titulos(x: VBoxContainer) -> void:
		_sub(x, "Seus títulos", "toque para usar"); var fl := HFlowContainer.new(); fl.mouse_filter = MOUSE_FILTER_PASS; fl.add_theme_constant_override("h_separation", 9); fl.add_theme_constant_override("v_separation", 9); x.add_child(fl)
		for k in [""] + Jogo.titulos():
			var nv := Jogo.titulo_nivel(k); var b := Button.new(); var on: bool = Jogo.d.titulo == k; b.mouse_filter = MOUSE_FILTER_PASS
			for z in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(z, StyleBoxEmpty.new())
			var pl := UI.placa(Jogo.titulo_nome(k) if nv else Dados.EQUIPES[Jogo.d.equipe].nome, nv, 26); b.add_child(pl); pl.position = Vector2(4, 4)
			if on: var ek: Estilo = pl.get_theme_stylebox("panel"); ek.brilho = UI.AZUL; ek.brilho_t = 5
			var aj := func(): b.custom_minimum_size = pl.get_combined_minimum_size() + Vector2(8, 10)
			pl.minimum_size_changed.connect(aj); aj.call(); b.pressed.connect(func(): Som.toca("perfeito" if nv == 3 else "clique", -6); Jogo.d.titulo = k; _troca()); fl.add_child(b)
		_sub(x, "Para conquistar", "Comum · Épico · Lendário")
		for q in Jogo.titulos_faltam():
			var nv := Jogo.titulo_nivel(q[0]); var c: Color = Dados.TITULO_COR[nv]; var p := UI.painel(UI.est(UI.PAPEL2, UI.PAPEL2, 14, UI.TINTA, 3), 12, 8); p.mouse_filter = MOUSE_FILTER_PASS; x.add_child(p); var h := UI.hb(12); p.add_child(h)
			var pt := Panel.new(); pt.add_theme_stylebox_override("panel", UI.est(c, c, 9, UI.TINTA, 3)); pt.custom_minimum_size = Vector2(46, 46); pt.size_flags_vertical = SIZE_SHRINK_CENTER; pt.mouse_filter = MOUSE_FILTER_IGNORE; h.add_child(pt); var ic := UI.icone("cadeado" if q[2] < 1.0 else "check", 26, UI.TINTA); ic.set_anchors_preset(PRESET_FULL_RECT); pt.add_child(ic)
			var v := UI.vb(-1); v.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(v); var h2 := UI.hb(8); v.add_child(h2); h2.add_child(UI.rot(Jogo.titulo_nome(q[0]), 26, UI.INK, UI.F_GRA)); h2.add_child(UI.mola()); h2.add_child(UI.rot(Dados.TITULO_NIVEL[nv], 19, c.darkened(.45) if nv != 2 else c.darkened(.2), UI.F_FOR))
			var l := UI.rot(q[1], 21, UI.INK2, UI.F_FOR); l.clip_text = true; v.add_child(l)
			if q[2] > 0.0: var ba := Desenhos.Barra.new(8); ba.v = q[2]; ba.cor = c; v.add_child(ba)
	func _numeros(x: VBoxContainer) -> void:
		var d: Dictionary = Jogo.d; var g := GridContainer.new(); g.columns = 3; g.mouse_filter = MOUSE_FILTER_PASS; g.add_theme_constant_override("h_separation", 8); g.add_theme_constant_override("v_separation", 8); x.add_child(g)
		for q in [["Corridas", UI.num(d.corridas)], ["Vitórias", UI.num(d.vitorias)], ["Pódios", UI.num(d.podios)], ["Vence", "%d%%" % roundi(100.0 * d.vitorias / maxi(1, d.corridas))], ["Passou", "%s carros" % UI.num(int(d.stats.get("passar", 0)))], ["Selos", "%d/18" % Jogo.selos_total()], ["Duelos", "%d/36" % (Jogo.duelos_feitos(1) + Jogo.duelos_feitos(2) + Jogo.duelos_feitos(3))], ["Troféus", str(Jogo.d.trofeus.reduce(func(a, b): return a + b, 0))], ["Pinturas", str(Jogo.d.pinturas.size())]]:
			var p := UI.painel(UI.est(UI.PAPEL2, UI.PAPEL2, 12, UI.TINTA, 3), 8, 6); p.size_flags_horizontal = SIZE_EXPAND_FILL; g.add_child(p); var y := UI.vb(-4); p.add_child(y); y.add_child(UI.rot(q[0], 20, UI.INK2, UI.F_FOR, 1)); y.add_child(UI.rot(q[1], 31, UI.INK, UI.F_NUM, 1))
		if not d.recordes.is_empty():
			_sub(x, "Voltas recordes"); var gr := GridContainer.new(); gr.columns = 2; gr.mouse_filter = MOUSE_FILTER_PASS; gr.add_theme_constant_override("h_separation", 18); gr.add_theme_constant_override("v_separation", 6); x.add_child(gr)
			for pi in Dados.PISTAS:
				if not d.recordes.has(pi.id): continue
				var h := UI.hb(6); h.size_flags_horizontal = SIZE_EXPAND_FILL; gr.add_child(h); var l := UI.rot(pi.nome, 23, UI.INK2, UI.F_FOR); l.clip_text = true; l.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(l); h.add_child(UI.rot(UI.tempo(d.recordes[pi.id]).replace(".", ","), 25, UI.INK, UI.F_NUM))
		if not d.gazetas.is_empty(): x.add_child(UI.botao("Gazeta do Grid: %d %s" % [d.gazetas.size(), "edição" if d.gazetas.size() == 1 else "edições"], "ouro", func(): m.popup(Desafios.Jornal.new(m, 0)), "", 27, 74))
	func fechar() -> void:
		_nome(); super(); if m.nome_tela != "corrida": m.refaz_topo()

class Ficha extends Janela:
	func _init(main, p: Dictionary, equipada: bool) -> void:
		super(main); var inf: Dictionary = Dados.SLOT_INFO[p.slot]; var cor: Color = Dados.GRAU_COR[p.g]
		abrir(inf.nome, 60)
		var h := UI.hb(20); vb.add_child(h); var t := Garagem.tile(p); t.custom_minimum_size = Vector2(150, 150); t.mouse_filter = MOUSE_FILTER_IGNORE; h.add_child(t)
		var v := UI.vb(4); v.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(v); v.add_child(UI.rot("Grau %d · %s" % [p.g, Dados.GRAU_NOME[p.g]], 30, cor.darkened(.3), UI.F_FOR))
		v.add_child(UI.rot("%s +%d" % [inf.attr, p.v], 36, UI.INK, UI.F_GRA))
		if p.g >= Dados.REF_MIN: var hr := UI.hb(10); v.add_child(hr); hr.add_child(UI.rot("Reforço", 22, UI.INK2, UI.F_FOR)); var pi := Desenhos.Pinos.new(Jogo.ref_nivel(p), 14, true); pi.size_flags_vertical = SIZE_SHRINK_CENTER; hr.add_child(pi)
		var eq = Jogo.d.equip.get(p.slot)
		if not equipada:
			var dif: int = p.v - (eq.v if eq else 0); v.add_child(UI.rot(("▲" if false else "") + "%+d em relação à sua" % dif, 24, Color("168a45") if dif > 0 else (Color("d02a3a") if dif < 0 else UI.INK2), UI.F_FOR))
		if p.tal != "":
			var q := UI.painel(UI.est(UI.OURO, UI.OURO, 14), 16, 8); vb.add_child(q); var hh := UI.hb(12); q.add_child(hh); hh.add_child(UI.icone("estrela", 36, UI.TINTA)); var vv := UI.vb(0); hh.add_child(vv)
			vv.add_child(UI.rot(Dados.TALENTOS[p.tal].nome, 26, UI.INK, UI.F_FOR)); vv.add_child(UI.rot(Dados.TALENTOS[p.tal].desc, 23, UI.INK))
		var mi: Dictionary = Dados.MARCAS[p.mk]; var qm := UI.painel(UI.est(UI.PAPEL2, UI.PAPEL2, 14, UI.TINTA, 3), 14, 8); vb.add_child(qm); var hm := UI.hb(12); qm.add_child(hm); hm.add_child(Garagem.marca(p.mk, 46)); var vm := UI.vb(-2); hm.add_child(vm)
		vm.add_child(UI.rot("%s · %d no carro" % [mi.nome, Jogo.marcas().get(p.mk, 0)], 25, UI.INK, UI.F_FOR)); vm.add_child(UI.rot("2 peças: " + mi.b2, 20, UI.INK2)); vm.add_child(UI.rot("4 peças: " + mi.b4, 20, UI.INK2))
		var pc := Jogo.parceiras(p); var guardada: bool = p in Jogo.d.dep
		if guardada: vb.add_child(_aviso("Retire do depósito para fundir"))
		elif Jogo.no_teto(p): vb.add_child(_aviso("Grau máximo da liga. Suba de liga para fundir." if p.g < Dados.GRAU_MAX else "Grau máximo do jogo!"))
		elif pc.is_empty(): vb.add_child(_aviso("Para fundir, falta outra peça igual: %s grau %d" % [inf.nome, p.g]))
		else: vb.add_child(UI.botao("Fundir com outra igual", "roxo", func(): fechar(); m.popup(Fusao.new(m, [p, pc[0]])), "fundir", 28, 84))
		if equipada:
			if m.nome_tela == "garagem": vb.add_child(UI.botao("Reforçar", "ouro", func(): fechar(); m.popup(Reforco.new(m)), "seta_cima", 30, 88))
			vb.add_child(UI.rot("Peça em uso no carro", 24, UI.INK2, UI.F_TXT, 1)); return
		vb.add_child(UI.botao("Equipar", "lima", func(): Jogo.equipar(p); Som.toca("pistola"); m.tela_mudou(); fechar(), "equipar", 34, 96))
		if m.nome_tela == "garagem": vb.add_child(UI.botao("Ver no carro", "azul", func(): fechar(); m.tela.provar(p), "carro", 27, 78))
		var hb := UI.hb(10); vb.add_child(hb)
		var a := UI.custo(UI.botao("Vender", "escuro", func(): Jogo.vender(p); Som.toca("moeda"); m.tela_mudou(); fechar(), "", 27, 78), "moeda", "+" + UI.num(Jogo.valor_venda(p)), UI.INK, 27); a.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(a)
		var b := UI.botao("Guardar" if p in Jogo.d.inv else "Retirar", "escuro", func():
			if Jogo.guardar(p): m.tela_mudou(); fechar()
			else: m.toast("Sem espaço", UI.CORAL), "cadeado", 27, 78); b.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(b)

	func _aviso(t: String) -> Label:
		var l := UI.rot(t, 23, UI.INK2, UI.F_FOR, 1); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; return l

## Fusão: escolhe o par e depois um de três projetos.
class Fusao extends Janela:
	var par: Array
	func _init(main, p := []) -> void: super(main); par = p; _m()
	func _m() -> void:
		for c in get_children(): remove_child(c); c.queue_free()
		if par.is_empty() and Jogo.pares().is_empty(): fechar.call_deferred(); return
		if par.is_empty(): _lista()
		else: _projetos()
	func _lista() -> void:
		abrir("Fundir", 36); vb.add_child(UI.rot("2 peças do mesmo tipo e grau viram 1 melhor", 23, UI.INK2))
		var ps := Jogo.pares(); var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; sc.custom_minimum_size.y = minf(ps.size() * 136 - 10, 666); vb.add_child(sc)
		var v := UI.vb(10); v.size_flags_horizontal = SIZE_EXPAND_FILL; sc.add_child(v)
		for q in ps:
			var trava: bool = Jogo.no_teto(q[0]); var pn2 := UI.painel(UI.est(UI.PAPEL2, UI.PAPEL2, 16, UI.TINTA, 3), 10, 8); pn2.mouse_filter = MOUSE_FILTER_PASS; v.add_child(pn2); var h := UI.hb(8); h.mouse_filter = MOUSE_FILTER_PASS; pn2.add_child(h)
			for i in 2:
				var t := Garagem.tile(q[i]); t.custom_minimum_size = Vector2(104, 106); t.mouse_filter = MOUSE_FILTER_IGNORE; h.add_child(t)
				if i == 0: h.add_child(UI.rot("+", 34, UI.INK, UI.F_GRA))
			var tx := UI.vb(0); tx.size_flags_horizontal = SIZE_EXPAND_FILL; tx.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(tx)
			tx.add_child(UI.rot(Dados.SLOT_INFO[q[0].slot].nome, 23, UI.INK, UI.F_FOR)); (tx.get_child(0) as Label).clip_text = true
			tx.add_child(UI.rot("Suba de liga" if trava else "Grau %d → %d" % [q[0].g, q[0].g + 1], 23, UI.INK2, UI.F_NUM))
			if Jogo.equipada(q[0]) or Jogo.equipada(q[1]): tx.add_child(UI.rot("usa a do carro", 19, Color("168a45"), UI.F_FOR))
			var b := UI.botao("" if trava else "Fundir", "escuro" if trava else "lima", func(): par = q; Som.toca("clique"); _m(), "cadeado" if trava else "", 25, 76); b.disabled = trava; b.size_flags_vertical = SIZE_SHRINK_CENTER; b.mouse_filter = MOUSE_FILTER_PASS; h.add_child(b)
		if Jogo.pode_fundir(): vb.add_child(UI.botao("Fundir tudo", "roxo", func(): fechar(); m.popup(FusaoTudo.new(m)), "fundir", 27, 84))
	func _projetos() -> void:
		var a: Dictionary = par[0]; var b: Dictionary = par[1]
		abrir("Qual projeto?", 36); vb.add_child(UI.rot("%s grau %d: escolha como ela sai da oficina" % [Dados.SLOT_INFO[a.slot].nome, a.g + 1], 23, UI.INK2))
		var hp := UI.hb(12, 1); vb.add_child(hp)
		for i in 2:
			var t := Garagem.tile(par[i]); t.custom_minimum_size = Vector2(112, 112); t.mouse_filter = MOUSE_FILTER_IGNORE; hp.add_child(t)
			if i == 0: hp.add_child(UI.rot("+", 40, UI.INK, UI.F_GRA))
		var base := Jogo.marcas(); var eq = Jogo.d.equip.get(a.slot)
		if eq: base[eq.mk] -= 1
		for pj in Jogo.projetos(a, b):
			var bt := UI.botao("", "escuro", _faz.bind(pj), "", 24, 168); vb.add_child(bt); var h: HBoxContainer = bt.get_node("H"); h.alignment = BoxContainer.ALIGNMENT_BEGIN; h.add_theme_constant_override("separation", 14)
			var t := Garagem.tile({"uid": -1, "slot": a.slot, "g": a.g + 1, "v": pj.v, "tal": pj.tal, "mk": pj.mk}); t.custom_minimum_size = Vector2(118, 122); t.size_flags_vertical = SIZE_SHRINK_CENTER; t.mouse_filter = MOUSE_FILTER_IGNORE; h.add_child(t)
			var v := UI.vb(-1); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(v)
			var h2 := UI.hb(10); v.add_child(h2); var ln := UI.rot(pj.nome, 29, UI.INK, UI.F_GRA); ln.size_flags_horizontal = SIZE_EXPAND_FILL; h2.add_child(ln); h2.add_child(UI.rot("+%d" % pj.v, 32, Color("168a45"), UI.F_NUM))
			var n: int = int(base.get(pj.mk, 0)) + 1; var mi: Dictionary = Dados.MARCAS[pj.mk]
			v.add_child(UI.rot("%s: %d no carro%s" % [mi.nome, n, "" if n < 2 else " · conjunto ativo"], 22, UI.INK2 if n < 2 else Color("168a45"), UI.F_FOR))
			v.add_child(_linha(mi.b2 if n < 4 else mi.b4))
			v.add_child(_linha("★ " + Dados.TALENTOS[pj.tal].desc if pj.tal != "" else pj.desc))
	func _linha(t: String) -> Label:
		var l := UI.rot(t, 21, UI.INK); l.clip_text = true; return l
	func _faz(pj: Dictionary) -> void:
		if par.is_empty(): return
		var n: Dictionary = Jogo.fundir(par[0], par[1], pj); par = []
		if n.is_empty(): return
		m.tela_mudou(); fechar(); m.popup(Revelar.new(m, [n], "Fusão concluída"))

## Fundir tudo: já entra fundido. Trocar o estilo refaz na hora, a partir do retrato de antes.
class FusaoTudo extends Janela:
	var _antes: Dictionary
	func _init(main) -> void:
		super(main); _antes = Jogo.d.duplicate(true); _faz()
	func _faz() -> void:
		var r := Jogo.fundir_tudo(Jogo.d.fusao_modo); var mx := 0; for p in r.novas: mx = maxi(mx, p.g)
		Som.toca("fusao"); Som.vibra(120 if mx >= 4 else 50); _m(r); m.tela_mudou.call_deferred()
	func _m(r: Dictionary) -> void:
		for c in get_children(): remove_child(c); c.queue_free()
		abrir("Tudo fundido!", 32); var ns: Array = r.novas
		vb.add_child(UI.rot("%d peças viraram %d" % [r.usadas, ns.size()], 25, UI.INK2, UI.F_FOR))
		var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; vb.add_child(sc)
		var col := clampi(ns.size(), 1, 4); var g := GridContainer.new(); g.columns = col; g.size_flags_horizontal = SIZE_EXPAND_FILL | SIZE_SHRINK_CENTER; g.mouse_filter = MOUSE_FILTER_PASS; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 10); sc.add_child(g)
		sc.custom_minimum_size.y = minf(ceilf(ns.size() / float(col)) * 176 - 10, 518)
		for i in ns.size():
			var v := UI.vb(2); v.mouse_filter = MOUSE_FILTER_PASS; g.add_child(v); var t := Garagem.tile(ns[i]); t.custom_minimum_size = Vector2(140, 134); t.mouse_filter = MOUSE_FILTER_IGNORE; v.add_child(t); UI.pop.call_deferred(t, minf(.05 * i, .6), .2)
			var no: bool = Jogo.equipada(ns[i]); v.add_child(UI.rot("no carro" if no else Dados.SLOT_INFO[ns[i].slot].nome, 20, Color("168a45") if no else UI.INK2, UI.F_FOR, 1))
		if r.depois > r.antes + .04:
			var pn2 := UI.painel(UI.est(Color("d9f7c4"), Color("d9f7c4"), 14, UI.TINTA, 3), 14, 6); vb.add_child(pn2); var h := UI.hb(10, 1); pn2.add_child(h)
			h.add_child(UI.rot("Nota do carro", 24, UI.INK, UI.F_FOR)); h.add_child(UI.rot(UI.dec(r.antes), 28, UI.INK2, UI.F_NUM)); h.add_child(UI.icone("seta_cima", 24, Color("168a45"))); h.add_child(UI.rot(UI.dec(r.depois), 32, Color("168a45"), UI.F_NUM))
		vb.add_child(UI.rot("Estilo da fusão", 25, UI.INK, UI.F_GRA)); var he := UI.hb(8); vb.add_child(he)
		for k in Jogo.FUSAO_MODOS:
			var b := UI.botao(Jogo.FUSAO_MODOS[k][0], "lima" if Jogo.d.fusao_modo == k else "escuro", func():
				if Jogo.d.fusao_modo == k: return
				_volta(); Jogo.d.fusao_modo = k; _faz(), "", 23, 62); b.size_flags_horizontal = SIZE_EXPAND_FILL; he.add_child(b)
		vb.add_child(UI.rot(Jogo.FUSAO_MODOS[Jogo.d.fusao_modo][1], 21, UI.INK2, UI.F_TXT, 1))
		var hb := UI.hb(10); vb.add_child(hb)
		for q in [["Desfazer", func(): _volta(); m.tela_mudou(); fechar(); m.toast("Fusão desfeita", UI.INK2)], ["Uma a uma", func(): _volta(); m.tela_mudou(); fechar(); m.popup(Fusao.new(m))]]:
			var b := UI.botao(q[0], "escuro", q[1], "", 25, 70); b.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(b)
		var falta: bool = Jogo.d.inv.any(func(p): return not Jogo.d.equip.has(p.slot) or p.v > Jogo.d.equip[p.slot].v)
		vb.add_child(UI.botao("Equipar melhores" if falta else "Pronto", "lima", func():
			if falta: Jogo.equipar_melhores(); Som.toca("pistola"); m.tela_mudou()
			fechar(), "equipar" if falta else "", 34, 92))
	func _volta() -> void:
		var k: String = Jogo.d.fusao_modo; Jogo.desfazer(_antes); Jogo.d.fusao_modo = k

## Reforço: as 5 peças do carro numa tela só, com o que cada nível custa e quais peças vão embora.
class Reforco extends Janela:
	var _lst: VBoxContainer; var _pe: VBoxContainer
	func _init(main) -> void:
		super(main); abrir("Reforçar peças", 24)
		var l := UI.rot("5 níveis por peça, pagos com moedas e peças que sobram. Ao fundir, ela sobe de grau e o reforço recomeça.", 22, UI.INK2); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; vb.add_child(l)
		_lst = UI.vb(8); vb.add_child(_lst); _pe = UI.vb(8); vb.add_child(_pe); _m()
	func _m(subiu := "") -> void:
		for q in [_lst, _pe]: for c in q.get_children(): q.remove_child(c); c.queue_free()
		for s in Dados.SLOTS:
			var p = Jogo.d.equip.get(s); if p == null: continue
			var pn2 := UI.painel(UI.est(UI.PAPEL2, UI.PAPEL2, 16, UI.TINTA, 3), 10, 8); _lst.add_child(pn2); var h := UI.hb(12); pn2.add_child(h)
			var cor: Color = Dados.GRAU_COR[p.g]; var ic := UI.painel(UI.est(cor, cor, 13, UI.TINTA, 3), 6, 6); ic.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(ic); ic.add_child(UI.icone(Dados.SLOT_INFO[s].icone, 62))
			var v := UI.vb(4); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(v)
			v.add_child(Garagem._corta(UI.rot("%s · grau %d" % [Dados.SLOT_INFO[s].nome, p.g], 24, UI.INK, UI.F_FOR)))
			var h2 := UI.hb(10); v.add_child(h2); var pi := Desenhos.Pinos.new(Jogo.ref_nivel(p), 14, true); pi.size_flags_vertical = SIZE_SHRINK_CENTER; h2.add_child(pi)
			var c := Jogo.ref_custo(p); var tv := Jogo.trava_ref(p)
			h2.add_child(UI.rot("+%d" % p.v if c.is_empty() else "+%d → +%d" % [p.v, p.v + c.ganho], 25, UI.INK if c.is_empty() else Color("168a45"), UI.F_NUM))
			if tv != "": v.add_child(Garagem._corta(UI.rot(tv, 20, Color("168a45") if c.is_empty() and p.g >= Dados.REF_MIN else UI.INK2, UI.F_FOR)))
			else:
				var h3 := UI.hb(5); v.add_child(h3); h3.add_child(UI.rot("Gasta", 20, UI.INK2, UI.F_FOR))
				for q in Jogo.ref_material(p).slice(0, c.pecas):
					var qc: Color = Dados.GRAU_COR[q.g]; var mi := UI.painel(UI.est(qc, qc, 7, UI.TINTA, 2), 4, 0); mi.size_flags_vertical = SIZE_SHRINK_CENTER; h3.add_child(mi); var hm := UI.hb(2); mi.add_child(hm); hm.add_child(UI.icone(Dados.SLOT_INFO[q.slot].icone, 26, UI.TINTA)); hm.add_child(UI.rot(str(q.g), 20, UI.TINTA, UI.F_GRA))
			if c.is_empty(): 
				if p.g >= Dados.REF_MIN: h.add_child(UI.icone("check", 44, Color("168a45")))
			else:
				var b := UI.custo(UI.botao("", "lima" if tv == "" else "escuro", func():
					if not Jogo.reforcar(p): Som.toca("erro", -6); m.toast(Jogo.trava_ref(p), UI.CORAL); return
					Som.toca("pistola", -2, 1.0 + .06 * Jogo.ref_nivel(p)); Som.vibra(40); _m(s); m.tela_mudou(), "", 24, 74), "moeda", UI.num(c.moedas), UI.TINTA, 26); b.size_flags_vertical = SIZE_SHRINK_CENTER; b.custom_minimum_size.x = 142; h.add_child(b)
			if subiu == s or subiu == "*": UI.pop.call_deferred(pi, 0.0, 1.5)
		var n: int = Jogo.d.equip.values().reduce(func(a, p): return a + Jogo.ref_nivel(p), 0)
		_pe.add_child(UI.rot("Nota do carro %s  ·  rivais %s  ·  %d de 25 reforços" % [UI.dec(Jogo.nota()), UI.dec(Dados.forca_rivais(Jogo.d.liga)), n], 22, UI.INK, UI.F_FOR, 1))
		var pode := Jogo.pode_reforcar()
		_pe.add_child(UI.botao("Reforçar tudo", "ouro" if pode else "escuro", func():
			var k := Jogo.reforcar_tudo()
			if k == 0: Som.toca("erro", -6); m.toast("Faltam moedas ou peças: sorteie mais", UI.INK2); return
			Som.toca("fusao"); Som.vibra(90); _m("*"); m.tela_mudou(); m.toast("%d reforço%s de uma vez" % [k, "s" if k > 1 else ""], UI.LIMA), "seta_cima", 32, 88))
		_pe.add_child(UI.rot("Você tem pares para fundir: vale fundir antes de reforçar." if Jogo.pode_fundir() else "As peças mais fracas vão primeiro. O que está no depósito não é usado.", 20, Color("d02a3a") if Jogo.pode_fundir() else UI.INK2, UI.F_FOR if Jogo.pode_fundir() else UI.F_TXT, 1))

class Conjuntos extends Janela:
	func _init(main) -> void:
		super(main); abrir("Conjuntos", 44); var l := UI.rot("Peças da mesma marca no carro ligam bônus. Às vezes vale trocar nota por conjunto!", 23, UI.INK2); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; vb.add_child(l)
		var mc := Jogo.marcas()
		for k in Dados.MARCAS:
			var i: Dictionary = Dados.MARCAS[k]; var n: int = mc.get(k, 0); var c: Color = UI.PAPEL2 if n < 2 else i.cor.lerp(UI.PAPEL, .65)
			var p := UI.painel(UI.est(c, c, 16, UI.TINTA, 3), 14, 10); vb.add_child(p); var h := UI.hb(14); p.add_child(h); h.add_child(Garagem.marca(k, 72)); var v := UI.vb(0); v.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(v)
			v.add_child(UI.rot("%s   %d no carro" % [i.nome, n], 27, UI.INK, UI.F_FOR))
			for q in [[2, i.b2], [4, i.b4]]: v.add_child(UI.rot("%s %d peças: %s" % ["●" if n >= q[0] else "○", q[0], q[1]], 21, UI.INK if n >= q[0] else UI.INK2, UI.F_FOR if n >= q[0] else UI.F_TXT))

class Revelar extends Janela:
	func _init(main, ps: Array, t: String) -> void:
		super(main); abrir(t, 50)
		var mx := 0
		for p in ps: mx = maxi(mx, p.g)
		Som.toca("peca" if mx < 4 else "fusao")
		if mx >= 4: Som.vibra(120)
		var g := GridContainer.new(); g.columns = 1 if ps.size() == 1 else mini(ps.size(), 4); g.size_flags_horizontal = SIZE_SHRINK_CENTER; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 12); vb.add_child(g)
		for i in ps.size():
			var x := Garagem.tile(ps[i]); var k := 230 if ps.size() == 1 else 136; x.custom_minimum_size = Vector2(k, k); x.mouse_filter = MOUSE_FILTER_IGNORE; g.add_child(x); UI.pop.call_deferred(x, .08 * i, 0.1)
		if ps.size() == 1:
			var p: Dictionary = ps[0]; vb.add_child(UI.rot("%s · Grau %d" % [Dados.SLOT_INFO[p.slot].nome, p.g], 32, Dados.GRAU_COR[p.g].darkened(.3), UI.F_FOR, 1)); vb.add_child(UI.rot("%s +%d" % [Dados.SLOT_INFO[p.slot].attr, p.v], 28, UI.INK, UI.F_TXT, 1))
			if p.tal != "": vb.add_child(UI.rot(Dados.TALENTOS[p.tal].nome, 26, UI.INK, UI.F_FOR, 1))
		var tem := false
		for p in ps:
			var eq = Jogo.d.equip.get(p.slot)
			if p in Jogo.d.inv and (eq == null or p.v > eq.v): tem = true
		var hb := UI.hb(10); vb.add_child(hb)
		if tem: var b := UI.botao("Equipar" if ps.size() == 1 else "Equipar melhores", "lima", func(): (Jogo.equipar(ps[0]) if ps.size() == 1 else Jogo.equipar_melhores()); Som.toca("pistola"); m.tela_mudou(); fechar(), "", 28, 88); b.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(b)
		var c := UI.botao("Continuar", "azul", fechar, "", 28, 88); c.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(c)
		if ps.size() > 1 and Jogo.pode_fundir(): vb.add_child(UI.botao("Fundir tudo", "roxo", func(): fechar(); m.popup(FusaoTudo.new(m)), "fundir", 30, 84))

class Chances extends Janela:
	func _init(main) -> void:
		super(main); abrir("Chances", 60); var te := Dados.peca_teto(Jogo.d.liga); vb.add_child(UI.rot("Sorteio nível %d. Na sua liga, sai até grau %d." % [Jogo.sort_nivel(), te], 23, UI.INK2))
		var a := Dados.probabilidades(Jogo.sort_nivel(), te); var b := Dados.probabilidades(Jogo.sort_nivel() + 1, te)
		for i in a.size():
			if a[i] < .005 and b[i] < .005: continue
			var h := UI.hb(12); vb.add_child(h); var c: Color = Dados.GRAU_COR[i + 1]
			var l := UI.rot("%d  %s" % [i + 1, Dados.GRAU_NOME[i + 1]], 27, c.darkened(.3), UI.F_FOR); l.custom_minimum_size.x = 170; h.add_child(l)
			var ba := Desenhos.Barra.new(14); ba.v = a[i] / 100.0; ba.cor = c; h.add_child(ba)
			var v := UI.rot(UI.dec(a[i], 1) + "%", 26, UI.INK, UI.F_NUM, 2); v.custom_minimum_size.x = 82; h.add_child(v)
			var d := UI.rot("%s%%" % UI.dec(b[i], 1), 22, Color("168a45") if b[i] > a[i] else UI.INK2, UI.F_NUM, 2); d.custom_minimum_size.x = 74; h.add_child(d)
		vb.add_child(UI.rot("À direita: chance no próximo nível. Fusão (2 iguais viram 1 melhor) chega ao grau %d nesta liga. Suba na carreira para liberar mais." % Dados.fusao_teto(Jogo.d.liga), 21, UI.INK2)); (vb.get_child(-1) as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

class Pinturas extends Janela:
	func _init(main) -> void: super(main); _m()
	func _m() -> void:
		for c in get_children(): remove_child(c); c.queue_free()
		abrir("Pintura", 40); var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 10); vb.add_child(g)
		for p in [Dados.pintura_equipe(Jogo.d.equipe)] + Dados.PINTURAS + Jogo.d.pinturas.filter(func(k): return k == "lenda" or k.begins_with("r_")).map(func(k): return Dados.pintura(k)):
			var tem: bool = p.id in Jogo.d.pinturas; var uso: bool = Jogo.d.pintura == p.id
			var b := UI.botao("", "escuro", func():
				if not tem:
					if not Jogo.pagar("gemas", p.gemas): Som.toca("erro", -6); m.toast("Gemas insuficientes", UI.CORAL); return
					Jogo.d.pinturas.append(p.id); Som.toca("moeda")
				Jogo.d.pintura = p.id; Jogo.salvar(); m.tela_mudou(); _m(), "", 24, 170)
			b.size_flags_horizontal = SIZE_EXPAND_FILL
			if uso:
				for k in ["normal", "hover"]: var e: Estilo = b.get_theme_stylebox(k); e.a = UI.LIMA; e.b = Color("7fb800")
			var v := UI.vb(6); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.size_flags_vertical = SIZE_SHRINK_CENTER; b.get_node("H").add_child(v)
			var am := Control.new(); am.custom_minimum_size = Vector2(0, 74); am.mouse_filter = MOUSE_FILTER_IGNORE; v.add_child(am)
			am.draw.connect(func():
				var w := am.size.x; var i := 22.0
				am.draw_colored_polygon(PackedVector2Array([Vector2(i, 0), Vector2(w * .55 + i, 0), Vector2(w * .55 - i, 74), Vector2(0, 74)]), p.c1)
				am.draw_colored_polygon(PackedVector2Array([Vector2(w * .55 + i, 0), Vector2(w * .82 + i * .6, 0), Vector2(w * .82 - i, 74), Vector2(w * .55 - i, 74)]), p.c2)
				am.draw_colored_polygon(PackedVector2Array([Vector2(w * .82 + i * .6, 0), Vector2(w, 0), Vector2(w - i, 74), Vector2(w * .82 - i, 74)]), p.c3)
				am.draw_polyline(PackedVector2Array([Vector2(i, 0), Vector2(w, 0), Vector2(w - i, 74), Vector2(0, 74), Vector2(i, 0)]), UI.TINTA, 4, true))
			v.add_child(UI.rot(p.nome, 25, UI.INK, UI.F_FOR, 1))
			var h := UI.hb(6, 1); v.add_child(h)
			if uso: h.add_child(UI.rot("Em uso", 22, UI.INK, UI.F_FOR))
			elif tem: h.add_child(UI.rot("Usar", 22, UI.INK2, UI.F_FOR))
			else: h.add_child(UI.icone("gema", 26)); h.add_child(UI.rot(str(p.gemas), 24, UI.INK, UI.F_NUM))
			g.add_child(b)

class Ajustes extends Janela:
	func _init(main) -> void: super(main); _m()
	func _m() -> void:
		for c in get_children(): remove_child(c); c.queue_free()
		abrir("Ajustes", 60)
		for q in [["som", "vol_som", "Efeitos", "som"], ["som", "vol_motor", "Motores", "motor"], ["musica", "vol_mus", "Música", "musica"]]:
			var h := UI.hb(14); vb.add_child(h); h.add_child(UI.icone(q[3] if q[3] != "motor" else "giro", 42, UI.INK)); var l := UI.rot(q[2], 28, UI.INK); l.custom_minimum_size.x = 118; h.add_child(l)
			var n := Desenhos.Nivel.new(Jogo.d[q[1]] if Jogo.d[q[0]] else 0.0); h.add_child(n); var pc := UI.rot("%d%%" % roundi(n.v * 100), 25, UI.INK, UI.F_NUM, 2); pc.custom_minimum_size.x = 76; h.add_child(pc)
			n.mudou.connect(func(x):
				pc.text = "%d%%" % roundi(x * 100); Jogo.d[q[1]] = x
				if x > 0.0: Jogo.d[q[0]] = true
				Som.volumes())
			n.soltou.connect(func():
				Jogo.d.musica = Jogo.d.vol_mus > 0.0; Jogo.d.som = Jogo.d.vol_som > 0.0 or Jogo.d.vol_motor > 0.0; Som.atualizar_musica(); Jogo.salvar()
				if q[1] == "vol_som": Som.toca("moeda", -4)
				elif q[1] == "vol_motor": Som.amostra_motor())
		var gr := GridContainer.new(); gr.columns = 2; gr.add_theme_constant_override("h_separation", 10); gr.add_theme_constant_override("v_separation", 10); vb.add_child(gr)
		for q in [["vibra", "Vibração", "vibra"], ["replay", "Replay", "rebobinar"], ["fantasma", "Fantasma", "fantasma"], ["narrador", "Narrador", "microfone"]]:
			var on: bool = Jogo.d[q[0]]; var b := UI.botao("", "lima" if on else "escuro", func():
				Jogo.d[q[0]] = not Jogo.d[q[0]]; Jogo.salvar()
				if q[0] == "vibra": Som.vibra(60)
				_m(), q[2], 27, 82); b.size_flags_horizontal = SIZE_EXPAND_FILL; gr.add_child(b)
			var vx := UI.vb(-7); vx.size_flags_vertical = SIZE_SHRINK_CENTER; vx.size_flags_horizontal = SIZE_EXPAND_FILL; b.get_node("H").add_child(vx); vx.add_child(UI.rot(q[1], 26, UI.INK, UI.F_FOR)); vx.add_child(UI.rot("Ligado" if on else "Desligado", 20, Color("3f5a00") if on else UI.INK2, UI.F_FOR))
		vb.add_child(UI.rot("Fantasma: sua volta recorde correndo com você", 20, UI.INK2, UI.F_TXT, 1))
		var hq := UI.hb(10); vb.add_child(hq); var lq := UI.rot("Gráficos", 30, UI.INK); lq.size_flags_horizontal = SIZE_EXPAND_FILL; hq.add_child(lq)
		for i in range(-1, 3):
			var on: bool = Jogo.d.qual_auto if i < 0 else (not Jogo.d.qual_auto and int(Jogo.d.qualidade) == i)
			hq.add_child(UI.botao(["Leve", "Alto", "Ultra", "Auto"][i], "lima" if on else "escuro", func():
				Jogo.d.qual_auto = i < 0
				if i >= 0: Jogo.d.qualidade = i
				else: Jogo.d.q_teto = 3
				m.qualidade(); Jogo.salvar(); _m(), "", 24, 66))
		var nq: String = ["mínimo", "leve", "alto", "ultra"][m.nivel()]
		vb.add_child(UI.rot(("O jogo ajusta sozinho · agora no %s" % nq if Jogo.d.qual_auto else "Você escolheu o nível") + (" · última corrida a %d quadros/s" % int(Jogo.d.fps) if Jogo.d.fps > 0 else ""), 20, UI.INK2, UI.F_TXT, 1))
		vb.add_child(UI.botao("Nome e título do piloto", "azul", func(): fechar(); m.popup(Perfil.new(m)), "piloto", 26, 74))
		vb.add_child(UI.botao("Cópia do progresso", "roxo", func(): fechar(); m.popup(Copia.new(m)), "escudo_s", 26, 74))
		vb.add_child(UI.botao("Sobre e licenças", "escuro", func(): fechar(); m.popup(Sobre.new(m)), "", 23, 60))
		vb.add_child(UI.rot("Piloto Zero " + str(ProjectSettings.get_setting("application/config/version")), 20, UI.INK2, UI.F_TXT, 1))

# ================= LOJA =================
class Loja extends Base:
	func _ready() -> void:
		add_child(UI.fundo(Color("ffb21a"), Color("ff7a1f")))
		barra_topo(); titulo("LOJA", UI.PAPEL); barra_nav("loja")
		var sc := ScrollContainer.new(); sc.set_anchors_preset(PRESET_FULL_RECT); sc.offset_top = topo + 164; sc.offset_left = 16; sc.offset_right = -16; sc.offset_bottom = -NAV_ALT - 10; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; add_child(sc)
		var vb := UI.vb(16); vb.size_flags_horizontal = SIZE_EXPAND_FILL; sc.add_child(vb)
		if Dados.MODO_TESTE:
			vb.add_child(_tit("Só para você (modo teste)"))
			var h := UI.hb(12); vb.add_child(h)
			for q in [["moedas", 5000, "moeda"], ["gemas", 500, "gema"]]:
				var b := UI.botao("", "lima", func(): Jogo.ganhar(q[1] if q[0] == "moedas" else 0, q[1] if q[0] == "gemas" else 0); Jogo.salvar(); Som.toca("moeda"), q[2], 50, 104); b.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(b)
				var v := UI.vb(-8); v.size_flags_vertical = SIZE_SHRINK_CENTER; b.get_node("H").add_child(v); v.add_child(UI.rot("+" + UI.num(q[1]), 36, UI.INK, UI.F_GRA)); v.add_child(UI.rot("Grátis", 21, Color("3f5a00"), UI.F_FOR))
		vb.add_child(_tit("Vitrine do dia")); var vt := UI.hb(12); vb.add_child(vt); var vi := Jogo.ver_vitrine()
		for i in 3:
			var pc: Dictionary = vi.p[i]; var foi: bool = vi.ok[i]; var pv := UI.painel(UI.papel(), 12, 12); pv.size_flags_horizontal = SIZE_EXPAND_FILL; vt.add_child(pv); var vv := UI.vb(6); pv.add_child(vv)
			var tl := Garagem.tile(pc); tl.custom_minimum_size = Vector2(0, 150); vv.add_child(tl); vv.add_child(UI.rot(Dados.SLOT_INFO[pc.slot].nome, 23, UI.INK, UI.F_FOR, 1))
			var eq = Jogo.d.equip.get(pc.slot); var df: int = pc.v - (eq.v if eq else 0); vv.add_child(UI.rot("%s %+d" % [Dados.SLOT_INFO[pc.slot].attr, df], 21, Color("168a45") if df > 0 else (Color("d02a3a") if df < 0 else UI.INK2), UI.F_FOR, 1))
			if foi: tl.disabled = true; tl.add_theme_stylebox_override("disabled", tl.get_theme_stylebox("normal"))
			else: tl.pressed.connect(func(): Som.toca("clique", -6); m.provar_vitrine(i))
			if foi: vv.add_child(UI.rot("Comprada", 26, UI.INK2, UI.F_FOR, 1)); pv.modulate = Color(1, 1, 1, .6); continue
			vv.add_child(UI.custo(UI.botao("", "ouro", func():
				var er := Jogo.comprar_vitrine(i)
				if er != "": Som.toca("erro", -6); m.toast(er, UI.CORAL); return
				Som.toca("moeda"); m.popup(Revelar.new(m, [Jogo.d.inv.filter(func(x): return x.uid == pc.uid)[0]], "Vitrine do dia")); m.mostrar_loja(), "", 26, 68), "gema", str(Dados.VITRINE[i][1]), UI.TINTA, 28))
		vb.add_child(UI.rot("Muda todo dia. Toque na peça para ver no carro.", 21, UI.TINTA, UI.F_FOR, 1))
		vb.add_child(_tit("Caixas de peças"))
		var te := Dados.peca_teto(Jogo.d.liga)
		for q in [["Caixa Azul", te - 1, te - 1, 60, "3aa8ff"], ["Caixa Roxa", te - 1, te, 130, "a04bff"], ["Caixa Dourada", te, Dados.premio_teto(Jogo.d.liga), 300, "ffb01f"]]:
			q.append("3 peças de grau %d" % q[1] if q[1] == q[2] else "3 peças de grau %d ou %d" % [q[1], q[2]])
			var p := UI.painel(UI.papel(), 16, 12); vb.add_child(p); var h := UI.hb(18); p.add_child(h)
			h.add_child(UI.icone({"Caixa Azul": "caixa_azul", "Caixa Roxa": "caixa_roxa", "Caixa Dourada": "caixa_ouro"}[q[0]], 128))
			var v := UI.vb(2); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(v); v.add_child(UI.rot(q[0], 34, UI.INK, UI.F_GRA)); v.add_child(UI.rot(q[5], 23, UI.INK2))
			var b := UI.custo(UI.botao("", "ouro", func():
				if Jogo.d.inv.size() + 3 > Jogo.d.vagas: Som.toca("erro", -6); m.toast("Precisa de 3 vagas no inventário", UI.CORAL); return
				if not Jogo.pagar("gemas", q[3]): Som.toca("erro", -6); m.toast("Gemas insuficientes", UI.CORAL); return
				var r := []
				for i in 3: r.append(Jogo.nova_peca(randi_range(q[1], q[2])))
				Jogo.d.inv.append_array(r); Jogo._arrumar(); Jogo.salvar(); m.popup(Revelar.new(m, r, q[0])), "", 28, 78), "gema", str(q[3]), UI.TINTA, 30); b.custom_minimum_size.x = 150; h.add_child(b); b.size_flags_vertical = SIZE_SHRINK_CENTER
		vb.add_child(_tit("Trocar gemas por moedas"))
		var h2 := UI.hb(12); vb.add_child(h2)
		for q in [[20, 400], [80, 1800], [200, 5000]]:
			var p := UI.painel(UI.papel(), 12, 12); p.size_flags_horizontal = SIZE_EXPAND_FILL; h2.add_child(p); var v := UI.vb(6); p.add_child(v)
			v.add_child(UI.icone("moeda", 74)); v.add_child(UI.rot(UI.num(q[1]), 34, UI.INK, UI.F_GRA, 1))
			v.add_child(UI.custo(UI.botao("", "azul", func():
				if Jogo.pagar("gemas", q[0]): Jogo.ganhar(q[1]); Jogo.salvar(); Som.toca("moeda")
				else: Som.toca("erro", -6); m.toast("Gemas insuficientes", UI.CORAL), "", 26, 68), "gema", str(q[0])))
		vb.add_child(UI.esp(40))
		for b in sc.find_children("*", "Control", true, false): b.mouse_filter = MOUSE_FILTER_PASS if b.mouse_filter == MOUSE_FILTER_STOP else b.mouse_filter
	func _tit(t: String) -> Control:
		var s := UI.selo(t, UI.TINTA, 27, UI.LIMA); s.size_flags_horizontal = SIZE_SHRINK_BEGIN; return s

# ================= PASSE =================
class Passe extends Base:
	var _rol := 0
	func _ready() -> void: _m()
	func _m() -> void:
		for c in get_children(): remove_child(c); c.queue_free()
		add_child(UI.fundo(Color("ff6ba0"), Color("e0357a")))
		barra_topo(); titulo("PASSE", UI.PAPEL); barra_nav("")
		var v := UI.vb(14); v.set_anchors_preset(PRESET_FULL_RECT); v.offset_top = topo + 164; v.offset_left = 20; v.offset_right = -20; v.offset_bottom = -NAV_ALT - 8; add_child(v)
		var nv: int = Jogo.passe_nivel(); var h := UI.hb(14); v.add_child(h); h.add_child(UI.sombra(UI.rot("Nível %d" % nv, 34, UI.LIMA, UI.F_GRA), 12)); var b := Desenhos.Barra.new(20); b.v = 1.0 if nv >= 30 else (Jogo.d.passe_xp % 100) / 100.0; b.cor = UI.LIMA; h.add_child(b); h.add_child(UI.sombra(UI.rot("%d/100" % (Jogo.d.passe_xp % 100), 26, UI.TXT, UI.F_NUM), 8))
		var s1 := UI.selo("Missões", UI.TINTA, 27, UI.LIMA); s1.size_flags_horizontal = SIZE_SHRINK_BEGIN; v.add_child(s1)
		for i in Jogo.d.missoes.size():
			var mi: Dictionary = Jogo.d.missoes[i]; var d: Dictionary = Dados.MISSOES[mi.id]; var ok: bool = mi.p >= d.meta
			var p := UI.painel(UI.papel(UI.LIMA if ok else UI.PAPEL, 16, 5, false), 16, 8); v.add_child(p); var hm := UI.hb(14); p.add_child(hm); var vm := UI.vb(6); vm.size_flags_horizontal = SIZE_EXPAND_FILL; hm.add_child(vm)
			vm.add_child(UI.rot(d.txt % d.meta, 26, UI.INK, UI.F_FOR)); var hb := UI.hb(10); vm.add_child(hb); var ba := Desenhos.Barra.new(12); ba.v = float(mi.p) / d.meta; ba.cor = UI.CIANO; hb.add_child(ba); hb.add_child(UI.rot("%d/%d" % [mi.p, d.meta], 22, UI.INK2, UI.F_NUM))
			if ok: hm.add_child(UI.botao("+%d XP" % d.xp, "lima", func(): Jogo.coletar_missao(i); Som.toca("moeda"); _m(), "", 26, 66))
			else: hm.add_child(UI.rot("+%d XP" % d.xp, 26, UI.INK2, UI.F_NUM))
		var s2 := UI.selo("Recompensas", UI.TINTA, 27, UI.LIMA); s2.size_flags_horizontal = SIZE_SHRINK_BEGIN; v.add_child(s2)
		var sc := ScrollContainer.new(); sc.size_flags_vertical = SIZE_EXPAND_FILL; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; v.add_child(sc)
		var g := GridContainer.new(); g.columns = 4; g.size_flags_horizontal = SIZE_EXPAND_FILL; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 10); sc.add_child(g)
		for n in range(1, 31):
			var pr := Dados.premio_passe(n); var pego: bool = n in Jogo.d.passe_pego or float(n) in Jogo.d.passe_pego; var pode: bool = n <= nv and not pego
			var cor: Color = {"moedas": UI.OURO, "gemas": UI.CIANO, "peca": Color("8a3bff")}[pr.tipo]
			var t := Button.new(); t.mouse_filter = MOUSE_FILTER_PASS; t.custom_minimum_size = Vector2(0, 156); t.size_flags_horizontal = SIZE_EXPAND_FILL
			for k in ["normal", "hover", "pressed"]:
				var e := UI.est(UI.LIMA if pode else UI.PAPEL, UI.LIMA if pode else UI.PAPEL, 16)
				t.add_theme_stylebox_override(k, e)
			t.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
			var x := UI.vb(2); x.set_anchors_preset(PRESET_FULL_RECT); x.offset_top = 8; t.add_child(x); x.add_child(UI.rot(str(n), 22, UI.INK2, UI.F_NUM, 1)); x.add_child(UI.icone({"moedas": "moeda", "gemas": "gema", "peca": "motor"}[pr.tipo], 66, Color.WHITE if pr.tipo != "peca" else cor)); x.add_child(UI.rot("Grau %d" % mini(pr.qtd, Dados.premio_teto(Jogo.d.liga)) if pr.tipo == "peca" else UI.num(pr.qtd), 25, UI.INK, UI.F_NUM, 1))
			if pego: t.modulate = Color(1, 1, 1, .45); var ck := UI.icone("check", 60, UI.VERDE); ck.set_anchors_preset(PRESET_CENTER); ck.offset_left = -30; ck.offset_top = -30; t.add_child(ck)
			t.pressed.connect(func():
				var r: Dictionary = Jogo.pegar_passe(n)
				if r.is_empty(): return
				if r.has("erro"): m.toast(r.erro, UI.CORAL); return
				Som.toca("moeda"); _rol = sc.scroll_vertical; _m()
				if r.has("peca"): m.popup(Revelar.new(m, [r.peca], "Prêmio do passe")))
			g.add_child(t)
		(func(): if is_instance_valid(sc): sc.scroll_vertical = _rol).call_deferred()

# ================= PREPARAÇÃO =================
class Preparar extends Control:
	var m; var corpo: VBoxContainer; var pn: PanelContainer; var def: Dictionary; var sim: Corrida; var _g := false
	var copa := ""; var _trocou := false; var due := {}
	const OUTRA := 5
	func _init(main, cp := "", du := {}) -> void: m = main; copa = cp; due = du; set_anchors_preset(PRESET_FULL_RECT)
	func _ready() -> void:
		var f := UI.fundo(Color("7a4bff"), Color("4a22c8"), Vector2(.5, .5)); f.mouse_filter = MOUSE_FILTER_STOP; add_child(f)
		if copa != "": var cc: Color = Jogo.copa_info().cor; (f.material as ShaderMaterial).set_shader_parameter("a", cc); (f.material as ShaderMaterial).set_shader_parameter("b", cc.darkened(.35))
		elif Jogo.d.final or not due.is_empty(): (f.material as ShaderMaterial).set_shader_parameter("a", Color("ff5a4b")); (f.material as ShaderMaterial).set_shader_parameter("b", Color("c81f3a"))
		def = Jogo.sortear_pista(m.ultima_pista)
		if copa == "noite": def = Dados.pista("neon")
		if not due.is_empty(): def = Dados.pista(Dados.FICHA[due.nome][0])
		if m.forcar_pista != "": def = Dados.pista(m.forcar_pista)
		m.ultima_pista = def.id
		pn = UI.painel(null, 20, 18); pn.set_anchors_preset(PRESET_HCENTER_WIDE); pn.anchor_top = .5; pn.anchor_bottom = .5; pn.offset_left = 18; pn.offset_right = -24; pn.grow_vertical = GROW_DIRECTION_BOTH; add_child(pn)
		var bv := UI.botao("", "escuro", func(): if not _g: queue_free(), "voltar", 28, 62); bv.custom_minimum_size.x = 66; bv.position = Vector2(16, m.margem + 8); add_child(bv)
		corpo = UI.vb(13); pn.add_child(corpo)
		if copa == "noite" or not due.is_empty(): _pronto()
		else: _roleta()
	func _roleta() -> void:
		corpo.add_child(UI.rot("ONDE VAI SER?", 42, UI.INK, UI.F_GRA, 1))
		var ja := Control.new(); ja.custom_minimum_size = Vector2(0, 320); ja.clip_contents = true; corpo.add_child(ja)
		var fila := Control.new(); ja.add_child(fila); var L := 200.0; var alvo := 13
		var ab := Dados.pistas_abertas(Jogo.d.liga); var ix := maxi(0, ab.find(def))
		for i in 17:
			var d: Dictionary = ab[posmod(ix + i - alvo, ab.size())]; var c := Desenhos.Cartao.new(d, 5); c.position = Vector2(i * (L + 14), 10); c.size = Vector2(L, 300); fila.add_child(c)
			var l := UI.sombra(UI.rot(d.nome, 25, UI.TXT, UI.F_GRA, 1), 9); l.set_anchors_preset(PRESET_BOTTOM_WIDE); l.offset_top = -50; l.offset_bottom = -10; c.add_child(l)
		var q := Panel.new(); q.add_theme_stylebox_override("panel", UI.est(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 14, UI.CORAL, 10)); q.set_anchors_preset(PRESET_CENTER); q.offset_left = -L * .5 - 6; q.offset_right = L * .5 + 6; q.offset_top = -156; q.offset_bottom = 156; q.mouse_filter = MOUSE_FILTER_IGNORE; ja.add_child(q)
		await get_tree().process_frame
		if not is_instance_valid(ja): return
		var fim := -(alvo * (L + 14)) + ja.size.x * .5 - L * .5
		var ult := [0]
		var tw := create_tween(); tw.tween_method(func(x):
			fila.position.x = x; var k := int(-x / (L + 14))
			if k != ult[0]: ult[0] = k; Som.toca("clique", -10, 1.3), fim + (L + 14) * 11, fim, 1.7).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func(): Som.toca("perfeito")); tw.tween_interval(.4); tw.tween_callback(_pronto)
	func _pronto() -> void:
		for c in corpo.get_children(): corpo.remove_child(c); c.queue_free()
		var dp := Jogo.dados_piloto()
		if copa != "": dp["copa"] = copa; dp["chefe"] = ""
		if not due.is_empty(): dp["chefe"] = due.nome; dp["duelo"] = due.nv
		sim = Corrida.new(Desenhos.Cartao.pista(def), dp, Jogo.d.liga)
		if copa != "": corpo.add_child(Desenhos.Capa.new(Jogo.copa_info(), 220))
		if sim.chefe != "": corpo.add_child(_duelo()); Som.toca("duelo", -4)
		var ca := Desenhos.Cartao.new(def, 9); ca.custom_minimum_size = Vector2(0, 150 if sim.chefe != "" or copa != "" else 230); corpo.add_child(ca)
		var et := UI.selo(def.bonus, UI.LIMA, 23); et.position = Vector2(14, 12); ca.add_child(et)
		if Jogo.d.recordes.has(def.id): var rc := UI.selo("Seu recorde " + UI.tempo(Jogo.d.recordes[def.id]).replace(".", ","), UI.PAPEL, 21, UI.INK); rc.set_anchors_preset(PRESET_BOTTOM_LEFT); rc.grow_vertical = GROW_DIRECTION_BEGIN; rc.offset_left = 14; rc.offset_bottom = -16; ca.add_child(rc)
		if copa == "" and sim.chefe == "" and not _trocou and m.forcar_pista == "" and Dados.pistas_abertas(Jogo.d.liga).size() > 1:
			var bo := UI.custo(UI.botao("Outra", "escuro", func():
				if _g: return
				if not Jogo.pagar("gemas", OUTRA): Som.toca("erro", -6); m.toast("Gemas insuficientes", UI.CORAL); return
				def = Jogo.sortear_pista(def.id); m.ultima_pista = def.id; _trocou = true; Jogo.salvar()
				for c in corpo.get_children(): corpo.remove_child(c); c.queue_free()
				_roleta(), "", 23, 58), "gema", str(OUTRA), UI.INK, 24); bo.set_anchors_preset(PRESET_BOTTOM_RIGHT); bo.grow_horizontal = GROW_DIRECTION_BEGIN; bo.grow_vertical = GROW_DIRECTION_BEGIN; bo.offset_right = -14; bo.offset_bottom = -16; ca.add_child(bo)
		var hn := UI.hb(10); corpo.add_child(hn); var ln := UI.rot(def.nome, 38, UI.INK, UI.F_GRA); ln.size_flags_horizontal = SIZE_EXPAND_FILL; hn.add_child(ln); var ns: int = Jogo.d.pistas.get(def.id, 0)
		for i in 3: hn.add_child(Desafios.Selo.new(i, bool(ns & (1 << i)), 40))
		hn.add_child(UI.rot("%d voltas" % sim.voltas, 27, UI.INK2, UI.F_FOR))
		var ds := Jogo.semanal_de(def.id)
		if not ds.is_empty() and not ds.ok: corpo.add_child(Desafios.semana_pill(ds))
		var hp := UI.hb(12); corpo.add_child(hp); var ch: float = sim.chance_chuva; var agora: bool = sim.chuva > .3
		hp.add_child(UI.icone("chuva" if agora or ch > .5 else ("nuvem" if ch > .2 else "sol"), 40, UI.AZUL if agora or ch > .5 else Color("e08a00")))
		hp.add_child(UI.rot("Chovendo agora" if agora else "Chance de chuva: %d%%" % roundi(ch * 100), 26, UI.INK, UI.F_FOR)); hp.add_child(UI.mola()); hp.add_child(UI.rot("Você larga em %dº" % sim.eu.colocacao, 26, UI.INK, UI.F_FOR))
		var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 8); g.add_theme_constant_override("v_separation", 6); corpo.add_child(g)
		for c in sim.carros:
			var ch2: bool = c.nome == sim.chefe and sim.chefe != "" and not c.jogador; var eh: bool = c.nome == sim.nemesis and not c.jogador
			var fc: Color = UI.LIMA if c.jogador else (Color("ffb3ae") if eh or ch2 else UI.PAPEL2)
			var p := UI.painel(UI.est(fc, fc, 12, UI.TINTA, 3), 5, 4); p.size_flags_horizontal = SIZE_EXPAND_FILL; g.add_child(p); var h := UI.hb(8); p.add_child(h)
			h.add_child(UI.quadro(Jogo.rosto() if c.jogador else Dados.rival(c.nome).foto, c.cor, 48, 9))
			var l := UI.rot(c.nome, 23, UI.INK, UI.F_FOR); l.size_flags_horizontal = SIZE_EXPAND_FILL; l.clip_text = true; h.add_child(l)
			if eh or ch2: h.add_child(UI.icone("nemesis", 28, UI.CORAL.darkened(.2)))
			var hu: int = sim.humor.get(c.nome, 0)
			if not c.jogador and absi(hu) >= 2: h.add_child(Desafios.Rosto.new(hu))
			h.add_child(UI.rot(UI.dec(c.nota), 24, UI.INK, UI.F_NUM))
		for c in sim.carros: # quem está furioso ou respeita você manda recado antes da largada
			var hu: int = sim.humor.get(c.nome, 0)
			if c.jogador or absi(hu) < 2 or sim.chefe != "": continue
			corpo.add_child(Carreira.balao(Dados.rival(c.nome).foto, c.nome.to_upper() + ("  ·  vença e ganhe %d" % Jogo.premio_conta() if hu < 0 else "  ·  respeita você"), Dados.FALAS[c.nome][0 if hu < 0 else 1], Dados.humor_cor(hu), 84)); break
		var dd: Dictionary = Dados.DIAS[sim.dia]
		if dd.desc != "": var sd := UI.selo("%s: %s" % [dd.nome, dd.desc.to_lower()], UI.OURO, 22); sd.size_flags_horizontal = SIZE_SHRINK_CENTER; corpo.add_child(sd)
		var ha := UI.hb(10); corpo.add_child(ha); _acertos(ha)
		var hc := UI.hb(10); corpo.add_child(hc)
		sim.eu.composto = "chuva" if agora else ("duro" if Jogo.d.composto == "chuva" else Jogo.d.composto)
		_pneus(hc)
		corpo.add_child(UI.botao("PARA O GRID", "lima", _ir, "bandeira", 40, 104))
		UI.pop(pn, 0, .92)
	func _duelo() -> Control:
		var inf: Dictionary = Dados.LIGA_INFO[Dados.liga_idx(Jogo.d.liga)]; var v := UI.vb(6); var du := not due.is_empty()
		if du: inf = {"chefe": due.nome, "fala": Dados.FALAS[due.nome][0 if int(sim.humor.get(due.nome, 0)) < 1 else 1]}
		v.add_child(UI.rot("DUELO · %s" % Dados.DUELOS[due.nv - 1].nome.to_upper() if du else "FINAL DA LIGA %s" % Dados.LIGAS[Dados.liga_idx(Jogo.d.liga)].to_upper(), 32, UI.CORAL.darkened(.1), UI.F_GRA, 1))
		var h := UI.hb(14, 1); v.add_child(h); h.add_child(UI.quadro(Jogo.rosto(), UI.LIMA, 150)); var x := UI.sombra(UI.rot("VS", 62, UI.OURO, UI.F_GRA), 18); x.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(x); h.add_child(UI.quadro(Dados.rival(inf.chefe).foto, UI.CORAL, 150)); UI.pulsa(x, 1.1, .4)
		v.add_child(UI.rot("“%s”" % inf.fala, 24, UI.INK, UI.F_FOR, 1)); (v.get_child(-1) as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(UI.rot("%s de %s" % [["Chegue na frente", "Chegue ao pódio na frente", "Vença a corrida na casa"][due.nv - 1], inf.chefe] if du else "Chegue na frente de %s para subir de liga" % inf.chefe, 23, UI.INK2, UI.F_FOR, 1)); return v
	func _pneus(h: HBoxContainer) -> void:
		for c in h.get_children(): h.remove_child(c); c.queue_free()
		for k in Dados.COMPOSTOS: h.add_child(Hud.botao_pneu(k, sim.eu.composto == k, func(): sim.eu.composto = k; Jogo.d.composto = k; _pneus(h)))
	## Barra que mostra para que lado a pista puxa hoje, e os três acertos.
	func _acertos(h: HBoxContainer) -> void:
		for c in h.get_children(): h.remove_child(c); c.queue_free()
		if not Dados.ACERTOS.has(Jogo.d.acerto): Jogo.d.acerto = "meio"
		sim.acerto = Jogo.d.acerto
		var v := UI.vb(6); v.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(v)
		var hb := UI.hb(10); v.add_child(hb); hb.add_child(UI.rot("Retas", 21, UI.INK2, UI.F_FOR))
		var ba := Control.new(); ba.custom_minimum_size = Vector2(0, 30); ba.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(ba); var f: float = sim.favor(sim.chuva)
		ba.draw.connect(func():
			var w := ba.size.x; ba.draw_line(Vector2(0, 15), Vector2(w, 15), UI.TINTA, 14, true); ba.draw_line(Vector2(3, 15), Vector2(w - 3, 15), UI.PAPEL2, 7, true); ba.draw_line(Vector2(w * .5, 4), Vector2(w * .5, 26), UI.TINTA, 3)
			var x := clampf(w * (.5 - f / 3.0), 14, w - 14); ba.draw_circle(Vector2(x, 15), 14, UI.TINTA, true, -1, true); ba.draw_circle(Vector2(x, 15), 10, UI.CORAL, true, -1, true))
		hb.add_child(UI.rot("Curvas", 21, UI.INK2, UI.F_FOR))
		var hq := UI.hb(10); v.add_child(hq)
		for k in Dados.ACERTOS:
			var q: Dictionary = Dados.ACERTOS[k]; var sel: bool = sim.acerto == k
			var b := UI.botao("", "lima" if sel else "escuro", func(): Jogo.d.acerto = k; _acertos(h), "", 24, 82); b.size_flags_horizontal = SIZE_EXPAND_FILL; hq.add_child(b)
			var x := UI.vb(-4); x.size_flags_vertical = SIZE_SHRINK_CENTER; b.get_node("H").add_child(x); x.add_child(UI.rot(q.nome, 24, UI.INK, UI.F_FOR, 1)); x.add_child(UI.rot(q.desc, 18, UI.INK if sel else UI.INK2, UI.F_TXT, 1))
	func _ir() -> void:
		if _g: return
		_g = true; m.correr(sim)
