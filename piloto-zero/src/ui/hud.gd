class_name Hud
extends Control
## Interface da corrida: classificação, mapa, cartas, rádio, box, rebobinar, resultado.

signal sair(destino: String)
var v: Corrida3D
var sim: Corrida
var topo := 0.0
var tela_fx: ColorRect
var l_pos: Label; var l_volta: Label; var l_tempo: Label
var linhas := []
var mapa: Desenhos.Mapa
var feed: VBoxContainer
var l_vel: Label
var b_bat: Desenhos.Barra; var b_pneu: Desenhos.Barra; var l_pneu: Label; var i_pneu: TextureRect
var b_modos := []
var b_box: Button; var b_reb: Button; var b_auto: Button; var b_2x: Button
var ativas: HBoxContainer; var ativas_ui := {}
var painel: Control; var esq: Control; var dir: Control
var camada: Control         # cartas, rádio, box
var etiquetas := {}
var aviso_box: VBoxContainer
var l_aposta: Label
var _estado := "contagem"
var _t := 0.0
var _verde := false
var _q_largada := -9.0
var _radio_t := 0.0; var _radio_barra: Desenhos.Barra; var _radio_no: Control
var _box_no: Control; var _box_mira: Control; var _box_f := 0.0; var _box_tocou := false
var _cartas_no: Control
var _auto_t := 0.0
var _n := 0
var _slow := 1.0
var _vinheta := 0.0
var _tinta := Color("ff2a4a")
var _res: Control

func montar(vista: Corrida3D, margem: float) -> void:
	v = vista; sim = v.sim; topo = margem
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	tela_fx = ColorRect.new(); tela_fx.set_anchors_preset(PRESET_FULL_RECT); tela_fx.mouse_filter = MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new(); m.shader = preload("res://assets/shaders/tela.gdshader"); tela_fx.material = m
	add_child(tela_fx)
	var et := Control.new(); et.name = "Etiquetas"; et.set_anchors_preset(PRESET_FULL_RECT); et.mouse_filter = MOUSE_FILTER_IGNORE; add_child(et)
	for c in sim.carros:
		if c.jogador: continue
		var e := UI.est(Color(0.04, 0.06, 0.12, 0.78), Color(0.04, 0.06, 0.12, 0.78), 9, c.cor, 0)
		var p := UI.painel(e, 12, 3); p.mouse_filter = MOUSE_FILTER_IGNORE
		var h := UI.hb(7); p.add_child(h)
		var pt := ColorRect.new(); pt.color = c.cor; pt.custom_minimum_size = Vector2(6, 20); pt.size_flags_vertical = SIZE_SHRINK_CENTER; pt.mouse_filter = MOUSE_FILTER_IGNORE; h.add_child(pt)
		if c.nome == sim.nemesis: h.add_child(UI.icone("nemesis", 24, UI.CORAL))
		h.add_child(UI.rot(c.nome, 22, UI.TXT, UI.F_FOR))
		et.add_child(p); etiquetas[c.id] = p; p.visible = false
	_esquerda(); _direita(); _baixo()
	aviso_box = UI.vb(8); aviso_box.set_anchors_preset(PRESET_TOP_WIDE); aviso_box.offset_top = topo + 480; aviso_box.alignment = BoxContainer.ALIGNMENT_BEGIN; add_child(aviso_box)
	camada = Control.new(); camada.set_anchors_preset(PRESET_FULL_RECT); camada.mouse_filter = MOUSE_FILTER_IGNORE; add_child(camada)
	v.terminou_filme.connect(_filme_fim)
	_contagem()

func _esquerda() -> void:
	esq = UI.vb(10); esq.position = Vector2(20, topo + 8); add_child(esq)
	var h := UI.hb(12); esq.add_child(h)
	l_pos = UI.sombra(UI.rot("8", 112, UI.TXT, UI.F_TIT), 10); l_pos.custom_minimum_size = Vector2(66, 96); l_pos.add_theme_constant_override("line_spacing", -20); h.add_child(l_pos)
	var tot := UI.sombra(UI.rot("/8", 46, UI.LIMA, UI.F_TIT), 8); tot.size_flags_vertical = SIZE_SHRINK_END; h.add_child(tot)
	var vv := UI.vb(-4); vv.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(vv)
	l_volta = UI.sombra(UI.rot("VOLTA 1/3", 32, UI.TXT, UI.F_NUM)); vv.add_child(l_volta)
	l_tempo = UI.sombra(UI.rot("0:00,00", 32, UI.TXT2, UI.F_NUM)); vv.add_child(l_tempo)
	var e := UI.est(Color("0d1430d0"), Color("0d1430a0"), 12, Color(1, 1, 1, 0.10), 1.5); e.chanfro = 18
	var p := UI.painel(e, 6, 6); p.custom_minimum_size.x = 284; p.size_flags_horizontal = SIZE_SHRINK_BEGIN; esq.add_child(p); p.mouse_filter = MOUSE_FILTER_IGNORE
	var vb := UI.vb(0); p.add_child(vb)
	for i in 8:
		var li := PanelContainer.new(); li.mouse_filter = MOUSE_FILTER_IGNORE; vb.add_child(li)
		var hh := UI.hb(8); li.add_child(hh)
		var cr := ColorRect.new(); cr.custom_minimum_size = Vector2(6, 26); cr.size_flags_vertical = SIZE_SHRINK_CENTER; cr.mouse_filter = MOUSE_FILTER_IGNORE; hh.add_child(cr)
		var a := UI.rot(str(i + 1), 24, UI.TXT, UI.F_NUM); a.custom_minimum_size.x = 14; hh.add_child(a)
		var b := UI.rot("", 23, UI.TXT, UI.F_FOR); b.size_flags_horizontal = SIZE_EXPAND_FILL; b.clip_text = true; hh.add_child(b)
		var c := UI.rot("", 23, UI.TXT2, UI.F_NUM, 2); hh.add_child(c)
		linhas.append({"p": li, "cor": cr, "n": a, "nome": b, "gap": c})

func _direita() -> void:
	dir = UI.vb(8); dir.set_anchors_preset(PRESET_TOP_RIGHT); dir.offset_left = -290; dir.offset_right = -20; dir.offset_top = topo + 10; add_child(dir)
	mapa = Desenhos.Mapa.new(sim.pista, 6.0); mapa.custom_minimum_size = Vector2(230, 170); mapa.size_flags_horizontal = SIZE_SHRINK_END; dir.add_child(mapa)
	var l := UI.sombra(UI.rot(sim.pista.info.nome, 26, UI.TXT, UI.F_TIT, 2)); dir.add_child(l)
	l_aposta = UI.sombra(UI.rot("", 26, UI.OURO, UI.F_FOR, 2)); l_aposta.visible = false; dir.add_child(l_aposta)
	feed = UI.vb(6); dir.add_child(feed)

func _baixo() -> void:
	painel = UI.vb(10); painel.set_anchors_preset(PRESET_BOTTOM_WIDE); painel.offset_left = 20; painel.offset_right = -20; painel.offset_bottom = -26; painel.offset_top = -26; painel.grow_vertical = GROW_DIRECTION_BEGIN; add_child(painel)
	ativas = UI.hb(12, 1); painel.add_child(ativas)
	var lin := UI.hb(16); painel.add_child(lin)
	var vv := UI.vb(-10); vv.custom_minimum_size.x = 150; lin.add_child(vv)
	l_vel = UI.sombra(UI.rot("0", 78, UI.TXT, UI.F_TIT, 1), 8); vv.add_child(l_vel); vv.add_child(UI.sombra(UI.rot("KM/H", 22, UI.TXT2, UI.F_NUM, 1)))
	var g := UI.vb(8); g.size_flags_horizontal = SIZE_EXPAND_FILL; g.size_flags_vertical = SIZE_SHRINK_CENTER; lin.add_child(g)
	var h1 := UI.hb(10); g.add_child(h1); h1.add_child(UI.icone("raio", 32, UI.CIANO)); b_bat = Desenhos.Barra.new(22); b_bat.gomos = 14; b_bat.cor = UI.CIANO; b_bat.fundo = Color(0.05, 0.08, 0.16, 0.6); h1.add_child(b_bat)
	var h2 := UI.hb(10); g.add_child(h2); i_pneu = UI.icone("pneus", 32); h2.add_child(i_pneu); b_pneu = Desenhos.Barra.new(22); b_pneu.fundo = Color(0.05, 0.08, 0.16, 0.6); h2.add_child(b_pneu); l_pneu = UI.sombra(UI.rot("100%", 24, UI.TXT, UI.F_NUM, 2)); l_pneu.custom_minimum_size.x = 58; h2.add_child(l_pneu)
	var hm := UI.hb(8); painel.add_child(hm)
	for i in 3:
		var b := UI.botao(["Poupar", "Normal", "Ataque"][i], "escuro", _modo.bind(i), ["escudo_s", "pneus", "raio"][i], 28, 82)
		b.size_flags_horizontal = SIZE_EXPAND_FILL; b.toggle_mode = false; hm.add_child(b); b_modos.append(b)
	var hb := UI.hb(8); painel.add_child(hb)
	b_reb = UI.botao("Rebobinar", "roxo", _rebobinar, "rebobinar", 26, 74); b_reb.size_flags_horizontal = SIZE_EXPAND_FILL; b_reb.size_flags_stretch_ratio = 1.5; hb.add_child(b_reb)
	b_box = UI.botao("Box", "azul", _abrir_box, "box", 26, 74); b_box.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(b_box)
	b_auto = UI.botao("Auto", "escuro", _auto, "auto", 26, 74); hb.add_child(b_auto)
	b_2x = UI.botao("", "escuro", _dobro, "rapido", 28, 74); b_2x.custom_minimum_size.x = 78; hb.add_child(b_2x)
	sim.auto = Jogo.d.auto
	_marca_modo(); _marca_auto()

func _liga(b: Button, on: bool, cor: Color) -> void:
	for k in ["normal", "hover"]:
		var e: Estilo = b.get_theme_stylebox(k)
		e.a = cor if on else Color("1c2542e0"); e.b = cor.darkened(0.28) if on else Color("121930e0"); e.borda = cor.lightened(0.5) if on else Color("52608f")
		e.brilho = Color(cor, 0.5) if on else Color(0, 0, 0, 0)
	for f in b.get_node("H").get_children():
		if f is Label: f.add_theme_color_override("font_color", UI.TINTA if on and cor.get_luminance() > 0.45 else UI.TXT)
		else: f.modulate = UI.TINTA if on and cor.get_luminance() > 0.45 else UI.TXT
	b.queue_redraw()

func _marca_modo() -> void:
	for i in 3: _liga(b_modos[i], sim.eu.modo == i, [UI.VERDE, UI.TXT, UI.CORAL][i])
func _marca_auto() -> void:
	_liga(b_auto, sim.auto, UI.LIMA); _liga(b_2x, Jogo.d.vel2, UI.LIMA)
func _modo(i: int) -> void:
	if i == 2 and sim.eu.bateria < 0.08:
		Som.toca("erro", -6); avisar("Bateria vazia", UI.CORAL); return
	sim.eu.modo = i; _marca_modo()
func _auto() -> void:
	Jogo.d.auto = not Jogo.d.auto; sim.auto = Jogo.d.auto; _auto_t = 1.2; _marca_auto()
	avisar("Automático ligado: eu decido por você" if sim.auto else "Você está no comando", UI.LIMA)
func _dobro() -> void:
	Jogo.d.vel2 = not Jogo.d.vel2; _marca_auto()

func avisar(t: String, cor := UI.TXT, icon := "", tam := 34) -> void:
	while aviso_box.get_child_count() > 2: 
		var x := aviso_box.get_child(0); aviso_box.remove_child(x); x.queue_free()
	var e := UI.est(Color("0b1020d8"), Color("0b1020d8"), 12, Color(cor, 0.8), 2); e.chanfro = 14
	var p := UI.painel(e, 22, 8); p.size_flags_horizontal = SIZE_SHRINK_CENTER; p.mouse_filter = MOUSE_FILTER_IGNORE
	var h := UI.hb(10); p.add_child(h)
	if icon != "": h.add_child(UI.icone(icon, tam * 1.25, Color.WHITE if icon.begins_with("c_") else cor))
	h.add_child(UI.rot(t, tam, cor, UI.F_FOR)); aviso_box.add_child(p)
	UI.pop.call_deferred(p)
	var tw := p.create_tween(); tw.tween_interval(1.9); tw.tween_property(p, "modulate:a", 0.0, .3); tw.tween_callback(p.queue_free)

func noticia(a: String, ca: Color, icon: String, b: String, cb: Color) -> void:
	while feed.get_child_count() > 3:
		var x := feed.get_child(0); feed.remove_child(x); x.queue_free()
	var p := UI.painel(UI.est(Color("0b102000"), Color("0b1020c0"), 8, Color(0, 0, 0, 0), 0), 8, 2); p.size_flags_horizontal = SIZE_SHRINK_END; p.mouse_filter = MOUSE_FILTER_IGNORE
	var h := UI.hb(7); p.add_child(h)
	h.add_child(UI.rot(a, 21, ca, UI.F_FOR)); h.add_child(UI.icone(icon, 30)); 
	if b != "": h.add_child(UI.rot(b, 21, cb, UI.F_FOR))
	feed.add_child(p)
	var tw := p.create_tween(); tw.tween_property(p, "modulate:a", 1.0, .15).from(0.0); tw.tween_interval(3.2); tw.tween_property(p, "modulate:a", 0.0, .3); tw.tween_callback(p.queue_free)

# ---------- contagem e largada ----------
func _contagem() -> void:
	_estado = "contagem"; _t = -0.6 if not Jogo.sem_salvar else 1.0
	painel.visible = false
	var b := UI.botao("ACELERE NO VERDE", "coral", _tocar_largada, "", 44, 150); b.name = "Largada"
	b.set_anchors_preset(PRESET_BOTTOM_WIDE); b.offset_left = 40; b.offset_right = -40; b.offset_top = -240; b.offset_bottom = -90
	camada.add_child(b)

func _tocar_largada() -> void:
	if _q_largada > -5.0: return
	if not _verde:
		_q_largada = -1.0; Som.toca("erro"); avisar("Queimou a largada!", UI.CORAL)
		UI.texto(camada.get_node("Largada"), "QUEIMOU…")
	else:
		var r := _t - _t_verde
		_q_largada = clampf(1.15 - r * 1.3, 0.15, 1.0)
		_ir_largada()
		avisar("LARGADA PERFEITA  %s s" % UI.dec(r, 2) if r < 0.42 else "Reação %s s" % UI.dec(r, 2), UI.LIMA if r < 0.42 else UI.TXT)
		if r < 0.42: Som.toca("perfeito")

var _t_verde := 0.0
var _luzes := 0
func _tick_contagem(dt: float) -> void:
	_t += dt
	var n := clampi(int(_t / 0.62), 0, 5)
	if n > _luzes:
		_luzes = n; v.mundo.semaforo(n); Som.toca("bip", -4)
		if n == 5: _t_verde = _t + randf_range(0.5, 1.3)
	if _luzes == 5 and not _verde and _t >= _t_verde:
		_verde = true; _t_verde = _t; v.mundo.semaforo(5, true); Som.toca("largada"); Som.vibra(40)
		var b: Button = camada.get_node("Largada")
		_liga(b, true, UI.VERDE); 
		if _q_largada < -5.0: UI.texto(b, "ACELERA!")
	if _verde and _t > _t_verde + (0.75 if not sim.auto else 0.3):
		_ir_largada()

func _ir_largada() -> void:
	if _estado != "contagem": return
	_estado = "corrida"
	sim.largar(_q_largada if _q_largada > -5.0 else 0.35)
	camada.get_node("Largada").queue_free()
	painel.visible = true; painel.modulate.a = 0.0
	create_tween().tween_property(painel, "modulate:a", 1.0, .4)
	v.perseguir(); Som.musica("corrida"); Som.toca("nitro", -8)
	if not Jogo.d.tutorial:
		avisar("O carro anda sozinho. Você decide a estratégia!", UI.LIMA, "", 28)

# ---------- laço ----------
func _process(dt: float) -> void:
	if sim == null or not is_instance_valid(v) or not v.is_inside_tree(): return
	_n += 1
	match _estado:
		"contagem": _tick_contagem(dt)
		"cartas":
			if sim.auto:
				_auto_t -= dt
				if _auto_t <= 0.0: _pegar(sim.melhor_oferta())
	_eventos()
	_radio(dt)
	_boxe(dt)
	var esc := 2.0 if Jogo.d.vel2 else 1.0
	if not sim.radio.is_empty() and _radio_no: esc = 0.35
	if _estado == "fim": esc = 0.4 if _t < 1.2 else 1.0
	if sim.eu.box_fase == 2: esc = 1.0
	v.escala = esc
	if _estado == "fim":
		_t += dt
		if _t > 1.2 and v.modo_cam != "podio": v.podio(); v.confete() if sim.eu.colocacao <= 3 else null
		if _t > 2.6 and _res == null: _resultado()
	_pintar(dt)

func _pintar(dt: float) -> void:
	var eu := sim.eu
	_vinheta = maxf(0.0, _vinheta - dt * 1.4)
	var m: ShaderMaterial = tela_fx.material
	m.set_shader_parameter("vel", (1.0 if eu.boost_t > 0.0 else 0.0) if not v.pausado and _estado == "corrida" else 0.0)
	m.set_shader_parameter("tinta", Color(_tinta, _vinheta * 0.6) if _vinheta > 0 else (Color("e02040", 0.0) if eu.modo != 2 or _estado != "corrida" else Color("ff5a20", 0.16)))
	l_vel.text = str(int(eu.v * 3.6))
	b_bat.v = eu.bateria; b_pneu.v = eu.pneu
	b_pneu.cor = UI.VERDE if eu.pneu > 0.5 else (UI.OURO if eu.pneu > 0.25 else UI.CORAL)
	l_pneu.text = "%d%%" % int(eu.pneu * 100)
	i_pneu.modulate = Dados.COMPOSTOS[eu.composto].cor
	l_tempo.text = UI.tempo(maxf(0.0, sim.tempo)).replace(".", ",")
	if _n % 6 == 0:
		l_pos.text = str(eu.colocacao); l_volta.text = "VOLTA %d/%d" % [clampi(int(maxf(eu.s, 0) / sim.pista.L) + 1, 1, sim.voltas), sim.voltas]
		for i in 8:
			var c := sim.ordem[i]; var li: Dictionary = linhas[i]
			li.cor.color = c.cor; li.nome.text = c.nome
			li.gap.text = "LÍDER" if i == 0 else ("BOX" if c.box_fase > 0 else "+" + UI.dec(sim.diferenca(c)))
			var est: StyleBox
			if c.jogador: est = UI.est(Color("e6ff70"), Color("b9e628"), 6, Color(0, 0, 0, 0), 0)
			else: est = UI.est(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 6, Color(0, 0, 0, 0), 0)
			if li.get("j", null) != c.jogador:
				(est as Estilo).margens(8, 2); li.p.add_theme_stylebox_override("panel", est); li.j = c.jogador
				for k in ["n", "nome", "gap"]: li[k].add_theme_color_override("font_color", UI.TINTA if c.jogador else (UI.TXT if k != "gap" else UI.TXT2))
			if c.nome == sim.nemesis: li.nome.add_theme_color_override("font_color", UI.CORAL)
			elif not c.jogador: li.nome.add_theme_color_override("font_color", UI.TXT)
		_ver_ativas()
		b_reb.disabled = not sim.pode_rebobinar() or _estado != "corrida"
		b_reb.modulate.a = 0.45 if b_reb.disabled else 1.0
		UI.texto(b_reb, "Rebobinar" + (" ×%d" % sim.rebobinas if sim.rebobinas != 1 else ""))
		b_box.modulate.a = 1.0 if sim.pode_box() else 0.4
		var marcado := eu.box_pedido != ""
		if b_box.get_meta("m", false) != marcado:
			b_box.set_meta("m", marcado); _liga(b_box, marcado, UI.OURO); UI.texto(b_box, "No box" if marcado else "Box")
		if sim.auto or eu.modo != get_meta("modo", -1): set_meta("modo", eu.modo); _marca_modo()
		l_aposta.visible = not sim.aposta.is_empty()
		if l_aposta.visible: l_aposta.text = "Aposta: %d/%d  ·  %d s" % [sim.ultrapassagens - sim.aposta.base, sim.aposta.meta, int(sim.aposta.t)]
	if _n % 2 == 0:
		mapa.carros = []
		for i in range(7, -1, -1):
			var c := sim.ordem[i]
			if not c.jogador: mapa.carros.append([v.carros[c.id].position, c.cor, 5.0])
		mapa.carros.append([v.carros[eu.id].position, UI.LIMA, 8.0]); mapa.queue_redraw()
	# etiquetas sobre os rivais
	var mostra := _estado in ["corrida", "contagem"] and v.filme.is_empty()
	var usados: Array[Rect2] = []
	for i in 8:
		var c: Corrida.Carro = sim.ordem[7 - i]
		if c.jogador: continue
		var e: Control = etiquetas[c.id]; var g := c.s - eu.s
		var w := v.carros[c.id].global_position + Vector3.UP * 1.75
		e.visible = mostra and g > 1.0 and g < 110.0 and not v.cam.is_position_behind(w)
		if e.visible:
			var esc := clampf(1.15 - g / 110.0, 0.42, 1.0); e.scale = Vector2(esc, esc)
			var q := v.cam.unproject_position(w) - Vector2(e.size.x * 0.5, e.size.y) * esc
			var r := Rect2(q, e.size * esc)
			for u in usados:
				if u.intersects(r): r.position.y = u.position.y - r.size.y - 3
			usados.append(r); e.position = r.position; e.modulate.a = clampf((110.0 - g) / 30.0, 0, 1)

func _ver_ativas() -> void:
	var eu := sim.eu
	for id in ativas_ui.keys():
		if not eu.recarga.has(id): ativas_ui[id].no.queue_free(); ativas_ui.erase(id)
	for id in eu.recarga:
		if not ativas_ui.has(id):
			var b := Button.new(); b.custom_minimum_size = Vector2(104, 104)
			var cor: Color = Dados.RAR_COR[eu.cartas[id].rar]
			for k in ["normal", "hover", "pressed", "focus", "disabled"]:
				var e := UI.est(Color("202b52f0"), Color("0f1530f0"), 20, cor, 3); b.add_theme_stylebox_override(k, e)
			var ic := UI.icone("c_" + id, 72); ic.position = Vector2(16, 16); ic.size = Vector2(72, 72); b.add_child(ic)
			var cob := ColorRect.new(); cob.color = Color(0.03, 0.05, 0.12, 0.72); cob.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(cob)
			var l := UI.sombra(UI.rot("", 34, UI.TXT, UI.F_NUM, 1), 8); l.set_anchors_preset(PRESET_FULL_RECT); b.add_child(l)
			b.pressed.connect(func(): UI._aperta(b); if not sim.tocar_ativa(id): Som.toca("erro", -10))
			ativas.add_child(b); UI.pop.call_deferred(b); ativas_ui[id] = {"no": b, "cob": cob, "l": l, "cor": cor}
		var a: Dictionary = ativas_ui[id]; var r: float = eu.recarga[id]; var pronto := r <= 0.0
		var f := clampf(r / sim.recarga_total(eu, id), 0.0, 1.0)
		a.cob.position = Vector2(4, 4); a.cob.size = Vector2(96, 96 * f); a.l.text = "" if pronto else str(ceili(r))
		var e: Estilo = a.no.get_theme_stylebox("normal")
		if a.get("p", null) != pronto:
			a.p = pronto; e.brilho = Color(a.cor, 0.9) if pronto else Color(0, 0, 0, 0); e.borda = a.cor if pronto else a.cor.darkened(0.4)
			(a.no.get_theme_stylebox("hover") as Estilo).brilho = e.brilho; a.no.queue_redraw()
			if pronto: UI._aperta(a.no)

func _nome(c: Corrida.Carro) -> String: return "VOCÊ" if c.jogador else c.nome
func _cn(c: Corrida.Carro) -> Color: return UI.LIMA if c.jogador else UI.TXT

func _eventos() -> void:
	while not sim.eventos.is_empty():
		var e: Dictionary = sim.eventos.pop_front()
		match e.t:
			"portao": _abrir_cartas()
			"carta":
				if not e.c.jogador and e.rar >= 2: noticia(e.c.nome, UI.TXT, "c_" + e.id, Dados.RARIDADE[e.rar], Dados.RAR_COR[e.rar])
			"fusao":
				var f: Dictionary = Dados.FUSOES[e.id]
				if e.c.jogador: _mostrar_fusao(f)
				else: noticia(e.c.nome, UI.TXT, "c_" + f.a, f.nome, UI.LIMA)
			"usou":
				var perto := absf(e.c.s - sim.eu.s) < 90.0
				if e.c.jogador or perto:
					var som := {"nitro": "nitro", "foguete": "vento", "emp": "emp", "oleo": "oleo", "escudo": "escudo", "ima": "ima"}
					Som.toca(som[e.id], 0.0 if e.c.jogador else -12.0)
					if e.id == "emp": v.onda(e.c, Color("b15cff"))
					if e.id == "ima": v.onda(e.c, Color("ff4b5f"), 9)
				if e.c.jogador:
					if e.manual: avisar(Dados.CARTAS[e.id].nome + "  +40%", UI.LIMA, "c_" + e.id, 30)
					if e.id == "nitro": Som.vibra(60); v.tremor = 0.35
			"golpe":
				var pl := false
				if e.id == "foguete" and e.de != e.em: v.foguete(e.de, e.em)
				elif e.id in ["oleo", "espelho"]: v.faisca(e.em)
				if e.em.jogador:
					pl = true; Som.vibra(140); v.tremor = 0.6; _vinheta = 1.0; _tinta = Color("ff2a4a")
					avisar("%s te acertou!" % e.de.nome, UI.CORAL, "c_" + ("escudo" if e.id == "espelho" else e.id), 30)
				elif e.de.jogador and e.id != "ima": avisar("Acertou %s!" % e.em.nome, UI.OURO, "c_" + ("escudo" if e.id == "espelho" else e.id), 30)
				if e.id != "ima" and (e.id != "emp" or pl or e.de.jogador): noticia(_nome(e.de), _cn(e.de), "c_" + ("escudo" if e.id == "espelho" else e.id), _nome(e.em), _cn(e.em))
				if e.id in ["foguete", "oleo"]: 
					var vol := -2.0 if pl or e.de.jogador else -16.0
					get_tree().create_timer(.36).timeout.connect(func(): Som.toca("explosao", vol))
			"bloqueou":
				v.onda(e.em, UI.CIANO, 5); Som.toca("escudo", 0.0 if e.em.jogador else -14.0, 1.4)
				if e.em.jogador: avisar("BLOQUEADO!", UI.CIANO, "c_escudo")
			"passei": Som.toca("vento", -5, 1.2); noticia("VOCÊ", UI.LIMA, "seta_cima", e.o.nome, UI.TXT)
			"faisca": v.faisca(e.a); Som.toca("batida", -10)
			"poder": Som.toca("vento", -8, 1.5)
			"volta":
				if e.n <= sim.voltas: avisar(("ÚLTIMA VOLTA!" if e.n == sim.voltas else "Volta %d" % e.n) + "   " + UI.tempo(e.tempo).replace(".", ","), UI.OURO if e.n == sim.voltas else UI.TXT)
				Som.toca("torcida", -6); v.mundo.mat_torcida.set_shader_parameter("festa", 1.0)
			"chuva": avisar("Começou a chover!" if e.on else "A pista está secando", UI.CIANO, "chuva" if e.on else "sol")
			"sem_bateria": avisar("Bateria esgotada", UI.CORAL, "raio"); _marca_modo()
			"sem_alvo": avisar("Ninguém ao alcance", UI.TXT2)
			"aposta":
				if e.ok: avisar("Aposta ganha! +%d" % e.premio, UI.OURO, "moeda"); Som.toca("moeda")
				else: avisar("Aposta perdida", UI.TXT2)
			"radio": _abrir_radio()
			"radio_fim": avisar(e.msg, UI.TXT, "radio", 28); _marca_modo()
			"box_parou":
				if e.c.jogador: _abrir_pit()
			"box_saiu":
				v.trocar_pneu(e.c)
				if e.c.jogador: Som.toca("nitro", -6)
			"chegou":
				if e.c.jogador: pass
				elif _estado == "corrida" and e.c.colocacao == 1: noticia(e.c.nome, UI.TXT, "trofeu", "venceu", UI.OURO)
			"fim": _chegada()

# ---------- cartas ----------
func _abrir_cartas() -> void:
	if sim.radio: sim.responder(false, true)
	_fechar_radio()
	_estado = "cartas"; v.pausado = true; v.modo_cam = "escolha"; _auto_t = 0.9 if not Jogo.d.vel2 else 0.45
	Som.toca("carta")
	_desenha_cartas()

func _desenha_cartas() -> void:
	if _cartas_no: _cartas_no.queue_free()
	_cartas_no = Control.new(); _cartas_no.set_anchors_preset(PRESET_FULL_RECT); camada.add_child(_cartas_no)
	var f := ColorRect.new(); f.color = Color(0.02, 0.03, 0.09, 0.50); f.set_anchors_preset(PRESET_FULL_RECT); _cartas_no.add_child(f)
	var vb := UI.vb(16); vb.set_anchors_preset(PRESET_HCENTER_WIDE); vb.anchor_top = 0.36; vb.anchor_bottom = 0.36; vb.offset_left = 18; vb.offset_right = -18; _cartas_no.add_child(vb)
	var h := UI.hb(10); vb.add_child(h)
	h.add_child(UI.sombra(UI.rot("ESCOLHA UMA CARTA", 40, UI.TXT, UI.F_TIT))); h.add_child(UI.mola())
	h.add_child(UI.sombra(UI.rot("%d/%d" % [sim.eu.portao, sim.voltas * sim.pista.portoes.size()], 36, UI.LIMA, UI.F_NUM)))
	var hc := UI.hb(12); vb.add_child(hc)
	for i in sim.oferta.size():
		var c := carta(sim.oferta[i], sim.eu); hc.add_child(c)
		c.pressed.connect(_pegar.bind(i)); UI.pop.call_deferred(c, i * 0.06)
	var hh := UI.hb(12); vb.add_child(hh)
	# cartas que o jogador já tem
	var g := UI.hb(6); g.size_flags_horizontal = SIZE_EXPAND_FILL; hh.add_child(g)
	for id in sim.eu.cartas:
		var p := UI.painel(UI.est(Color("141c38e0"), Color("0c1226e0"), 10, Dados.RAR_COR[sim.eu.cartas[id].rar], 2), 5, 5); g.add_child(p); p.add_child(UI.icone("c_" + id, 40))
	if sim.trocas > 0:
		var b := UI.botao("Trocar ×%d" % sim.trocas, "azul", func():
			if _estado == "cartas" and sim.trocar_cartas(): Som.toca("carta"); _desenha_cartas(), "dado", 26, 68)
		hh.add_child(b)

static func carta(q: Dictionary, c: Corrida.Carro = null) -> Button:
	var d: Dictionary = Dados.CARTAS[q.id]; var cor: Color = Dados.RAR_COR[q.rar]
	var b := Button.new(); b.custom_minimum_size = Vector2(0, 430); b.size_flags_horizontal = SIZE_EXPAND_FILL; b.size_flags_stretch_ratio = 1.0
	for k in ["normal", "hover", "pressed", "focus"]:
		if k == "focus": b.add_theme_stylebox_override(k, StyleBoxEmpty.new()); continue
		var e := UI.est(cor.darkened(0.55).lerp(Color("1a2344"), 0.45), Color("0a0f22"), 22, cor, 3.5); e.chanfro = 30
		if q.rar >= 1: e.brilho = Color(cor, 0.25 + q.rar * 0.2); e.brilho_t = 10 + q.rar * 5
		if k == "pressed": e.a = cor.darkened(0.3)
		b.add_theme_stylebox_override(k, e)
	var v := UI.vb(6); v.set_anchors_preset(PRESET_FULL_RECT); v.offset_left = 12; v.offset_right = -12; v.offset_top = 14; v.offset_bottom = -14; b.add_child(v)
	var fx := UI.est(cor, cor.darkened(0.12), 9, Color(1, 1, 1, .4), 0); fx.chanfro = 12
	var p := UI.painel(fx, 8, 3); p.mouse_filter = MOUSE_FILTER_IGNORE; v.add_child(p)
	p.add_child(UI.rot("%s · %s" % [Dados.RARIDADE[q.rar], "Ativa" if d.tipo == "A" else "Passiva"], 21, UI.TINTA, UI.F_FOR, 1))
	v.add_child(UI.esp(2)); v.add_child(UI.icone("c_" + q.id, 104))
	var n := UI.rot(d.nome, 31, UI.TXT, UI.F_TIT, 1); n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(n)
	var ds := UI.rot(d.desc, 21, UI.TXT2, UI.F_TXT, 1); ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; ds.size_flags_vertical = SIZE_EXPAND_FILL; v.add_child(ds)
	var val: float = d.v[q.rar]
	var tx := UI.rot(d.txt % roundi(val), 24, cor.lightened(0.25), UI.F_FOR, 1); tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(tx)
	if q.fusao != "":
		var ef := UI.est(UI.LIMA, Color("a6d41a"), 9, Color(1, 1, 1, .5), 0); ef.brilho = Color(UI.LIMA, .7)
		var pf := UI.painel(ef, 6, 3); v.add_child(pf); pf.mouse_filter = MOUSE_FILTER_IGNORE
		pf.add_child(UI.rot("FUSÃO!", 25, UI.TINTA, UI.F_TIT, 1)); UI.pulsa(pf, 1.05, .35)
	else:
		var hp := UI.hb(6, 1); v.add_child(hp)
		for k in 3:
			var on: bool = k < q.lv
			var r := UI.painel(UI.est(cor if on else Color("1a2240"), cor.darkened(.2) if on else Color("1a2240"), 5, cor.darkened(.3), 1.5), 0, 0); r.custom_minimum_size = Vector2(44, 14); r.mouse_filter = MOUSE_FILTER_IGNORE; hp.add_child(r)
	return b

func _pegar(i: int) -> void:
	if _estado != "cartas" or i >= sim.oferta.size(): return
	Som.toca("peca", -4, 1.0 + sim.oferta[i].rar * 0.1); Som.vibra(25)
	sim.escolher(i)
	_estado = "corrida"; v.pausado = false; v.modo_cam = "perseguir"
	var n := _cartas_no; _cartas_no = null
	n.mouse_filter = MOUSE_FILTER_IGNORE
	for c in n.find_children("*", "Button", true, false): c.mouse_filter = MOUSE_FILTER_IGNORE
	var tw := n.create_tween(); tw.tween_property(n, "modulate:a", 0.0, .16); tw.tween_callback(n.queue_free)

func _mostrar_fusao(f: Dictionary) -> void:
	Som.toca("fusao"); Som.vibra(120); v.onda(sim.eu, UI.LIMA, 14); _vinheta = 1.0; _tinta = UI.LIMA
	var e := UI.est(Color("2c3a10f2"), Color("0d1326f5"), 24, UI.LIMA, 4); e.chanfro = 36; e.brilho = Color(UI.LIMA, .6); e.brilho_t = 24
	var p := UI.painel(e, 30, 22); p.set_anchors_preset(PRESET_CENTER); p.grow_horizontal = GROW_DIRECTION_BOTH; p.grow_vertical = GROW_DIRECTION_BOTH; p.anchor_top = .42; p.anchor_bottom = .42; p.mouse_filter = MOUSE_FILTER_IGNORE; camada.add_child(p)
	var vb := UI.vb(6); p.add_child(vb)
	var h := UI.hb(12, 1); vb.add_child(h); h.add_child(UI.icone("c_" + f.a, 84)); h.add_child(UI.icone("mais", 40, UI.LIMA)); h.add_child(UI.icone("c_" + f.b, 84))
	vb.add_child(UI.rot(f.nome, 62, UI.LIMA, UI.F_TIT, 1)); vb.add_child(UI.rot(f.desc, 26, UI.TXT, UI.F_TXT, 1))
	UI.pop.call_deferred(p, 0.0, 0.3)
	var tw := p.create_tween(); tw.tween_interval(1.9); tw.tween_property(p, "modulate:a", 0.0, .3); tw.tween_callback(p.queue_free)

# ---------- rádio ----------
func _abrir_radio() -> void:
	if _estado != "corrida" or sim.radio.is_empty(): return
	Som.toca("radio"); _radio_t = 5.5
	var e := UI.est(Color("17305cf5"), Color("0c1530f8"), 22, UI.CIANO, 3); e.chanfro = 30; e.brilho = Color(UI.CIANO, .35)
	var p := UI.painel(e, 20, 16); p.set_anchors_preset(PRESET_HCENTER_WIDE); p.anchor_top = .56; p.anchor_bottom = .56; p.offset_left = 24; p.offset_right = -24; p.grow_vertical = GROW_DIRECTION_BEGIN; camada.add_child(p); _radio_no = p
	var vb := UI.vb(12); p.add_child(vb)
	var h := UI.hb(16); vb.add_child(h); h.add_child(UI.icone("radio", 64, UI.CIANO))
	var vt := UI.vb(0); vt.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(vt)
	vt.add_child(UI.rot("ENGENHEIRA LÍVIA", 21, UI.CIANO, UI.F_FOR))
	var l := UI.rot(sim.radio.txt, 29, UI.TXT, UI.F_FOR); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; vt.add_child(l)
	_radio_barra = Desenhos.Barra.new(8); _radio_barra.cor = UI.CIANO; vb.add_child(_radio_barra)
	var hb := UI.hb(10); vb.add_child(hb)
	for i in 2:
		var b := UI.botao(sim.radio.a if i == 0 else sim.radio.b, "lima" if i == 0 else "azul", _responder.bind(i == 0), "", 25, 88); b.size_flags_horizontal = SIZE_EXPAND_FILL
		var lb: Label = b.get_node("H/L"); lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; lb.size_flags_horizontal = SIZE_EXPAND_FILL
		hb.add_child(b)
	UI.pop.call_deferred(p)

func _responder(s: bool) -> void:
	if sim.radio.is_empty(): return
	sim.responder(s); _fechar_radio()
func _fechar_radio() -> void:
	if _radio_no: _radio_no.queue_free(); _radio_no = null
func _radio(dt: float) -> void:
	if _radio_no == null: return
	if sim.radio.is_empty() or _estado != "corrida": _fechar_radio(); return
	_radio_t -= dt; _radio_barra.v = _radio_t / 5.5
	if _radio_t <= 0.0: sim.responder(false, true); _fechar_radio()

# ---------- box ----------
func _abrir_box() -> void:
	if not sim.pode_box(): Som.toca("erro", -8); avisar("Sem box na última volta", UI.TXT2); return
	if sim.eu.box_pedido != "": sim.pedir_box(""); avisar("Box cancelado", UI.TXT2); return
	if camada.has_node("Comp"): camada.get_node("Comp").queue_free(); return
	var p := UI.painel(null, 16, 14); p.name = "Comp"; p.set_anchors_preset(PRESET_BOTTOM_WIDE); p.offset_left = 20; p.offset_right = -20; p.offset_bottom = -330; p.grow_vertical = GROW_DIRECTION_BEGIN; camada.add_child(p)
	var vb := UI.vb(10); p.add_child(vb); vb.add_child(UI.rot("Parar no fim desta volta com qual pneu?", 26, UI.TXT, UI.F_FOR, 1))
	var h := UI.hb(10); vb.add_child(h)
	for k in Dados.COMPOSTOS:
		h.add_child(botao_pneu(k, false, func():
			if sim.pode_box(): sim.pedir_box(k); avisar("Box confirmado: pneu %s" % Dados.COMPOSTOS[k].nome.to_lower(), UI.OURO, "box", 28)
			if is_instance_valid(p): p.queue_free()))
	UI.pop.call_deferred(p)
	var tw := p.create_tween(); tw.tween_interval(6.0); tw.tween_callback(p.queue_free)

static func botao_pneu(k: String, sel: bool, acao: Callable) -> Button:
	var c: Dictionary = Dados.COMPOSTOS[k]
	var b := UI.botao("", "escuro", acao, "", 24, 116); b.size_flags_horizontal = SIZE_EXPAND_FILL
	for q in ["normal", "hover"]:
		var e: Estilo = b.get_theme_stylebox(q); e.borda = c.cor if sel else Color("3b466c"); e.larg = 4.0 if sel else 2.0
		if sel: e.a = Color("33406e"); e.brilho = Color(c.cor, .5)
	var h: HBoxContainer = b.get_node("H"); h.add_child(UI.icone("pneus", 58, c.cor))
	var v := UI.vb(-2); v.size_flags_vertical = SIZE_SHRINK_CENTER; v.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(v)
	v.add_child(UI.rot(c.nome, 27, UI.TXT, UI.F_FOR)); var l := UI.rot(c.desc, 18, UI.TXT2); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(l)
	return b

func _abrir_pit() -> void:
	Som.toca("pistola"); _box_f = 0.0; _box_tocou = false
	var p := UI.painel(null, 22, 18); p.set_anchors_preset(PRESET_HCENTER_WIDE); p.anchor_top = .52; p.anchor_bottom = .52; p.offset_left = 30; p.offset_right = -30; p.grow_vertical = GROW_DIRECTION_BEGIN; camada.add_child(p); _box_no = p
	var vb := UI.vb(14); p.add_child(vb); vb.add_child(UI.rot("PARE NO VERDE", 42, UI.LIMA, UI.F_TIT, 1))
	var t := Control.new(); t.custom_minimum_size = Vector2(0, 64); vb.add_child(t)
	t.draw.connect(func():
		var w := t.size.x
		t.draw_rect(Rect2(0, 12, w, 40), Color("0a0f22")); t.draw_rect(Rect2(w * .30, 12, w * .40, 40), Color("c98a18")); t.draw_rect(Rect2(w * .43, 12, w * .14, 40), UI.VERDE)
		t.draw_rect(Rect2(w * _box_pos() - 6, 0, 12, 64), Color.WHITE))
	_box_mira = t
	var b := UI.botao("TROCAR!", "lima", _toque_pit, "", 44, 124); vb.add_child(b); UI.pop.call_deferred(p)

func _box_pos() -> float: return 0.5 - 0.5 * cos(_box_f * 3.6)
func _toque_pit() -> void:
	if _box_tocou or sim.eu.box_fase != 2: return
	_box_tocou = true
	var e := absf(_box_pos() - .5); var q := 1.0 if e < .07 else (0.6 if e < .2 else 0.0)
	sim.box_toque(q); Som.toca("perfeito" if q == 1.0 else "pistola")
	avisar(["Troca lenta…", "Boa troca!", "TROCA PERFEITA!"][0 if q == 0.0 else (1 if q < 1.0 else 2)], UI.LIMA if q == 1.0 else UI.TXT)
func _boxe(dt: float) -> void:
	if _box_no == null: return
	if not _box_tocou: _box_f += dt; _box_mira.queue_redraw()
	if sim.eu.box_fase != 2: _box_no.queue_free(); _box_no = null

# ---------- rebobinar ----------
func _rebobinar() -> void:
	if not sim.pode_rebobinar() or _estado != "corrida": return
	_fechar_radio()
	if _box_no: _box_no.queue_free(); _box_no = null
	_estado = "fita"; Som.toca("rebobina"); Som.vibra(80)
	(tela_fx.material as ShaderMaterial).set_shader_parameter("fita", 1.0)
	painel.visible = false
	avisar("7 SEGUNDOS ATRÁS", UI.LIMA, "rebobinar", 40)
	v.rebobinar()
func _filme_fim() -> void:
	_estado = "corrida"; painel.visible = true
	(tela_fx.material as ShaderMaterial).set_shader_parameter("fita", 0.0)
	sim.eventos.clear(); _marca_modo()
	avisar("Nova chance! +30% de bateria", UI.LIMA)

# ---------- fim ----------
func _chegada() -> void:
	_estado = "fim"; _t = 0.0; _fechar_radio()
	painel.visible = false
	if camada.has_node("Comp"): camada.get_node("Comp").queue_free()
	var pos := sim.eu.colocacao
	Som.musica(""); Som.toca("vitoria" if pos <= 3 else "derrota"); Som.toca("torcida", -4)
	var l := UI.sombra(UI.rot("VITÓRIA!" if pos == 1 else ("PÓDIO!" if pos <= 3 else "%dº LUGAR" % pos), 128, UI.LIMA if pos <= 3 else UI.TXT, UI.F_TIT, 1), 18)
	l.set_anchors_preset(PRESET_HCENTER_WIDE); l.anchor_top = .36; l.anchor_bottom = .36; camada.add_child(l); UI.pop.call_deferred(l, 0.0, .3)
	var tw := l.create_tween(); tw.tween_interval(2.3); tw.tween_property(l, "modulate:a", 0.0, .25); tw.tween_callback(l.queue_free)

func _linha(txt: String, val: int, icon := "moeda") -> HBoxContainer:
	var h := UI.hb(8); h.add_child(UI.rot(txt, 27, UI.TXT2)); h.add_child(UI.mola()); h.add_child(UI.rot("+" + UI.num(val), 30, UI.TXT, UI.F_NUM)); h.add_child(UI.icone(icon, 32)); return h

func _resultado() -> void:
	sim.encerrar()
	var r := Jogo.concluir_corrida(sim)
	Jogo.d.tutorial = true
	esq.visible = false; dir.visible = false
	_res = Control.new(); _res.set_anchors_preset(PRESET_FULL_RECT); add_child(_res)
	var p := UI.painel(null, 26, 22); p.set_anchors_preset(PRESET_BOTTOM_WIDE); p.offset_left = 20; p.offset_right = -20; p.offset_bottom = -30; p.grow_vertical = GROW_DIRECTION_BEGIN; _res.add_child(p)
	var vb := UI.vb(12); p.add_child(vb)
	var cab := UI.hb(18); vb.add_child(cab)
	cab.add_child(UI.rot("%dº" % r.pos, 104, UI.LIMA if r.pos <= 3 else UI.TXT, UI.F_TIT))
	var ct := UI.vb(0); ct.size_flags_horizontal = SIZE_EXPAND_FILL; ct.size_flags_vertical = SIZE_SHRINK_CENTER; cab.add_child(ct)
	ct.add_child(UI.rot(sim.pista.info.nome, 34, UI.TXT, UI.F_TIT)); ct.add_child(UI.rot("Melhor volta " + UI.tempo(maxf(0, r.volta)).replace(".", ",") + ("  ·  RECORDE!" if r.recorde else ""), 24, UI.OURO if r.recorde else UI.TXT2))
	# classificação compacta
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 5); vb.add_child(g)
	for k in 8:
		var c: Corrida.Carro = sim.ordem[k / 2 + (4 if k % 2 else 0)]
		var e := UI.est(UI.LIMA if c.jogador else Color("222c50"), Color("b4e01c") if c.jogador else Color("1a2242"), 8, Color(0, 0, 0, 0), 0)
		var q := UI.painel(e, 12, 4); q.size_flags_horizontal = SIZE_EXPAND_FILL; g.add_child(q); var h := UI.hb(8); q.add_child(h); var cc := UI.TINTA if c.jogador else UI.TXT
		h.add_child(UI.rot(str(c.colocacao), 24, cc, UI.F_NUM)); var ln := UI.rot(c.nome, 23, UI.CORAL if c.nome == r.nem_nome and not c.jogador else cc, UI.F_FOR); ln.size_flags_horizontal = SIZE_EXPAND_FILL; ln.clip_text = true; h.add_child(ln)
		h.add_child(UI.rot(UI.tempo(c.fim).replace(".", ",") if k == 0 else "+" + UI.dec(sim.diferenca(c)), 22, cc if c.jogador else UI.TXT2, UI.F_NUM))
	# prêmios
	vb.add_child(_linha("Posição", r.moedas))
	if r.bonus > 0: vb.add_child(_linha("%d ultrapassagens" % r.ultra, r.bonus))
	if r.nem > 0: vb.add_child(_linha("Venceu o Nêmesis %s" % r.nem_nome, r.nem))
	if r.aposta > 0: vb.add_child(_linha("Aposta do patrocinador", r.aposta))
	if r.gemas > 0: vb.add_child(_linha("Gemas", r.gemas, "gema"))
	# liga
	var hl := UI.hb(16); vb.add_child(hl)
	var em := Desenhos.Emblema.new(r.antes.liga, 92); hl.add_child(em)
	var vl := UI.vb(6); vl.size_flags_horizontal = SIZE_EXPAND_FILL; vl.size_flags_vertical = SIZE_SHRINK_CENTER; hl.add_child(vl)
	var h2 := UI.hb(8); vl.add_child(h2); var ll := UI.rot(Dados.liga_nome(r.antes.liga), 32, UI.TXT, UI.F_TIT); h2.add_child(ll); h2.add_child(UI.mola())
	h2.add_child(UI.rot("%+d pts" % r.pts, 28, UI.VERDE if r.pts > 0 else UI.CORAL, UI.F_NUM))
	var ba := Desenhos.Barra.new(18); ba.v = r.antes.pontos / 40.0; ba.cor = UI.OURO; vl.add_child(ba)
	var tw := create_tween(); tw.tween_interval(.5)
	if r.subiu:
		tw.tween_property(ba, "v", 1.0, .6); tw.tween_callback(func():
			em.n = Jogo.d.liga; em.queue_redraw(); ll.text = Dados.liga_nome(Jogo.d.liga); ba.v = 0.0; UI.pop(em, 0, 1.8); Som.toca("subiu"); Som.vibra(200); v.confete())
	tw.tween_property(ba, "v", Jogo.d.pontos / 40.0, .6)
	var hb := UI.hb(10); vb.add_child(hb)
	var b1 := UI.botao("Garagem", "azul", func(): sair.emit("garagem"), "chave", 28, 96); b1.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(b1)
	var b2 := UI.botao("PRÓXIMA CORRIDA", "lima", func(): sair.emit("corrida"), "", 34, 96); b2.size_flags_horizontal = SIZE_EXPAND_FILL; b2.size_flags_stretch_ratio = 1.7; hb.add_child(b2)
	var b3 := UI.botao("Voltar ao início", "escuro", func(): sair.emit("inicio"), "", 24, 60); vb.add_child(b3)
	UI.pop.call_deferred(p); Som.toca("moeda", -4)
	if Jogo.d.auto and not Jogo.sem_salvar:
		var ta := create_tween(); 
		for s in range(6, 0, -1):
			ta.tween_callback(func(): UI.texto(b2, "PRÓXIMA EM %d" % s)); ta.tween_interval(1.0)
		ta.tween_callback(func(): if Jogo.d.auto: sair.emit("corrida"))
		b1.pressed.connect(ta.kill); b2.pressed.connect(ta.kill); b3.pressed.connect(ta.kill)
