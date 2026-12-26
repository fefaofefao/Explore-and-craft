class_name Estilo
extends StyleBox
## Caixa com degradê, cantos redondos ou chanfrados, inclinação, borda e brilho.
@export var a := Color("1c2540")
@export var b := Color("111830")
@export var borda := Color(1, 1, 1, 0.14)
@export var larg := 2.0
@export var raio := 18.0
@export var chanfro := 0.0      # corta o canto superior direito e o inferior esquerdo
@export var incl := 0.0         # inclinação lateral em px
@export var brilho := Color(0, 0, 0, 0)
@export var brilho_t := 12.0
@export var topo := 0.0         # luz na metade de cima

func margens(h: float, v := -1.0) -> Estilo:
	if v < 0: v = h
	content_margin_left = h; content_margin_right = h; content_margin_top = v; content_margin_bottom = v
	return self

func _forma(r: Rect2, e := 0.0) -> PackedVector2Array:
	var q := r.grow(e)
	var o := PackedVector2Array()
	var rr := minf(raio + e, minf(q.size.x, q.size.y) * 0.5)
	var cs := [q.position, Vector2(q.end.x, q.position.y), q.end, Vector2(q.position.x, q.end.y)]
	for i in 4:
		var c: Vector2 = cs[i]
		var sx := 1.0 if i == 0 or i == 3 else -1.0
		var sy := 1.0 if i < 2 else -1.0
		if chanfro > 0.0 and (i == 1 or i == 3):
			var k := minf(chanfro + e * 0.6, minf(q.size.x, q.size.y) * 0.5)
			if i == 1: o.append(c + Vector2(-k, 0)); o.append(c + Vector2(0, k))
			else: o.append(c + Vector2(k, 0)); o.append(c + Vector2(0, -k))
			continue
		var ce := c + Vector2(sx, sy) * rr
		var a0 := PI + i * PI * 0.5
		var n := 7 if rr > 5.0 else 2
		for k in n: o.append(ce + Vector2.from_angle(a0 + PI * 0.5 * k / (n - 1)) * rr)
	if incl != 0.0:
		for i in o.size():
			o[i].x += incl * (0.5 - (o[i].y - r.position.y) / maxf(r.size.y, 1.0))
	return o

func _draw(ci: RID, r: Rect2) -> void:
	if r.size.x < 2 or r.size.y < 2: return
	if brilho.a > 0.0:
		for k in 6:
			var f := _forma(r, brilho_t * (k + 1) / 6.0)
			f.append(f[0])
			RenderingServer.canvas_item_add_polyline(ci, f, PackedColorArray([Color(brilho, brilho.a * pow(1.0 - k / 6.0, 2.0) * 0.5)]), brilho_t / 6.0 + 1.0, true)
	var p := _forma(r)
	if a.a > 0.0 or b.a > 0.0:
		var cs := PackedColorArray()
		for q in p: cs.append(a.lerp(b, clampf((q.y - r.position.y) / r.size.y, 0.0, 1.0)))
		RenderingServer.canvas_item_add_polygon(ci, p, cs)
	if topo > 0.0:
		var t := _forma(Rect2(r.position + Vector2(3, 3), Vector2(r.size.x - 6, r.size.y * 0.46)), 0.0)
		RenderingServer.canvas_item_add_polygon(ci, t, PackedColorArray([Color(1, 1, 1, topo)]))
	p.append(p[0])
	if larg > 0.0:
		var cb := PackedColorArray()
		for q in p: cb.append(Color(borda, borda.a * lerpf(1.0, 0.55, clampf((q.y - r.position.y) / r.size.y, 0.0, 1.0))))
		RenderingServer.canvas_item_add_polyline(ci, p, cb, larg, true)
