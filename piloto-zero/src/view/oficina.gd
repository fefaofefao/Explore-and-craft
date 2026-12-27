class_name Oficina
extends Node3D
## Garagem 3D: plataforma giratória, luzes e o carro do jogador.
var cam: Camera3D
var carro: Carro3D
var base: Node3D
var ang := 2.85
var _toque := false
var _vel := 0.25
const ANCORA := {"motor": Vector3(0, 1.05, .7), "asa_t": Vector3(.55, 1.05, 2.05), "asa_d": Vector3(-.8, .25, -2.5), "pneus": Vector3(-.9, .55, -1.62), "carro": Vector3(.72, .6, .1)}

## A oficina muda com a liga: [fundo, parede A, parede B, chão, tablado, luz]
const TEMAS := [
	["c98a4e", "a9683a", "9a5c32", "6e4630", "e2c49a", "ffd27a"],   # Bronze: garagem de madeira do pai
	["6f86b4", "7f93bd", "6d82ad", "465576", "d9dfec", "ff8a3a"],   # Prata: box municipal de tijolo
	["12a99c", "0f9f94", "0c8c84", "0a6f6c", "e6d6c0", "c8ff2e"],   # Ouro: oficina de equipe
	["1b5f8f", "175582", "1f6a9c", "103a5c", "dff3f7", "3affe0"],   # Platina: centro técnico envidraçado
	["3a35c8", "322cb4", "4540dc", "1d1a78", "e4e6ff", "ff4bd8"],   # Diamante: estúdio de luzes
	["4a1a78", "431669", "56208a", "260b44", "f6e2b4", "ffc83a"]]   # Mestre: Salão das Lendas
var liga := 0
func _ready() -> void:
	liga = Dados.liga_idx(Jogo.d.liga); var tm: Array = TEMAS[liga]; var fu := Color(tm[0]); var lz := Color(tm[5])
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR; env.background_color = fu
	var sk := Sky.new(); var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("dfe8ff"); sm.sky_horizon_color = fu.lightened(.2); sm.ground_bottom_color = Color(tm[3]); sm.ground_horizon_color = fu.darkened(.2); sm.sky_curve = .5
	sk.sky_material = sm; env.sky = sk; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("ffffff"); env.ambient_light_energy = .42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC; env.tonemap_white = 2.2; env.tonemap_exposure = .72; env.adjustment_enabled = true; env.adjustment_contrast = 1.08; env.adjustment_saturation = 1.1; env.glow_enabled = false; env.glow_intensity = .6; env.glow_hdr_threshold = 1.0
	env.fog_enabled = true; env.fog_light_color = fu; env.fog_density = .010
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-58, 35, 0); l.light_energy = .8; l.shadow_enabled = true; l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; l.directional_shadow_max_distance = 25; add_child(l)
	var l2 := OmniLight3D.new(); l2.position = Vector3(-5, 2.5, 4); l2.light_color = Color("ff8fc0"); l2.light_energy = .6; l2.omni_range = 14; add_child(l2)
	var l3 := OmniLight3D.new(); l3.position = Vector3(5, 2, -3); l3.light_color = lz; l3.light_energy = .4; l3.omni_range = 12; add_child(l3)
	var vc := StandardMaterial3D.new(); vc.vertex_color_use_as_albedo = true; vc.vertex_color_is_srgb = true; vc.roughness = 1.0; vc.metallic = 0.0; vc.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON; vc.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	var g := Malha.new()
	g.pinta(Color(tm[3])); g.caixa(Vector3(0, -.3, 0), Vector3(60, .1, 60))
	g.pinta(Color("1a0f2e")); g.cone(Vector3(0, -.25, 0), Vector3(0, -.04, 0), 4.3, 4.1, 64, true)
	g.pinta(Color(tm[4])); g.cone(Vector3(0, -.04, 0), Vector3(0, -.01, 0), 3.8, 3.8, 64, true)
	# paredes com painéis
	for k in 24:
		var a := TAU * k / 24.0; var q := Vector3(cos(a), 0, sin(a)) * 13.0
		g.pinta(Color(tm[1]) if k % 2 else Color(tm[2])); g.caixa(q + Vector3.UP * 4, Vector3(3.3, 9, .4), Basis.looking_at(-q.normalized(), Vector3.UP))
	# bancadas, pneus empilhados e caixas de ferramenta
	for k in 8:
		if k in [5, 6]: continue   # o fundo é o cenário da liga
		var a := TAU * (k + .5) / 8.0; var q := Vector3(cos(a), 0, sin(a)) * 10.2; var b := Basis.looking_at(-q.normalized(), Vector3.UP)
		if k % 2:
			for y in 4: g.pinta(Color("12151f") if y % 2 else Color("1b1f2c")); g.cone(q + Vector3.UP * (y * .42 - .25), q + Vector3.UP * (y * .42 + .15), .55, .55, 14, true)
		else:
			g.pinta(Color("d23145")); g.caixa(q + Vector3.UP * .45, Vector3(2.0, 1.4, .9), b)
			g.pinta(Color("e9edf5")); g.caixa(q + Vector3.UP * 1.2, Vector3(2.1, .1, 1.0), b)
			for y in 3: g.pinta(Color("8f1c2e")); g.caixa(q + b * Vector3(0, .05 + y * .42, -.46), Vector3(1.8, .05, .03), b)
	var lu := Malha.new(); var cg := Malha.new(); var cl := Malha.new(); call(["_madeira", "_tijolo", "_equipe", "_vidro", "_luzes", "_salao"][liga], cg, cl)
	# cenário em escala menor para caber na faixa livre entre as etiquetas
	var cena := Node3D.new(); cena.scale = Vector3.ONE * .6; cena.position = Vector3(0, -.1, -4.5); add_child(cena); cena.add_child(cg.no(vc))
	add_child(g.no(vc))
	for r in [[4.12, .05], [6.4, .035], [2.9, .03]]:
		for k in 64:
			var a0 := TAU * k / 64.0; var a1 := TAU * (k + .82) / 64.0; var y := -.03 if r[0] < 5 else -.24
			if r[0] < 3: y = .0
			lu.quad(Vector3(cos(a0) * (r[0] - r[1]), y, sin(a0) * (r[0] - r[1])), Vector3(cos(a0) * (r[0] + r[1]), y, sin(a0) * (r[0] + r[1])), Vector3(cos(a1) * (r[0] + r[1]), y, sin(a1) * (r[0] + r[1])), Vector3(cos(a1) * (r[0] - r[1]), y, sin(a1) * (r[0] - r[1])), true)
	for k in 24:
		var a := TAU * k / 24.0; var q := Vector3(cos(a), 0, sin(a)) * 12.7
		if liga < 2: continue
		if k % 3 == 0 and k not in [15, 18, 21]: lu.caixa(q + Vector3.UP * 3.4, Vector3(.12, 6.5, .1), Basis.looking_at(-q.normalized(), Vector3.UP))
		lu.caixa(q + Vector3.UP * 6.9, Vector3(3.2, .10, .1), Basis.looking_at(-q.normalized(), Vector3.UP))
	var ml := StandardMaterial3D.new(); ml.albedo_color = lz; ml.emission_enabled = true; ml.emission = lz; ml.emission_energy_multiplier = .5
	if not lu.v.is_empty(): add_child(lu.no(ml, false))
	if not cl.v.is_empty(): cena.add_child(cl.no(ml, false))
	base = Node3D.new(); add_child(base)
	carro = Carro3D.new(); base.add_child(carro); carro.do_jogador(); carro.mat.set_shader_parameter("realce", .1); carro.pneu(Color("f3f5fa"))
	cam = Camera3D.new(); cam.fov = 62; add_child(cam); cam.position = Vector3(0, 4.2, 10.6); cam.look_at(Vector3(0, -2.75, 0)); cam.make_current()

# ---------- cenário do fundo, por liga (a câmera olha para -Z) ----------
func _bancada(g: Malha, x: float, z: float, w: float, cor: Color, topo_: Color) -> void:
	g.pinta(cor); g.caixa(Vector3(x, .45, z), Vector3(w, 1.5, 1.1)); g.pinta(topo_); g.caixa(Vector3(x, 1.26, z), Vector3(w + .2, .14, 1.3)); g.pinta(cor.darkened(.3)); for i in 3: g.caixa(Vector3(x - w / 3 + i * w / 3, .5, z + .57), Vector3(w / 3 - .15, 1.1, .05))
func _tv(g: Malha, lu: Malha, x: float, y: float, z: float, w: float, h: float) -> void:
	g.pinta(Color("14101f")); g.caixa(Vector3(x, y, z), Vector3(w, h, .2)); g.pinta(Color("22305a")); g.caixa(Vector3(x, y, z + .11), Vector3(w - .25, h - .25, .02))
	var ant := Vector3.ZERO
	for i in 9:
		var q := Vector3(x - w * .4 + i * w * .1, y + sin(i * 1.7) * h * .24, z + .16)
		if i > 0: lu.tubo([ant, q], .045, 4)
		ant = q
func _taca(g: Malha, p: Vector3, s: float, c: Color) -> void:
	g.pinta(Color("1a0f2e")); g.caixa(p + Vector3(0, .1, 0) * s, Vector3(.6, .2, .6) * s); g.pinta(c); g.cone(p + Vector3(0, .2, 0) * s, p + Vector3(0, .6, 0) * s, .1 * s, .1 * s, 8); g.cone(p + Vector3(0, .6, 0) * s, p + Vector3(0, 1.3, 0) * s, .16 * s, .45 * s, 14, true)
	for l in [-1, 1]: g.tubo([p + Vector3(l * .4, 1.15, 0) * s, p + Vector3(l * .66, 1.0, 0) * s, p + Vector3(l * .28, .72, 0) * s], .05 * s, 5)
func _madeira(g: Malha, lu: Malha) -> void: # tábuas, bancada do pai, quadro de ferramentas, janela e varal de lâmpadas
	for i in 26: g.pinta([Color("b5733f"), Color("a4643a"), Color("bb7c47")][i % 3]); g.caixa(Vector3(-13 + i * 1.04, 3.6, -11.6), Vector3(.98, 8.4, .2))
	g.pinta(Color("7a4a2a")); for y in [1.9, 6.6]: g.caixa(Vector3(0, y, -11.45), Vector3(27, .35, .15))
	_bancada(g, -4.6, -10.4, 5.2, Color("8a5430"), Color("e8c48c")); g.pinta(Color("e8d9b8")); g.caixa(Vector3(-4.6, 3.6, -11.3), Vector3(4.8, 2.5, .12))
	for i in 6: g.pinta([Color("d23145"), Color("2f7bff"), Color("4a4460")][i % 3]); g.caixa(Vector3(-6.5 + i * .76, 3.75, -11.2), Vector3(.16, 1.3 - (i % 3) * .25, .1)); g.caixa(Vector3(-6.5 + i * .76, 4.35, -11.2), Vector3(.42, .3, .12))
	g.pinta(Color("fff6e6")); g.caixa(Vector3(3.6, 4.1, -11.35), Vector3(3.6, 3.0, .15)); g.pinta(Color("7fd4ff")); for x in [-.8, .8]: for y in [-.65, .65]: g.caixa(Vector3(3.6 + x, 4.1 + y, -11.25), Vector3(1.45, 1.15, .1))
	for i in 3: g.pinta(Color("1b1a26")); g.cone(Vector3(3.0 + i * 1.5, -.2, -10.3), Vector3(3.0 + i * 1.5, .3, -10.3), .7, .7, 14, true); g.cone(Vector3(3.7 + i * .5, .32, -10.3), Vector3(3.7 + i * .5, .8, -10.3), .7, .7, 14, true)
	g.pinta(Color("2b2240")); var fio := []; for i in 13: var x := -9.0 + i * 1.5; var y := 6.3 - absf(sin(i * PI / 4)) * .7; fio.append(Vector3(x, y, -9.8)); lu.esfera(Vector3(x, y - .25, -9.8), Vector3(.17, .22, .17), 8, 6)
	g.tubo(fio, .03, 4)
func _tijolo(g: Malha, lu: Malha) -> void: # parede de tijolo, estante de pneus e faixa da prefeitura
	for y in 13: for i in 15:
		g.pinta([Color("9fb0d4"), Color("8ea1c9"), Color("a9b9da")][(i * 7 + y * 3) % 3]); g.caixa(Vector3(-13.5 + i * 1.9 + (y % 2) * .95, .1 + y * .62, -11.6), Vector3(1.8, .54, .2))
	g.pinta(Color("ff8a3a")); g.caixa(Vector3(0, 5.2, -11.4), Vector3(9.5, 1.3, .1)); g.pinta(Color("fff6e6")); for i in 12: if i % 2: g.caixa(Vector3(-4.4 + i * .8, 5.2, -11.3), Vector3(.78, .62, .06))
	for i in 12: if i % 2 == 0: g.caixa(Vector3(-4.4 + i * .8, 4.88 + .0, -11.3), Vector3(.78, .04, .06))
	g.pinta(Color("3b4766")); for x in [2.6, 8.0]: g.caixa(Vector3(x, 1.9, -10.6), Vector3(.18, 4.2, 1.2))
	for y in [.7, 2.3, 3.9]:
		g.pinta(Color("3b4766")); g.caixa(Vector3(5.3, y - .62, -10.6), Vector3(5.4, .12, 1.2)); for i in 4: g.pinta(Color("1b1a26")); g.cone(Vector3(3.3 + i * 1.32, y, -11.0), Vector3(3.3 + i * 1.32, y, -10.2), .58, .58, 14, true); g.pinta([Color("ff4b4b"), Color("fff6e6"), Color("3aa8ff")][int(y) % 3]); g.cone(Vector3(3.3 + i * 1.32, y, -10.2), Vector3(3.3 + i * 1.32, y, -10.17), .3, .3, 12, true)
	_bancada(g, -4.8, -10.4, 4.6, Color("d2553a"), Color("e9edf5")); g.pinta(Color("ffc21a")); g.cone(Vector3(-3.4, 1.35, -10.4), Vector3(-3.4, 2.3, -10.4), .34, .34, 12, true)
	for x in [-6.0, 0.0, 6.0]: g.pinta(Color("3b4766")); g.caixa(Vector3(x, 7.3, -9.6), Vector3(3.0, .25, .7)); lu.caixa(Vector3(x, 7.12, -9.6), Vector3(2.7, .1, .4))
func _equipe(g: Malha, lu: Malha) -> void: # armários da equipe e telemetria
	var c: Color = Jogo.pintura().c1
	for i in 5: g.pinta(c if i % 2 else c.darkened(.18)); g.caixa(Vector3(-9.2 + i * 1.3, 1.9, -11.2), Vector3(1.2, 4.2, .9)); g.pinta(Color("fff6e6")); g.caixa(Vector3(-9.2 + i * 1.3, 2.9, -10.72), Vector3(.7, .1, .05)); g.caixa(Vector3(-8.8 + i * 1.3, 1.9, -10.72), Vector3(.08, .6, .06))
	_bancada(g, 4.6, -10.6, 6.0, Color("2b2240"), Color("fff6e6")); _tv(g, lu, 3.0, 2.7, -10.9, 2.7, 1.7); _tv(g, lu, 6.0, 2.7, -10.9, 2.7, 1.7)
	g.pinta(Color("d23145")); g.caixa(Vector3(-1.2, .55, -10.2), Vector3(1.8, 1.5, 1.0)); g.pinta(Color("fff6e6")); for y in 3: g.caixa(Vector3(-1.2, .15 + y * .42, -9.68), Vector3(1.3, .07, .05))
func _vidro(g: Malha, lu: Malha) -> void: # vidraça, motores em pedestal e muro de telas
	for i in 9: g.pinta(Color("5fb8e6") if i % 2 else Color("4aa3d6")); g.caixa(Vector3(-12 + i * 3.0, 3.6, -11.6), Vector3(2.8, 7.6, .15)); g.pinta(Color("e4f6ff")); g.caixa(Vector3(-12.6 + i * 3.0, 4.6, -11.5), Vector3(.25, 4.6, .05), Basis(Vector3.BACK, -.35)); g.pinta(Color("0e2f4a")); g.caixa(Vector3(-10.5 + i * 3.0, 3.6, -11.4), Vector3(.2, 8, .3))
	for x in [-6.4, -3.4]:
		g.pinta(Color("dff3f7")); g.cone(Vector3(x, -.25, -9.8), Vector3(x, .9, -9.8), .9, .75, 18, true); g.pinta(Color("d23145")); g.caixa(Vector3(x, 1.4, -9.8), Vector3(1.0, .7, .8)); g.pinta(Color("8d96aa")); for i in 4: g.cone(Vector3(x - .36 + i * .24, 1.75, -9.8), Vector3(x - .36 + i * .24, 2.15, -9.65), .09, .12, 8, true)
		for k in 20: var a := TAU * k / 20; lu.caixa(Vector3(x + cos(a) * .86, .5, -9.8 + sin(a) * .86), Vector3(.2, .07, .07), Basis(Vector3.UP, -a + PI / 2))
	for i in 3: for y in 2: _tv(g, lu, 3.0 + i * 2.5, 2.2 + y * 1.7, -10.8, 2.35, 1.55)
	g.pinta(Color("0e2f4a")); g.caixa(Vector3(5.5, .6, -10.4), Vector3(7.6, 1.5, .9))
func _luzes(g: Malha, lu: Malha) -> void: # arcos de luz e telão
	for i in 3:
		var r := 6.4 + i * 1.7; var ar := []; for k in 25: ar.append(Vector3(cos(PI * k / 24) * r, sin(PI * k / 24) * (r * .92) - .3, -11.2 + i * .5))
		lu.tubo(ar, .13, 6)
	_tv(g, lu, 0, 3.0, -11.3, 6.6, 3.4); g.pinta(Color("1d1a78")); g.caixa(Vector3(0, .5, -11.0), Vector3(7.4, 1.6, .9))
	for l in [-1, 1]:
		g.pinta(Color("e4e6ff")); g.caixa(Vector3(l * 5.4, .9, -10.0), Vector3(1.6, 2.4, 1.2)); g.pinta(Color("17d4c2")); g.esfera(Vector3(l * 5.4, 2.7, -10.0), Vector3(.62, .6, .62), 14, 10); g.pinta(Color("14101f")); g.esfera(Vector3(l * 5.4, 2.72, -9.72), Vector3(.5, .26, .42), 12, 8)
		lu.caixa(Vector3(l * 5.4, 1.9, -9.38), Vector3(1.4, .08, .05))
func _salao(g: Malha, lu: Malha) -> void: # colunas, estandartes e a parede de taças
	for x in [-10.0, -5.6, 5.6, 10.0]:
		g.pinta(Color("f6e2b4")); g.cone(Vector3(x, .3, -10.4), Vector3(x, 7.2, -10.4), .62, .52, 16); g.pinta(Color("e0a92e")); g.caixa(Vector3(x, 0, -10.4), Vector3(1.7, .8, 1.7)); g.caixa(Vector3(x, 7.4, -10.4), Vector3(1.7, .6, 1.7)); g.cone(Vector3(x, .4, -10.4), Vector3(x, .75, -10.4), .85, .7, 16)
	for l in [-1, 1]:
		var x: float = l * 7.8; g.pinta(Color("e0357a")); g.caixa(Vector3(x, 4.4, -11.2), Vector3(2.4, 5.0, .12)); g.quad(Vector3(x - 1.2, 1.9, -11.14), Vector3(x + 1.2, 1.9, -11.14), Vector3(x, .9, -11.14), Vector3(x, .9, -11.14), true); g.pinta(Color("ffc83a")); g.cone(Vector3(x, 4.7, -11.12), Vector3(x, 4.7, -11.06), .8, .8, 22, true); g.pinta(Color("e0357a")); g.cone(Vector3(x, 4.7, -11.06), Vector3(x, 4.7, -11.02), .5, .5, 22, true)
	for i in 3:
		var y := .4 + i * 1.75; g.pinta(Color("7a3fb0")); g.caixa(Vector3(0, y, -11.0), Vector3(8.6, .22, 1.1)); lu.caixa(Vector3(0, y - .13, -10.46), Vector3(8.4, .06, .05)); for k in 5: _taca(g, Vector3(-3.4 + k * 1.7, y + .1, -10.9), 1.0 if (i + k) % 2 else 1.18, [Color("ffc21a"), Color("ffd968"), Color("d9e2f4")][(i + k) % 3])
	g.pinta(Color("a01648")); g.caixa(Vector3(0, -.235, -5.4), Vector3(5.2, .03, 11.0))

func _process(dt: float) -> void:
	if not _toque:
		_vel = lerpf(_vel, 0.0, dt * 1.5); ang += _vel * dt; _quieto += dt
		if _quieto > 3.0: _bal += dt; ang = lerp_angle(ang, PI + sin(_bal * .5 - .9) * .36, 1.0 - exp(-1.3 * dt))   # balança de frente, sem sumir atrás das fichas
	else: _quieto = 0.0
	var q := ""if _foco == "" else _foco
	if q != "": var a: Vector3 = ANCORA[q]; ang = lerp_angle(ang, atan2(-a.x, a.z) + .55 + sin(Time.get_ticks_msec() * .0007) * .25, minf(1.0, dt * 4.0)); _vel = 0.0
	_zoom = move_toward(_zoom, 1.0 if q != "" else 0.0, dt * 2.2); var z := smoothstep(0.0, 1.0, _zoom); cam.position = Vector3(0, 4.2, 10.6).lerp(Vector3(0, 3.05, 7.6), z)
	base.rotation.y = ang

var _quieto := 9.0; var _bal := 0.0
var _foco := ""; var _zoom := 0.0
## Mostra a peça no carro sem equipar; vazio volta ao normal.
func provar(p := {}) -> void: _foco = p.get("slot", ""); carro.do_jogador(p)
func arrastar(dx: float) -> void:
	ang += dx * .008; _vel = dx * .3
func segurar(on: bool) -> void: _toque = on
func atualizar() -> void: carro.do_jogador()
func ponto(slot: String) -> Vector2: return cam.unproject_position(carro.global_transform * ANCORA[slot])
