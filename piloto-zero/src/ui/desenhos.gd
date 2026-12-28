class_name Desenhos
## Controles desenhados por código: barra, mapa, emblema da liga, miniatura de pista.

## Preenche o controle com a imagem, cortando as sobras.
static var _fotos := {}   # guarda as texturas: soltas, o desenho sairia em branco
static func cobre(c: Control, arq: String) -> void:
	if not _fotos.has(arq): _fotos[arq] = load(arq)
	var t: Texture2D = _fotos[arq]
	var q := t.get_size(); var k := maxf(c.size.x / q.x, c.size.y / q.y); var r := c.size / k
	c.draw_texture_rect_region(t, Rect2(Vector2.ZERO, c.size), Rect2((q - r) * .5, r))

## Capa ilustrada da Copa, com nome e regra.
class Capa extends Control:
	var inf: Dictionary
	func _init(c: Dictionary, alt := 250.0) -> void:
		inf = c; custom_minimum_size = Vector2(0, alt); mouse_filter = MOUSE_FILTER_IGNORE; clip_contents = true
		var v := UI.vb(-4); v.set_anchors_preset(PRESET_FULL_RECT); v.offset_left = 22; v.offset_top = 16; v.offset_right = -20; v.offset_bottom = -14; v.alignment = BoxContainer.ALIGNMENT_END; add_child(v)
		var p: PackedStringArray = c.nome.to_upper().split(" "); var u := p[-1]; p.remove_at(p.size() - 1)
		v.add_child(UI.sombra(UI.rot(" ".join(p), 30, c.cor.lightened(.35), UI.F_GRA), 10)); v.add_child(UI.sombra(UI.rot(u, 52, UI.TXT, UI.F_GRA), 14)); v.add_child(UI.sombra(UI.rot(c.desc, 23, UI.TXT, UI.F_FOR), 8))
	func _draw() -> void:
		Desenhos.cobre(self, "res://assets/capas/copa_%s.webp" % inf.id); draw_rect(Rect2(Vector2(3, 3), size - Vector2(6, 6)), UI.TINTA, false, 7.0)

class Barra extends Control:
	var v := 0.5: 
		set(x):
			if x == v: return
			v = x; var q := roundi(x * gomos) if gomos > 0 else roundi(x * size.x * .5)   # só redesenha quando muda na tela
			if q != _q: _q = q; queue_redraw()
	var _q := -1
	var cor := UI.LIMA:
		set(x): 
			if cor != x: cor = x; queue_redraw()
	var gomos := 0
	var fundo := Color("d9c5a5")
	func _init(alt := 14.0) -> void:
		custom_minimum_size.y = alt; mouse_filter = MOUSE_FILTER_IGNORE; size_flags_horizontal = SIZE_EXPAND_FILL; size_flags_vertical = SIZE_SHRINK_CENTER
	func _draw() -> void:
		var h := size.y; var k := h * 0.5
		if gomos > 0:
			var w := (size.x - k) / gomos
			for i in gomos:
				var x := i * w; var on := (i + 0.5) / gomos < v
				draw_colored_polygon(PackedVector2Array([Vector2(x + k, 0), Vector2(x + k + w - 4, 0), Vector2(x + w - 4, h), Vector2(x, h)]), cor if on else fundo)
			return
		# barra de quadrinho: contorno de tinta quando há altura para isso
		var o := 3.5 if h >= 14.0 else 0.0
		if o > 0: _pil(Rect2(0, 0, size.x, h), UI.TINTA)
		_pil(Rect2(o, o, size.x - o * 2, h - o * 2), fundo)
		var x := (size.x - o * 2) * clampf(v, 0, 1)
		if x > h * .6: _pil(Rect2(o, o, x, h - o * 2), cor); if h >= 20: draw_line(Vector2(o + 9, o + 4.5), Vector2(maxf(o + 9, o + x - 9), o + 4.5), Color(1, 1, 1, .6), 3.0, true)
	func _pil(r: Rect2, c: Color) -> void:
		r.size.x = maxf(r.size.x, r.size.y + 1.0)   # mais estreita que isso a pílula se cruza
		var k := r.size.y * .5; var p := PackedVector2Array()
		for i in 9: p.append(Vector2(r.end.x - k, r.position.y + k) + Vector2.from_angle(-PI / 2 + PI * i / 8) * k)
		for i in 9: p.append(Vector2(r.position.x + k, r.position.y + k) + Vector2.from_angle(PI / 2 + PI * i / 8) * k)
		draw_colored_polygon(p, c); p.append(p[0]); draw_polyline(p, c, 1.0, true)

## Controle deslizante de volume, de 0 a 150%; a marca do meio é o nível original.
## Cinco pinos do reforço da peça, em pé ou deitados.
class Pinos extends Control:
	var n := 0; var deitado := false; var t := 9.0
	func _init(q: int, tam := 9.0, deit := false) -> void:
		n = q; t = tam; deitado = deit; mouse_filter = MOUSE_FILTER_IGNORE
		var c := tam * 5 + 4 * 3.0; custom_minimum_size = Vector2(c + 6, tam + 6) if deit else Vector2(tam + 6, c + 6); size = custom_minimum_size
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, custom_minimum_size), UI.TINTA)
		for i in 5:
			var o := 3.0 + i * (t + 3.0); var on := i < n
			draw_rect(Rect2(Vector2(o, 3) if deitado else Vector2(3, custom_minimum_size.y - o - t), Vector2(t, t)), (UI.OURO if n >= 5 else UI.LIMA) if on else Color("5b4a78"))

class Nivel extends Control:
	signal mudou(v: float)
	signal soltou
	var v := 1.0
	func _init(x := 1.0) -> void: v = x; custom_minimum_size = Vector2(150, 56); size_flags_horizontal = SIZE_EXPAND_FILL
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == 1:
			if e.pressed: _vai(e.position.x)
			else: soltou.emit()
		elif e is InputEventMouseMotion and e.button_mask & 1: _vai(e.position.x)
	func _vai(x: float) -> void:
		var n := clampf((x - 20.0) / (size.x - 40.0), 0.0, 1.0) * 1.5; n = snappedf(n, .05); if absf(n - 1.0) < .06: n = 1.0
		if n != v: v = n; mudou.emit(v); queue_redraw()
	func _draw() -> void:
		var y := size.y * .5; var a := 20.0; var w := size.x - 40.0; var x := a + w * v / 1.5
		draw_line(Vector2(a, y), Vector2(a + w, y), UI.TINTA, 20, true); draw_circle(Vector2(a, y), 10, UI.TINTA, true, -1, true); draw_circle(Vector2(a + w, y), 10, UI.TINTA, true, -1, true)
		draw_line(Vector2(a, y), Vector2(a + w, y), Color("d9c5a5"), 11, true); if x > a: draw_line(Vector2(a, y), Vector2(x, y), UI.CIANO, 11, true)
		draw_line(Vector2(a + w / 1.5, y - 16), Vector2(a + w / 1.5, y + 16), UI.TINTA, 4); draw_circle(Vector2(x, y), 20, UI.TINTA, true, -1, true); draw_circle(Vector2(x, y), 15, UI.LIMA, true, -1, true)

class Mapa extends Control:
	var vazados := []        # [ponto, cor, raio]: só o contorno (fantasma)
	var pts := PackedVector2Array()
	var portoes := PackedVector2Array()
	var larg := 7.0
	var carros := []         # [ponto normalizado, cor, raio]
	var p: Pista
	var _min := Vector2.ZERO
	var _esc := 1.0
	func _init(pista: Pista = null, l := 7.0) -> void:
		larg = l; mouse_filter = MOUSE_FILTER_IGNORE
		_pontos = Control.new(); _pontos.set_anchors_preset(PRESET_FULL_RECT); _pontos.mouse_filter = MOUSE_FILTER_IGNORE; add_child(_pontos); _pontos.draw.connect(_carros)
		if pista: usar(pista)
	func usar(pista: Pista) -> void:
		p = pista; queue_redraw()
	func pt(q: Vector3) -> Vector2:
		return (Vector2(q.x, q.z) - _min) * _esc + _off
	var _off := Vector2.ZERO; var _pontos: Control
	## O traçado é desenhado uma vez; só os carros se movem.
	func mover() -> void: _pontos.queue_redraw()
	func _calc() -> void:
		var a := Vector2(1e9, 1e9); var b := -a
		for q in p.pos: a = a.min(Vector2(q.x, q.z)); b = b.max(Vector2(q.x, q.z))
		_min = a; _esc = minf((size.x - larg * 3) / (b.x - a.x), (size.y - larg * 3) / (b.y - a.y))
		_off = (size - (b - a) * _esc) * 0.5
	func _draw() -> void:
		if p == null or size.x < 5: return
		_calc()
		var o := PackedVector2Array()
		for i in range(0, p.n, 3): o.append(pt(p.pos[i]))
		o.append(o[0]); 
		draw_polyline(o, UI.TINTA, larg * 2.2, true)
		draw_polyline(o, Color.WHITE, larg, true)
		for s in p.portoes:
			var q := pt(p.ponto(s)); var d := p.direita(s); var n := Vector2(d.x, d.z) * larg * 1.3
			draw_line(q - n, q + n, UI.LIMA, larg * 0.8, true)
		var q0 := pt(p.pos[0]); var d0 := p.dir[0]; var n0 := Vector2(d0.x, d0.z)
		draw_line(q0 - n0 * larg * 1.4, q0 + n0 * larg * 1.4, UI.CORAL, larg * 0.8, true)
	func _carros() -> void:
		if p == null or size.x < 5: return
		for c in carros:
			var q := pt(c[0])
			_pontos.draw_circle(q, c[2] + 2.5, UI.TINTA, true, -1, true)
			_pontos.draw_circle(q, c[2], c[1], true, -1, true)
		for c in vazados: _pontos.draw_arc(pt(c[0]), c[2], 0, TAU, 20, UI.TINTA, 6.0, true); _pontos.draw_arc(pt(c[0]), c[2], 0, TAU, 20, c[1], 3.0, true)

## Miniatura da pista: céu, montanhas e traçado.
class Cartao extends Control:
	var def := {}
	var mapa: Mapa
	func _init(d: Dictionary, l := 6.0) -> void:
		def = d; mouse_filter = MOUSE_FILTER_IGNORE; clip_contents = true
		mapa = Mapa.new(Cartao.pista(d), l)
		mapa.set_anchors_preset(PRESET_FULL_RECT)
		add_child(mapa)
	static var _c := {}
	static func pista(d: Dictionary) -> Pista:
		if not _c.has(d.id): _c[d.id] = Pista.new(d)
		return _c[d.id]
	func _draw() -> void:
		var arq := "res://assets/capas/p_%s.webp" % def.id
		if ResourceLoader.exists(arq): # foto da própria pista; o traçado vai por cima
			Desenhos.cobre(self, arq); draw_rect(Rect2(Vector2.ZERO, size), Color(UI.TINTA, .22)); draw_rect(Rect2(Vector2(2, 2), size - Vector2(4, 4)), UI.TINTA, false, 5.0); return
		var t := Tema.de(def.tema); var w := size.x; var h := size.y
		var hor := h * 0.62
		draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(w, 0), Vector2(w, hor), Vector2(0, hor)]), PackedColorArray([Color(t.topo), Color(t.topo), Color(t.hor), Color(t.hor)]))
		var r := RandomNumberGenerator.new(); r.seed = int(def.seed)
		draw_circle(Vector2(w * 0.76, h * 0.2), h * 0.05, Color(t.sol_cor), true, -1, true)
		for cam in 2:
			var pl := PackedVector2Array([Vector2(0, hor + 2)])
			var n := 9 + cam * 6
			for k in n + 1:
				var alt := r.randf_range(0.04, 0.2) if t.serra > 100 else r.randf_range(0.02, 0.08)
				if t.estilo in ["cidade", "costa"]:
					alt = r.randf_range(0.05, 0.24 if t.estilo == "cidade" else 0.15) * (1.0 - cam * 0.35)
					pl.append(Vector2(w * k / n, hor - h * alt)); pl.append(Vector2(w * (k + 0.8) / n, hor - h * alt)); pl.append(Vector2(w * (k + 0.8) / n, hor - h * 0.02)); pl.append(Vector2(w * (k + 1.0) / n, hor - h * 0.02))
				else: pl.append(Vector2(w * k / n, hor - h * alt * (1.0 - cam * 0.4)))
			pl.append(Vector2(w * 1.2, hor + 2))
			draw_colored_polygon(pl, Color(t.monte).darkened(0.12 + cam * 0.28))
		draw_polygon(PackedVector2Array([Vector2(0, hor), Vector2(w, hor), Vector2(w, h), Vector2(0, h)]), PackedColorArray([Color(t.gb), Color(t.gb), Color(t.ga).darkened(0.55), Color(t.ga).darkened(0.55)]))
		draw_polygon(PackedVector2Array([Vector2(w * 0.46, hor), Vector2(w * 0.54, hor), Vector2(w * 0.95, h), Vector2(w * 0.05, h)]), PackedColorArray([Color(t.asf), Color(t.asf), Color(t.asf).darkened(0.5), Color(t.asf).darkened(0.5)]))
		draw_rect(Rect2(Vector2(2, 2), size - Vector2(4, 4)), UI.TINTA, false, 5.0)
