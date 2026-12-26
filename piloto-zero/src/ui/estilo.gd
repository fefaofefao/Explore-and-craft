class_name Estilo
extends StyleBox
## Caixa de quadrinho: cor chapada, contorno de tinta, sombra dura, lábio de botão e retícula.
@export var a := Color("fff6e6")
@export var b := Color("fff6e6")          # cor de baixo (ou do lábio)
@export var borda := Color("1a0f2e")
@export var larg := 4.0
@export var raio := 18.0
@export var incl := 0.0                   # inclinação lateral em px
@export var labio := 0.0                  # altura do degrau de baixo, como tecla
@export var sombra := Vector2.ZERO        # deslocamento da sombra dura
@export var brilho := Color(0, 0, 0, 0)   # anel de destaque por fora do contorno
@export var brilho_t := 12.0
@export var reticula := Color(0, 0, 0, 0) # pontos no canto de baixo
@export var topo := 0.0                   # luz na parte de cima
var chanfro := 0.0                        # sem uso: a identidade nova não corta cantos

func margens(h: float, v := -1.0) -> Estilo:
	if v < 0: v = h
	content_margin_left = h; content_margin_right = h; content_margin_top = v; content_margin_bottom = v
	return self

func _forma(r: Rect2, rr: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	rr = clampf(rr, 0.0, minf(r.size.x, r.size.y) * 0.5)
	var cs := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		var sx := 1.0 if i == 0 or i == 3 else -1.0
		var sy := 1.0 if i < 2 else -1.0
		var ce: Vector2 = cs[i] + Vector2(sx, sy) * rr
		var a0 := PI + i * PI * 0.5
		var n := 8 if rr > 5.0 else 2
		for k in n: o.append(ce + Vector2.from_angle(a0 + PI * 0.5 * k / (n - 1)) * rr)
	if incl != 0.0:
		for i in o.size(): o[i].x += incl * (0.5 - (o[i].y - r.position.y) / maxf(r.size.y, 1.0))
	return o

func _enche(ci: RID, p: PackedVector2Array, c: Color) -> void:
	RenderingServer.canvas_item_add_polygon(ci, p, PackedColorArray([c]))
	var q := p.duplicate(); q.append(p[0])
	RenderingServer.canvas_item_add_polyline(ci, q, PackedColorArray([c]), 1.2, true)   # borda lisa

func _draw(ci: RID, r: Rect2) -> void:
	if r.size.x < 3 or r.size.y < 3: return
	if sombra != Vector2.ZERO: _enche(ci, _forma(Rect2(r.position + sombra, r.size), raio), Color(UI.TINTA, borda.a if larg > 0 else 1.0))
	if brilho.a > 0.0: _enche(ci, _forma(r.grow(brilho_t * 0.5), raio + brilho_t * 0.5), Color(brilho, 1.0))
	var q := r
	if larg > 0.0 and borda.a > 0.0:
		if a.a > 0.0: _enche(ci, _forma(r, raio), borda)
		else:
			var l := _forma(r.grow(-larg * 0.5), raio); l.append(l[0]); RenderingServer.canvas_item_add_polyline(ci, l, PackedColorArray([borda]), larg, true)
		q = r.grow(-larg)
	if a.a <= 0.0 and b.a <= 0.0: return
	var ri := maxf(0.0, raio - larg)
	if labio > 0.0:
		_enche(ci, _forma(q, ri), b)
		q = Rect2(q.position, q.size - Vector2(0, labio)); _enche(ci, _forma(q, ri), a)
	elif a == b: _enche(ci, _forma(q, ri), a)
	else:
		var p := _forma(q, ri); var cs := PackedColorArray()
		for x in p: cs.append(a.lerp(b, clampf((x.y - q.position.y) / q.size.y, 0.0, 1.0)))
		RenderingServer.canvas_item_add_polygon(ci, p, cs)
	if topo > 0.0 and q.size.y > 24:
		_enche(ci, _forma(Rect2(q.position + Vector2(ri * .6, 5), Vector2(q.size.x - ri * 1.2, 5)), 2.5), Color(1, 1, 1, topo))
	if reticula.a > 0.0:
		var alc := minf(230.0, minf(q.size.x * .8, q.size.y * 1.3)); var ps := 13.0
		for i in range(1, int(alc / ps)):
			for j in range(1, int(alc / ps) - i + 1):
				var c := q.end - Vector2(i * ps - (ps * .5 if j % 2 else 0.0), j * ps * .8)
				var rd := 5.0 * (1.0 - (i + j) * ps / alc)
				if rd > .5 and (i > 1 or j > 2) and c.y > q.position.y + 6: RenderingServer.canvas_item_add_circle(ci, c, rd, reticula, true)
