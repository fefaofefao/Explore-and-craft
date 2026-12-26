class_name Oficina
extends Node3D
## Garagem 3D: plataforma giratória, luzes e o carro do jogador.
var cam: Camera3D
var carro: Carro3D
var base: Node3D
var ang := 2.45
var _toque := false
var _vel := 0.25
const ANCORA := {"motor": Vector3(0, 1.05, .7), "asa_t": Vector3(.55, 1.05, 2.05), "asa_d": Vector3(-.8, .25, -2.5), "pneus": Vector3(-.9, .55, -1.62), "carro": Vector3(.72, .6, .1)}

func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR; env.background_color = Color("12a99c")
	var sk := Sky.new(); var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("dfe8ff"); sm.sky_horizon_color = Color("17d4c2"); sm.ground_bottom_color = Color("0a5a58"); sm.ground_horizon_color = Color("0f8f88"); sm.sky_curve = .5
	sk.sky_material = sm; env.sky = sk; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("ffffff"); env.ambient_light_energy = .42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC; env.tonemap_white = 2.2; env.tonemap_exposure = .72; env.adjustment_enabled = true; env.adjustment_contrast = 1.08; env.adjustment_saturation = 1.1; env.glow_enabled = false; env.glow_intensity = .6; env.glow_hdr_threshold = 1.0
	env.fog_enabled = true; env.fog_light_color = Color("12a99c"); env.fog_density = .010
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-58, 35, 0); l.light_energy = .8; l.shadow_enabled = true; l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; l.directional_shadow_max_distance = 25; add_child(l)
	var l2 := OmniLight3D.new(); l2.position = Vector3(-5, 2.5, 4); l2.light_color = Color("ff8fc0"); l2.light_energy = .6; l2.omni_range = 14; add_child(l2)
	var l3 := OmniLight3D.new(); l3.position = Vector3(5, 2, -3); l3.light_color = Color("d8ff3e"); l3.light_energy = .4; l3.omni_range = 12; add_child(l3)
	var vc := StandardMaterial3D.new(); vc.vertex_color_use_as_albedo = true; vc.vertex_color_is_srgb = true; vc.roughness = 1.0; vc.metallic = 0.0; vc.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON; vc.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	var g := Malha.new()
	g.pinta(Color("0a6f6c")); g.caixa(Vector3(0, -.3, 0), Vector3(60, .1, 60))
	g.pinta(Color("1a0f2e")); g.cone(Vector3(0, -.25, 0), Vector3(0, -.04, 0), 4.3, 4.1, 64, true)
	g.pinta(Color("e6d6c0")); g.cone(Vector3(0, -.04, 0), Vector3(0, -.01, 0), 3.8, 3.8, 64, true)
	# paredes com painéis
	for k in 24:
		var a := TAU * k / 24.0; var q := Vector3(cos(a), 0, sin(a)) * 13.0
		g.pinta(Color("0f9f94") if k % 2 else Color("0c8c84")); g.caixa(q + Vector3.UP * 4, Vector3(3.3, 9, .4), Basis.looking_at(-q.normalized(), Vector3.UP))
	# bancadas, pneus empilhados e caixas de ferramenta
	for k in 8:
		var a := TAU * (k + .5) / 8.0; var q := Vector3(cos(a), 0, sin(a)) * 10.2; var b := Basis.looking_at(-q.normalized(), Vector3.UP)
		if k % 2:
			for y in 4: g.pinta(Color("12151f") if y % 2 else Color("1b1f2c")); g.cone(q + Vector3.UP * (y * .42 - .25), q + Vector3.UP * (y * .42 + .15), .55, .55, 14, true)
		else:
			g.pinta(Color("d23145")); g.caixa(q + Vector3.UP * .45, Vector3(2.0, 1.4, .9), b)
			g.pinta(Color("e9edf5")); g.caixa(q + Vector3.UP * 1.2, Vector3(2.1, .1, 1.0), b)
			for y in 3: g.pinta(Color("8f1c2e")); g.caixa(q + b * Vector3(0, .05 + y * .42, -.46), Vector3(1.8, .05, .03), b)
	add_child(g.no(vc))
	var lu := Malha.new()
	for r in [[4.12, .05], [6.4, .035], [2.9, .03]]:
		for k in 64:
			var a0 := TAU * k / 64.0; var a1 := TAU * (k + .82) / 64.0; var y := -.03 if r[0] < 5 else -.24
			if r[0] < 3: y = .0
			lu.quad(Vector3(cos(a0) * (r[0] - r[1]), y, sin(a0) * (r[0] - r[1])), Vector3(cos(a0) * (r[0] + r[1]), y, sin(a0) * (r[0] + r[1])), Vector3(cos(a1) * (r[0] + r[1]), y, sin(a1) * (r[0] + r[1])), Vector3(cos(a1) * (r[0] - r[1]), y, sin(a1) * (r[0] - r[1])), true)
	for k in 24:
		var a := TAU * k / 24.0; var q := Vector3(cos(a), 0, sin(a)) * 12.7
		if k % 3 == 0: lu.caixa(q + Vector3.UP * 3.4, Vector3(.12, 6.5, .1), Basis.looking_at(-q.normalized(), Vector3.UP))
		lu.caixa(q + Vector3.UP * 6.9, Vector3(3.2, .10, .1), Basis.looking_at(-q.normalized(), Vector3.UP))
	var ml := StandardMaterial3D.new(); ml.albedo_color = Color("c8ff2e"); ml.emission_enabled = true; ml.emission = Color("c8ff2e"); ml.emission_energy_multiplier = .5
	add_child(lu.no(ml, false))
	base = Node3D.new(); add_child(base)
	carro = Carro3D.new(); base.add_child(carro); carro.do_jogador(); carro.mat.set_shader_parameter("realce", .1); carro.pneu(Color("f3f5fa"))
	cam = Camera3D.new(); cam.fov = 62; add_child(cam); cam.position = Vector3(0, 4.2, 10.6); cam.look_at(Vector3(0, -2.75, 0)); cam.make_current()

func _process(dt: float) -> void:
	if not _toque:
		_vel = lerpf(_vel, .18, dt * 1.5)
		ang += _vel * dt
	var q := ""if _foco == "" else _foco
	if q != "": var a: Vector3 = ANCORA[q]; ang = lerp_angle(ang, atan2(-a.x, a.z) + .55 + sin(Time.get_ticks_msec() * .0007) * .25, minf(1.0, dt * 4.0)); _vel = 0.0
	_zoom = move_toward(_zoom, 1.0 if q != "" else 0.0, dt * 2.2); var z := smoothstep(0.0, 1.0, _zoom); cam.position = Vector3(0, 4.2, 10.6).lerp(Vector3(0, 3.05, 7.6), z)
	base.rotation.y = ang

var _foco := ""; var _zoom := 0.0
## Mostra a peça no carro sem equipar; vazio volta ao normal.
func provar(p := {}) -> void: _foco = p.get("slot", ""); carro.do_jogador(p)
func arrastar(dx: float) -> void:
	ang += dx * .008; _vel = dx * .3
func segurar(on: bool) -> void: _toque = on
func atualizar() -> void: carro.do_jogador()
func ponto(slot: String) -> Vector2: return cam.unproject_position(carro.global_transform * ANCORA[slot])
