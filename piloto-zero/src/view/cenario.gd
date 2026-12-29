class_name Cenario
## Vegetação, construções e marcos das pistas abertas do Bronze I em diante. Mundo chama; aqui só se desenha.

static func arvore(m: Mundo, g: Malha, tipo: String) -> void:
	match tipo:
		"girassol": # pé de girassol, plantado em massa
			for k in 3:
				var o := Vector3(cos(k * 2.1), 0, sin(k * 2.1)) * .42; var h := Vector3.UP * (1.25 + .2 * k)
				g.pinta(m._k(Color("4f8f35"), .3)); g.quad(o - Vector3(.05, 0, 0), o + h - Vector3(.04, 0, 0), o + h + Vector3(.04, 0, 0), o + Vector3(.05, 0, 0), true); g.quad(o + h * .5, o + h * .7 + Vector3(.45, 0, .1), o + h * .62 + Vector3(.45, 0, -.1), o + h * .45, true)
				g.pinta(m._k(Color("ffc81e"), .8)); g.cone(o + h, o + h + Vector3(0, .10, .10), .42, .34, 9, true); g.pinta(m._k(Color("6b3f1e"), .8)); g.cone(o + h + Vector3(0, .06, .08), o + h + Vector3(0, .15, .17), .21, .16, 8, true)
		"fardo":
			g.pinta(m._k(Color("e0b040"), 0)); g.cone(Vector3(-.95, 1.05, 0), Vector3(.95, 1.05, 0), 1.1, 1.1, 14, true)
			for x in [-.98, .98]: g.pinta(m._k(Color("c08f2c"), 0)); g.cone(Vector3(x, 1.05, 0), Vector3(x * 1.02, 1.05, 0), .62, .60, 12, true)
		"cerejeira":
			g.pinta(m._k(Color("5a3a3a"), 0)); g.cone(Vector3.ZERO, Vector3(.35, 2.2, 0), .42, .28, 7); g.cone(Vector3(.35, 2.1, 0), Vector3(-1.3, 3.9, .4), .22, .12, 6); g.cone(Vector3(.35, 2.1, 0), Vector3(1.7, 3.8, -.4), .22, .12, 6)
			var cs := [Color("ff9ec4"), Color("ffb8d4"), Color("ffd0e2"), Color("ff8ab8")]; var ps := [[-1.4, 4.2, .4, 1.75], [1.7, 4.1, -.4, 1.75], [.2, 5.1, 0, 2.0], [-.4, 4.0, -1.3, 1.35], [.6, 4.0, 1.4, 1.35]]
			for k in 5: g.pinta(m._k(cs[k % 4], .7)); g.esfera(Vector3(ps[k][0], ps[k][1], ps[k][2]), Vector3(ps[k][3], ps[k][3] * .72, ps[k][3]), 9, 6, .06, k + 2)
		"bambu":
			for k in 6:
				var a := k * 2.4; var o := Vector3(cos(a), 0, sin(a)) * (.3 + .14 * k); var h := 5.2 + (k % 3) * 1.1; var tp := o * 1.35 + Vector3.UP * h
				g.pinta(m._k(Color("7fae3e") if k % 2 else Color("9cc552"), .5)); g.cone(o, tp, .10, .06, 5)
				for w in 3: var b := a + w * 2.1; var d := Vector3(cos(b), -.35, sin(b)); g.pinta(m._k(Color("6fb046"), 1)); g.quad(tp - Vector3.UP * w * .8, tp + d * .7 + Vector3(.12, -w * .8, 0), tp + d * 1.4 - Vector3.UP * w * .8, tp + d * .7 - Vector3(.12, w * .8, 0), true)
		"lanterna":
			g.pinta(m._k(Color("9a94a4"), 0)); g.caixa(Vector3(0, .2, 0), Vector3(1, .4, 1)); g.cone(Vector3(0, .4, 0), Vector3(0, 1.5, 0), .22, .18, 6); g.caixa(Vector3(0, 1.65, 0), Vector3(.95, .25, .95))
			g.pinta(m._k(Color("ffd98a"), 0)); g.caixa(Vector3(0, 2.05, 0), Vector3(.62, .6, .62)); g.pinta(m._k(Color("7d7888"), 0)); g.cone(Vector3(0, 2.35, 0), Vector3(0, 2.95, 0), .95, .08, 4, true)
		"tronco": # árvore queimada
			g.pinta(m._k(Color("241a22"), 0)); g.cone(Vector3.ZERO, Vector3(.3, 3.8, 0), .42, .16, 6); g.cone(Vector3(.12, 1.8, 0), Vector3(1.5, 3.4, .3), .17, .05, 5); g.cone(Vector3(.2, 2.6, 0), Vector3(-1.1, 4.2, -.3), .15, .04, 5); g.cone(Vector3(.3, 3.7, 0), Vector3(.7, 5.2, .5), .13, .03, 5)
		"obsidiana":
			for k in 4: var a := k * 1.9; var o := Vector3(cos(a), 0, sin(a)) * .7; g.pinta(m._k([Color("3a2a4a"), Color("2a1c38"), Color("51386a")][k % 3], 0)); g.cone(o * .6, o * 1.5 + Vector3.UP * (2.2 + k * .75), .62 - k * .06, .02, 5, true)
		"tenda":
			for k in 12:
				var a0 := TAU * k / 12.0; var a1 := TAU * (k + 1) / 12.0; g.pinta(m._k([Color("ff4b6b"), Color("fff6e6")][k % 2], 0))
				var p0 := Vector3(cos(a0), 0, sin(a0)); var p1 := Vector3(cos(a1), 0, sin(a1)); var u := Vector3.UP
				g.quad(p0 * 6, p1 * 6, p1 * 6 + u * 4, p0 * 6 + u * 4, true); g.quad(p0 * 6.7 + u * 3.8, p1 * 6.7 + u * 3.8, u * 9.0, u * 9.0, true)
			g.pinta(m._k(Color("ffc21a"), 0)); g.cone(Vector3(0, 8.8, 0), Vector3(0, 11, 0), .12, .1, 5); g.quad(Vector3(0, 11, 0), Vector3(1.9, 10.5, 0), Vector3(0, 10, 0), Vector3(0, 10, 0), true)
		"cratera":
			var N := 16
			for k in N:
				var a0 := TAU * k / N; var a1 := TAU * (k + 1) / N; var p0 := Vector3(cos(a0), 0, sin(a0)); var p1 := Vector3(cos(a1), 0, sin(a1)); var u := Vector3.UP
				g.pinta(m._k(Color("a9a9bf"), 0)); g.quad(p0 * 6.2 - u * .3, p1 * 6.2 - u * .3, p1 * 4.6 + u * .9, p0 * 4.6 + u * .9, true)
				g.pinta(m._k(Color("6f6f88"), 0)); g.quad(p0 * 4.6 + u * .9, p1 * 4.6 + u * .9, p1 * 3.4 + u * .15, p0 * 3.4 + u * .15, true); g.pinta(m._k(Color("5d5d76"), 0)); g.quad(p0 * 3.4 + u * .15, p1 * 3.4 + u * .15, u * .12, u * .12, true)

## Lugares livres e alinhados com a pista: [ponto no chão, base virada para o asfalto].
static func lugares(m: Mundo, qtd: int, dmin: float, dmax: float, folga: float) -> Array:
	var o := []; var tent := 0
	while o.size() < qtd and tent < qtd * 8:
		tent += 1; var s := m.rng.randf() * m.p.L; var d := (-1.0 if m.rng.randf() < .5 else 1.0) * lerpf(dmin, dmax, m.rng.randf())
		if (s < 150.0 or s > m.p.L - 190.0) and absf(d) < 46.0: continue
		var q := m.p.ponto(s, d); var h := m.altura(q.x, q.z)
		if h.y < dmin - 2.0 or h.x < m._nivel + .6 or o.any(func(x): return Vector2(x[0].x - q.x, x[0].z - q.z).length() < folga): continue
		o.append([Vector3(q.x, h.x, q.z), Basis.looking_at(m.p.direita(s), Vector3.UP)])
	return o

static func natureza(m: Mundo, mv: Material) -> void:
	match String(m.t.estilo):
		"campo":
			m._espalhar(m._arvore("girassol"), mv, 2300, 13.6, 33, Vector2(1.0, 1.5), false, -.03)
			m._espalhar(m._arvore("fardo"), mv, 60, 18, 120, Vector2(.9, 1.4))
			m._espalhar(m._arvore("redonda"), mv, 170, 24, 175, Vector2(.9, 1.6), true, -.1)
			m._espalhar(m._arvore("arbusto"), mv, 90, 14, 60, Vector2(.7, 1.2), false)
			var g := Malha.new()
			for q in lugares(m, 9, 42, 130, 60): # celeiros vermelhos com silo
				var b: Basis = q[1]; var o: Vector3 = q[0]; g.pinta(Color("c8392f")); g.caixa(o + b * Vector3(0, 3, 0), Vector3(10, 8, 14), b); g.pinta(Color("fff6e6")); g.caixa(o + b * Vector3(0, 2.2, -7.05), Vector3(4.4, 5, .15), b); g.pinta(Color("8f241f")); g.caixa(o + b * Vector3(0, 2.2, -7.12), Vector3(3.7, 4.4, .15), b)
				for l in [-1, 1]: g.pinta(Color("5a4660")); g.quad(o + b * Vector3(l * 5.8, 6.4, -7.6), o + b * Vector3(0, 11.2, -7.6), o + b * Vector3(0, 11.2, 7.6), o + b * Vector3(l * 5.8, 6.4, 7.6), true)
				g.pinta(Color("c8392f")); for z in [-6.98, 6.98]: g.quad(o + b * Vector3(-5, 7, z), o + b * Vector3(5, 7, z), o + b * Vector3(0, 11, z), o + b * Vector3(0, 11, z), true)
				g.pinta(Color("d8dde8")); g.cone(o + b * Vector3(9, -1, 3), o + b * Vector3(9, 12, 3), 2.6, 2.6, 12); g.pinta(Color("9aa3b8")); g.esfera(o + b * Vector3(9, 12, 3), Vector3(2.6, 1.8, 2.6), 12, 5)
			m.add_child(g.no(m._vc()))
		"porto":
			m._espalhar(m._arvore("arbusto"), mv, 60, 14, 40, Vector2(.6, 1.0), false)
			var cores := [Color("d8452f"), Color("2a6fd0"), Color("f0a81e"), Color("1c9a86"), Color("e8edf5"), Color("7a4bc8")]; var pil := {}
			for q in lugares(m, 210, 17, 95, 10.5):
				for y in m.rng.randi_range(1, 4):
					for z in 2:
						if y > 1 and m.rng.randf() < .25: continue
						var c: int = m.rng.randi() % 6
						if not pil.has(c): pil[c] = [] as Array[Transform3D]
						pil[c].append(Transform3D(q[1], q[0] + q[1] * Vector3(0, 1.2 + (y - 1) * 2.7, z * 2.8 - 1.4)))
			for c in pil:
				var g := Malha.new(); var k: Color = cores[c]; g.pinta(k); g.caixa(Vector3.ZERO, Vector3(8.6, 2.62, 2.5)); g.pinta(k.darkened(.18))
				for i in 9: for l in [-1, 1]: g.caixa(Vector3(-3.8 + i * .95, 0, l * 1.27), Vector3(.34, 2.3, .06))
				g.pinta(k.darkened(.32)); for x in [-4.32, 4.32]: g.caixa(Vector3(x, 0, 0), Vector3(.06, 2.3, 2.1))
				m._multi(g.mesh(m._vc()), m._vc(), pil[c], true, [], [], 420.0)
			m._predios(16, 60, 170, 9, 16, [Color("8a93a6"), Color("a8705a"), Color("5f7f94")])
		"cereja":
			m._espalhar(m._arvore("cerejeira"), mv, 430, 16, 150, Vector2(.9, 1.7), true, -.18)
			m._espalhar(m._arvore("bambu"), mv, 150, 15, 80, Vector2(.9, 1.5), true, .02)
			m._espalhar(m._arvore("arbusto"), mv, 140, 14, 50, Vector2(.7, 1.3), false)
			m._espalhar(m._arvore("lanterna"), mv, 50, 13.4, 22, Vector2(.9, 1.2))
			var g := Malha.new(); var n := 0; var s := 260.0
			while s < m.p.L - 260.0 and n < 5: # portais vermelhos por cima da pista
				if absf(m.p.curva_em(s)) < .006 and m.p.portoes.all(func(x): return absf(x - s) > 60.0):
					var o := m.p.ponto(s); var b := Basis.looking_at(m.p.frente(s), Vector3.UP); n += 1; g.pinta(Color("e0392e"))
					for l in [-1, 1]: g.cone(o + b * Vector3(l * 12.8, -.8, 0), o + b * Vector3(l * 12.2, 10.6, 0), .62, .5, 10)
					g.caixa(o + b * Vector3(0, 8.4, 0), Vector3(26.4, .8, .7), b); g.pinta(Color("2a1c2e")); g.caixa(o + b * Vector3(0, 11.2, 0), Vector3(31, .9, 1.5), b); g.pinta(Color("e0392e")); g.caixa(o + b * Vector3(0, 10.5, 0), Vector3(28, .7, 1.1), b); s += 220.0
				s += 20.0
			m.add_child(g.no(m._vc()))
		"vulcao":
			m._espalhar(m._arvore("tronco"), mv, 230, 15, 140, Vector2(.8, 1.6))
			m._espalhar(m._arvore("obsidiana"), mv, 210, 15, 150, Vector2(.7, 2.0))
			m._espalhar(m._arvore("rocha"), mv, 230, 14, 150, Vector2(.4, 2.3))
			var br := m._part_ar(70, Color("ffb03a"), 1.0); br.name = "Brasas"
		"parque":
			m._espalhar(m._arvore("redonda"), mv, 210, 18, 150, Vector2(.8, 1.4), true, -.1)
			m._espalhar(m._arvore("arbusto"), mv, 170, 14, 60, Vector2(.7, 1.3), false)
			m._espalhar(m._arvore("tenda"), mv, 46, 34, 140, Vector2(.7, 1.3))
			var fio := Malha.new(); var luz := Malha.new(); var i := 0   # varal de lâmpadas acompanhando o muro
			var cor := [Color("ffd23a"), Color("ff5f8a"), Color("16d8ff"), Color("b6f03a")]
			while i < m.p.n - 8:
				for l in [-1.0, 1.0]:
					var a: Vector3 = m.p.pos[i] + m.p.dir[i] * l * 12.6; var b: Vector3 = m.p.pos[i + 7] + m.p.dir[i + 7] * l * 12.6
					if i * m.p.ds < 100.0 or i * m.p.ds > m.p.L - 170.0: continue
					fio.pinta(Color("3a2a5a")); fio.cone(a - Vector3.UP, a + Vector3.UP * 5.4, .10, .08, 5); luz.pinta(cor[(i / 7) % 4])
					for k in range(1, 6): var f := k / 6.0; var q: Vector3 = a.lerp(b, f) + Vector3.UP * (5.3 - sin(f * PI) * 1.0); luz.pinta(cor[k % 4]); luz.esfera(q, Vector3(.30, .34, .30), 5, 3)
				i += 7
			m.add_child(fio.no(m._vc(), false)); var ml := StandardMaterial3D.new(); ml.vertex_color_use_as_albedo = true; ml.vertex_color_is_srgb = true; ml.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.add_child(luz.no(ml, false))
		"lua":
			m._espalhar(m._arvore("rocha"), mv, 260, 14, 160, Vector2(.3, 2.2))
			m._espalhar(m._arvore("cratera"), mv, 120, 24, 180, Vector2(.5, 2.2), false)
			var g := Malha.new(); var lu := Malha.new()
			for q in lugares(m, 14, 30, 120, 34): # base com cúpulas e corredores
				var b: Basis = q[1]; var o: Vector3 = q[0]; var r := m.rng.randf_range(4.5, 8.5); g.pinta(Color("e8edf5")); g.cone(o - Vector3.UP, o + Vector3.UP * 1.6, r * 1.08, r * 1.04, 18, true); g.pinta(Color("8fc4ff")); g.esfera(o + Vector3.UP * 1.4, Vector3(r, r * .8, r), 18, 8)
				g.pinta(Color("e8edf5")); g.cone(o + b * Vector3(r * .8, 1.2, 0), o + b * Vector3(r + 6, 1.2, 0), 1.5, 1.5, 10, true); g.caixa(o + b * Vector3(r + 7, 1.6, 0), Vector3(4, 4, 5), b); g.pinta(Color("ff8a1f")); g.caixa(o + b * Vector3(r + 7, 3.7, 0), Vector3(4.2, .4, 5.2), b)
				lu.caixa(o + b * Vector3(r + 7, 1.8, -2.55), Vector3(1.8, 1.4, .1), b); g.pinta(Color("2a3a8a")); g.caixa(o + b * Vector3(-r - 5, 3.4, 0), Vector3(6, .2, 4), b * Basis(Vector3.BACK, .45)); g.pinta(Color("9aa3b8")); g.cone(o + b * Vector3(-r - 5, -.6, 0), o + b * Vector3(-r - 5, 3.3, 0), .2, .2, 6)
			m.add_child(g.no(m._vc())); m.add_child(lu.no(m._emis(Color("ffe08a"), 1.6), false))

static func marco(m: Mundo, n: Node3D, g: Malha) -> void:
	match String(m.p.info.tema):
		"campo": # moinhos de vento
			for i in 3:
				var q := Vector3((i - 1) * 46.0, 0, -absf(i - 1) * 20.0); var w := n.transform * q; var h := m.altura(w.x, w.z)
				if h.y < 34.0: continue
				q.y = h.x - n.position.y - 1.0; var e := 1.0 if i == 1 else .72
				g.pinta(Color("fff6e6")); g.cone(q, q + Vector3.UP * 27 * e, 7.4 * e, 4.6 * e, 8); g.pinta(Color("8a4a30")); g.cone(q + Vector3.UP * 9 * e, q + Vector3.UP * 10.2 * e, 7.6 * e, 7.4 * e, 8, true); g.pinta(Color("c8392f")); g.cone(q + Vector3.UP * 27 * e, q + Vector3.UP * 34 * e, 5.4 * e, .4, 8, true); g.pinta(Color("5a3a2a")); g.caixa(q + Vector3(0, 3 * e, 6.6 * e), Vector3(3, 6, 1) * e); g.pinta(Color("8fd0ff")); g.caixa(q + Vector3(0, 17 * e, 5.6 * e), Vector3(2, 2.6, .8) * e)
				var pa := Malha.new(); pa.pinta(Color("5a3a2a")); pa.cone(Vector3(0, 0, -2), Vector3(0, 0, .8), 1.0, .8, 8, true)
				for k in 4: var bk := Basis(Vector3.BACK, TAU * k / 4); pa.pinta(Color("7a4a30")); pa.caixa(bk * Vector3(0, 9, 0), Vector3(.5, 18, .4), bk); pa.pinta(Color("fffaf0")); pa.caixa(bk * Vector3(1.7, 10.5, 0), Vector3(3, 14, .16), bk)
				var pn := pa.no(m._vc(), false); pn.position = q + Vector3(0, 26.5 * e, 6.6 * e); pn.scale = Vector3.ONE * e; n.add_child(pn); pn.rotation.z = i * .5; m._roda(pn, Vector3.BACK, 9.0 + i * 2)
		"porto": # guindastes e um cargueiro
			for i in 3:
				var x := (i - 1) * 44.0; var cor: Color = [Color("f0a81e"), Color("d8452f"), Color("2a6fd0")][i]; g.pinta(cor)
				for a in [-7, 7]: for z in [-6, 6]: g.caixa(Vector3(x + a, 17, z), Vector3(1.5, 40, 1.5))
				for z in [-6, 6]: g.caixa(Vector3(x, 20, z), Vector3(14, 1.3, 1.3)); g.caixa(Vector3(x, 36, z), Vector3(14, 1.5, 1.5))
				g.caixa(Vector3(x, 37.6, 8), Vector3(4, 2, 62)); g.caixa(Vector3(x, 47, -4), Vector3(1.4, 18, 1.4)); g.pinta(cor.darkened(.25)); g.cone(Vector3(x, 55, -4), Vector3(x, 38.6, 36), .3, .3, 4); g.cone(Vector3(x, 55, -4), Vector3(x, 38.6, -21), .3, .3, 4); g.pinta(Color("e8edf5")); g.caixa(Vector3(x, 34.6, 14), Vector3(4, 4, 5))
				var cg := Malha.new(); cg.pinta(Color("3a3f55")); for a in [-1.4, 1.4]: cg.cone(Vector3(a, 0, 0), Vector3(a, 13, 0), .12, .12, 4)
				cg.pinta([Color("1c9a86"), Color("f0a81e"), Color("d8452f")][i]); cg.caixa(Vector3(0, -1.4, 0), Vector3(5, 3, 10)); var cn := cg.no(m._vc(), false); n.add_child(cn); cn.position = Vector3(x, 22, 30)
				var tw := cn.create_tween().set_loops(); tw.tween_property(cn, "position:z", -8.0, 6.0 + i).set_trans(Tween.TRANS_SINE); tw.tween_interval(1.5); tw.tween_property(cn, "position:z", 32.0, 6.0 + i).set_trans(Tween.TRANS_SINE); tw.tween_interval(1.5)
			g.pinta(Color("22304f")); g.caixa(Vector3(0, 2, -36), Vector3(150, 12, 22)); g.pinta(Color("d8452f")); g.caixa(Vector3(0, -4, -36), Vector3(148, 3, 21)); g.pinta(Color("fff6e6")); g.caixa(Vector3(60, 16, -36), Vector3(16, 18, 18)); g.pinta(Color("d8452f")); g.cone(Vector3(64, 25, -36), Vector3(64, 33, -36), 2.4, 2.2, 10, true)
			for i in 9: for y in 3: g.pinta([Color("d8452f"), Color("2a6fd0"), Color("f0a81e"), Color("1c9a86"), Color("e8edf5")][(i * 3 + y * 2) % 5]); g.caixa(Vector3(-62 + i * 12.6, 10 + y * 4.1, -36), Vector3(11.6, 3.9, 16))
		"cereja": # pagode de cinco andares
			g.pinta(Color("a59fae")); g.caixa(Vector3(0, 0, 0), Vector3(30, 6, 30), Basis.IDENTITY, .94); g.pinta(Color("8f8999")); for i in 6: g.caixa(Vector3(0, i * .6 - .4, 18.4 - i * .7), Vector3(9, .6, 1.4))
			for i in 5:
				var w := 17.0 - i * 2.1; var y := 3.0 + i * 8.4; g.pinta(Color("fff6e6")); g.caixa(Vector3(0, y + 2.8, 0), Vector3(w, 5.8, w)); g.pinta(Color("d23a30"))
				for x in [-1, 0, 1]: for z in [-1, 1]: g.caixa(Vector3(x * w * .47, y + 2.8, z * w * .5), Vector3(.8, 5.8, .5)); g.caixa(Vector3(z * w * .5, y + 2.8, x * w * .47), Vector3(.5, 5.8, .8))
				g.pinta(Color("ffd98a")); for x in [-.24, .24]: g.caixa(Vector3(x * w, y + 2.9, w * .505), Vector3(w * .24, 3.2, .2))
				var r := w * .5 + 4.0; var t := w * .5 - .6   # telhado de quatro águas com pontas erguidas
				for k in 4:
					var b := Basis(Vector3.UP, TAU * k / 4); g.pinta(Color("34506e") if k % 2 else Color("3f5f80")); g.quad(b * Vector3(-t, y + 8.6, t), b * Vector3(t, y + 8.6, t), b * Vector3(0, y + 5.7, r), b * Vector3(0, y + 5.7, r), true)
					for l in [-1, 1]: g.quad(b * Vector3(l * t, y + 8.6, t), b * Vector3(l * r, y + 6.9, r), b * Vector3(0, y + 5.7, r), b * Vector3(0, y + 5.7, r), true)
			g.pinta(Color("ffc21a")); g.cone(Vector3(0, 44, 0), Vector3(0, 58, 0), .7, .15, 8); for i in 5: g.cone(Vector3(0, 47 + i * 1.7, 0), Vector3(0, 47.5 + i * 1.7, 0), 1.7 - i * .2, 1.7 - i * .2, 10, true)
		"vulcao": # cratera acesa, rios de lava e fumaça
			var N := 28; var Y := 8; var ls := Malha.new()
			var pt := func(k: float, y: float, fora := 0.0) -> Vector3:
				var a := TAU * k / N; var f := y / Y; var r := lerpf(78.0, 15.0, pow(f, .62)) * (1.0 + .07 * sin(a * 7.0) * (1.0 - f)) + fora; return Vector3(cos(a) * r, -14 + 92.0 * f + (2.5 * sin(a * 5.0) if y >= Y else 0.0), sin(a) * r)
			for k in N:
				for y in Y: g.pinta([Color("3a2c40"), Color("4a3848"), Color("30243a")][(k * 3 + y * 2) % 3]); g.quad(pt.call(k, y), pt.call(k + 1, y), pt.call(k + 1, y + 1), pt.call(k, y + 1), true)
			for i in 6: # rios de lava serpenteando encosta abaixo
				var k0 := i * 4.7 + 1.0; var fim := 1 + i % 3
				for y in range(fim, Y):
					var d := func(q): return k0 + sin(q * 1.7 + i) * .45
					var la := func(q): return .16 + .05 * (Y - q)
					ls.quad(pt.call(d.call(y) - la.call(y), y, .9), pt.call(d.call(y) + la.call(y), y, .9), pt.call(d.call(y + 1) + la.call(y + 1), y + 1, .9), pt.call(d.call(y + 1) - la.call(y + 1), y + 1, .9), true)
			ls.cone(Vector3(0, 70, 0), Vector3(0, 71, 0), 15, 15, 16, true); n.add_child(ls.no(m._emis(Color("ff5a14"), 1.8), false))
			var fu := m._part_ar(26, Color(.32, .24, .30, .85), 26.0); fu.reparent(n, false); fu.position = Vector3(0, 80, 0); fu.lifetime = 9.0; fu.emission_sphere_radius = 9.0; fu.direction = Vector3(.25, 1, 0); fu.spread = 14; fu.initial_velocity_min = 7; fu.initial_velocity_max = 12; fu.gravity = Vector3(1.0, .4, 0); fu.preprocess = 9.0
		"parque": # montanha-russa e roda-gigante acesa
			var c := []; var P := 72
			for k in P + 1: var a := TAU * k / P; c.append(Vector3(cos(a) * 62.0, 15.0 + 11.0 * sin(a * 3.0 + .5) + 6.0 * sin(a * 2.0), sin(a) * 20.0 - 14.0))
			for l in [-.9, .9]: var tr := []; for k in P + 1: var d: Vector3 = (c[(k + 1) % P] - c[k % P]).normalized(); tr.append(c[k] + d.cross(Vector3.UP).normalized() * l); g.pinta(Color("ff4b8b")); g.tubo(tr, .34, 5)
			for k in range(0, P, 3):
				var w := n.transform * (c[k] as Vector3)
				if not m._perto_da_pista(w, 15.0): g.pinta(Color("fff6e6")); g.cone(Vector3(c[k].x, -18, c[k].z), c[k] - Vector3.UP * .4, .42, .3, 5)
			for i in 5:
				var v := Malha.new(); v.pinta([Color("ffc21a"), Color("16d8ff")][i % 2]); v.caixa(Vector3(0, 1.1, 0), Vector3(2.2, 1.6, 3.1)); for x in [-.55, .55]: v.pinta([Color("2f6bff"), Color("ff4b4b"), Color("18b06a")][(i + int(x > 0)) % 3]); v.esfera(Vector3(x, 2.3, 0), Vector3(.42, .5, .42), 7, 5)
				var vn := v.no(m._vc(), false); n.add_child(vn)
				vn.create_tween().set_loops().tween_method(func(f):
					var u := fposmod(f * P - i * .75, float(P)); var j := int(u); var q: Vector3 = (c[j] as Vector3).lerp(c[j + 1], u - j); var d: Vector3 = (c[j + 1] - c[j]).normalized(); vn.transform = Transform3D(Basis.looking_at(d, Vector3.UP), q), 0.0, 1.0, 13.0)
			var ro := Malha.new(); var lu := Malha.new(); var ce := Vector3(0, 40, -44); var cor := [Color("ff4b6b"), Color("ffd23a"), Color("16d8ff"), Color("b6f03a")]
			for x in [-13, 13]: g.pinta(Color("fff6e6")); g.cone(Vector3(x, -12, -47), ce - Vector3(0, 0, 3), 1.2, .8, 6)
			for z in [-1.4, 1.4]: var an := []; for k in 33: an.append(Vector3(cos(TAU * k / 32) * 30, sin(TAU * k / 32) * 30, z)); lu.tubo(an, .4, 4)
			for k in 16: var a := TAU * k / 16; var q := Vector3(cos(a), sin(a), 0) * 30.0; ro.pinta(Color("fff6e6")); ro.cone(Vector3.ZERO, q, .22, .22, 4); ro.pinta(cor[k % 4]); ro.esfera(q, Vector3(2.4, 2.4, 2.2), 8, 5)
			var rn := Node3D.new(); rn.position = ce; n.add_child(rn); rn.add_child(ro.no(m._vc(), false)); rn.add_child(lu.no(m._emis(Color("ff7ac0"), 1.7), false)); m._roda(rn, Vector3.BACK, 40.0)
		"lua": # foguete na plataforma; a Terra vai no céu
			g.pinta(Color("7d8499")); g.cone(Vector3(0, -3, 0), Vector3(0, 2, 0), 20, 17, 12, true); g.pinta(Color("fff6e6")); g.loft_reto(Vector3(0, 8, 0), [[0, 4.6], [10, 5.6], [24, 5.2], [34, 3.6], [41, .3]])
			g.pinta(Color("ff4b4b")); g.loft_reto(Vector3(0, 8, 0), [[33.6, 3.75], [41.6, .25]]); g.cone(Vector3(0, 17, 0), Vector3(0, 19.4, 0), 5.72, 5.72, 18); g.pinta(Color("3a3f55")); g.cone(Vector3(0, 4.6, 0), Vector3(0, 8, 0), 4.2, 2.8, 14)
			for k in 4: var b := Basis(Vector3.UP, TAU * k / 4 + .78); g.pinta(Color("ff4b4b")); g.quad(b * Vector3(0, 18, 4.9), b * Vector3(0, 9, 4.4), b * Vector3(0, 1.5, 10), b * Vector3(0, 6, 10), true)
			g.pinta(Color("8fd0ff")); g.esfera(Vector3(0, 32, 4.0), Vector3(1.9, 1.9, .9), 12, 7); g.pinta(Color("ff8a1f"))
			for y in 11: g.caixa(Vector3(-13, 2 + y * 4.0, 0), Vector3(4, .5, 4)); g.cone(Vector3(-15, y * 4.0, 0), Vector3(-11, 4 + y * 4.0, 0), .25, .25, 4)
			for x in [-15, -11]: for z in [-2, 2]: g.caixa(Vector3(x, 21, z), Vector3(.5, 46, .5))
			g.caixa(Vector3(-8, 34, 0), Vector3(8, .8, 2))
			var t := Malha.new(); t.pinta(Color("2f86e8")); t.esfera(Vector3.ZERO, Vector3(100, 100, 100), 40, 24); t.pinta(Color("4fae4a")); var r := RandomNumberGenerator.new(); r.seed = 7
			for i in 15: var d := Vector3(r.randf_range(-1, 1), r.randf_range(-.8, .8), r.randf_range(-1, 1)).normalized(); t.esfera(d * 72, Vector3.ONE * r.randf_range(29.0, 32.5), 12, 8, .05, i)
			t.pinta(Color("f4f8ff")); for i in 13: var d := Vector3(r.randf_range(-1, 1), r.randf_range(-1, 1), r.randf_range(-1, 1)).normalized(); t.esfera(d * 84, Vector3(r.randf_range(18, 26), 17.5, r.randf_range(18, 26)), 12, 6, .05, i)
			var mt := m._vc().duplicate() as StandardMaterial3D; mt.disable_fog = true
			var tn := t.no(mt, false); m.add_child(tn); var o := m.p.ponto(70); tn.position = o + m.p.frente(70) * 980 + m.p.direita(70) * 210 + Vector3.UP * 330; m._roda(tn, Vector3.UP, 160.0)
