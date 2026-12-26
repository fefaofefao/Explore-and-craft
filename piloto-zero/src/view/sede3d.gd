class_name Sede3D
extends Node3D
## Maquete da equipe: cada obra da árvore aparece no terreno, com um circuito em volta onde o carro treina.
var cam: Camera3D
var topo := 0.0
var _obras := {}
var _t := 0.0
var _carro: Carro3D
var _mat: StandardMaterial3D
var _anel: MeshInstance3D
var _giram: Array[Node3D] = []
## Centro e raio de cada lote (x, z, raio)
const LOTES := {"arranque": Vector3(0, 11.2, 2.4), "esteira": Vector3(-14.2, -7.2, 2.6), "trilho": Vector3(-7.5, 4.6, 2.2), "mao": Vector3(6.2, 4.6, 2.0), "dono": Vector3(0, 5.2, 2.6),
	"borracha": Vector3(14.6, 0.0, 2.0), "macaco": Vector3(8.6, -4.6, 2.6), "casco": Vector3(13.6, -8.6, 2.8), "replay": Vector3(3.0, -7.0, 1.8), "muralha": Vector3(0, -12.0, 3.0),
	"cofrao": Vector3(-7.4, -4.4, 2.2), "logo": Vector3(-1.6, -7.0, 2.2), "pechincha": Vector3(-14.4, 0.4, 2.2), "agente": Vector3(0, -7.4, 3.6), "olheiro": Vector3(-8.6, -10.4, 1.8)}
const RX := 14.0; const RZ := 4.2; const CZ := 6.6   # eixo do circuito

func _ready() -> void:
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color("3558dc")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("dfe6ff"); env.ambient_light_energy = .55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC; env.tonemap_white = 2.4; env.tonemap_exposure = .74; env.adjustment_enabled = true; env.adjustment_contrast = 1.06; env.adjustment_saturation = 1.12
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-52, 38, 0); l.light_color = Color("fff2da"); l.light_energy = 1.05; l.shadow_enabled = true; l.shadow_opacity = .7
	l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; l.directional_shadow_max_distance = 110; add_child(l)
	_mat = StandardMaterial3D.new(); _mat.vertex_color_use_as_albedo = true; _mat.vertex_color_is_srgb = true; _mat.roughness = 1.0; _mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON; _mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	_terreno(); _estante()
	for k in LOTES: if Jogo.tem_no(k): _ergue(k, false)
	_carro = Carro3D.new(); _carro.scale = Vector3.ONE * .55; add_child(_carro); _carro.do_jogador(); _carro.pneu(Dados.COMPOSTOS.macio.cor)
	var an := Malha.new(); an.pinta(Color("c8ff2e"))
	for k in 40:
		var a0 := TAU * k / 40; var a1 := TAU * (k + .7) / 40
		an.quad(Vector3(cos(a0) * .88, 0, sin(a0) * .88), Vector3(cos(a0), 0, sin(a0)), Vector3(cos(a1), 0, sin(a1)), Vector3(cos(a1) * .88, 0, sin(a1) * .88), true)
	var ml := StandardMaterial3D.new(); ml.albedo_color = Color("c8ff2e"); ml.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_anel = an.no(ml, false); add_child(_anel); _anel.visible = false
	cam = Camera3D.new(); cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.fov = 27; cam.far = 300; add_child(cam); cam.make_current(); _camera()

func _camera() -> void:
	var a := sin(_t * .22) * .22; var p := Vector3(sin(a) * 68, 50, cos(a) * 68)
	cam.position = p; cam.look_at(Vector3(0, .5, -.5))
	var tela := get_viewport().get_visible_rect().size; var un := tan(deg_to_rad(13.5)) * p.length() * 2.0 / tela.x   # unidades por pixel no centro
	cam.v_offset = -(tela.y * .5 - (topo + 372.0)) * un

func _process(dt: float) -> void:
	_t += dt; _camera()
	var v := 1.05; var a := _t * v
	var q := func(x): return Vector3(cos(x) * RX, .32, CZ + sin(x) * RZ)
	# oval arredondado: o carro olha para onde vai e ganha ritmo nas retas
	var b := a - .16 * sin(2.0 * a); _carro.position = q.call(b); _carro.look_at(q.call(b + .05)); _carro.animar(dt, 26.0, -.12)
	for g in _giram: if is_instance_valid(g): g.rotate_object_local(Vector3.UP, dt * float(g.get_meta("v", 1.0)))
	if _anel.visible: _anel.rotation.y += dt * .8

func marcar(k: String) -> void:
	var l: Vector3 = LOTES[k]; _anel.visible = true; _anel.position = Vector3(l.x, .42 if k != "logo" and k != "replay" and k != "agente" else .42, l.y); _anel.scale = Vector3(l.z, 1, l.z) * 1.25
func atualizar() -> void:
	for k in _obras.keys(): if not Jogo.tem_no(k): _obras[k].queue_free(); _obras.erase(k)
	for k in LOTES: if Jogo.tem_no(k) and not _obras.has(k): _ergue(k, true)
	_telhado()

func _terreno() -> void:
	var g := Malha.new()
	for q in [[Color("1a0f2e"), 35.6, 32.6, -2.6, 1.6], [Color("8a5a3c"), 34.6, 31.6, -1.35, 1.9], [Color("5ec24a"), 35.0, 32.0, -.1, .7]]: g.pinta(q[0]); _placa(g, q[1], q[2], q[3], q[4])
	g.pinta(Color("6cd054")); for k in 9: g.caixa(Vector3(-14.0 + k * 3.5, .255, .3), Vector3(1.7, .02, 30.0))
	# pátio e circuito
	g.pinta(Color("c9c3d6")); g.caixa(Vector3(0, .28, -6.2), Vector3(31.5, .06, 12.6)); g.pinta(Color("b7b0c8")); for k in 6: g.caixa(Vector3(0, .315, -11.4 + k * 2.1), Vector3(31.5, .01, .08))
	for q in [[1.75, Color("fff6e6"), .29], [1.55, Color("4a4460"), .30], [.06, Color("fff6e6"), .315]]:
		g.pinta(q[1])
		for k in 64:
			if q[0] < .1 and k % 2: continue
			var a0 := TAU * k / 64; var a1 := TAU * (k + 1) / 64; var f := func(a, r): return Vector3(cos(a) * (RX + r), q[2], CZ + sin(a) * (RZ + r))
			g.quad(f.call(a0, -q[0]), f.call(a0, q[0]), f.call(a1, q[0]), f.call(a1, -q[0]), true)
	# garagem que já existe desde o começo
	g.pinta(Color("fff6e6")); g.caixa(Vector3(0, 1.75, -7.4), Vector3(8.4, 3.0, 5.4)); g.pinta(Jogo.pintura().c1); g.caixa(Vector3(0, 2.85, -4.66), Vector3(8.44, .7, .1))
	g.pinta(Color("2b2240")); for x in [-2.6, 0.0, 2.6]: g.caixa(Vector3(x, 1.25, -4.66), Vector3(2.1, 2.0, .1))
	g.pinta(Color("8d84a6")); for x in [-2.6, 0.0, 2.6]: for y in 3: g.caixa(Vector3(x, .75 + y * .5, -4.60), Vector3(2.0, .05, .04))
	for q in [[-16, -14], [-13, -14.4], [16, -14], [12.6, -14.4], [16.4, 14.2], [-16.4, 14.2], [-16.6, 9], [16.6, 4.0], [-4.6, -14.6], [5.0, -14.5]]: _arvore(g, Vector3(q[0], .25, q[1]), .8 + fposmod(q[0] * .37, .45))
	# lotes vagos: placa e marcação
	add_child(g.no(_mat)); var e := Malha.new()
	for k in LOTES:
		if k in ["agente", "logo", "replay", "trilho", "arranque", "muralha"]: continue
		var l: Vector3 = LOTES[k]; e.pinta(Color("fff6e6"))
		for s in 4: e.caixa(Vector3(l.x, .33, l.y) + Basis(Vector3.UP, s * PI / 2) * Vector3(0, 0, l.z * .72), Vector3(l.z * 1.0, .03, .16), Basis(Vector3.UP, s * PI / 2))
	add_child(e.no(_mat, false)); _telhado()

func _placa(g: Malha, w: float, d: float, y: float, h: float) -> void:
	var p := []; var r := 3.0
	for q in [[1, 1, 0.0], [-1, 1, PI / 2], [-1, -1, PI], [1, -1, PI * 1.5]]:
		for i in 7: var a: float = q[2] + PI / 2 * i / 6.0; p.append(Vector2(q[0] * (w * .5 - r) + cos(a) * r, q[1] * (d * .5 - r) + sin(a) * r))
	for i in p.size():
		var a: Vector2 = p[i]; var b: Vector2 = p[(i + 1) % p.size()]; var c := y + h * .5; var f := y - h * .5
		g.quad(Vector3(0, c, 0), Vector3(a.x, c, a.y), Vector3(b.x, c, b.y), Vector3(0, c, 0), true); g.quad(Vector3(a.x, c, a.y), Vector3(a.x, f, a.y), Vector3(b.x, f, b.y), Vector3(b.x, c, b.y), true)

func _arvore(g: Malha, p: Vector3, s: float) -> void:
	g.pinta(Color("7a4a2c")); g.cone(p, p + Vector3.UP * .9 * s, .16 * s, .12 * s, 6)
	g.pinta(Color("2f9a45")); g.esfera(p + Vector3.UP * 1.5 * s, Vector3(.95, .85, .95) * s, 9, 6, .12, 3); g.pinta(Color("56c04e")); g.esfera(p + Vector3(-.2, 2.05, .15) * s, Vector3(.62, .55, .62) * s, 8, 5, .12, 5)

## O telhado muda de altura quando o escritório de cima existe.
var _tel: Node3D
## Troféus das Copas, um degrau por metal; a pilha cresce até cinco taças de cada.
func _estante() -> void:
	if Jogo.d.trofeus.max() == 0: return
	var g := Malha.new(); var o := Vector3(9.2, .3, 14.3)
	g.pinta(Color("1a0f2e")); g.caixa(o + Vector3(0, .12, 0), Vector3(9.0, .24, 2.6)); g.pinta(Color("7a4bff")); g.caixa(o + Vector3(0, .5, -.4), Vector3(8.4, .6, 1.5)); g.pinta(Color("fff6e6")); g.caixa(o + Vector3(0, .84, -.4), Vector3(8.7, .1, 1.7))
	for i in 4:
		for k in mini(5, int(Jogo.d.trofeus[i])):
			var p := o + Vector3(-3.2 + i * 2.13 + [0.0, -.55, .55, -.3, .3][k], .89 if k < 3 else .26, [-.4, -.4, -.4, .8, .8][k]); var s: float = [1.35, .95, .95, .8, .8][k]; g.pinta(Dados.COPA_TROFEUS[i].cor)
			g.cone(p, p + Vector3(0, .16, 0) * s, .3 * s, .24 * s, 10, true); g.cone(p + Vector3(0, .16, 0) * s, p + Vector3(0, .6, 0) * s, .08 * s, .08 * s, 6); g.cone(p + Vector3(0, .6, 0) * s, p + Vector3(0, 1.35, 0) * s, .16 * s, .46 * s, 12, true)
			for l in [-1, 1]: g.tubo([p + Vector3(l * .4, 1.2, 0) * s, p + Vector3(l * .68, 1.05, 0) * s, p + Vector3(l * .28, .75, 0) * s], .06 * s, 4)
	add_child(g.no(_mat))
func _telhado() -> void:
	if _tel: _tel.queue_free()
	var y := _alto(); var g := Malha.new(); g.pinta(Color("3a2f56")); g.caixa(Vector3(0, y + .12, -7.4), Vector3(9.0, .26, 6.0)); g.pinta(UI.LIMA); g.caixa(Vector3(0, y + .12, -4.38), Vector3(9.04, .12, .06))
	_tel = g.no(_mat); add_child(_tel)
	for k in ["replay", "logo"]: if _obras.has(k): _obras[k].position.y = y + .25
func _alto() -> float: return 5.7 if Jogo.tem_no("agente") else 3.25

func _ergue(k: String, anima: bool) -> void:
	var n := Node3D.new(); var l: Vector3 = LOTES[k]; n.position = Vector3(l.x, .3, l.y); if k in ["replay", "logo"]: n.position.y = _alto() + .25
	var g := Malha.new(); call("_o_" + k, g, n); n.add_child(g.no(_mat)); add_child(n); _obras[k] = n
	if anima: n.scale = Vector3.ONE * .01; create_tween().tween_property(n, "scale", Vector3.ONE, .7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _gira(n: Node3D, g: Malha, p: Vector3, b: Basis, v: float) -> void:
	var m := g.no(_mat); var s := Node3D.new(); s.transform = Transform3D(b, p); s.add_child(m); s.set_meta("v", v); n.add_child(s); _giram.append(s)

# ---------- pista ----------
func _o_arranque(g: Malha, _n: Node3D) -> void:
	g.pinta(Color("ff4b4b")); for z in [-2.0, 1.9]: g.caixa(Vector3(0, 1.5, z), Vector3(.35, 3.0, .35))
	g.pinta(Color("1a0f2e")); g.caixa(Vector3(0, 3.0, 0), Vector3(.5, .8, 4.4)); g.pinta(Color("c8ff2e")); for i in 5: g.esfera(Vector3(.27, 3.0, -1.4 + i * .7), Vector3(.05, .22, .22), 8, 5)
	for i in 5: g.esfera(Vector3(-.27, 3.0, -1.4 + i * .7), Vector3(.05, .22, .22), 8, 5)
	for i in 3: for j in 8: g.pinta(Color("fff6e6") if (i + j) % 2 else Color("1a0f2e")); g.caixa(Vector3(-.3 + i * .3, .03, -1.4 + j * .38), Vector3(.3, .02, .38))
func _o_esteira(g: Malha, n: Node3D) -> void:
	g.pinta(Color("2f7bff")); g.cone(Vector3(0, 1.5, -2.2), Vector3(0, 1.5, 1.0), 1.1, 1.5, 18); g.pinta(Color("fff6e6")); g.cone(Vector3(0, 1.5, 1.0), Vector3(0, 1.5, 1.5), 1.62, 1.62, 18); g.cone(Vector3(0, 1.5, -.9), Vector3(0, 1.5, -.7), 1.34, 1.34, 18)
	g.pinta(Color("1a0f2e")); g.cone(Vector3(0, 1.5, .9), Vector3(0, 1.5, .95), 1.4, 1.4, 18, true); g.pinta(Color("8d84a6")); for z in [-1.6, .6]: g.caixa(Vector3(0, .4, z), Vector3(1.6, .8, .4))
	var h := Malha.new(); h.pinta(Color("c8ff2e")); for i in 5: h.caixa(Basis(Vector3.UP, TAU * i / 5) * Vector3(.65, 0, 0), Vector3(1.2, .06, .34), Basis(Vector3.UP, TAU * i / 5) * Basis(Vector3.RIGHT, .5))
	h.pinta(Color("ff4b4b")); h.esfera(Vector3.ZERO, Vector3(.26, .3, .26), 8, 6); _gira(n, h, Vector3(0, 1.5, 1.3), Basis(Vector3.RIGHT, PI / 2), 9.0)
func _o_trilho(g: Malha, _n: Node3D) -> void: # zebras em toda a volta
	for k in 72:
		var a := TAU * k / 72; g.pinta(Color("ff4b4b") if k % 2 else Color("fff6e6"))
		for r in [-1.72, 1.72]:
			var p := func(x, rr): return Vector3(cos(x) * (RX + rr) - LOTES.trilho.x, .06, CZ + sin(x) * (RZ + rr) - LOTES.trilho.y)
			var a1 := a + TAU / 72; g.quad(p.call(a, r - .22), p.call(a, r + .22), p.call(a1, r + .22), p.call(a1, r - .22), true)
	for q in [[-.6, 0], [.4, .5], [1.4, .2]]: g.pinta(Color("ff8a1f")); g.cone(Vector3(q[0], 0, q[1]), Vector3(q[0], .75, q[1]), .28, .05, 9); g.pinta(Color("fff6e6")); g.cone(Vector3(q[0], .3, q[1]), Vector3(q[0], .46, q[1]), .20, .16, 9)
func _o_mao(g: Malha, _n: Node3D) -> void: # painel de cartas gigantes
	g.pinta(Color("3a2f56")); g.caixa(Vector3(0, .15, 0), Vector3(3.6, .3, 1.0))
	for i in 3:
		var b := Basis(Vector3.BACK, -.16 * (i - 1)) * Basis(Vector3.RIGHT, -.18); var c := Vector3((i - 1) * 1.05, 1.25 - absf(i - 1) * .12, (i - 1) * .05)
		g.pinta(Color("1a0f2e")); g.caixa(c, Vector3(1.12, 1.62, .1), b); g.pinta(Color("fff6e6")); g.caixa(c + b * Vector3(0, 0, .05), Vector3(.96, 1.46, .06), b); g.pinta([Color("2f9bff"), Color("a04bff"), Color("ffc21a")][i]); g.caixa(c + b * Vector3(0, .1, .09), Vector3(.52, .52, .05), b * Basis(Vector3.BACK, PI / 4))
func _o_dono(g: Malha, n: Node3D) -> void: # taça gigante no miolo
	g.pinta(Color("1a0f2e")); g.cone(Vector3.ZERO, Vector3(0, .5, 0), 1.6, 1.4, 20, true); g.pinta(Color("fff6e6")); g.cone(Vector3(0, .5, 0), Vector3(0, .8, 0), 1.05, .95, 20, true)
	var t := Malha.new(); t.pinta(Color("ffc21a")); t.cone(Vector3.ZERO, Vector3(0, .25, 0), .7, .5, 16, true); t.cone(Vector3(0, .25, 0), Vector3(0, .95, 0), .2, .2, 10); t.cone(Vector3(0, .95, 0), Vector3(0, 1.4, 0), .3, .95, 18); t.cone(Vector3(0, 1.4, 0), Vector3(0, 2.5, 0), .95, 1.15, 18)
	t.pinta(Color("8a5a00")); t.cone(Vector3(0, 2.38, 0), Vector3(0, 2.40, 0), 1.05, 1.05, 18, true); t.pinta(Color("e8a200"))
	for s in [-1, 1]:
		var c := []; for i in 7: var a := -PI / 2 + PI * i / 6.0; c.append(Vector3(s * (1.0 + cos(a) * .6), 1.85 + sin(a) * .5, 0))
		t.tubo(c, .11)
	_gira(n, t, Vector3(0, .8, 0), Basis.IDENTITY, .7)
# ---------- box ----------
func _o_borracha(g: Malha, _n: Node3D) -> void:
	for q in [[-.9, .5, 4, Color("ff4b4b")], [.7, .7, 3, Color("ffc21a")], [0.0, -.8, 5, Color("2f7bff")]]:
		for y in q[2]: g.pinta(Color("262035")); g.cone(Vector3(q[0], y * .42, q[1]), Vector3(q[0], y * .42 + .37, q[1]), .72, .72, 16, true); g.pinta(q[3]); g.cone(Vector3(q[0], y * .42 + .372, q[1]), Vector3(q[0], y * .42 + .38, q[1]), .50, .50, 16, true); g.pinta(Color("8d84a6")); g.cone(Vector3(q[0], y * .42 + .381, q[1]), Vector3(q[0], y * .42 + .39, q[1]), .36, .36, 14, true)
func _o_macaco(g: Malha, _n: Node3D) -> void: # cobertura do box com o carro levantado
	g.pinta(Color("17b8a8")); g.caixa(Vector3(0, 2.7, 0), Vector3(4.4, .22, 3.4)); g.pinta(Color("fff6e6")); g.caixa(Vector3(0, 2.7, 1.72), Vector3(4.44, .5, .1))
	for i in 9: g.pinta(Color("17b8a8") if i % 2 else Color("fff6e6")); g.caixa(Vector3(-1.96 + i * .49, 2.45, 1.75), Vector3(.49, .5, .08))
	g.pinta(Color("3a2f56")); for x in [-2.0, 2.0]: for z in [-1.5, 1.5]: g.caixa(Vector3(x, 1.3, z), Vector3(.2, 2.6, .2))
	g.pinta(Color("ff8a1f")); g.caixa(Vector3(-1.2, .25, .9), Vector3(.8, .3, .5)); g.caixa(Vector3(-1.2, .7, .9), Vector3(.14, .9, .14), Basis(Vector3.BACK, .5)); g.pinta(Color("d23145")); g.caixa(Vector3(1.2, .55, -.9), Vector3(1.2, 1.1, .7)); g.pinta(Color("fff6e6")); for y in 3: g.caixa(Vector3(1.2, .3 + y * .3, -.54), Vector3(1.0, .05, .04))
func _o_casco(g: Malha, _n: Node3D) -> void: # oficina de carroceria
	g.pinta(Color("2b6f8f")); g.caixa(Vector3(0, 1.3, 0), Vector3(4.6, 2.6, 3.6)); g.pinta(Color("17d4c2"))
	for i in 4: var x := -1.72 + i * 1.15; var b := Basis(Vector3.BACK, .5); g.caixa(Vector3(x, 2.85, 0), Vector3(1.2, .14, 3.7), b)
	g.pinta(Color("1a0f2e")); g.caixa(Vector3(0, 1.0, 1.81), Vector3(2.6, 1.9, .06)); g.pinta(Color("ffb01f")); g.caixa(Vector3(0, 1.0, 1.86), Vector3(1.9, .5, .05)); g.pinta(Color("fff6e6")); g.caixa(Vector3(0, 2.2, 1.84), Vector3(3.6, .2, .06))
func _o_replay(g: Malha, n: Node3D) -> void: # antena no telhado
	g.pinta(Color("8d84a6")); g.cone(Vector3.ZERO, Vector3(0, 1.0, 0), .28, .16, 10); var a := Malha.new(); var b := Basis(Vector3.RIGHT, .8)
	a.pinta(Color("fff6e6")); a.cone(b * Vector3(0, .1, 0), b * Vector3(0, .55, 0), .2, 1.25, 18); a.pinta(Color("c9c3d6")); a.cone(b * Vector3(0, .55, 0), b * Vector3(0, .12, 0), 1.2, .15, 18); a.pinta(Color("ff4b4b")); a.tubo([b * Vector3(0, .1, 0), b * Vector3(0, 1.1, 0)], .05); a.esfera(b * Vector3(0, 1.15, 0), Vector3.ONE * .16, 8, 6)
	_gira(n, a, Vector3(0, 1.0, 0), Basis.IDENTITY, .5)
func _o_muralha(g: Malha, _n: Node3D) -> void: # muro com torres atrás de tudo
	for i in 15: g.pinta(Color("6b5fa8") if i % 2 else Color("7a6dbb")); g.caixa(Vector3((i - 7) * 1.75, .8, -1.0), Vector3(1.75, 1.6, .6)); g.pinta(Color("c8ff2e")); g.caixa(Vector3((i - 7) * 1.75, 1.75, -1.0), Vector3(1.0, .3, .64))
	for x in [-13.4, 13.4]: g.pinta(Color("5a4f94")); g.cone(Vector3(x, 0, -1.0), Vector3(x, 2.8, -1.0), .9, .8, 12); g.pinta(Color("c8ff2e")); g.cone(Vector3(x, 2.8, -1.0), Vector3(x, 4.0, -1.0), 1.1, .02, 12)
# ---------- negócios ----------
func _o_cofrao(g: Malha, _n: Node3D) -> void:
	g.pinta(Color("5a4f74")); g.caixa(Vector3(0, 1.25, 0), Vector3(2.9, 2.5, 2.4)); g.pinta(Color("ffc21a")); for x in [-1.35, 1.35]: for y in [.15, 2.35]: g.caixa(Vector3(x, y, 1.15), Vector3(.35, .35, .35))
	g.cone(Vector3(0, 1.25, 1.15), Vector3(0, 1.25, 1.45), .95, .9, 20, true); g.pinta(Color("fff6e6")); g.cone(Vector3(0, 1.25, 1.45), Vector3(0, 1.25, 1.5), .6, .6, 18, true); g.pinta(Color("1a0f2e")); for i in 3: g.caixa(Vector3(0, 1.25, 1.55), Vector3(1.0, .12, .1), Basis(Vector3.BACK, PI * i / 3))
	g.pinta(Color("ffc21a")); for i in 5: g.cone(Vector3(1.9, i * .16, .8), Vector3(1.9, i * .16 + .13, .8), .4, .4, 12, true)
	for i in 3: g.cone(Vector3(1.75, i * .16, 1.5), Vector3(1.75, i * .16 + .13, 1.5), .4, .4, 12, true)
func _o_logo(g: Malha, n: Node3D) -> void: # letreiro no telhado
	g.pinta(Color("3a2f56")); for x in [-1.3, 1.3]: g.caixa(Vector3(x, .4, .6), Vector3(.14, .8, .14)); 
	g.pinta(Color("1a0f2e")); g.caixa(Vector3(0, 1.6, .6), Vector3(4.2, 1.9, .2)); g.pinta(Color("ff4b8b")); g.caixa(Vector3(0, 1.6, .68), Vector3(3.9, 1.6, .12))
	var t := Label3D.new(); t.text = "ZERO"; t.font = UI.F_GRA; t.font_size = 150; t.pixel_size = .0088; t.modulate = Color("fff6e6"); t.outline_modulate = UI.TINTA; t.outline_size = 36; t.position = Vector3(0, 1.6, .78); n.add_child(t)
func _o_pechincha(g: Malha, _n: Node3D) -> void: # barraca de peças
	g.pinta(Color("a8653a")); g.caixa(Vector3(0, .5, .5), Vector3(3.0, 1.0, .8)); g.pinta(Color("7a4a2c")); for x in [-1.4, 1.4]: for z in [-.9, .9]: g.caixa(Vector3(x, 1.2, z), Vector3(.14, 2.4, .14))
	for i in 7: g.pinta(Color("ffb01f") if i % 2 else Color("fff6e6")); g.caixa(Vector3(-1.5 + i * .5, 2.5, .1), Vector3(.5, .12, 2.5), Basis(Vector3.RIGHT, .22)); g.caixa(Vector3(-1.5 + i * .5, 2.12, 1.32), Vector3(.5, .4, .06))
	g.pinta(Color("ff4b4b")); g.cone(Vector3(-.8, 1.0, .5), Vector3(-.8, 1.25, .5), .3, .3, 12, true); g.pinta(Color("2f7bff")); g.caixa(Vector3(0, 1.2, .5), Vector3(.5, .4, .4)); g.pinta(Color("c8ff2e")); g.esfera(Vector3(.8, 1.2, .5), Vector3.ONE * .24, 9, 6)
func _o_agente(g: Malha, _n: Node3D) -> void: # segundo andar envidraçado
	g.pinta(Color("fff6e6")); g.caixa(Vector3(0, 4.2, 0), Vector3(8.0, 2.4, 5.0)); g.pinta(Color("2fbfe0")); for i in 5: g.caixa(Vector3(-3.0 + i * 1.5, 4.3, 2.5), Vector3(1.25, 1.3, .08))
	g.pinta(Color("c8f4ff")); for i in 5: g.caixa(Vector3(-3.2 + i * 1.5, 4.4, 2.55), Vector3(.22, 1.1, .04), Basis(Vector3.BACK, -.35))
	g.pinta(Color("ffb01f")); g.caixa(Vector3(0, 3.1, 2.7), Vector3(8.2, .16, .5))
	g.pinta(Color("2fbfe0")); for x in [-4.02, 4.02]: for z in [-1.3, .3, 1.7]: g.caixa(Vector3(x, 4.3, z), Vector3(.06, 1.2, 1.2))
func _o_olheiro(g: Malha, n: Node3D) -> void: # torre de observação
	g.pinta(Color("8d84a6")); for x in [-1, 1]: for z in [-1, 1]: g.tubo([Vector3(x * .9, 0, z * .9), Vector3(x * .5, 5.2, z * .5)], .11, 6)
	for y in [1.4, 2.9, 4.4]: var r := lerpf(.9, .5, y / 5.2); g.caixa(Vector3(0, y, r), Vector3(r * 2, .1, .1)); g.caixa(Vector3(0, y, -r), Vector3(r * 2, .1, .1)); g.caixa(Vector3(r, y, 0), Vector3(.1, .1, r * 2)); g.caixa(Vector3(-r, y, 0), Vector3(.1, .1, r * 2))
	g.pinta(Color("ffb01f")); g.cone(Vector3(0, 5.2, 0), Vector3(0, 5.45, 0), 1.3, 1.4, 12, true); g.pinta(Color("2fbfe0")); g.cone(Vector3(0, 5.45, 0), Vector3(0, 6.4, 0), 1.0, 1.1, 12); g.pinta(Color("ff4b4b")); g.cone(Vector3(0, 6.4, 0), Vector3(0, 7.4, 0), 1.5, .05, 12)
	var a := Malha.new(); a.pinta(Color("1a0f2e")); a.cone(Vector3(0, 0, .7), Vector3(0, .05, 1.7), .16, .26, 10); _gira(n, a, Vector3(0, 5.95, 0), Basis.IDENTITY, .9)
