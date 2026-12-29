class_name Hud
extends Control
## Interface da corrida: classificação, mapa, cartas, rádio, box, rebobinar, resultado.

signal sair(destino: String)
signal pausou(on: bool)
signal guardar   # hora de gravar a corrida em andamento
var v: Corrida3D
var sim: Corrida
var topo := 0.0
var tela_fx: ColorRect
var l_pos: Label; var l_volta: Label; var l_tempo: Label; var l_dif: Label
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
		var e := UI.est(UI.PAPEL, UI.PAPEL, 9, UI.TINTA, 3)
		var p := UI.painel(e, 12, 3); p.mouse_filter = MOUSE_FILTER_IGNORE
		var h := UI.hb(7); p.add_child(h)
		var pt := ColorRect.new(); pt.color = c.cor; pt.custom_minimum_size = Vector2(6, 20); pt.size_flags_vertical = SIZE_SHRINK_CENTER; pt.mouse_filter = MOUSE_FILTER_IGNORE; h.add_child(pt)
		if c.nome == sim.nemesis: h.add_child(UI.icone("nemesis", 24, UI.CORAL))
		h.add_child(UI.rot(c.nome, 22, UI.INK, UI.F_FOR))
		var su := Node2D.new(); et.add_child(su); su.add_child(p); etiquetas[c.id] = p; su.visible = false   # quem anda é o suporte: mover a etiqueta a redesenharia todo quadro
	_et_f = UI.painel(UI.est(Color("bff4ff"), Color("bff4ff"), 9, UI.TINTA, 3), 10, 2); _et_f.mouse_filter = MOUSE_FILTER_IGNORE; _et_f.add_child(UI.rot("Seu recorde", 20, UI.INK, UI.F_FOR)); et.add_child(_et_f); _et_f.visible = false
	_esquerda(); _direita(); _baixo()
	aviso_box = UI.vb(8); aviso_box.set_anchors_preset(PRESET_TOP_WIDE); aviso_box.offset_top = topo + 584; aviso_box.alignment = BoxContainer.ALIGNMENT_BEGIN; add_child(aviso_box)
	camada = Control.new(); camada.set_anchors_preset(PRESET_FULL_RECT); camada.mouse_filter = MOUSE_FILTER_IGNORE; add_child(camada)
	v.terminou_filme.connect(_filme_fim)
	b_pausa = UI.botao("", "escuro", pausar, "", 24, 58); b_pausa.custom_minimum_size.x = 60; b_pausa.position = Vector2(372, topo + 14); add_child(b_pausa); move_child(b_pausa, camada.get_index())
	for i in 2:
		var x := ColorRect.new(); x.color = UI.TINTA; x.mouse_filter = MOUSE_FILTER_IGNORE; x.position = Vector2(18 + i * 15, 15); x.size = Vector2(9, 26); b_pausa.add_child(x)
	if sim.largou: _continua()
	else: _contagem()

# ---------- pausa ----------
var b_pausa: Button; var _pausa: Control
func pausar() -> void:
	if _pausa or _res or _pod or _estado in ["fim", "replay"]: return
	_pausa = Control.new(); _pausa.process_mode = Node.PROCESS_MODE_ALWAYS; _pausa.set_anchors_preset(PRESET_FULL_RECT); _pausa.mouse_filter = MOUSE_FILTER_STOP; add_child(_pausa)
	var f := ColorRect.new(); f.color = Color(.10, .06, .18, .82); f.set_anchors_preset(PRESET_FULL_RECT); f.mouse_filter = MOUSE_FILTER_IGNORE; _pausa.add_child(f)
	var p := UI.painel(null, 26, 24); p.set_anchors_preset(PRESET_HCENTER_WIDE); p.anchor_top = .5; p.anchor_bottom = .5; p.offset_left = 70; p.offset_right = -70; p.grow_vertical = GROW_DIRECTION_BOTH; _pausa.add_child(p)
	var vb := UI.vb(16); p.add_child(vb); vb.add_child(UI.rot("PAUSA", 60, UI.INK, UI.F_GRA, 1))
	vb.add_child(UI.rot("%s  ·  %dº  ·  volta %d de %d" % [sim.pista.info.nome, sim.eu.colocacao, clampi(int(maxf(sim.eu.s, 0) / sim.pista.L) + 1, 1, sim.voltas), sim.voltas], 25, UI.INK2, UI.F_FOR, 1))
	vb.add_child(UI.botao("Continuar", "lima", _continuar, "", 40, 116))
	get_tree().paused = true; pausou.emit(true); guardar.emit()
func _continuar() -> void:
	if _pausa == null: return
	_pausa.queue_free(); _pausa = null; get_tree().paused = false; pausou.emit(false)
## Ligação ou troca de app: a corrida espera. Se ela já acabou, o prêmio entra agora (o Android pode fechar o jogo).
func _notification(q: int) -> void:
	if q != NOTIFICATION_APPLICATION_PAUSED or sim == null or not is_inside_tree(): return
	if sim.eu.fim >= 0.0: _fecha_conta()
	else: pausar.call_deferred()   # durante o aviso do sistema a árvore está travada: a janela não entraria

var _conta := {}; var _g_c := 4.0
func _fecha_conta() -> Dictionary:
	if _conta.is_empty(): sim.encerrar(); Jogo.d.tutorial = true; _conta = Jogo.concluir_corrida(sim)
	Jogo.esquecer_corrida(); return _conta

func _esquerda() -> void:
	esq = UI.vb(10); esq.position = Vector2(20, topo + 8); add_child(esq)
	var h := UI.hb(2); esq.add_child(h)
	l_pos = UI.sombra(UI.rot("8", 104, UI.TXT, UI.F_GRA), 24); l_pos.custom_minimum_size = Vector2(70, 96); l_pos.add_theme_constant_override("line_spacing", -20); h.add_child(l_pos)
	var tot := UI.sombra(UI.rot("/8", 42, UI.LIMA, UI.F_GRA), 16); tot.size_flags_vertical = SIZE_SHRINK_END; h.add_child(tot); h.add_child(UI.esp(10))
	var vv := UI.vb(-4); vv.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(vv)
	l_volta = UI.sombra(UI.rot("VOLTA 1/3", 32, UI.TXT, UI.F_NUM), 10); vv.add_child(l_volta)
	l_tempo = UI.sombra(UI.rot("0:00,00", 32, UI.TXT, UI.F_NUM), 10); var ht := UI.hb(10); vv.add_child(ht); ht.add_child(l_tempo); l_tempo.custom_minimum_size.x = 100
	sim.volta_alvo = Jogo.d.recordes.get(sim.pista.info.id, -1.0); sim.parc_alvo = Jogo.d.parciais.get(sim.pista.info.id, [])
	var fa: Dictionary = Jogo.d.fantasmas.get(sim.pista.info.id, {}); if not fa.is_empty(): sim.fantasma = fa.q; sim.fantasma_t = fa.t
	l_dif = UI.sombra(UI.rot(" ", 28, UI.TXT, UI.F_NUM), 10); ht.add_child(l_dif)
	var e := UI.est(Color(UI.TINTA, .86), Color(UI.TINTA, .86), 16, UI.TINTA, 4)
	var p := UI.painel(e, 6, 6); p.custom_minimum_size.x = 284; p.size_flags_horizontal = SIZE_SHRINK_BEGIN; esq.add_child(p); p.mouse_filter = MOUSE_FILTER_IGNORE
	var vb := UI.vb(0); p.add_child(vb)
	for i in 8:
		var li := PanelContainer.new(); li.mouse_filter = MOUSE_FILTER_IGNORE; vb.add_child(li)
		var hh := UI.hb(8); li.add_child(hh)
		var cr := ColorRect.new(); cr.custom_minimum_size = Vector2(32, 30); cr.size_flags_vertical = SIZE_SHRINK_CENTER; cr.mouse_filter = MOUSE_FILTER_IGNORE; cr.clip_contents = true; hh.add_child(cr); var ft := UI.foto("zero", 34); ft.position = Vector2(-1, -1); ft.size = Vector2(34, 34); cr.add_child(ft)
		var a := UI.rot(str(i + 1), 24, UI.TXT, UI.F_NUM); a.custom_minimum_size.x = 14; hh.add_child(a)
		var b := UI.rot("", 23, UI.TXT, UI.F_FOR); b.size_flags_horizontal = SIZE_EXPAND_FILL; b.clip_text = true; hh.add_child(b)
		var c := UI.rot("", 23, UI.TXT2, UI.F_NUM, 2); hh.add_child(c)
		linhas.append({"p": li, "cor": cr, "n": a, "nome": b, "gap": c, "ft": ft})

func _direita() -> void:
	dir = UI.vb(8); dir.set_anchors_preset(PRESET_TOP_RIGHT); dir.offset_left = -290; dir.offset_right = -20; dir.grow_horizontal = GROW_DIRECTION_BEGIN; dir.offset_top = topo + 10; add_child(dir)
	mapa = Desenhos.Mapa.new(sim.pista, 6.0); mapa.custom_minimum_size = Vector2(230, 170); mapa.size_flags_horizontal = SIZE_SHRINK_END; dir.add_child(mapa)
	var l := UI.sombra(UI.rot(sim.pista.info.nome, 27, UI.TXT, UI.F_FOR, 2), 9); dir.add_child(l)
	l_aposta = UI.sombra(UI.rot("", 26, UI.OURO, UI.F_FOR, 2)); l_aposta.visible = false; dir.add_child(l_aposta)
	feed = UI.vb(6); dir.add_child(feed)

func _baixo() -> void:
	painel = UI.vb(10); painel.set_anchors_preset(PRESET_BOTTOM_WIDE); painel.offset_left = 20; painel.offset_right = -20; painel.offset_bottom = -26; painel.offset_top = -26; painel.grow_vertical = GROW_DIRECTION_BEGIN; add_child(painel)
	ativas = UI.hb(12, 1); painel.add_child(ativas)
	var lin := UI.hb(16); painel.add_child(lin)
	var vv := UI.vb(-10); vv.custom_minimum_size.x = 150; lin.add_child(vv)
	l_vel = UI.sombra(UI.rot("0", 66, UI.TXT, UI.F_GRA, 1), 20); vv.add_child(l_vel); vv.add_child(UI.sombra(UI.rot("KM/H", 23, UI.LIMA, UI.F_FOR, 1), 8))
	var g := UI.vb(8); g.size_flags_horizontal = SIZE_EXPAND_FILL; g.size_flags_vertical = SIZE_SHRINK_CENTER; lin.add_child(g)
	var h1 := UI.hb(10); g.add_child(h1); h1.add_child(UI.icone("raio", 32, UI.CIANO)); b_bat = Desenhos.Barra.new(22); b_bat.gomos = 14; b_bat.cor = UI.CIANO; b_bat.fundo = Color(UI.TINTA, .8); h1.add_child(b_bat)
	var h2 := UI.hb(10); g.add_child(h2); i_pneu = UI.icone("pneus", 32); h2.add_child(i_pneu); b_pneu = Desenhos.Barra.new(22); b_pneu.fundo = Color(UI.TINTA, .8); h2.add_child(b_pneu); l_pneu = UI.sombra(UI.rot("100%", 24, UI.TXT, UI.F_NUM, 2)); l_pneu.custom_minimum_size.x = 58; h2.add_child(l_pneu)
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
	if b.has_meta("on") and b.get_meta("on") == on: return
	b.set_meta("on", on)
	for k in ["normal", "hover"]:
		var e: Estilo = b.get_theme_stylebox(k)
		if not e.has_meta("base"): e.set_meta("base", [e.a, e.b] if b == b_box else [Color("3a2760"), Color("1f1238")])
		e.a = cor if on else e.get_meta("base")[0]; e.b = cor.darkened(0.3) if on else e.get_meta("base")[1]
	for f in b.get_node("H").get_children():
		if f is Label: f.add_theme_color_override("font_color", UI.TINTA if on and cor.get_luminance() > 0.45 else UI.TXT)
		else: f.modulate = UI.TINTA if on and cor.get_luminance() > 0.45 else UI.TXT
	b.queue_redraw()

func _marca_modo() -> void:
	for i in 3: _liga(b_modos[i], sim.eu.modo == i, [UI.VERDE, UI.PAPEL, UI.CORAL][i])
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
	var e := UI.est(UI.TINTA, UI.TINTA, 14, cor, 3)
	var p := UI.painel(e, 22, 8); p.size_flags_horizontal = SIZE_SHRINK_CENTER; p.mouse_filter = MOUSE_FILTER_IGNORE
	var h := UI.hb(10); p.add_child(h)
	if icon != "": h.add_child(UI.icone(icon, tam * 1.25, Color.WHITE if icon.begins_with("c_") else cor))
	h.add_child(UI.rot(t, tam, cor, UI.F_FOR)); aviso_box.add_child(p)
	UI.pop.call_deferred(p)
	var tw := p.create_tween(); tw.tween_interval(1.9); tw.tween_property(p, "modulate:a", 0.0, .3); tw.tween_callback(p.queue_free)

func noticia(a: String, ca: Color, icon: String, b: String, cb: Color) -> void:
	while feed.get_child_count() > 3:
		var x := feed.get_child(0); feed.remove_child(x); x.queue_free()
	var p := UI.painel(UI.est(Color(UI.TINTA, .82), Color(UI.TINTA, .82), 9, Color(0, 0, 0, 0), 0), 8, 2); p.size_flags_horizontal = SIZE_SHRINK_END; p.mouse_filter = MOUSE_FILTER_IGNORE
	var h := UI.hb(7); p.add_child(h)
	h.add_child(UI.rot(a, 21, ca, UI.F_FOR)); h.add_child(UI.icone(icon, 30)); 
	if b != "": h.add_child(UI.rot(b, 21, cb, UI.F_FOR))
	feed.add_child(p)
	var tw := p.create_tween(); tw.tween_property(p, "modulate:a", 1.0, .15).from(0.0); tw.tween_interval(3.2); tw.tween_property(p, "modulate:a", 0.0, .3); tw.tween_callback(p.queue_free)

## Narrador: legenda amarela de quadrinho, no lugar do balão dos rivais. Uma por vez.
var _narra_t := 0.0; var _narrou := {}; var _et_f: Control
static func frase(k: String, nome := "") -> String:
	var t: String = Dados.NARRA[k].pick_random(); return t % nome if "%s" in t else t
static func legenda(t: String, tam := 25) -> PanelContainer:
	var p := UI.painel(UI.papel(UI.OURO, 6, 5), 16, 9); p.mouse_filter = MOUSE_FILTER_IGNORE; var h := UI.hb(10); p.add_child(h); h.add_child(UI.icone("microfone", 34, UI.TINTA))
	var l := UI.rot(t, tam, UI.INK, UI.F_FOR); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.size_flags_horizontal = SIZE_EXPAND_FILL; l.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(l); return p
func narra(k: String, nome := "", forte := false) -> void:
	if not Jogo.d.narrador or (_narra_t > 0.0 and not forte): return
	_narra_t = 5.0
	if is_instance_valid(_balao): _balao.queue_free()
	_balao = legenda(frase(k, nome)); _balao.position = Vector2(18, topo + 474); _balao.size = Vector2(430, 0); camada.add_child(_balao); camada.move_child(_balao, 0)
	var b := _balao; b.modulate.a = 0.0; var tw := b.create_tween(); tw.tween_property(b, "modulate:a", 1.0, .12); tw.tween_interval(3.0); tw.tween_property(b, "modulate:a", 0.0, .3); tw.tween_callback(b.queue_free)
	UI.pop.call_deferred(b, 0.0, .85)
## Momentos que ninguém dispara: chegada apertada ou folgada.
func _narrador(dt: float) -> void:
	_narra_t -= dt; var eu := sim.eu
	if _estado != "corrida" or _narrou.has("reta") or eu.s < sim.voltas * sim.pista.L - 520.0: return
	_narrou.reta = 1; var i := eu.colocacao - 1
	if i > 0 and sim.ordem[i - 1].s - eu.s < 30.0: narra("cola", sim.ordem[i - 1].nome, true)
	elif i == 0 and eu.s - sim.ordem[1].s > 90.0: narra("folga", "", true)

# ---------- safety car ----------
var _faixa: Control; var _b_rel: Button
func _seguranca() -> void:
	var on := sim.safety() and _estado in ["corrida", "cartas"]
	if on and _faixa == null:
		_faixa = UI.painel(UI.papel(Color("ff8a1f"), 10, 5), 18, 7); _faixa.mouse_filter = MOUSE_FILTER_IGNORE; _faixa.set_anchors_preset(PRESET_CENTER_TOP); _faixa.grow_horizontal = GROW_DIRECTION_BOTH; _faixa.offset_left = 0; _faixa.offset_right = 0; _faixa.offset_top = topo + 584
		var h := UI.hb(12); _faixa.add_child(h); h.add_child(UI.icone("sirene", 44, UI.TINTA)); var x := UI.vb(-6); h.add_child(x); x.add_child(UI.rot("SAFETY CAR", 34, UI.INK, UI.F_GRA)); x.add_child(UI.rot("Sem ultrapassar · box mais barato", 21, UI.INK, UI.F_FOR)); camada.add_child(_faixa); camada.move_child(_faixa, 0); UI.pop.call_deferred(_faixa)
		aviso_box.offset_top = topo + 684
	elif not on and _faixa: _faixa.queue_free(); _faixa = null; aviso_box.offset_top = topo + 584
	var passou := sim.tempo - sim.sc_t if sim.sc_fase == 3 else 0.0
	var quer := _estado in ["corrida", "cartas"] and not sim.auto and sim.eu.box_fase == 0 and not sim._relargou and (sim.sc_fase == 2 or (sim.sc_fase == 3 and passou < 1.3))
	if quer and _b_rel == null:
		if camada.has_node("Comp"): camada.get_node("Comp").queue_free()
		painel.visible = false; _b_rel = UI.botao("ESPERE A VERDE", "coral", _relargada, "", 44, 150); _b_rel.set_anchors_preset(PRESET_BOTTOM_WIDE); _b_rel.offset_left = 40; _b_rel.offset_right = -40; _b_rel.offset_top = -240; _b_rel.offset_bottom = -90; camada.add_child(_b_rel); camada.move_child(_b_rel, 0); UI.pop.call_deferred(_b_rel)
	elif quer and sim.sc_fase == 3 and not _b_rel.has_meta("v"): _b_rel.set_meta("v", 1); _liga(_b_rel, true, UI.VERDE); UI.texto(_b_rel, "ACELERA!")
	elif not quer and _b_rel:
		_b_rel.queue_free(); _b_rel = null; painel.visible = _estado in ["corrida", "cartas"]
		if sim.sc_fase == 3 and not sim._relargou: sim.relargar(.15)
func _relargada() -> void:
	if sim.sc_fase == 2: sim.relargar(0.0); Som.toca("erro"); avisar("Queimou a relargada!", UI.CORAL); return
	var r := sim.tempo - sim.sc_t; sim.relargar(clampf(1.15 - r * 1.3, .15, 1.0)); Som.toca("nitro", -4); Som.vibra(60)
	avisar("RELARGADA PERFEITA  %s s" % UI.dec(r, 2) if r < .42 else "Reação %s s" % UI.dec(r, 2), UI.LIMA if r < .42 else UI.TXT)
	if r < .42: Som.toca("perfeito")

## Balãozinho de um rival, embaixo da classificação.
var _balao: Control
func falar(nome: String, txt: String) -> void:
	if is_instance_valid(_balao): _balao.queue_free()
	_balao = Carreira.balao(Dados.rival(nome).foto, nome.to_upper(), txt, Dados.rival(nome).cor, 84); _balao.position = Vector2(18, topo + 474); _balao.size = Vector2(430, 0); _balao.mouse_filter = MOUSE_FILTER_IGNORE; camada.add_child(_balao); camada.move_child(_balao, 0)
	Som.toca("radio", -12, 1.3); var b := _balao; b.modulate.a = 0.0
	var tw := b.create_tween(); tw.tween_property(b, "modulate:a", 1.0, .15); tw.tween_interval(2.6); tw.tween_property(b, "modulate:a", 0.0, .3); tw.tween_callback(b.queue_free)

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
		if r < 0.42: Som.toca("perfeito"); sim.largada_boa = true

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

## Corrida retomada: entra direto na pista, em pausa, para o jogador se situar.
func _continua() -> void:
	_estado = "corrida"; _verde = true; _luzes = 5; painel.visible = true; v.mundo.semaforo(5, true); v.perseguir(); Som.musica("corrida"); sim._ordenar(); _narrou = {}
	if not sim.oferta.is_empty(): _abrir_cartas()
	elif sim.eu.box_fase == 2: _abrir_pit()
	else:
		if not sim.radio.is_empty(): _abrir_radio()
		if not Jogo.sem_salvar: pausar.call_deferred()

# ---------- aulas das primeiras corridas ----------
## A Lívia para tudo, aponta o botão e explica, uma coisa por vez, quando ela passa a fazer falta.
var _lic: Control; var _lic_t := 0.0; var _g_t := 6.0; static var aula_teste := false
func _aula(id: String, alvo: Control, txt: String) -> void:
	if not aula_teste: Jogo.d.visto.append("g_" + id)
	else: set_meta("g_" + id, 1)
	_lic_t = 0.0; var era := v.pausado; v.pausado = true; _lic = Control.new(); _lic.set_anchors_preset(PRESET_FULL_RECT); _lic.mouse_filter = MOUSE_FILTER_STOP; add_child(_lic); Som.toca("radio", -6)
	var r := alvo.get_global_rect().grow(10); var o := get_global_rect().position; r.position -= o; var w := size
	for q in [Rect2(0, 0, w.x, r.position.y), Rect2(0, r.end.y, w.x, w.y - r.end.y), Rect2(0, r.position.y, r.position.x, r.size.y), Rect2(r.end.x, r.position.y, w.x - r.end.x, r.size.y)]:
		var f := ColorRect.new(); f.color = Color(.10, .06, .18, .78); f.position = q.position; f.size = q.size.max(Vector2.ZERO); f.mouse_filter = MOUSE_FILTER_IGNORE; _lic.add_child(f)
	var bd := Panel.new(); bd.add_theme_stylebox_override("panel", UI.est(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 18, UI.LIMA, 6)); bd.position = r.position; bd.size = r.size; bd.mouse_filter = MOUSE_FILTER_IGNORE; _lic.add_child(bd); UI.pulsa(bd, 1.02, .4)
	var vb := UI.vb(12); _lic.add_child(vb); vb.position = Vector2(24, 0); vb.size.x = w.x - 52; vb.add_child(Carreira.balao("livia", "LÍVIA", txt, UI.CIANO, 130)); var b := UI.botao("Entendi", "lima", func(): pass, "", 30, 84); vb.add_child(b)
	var fim := func():
		if _lic == null or _lic_t < .35: return
		_lic.queue_free(); _lic = null; v.pausado = era; _g_t = 7.0
	b.pressed.connect(fim); _lic.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: fim.call())
	await get_tree().process_frame
	if is_instance_valid(vb): vb.position.y = r.position.y - vb.size.y - 34 if r.position.y > vb.size.y + topo + 60 else r.end.y + 34
func _quer(id: String) -> bool: return not (("g_" + id) in Jogo.d.visto) and not has_meta("g_" + id)
func _guiar(dt: float) -> void:
	if (Jogo.d.corridas >= 5 or Jogo.sem_salvar) and not aula_teste: return
	if sim.auto or _pausa or _lic: return
	var eu := sim.eu; _g_t -= dt
	if _estado == "contagem" and _luzes == 0 and _quer("largada"): _aula("largada", camada.get_node("Largada"), "Fique de olho nas luzes. Quando tudo ficar verde, toque aqui o mais rápido que puder. Se tocar antes, queima a largada!")
	elif _estado == "cartas" and _cartas_no and _quer("cartas"): _aula("cartas", _cartas_no.get_node("V"), "Em cada portal você leva uma carta, e ela vale até o fim da corrida. Certos pares se fundem e viram um poder novo.")
	if _estado != "corrida" or _g_t > 0.0 or not sim.radio.is_empty() or eu.box_fase > 0 or sim.safety() or _b_rel or camada.has_node("Comp") or eu.fim >= 0.0: return
	if eu.modo != 2 and eu.bateria > .5 and _quer("ataque"): _aula("ataque", b_modos[2], "O carro anda sozinho; você manda no ritmo. Ataque anda mais, mas gasta bateria e pneu. Experimente agora!")
	elif eu.bateria < .3 and _quer("poupar"): _aula("poupar", b_modos[0], "A bateria está acabando. Em Poupar ela recarrega bem mais rápido e o pneu descansa. Alterne os dois!")
	elif not ativas_ui.is_empty() and eu.recarga.values().any(func(x): return x <= 0.0) and _quer("ativa"): _aula("ativa", ativas, "Esta carta é ativa e está pronta. Se você tocar na hora boa, ela rende mais do que saindo sozinha.")
	elif eu.pneu < .55 and sim.pode_box() and eu.box_pedido == "" and _quer("box"): _aula("box", b_box, "Pneu gasto escorrega nas curvas. No Box você troca: macio anda mais, duro dura mais. Confira as voltas que faltam.")
	elif Jogo.d.corridas >= 1 and (eu.roda_t > 0.0 or eu.lento_t > .4) and sim.pode_rebobinar() and _quer("rebobinar"): _aula("rebobinar", b_reb, "Deu ruim? Rebobinar volta 7 segundos no tempo. Você tem só um por corrida, então guarde para a hora certa.")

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
	if _lic: _lic_t += dt; _pintar(dt); return
	_g_c -= dt
	if _g_c <= 0.0 and _estado in ["corrida", "cartas"]: _g_c = 6.0; guardar.emit()
	_guiar(dt)
	if _lic: return
	match _estado:
		"contagem": _tick_contagem(dt)
		"cartas":
			if sim.auto:
				_auto_t -= dt
				if _auto_t <= 0.0: _pegar(sim.oferta_auto())
	_eventos()
	_radio(dt)
	_boxe(dt); _seguranca(); _narrador(dt)
	var esc := 2.0 if Jogo.d.vel2 else 1.0
	if not sim.radio.is_empty() and _radio_no: esc = 0.35
	if _estado == "fim": esc = 0.4 if _t < 1.2 else 1.0
	if sim.eu.box_fase == 2 or _b_rel: esc = 1.0
	v.escala = esc
	if _estado == "fim":
		_t += dt
		if _t > 2.0 and _tem_replay(): _replay(); return
		if (_t > 1.2 if not _tem_replay() else false) and v.modo_cam != "podio": v.podio(); v.confete() if sim.eu.colocacao <= 3 else null
		if _t > 2.6 and _res == null and _pod == null:
			if sim.eu.colocacao <= 3: _podio()
			else: _resultado()
	_pintar(dt)

func _pintar(dt: float) -> void:
	var eu := sim.eu
	_vinheta = maxf(0.0, _vinheta - dt * 1.4)
	var m: ShaderMaterial = tela_fx.material
	m.set_shader_parameter("vel", (1.0 if eu.boost_t > 0.0 else 0.0) if not v.pausado and _estado == "corrida" else 0.0)
	m.set_shader_parameter("tinta", Color(_tinta, _vinheta * 0.6) if _vinheta > 0 else (Color("e02040", 0.0) if eu.modo != 2 or _estado != "corrida" else Color("ff5a20", 0.16)))
	l_vel.text = str(int(eu.v * 3.6)); b_pausa.visible = _estado in ["contagem", "corrida"] and esq.visible
	b_bat.v = eu.bateria; b_pneu.v = eu.pneu
	b_pneu.cor = UI.VERDE if eu.pneu > 0.5 else (UI.OURO if eu.pneu > 0.25 else UI.CORAL)
	l_pneu.text = "%d%%" % int(eu.pneu * 100)
	i_pneu.modulate = Dados.COMPOSTOS[eu.composto].cor
	l_tempo.text = UI.tempo(maxf(0.0, sim.tempo)).replace(".", ",")
	if _n % 6 == 0:
		var tem := sim.delta < INF and _estado != "fim"; l_dif.text = (("−" if sim.delta < 0.0 else "+") + UI.dec(absf(sim.delta), 2)) if tem else " "
		if tem: l_dif.modulate = Color("5dff9a") if sim.delta < 0.0 else Color("ff8f86")
		l_pos.text = str(eu.colocacao); l_volta.text = "VOLTA %d/%d" % [clampi(int(maxf(eu.s, 0) / sim.pista.L) + 1, 1, sim.voltas), sim.voltas]
		for i in 8:
			var c := sim.ordem[i]; var li: Dictionary = linhas[i]
			li.cor.color = c.cor; li.nome.text = c.nome
			if li.get("q", "") != c.nome: li.q = c.nome; li.ft.texture = load("res://assets/retratos/%s.png" % (Jogo.rosto() if c.jogador else Dados.rival(c.nome).foto))
			li.gap.text = "LÍDER" if i == 0 else ("BOX" if c.box_fase > 0 else "+" + UI.dec(sim.diferenca(c)))
			var tipo := 2 if c.jogador else (1 if c.nome == sim.nemesis else 0)
			if li.get("j", -1) != tipo:
				var est := UI.est(UI.LIMA, UI.LIMA, 8, Color(0, 0, 0, 0), 0) if c.jogador else UI.est(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 6, Color(0, 0, 0, 0), 0)
				est.margens(8, 2); li.p.add_theme_stylebox_override("panel", est); li.j = tipo
				for k in ["n", "nome", "gap"]: li[k].add_theme_color_override("font_color", UI.TINTA if c.jogador else (UI.TXT if k != "gap" else UI.TXT2))
				if tipo == 1: li.nome.add_theme_color_override("font_color", UI.CORAL)
		_ver_ativas(); ativas.modulate.a = .45 if sim.safety() else 1.0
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
	if _n % 3 == 0:
		mapa.carros = []
		for i in range(7, -1, -1):
			var c := sim.ordem[i]
			if not c.jogador: mapa.carros.append([v.carros[c.id].position, c.cor, 5.0])
		mapa.vazados = []
		if v.fant and v.fant.visible: mapa.vazados.append([v.fant.position, Color("8ff0ff"), 7.0])
		if sim.safety(): mapa.carros.append([sim.pista.ponto(sim.sc_s, 0.0), Color("ff8a1f"), 7.0])
		mapa.carros.append([v.carros[eu.id].position, UI.LIMA, 8.0]); mapa.mover()
	if _et_f:
		var gf := sim.fantasma_em().x - eu.s; var wf := v.fant.global_position + Vector3.UP * 1.5 if v.fant else Vector3.ZERO
		_et_f.visible = v.fant != null and v.fant.visible and _estado == "corrida" and gf > 6.0 and gf < 90.0 and not v.cam.is_position_behind(wf)
		if _et_f.visible: var ef := clampf(1.1 - gf / 110.0, .5, 1.0); _et_f.scale = Vector2(ef, ef); _et_f.position = v.cam.unproject_position(wf) - Vector2(_et_f.size.x * .5, _et_f.size.y) * ef; _et_f.modulate.a = clampf((90.0 - gf) / 25.0, 0.0, 1.0)
	# etiquetas sobre os rivais
	var mostra := _estado in ["corrida", "contagem"] and v.filme.is_empty()
	var usados: Array[Rect2] = []
	for i in 8:
		var c: Corrida.Carro = sim.ordem[7 - i]
		if c.jogador: continue
		var e: Control = etiquetas[c.id]; var no: Node2D = e.get_parent(); var g := c.s - eu.s
		var w := v.carros[c.id].global_position + Vector3.UP * 1.75
		no.visible = mostra and g > 1.0 and g < 110.0 and not v.cam.is_position_behind(w)
		if no.visible:
			var esc := clampf(1.15 - g / 110.0, 0.42, 1.0); no.scale = Vector2(esc, esc)
			var q := v.cam.unproject_position(w) - Vector2(e.size.x * 0.5, e.size.y) * esc
			var r := Rect2(q, e.size * esc)
			for u in usados:
				if u.intersects(r): r.position.y = u.position.y - r.size.y - 3
			usados.append(r); no.position = r.position
			no.modulate.a = clampf((110.0 - g) / 30.0, 0, 1)

func _ver_ativas() -> void:
	var eu := sim.eu
	for id in ativas_ui.keys():
		if not eu.recarga.has(id): ativas_ui[id].no.queue_free(); ativas_ui.erase(id)
	for id in eu.recarga:
		if not ativas_ui.has(id):
			var b := Button.new(); b.custom_minimum_size = Vector2(104, 104)
			var cor: Color = Dados.RAR_COR[eu.cartas[id].rar]
			for k in ["normal", "hover", "pressed", "focus", "disabled"]:
				var e := UI.est(UI.PAPEL, UI.PAPEL, 22, UI.TINTA, 5); b.add_theme_stylebox_override(k, e)
			var ic := UI.icone("c_" + id, 72); ic.position = Vector2(16, 16); ic.size = Vector2(72, 72); b.add_child(ic)
			var cob := ColorRect.new(); cob.color = Color(UI.TINTA, .74); cob.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(cob)
			var l := UI.sombra(UI.rot("", 34, UI.TXT, UI.F_NUM, 1), 8); l.set_anchors_preset(PRESET_FULL_RECT); b.add_child(l)
			b.pressed.connect(func(): UI._aperta(b); if not sim.tocar_ativa(id): Som.toca("erro", -10))
			ativas.add_child(b); UI.pop.call_deferred(b); ativas_ui[id] = {"no": b, "cob": cob, "l": l, "cor": cor}
		var a: Dictionary = ativas_ui[id]; var r: float = eu.recarga[id]; var pronto := r <= 0.0
		var f := clampf(r / sim.recarga_total(eu, id), 0.0, 1.0)
		a.cob.position = Vector2(8, 8); a.cob.size = Vector2(88, 88 * f); a.l.text = "" if pronto else str(ceili(r))
		var e: Estilo = a.no.get_theme_stylebox("normal")
		if a.get("p", null) != pronto:
			a.p = pronto; e.brilho = UI.LIMA if pronto else Color(0, 0, 0, 0); e.a = a.cor.lerp(Color.WHITE, .35) if pronto else UI.PAPEL2; e.b = e.a
			var eh: Estilo = a.no.get_theme_stylebox("hover"); eh.brilho = e.brilho; eh.a = e.a; eh.b = e.b; a.no.queue_redraw()
			if pronto: UI._aperta(a.no)

## Só vira narração o que decide: a troca de líder e o que acontece na última volta.
func _passou(o: Corrida.Carro, eu_passei: bool) -> void:
	var fim := int(maxf(sim.eu.s, 0.0) / sim.pista.L) >= sim.voltas - 1
	if eu_passei and sim.eu.colocacao == 1: narra("ponta", o.nome, fim)
	elif not eu_passei and sim.eu.colocacao == 2: narra("perdeu", o.nome, fim)
	elif fim: narra("passou" if eu_passei else "levou", o.nome)
func _nome(c: Corrida.Carro) -> String: return "VOCÊ" if c.jogador else c.nome
func _cn(c: Corrida.Carro) -> Color: return UI.LIMA if c.jogador else UI.TXT

func _eventos() -> void:
	while not sim.eventos.is_empty():
		var e: Dictionary = sim.eventos.pop_front(); Diario.marca = "evento " + str(e.t)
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
					var som := {"nitro": "nitro", "foguete": "vento", "emp": "emp", "oleo": "oleo", "escudo": "escudo", "ima": "ima", "ladrao": "carta_ladrao", "remendo": "carta_remendo"}
					Som.toca(som[e.id], 0.0 if e.c.jogador else -12.0)
					if e.id == "emp": v.onda(e.c, Color("b15cff"))
					if e.id == "ima": v.onda(e.c, Color("ff4b5f"), 9)
					if e.id == "ladrao": v.onda(e.c, Color("a04bff"), 7)
					if e.c.jogador: onoma({"nitro": "VRUUUM!", "foguete": "FSSST!", "emp": "ZAP!", "oleo": "SPLOT!", "escudo": "TUM!", "ima": "VUPT!", "ladrao": "CHUPA!", "remendo": "PLAC!"}[e.id], e.c, {"nitro": UI.CORAL, "emp": UI.ROXO, "escudo": UI.CIANO, "ima": UI.ROSA, "ladrao": UI.ROXO, "remendo": UI.VERDE}.get(e.id, UI.OURO), 46)
				if e.c.jogador:
					if e.manual: avisar(Dados.CARTAS[e.id].nome + "  +%d%%" % roundi((sim.bonus_toque() - 1.0) * 100), UI.LIMA, "c_" + e.id, 30)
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
					var ale: bool = e.id == "foguete"; var em: Corrida.Carro = e.em
					get_tree().create_timer(.36).timeout.connect(func():
						Som.toca("explosao", vol)
						if is_instance_valid(self) and _estado == "corrida" and v.is_inside_tree() and (pl or vol > -10.0): onoma("BUM!" if ale else "IIIRC!", em, UI.CORAL if ale else UI.ROXO, 62))
			"bloqueou":
				v.onda(e.em, UI.CIANO, 5); Som.toca("escudo", 0.0 if e.em.jogador else -14.0, 1.4)
				if e.em.jogador: avisar("BLOQUEADO!", UI.CIANO, "c_escudo"); onoma("TÓIM!", e.em, UI.CIANO)
			"passei": Som.toca("vento", -5, 1.2); onoma("ZUM!", e.o, UI.LIMA.darkened(.1), 44); noticia("VOCÊ", UI.LIMA, "seta_cima", e.o.nome, UI.TXT); _passou(e.o, true)
			"levei": _passou(e.o, false)
			"safety": Som.toca("safety", -4); Som.vibra(120); _narrou.erase("rel"); avisar("%s rodou!" % e.c.nome, UI.OURO, "sirene", 30); narra("safety", e.c.nome, true)
			"safety_sai": Som.toca("bip"); avisar("Safety car sai. Prepare-se!", Color("ffb060"), "sirene", 30)
			"relarga": Som.toca("largada", -3); Som.vibra(40); narra("relarga", "", true); v.mundo.festa(.8)
			"sem_safety": Som.toca("erro", -8); avisar("Cartas travadas com o safety car", UI.TXT2)
			"fala": if e.c.box_fase == 0: falar(e.c.nome, e.txt)
			"faisca": v.faisca(e.a); Som.toca("batida", -10)
			"poder": Som.toca("vento", -8, 1.5)
			"volta":
				if e.n <= sim.voltas: _compara(e.n, e.tempo, e.dif)
				Som.toca("torcida", -6); v.mundo.festa(1.0)
				if e.n == sim.voltas: _narra_t = 0.0; get_tree().create_timer(1.2).timeout.connect(func(): if is_instance_valid(self) and _estado in ["corrida", "cartas"]: narra("ultima", "", true))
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
	var f := ColorRect.new(); f.color = Color(UI.TINTA, .58); f.set_anchors_preset(PRESET_FULL_RECT); _cartas_no.add_child(f)
	var vb := UI.vb(16); vb.set_anchors_preset(PRESET_HCENTER_WIDE); vb.anchor_top = 0.36; vb.anchor_bottom = 0.36; vb.offset_left = 18; vb.offset_right = -18; vb.name = "V"; _cartas_no.add_child(vb)
	var h := UI.hb(10); vb.add_child(h)
	h.add_child(UI.sombra(UI.rot("QUAL VAI SER?", 46, UI.TXT, UI.F_GRA), 18)); h.add_child(UI.mola())
	h.add_child(UI.sombra(UI.rot("%d/%d" % [sim.eu.portao, sim.voltas * sim.pista.portoes.size()], 34, UI.LIMA, UI.F_GRA), 14))
	var hc := UI.hb(12); vb.add_child(hc)
	for i in sim.oferta.size():
		var c := carta(sim.oferta[i], sim.eu); hc.add_child(c)
		c.pressed.connect(_pegar.bind(i)); UI.pop.call_deferred(c, i * 0.06)
	var hh := UI.hb(12); vb.add_child(hh)
	# cartas que o jogador já tem
	var g := UI.hb(6); g.size_flags_horizontal = SIZE_EXPAND_FILL; hh.add_child(g)
	for id in sim.eu.cartas:
		var p := UI.painel(UI.est(Dados.RAR_COR[sim.eu.cartas[id].rar], Dados.RAR_COR[sim.eu.cartas[id].rar], 12, UI.TINTA, 3), 5, 5); g.add_child(p); p.add_child(UI.icone("c_" + id, 40))
	if sim.trocas > 0:
		var b := UI.botao("Trocar ×%d" % sim.trocas, "azul", func():
			if _estado == "cartas" and sim.trocar_cartas(): Som.toca("carta"); _desenha_cartas(), "dado", 26, 68)
		hh.add_child(b)

static func carta(q: Dictionary, c: Corrida.Carro = null) -> Button:
	var d: Dictionary = Dados.CARTAS[q.id]; var cor: Color = Dados.RAR_COR[q.rar]
	var b := Button.new(); b.custom_minimum_size = Vector2(0, 430); b.size_flags_horizontal = SIZE_EXPAND_FILL; b.size_flags_stretch_ratio = 1.0
	for k in ["normal", "hover", "pressed", "focus"]:
		if k == "focus": b.add_theme_stylebox_override(k, StyleBoxEmpty.new()); continue
		var e := UI.papel(UI.PAPEL if q.rar < 3 else Color("fff0b0"), 22, 8); e.reticula = Color(cor.lerp(UI.PAPEL, .45), 1)
		if q.rar >= 2: e.brilho = cor; e.brilho_t = 12
		if k == "pressed": e.a = UI.PAPEL2; e.b = UI.PAPEL2
		b.add_theme_stylebox_override(k, e)
	var v := UI.vb(6); v.set_anchors_preset(PRESET_FULL_RECT); v.offset_left = 12; v.offset_right = -12; v.offset_top = 14; v.offset_bottom = -14; b.add_child(v)
	var fx := UI.est(cor, cor, 12, UI.TINTA, 4)
	var p := UI.painel(fx, 8, 3); p.mouse_filter = MOUSE_FILTER_IGNORE; v.add_child(p)
	p.add_child(UI.rot("%s · %s" % [Dados.RARIDADE[q.rar], "Ativa" if d.tipo == "A" else "Passiva"], 21, UI.TINTA, UI.F_FOR, 1))
	v.add_child(UI.esp(2)); v.add_child(UI.icone("c_" + q.id, 104))
	var n := UI.rot(d.nome, 27, UI.INK, UI.F_GRA, 1); n.add_theme_constant_override("line_spacing", -12); n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(n)
	var ds := UI.rot(d.desc, 22, UI.INK2, UI.F_TXT, 1); ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; ds.size_flags_vertical = SIZE_EXPAND_FILL; v.add_child(ds)
	var val: float = d.v[q.rar]
	var tx := UI.rot(d.txt % roundi(val), 25, UI.INK, UI.F_FOR, 1); tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(tx)
	if q.fusao != "":
		var ef := UI.est(UI.LIMA, UI.LIMA, 9, UI.TINTA, 4)
		var pf := UI.painel(ef, 6, 3); v.add_child(pf); pf.mouse_filter = MOUSE_FILTER_IGNORE
		pf.add_child(UI.rot("FUSÃO!", 24, UI.TINTA, UI.F_GRA, 1)); UI.pulsa(pf, 1.05, .35)
	else:
		var hp := UI.hb(6, 1); v.add_child(hp)
		for k in 3:
			var on: bool = k < q.lv
			var r := UI.painel(UI.est(cor if on else UI.PAPEL2, cor if on else UI.PAPEL2, 6, UI.TINTA, 3), 0, 0); r.custom_minimum_size = Vector2(44, 16); r.mouse_filter = MOUSE_FILTER_IGNORE; hp.add_child(r)
	return b

func _pegar(i: int) -> void:
	if _estado != "cartas" or i >= sim.oferta.size(): return
	Som.toca("carta_" + sim.oferta[i].id, -3 + sim.oferta[i].rar * .6, 1.0 + sim.oferta[i].rar * 0.04); Som.vibra(25)
	sim.escolher(i)
	_estado = "corrida"; v.pausado = false; v.modo_cam = "perseguir"
	var n := _cartas_no; _cartas_no = null
	n.mouse_filter = MOUSE_FILTER_IGNORE
	for c in n.find_children("*", "Button", true, false): c.mouse_filter = MOUSE_FILTER_IGNORE
	var tw := n.create_tween(); tw.tween_property(n, "modulate:a", 0.0, .16); tw.tween_callback(n.queue_free)

func _mostrar_fusao(f: Dictionary) -> void:
	Som.toca("fusao"); Som.toca("carta_" + f.a, 0, .75); Som.vibra(120); v.onda(sim.eu, UI.LIMA, 14)
	create_tween().tween_callback(func(): Som.toca("carta_" + f.b, 0, 1.12)).set_delay(.22); _vinheta = 1.0; _tinta = UI.LIMA
	var e := UI.papel(UI.LIMA, 26, 10)
	var p := UI.painel(e, 30, 22); p.set_anchors_preset(PRESET_CENTER); p.grow_horizontal = GROW_DIRECTION_BOTH; p.grow_vertical = GROW_DIRECTION_BOTH; p.anchor_top = .42; p.anchor_bottom = .42; p.mouse_filter = MOUSE_FILTER_IGNORE; camada.add_child(p)
	var vb := UI.vb(6); p.add_child(vb)
	var h := UI.hb(12, 1); vb.add_child(h); h.add_child(UI.icone("c_" + f.a, 84)); h.add_child(UI.icone("mais", 40, UI.INK)); h.add_child(UI.icone("c_" + f.b, 84))
	vb.add_child(UI.rot(f.nome, 56, UI.INK, UI.F_GRA, 1)); vb.add_child(UI.rot(f.desc, 28, UI.INK, UI.F_FOR, 1))
	UI.pop.call_deferred(p, 0.0, 0.3)
	var tw := p.create_tween(); tw.tween_interval(1.9); tw.tween_property(p, "modulate:a", 0.0, .3); tw.tween_callback(p.queue_free)

# ---------- rádio ----------
func _abrir_radio() -> void:
	if _estado != "corrida" or sim.radio.is_empty(): return
	Som.toca("radio"); _radio_t = 5.5
	var e := UI.papel(UI.PAPEL, 24, 8)
	var p := UI.painel(e, 20, 16); p.set_anchors_preset(PRESET_HCENTER_WIDE); p.anchor_top = .56; p.anchor_bottom = .56; p.offset_left = 24; p.offset_right = -24; p.grow_vertical = GROW_DIRECTION_BEGIN; camada.add_child(p); _radio_no = p
	var vb := UI.vb(12); p.add_child(vb)
	var h := UI.hb(16); vb.add_child(h); h.add_child(UI.quadro(sim.radio.get("foto", "livia"), UI.CIANO, 122, 20))
	var vt := UI.vb(0); vt.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(vt)
	vt.add_child(UI.rot(sim.radio.get("quem", "LÍVIA") + " NO RÁDIO", 21, UI.INK2, UI.F_FOR))
	var l := UI.rot(sim.radio.txt, 30, UI.INK, UI.F_FOR); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; vt.add_child(l)
	_radio_barra = Desenhos.Barra.new(14); _radio_barra.cor = UI.CORAL; vb.add_child(_radio_barra)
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
	var vb := UI.vb(10); p.add_child(vb); vb.add_child(UI.rot("Parar no fim desta volta com qual pneu?", 27, UI.INK, UI.F_FOR, 1))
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
		var e: Estilo = b.get_theme_stylebox(q); if sel: e.a = UI.LIMA; e.b = Color("7fb800")
	var h: HBoxContainer = b.get_node("H"); h.add_child(Pneu.new(c.cor))
	var v := UI.vb(-2); v.size_flags_vertical = SIZE_SHRINK_CENTER; v.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(v)
	v.add_child(UI.rot(c.nome, 27, UI.INK, UI.F_FOR)); var l := UI.rot(c.desc, 18, UI.INK if sel else UI.INK2); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(l)
	return b

func _abrir_pit() -> void:
	Som.toca("pistola"); _box_f = 0.0; _box_tocou = false
	var p := UI.painel(null, 22, 18); p.set_anchors_preset(PRESET_HCENTER_WIDE); p.anchor_top = .52; p.anchor_bottom = .52; p.offset_left = 30; p.offset_right = -30; p.grow_vertical = GROW_DIRECTION_BEGIN; camada.add_child(p); _box_no = p
	var vb := UI.vb(14); p.add_child(vb); vb.add_child(UI.rot("PARE NO VERDE", 42, UI.INK, UI.F_GRA, 1))
	var t := Control.new(); t.custom_minimum_size = Vector2(0, 64); vb.add_child(t)
	t.draw.connect(func():
		var w := t.size.x
		t.draw_rect(Rect2(0, 12, w, 40), UI.TINTA); t.draw_rect(Rect2(w * .30, 12, w * .40, 40), UI.OURO); t.draw_rect(Rect2(w * .43, 12, w * .14, 40), UI.VERDE)
		t.draw_rect(Rect2(0, 12, w, 40), UI.TINTA, false, 5); t.draw_rect(Rect2(w * _box_pos() - 10, 0, 20, 64), UI.TINTA); t.draw_rect(Rect2(w * _box_pos() - 5, 5, 10, 54), Color.WHITE))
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
func _compara(n: int, tv: float, dif: float) -> void:
	var fim := n == sim.voltas; var t := ("ÚLTIMA VOLTA!   " if fim else "Volta %d   " % n) + UI.tempo(tv).replace(".", ","); var cor := UI.OURO if fim else UI.TXT
	if dif < 0.0: Som.toca("perfeito", -5); t += "  recorde!"; cor = UI.LIMA
	elif dif < INF: t += "  +%s" % UI.dec(dif, 2)
	avisar(t, cor, "", 32)

## Melhor ultrapassagem, com câmera de TV. Um toque pula; no modo 2x nem aparece.
var _viu := false
func _tem_replay() -> bool: return not _viu and not sim.lance.is_empty() and not Jogo.d.vel2 and Jogo.d.replay
func _replay() -> void:
	_viu = true; _estado = "replay"; esq.visible = false; dir.visible = false; camada.visible = false; tela_fx.visible = false
	var l: Dictionary = sim.lance; var r := Control.new(); r.set_anchors_preset(PRESET_FULL_RECT); r.mouse_filter = MOUSE_FILTER_STOP; add_child(r)
	r.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: v.parar_replay())
	for k in 2: # faixas de cinema com borda inclinada
		var f := Polygon2D.new(); f.color = UI.TINTA; var h := 150.0 + topo; var y := size.y
		f.polygon = PackedVector2Array([Vector2(0, 0), Vector2(size.x, 0), Vector2(size.x, h - 34), Vector2(0, h)]) if k == 0 else PackedVector2Array([Vector2(0, y), Vector2(size.x, y), Vector2(size.x, y - 330), Vector2(0, y - 296)]); r.add_child(f)
	var s := UI.selo("REPLAY", UI.CORAL, 36, UI.TXT, UI.F_GRA); s.position = Vector2(24, topo + 26); r.add_child(s); UI.pulsa(s, 1.06, .4)
	var vb := UI.vb(2); vb.set_anchors_preset(PRESET_BOTTOM_WIDE); vb.offset_left = 26; vb.offset_right = -26; vb.offset_top = -262; vb.offset_bottom = -40; r.add_child(vb)
	vb.add_child(UI.rot("ÚLTIMA VOLTA" if l.volta == sim.voltas else "VOLTA %d" % l.volta, 28, UI.LIMA, UI.F_FOR))
	var t := UI.rot("Você passa %s" % l.nome, 50, UI.TXT, UI.F_GRA); t.clip_text = true; vb.add_child(t)
	vb.add_child(UI.rot("e assume a ponta!" if l.pos == 1 else "e sobe para %dº" % l.pos, 34, UI.OURO, UI.F_GRA)); vb.add_child(UI.rot("Toque para pular", 21, UI.TXT2, UI.F_TXT, 2))
	if Jogo.d.narrador: var lg := legenda(frase("replay", l.nome), 29); lg.set_anchors_preset(PRESET_BOTTOM_WIDE); lg.offset_left = 26; lg.offset_right = -60; lg.offset_top = -430; lg.offset_bottom = -350; lg.grow_vertical = GROW_DIRECTION_BEGIN; r.add_child(lg); UI.pop.call_deferred(lg, .25, .8)
	Som.toca("rebobina", -10, 1.4)
	v.terminou_replay.connect(func(): r.queue_free(); camada.visible = true; tela_fx.visible = true; esq.visible = true; dir.visible = true; _estado = "fim"; _t = 1.8; (v.confete() if sim.eu.colocacao <= 3 else null), CONNECT_ONE_SHOT)
	v.repetir(l)

func _chegada() -> void:
	_estado = "fim"; _t = 0.0; _fechar_radio()
	painel.visible = false
	if camada.has_node("Comp"): camada.get_node("Comp").queue_free()
	var pos := sim.eu.colocacao
	Som.musica(""); Som.toca("vitoria" if pos <= 3 else "derrota"); Som.toca("torcida", -4); v.mundo.festa(1.4 if pos <= 3 else .8)
	var l := UI.sombra(UI.rot("VITÓRIA!" if pos == 1 else ("PÓDIO!" if pos <= 3 else "%dº LUGAR" % pos), 112, UI.LIMA if pos <= 3 else UI.TXT, UI.F_GRA, 1), 34)
	l.set_anchors_preset(PRESET_HCENTER_WIDE); l.anchor_top = .36; l.anchor_bottom = .36; camada.add_child(l); UI.pop.call_deferred(l, 0.0, .3)
	var tw := l.create_tween(); tw.tween_interval(2.3); tw.tween_property(l, "modulate:a", 0.0, .25); tw.tween_callback(l.queue_free)

func _linha(txt: String, val: int, icon := "moeda") -> HBoxContainer:
	var h := UI.hb(8); h.add_child(UI.rot(txt, 26, UI.INK2, UI.F_FOR)); h.add_child(UI.mola()); h.add_child(UI.rot("+" + UI.num(val), 29, UI.INK, UI.F_NUM)); h.add_child(UI.icone(icon, 30)); return h

## Pódio: os degraus sobem do 3º para o 1º. Passa sozinho ou com um toque.
var _pod: Control
func _podio() -> void:
	_fecha_conta()
	_pod = Control.new(); _pod.set_anchors_preset(PRESET_FULL_RECT); _pod.mouse_filter = MOUSE_FILTER_STOP; add_child(_pod); esq.visible = false; dir.visible = false
	_pod.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: _sai_podio())
	var alt := size.y; Som.toca("podio", -3)
	for k in 3: # k = colocação - 1
		var c: Corrida.Carro = sim.ordem[k]; var x: float = [246.0, 20.0, 472.0][k]; var h: float = [400.0, 300.0, 220.0][k]; var cor: Color = [Color("ffc21a"), Color("c3cde6"), Color("e8843c")][k]
		var g := Control.new(); g.position = Vector2(x, alt); g.size = Vector2(228, h); g.mouse_filter = MOUSE_FILTER_IGNORE; _pod.add_child(g)
		var b := UI.painel(UI.papel(cor, 18, 8), 8, 14); b.set_anchors_preset(PRESET_FULL_RECT); b.offset_bottom = 40; b.mouse_filter = MOUSE_FILTER_IGNORE; g.add_child(b); var vb := UI.vb(-6); b.add_child(vb)
		vb.add_child(UI.sombra(UI.rot("%dº" % c.colocacao, 104 if k == 0 else 84, UI.TXT, UI.F_GRA, 1), 24)); var n := UI.rot(c.nome, 27, UI.INK, UI.F_FOR, 1); n.clip_text = true; vb.add_child(n)
		var f := UI.quadro(Jogo.rosto() if c.jogador else Dados.rival(c.nome).foto, UI.LIMA if c.jogador else c.cor, 176 if k == 0 else 152, 26); var lf := 176.0 if k == 0 else 152.0; f.position = Vector2(114 - lf * .5, -lf + 6); g.add_child(f)
		if k == 0: var t := UI.icone("trofeu", 84, UI.OURO); t.position = Vector2(72, -lf - 82); g.add_child(t)
		var tw := g.create_tween(); tw.tween_interval([.75, .4, .1][k]); tw.tween_callback(func(): Som.toca("peca", -6, [1.3, 1.12, 1.0][k])); tw.tween_property(g, "position:y", alt - h, .38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if c.jogador: tw.tween_callback(func(): UI.pop(f, 0.0, 1.35); v.confete())
	# quem dividiu o pódio com você comenta: o vencedor provoca, o vencido reconhece
	var fa: Corrida.Carro = sim.ordem[1] if sim.ordem[0].jogador else sim.ordem[0]
	var ba := Carreira.balao(Dados.rival(fa.nome).foto, fa.nome.to_upper(), Dados.FALA_PODIO[fa.nome][1 if sim.ordem[0].jogador else 0], fa.cor, 110); ba.position = Vector2(34, alt - 850); ba.size = Vector2(652, 0); ba.modulate.a = 0; _pod.add_child(ba)
	var tb := ba.create_tween(); tb.tween_interval(1.5); tb.tween_callback(func(): ba.modulate.a = 1.0; UI.pop(ba, 0.0, .8); Som.toca("radio", -8))
	_pod.create_tween().tween_callback(_sai_podio).set_delay(4.8)
func _sai_podio() -> void:
	if _pod == null or not _pod.visible or _res: return
	_pod.visible = false; _resultado()

func _resultado() -> void:
	var r := _fecha_conta()
	esq.visible = false; dir.visible = false
	_res = Control.new(); _res.set_anchors_preset(PRESET_FULL_RECT); add_child(_res)
	var p := UI.painel(null, 22, 16); p.set_anchors_preset(PRESET_BOTTOM_WIDE); p.offset_left = 16; p.offset_right = -24; p.offset_bottom = -26; p.grow_vertical = GROW_DIRECTION_BEGIN; _res.add_child(p)
	var vb := UI.vb(10); p.add_child(vb)
	var cab := UI.hb(16); vb.add_child(cab)
	cab.add_child(UI.quadro(Jogo.rosto(), UI.LIMA if r.pos <= 3 else UI.PAPEL2, 118, 20))
	cab.add_child(UI.sombra(UI.rot("%dº" % r.pos, 92, UI.OURO if r.pos <= 3 else UI.TXT, UI.F_GRA), 24))
	var ct := UI.vb(-2); ct.size_flags_horizontal = SIZE_EXPAND_FILL; ct.size_flags_vertical = SIZE_SHRINK_CENTER; cab.add_child(ct)
	ct.add_child(UI.rot(sim.pista.info.nome, 28, UI.INK, UI.F_FOR)); ct.add_child(UI.rot("Melhor volta " + UI.tempo(maxf(0, r.volta)).replace(".", ","), 23, UI.INK2, UI.F_FOR))
	if r.recorde: var sr := UI.selo("RECORDE!", UI.CORAL, 22, UI.TXT); sr.size_flags_horizontal = SIZE_SHRINK_BEGIN; ct.add_child(sr)
	if r.era_final:
		var ok: bool = r.final_ok; vb.add_child(UI.selo("FINAL VENCIDA! %s ficou para trás" % r.chefe if ok else "%s levou a final. Volte com 40 pontos!" % r.chefe, UI.LIMA if ok else UI.CORAL, 25, UI.INK if ok else UI.TXT))
	if not r.duelo.is_empty():
		var ok: bool = r.duelo.ok; vb.add_child(UI.selo("DUELO VENCIDO contra %s!" % r.duelo.nome if ok else "%s venceu o duelo" % r.duelo.nome, UI.LIMA if ok else UI.CORAL, 26, UI.INK if ok else UI.TXT))
		if r.duelo.g > 0:
			var pd := UI.painel(UI.est(Dados.DUELOS[r.duelo.nv - 1].cor, Dados.DUELOS[r.duelo.nv - 1].cor, 12, UI.TINTA, 3), 12, 4); vb.add_child(pd); var hd := UI.hb(8); pd.add_child(hd); hd.add_child(Desafios.Fita.new(r.duelo.nv - 1, true, 44))
			var ld := UI.rot("Medalha de " + Dados.DUELOS[r.duelo.nv - 1].nome + ("  +  pintura do rival" if r.duelo.pint else ("  +  pintura Lenda!" if r.duelo.lenda else "")), 23, UI.INK, UI.F_FOR); ld.size_flags_horizontal = SIZE_EXPAND_FILL; ld.clip_text = true; hd.add_child(ld); hd.add_child(UI.rot("+%d" % r.duelo.g, 26, UI.INK, UI.F_NUM)); hd.add_child(UI.icone("gema", 30))
	# classificação compacta
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 8); g.add_theme_constant_override("v_separation", 4); vb.add_child(g)
	for k in 8:
		var c: Corrida.Carro = sim.ordem[k / 2 + (4 if k % 2 else 0)]; var ruim: bool = c.nome in [r.nem_nome, r.chefe] and not c.jogador
		var fc := UI.LIMA if c.jogador else (Color("ffb3ae") if ruim else UI.PAPEL2)
		var q := UI.painel(UI.est(fc, fc, 9, Color(0, 0, 0, 0), 0), 6, 2); q.size_flags_horizontal = SIZE_EXPAND_FILL; g.add_child(q); var h := UI.hb(8); q.add_child(h)
		h.add_child(UI.rot(str(c.colocacao), 24, UI.INK, UI.F_NUM)); h.add_child(UI.quadro(Jogo.rosto() if c.jogador else Dados.rival(c.nome).foto, c.cor, 34, 7)); var ln := UI.rot(c.nome, 22, UI.INK, UI.F_FOR); ln.size_flags_horizontal = SIZE_EXPAND_FILL; ln.clip_text = true; h.add_child(ln)
		h.add_child(UI.rot(UI.tempo(c.fim).replace(".", ",") if k == 0 else "+" + UI.dec(sim.diferenca(c)), 21, UI.INK2 if not c.jogador else UI.INK, UI.F_NUM))
	if not r.copa.is_empty():
		var c0: Dictionary = Jogo.d.copa; var tx := "%s  +%d  ·  %d pontos" % [Jogo.copa_info().nome, r.copa.p, c0.p]
		tx += "  ·  %dº" % r.copa.lugar
		if not r.copa.novos.is_empty(): tx = "TROFÉU %s DA COPA!" % r.copa.novos[-1].nome.to_upper()
		var sc := UI.selo(tx, Jogo.copa_info().cor, 25, UI.TXT); sc.size_flags_horizontal = SIZE_SHRINK_CENTER; vb.add_child(sc)
	var md := sim.melhor_decisao()
	if not md.is_empty():
		var pd := UI.painel(UI.est(UI.CIANO, UI.CIANO, 12, UI.TINTA, 3), 12, 4); vb.add_child(pd); var hd := UI.hb(8); pd.add_child(hd); hd.add_child(UI.icone("estrela", 30, UI.TINTA))
		var ld := UI.rot("Melhor decisão: " + md.txt, 23, UI.INK, UI.F_FOR); ld.size_flags_horizontal = SIZE_EXPAND_FILL; ld.clip_text = true; hd.add_child(ld); hd.add_child(UI.rot("+%d posiç%s" % [md.g, "ões" if md.g > 1 else "ão"], 24, UI.INK, UI.F_NUM))
	if not r.selos.is_empty():
		var id: String = sim.pista.info.id; var gs := 0; for i in r.selos: gs += Dados.SELO_GEMAS[i]
		var ps := UI.painel(UI.est(Color("b06bff"), Color("b06bff"), 12, UI.TINTA, 3), 12, 4); vb.add_child(ps); var hs := UI.hb(8); ps.add_child(hs); for i in r.selos: hs.add_child(Desafios.Selo.new(i, true, 36))
		var ls := UI.rot("Pista dominada!" if Jogo.d.pistas[id] == 7 else ("Selo novo: " + Dados.selo_nome(id, r.selos[0]) if r.selos.size() == 1 else "%d selos novos desta pista" % r.selos.size()), 23, UI.TXT, UI.F_FOR); ls.size_flags_horizontal = SIZE_EXPAND_FILL; ls.clip_text = true; hs.add_child(ls); hs.add_child(UI.rot("+%d" % gs, 25, UI.TXT, UI.F_NUM)); hs.add_child(UI.icone("gema", 30))
	if not r.dsem.is_empty(): vb.add_child(Desafios.semana_pill(r.dsem))
	if r.dseq > 1: var sq := UI.selo("%d dias seguidos correndo!" % r.dseq, Color("ff8a1f"), 24); sq.size_flags_horizontal = SIZE_SHRINK_CENTER; vb.add_child(sq)
	# prêmios
	var vp := UI.vb(0); vb.add_child(vp)
	vp.add_child(_linha("Prêmio da pista", r.moedas))
	if r.salario > 0: vp.add_child(_linha("Salário %s" % Dados.EQUIPES[Jogo.d.equipe].nome, r.salario))
	if r.bonus_eq > 0: vp.add_child(_linha("Meta da equipe batida!", r.bonus_eq))
	if r.bonus > 0: vp.add_child(_linha("%d ultrapassagens" % r.ultra, r.bonus))
	if r.nem > 0: vp.add_child(_linha("Venceu o Nêmesis %s" % r.nem_nome, r.nem))
	if r.aposta > 0: vp.add_child(_linha("Aposta do patrocinador", r.aposta))
	if r.conta > 0: vp.add_child(_linha("Conta acertada com rival", r.conta))
	if r.gemas > 0: vp.add_child(_linha("Gemas", r.gemas, "gema"))
	var ht := UI.painel(UI.est(UI.OURO, UI.OURO, 14, UI.TINTA, 4), 14, 4); vb.add_child(ht); var hh := UI.hb(8); ht.add_child(hh)
	hh.add_child(UI.rot("TOTAL", 28, UI.INK, UI.F_FOR)); hh.add_child(UI.mola()); var lt := UI.rot(UI.num(r.total), 38, UI.INK, UI.F_GRA); hh.add_child(lt); hh.add_child(UI.icone("moeda", 40))
	if Jogo.video_disponivel():
		var bd := UI.botao("Dobrar", "rosa", Callable(), "video", 26, 60); hh.add_child(bd)
		bd.pressed.connect(func():
			if bd.disabled: return
			bd.disabled = true
			Jogo.ver_video(func(): Jogo.ganhar(r.total))
			bd.visible = false; Som.toca("moeda"); lt.create_tween().tween_method(func(x): lt.text = UI.num(int(x)), float(r.total), r.total * 2.0, .6); UI.pop(lt, 0, 1.5))
	# carreira
	var hl := UI.hb(14); vb.add_child(hl)
	hl.add_child(UI.liga(r.antes.liga, 124))
	var vl := UI.vb(4); vl.size_flags_horizontal = SIZE_EXPAND_FILL; vl.size_flags_vertical = SIZE_SHRINK_CENTER; hl.add_child(vl)
	var h2 := UI.hb(8); vl.add_child(h2); h2.add_child(UI.rot(Dados.liga_nome(r.antes.liga), 30, UI.INK, UI.F_GRA)); h2.add_child(UI.mola())
	if not r.duelo.is_empty(): h2.add_child(UI.rot("Duelo não conta", 23, UI.INK2, UI.F_FOR))
	elif not r.era_final or not r.final_ok: h2.add_child(UI.rot("%+d pontos" % r.pts, 28, Color("168a45") if r.pts > 0 else (UI.INK2 if r.pts == 0 else Color("d02a3a")), UI.F_FOR))
	var ba := Desenhos.Barra.new(24); ba.v = r.antes.pontos / 40.0; ba.cor = UI.LIMA; vl.add_child(ba)
	var tx := "Faltam %d pontos para %s" % [40 - Jogo.d.pontos, Dados.liga_nome(Jogo.d.liga + 1)]
	if r.abriu_final: tx = "Final liberada: vença %s para subir!" % Dados.LIGA_INFO[Dados.liga_idx(Jogo.d.liga)].chefe
	elif Jogo.d.final: tx = "Final esperando: vença %s para subir!" % Dados.LIGA_INFO[Dados.liga_idx(Jogo.d.liga)].chefe
	elif r.subiu: tx = "Subiu para %s!" % Dados.liga_nome(Jogo.d.liga)
	vl.add_child(UI.rot(tx, 23, UI.INK2, UI.F_FOR))
	var tw := create_tween(); tw.tween_interval(.5)
	tw.tween_property(ba, "v", 1.0 if r.subiu or r.abriu_final else Jogo.d.pontos / 40.0, .7)
	if r.subiu:
		v.confete(); tw.tween_interval(.25); tw.tween_callback(func(): var pr := Carreira.Promocao.new(r.degraus); add_child(pr); pr.fechou.connect(_rivais_falam.bind(r.rivais)))
	elif not r.rivais.is_empty(): tw.tween_interval(.4); tw.tween_callback(_rivais_falam.bind(r.rivais))
	var nd := Jogo.desafios_pendentes()
	if nd > 0:
		var bn := UI.botao("Desafios: %d prêmio%s esperando" % [nd, "s" if nd > 1 else ""], "ouro", func(): sair.emit("desafios"), "alvo", 25, 62); vb.add_child(bn)
	# quem manda no ritmo é você: a próxima corrida só começa no toque
	var hb := UI.hb(8); vb.add_child(hb)
	for q in [["Início", "escuro", "inicio", "voltar"], ["Garagem", "azul", "garagem", "chave"]]:
		var b := UI.botao(q[0], q[1], func(): sair.emit(q[2]), "", 27, 94); b.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(b)
	if not r.duelo.is_empty() and not r.duelo.ok:
		var br := UI.botao("REVANCHE", "coral", func(): sair.emit("revanche"), "nemesis", 32, 94); br.size_flags_horizontal = SIZE_EXPAND_FILL; br.size_flags_stretch_ratio = 2.0; hb.add_child(br); UI.pop.call_deferred(p); Som.toca("moeda", -4); return
	var b2 := UI.botao("PRÓXIMA", "coral" if Jogo.d.final else "lima", func(): sair.emit("corrida"), "bandeira", 36, 94); b2.size_flags_horizontal = SIZE_EXPAND_FILL; b2.size_flags_stretch_ratio = 2.0; hb.add_child(b2)
	UI.pop.call_deferred(p); Som.toca("moeda", -4)

## Um rival mudou de ideia sobre você nesta corrida: conta na hora (no máximo dois por vez).
func _rivais_falam(ev: Array) -> void:
	var fs := []
	for e in ev.slice(0, 2):
		var tx: String = {"furia": "%s Agora é pessoal!\n(Está furioso. Termine na frente e ganhe %d moedas.)" % [Dados.FALAS[e[0]][0], Jogo.premio_conta()],
			"conta": "Tá bom, tá bom. Você venceu essa.\n(Conta acertada: +%d moedas. A raiva passou.)" % Jogo.premio_conta(),
			"amigo": "%s\n(Respeito conquistado: +1 ficha de piloto, e mira nos outros.)" % Dados.FALAS[e[0]][1]}[e[1]]
		fs.append([Dados.rival(e[0]).foto, e[0].to_upper(), tx])
	if not fs.is_empty(): add_child(Carreira.Dialogo.new(fs))

## Roda desenhada com a cor do composto.
class Pneu extends Control:
	var cor: Color
	func _init(c: Color) -> void: cor = c; custom_minimum_size = Vector2(58, 58); mouse_filter = MOUSE_FILTER_IGNORE; size_flags_vertical = SIZE_SHRINK_CENTER
	func _draw() -> void:
		var c := size * .5; draw_circle(c, 28, UI.TINTA, true, -1, true); draw_circle(c, 21, cor, true, -1, true); draw_circle(c, 15, UI.TINTA, true, -1, true); draw_circle(c, 9, UI.PAPEL2, true, -1, true)

## Onomatopeia de quadrinho presa a um carro.
func onoma(t: String, c: Corrida.Carro, cor := UI.OURO, tam := 54) -> void:
	var w: Vector3 = v.carros[c.id].global_position + Vector3.UP * 1.2
	if v.cam.is_position_behind(w): return
	var q := v.cam.unproject_position(w)
	if q.y < 0 or q.y > size.y: return
	if not c.jogador: tam = int(tam * clampf(1.2 - absf(c.s - sim.eu.s) / 90.0, .45, 1.0))
	var n := Control.new(); n.mouse_filter = MOUSE_FILTER_IGNORE; add_child(n); move_child(n, 2); n.position = Vector2(clampf(q.x + randf_range(-60, 60), 110, 610), clampf(q.y - tam * 1.6, 420, size.y - 420)); n.rotation = randf_range(-.18, .18)
	n.draw.connect(func():
		var lx := UI.F_GRA.get_string_size(t, 0, -1, tam).x * .5 + tam * .5
		for k in 2:
			var p := PackedVector2Array(); var g := 1.0 - k * .1
			for i in 22: p.append(Vector2.from_angle(i * TAU / 22) * Vector2(lx * 1.25, tam * 1.15) * g * (1.0 if i % 2 == 0 else .72))
			n.draw_colored_polygon(p, UI.TINTA if k == 0 else cor))
	var l := UI.sombra(UI.rot(t, tam, UI.TXT, UI.F_GRA, 1), 16); l.size = Vector2(400, tam * 1.5); l.position = Vector2(-200, -tam * .78); n.add_child(l)
	n.scale = Vector2(.2, .2); var tw := n.create_tween(); tw.tween_property(n, "scale", Vector2.ONE, .16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_interval(.42); tw.tween_property(n, "modulate:a", 0.0, .15); tw.tween_callback(n.queue_free)
