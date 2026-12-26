class_name UI
## Peças de interface: cores, fontes, rótulos, botões, painéis.
const LIMA := Color("d8ff3e")
const OURO := Color("ffc93c")
const CIANO := Color("45d9ff")
const CORAL := Color("ff4f5e")
const VERDE := Color("35e08a")
const TXT := Color("f4f6ff")
const TXT2 := Color("a5afd0")
const TINTA := Color("0b1020")
const F_TIT := preload("res://assets/fonts/titulo.woff2")
const F_NUM := preload("res://assets/fonts/num.woff2")
const F_TXT := preload("res://assets/fonts/texto.woff2")
const F_FOR := preload("res://assets/fonts/forte.woff2")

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

static func sombra(l: Label, t := 5, c := Color(0, 0, 0, 0.55)) -> Label:
	l.add_theme_constant_override("outline_size", t)
	l.add_theme_color_override("font_outline_color", c)
	return l

static func icone(n: String, tam := 40.0, cor := Color.WHITE) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://assets/icons/%s.svg" % n)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(tam, tam)
	t.modulate = cor
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return t

static func est(a: Color, b: Color, raio := 18.0, borda := Color(1, 1, 1, 0.14), larg := 2.0) -> Estilo:
	var e := Estilo.new()
	e.a = a; e.b = b; e.raio = raio; e.borda = borda; e.larg = larg
	return e

static func painel(e: StyleBox = null, mh := 24.0, mv := 20.0) -> PanelContainer:
	var p := PanelContainer.new()
	if e == null:
		e = est(Color("1b2442f2"), Color("0d1326f5"), 22.0)
		e.chanfro = 30.0
	if e is Estilo: e.margens(mh, mv)
	p.add_theme_stylebox_override("panel", e)
	return p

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

const TIPOS := {
	"lima": ["e9ff7a", "b4e01c", "f6ffc4", "10160a"], "ouro": ["ffe27a", "f0a51c", "fff2c0", "231500"],
	"azul": ["2f4a86", "1b2b55", "6f97ea", "f4f6ff"], "escuro": ["202a49", "141b33", "52608f", "f4f6ff"],
	"coral": ["ff7a78", "e02f48", "ffc0b8", "ffffff"], "verde": ["5af0a4", "18b06a", "c6ffe0", "04200f"], "roxo": ["a06bff", "6a33e0", "d9c4ff", "ffffff"],
}

## Botão completo: texto, ícone opcional, valor opcional (moeda/gema).
static func botao(txt: String, tipo := "escuro", acao := Callable(), icon := "", tam := 30, alt := 84.0) -> Button:
	var b := Button.new()
	var c: Array = TIPOS[tipo]
	var claro := tipo in ["lima", "ouro", "verde", "coral"]
	for k in ["normal", "hover", "pressed", "disabled", "focus"]:
		var e: StyleBox
		if k == "focus": e = StyleBoxEmpty.new()
		else:
			var f := est(Color(c[0]), Color(c[1]), 14.0, Color(c[2]), 2.0)
			f.chanfro = 18.0 if alt > 60 else 12.0
			f.topo = 0.10 if claro else 0.04
			if k == "pressed": f.a = f.b; f.topo = 0.0
			if k == "disabled": f.a = Color("262d42"); f.b = Color("1b2133"); f.borda = Color("39425c"); f.topo = 0.0
			f.margens(18, 6)
			e = f
		b.add_theme_stylebox_override(k, e)
	b.custom_minimum_size = Vector2(0, alt)
	var h := hb(10, 1)
	h.name = "H"
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 14; h.offset_right = -14
	b.add_child(h)
	var ct := Color(c[3])
	if icon != "": h.add_child(icone(icon, tam * 1.25, Color.WHITE if icon in ["moeda", "gema"] or icon.begins_with("c_") else ct))
	if txt != "":
		var l := rot(txt, tam, ct, F_TIT if tam >= 34 else F_FOR, 1)
		l.name = "L"
		h.add_child(l)
	_largura(b, h)
	b.pressed.connect(func():
		Som.toca("clique", -6.0)
		_aperta(b)
		if acao.is_valid(): acao.call())
	return b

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
