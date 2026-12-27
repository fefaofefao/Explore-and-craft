class_name UI
## Peças de interface: cores, fontes, rótulos, botões, painéis.
## Identidade "quadrinho de corrida": papel, tinta grossa, cor chapada, sombra dura.
const TINTA := Color("1a0f2e")
const PAPEL := Color("fff6e6")
const PAPEL2 := Color("f3e2c6")
const LIMA := Color("c8ff2e")
const OURO := Color("ffc21a")
const CIANO := Color("17d4c2")
const CORAL := Color("ff4b4b")
const VERDE := Color("2ecf6b")
const ROXO := Color("6b3bff")
const AZUL := Color("2f7bff")
const ROSA := Color("ff4b8b")
const TXT := Color("fff6e6")      # texto sobre tinta ou sobre a corrida
const TXT2 := Color("cbbfe0")
const INK := TINTA                # texto sobre papel
const INK2 := Color("75658f")
const F_TIT := preload("res://assets/fonts/titulo.woff2")
const F_GRA := preload("res://assets/fonts/grande.woff2")
const F_NUM := preload("res://assets/fonts/num.woff2")
const F_TXT := preload("res://assets/fonts/texto.woff2")
const F_FOR := preload("res://assets/fonts/forte.woff2")

## Objeto 3D renderizado, em qualquer tamanho (ao contrário de icone(), que troca pelo símbolo chapado quando é pequeno).
static func item(n: String, tam: float) -> TextureRect:
	var t := foto("zero", tam); t.texture = load("res://assets/itens/%s.png" % n); return t

## Atalho da tela inicial: placa colorida, objeto 3D saltando para fora e uma plaquinha com o estado.
class Atalho extends Button:
	const L := 118.0
	var ic: Control; var sub: Label; var _chip: PanelContainer; var _ch: HBoxContainer
	func _init(nome: String, arte: Control, cor: Color, acao: Callable, viva := false) -> void:
		custom_minimum_size = Vector2(L, 134); size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		for k in ["normal", "hover", "pressed", "disabled", "focus"]: add_theme_stylebox_override(k, StyleBoxEmpty.new())
		var fd := Panel.new(); fd.mouse_filter = MOUSE_FILTER_IGNORE; fd.position = Vector2(0, 12); fd.size = Vector2(L, 98)
		var e := UI.est(cor.lightened(.22), cor.darkened(.10), 24, UI.TINTA, 5); e.sombra = Vector2(3, 6); e.reticula = Color(cor.darkened(.24), 1); e.topo = .55
		if viva: e.brilho = UI.PAPEL; e.brilho_t = 7
		fd.add_theme_stylebox_override("panel", e); add_child(fd)
		ic = arte; ic.mouse_filter = MOUSE_FILTER_IGNORE; ic.position = Vector2((L - 92) * .5, -4); ic.size = Vector2(92, 92); ic.pivot_offset = Vector2(46, 60); add_child(ic)
		var l := UI.sombra(UI.rot(nome, 25, UI.TXT, UI.F_GRA, 1), 13); l.position = Vector2(-10, 74); l.size = Vector2(L + 20, 34); add_child(l)
		_chip = UI.painel(UI.est(UI.TINTA, UI.TINTA, 11, UI.TINTA, 0), 9, 0); _chip.mouse_filter = MOUSE_FILTER_IGNORE; _chip.set_anchors_preset(PRESET_CENTER_TOP); _chip.grow_horizontal = GROW_DIRECTION_BOTH; _chip.offset_left = 0; _chip.offset_right = 0; _chip.offset_top = 105; _chip.visible = false; add_child(_chip)
		_ch = UI.hb(4, 1); _chip.add_child(_ch); sub = UI.rot("", 20, UI.TXT, UI.F_NUM, 1); _ch.add_child(sub)
		pressed.connect(func():
			Som.toca("clique", -6); UI._aperta(self)
			if acao.is_valid(): acao.call())
		if viva: ready.connect(_balanca)
	func estado(t: String, cor := UI.TXT, icon: Control = null) -> Atalho:
		sub.text = t; sub.add_theme_color_override("font_color", cor); _chip.visible = t != ""
		if icon and _ch.get_child_count() < 2: _ch.add_child(icon); _ch.move_child(icon, 0)
		return self
	## Tem prêmio esperando: o objeto dá uma sacudida de vez em quando.
	func _balanca() -> void:
		var tw := ic.create_tween().set_loops(); tw.tween_interval(randf_range(1.6, 2.8))
		for a in [-.13, .12, -.08, .05, 0.0]: tw.tween_property(ic, "rotation", a, .08)

static func rot(txt: String, tam := 28, cor := TXT, fonte: Font = F_TXT, alin := 0) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_override("font", fonte)
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.horizontal_alignment = alin as HorizontalAlignment
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func sombra(l: Label, t := 5, c := TINTA) -> Label:
	l.add_theme_constant_override("outline_size", t)
	l.add_theme_color_override("font_outline_color", c)
	return l

const ITENS := ["motor", "asa_d", "asa_t", "pneus", "carro", "moeda", "gema", "ficha", "caixa_azul", "caixa_roxa", "caixa_ouro"]
static func icone(n: String, tam := 40.0, cor := Color.WHITE) -> TextureRect:
	var t := TextureRect.new()
	# peças, moeda, gema e ficha têm versão 3D renderizada; o resto é símbolo de uma cor
	var rico: String = "carro" if n == "carroceria" else n
	if rico in ITENS and tam >= 44.0: t.texture = load("res://assets/itens/%s.png" % rico); tam *= 1.12; cor = Color(1, 1, 1, cor.a)
	else: t.texture = load("res://assets/icons/%s.svg" % n)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(tam, tam)
	t.modulate = cor
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return t

static func est(a: Color, b: Color, raio := 18.0, borda := TINTA, larg := 4.0) -> Estilo:
	var e := Estilo.new()
	e.a = a; e.b = b; e.raio = raio; e.borda = borda; e.larg = larg
	return e

## Cartão de papel com sombra dura.
static func papel(cor := PAPEL, raio := 20.0, sombra := 7.0, pontos := true) -> Estilo:
	var e := est(cor, cor, raio, TINTA, 5.0)
	e.sombra = Vector2(sombra * .7, sombra)
	if pontos: e.reticula = Color(cor.darkened(.10), 1)
	return e

static func painel(e: StyleBox = null, mh := 24.0, mv := 20.0) -> PanelContainer:
	var p := PanelContainer.new()
	if e == null: e = papel()
	if e is Estilo: e.margens(mh, mv)
	p.add_theme_stylebox_override("panel", e)
	return p

## Etiqueta inclinada, usada em títulos e selos.
static func selo(t: String, cor := LIMA, tam := 26, ct := TINTA, fonte: Font = null) -> PanelContainer:
	var e := est(cor, cor, 7, TINTA, 4); e.incl = 12
	var p := painel(e, 18, 3); p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(rot(t, tam, ct, fonte if fonte else F_FOR, 1))
	return p

static func foto(id: String, tam := 96.0) -> TextureRect:
	var t := TextureRect.new(); t.texture = load("res://assets/retratos/%s.png" % id)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(tam, tam); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER; t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return t
static func emblema(n: String, tam := 96.0) -> TextureRect:
	var t := foto("zero", tam); t.texture = tex_emblema(n); return t
static func tex_emblema(n: String) -> Texture2D: return load("res://assets/emblemas/%s.png" % n)
static func liga(n: int, tam := 96.0) -> TextureRect: return emblema("liga_%d" % mini(n, 25), tam)

## Retrato dentro de um quadro colorido.
static func quadro(id: String, cor: Color, tam := 96.0, raio := 16.0) -> Control:
	var c := Panel.new(); c.custom_minimum_size = Vector2(tam, tam); c.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW; c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var larg := clampf(tam * .04, 2.5, 6.0)
	var e := est(cor, cor, raio, TINTA, larg); e.reticula = Color(cor.darkened(.16), 1) if tam > 70 else Color(0, 0, 0, 0)
	c.add_theme_stylebox_override("panel", e)
	var f := foto(id, 0); f.set_anchors_preset(Control.PRESET_FULL_RECT); f.offset_top = tam * .05; f.offset_left = larg; f.offset_right = -larg; f.offset_bottom = -larg; c.add_child(f)
	if tam < 110.0: f.offset_left = -tam * .12; f.offset_right = tam * .12; f.offset_top = -tam * .17; f.offset_bottom = tam * .07   # pequeno: aproxima do rosto
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER; c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return c

static func estrelas(n: int, tam := 24.0) -> HBoxContainer:
	var h := hb(1, 1); h.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for i in 5: h.add_child(Estrela.new(i < n, tam))
	return h
class Estrela extends Control:
	var on := true
	func _init(o: bool, t: float) -> void: on = o; custom_minimum_size = Vector2(t, t); mouse_filter = MOUSE_FILTER_IGNORE
	func _draw() -> void:
		for k in 2:
			var p := PackedVector2Array(); var r := size.x * (.56 if k == 0 else .40)
			for i in 10: p.append(size * .5 + Vector2.from_angle(-PI / 2 + i * PI / 5) * (r if i % 2 == 0 else r * .52))
			draw_colored_polygon(p, TINTA if k == 0 else (OURO if on else Color("b9a9c9"))); p.append(p[0]); draw_polyline(p, TINTA if k == 0 else (OURO if on else Color("b9a9c9")), 1.0, true)

## Fundo animado das telas: raios e retícula.
static func fundo(a: Color, b: Color, centro := Vector2(.5, .3)) -> ColorRect:
	var c := ColorRect.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new(); m.shader = preload("res://assets/shaders/fundo.gdshader")
	m.set_shader_parameter("a", a); m.set_shader_parameter("b", b); m.set_shader_parameter("centro", centro); c.material = m
	return c

static func vb(sep := 12) -> VBoxContainer:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", sep); v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v
static func hb(sep := 12, alin := 0) -> HBoxContainer:
	var v := HBoxContainer.new(); v.add_theme_constant_override("separation", sep); v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = alin as BoxContainer.AlignmentMode
	return v
static func mola() -> Control:
	var c := Control.new(); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; c.size_flags_vertical = Control.SIZE_EXPAND_FILL; c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c
static func esp(h: float) -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(0, h); c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c
static func expande(c: Control) -> Control:
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c

const TIPOS := { # cor, lábio, texto
	"lima": ["c8ff2e", "7fb800", "1a0f2e"], "ouro": ["ffc21a", "d18400", "1a0f2e"], "azul": ["2f7bff", "1b4ec4", "ffffff"],
	"escuro": ["fff6e6", "d9c5a5", "1a0f2e"], "tinta": ["3a2760", "1f1238", "fff6e6"], "coral": ["ff4b4b", "c01f3a", "ffffff"],
	"verde": ["2ecf6b", "168a45", "0a2414"], "roxo": ["6b3bff", "4319c4", "ffffff"], "ciano": ["17d4c2", "0a9488", "0a2424"], "rosa": ["ff4b8b", "c0205c", "ffffff"],
}

## Placa de título: a cor diz a raridade. O lendário tem estrelas e brilha.
static func placa(t: String, nivel: int, tam := 26) -> PanelContainer:
	var p := selo(t, Dados.TITULO_COR[nivel], tam, TXT if nivel == 2 else TINTA, F_GRA if nivel > 1 else F_FOR)
	if nivel == 3:
		var l := p.get_child(0); p.remove_child(l); var h := hb(7, 1); p.add_child(h)
		h.add_child(icone("estrela", tam * .8, TINTA)); h.add_child(l); h.add_child(icone("estrela", tam * .8, TINTA))
		p.ready.connect(func(): var tw := p.create_tween().set_loops(); tw.tween_property(p, "self_modulate", Color(1.0, 1.0, .62), .7); tw.tween_property(p, "self_modulate", Color.WHITE, .7))
	return p
static func botao(txt: String, tipo := "escuro", acao := Callable(), icon := "", tam := 30, alt := 84.0) -> Button:
	var b := Button.new()
	var c: Array = TIPOS[tipo]
	for k in ["normal", "hover", "pressed", "disabled", "focus"]:
		var e: StyleBox
		if k == "focus": e = StyleBoxEmpty.new()
		else:
			var f := est(Color(c[0]), Color(c[1]), 18.0 if alt > 70 else 14.0, TINTA, 5.0 if alt > 70 else 4.0)
			f.labio = clampf(alt * .10, 5.0, 12.0); f.topo = .45
			if k == "pressed": f.a = f.a.darkened(.10); f.topo = 0.0
			if k == "disabled": f.a = Color("cdbfd6"); f.b = Color("a596b3"); f.topo = 0.0
			f.margens(18, 6)
			e = f
		b.add_theme_stylebox_override(k, e)
	b.custom_minimum_size = Vector2(0, alt)
	var h := hb(10, 1)
	h.name = "H"
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 14; h.offset_right = -14; h.offset_bottom = -clampf(alt * .10, 5.0, 12.0)
	b.add_child(h)
	var ct := Color(c[2])
	if icon != "": h.add_child(icone(icon, tam * 1.25, Color.WHITE if icon in ["moeda", "gema"] or icon.begins_with("c_") else ct))
	if txt != "":
		var l := rot(txt, tam, ct, F_GRA if tam >= 34 else F_FOR, 1)
		l.name = "L"
		h.add_child(l)
	_largura(b, h)
	b.pressed.connect(func():
		Som.toca("clique", -6.0)
		_aperta(b)
		if acao.is_valid(): acao.call())
	return b

## Bolinha vermelha com a quantidade de coisas esperando ("!" quando não há número).
static func conta(b: Control, n := 0, dy := -10.0) -> void:
	var p := PanelContainer.new(); var e := est(CORAL, CORAL, 17, PAPEL, 4); e.margens(9, 0); p.add_theme_stylebox_override("panel", e); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.custom_minimum_size = Vector2(34, 34)
	p.add_child(rot(str(mini(n, 99)) if n > 0 else "!", 21, TXT, F_NUM, 1)); p.set_anchors_preset(Control.PRESET_TOP_RIGHT); p.grow_horizontal = Control.GROW_DIRECTION_BEGIN; p.offset_right = 7; p.offset_top = dy; b.add_child(p)

static func _largura(b: Button, h: HBoxContainer) -> void:
	h.minimum_size_changed.connect(func(): b.custom_minimum_size.x = maxf(b.custom_minimum_size.x, h.get_combined_minimum_size().x + 34))

static func custo(b: Button, icon: String, val: String, cor := Color.WHITE, tam := 30) -> Button:
	var h: HBoxContainer = b.get_node("H")
	h.add_child(icone(icon, tam * 1.2))
	var l := rot(val, tam, cor, F_FOR); l.name = "V"
	h.add_child(l)
	return b

static func texto(b: Button, t: String) -> void:
	b.get_node("H/L").text = t

static func _aperta(b: Control) -> void:
	b.pivot_offset = b.size * 0.5
	var t := b.create_tween()
	t.tween_property(b, "scale", Vector2(0.94, 0.94), 0.05)
	t.tween_property(b, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

static func pop(c: Control, atraso := 0.0, de := 0.7) -> void:
	c.pivot_offset = c.size * 0.5
	c.scale = Vector2(de, de); c.modulate.a = 0.0
	var t := c.create_tween().set_parallel()
	t.tween_callback(func(): c.pivot_offset = c.size * 0.5).set_delay(atraso)
	t.tween_property(c, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(atraso)
	t.tween_property(c, "modulate:a", 1.0, 0.14).set_delay(atraso)

static func pulsa(c: Control, f := 1.04, d := 0.55) -> void:
	c.ready.connect(func(): _pulsa(c, f, d)) if not c.is_inside_tree() else _pulsa(c, f, d)
static func _pulsa(c: Control, f: float, d: float) -> void:
	c.resized.connect(func(): c.pivot_offset = c.size * 0.5)
	c.pivot_offset = c.size * 0.5
	var t := c.create_tween().set_loops()
	t.tween_property(c, "scale", Vector2(f, f), d).set_trans(Tween.TRANS_SINE)
	t.tween_property(c, "scale", Vector2.ONE, d).set_trans(Tween.TRANS_SINE)

static func num(n: int) -> String:
	if n >= 1000000: return ("%.1fM" % (n / 1000000.0)).replace(".", ",")
	var s := str(absi(n)); var o := ""
	while s.length() > 3: o = "." + s.right(3) + o; s = s.left(-3)
	return ("-" if n < 0 else "") + s + o

static func tempo(t: float) -> String:
	return "%d:%05.2f" % [int(t) / 60, fmod(t, 60.0)]

static func dec(v: float, casas := 1) -> String:
	return (("%." + str(casas) + "f") % v).replace(".", ",")
