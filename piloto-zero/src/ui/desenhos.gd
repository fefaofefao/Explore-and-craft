class_name Desenhos
## Controles desenhados por código: barra, mapa, emblema da liga, miniatura de pista.

class Barra extends Control:
	var v := 0.5: 
		set(x): v = x; queue_redraw()
	var cor := UI.LIMA:
		set(x): 
			if cor != x: cor = x; queue_redraw()
	var gomos := 0
	var fundo := Color(1, 1, 1, 0.13)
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
		draw_colored_polygon(PackedVector2Array([Vector2(k, 0), Vector2(size.x, 0), Vector2(size.x - k, h), Vector2(0, h)]), fundo)
		var x := (size.x - k) * clampf(v, 0, 1)
		if x > 1: draw_colored_polygon(PackedVector2Array([Vector2(k, 0), Vector2(x + k, 0), Vector2(x, h), Vector2(0, h)]), cor)

class Mapa extends Control:
	var pts := PackedVector2Array()
	var portoes := PackedVector2Array()
	var larg := 7.0
	var carros := []         # [ponto normalizado, cor, raio]
	var p: Pista
	var _min := Vector2.ZERO
	var _esc := 1.0
	func _init(pista: Pista = null, l := 7.0) -> void:
		larg = l; mouse_filter = MOUSE_FILTER_IGNORE
		if pista: usar(pista)
	func usar(pista: Pista) -> void:
		p = pista; queue_redraw()
	func pt(q: Vector3) -> Vector2:
		return (Vector2(q.x, q.z) - _min) * _esc + _off
	var _off := Vector2.ZERO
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
		draw_polyline(o, Color(0.03, 0.05, 0.12, 0.75), larg * 2.0, true)
		draw_polyline(o, Color.WHITE, larg, true)
		for s in p.portoes:
			var q := pt(p.ponto(s)); var d := p.direita(s); var n := Vector2(d.x, d.z) * larg * 1.3
			draw_line(q - n, q + n, UI.LIMA, larg * 0.8, true)
		var q0 := pt(p.pos[0]); var d0 := p.dir[0]; var n0 := Vector2(d0.x, d0.z)
		draw_line(q0 - n0 * larg * 1.4, q0 + n0 * larg * 1.4, UI.CORAL, larg * 0.8, true)
		for c in carros:
			var q := pt(c[0])
			draw_circle(q, c[2] + 2.5, Color(0.03, 0.05, 0.12), true, -1, true)
			draw_circle(q, c[2], c[1], true, -1, true)

class Emblema extends Control:
	var n := 0
	func _init(liga := 0, tam := 120.0) -> void:
		n = liga; custom_minimum_size = Vector2(tam, tam); mouse_filter = MOUSE_FILTER_IGNORE
	func _hex(r: float) -> PackedVector2Array:
		var o := PackedVector2Array()
		for k in 6: o.append(size * 0.5 + Vector2.from_angle(-PI / 2 + k * PI / 3) * r)
		return o
	func _grad(p: PackedVector2Array, a: Color, b: Color) -> void:
		var c := PackedColorArray()
		for q in p: c.append(a.lerp(b, q.y / size.y))
		draw_polygon(p, c)
	func _draw() -> void:
		var c: Color = Dados.LIGA_COR[Dados.liga_idx(n)]
		var r := size.y * 0.5
		_grad(_hex(r), c.lightened(0.45), c.darkened(0.45))
		_grad(_hex(r * 0.86), c.darkened(0.15), c.darkened(0.62))
		_grad(_hex(r * 0.74), c.darkened(0.55), c.darkened(0.25))
		var q := 5 if n >= 25 else n % 5 + 1
		var ce := size * 0.5
		var passo := r * 0.21
		for k in q:
			var y := ce.y + (q - 1) * passo * 0.5 - k * passo - r * 0.03
			var w := r * 0.36; var e := r * 0.085
			var pl := PackedVector2Array([Vector2(ce.x - w, y + w * 0.38), Vector2(ce.x, y - w * 0.12), Vector2(ce.x + w, y + w * 0.38), Vector2(ce.x + w, y + w * 0.38 + e * 1.5), Vector2(ce.x, y - w * 0.12 + e * 1.5), Vector2(ce.x - w, y + w * 0.38 + e * 1.5)])
			draw_colored_polygon(PackedVector2Array([pl[0], pl[1], pl[4], pl[5]]), c.lightened(0.55))
			draw_colored_polygon(PackedVector2Array([pl[1], pl[2], pl[3], pl[4]]), c.lightened(0.25))
		var h := _hex(r - 1); h.append(h[0]); draw_polyline(h, Color(1, 1, 1, 0.35), 2.0, true)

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
