class_name Corrida3D
extends Node3D
## Liga a simulação ao mundo 3D: carros, câmera, efeitos e som do motor.

signal terminou_filme
signal terminou_replay
var sim: Corrida
var mundo: Mundo
var carros: Array[Carro3D] = []
var cam: Camera3D
var escala := 1.0          # velocidade do tempo pedida pelo HUD (câmera lenta, 2x)
var _esc := 1.0
var pausado := false
var tremor := 0.0
var modo_cam := "largada"   # largada | perseguir | escolha | podio
var _cam_t := 0.0
var _fov := 72.0
var _olho := Vector3.ZERO
var _alvo := Vector3.ZERO
var filme: Array[Dictionary] = []
var _filme_t := 0.0
var _escudos := {}
var _chamas := {}
var _spray := {}
var _fumaca := {}
var _chuva: CPUParticles3D
var _manchas := {}
var _giro := {}
var _camd := 0.0
var _cams := 0.0
var _canta := 0.0
static var _tex: GradientTexture2D

func montar(s: Corrida) -> void:
	sim = s; Som.grau_motor = Jogo.d.equip.motor.g if Jogo.d.equip.has("motor") else 1
	mundo = Mundo.new()
	add_child(mundo)
	mundo.montar(sim.pista)
	mundo.clima(sim.chuva)
	cam = Camera3D.new()
	cam.far = 2600.0; cam.near = 0.15; cam.fov = _fov
	add_child(cam); cam.make_current()
	for c in sim.carros:
		var v := Carro3D.new()
		mundo.add_child(v)
		if c.jogador: v.do_jogador()
		else:
			v.cores(c.cor, c.cor2, c.cor2, 1 + (hash(c.nome) % 5))
			var g := clampi(int(c.nota / 6.0) + 1, 1, 9)
			v.rival(); v.formato(g, g); v.numero(10 + hash(c.nome) % 89)
		v.pneu(Dados.COMPOSTOS[c.composto].cor)
		v.noite(mundo._noite() != 0)
		carros.append(v)
		_giro[c.id] = 0.0
		_adornos(c, v)
	_chuva = _part(260, 0.7, 0.0)
	_chuva.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_chuva.emission_box_extents = Vector3(9, 1, 8)
	_chuva.direction = Vector3(0, -1, 0.25); _chuva.spread = 2.0
	_chuva.initial_velocity_min = 24.0; _chuva.initial_velocity_max = 30.0; _chuva.gravity = Vector3.ZERO
	var q := QuadMesh.new(); q.size = Vector2(0.022, 0.75)
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.85, 0.92, 1.0, 0.38); m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y; m.disable_fog = true
	q.material = m; _chuva.mesh = q; _chuva.local_coords = true; _chuva.emitting = false
	mundo.add_child(_chuva)
	_posicionar(0.0)
	_camera(0.016, true)
	_aquecer()

## Fantasma e safety car nascem na carga e são desenhados com a tela ainda escura: se surgissem no meio da
## corrida, o celular pararia para montar as malhas e compilar os shaders deles.
var _quente := 0
func _aquecer() -> void:
	if Jogo.d.fantasma: fant = Carro3D.new(); mundo.add_child(fant); fant.fantasma(); fant.some(.12)
	if sim.sc_volta > 0: _faz_safety()
	var n := 0
	for q in [fant, _sc3]: if q: q.position = cam.global_position - cam.global_basis.z * (14.0 + n * 6.0); n += 1
	_quente = 3

static func fofo() -> GradientTexture2D:
	if _tex == null:
		_tex = GradientTexture2D.new()
		var g := Gradient.new(); g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)]); g.offsets = PackedFloat32Array([0.1, 1.0])
		_tex.gradient = g; _tex.fill = GradientTexture2D.FILL_RADIAL; _tex.fill_from = Vector2(0.5, 0.5); _tex.fill_to = Vector2(0.5, 0.0); _tex.width = 64; _tex.height = 64
	return _tex

func _part(n: int, vida: float, tam: float, cor := Color.WHITE, aditivo := false) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = n; p.lifetime = vida; p.local_coords = false; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if tam > 0.0:
		var q := QuadMesh.new(); q.size = Vector2(tam, tam)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.vertex_color_use_as_albedo = true; m.albedo_texture = fofo()
		m.billboard_keep_scale = true
		if aditivo: m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		q.material = m; p.mesh = q; p.color = cor
		var g := Gradient.new(); g.colors = PackedColorArray([Color(1, 1, 1, 0.9), Color(1, 1, 1, 0)]); p.color_ramp = g
	return p

func _adornos(c: Corrida.Carro, v: Carro3D) -> void:
	var b := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 20; sm.rings = 10; b.mesh = sm
	var m := ShaderMaterial.new(); m.shader = preload("res://assets/shaders/bolha.gdshader"); b.material_override = m
	b.scale = Vector3(1.7, 1.25, 3.3); b.position = Vector3(0, .5, -.2); b.visible = false; v.add_child(b); _escudos[c.id] = b
	var ch := MeshInstance3D.new(); var g := Malha.new()
	var ini := 0
	for k in 9:
		var a := TAU * k / 8.0
		g.ver(Vector3(cos(a) * .17, sin(a) * .17, 0), Vector3.UP, Vector2(k / 8.0, 0)); g.ver(Vector3(0, 0, 2.0), Vector3.UP, Vector2(k / 8.0, 1))
	for k in 8: g.ix.append_array([ini + k * 2, ini + k * 2 + 1, ini + k * 2 + 2])
	var mc := ShaderMaterial.new(); mc.shader = preload("res://assets/shaders/chama.gdshader")
	ch.mesh = g.mesh(mc); ch.position = Vector3(0, .47, 2.15); ch.visible = false; v.add_child(ch); _chamas[c.id] = ch
	var sp := _part(16, 0.45, 0.9, Color(0.85, 0.91, 1.0, 0.20))
	sp.direction = Vector3(0, .6, 1); sp.spread = 22; sp.initial_velocity_min = 3; sp.initial_velocity_max = 7; sp.gravity = Vector3(0, -3, 0); sp.scale_amount_min = .6; sp.scale_amount_max = 1.5
	sp.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; sp.emission_box_extents = Vector3(.8, .1, .1); sp.position = Vector3(0, .25, 1.9); sp.emitting = false; v.add_child(sp); _spray[c.id] = sp
	var fu := _part(16, 0.6, 0.8, Color(0.9, 0.92, 0.96, 0.28))
	fu.direction = Vector3(0, 1, .4); fu.spread = 50; fu.initial_velocity_min = .5; fu.initial_velocity_max = 2.2; fu.gravity = Vector3(0, .6, 0); fu.scale_amount_min = .5; fu.scale_amount_max = 1.7
	fu.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; fu.emission_box_extents = Vector3(.9, .1, 1.4); fu.position = Vector3(0, .2, .4); fu.emitting = false; v.add_child(fu); _fumaca[c.id] = fu

# ---------- laço ----------
func _process(dt: float) -> void:
	if sim == null: return
	dt = minf(dt, 0.05)
	_cam_t += dt
	if not _rep.is_empty():
		_rodar_replay(dt); return
	if not filme.is_empty():
		_rodar_filme(dt)
	elif not pausado:
		_esc = move_toward(_esc, escala, dt * 5.0)
		var d := dt * _esc
		var n := maxi(1, int(ceilf(d / 0.0185)))
		Diario.marca = "simulação"
		for i in n:
			sim.passo(d / n)
			if not sim.oferta.is_empty(): break
		_posicionar(d)
	else:
		_posicionar(0.0)
	mundo.clima(sim.chuva)
	if filme.is_empty(): _camera(dt)
	if _quente > 0: _quente -= 1
	else: _ver_fantasma(dt); _ver_safety(dt)
	Diario.marca = "quadro"
	_chuva.emitting = sim.chuva > 0.12
	_chuva.global_position = cam.global_position - cam.global_basis.z * 14.0 + Vector3.UP * 8.0
	var eu := sim.eu
	_sons(dt)

func _sons(dt: float) -> void:
	var eu := sim.eu; var fim := modo_cam == "podio"; var vol := 0.0 if fim else (0.45 if pausado else 1.0)
	Som.motor(eu.v + (6.0 if eu.boost_t > 0.0 else 0.0), vol, dt, .22 * absf(sin(_cam_t * 2.2)) if not sim.largou else 0.0)
	var perto: Corrida.Carro = null; var gap := 60.0; var disputa := false
	for c in sim.carros:
		if c.jogador or c.box_fase != 0: continue
		var g := c.s - eu.s
		if absf(g) < 13.0: disputa = true
		if absf(g) < absf(gap): gap = g; perto = c
	Som.rival(0.0 if perto == null or fim or not sim.largou else vol * (1.0 - absf(gap) / 60.0), perto.v if perto else 0.0, (eu.v - perto.v) * signf(gap) if perto else 0.0, (perto.d - eu.d) / 7.0 if perto else 0.0)
	var pi := sim.pista; var ate: float = absf(fposmod(eu.s + pi.L * .5, pi.L) - pi.L * .5)
	Som.multidao(.9 if fim else clampf(1.0 - ate / 190.0, 0.0, 1.0) * (.55 if pausado else .85))
	var canta := 0.0
	if not pausado and not fim and sim.largou and eu.box_fase == 0:
		canta = clampf((absf(pi.curva_em(eu.s)) * eu.v * eu.v - 24.0) / 22.0, 0.0, .8) * (1.0 - sim.chuva * .8)
		if eu.freando and eu.v > 45.0: canta = maxf(canta, .45 * (1.0 - sim.chuva * .8))
		if eu.roda_t > 0.0: canta = 1.0
	_canta = move_toward(_canta, canta, dt * 6.0); Som.pneu(_canta)
	Som.chuva(sim.chuva); Som.ambiente(sim.pista.info.tema, (1.0 if fim else clampf(1.0 - eu.v / 70.0, .28, 1.0)) * (1.0 - sim.chuva * .6))
	var volta := int(maxf(eu.s, 0.0) / pi.L)
	Som.tensao(.12 + (.42 if disputa else 0.0) + (.30 if volta >= sim.voltas - 1 else 0.0) + (.18 if eu.boost_t > 0.0 else 0.0) + (.35 if eu.s < 260.0 else 0.0), dt)
	Som.abafar(pausado and not fim, dt)

func _posicionar(dt: float) -> void:
	for i in carros.size():
		var c := sim.carros[i]; var v := carros[i]
		var gap := sim.eu.s - c.s   # quem está debaixo da câmera some para não tapar a tela
		v.visible = not (modo_cam in ["perseguir", "escolha"] and gap > 5.6 and gap < 13.0)
		_por(c, v, c.s, c.d, c.vd, dt)
		var molhado := sim.chuva > 0.3 and c.v > 20.0
		if _spray[c.id].emitting != molhado: _spray[c.id].emitting = molhado
		var fum := (c.roda_t > 0.0 or (c.lento_t > 0.3 and c.v > 15.0) or (c.freando and c.v > 62.0 and sim.chuva < 0.3)) and not pausado
		if _fumaca[c.id].emitting != fum: _fumaca[c.id].emitting = fum
		var es: MeshInstance3D = _escudos[c.id]
		es.visible = c.escudo_t > 0.0
		var ch: MeshInstance3D = _chamas[c.id]
		ch.visible = c.boost_t > 0.0 or (c.modo == 2 and c.fim < 0.0 and c.v > 20.0)
		if ch.visible:
			var f := clampf(c.boost_f * 5.0, 0.5, 2.0) if c.boost_t > 0.0 else 0.38
			ch.scale = Vector3(1.0 + f * .5, 1.0 + f * .5, f) if c.boost_t > 0.0 else Vector3(.5, .5, .32)
			ch.mesh.surface_get_material(0).set_shader_parameter("cor", Color("4fc3ff") if c.boost_t > 0.0 else Color("ff8a2a"))
		if c.lento_t > 0.0: v.brilho(Color("c46bff"), 0.7 * minf(1.0, c.lento_t * 2.0))
		elif c.boost_t > 0.0: v.brilho(Color("7fd8ff"), 0.45 * minf(1.0, c.boost_t * 2.0))
		else: v.brilho(Color.WHITE, 0.0)
	# óleo
	var vivas := {}
	for m in sim.manchas:
		vivas[m.id] = true
		if not _manchas.has(m.id):
			var q := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 1.5; cy.bottom_radius = 1.6; cy.height = .02; cy.radial_segments = 14; q.mesh = cy
			var mt := StandardMaterial3D.new(); mt.albedo_color = Color("120f22"); mt.roughness = 0.04; mt.metallic = 0.7; q.material_override = mt
			q.position = sim.pista.ponto(m.s, m.d) + Vector3.UP * .03; q.scale = Vector3(1, 1, 1.3); mundo.add_child(q); _manchas[m.id] = q
	for m in _manchas.keys():
		if not vivas.has(m):
			_manchas[m].queue_free(); _manchas.erase(m)

func _por(c: Corrida.Carro, v: Carro3D, s: float, d: float, vd: float, dt: float) -> void:
	var pi := sim.pista
	var fr := pi.frente(s)
	var k := pi.curva_em(s)
	var yaw := atan2(vd, maxf(c.v, 12.0)) * 1.3
	if c.roda_t > 0.0: _giro[c.id] += dt * 11.0
	else: _giro[c.id] = lerp_angle(_giro[c.id], 0.0, minf(1.0, dt * 7.0))
	v.position = pi.ponto(s, d) + Vector3.UP * (0.015 if absf(d) < 8 else 0.03)
	v.basis = Basis.looking_at(fr, Vector3.UP) * Basis(Vector3.UP, -yaw + _giro[c.id])
	if dt > 0.0: v.animar(dt, c.v, -clampf(k * 9.0 + yaw * 0.8, -0.45, 0.45), clampf(k * c.v * c.v * 0.0009, -0.06, 0.06), 0.02 if c.freando else (-0.012 if c.boost_t > 0 else 0.0))
	if not c.jogador and cam: v.leve(cam.global_position.distance_to(v.global_position))
	v.mat.set_shader_parameter("freio", 1.0 if c.freando or c.box_fase == 1 else 0.0)

# ---------- volta fantasma e safety car ----------
var fant: Carro3D
func _ver_fantasma(dt: float) -> void:
	var x := sim.fantasma_em() if Jogo.d.fantasma and filme.is_empty() and modo_cam in ["perseguir", "escolha"] else Vector2(INF, 0)
	var gap := sim.eu.s - x.x
	var ve := x.x < INF and absf(gap) < 170.0 and not (gap > 5.2 and gap < 13.0)
	if fant == null:
		if not ve: return
		fant = Carro3D.new(); mundo.add_child(fant); fant.fantasma()
	fant.visible = ve
	if not ve: return
	var fr := sim.pista.frente(x.x); fant.position = sim.pista.ponto(x.x, x.y) + Vector3.UP * .04; fant.basis = Basis.looking_at(fr, Vector3.UP)
	fant.animar(0.0 if pausado else dt, 60.0, 0.0); fant.some(clampf((absf(gap) - 1.5) / 7.0, .12, 1.0) * clampf((170.0 - absf(gap)) / 40.0, 0.0, 1.0))
var _sc3: Node3D; var _sc_luz: Array[StandardMaterial3D] = []
func _ver_safety(dt: float) -> void:
	var ve := (sim.safety() or (sim.sc_fase == 3 and sim.tempo - sim.sc_t < 6.0)) and filme.is_empty() and modo_cam in ["perseguir", "escolha"]
	if _sc3 == null:
		if not ve: return
		_faz_safety()
	_sc3.visible = ve
	if not ve: return
	var s := sim.sc_s + (0.0 if sim.sc_fase < 3 else (sim.tempo - sim.sc_t) * 78.0)
	var d := sim.pista.linha_em(s) * .5
	_sc3.position = sim.pista.ponto(s, d) + Vector3.UP * .02; _sc3.basis = Basis.looking_at(sim.pista.frente(s), Vector3.UP)
	for i in 2: _sc_luz[i].emission_energy_multiplier = (3.2 if fmod(_cam_t * 2.6 + i * .5, 1.0) < .5 else .15) if sim.sc_fase == 1 else 0.0
	for r in _sc3.get_children(): if r.has_meta("roda"): r.rotate_object_local(Vector3.UP, -sim.sc_v / .36 * (0.0 if pausado else dt))
## Cupê branco com faixas e barra de luz. A frente aponta para -Z, como os monopostos.
func _faz_safety() -> void:
	_sc3 = Node3D.new(); mundo.add_child(_sc3); var g := Malha.new(); var tr := ShaderMaterial.new(); tr.shader = preload("res://assets/shaders/contorno.gdshader")
	g.pinta(Color("fff6e6")); g.loft([[-2.35, 0, .70, .28, .52, 3.0], [-2.15, 0, .88, .22, .66, 3.5], [-1.2, 0, .97, .20, .80, 4.0], [0.0, 0, .98, .20, .86, 4.0], [1.2, 0, .99, .20, .88, 4.0], [2.05, 0, .92, .24, .84, 3.5], [2.25, 0, .80, .32, .74, 3.0]], 18)
	g.pinta(Color("20183a")); g.loft([[-.95, 0, .60, .76, .82, 3.0], [-.25, 0, .72, .78, 1.24, 3.0], [.55, 0, .72, .78, 1.28, 3.0], [1.75, 0, .62, .80, .90, 3.0]], 16)
	g.pinta(Color("ff8a1f")); g.loft([[-.30, 0, .60, 1.16, 1.27, 2.5], [.55, 0, .60, 1.18, 1.31, 2.5], [.80, 0, .56, 1.10, 1.26, 2.5]], 12)
	for l in [-1, 1]:
		g.pinta(Color("ff8a1f")); g.caixa(Vector3(l * .985, .56, .1), Vector3(.05, .20, 2.9)); g.pinta(Color("20183a")); g.caixa(Vector3(l * .99, .38, .1), Vector3(.05, .10, 2.7))
		g.pinta(Color("fff3a0")); g.caixa(Vector3(l * .62, .56, -2.20), Vector3(.34, .12, .16)); g.pinta(Color("ff2a3c")); g.caixa(Vector3(l * .60, .64, 2.20), Vector3(.40, .11, .12)); g.pinta(Color("20183a")); g.caixa(Vector3(l * .6, 1.02, 2.0), Vector3(.06, .28, .16))
	g.caixa(Vector3(0, 1.17, 2.05), Vector3(1.7, .06, .42)); g.pinta(Color("ff8a1f")); g.caixa(Vector3(0, .84, -1.55), Vector3(.5, .05, 1.0)); g.pinta(Color("20183a")); g.caixa(Vector3(0, .34, 2.24), Vector3(1.1, .16, .1))
	var vc: StandardMaterial3D = mundo._vc().duplicate(); vc.next_pass = tr; _sc3.add_child(g.no(vc))
	for k in 4:
		var w := Malha.new(); w.pinta(Color("17122a")); w.cone(Vector3(0, -.14, 0), Vector3(0, .14, 0), .36, .36, 16, true); w.pinta(Color("ffc21a"))
		for a in 5: w.caixa(Vector3(cos(a * TAU / 5) * .13, 0, sin(a * TAU / 5) * .13), Vector3(.09, .31, .09))
		var n := w.no(vc, false); n.position = Vector3((-.88 if k % 2 == 0 else .88), .36, -1.42 if k < 2 else 1.38); n.rotation.z = PI * .5; n.set_meta("roda", true); _sc3.add_child(n)
	for i in 2:
		var m := StandardMaterial3D.new(); m.albedo_color = Color("ff9a1f"); m.emission_enabled = true; m.emission = Color("ffa61f"); _sc_luz.append(m)
		var b := Malha.new(); b.caixa(Vector3(-.30 + i * .60, 1.41, .22), Vector3(.52, .17, .26), Basis.IDENTITY, .85); var bn := b.no(m, false); _sc3.add_child(bn)
	var t := mundo._letreiro("SAFETY", .34, Color("20183a")); t.position = Vector3(0, .54, 2.31); _sc3.add_child(t)

func trocar_pneu(c: Corrida.Carro) -> void:
	carros[c.id].pneu(Dados.COMPOSTOS[c.composto].cor)

# ---------- câmera ----------
func _camera(dt: float, seco := false) -> void:
	var eu := sim.eu
	var pi := sim.pista
	_camd = lerpf(_camd, eu.d, 1.0 if seco else 1.0 - exp(-4.5 * dt))
	var olho: Vector3; var alvo: Vector3; var fov := 70.0
	var c3 := carros[eu.id]
	var suave := 9.0
	match modo_cam:
		"largada":
			var f := smoothstep(0.0, 1.0, clampf(_cam_t / 2.6, 0.0, 1.0))
			var a := lerpf(2.5, 0.0, f)
			olho = c3.global_position + c3.global_basis * Vector3(sin(a) * 7.0, lerpf(1.2, 3.3, f), cos(a) * 8.0)
			alvo = c3.global_position + c3.global_basis * Vector3(0, .8, lerpf(0.0, -8.0, f))
			suave = 60.0
		"replay":
			olho = _rep_olho
			var ri := carros[_rep.id].global_position
			alvo = c3.global_position.lerp(ri, .5 * smoothstep(40.0, 12.0, c3.global_position.distance_to(ri))) + Vector3.UP * .4
			fov = clampf(rad_to_deg(2.0 * atan(9.0 / maxf(4.0, olho.distance_to(alvo)))), 20.0, 88.0)
			suave = 60.0
		"podio":
			var a := _cam_t * 0.28 + 2.2
			olho = c3.global_position + c3.global_basis * Vector3(sin(a) * 6.8, 2.1, cos(a) * 6.8)
			alvo = c3.global_position + Vector3.DOWN * 1.2
			fov = 62.0
		_:
			var v := clampf(eu.v / 95.0, 0.0, 1.2)
			var dist := 7.1 + (1.5 if eu.boost_t > 0.0 else 0.0)
			var atras := eu.s - dist
			var kd := 1.0 if eu.box_fase > 0 else 0.86
			olho = pi.ponto(atras, _camd * kd) + Vector3.UP * (3.35 - 0.3 * v)
			alvo = pi.ponto(eu.s + 11.0, _camd * (0.94 if eu.box_fase > 0 else 0.72)) + Vector3.UP * 0.55
			fov = 66.0 + 13.0 * v + (9.0 if eu.boost_t > 0.0 else 0.0)
			if modo_cam == "escolha":
				olho += pi.direita(eu.s) * sin(_cam_t * 0.5) * 1.4 + Vector3.UP * 0.4
			suave = 60.0
	var k := 1.0 if seco else 1.0 - exp(-suave * dt)
	_olho = _olho.lerp(olho, k); _alvo = _alvo.lerp(alvo, k)
	cam.position = _olho
	cam.look_at(_alvo)
	_fov = lerpf(_fov, fov, 1.0 if seco else 1.0 - exp(-4.0 * dt))
	cam.fov = _fov
	cam.v_offset = -0.35 if modo_cam != "podio" else 0.0
	tremor = maxf(0.0, tremor - dt * 1.8)
	var vib := tremor * tremor + (0.012 * clampf(eu.v / 90.0, 0, 1) if not pausado and filme.is_empty() else 0.0)
	cam.h_offset = sin(_cam_t * 71.0) * vib * 0.5
	cam.v_offset += cos(_cam_t * 83.0) * vib * 0.5
	if modo_cam == "perseguir":
		cam.rotate_object_local(Vector3.BACK, clampf(pi.curva_em(eu.s) * 1.6, -0.05, 0.05))

func perseguir() -> void:
	modo_cam = "perseguir"
	_cam_t = 100.0

func podio() -> void:
	modo_cam = "podio"; _cam_t = 0.0
	sim.eu.escudo_t = 0.0

# ---------- rebobinar ----------
func rebobinar() -> void:
	filme = sim.rebobinar()
	_filme_t = filme.size() - 1.0

func _rodar_filme(dt: float) -> void:
	_filme_t -= dt * filme.size() / 1.7
	if _filme_t <= 0.0:
		filme = []
		for c in sim.carros: trocar_pneu(c)
		terminou_filme.emit()
		return
	var i := int(_filme_t); var f := _filme_t - i
	var a: Array = filme[i].c; var b: Array = filme[mini(i + 1, filme.size() - 1)].c
	var guarda_s := sim.eu.s; var guarda_d := sim.eu.d
	for k in carros.size():
		var c := sim.carros[k]
		var s := lerpf(a[k][0], b[k][0], f); var d := lerpf(a[k][1], b[k][1], f)
		_por(c, carros[k], s, d, 0.0, 0.0)
		carros[k].animar(dt, -90.0, 0.0)
		if c.jogador: sim.eu.s = s; sim.eu.d = d
	_camera(dt, true)
	sim.eu.s = guarda_s; sim.eu.d = guarda_d

# ---------- replay da melhor ultrapassagem ----------
var _rep := {}; var _rep_t := 0.0; var _rep_olho := Vector3.ZERO; var _rep_volta := []
const _REP_CAMPOS := ["s", "d", "v", "vd", "boost_t", "boost_f", "lento_t", "escudo_t", "freando"]
## Câmera de TV parada à beira da pista, em câmera lenta. O estado real dos carros volta no fim.
func repetir(l: Dictionary) -> void:
	_rep = l; _rep_t = maxf(l.q[0].t, l.t - 1.35); modo_cam = "replay"; _rep_volta = []
	for c in sim.carros: _rep_volta.append(_REP_CAMPOS.map(func(k): return c.get(k)) + [c.roda_t, c.modo]); c.roda_t = 0.0; c.modo = 1
	var m := 0; for i in l.q.size(): if l.q[i].t <= l.t: m = i
	var a: Array = l.q[m].c[sim.eu.id]; var s: float = a[0] + a[2] * .35; var lado := -1.0 if sim.pista.curva_em(s) > 0.0 else 1.0
	_rep_olho = sim.pista.ponto(s, lado * 9.6) + Vector3.UP * 2.3
	_quadro_replay(0.0); _camera(.016, true)
func _quadro_replay(dt: float) -> void:
	var q: Array = _rep.q; var i := 0
	while i < q.size() - 2 and q[i + 1].t <= _rep_t: i += 1
	var f := clampf((_rep_t - q[i].t) / maxf(.001, q[i + 1].t - q[i].t), 0.0, 1.0)
	for k in sim.carros.size():
		var a: Array = q[i].c[k]; var b: Array = q[i + 1].c[k]; var c := sim.carros[k]
		for j in 4: c.set(_REP_CAMPOS[j], lerpf(a[j], b[j], f))
		for j in range(4, 9): c.set(_REP_CAMPOS[j], a[j])
	_posicionar(dt)
func _rodar_replay(dt: float) -> void:
	var antes := _rep_t; var perto := absf(_rep_t - _rep.t) < .55
	_rep_t += dt * (.42 if perto else .8)   # mais lento na hora da manobra
	if antes < _rep.t and _rep_t >= _rep.t: Som.toca("vento", -3, .8); Som.toca("torcida", -6)
	if _rep_t >= _rep.q[-1].t: parar_replay(); return
	_quadro_replay(dt * .5); _camera(dt); _sons(dt)
func parar_replay() -> void:
	if _rep.is_empty(): return
	for i in sim.carros.size():
		var c := sim.carros[i]; for j in 9: c.set(_REP_CAMPOS[j], _rep_volta[i][j])
		c.roda_t = _rep_volta[i][9]; c.modo = _rep_volta[i][10]
	_rep = {}; _posicionar(0.0); podio(); _camera(.016, true); terminou_replay.emit()

# ---------- efeitos ----------
func _solta(p: CPUParticles3D, onde: Vector3, vida := 2.0) -> void:
	p.one_shot = true; p.explosiveness = 0.95
	mundo.add_child(p); p.global_position = onde; p.emitting = true
	get_tree().create_timer(vida).timeout.connect(p.queue_free)

func explosao(c: Corrida.Carro, cor := Color("ffb040")) -> void:
	var o := carros[c.id].global_position + Vector3.UP * .6
	var p := _part(26, .6, 1.9, cor, true); p.direction = Vector3.UP; p.spread = 90; p.initial_velocity_min = 3; p.initial_velocity_max = 11; p.gravity = Vector3.ZERO; p.scale_amount_min = .5; p.scale_amount_max = 1.6; p.damping_min = 8; p.damping_max = 12
	_solta(p, o)
	var f := _part(14, 1.3, 2.6, Color(.2, .2, .24, .6)); f.direction = Vector3.UP; f.spread = 70; f.initial_velocity_min = 1; f.initial_velocity_max = 4; f.gravity = Vector3(0, 1.5, 0)
	_solta(f, o)
	faisca(c)

func faisca(c: Corrida.Carro) -> void:
	var p := _part(20, .5, .16, Color("ffe08a"), true); p.direction = Vector3(0, .6, .4); p.spread = 60; p.initial_velocity_min = 5; p.initial_velocity_max = 13; p.gravity = Vector3(0, -14, 0)
	_solta(p, carros[c.id].global_position + Vector3.UP * .3, 1.2)

func onda(c: Corrida.Carro, cor: Color, raio := 22.0) -> void:
	var m := MeshInstance3D.new(); var t := TorusMesh.new(); t.inner_radius = .86; t.outer_radius = 1.0; t.rings = 40; t.ring_segments = 6; m.mesh = t
	var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; mt.albedo_color = cor
	m.material_override = mt; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	carros[c.id].add_child(m); m.position.y = .5
	var tw := create_tween().set_parallel()
	tw.tween_property(m, "scale", Vector3(raio, 3, raio), .7).from(Vector3(1, 1, 1)).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(mt, "albedo_color:a", 0.0, .7)
	tw.chain().tween_callback(m.queue_free)

func foguete(de: Corrida.Carro, em: Corrida.Carro) -> void:
	var g := Malha.new(); g.pinta(Color("f4f6fa")); g.cone(Vector3(0, 0, .7), Vector3(0, 0, -.5), .16, .15, 8, true); g.pinta(Color("ff3d5a")); g.cone(Vector3(0, 0, -.5), Vector3(0, 0, -1.0), .17, .01, 8)
	for a in 3: g.caixa(Vector3(cos(a * 2.1) * .22, sin(a * 2.1) * .22, .55), Vector3(.05 + absf(cos(a * 2.1)) * .2, .05 + absf(sin(a * 2.1)) * .2, .3))
	var n := g.no(mundo._vc(), false); mundo.add_child(n)
	var r := _part(20, .4, .8, Color("ffb050"), true); r.direction = Vector3.BACK; r.initial_velocity_min = 1; r.initial_velocity_max = 2; r.gravity = Vector3.ZERO; n.add_child(r); r.position.z = .8
	var a := carros[de.id]; var b := carros[em.id]
	var voo := func(f: float):
		var p0 := a.global_position + Vector3.UP * 1.3; var p1 := b.global_position + Vector3.UP * .6
		var q := p0.lerp(p1, f) + Vector3.UP * sin(f * PI) * 2.2
		if n.global_position.distance_to(q) > .05: n.look_at_from_position(q, q + (q - n.global_position))
		n.global_position = q
	n.global_position = a.global_position + Vector3.UP
	var tw := create_tween()
	tw.tween_method(voo, 0.0, 1.0, .38)
	tw.tween_callback(func(): explosao(em); n.queue_free())

func confete() -> void:
	for k in 5:
		var p := _part(40, 3.2, 0.0)
		var q := QuadMesh.new(); q.size = Vector2(.16, .10)
		var m := StandardMaterial3D.new(); m.albedo_color = [Color("d8ff3e"), Color("ff4f5e"), Color("45d9ff"), Color("ffc93c"), Color("ffffff")][k]; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		q.material = m; p.mesh = q; p.direction = Vector3.UP; p.spread = 45; p.initial_velocity_min = 5; p.initial_velocity_max = 10; p.gravity = Vector3(0, -4, 0); p.angular_velocity_min = -400; p.angular_velocity_max = 400; p.particle_flag_rotate_y = true; p.angle_max = 360
		p.damping_min = 1; p.damping_max = 3; p.local_coords = true
		p.one_shot = true; p.explosiveness = .8
		carros[sim.eu.id].add_child(p); p.position = Vector3((k - 2) * 1.0, 1.0, 0); p.emitting = true
