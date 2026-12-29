class_name Mundo
extends Node3D
## Monta o cenário 3D de uma pista: asfalto, zebras, muros, terreno, vegetação, céu.

const MURO_D := 11.5
var p: Pista
var t: Dictionary
var rng := RandomNumberGenerator.new()
var mat_asf: ShaderMaterial
var mats_vento: Array[ShaderMaterial] = []
var mat_torcida: ShaderMaterial
var env: Environment
var sol: DirectionalLight3D
var portoes3d: Array[Node3D] = []
var luzes: Array[MeshInstance3D] = []
static var _ruido: ImageTexture

static func ruido() -> ImageTexture:
	if _ruido == null:
		var f := FastNoiseLite.new()
		f.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		f.frequency = 0.014
		f.fractal_octaves = 4
		var im := f.get_seamless_image(256, 256)
		im.generate_mipmaps()
		_ruido = ImageTexture.create_from_image(im)
	return _ruido

func _sh(n: String, u := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/%s.gdshader" % n)
	for k in u: m.set_shader_parameter(k, u[k])
	return m

func _cor(k: String) -> Color: return Color(t[k])
func _noite() -> float: return t.get("noite", 0.0)

func montar(pista: Pista) -> void:
	p = pista
	t = Tema.de(p.info.tema)
	rng.seed = int(p.info.seed)
	_ceu()
	_asfalto()
	_muros()
	_terreno()
	_montanhas()
	_boxes()
	_portico()
	_portoes()
	_arquibancadas()
	_natureza()
	_detalhes()

# ---------- céu e luz ----------
func _ceu() -> void:
	env = Environment.new()
	var sk := Sky.new()
	var sd := Vector3(t.sol[0], t.sol[1], t.sol[2]).normalized()
	sk.sky_material = _sh("ceu", {"topo": _cor("topo"), "meio": _cor("meio"), "horizonte": _cor("hor"), "cor_nuvem": _cor("nuvem"), "sombra_nuvem": _cor("nsomb"),
		"cobertura": t.cob, "estrelas": t.get("estrelas", _noite()), "sol_dir": sd, "sol_cor": _cor("sol_cor") * (0.25 if _noite() > 0 else 1.0), "ruido": ruido()})
	sk.radiance_size = Sky.RADIANCE_SIZE_128
	sk.process_mode = Sky.PROCESS_MODE_QUALITY
	env.sky = sk
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(t.amb_cor) if t.has("amb_cor") else (_cor("meio").lerp(Color.WHITE, 0.72) if _noite() == 0 else Color("8e90c8"))
	env.ambient_light_energy = float(t.amb)
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.80
	env.tonemap_white = 2.2
	env.fog_enabled = true
	env.fog_light_color = _cor("hor").lerp(_cor("meio"), 0.35)
	env.fog_density = float(t.neb) * 0.8
	env.fog_sky_affect = 0.0
	env.fog_aerial_perspective = 0.0
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.18
	env.adjustment_contrast = 1.10
	env.glow_intensity = 0.35
	env.glow_bloom = 0.02
	env.glow_hdr_threshold = 1.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sol = DirectionalLight3D.new()
	sol.light_color = _cor("sol_cor")
	sol.light_energy = float(t.luz)
	sol.shadow_enabled = true
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sol.directional_shadow_max_distance = 75.0
	sol.shadow_opacity = 0.82
	sol.shadow_bias = 0.06
	sol.shadow_normal_bias = 1.4
	var alto := sd
	alto.y = maxf(alto.y, 0.55)     # sombras nunca longas demais
	add_child(sol)
	sol.look_at_from_position(Vector3.ZERO, -alto.normalized(), Vector3.UP)
	qualidade()

static var detalhe := 2   # nível gráfico, 0 a 3
func qualidade() -> void:
	env.glow_enabled = detalhe > 1
	sol.directional_shadow_max_distance = [34.0, 48.0, 75.0, 75.0][detalhe]

func clima(ch: float) -> void:
	mat_asf.set_shader_parameter("molhado", ch)
	sol.light_energy = float(t.luz) * lerpf(1.0, 0.42, ch)
	env.fog_density = float(t.neb) * lerpf(1.0, 3.2, ch)
	env.fog_light_color = _cor("hor").lerp(_cor("meio"), 0.35).lerp(Color("7d8a9c") * (0.35 if _noite() > 0 else 1.0), ch)
	env.fog_sky_affect = ch * 0.72
	env.adjustment_saturation = lerpf(1.18, 0.98, ch)
	env.ambient_light_energy = float(t.amb) * lerpf(1.0, 0.86, ch)

# ---------- faixas ao longo da pista ----------
## perfil: lista de [d, y]; gera uma fita seguindo a pista entre i0 e i1.
func _fita(perfil: Array, mat: Material, i0 := 0, i1 := -1, sombra := false, uv_y := false) -> MeshInstance3D:
	if i1 < 0: i1 = p.n
	var v := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array(); var u2 := PackedVector2Array(); var ix := PackedInt32Array()
	var m := perfil.size()
	for i in range(i0, i1 + 1):
		var j := posmod(i, p.n)
		for k in m:
			var q: Vector3 = p.pos[j] + p.dir[j] * perfil[k][0]
			q.y += perfil[k][1]
			v.append(q)
			var a: Array = perfil[maxi(0, k - 1)]; var b: Array = perfil[mini(m - 1, k + 1)]
			var t2 := Vector2(b[0] - a[0], b[1] - a[1]).normalized()
			n.append((p.dir[j] * -t2.y + Vector3.UP * t2.x).normalized())
			u.append(Vector2(perfil[k][1] if uv_y else perfil[k][0], i * p.ds))
			u2.append(Vector2(p.linha[j], 0))
	for i in i1 - i0:
		for k in m - 1:
			var a := i * m + k
			ix.append_array([a, a + m, a + m + 1, a, a + m + 1, a + 1])
	var ar := []; ar.resize(Mesh.ARRAY_MAX)
	ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_NORMAL] = n; ar[Mesh.ARRAY_TEX_UV] = u; ar[Mesh.ARRAY_TEX_UV2] = u2; ar[Mesh.ARRAY_INDEX] = ix
	var me := ArrayMesh.new()
	me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
	me.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.mesh = me
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi

func _asfalto() -> void:
	var ac1 := Color(t.get("ac1", "ffffff"))
	mat_asf = _sh("asfalto", {"base": _cor("asf"), "comprimento": p.L, "neon": _noite(), "cor_neon": ac1, "neve": t.get("neve", 0.0),
		"portao1": p.portoes[0], "portao2": p.portoes[1], "portao3": p.portoes[2], "ruido": ruido()})
	var perf := []
	for k in 9: perf.append([lerpf(-7.0, 7.0, k / 8.0), 0.0])
	_fita(perf, mat_asf)
	# zebras nas curvas
	var mz := _sh("zebra", {"a": _cor("zeb"), "b": Color("f2f4f8")})
	for lado in [-1.0, 1.0]:
		var ini := -1
		for i in p.n + 1:
			var k := 0.0
			for q in range(-3, 4): k = maxf(k, absf(p.curva[posmod(i + q, p.n)]))
			var on := k > 0.010 and i < p.n
			if on and ini < 0: ini = i
			elif not on and ini >= 0:
				var pf := [[6.95, 0.0], [7.35, 0.07], [8.1, 0.05], [8.3, -0.04]]
				if lado < 0: pf = [[-8.3, -0.04], [-8.1, 0.05], [-7.35, 0.07], [-6.95, 0.0]]
				_fita(pf, mz, ini, i)
				ini = -1
	# área de escape / grama ao lado
	var mg := _mat_chao()
	_fita([[-25.0, -2.2], [-17.0, -0.5], [-12.5, -0.12], [-7.0, -0.03]], mg)
	_fita([[7.0, -0.03], [12.5, -0.12], [17.0, -0.5], [25.0, -2.2]], mg)

var _mg: ShaderMaterial
func _mat_chao() -> ShaderMaterial:
	if _mg == null:
		_mg = _sh("chao", {"a": _cor("ga"), "b": _cor("gb"), "rocha": _cor("rocha"), "faixas": t.faixas, "neve": t.get("neve", 0.0), "ruido": ruido()})
	return _mg

func _idx(s: float) -> int: return int(round(s / p.ds))

func _muros() -> void:
	var pal := [Color("1746c7"), Color("e8261c")]
	if _noite() > 0: pal = [Color(t.ac1), Color(t.ac2)]
	var m := _sh("muro", {"cor": _cor("muro"), "p1": pal[0], "p2": pal[1], "neon": _noite()})
	var perf := func(d): return [[d, -0.1], [d, 0.95]]
	_fita(perf.call(-MURO_D), m, 0, -1, true, true)
	# do lado direito, abre espaço para os boxes
	var a := _idx(Corrida.BOX_SAI + 30.0)
	var b := _idx(p.L + Corrida.BOX_ENTRA - 30.0)
	_fita(perf.call(MURO_D), m, a, b, true, true)
	var mp := _sh("muro", {"cor": Color("e9edf5"), "p1": pal[1], "p2": pal[0], "neon": _noite()})
	_fita(perf.call(8.7), mp, _idx(p.L - 118.0), _idx(p.L + 28.0), true, true)  # mureta dos boxes

func _boxes() -> void:
	var i0 := _idx(p.L + Corrida.BOX_ENTRA - 30.0)
	var i1 := _idx(p.L + Corrida.BOX_SAI + 30.0)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("62666f") if _noite() == 0 else Color("2c3040"); m.roughness = 0.9
	_fita([[6.9, 0.015], [15.0, 0.015]], m, i0, i1)
	var lin := StandardMaterial3D.new(); lin.albedo_color = Color("f4f6fa")
	_fita([[11.55, 0.03], [11.7, 0.03]], lin, _idx(p.L - 118), _idx(p.L + 28))
	var g := Malha.new(); var luz := Malha.new()
	var cores := [Color("1746c7"), Color("e8261c"), Color("f2b01e"), Color("12a87a"), Color("7a35e8"), Color("ff6a1a"), Color("d8ff3e"), Color("e8edf5")]
	for k in 8:
		var s := p.L - 104.0 + k * 13.5; var meu := absf(s - p.L - Corrida.BOX_PARA) < 6.75; var cor: Color = Color(Jogo.pintura().c1) if meu else cores[k]
		var ba := Basis.looking_at(p.frente(s), Vector3.UP); var o := p.ponto(s, 15.4)   # x = para dentro do box, z = ao longo da pista
		var cx := func(x: float, y: float, z: float, tx: float, ty: float, tz: float, c: Color) -> void: g.pinta(c); g.caixa(o + ba * Vector3(x, y, z), Vector3(tx, ty, tz), ba)
		cx.call(5.6, 2.6, 0, .3, 5.2, 13.5, Color("2b2f45")); cx.call(2.5, .07, 0, 6.2, .14, 13.5, Color("8f97ab"))   # fundo e piso claro
		for l in [-1, 1]: cx.call(2.8, 2.6, l * 6.55, 5.8, 5.2, .4, Color("dfe4ec")); cx.call(-.06, 2.0, l * 6.55, .2, 4.0, .62, cor)
		cx.call(2.8, 5.0, 0, 5.8, .5, 13.5, Color("dfe4ec")); cx.call(-.35, 4.45, 0, 1.0, 1.25, 13.1, cor); cx.call(-.88, 4.45, 0, .06, .16, 13.1, Color("fff6e6"))
		cx.call(4.0, 6.5, 0, 7.0, 2.5, 13.5, Color("39507a")); cx.call(3.4, 7.95, 0, 9.4, .35, 13.7, Color("f4f6fa"))
		for w in 5: cx.call(.46, 6.5, -5.4 + w * 2.7, .06, 1.5, 2.2, Color("9fd3ff") if (w + k) % 3 else Color("fff0b8"))
		cx.call(4.9, 1.1, -2.6, .9, 2.2, 3.6, cor.darkened(.15)); cx.call(4.42, 1.5, -2.6, .06, .08, 3.4, Color("fff6e6")); cx.call(4.9, .9, 3.4, .9, 1.8, 2.2, Color("e8edf5"))   # armários
		for w in 3: # pilhas de pneus na porta
			var pz: float = [-5.4, 5.3, 4.4][w]
			for y in 3:
				var q := o + ba * Vector3(.9 + (w % 2) * .2, .22 + y * .40, pz); g.pinta(Color("201a30")); g.cone(q - Vector3.UP * .19, q + Vector3.UP * .19, .40, .40, 12, true); g.pinta([Color("ff3b4b"), Color("f4f6fa"), Color("ffc21a")][(k + w) % 3]); g.cone(q + Vector3.UP * .17, q + Vector3.UP * .20, .27, .27, 12, true)
		luz.pinta(Color("fff7dc")); for w in 2: luz.caixa(o + ba * Vector3(2.0 + w * 2.0, 4.70, 0), Vector3(.35, .08, 10.0), ba)
		var l := _letreiro(["TURBINA", "VERMELHO GP", "SOL MOTORES", "NIMBUS", "ÁPICE", "BRASA", "LIMÃO", "GELO"][k] if not meu else "PILOTO ZERO", 1.0, UI.INK if cor.get_luminance() > .55 else Color.WHITE); add_child(l)
		l.transform = Transform3D(ba * Basis(Vector3.UP, -PI / 2), o + ba * Vector3(-.93, 4.55, 0)); l.visibility_range_end = 90.0
	# vaga do jogador e equipe
	var sb := p.L + Corrida.BOX_PARA
	var bb := Basis.looking_at(p.frente(sb), Vector3.UP)
	g.pinta(Color("d8ff3e"))
	for q in [[-1.5, 0, .15, 6.4], [1.5, 0, .15, 6.4]]:
		g.caixa(p.ponto(sb, 13.0 + q[0]) + Vector3.UP * .03, Vector3(q[2], .02, q[3]), bb)
	g.caixa(p.ponto(sb - 3.2, 13.0) + Vector3.UP * .03, Vector3(3.1, .02, .15), bb)
	add_child(g.no(_vc())); add_child(luz.no(_emis(Color("fff2cc"), 1.3), false))
	var pt := Jogo.pintura(); var me := ShaderMaterial.new(); me.shader = preload("res://assets/shaders/carro.gdshader")
	for q in [["c1", pt.c1], ["c2", pt.c2], ["c3", pt.c3], ["c_lado", pt.c1], ["c_asa_t", pt.c3], ["c_asa_d", pt.c2], ["reflexo", 1.5 if _noite() > 0 else 1.0], ["decalque", preload("res://assets/carro/decalque.png")]]: me.set_shader_parameter(q[0], q[1])
	var tr := ShaderMaterial.new(); tr.shader = preload("res://assets/shaders/contorno.gdshader"); me.next_pass = tr
	if _equipe.is_empty():
		var ce: Node = preload("res://assets/carro/equipe.glb").instantiate()
		for q in ce.find_children("*", "MeshInstance3D", true, false): _equipe[String(q.name)] = q.mesh
		ce.free()
	# [lado, à frente, giro, quem]
	for q in [[-2.0, 1.62, -90, "agachado"], [2.0, 1.62, 90, "agachado"], [-2.0, -1.38, -90, "agachado"], [2.0, -1.38, 90, "agachado"], [0.0, 4.0, 180, "macaco"], [2.5, 4.3, 150, "placa"]]:
		var mi := MeshInstance3D.new(); mi.mesh = _equipe[q[3]]; mi.material_override = me; mi.visibility_range_end = 46.0; mi.lod_bias = .6; add_child(mi)
		mi.transform = Transform3D(bb * Basis(Vector3.UP, deg_to_rad(q[2])), p.ponto(sb + q[1], 13.0 + q[0]) + Vector3.UP * .02)
static var _equipe := {}

var _mvc: StandardMaterial3D
func _vc() -> StandardMaterial3D:
	if _mvc == null:
		_mvc = StandardMaterial3D.new(); _mvc.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON; _mvc.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		_mvc.vertex_color_use_as_albedo = true
		_mvc.vertex_color_is_srgb = true
		_mvc.roughness = 0.75
	return _mvc

func _emis(c: Color, f := 2.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c; m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = f
	return m

func _letreiro(txt: String, tam: float, cor: Color) -> Label3D:
	var l := Label3D.new()
	l.text = txt; l.font = preload("res://assets/fonts/grande.woff2"); l.font_size = 160
	l.pixel_size = tam / 160.0; l.modulate = cor; l.outline_size = 0; l.double_sided = false
	l.shaded = false
	return l

func _portico() -> void:
	var g := Malha.new()
	var no := Node3D.new(); add_child(no)
	no.position = p.ponto(1.0); no.basis = Basis.looking_at(p.frente(0.0), Vector3.UP)
	g.pinta(Color("141824"))
	for l in [-1, 1]:
		g.caixa(Vector3(l * 8.0, 3.6, 0), Vector3(.7, 7.2, .7)); g.caixa(Vector3(l * 8.0, .3, 0), Vector3(1.4, .6, 1.4))
	g.caixa(Vector3(0, 7.0, 0), Vector3(17.4, 2.1, .8))
	g.pinta(Color("d8ff3e")); g.caixa(Vector3(0, 5.88, 0), Vector3(17.4, .16, .9)); g.caixa(Vector3(0, 8.12, 0), Vector3(17.4, .16, .9))
	for k in 16:
		for y in 2:
			if (k + y) % 2 == 0:
				g.pinta(Color("f6f7fb"))
				g.caixa(Vector3((-8.4 + (k % 8) * .42) if k < 8 else (5.46 + (k % 8) * .42), 6.6 + y * .8, .42), Vector3(.42, .8, .04))
	no.add_child(g.no(_vc()))
	var l1 := _letreiro("PILOTO ZERO", 1.55, Color.WHITE); l1.position = Vector3(0, 7.0, .46); no.add_child(l1)
	# semáforo
	for k in 5:
		var s := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = .30; sm.height = .6; sm.radial_segments = 14; sm.rings = 7
		s.mesh = sm; s.position = Vector3((k - 2) * .95, 5.25, .35)
		s.material_override = _emis(Color("2a0808"), 0.2)
		no.add_child(s); luzes.append(s)
	var f := Malha.new(); f.pinta(Color("0a0c12")); f.caixa(Vector3(0, 5.25, .05), Vector3(5.0, .95, .3)); no.add_child(f.no(_vc()))

func semaforo(acesas: int, verde := false) -> void:
	for k in luzes.size():
		luzes[k].material_override = _emis(Color("26e06a"), 3.0) if verde else (_emis(Color("ff2420"), 3.0) if k < acesas else _emis(Color("2a0808"), 0.2))

func _portoes() -> void:
	var base := Malha.new()
	var luz := Malha.new()
	base.pinta(Color("161b2a"))
	for l in [-1, 1]:
		base.caixa(Vector3(l * 7.9, 3.0, 0), Vector3(.8, 6.0, .8)); base.caixa(Vector3(l * 7.9, .3, 0), Vector3(1.5, .6, 1.5))
		luz.caixa(Vector3(l * 7.45, 3.0, .1), Vector3(.10, 5.6, .5))
		luz.quad(Vector3(l * 5.4, 5.6, .3), Vector3(l * 5.4 + l * 1.0, 5.1, .3), Vector3(l * 5.4, 4.6, .3), Vector3(l * 5.4 + l * .45, 5.1, .3), true)
	base.caixa(Vector3(0, 6.3, 0), Vector3(17.0, 1.5, .7))
	luz.caixa(Vector3(0, 5.5, .1), Vector3(14.9, .10, .5))
	var mb := base.mesh(_vc()); var ml := luz.mesh(_emis(Color("b6f03a"), 1.8))
	for s in p.portoes:
		var no := Node3D.new(); add_child(no)
		no.position = p.ponto(s); no.basis = Basis.looking_at(p.frente(s), Vector3.UP)
		for q in [mb, ml]:
			var mi := MeshInstance3D.new(); mi.mesh = q; no.add_child(mi)
		var l := _letreiro("DECISÃO", 1.5, Color("d8ff3e")); l.position = Vector3(0, 6.3, .40); no.add_child(l)
		portoes3d.append(no)

func _arquibancadas() -> void:
	mat_torcida = _sh("torcida")
	var est := Malha.new(); var pub := Malha.new(); var filas: int = [0, 1, 2, 3][detalhe]; var tg: Array[Transform3D] = []; var cg := []; var roupas := [Color("ff3b4b"), Color("ffc21a"), Color("2f6bff"), Color("fff6e6"), Color("18b06a"), Color("8a3ffc")]
	var vagas := [[-75.0, -19.0], [-28.0, -19.0], [40.0, -19.0], [95.0, -19.0]]
	# mais algumas nas curvas, do lado de fora
	var ult := 200.0
	for i in range(_idx(230.0), _idx(p.L - 230.0)):
		if absf(p.curva[i]) > 0.018 and i * p.ds - ult > 260.0:
			ult = i * p.ds
			vagas.append([ult, (-1.0 if p.curva[i] > 0 else 1.0) * 21.0])
	for q in vagas:
		var s: float = q[0]; var d: float = q[1]
		var ce := p.ponto(s, d)
		if _perto_da_pista(ce, 15.0): continue
		var fr := (p.ponto(s) - ce); fr.y = 0
		var ba := Basis.looking_at(fr.normalized(), Vector3.UP)
		var L := 34.0
		est.pinta(Color("7d879c") if _noite() == 0 else Color("2f3654"))
		for k in 6: est.caixa(ce + ba * Vector3(0, (k + 1) * .55 - .8, k * 1.25), Vector3(L, (k + 1) * 1.1 + 1.6, 1.25), ba)
		for k in filas: # as primeiras fileiras são gente de verdade
			for w in 32:
				if rng.randf() < .07: continue
				tg.append(Transform3D(ba * Basis(Vector3.UP, rng.randf_range(-.35, .35)) * Basis.from_scale(Vector3.ONE * rng.randf_range(1.05, 1.28)), ce + ba * Vector3(-L * .5 + 1.0 + w * 1.04, (k + 1) * 1.1, k * 1.25 - .2 + rng.randf_range(-.1, .1)))); var cr: Color = roupas.pick_random().srgb_to_linear(); cg.append(Color(cr.r, cr.g, cr.b, rng.randf()))
		for k in range(filas, 6):
			var y := (k + 1) * 1.1 + .02 + .0; var z := k * 1.25 - .55
			var u0 := k / 6.0
			var i0 := pub.v.size()
			var n := ba * Vector3(0, .3, -1).normalized()
			for w in [[-L * .5, 0.0, 0.0, 1.0], [L * .5, 0.0, 1.0, 1.0], [L * .5, 1.1, 1.0, 0.0], [-L * .5, 1.1, 0.0, 0.0]]:
				pub.ver(ce + ba * Vector3(w[0], y + w[1], z), n, Vector2(w[2] + k * .37, (k + w[3]) / 6.0))
			pub.ix.append_array([i0, i0 + 1, i0 + 2, i0, i0 + 2, i0 + 3])
		est.pinta(Color("e8edf5"))
		for x in [-L * .48, 0.0, L * .48]: est.caixa(ce + ba * Vector3(x, 5.6, 7.2), Vector3(.35, 11.0, .35), ba)
		est.pinta([Color("1746c7"), Color("e8261c"), Color("0fa37a")][absi(int(s)) % 3])
		est.caixa(ce + ba * Vector3(0, 11.0, 3.4), Vector3(L + 2, .3, 9.4), ba * Basis(Vector3.RIGHT, .10))
	add_child(est.no(_vc()))
	mat_torcida.render_priority = 0
	var pn := pub.no(mat_torcida, false); add_child(pn)
	mat_gente = _sh("gente")
	var g := Malha.new(); g.pinta(Color(1, 1, 1, 0)); g.cone(Vector3.ZERO, Vector3(0, .62, 0), .17, .23, 7); g.esfera(Vector3(0, .62, 0), Vector3(.23, .12, .2), 7, 3)
	for l in [-1, 1]: g.cone(Vector3(l * .22, .60, 0), Vector3(l * .34, .98, -.10), .075, .06, 5, true)
	g.pinta(Color(1, 0, 0, 1)); g.esfera(Vector3(0, .90, 0), Vector3(.185, .20, .185), 8, 5)
	for l in [-1, 1]: g.esfera(Vector3(l * .35, 1.03, -.11), Vector3(.075, .075, .075), 5, 3)
	g.pinta(Color(0, 1, 0, 1)); g.esfera(Vector3(0, .955, .035), Vector3(.20, .175, .19), 8, 4)
	var br := []; br.resize(tg.size()); br.fill(Color.WHITE)   # sem cor de instância o modo Compatibilidade zera a cor do vértice
	_multi(g.mesh(), mat_gente, tg, false, br, cg, 150.0)

var mat_gente: ShaderMaterial
func festa(f: float) -> void:
	for q in [mat_torcida, mat_gente]: q.set_shader_parameter("festa", f)

# ---------- terreno ----------
var _nivel := 0.0
var _hgt := FastNoiseLite.new()
func _dist_pista(x: float, z: float) -> Vector2:
	var md := 1e9; var mi := 0
	for i in range(0, p.n, 3):
		var a := p.pos[i]
		var dd := (a.x - x) * (a.x - x) + (a.z - z) * (a.z - z)
		if dd < md: md = dd; mi = i
	return Vector2(sqrt(md), p.pos[mi].y)

func _perto_da_pista(q: Vector3, m: float) -> bool:
	return _dist_pista(q.x, q.z).x < m

var _x0 := 0.0; var _z0 := 0.0; var _cel := 11.0; var _nx := 0; var _nz := 0
var _H := PackedFloat32Array(); var _D := PackedFloat32Array()

func _terreno() -> void:
	_nivel = float(t.nivel)
	for q in p.pos: _nivel = minf(_nivel, q.y - 3.4)
	_hgt.seed = int(p.info.seed); _hgt.frequency = 0.0055; _hgt.fractal_octaves = 3
	var mn := Vector2(1e9, 1e9); var mx := -mn
	for q in p.pos:
		mn = mn.min(Vector2(q.x, q.z)); mx = mx.max(Vector2(q.x, q.z))
	var mar := 210.0
	_x0 = mn.x - mar; _z0 = mn.y - mar
	_nx = int((mx.x - mn.x + mar * 2) / _cel) + 1; _nz = int((mx.y - mn.y + mar * 2) / _cel) + 1
	var amp: float = {"costa": 9.0, "pinheiro": 34.0, "deserto": 26.0, "cidade": 0.6, "neve": 30.0, "selva": 20.0, "campo": 11.0, "porto": 1.2, "cereja": 26.0, "vulcao": 24.0, "parque": 6.0, "lua": 15.0}[t.estilo]
	var v := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array(); var ix := PackedInt32Array()
	for j in _nz:
		for i in _nx:
			var x := _x0 + i * _cel; var z := _z0 + j * _cel
			var dp := _dist_pista(x, z)
			var r := _hgt.get_noise_2d(x, z)
			var h: float
			match t.estilo:
				"costa": h = r * amp + 1.0 - 14.0 * smoothstep(60.0, 190.0, (_z0 + mar) - z + 60.0) 
				"deserto": h = (smoothstep(0.02, 0.14, r) * 0.8 + smoothstep(0.2, 0.3, r) * 0.6 + r * 0.2) * amp
				"cidade": h = -0.6
				"porto": h = r * amp + .6 - 16.0 * smoothstep(60.0, 150.0, (_z0 + mar) - z + 60.0)
				_: h = (r + 0.12) * amp
			var k := smoothstep(20.0, 75.0, dp.x)
			var y := lerpf(dp.y - 2.6, dp.y * (1.0 - k) + h, k)
			if dp.x < 26.0: y = dp.y - 2.6
			_H.append(y); _D.append(dp.x)
			v.append(Vector3(x, y, z)); u.append(Vector2(dp.x, 0))
	for j in _nz:
		for i in _nx:
			var a := _H[j * _nx + maxi(0, i - 1)]; var b := _H[j * _nx + mini(_nx - 1, i + 1)]
			var c := _H[maxi(0, j - 1) * _nx + i]; var d := _H[mini(_nz - 1, j + 1) * _nx + i]
			n.append(Vector3(a - b, 2.0 * _cel, c - d).normalized())
			if i < _nx - 1 and j < _nz - 1:
				var q := j * _nx + i
				ix.append_array([q, q + 1, q + _nx + 1, q, q + _nx + 1, q + _nx])
	var ar := []; ar.resize(Mesh.ARRAY_MAX)
	ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_NORMAL] = n; ar[Mesh.ARRAY_TEX_UV] = u; ar[Mesh.ARRAY_INDEX] = ix
	var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); me.surface_set_material(0, _mat_chao())
	var mi := MeshInstance3D.new(); mi.mesh = me; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
	var ymin := 0.0
	for q in p.pos: ymin = minf(ymin, q.y)
	var pl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(5000, 5000); pl.mesh = pm
	pl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pl.position = Vector3((mn.x + mx.x) * .5, _nivel if t.agua != "" else ymin - 5.0, (mn.y + mx.y) * .5)
	pl.material_override = _sh("agua", {"cor": _cor("agua"), "raso": _cor("raso"), "lava": t.get("lava", 0.0), "ruido": ruido()}) if t.agua != "" else _mat_chao()
	add_child(pl)

func altura(x: float, z: float) -> Vector2:
	var fx := (x - _x0) / _cel; var fz := (z - _z0) / _cel
	var i := int(fx); var j := int(fz)
	if i < 0 or j < 0 or i >= _nx - 1 or j >= _nz - 1: return Vector2(-99, 999)
	var a := fx - i; var b := fz - j; var q := j * _nx + i
	return Vector2(lerpf(lerpf(_H[q], _H[q + 1], a), lerpf(_H[q + _nx], _H[q + _nx + 1], a), b),
		lerpf(lerpf(_D[q], _D[q + 1], a), lerpf(_D[q + _nx], _D[q + _nx + 1], a), b))

func _montanhas() -> void:
	var ce := Vector3(_x0 + _nx * _cel * .5, 0, _z0 + _nz * _cel * .5)
	for cam in 2:
		var g := Malha.new()
		var R := 950.0 + cam * 420.0
		var N := 72
		var hs := []
		for k in N:
			var a := TAU * k / N
			var h := 0.35 + 0.65 * absf(sin(a * 5.0 + cam * 2.0 + float(p.info.seed)) * cos(a * 3.0 + cam)) + rng.randf() * 0.35
			hs.append(h * float(t.serra) * (1.0 + cam * .6))
		var base := _cor("monte").lerp(_cor("hor"), 0.35 + cam * 0.28); var topo := Color("f6f8ff").lerp(_cor("hor"), .12 + cam * .16); var pico: float = hs.max(); var gelo: bool = t.estilo in ["neve", "pinheiro", "cereja"]
		var sd := Vector3(sin(cam + .8), .55, cos(cam + .8)).normalized(); var linhas := []
		for y in 5: # anéis do pé ao cume, cada ponto fora do lugar para formar facetas
			var an := []
			for k in N:
				var f := y / 4.0; var a := TAU * (k + (rng.randf() - .5) * .8 * float(y in [1, 2, 3]) + .5 * (y % 2)) / N
				var h0: float = lerpf(hs[k], hs[(k + 1) % N], .5 * (y % 2)); var rr := R + 150.0 * f * (1.0 + cam * .4) + (rng.randf() - .5) * 60.0 * float(y in [1, 2, 3])
				an.append(ce + Vector3(cos(a) * rr, -20.0 + h0 * f, sin(a) * rr))
			linhas.append(an)
		for y in 4:
			for k in N:
				var q := (k + 1) % N; var A: Vector3 = linhas[y][k]; var B: Vector3 = linhas[y][q]; var C: Vector3 = linhas[y + 1][k]; var D: Vector3 = linhas[y + 1][q]
				for tri in ([[A, B, C], [B, D, C]] if y % 2 == 0 else [[A, B, D], [A, D, C]]):
					var n := ((tri[1] - tri[0]) as Vector3).cross(tri[2] - tri[0]).normalized(); var para: Vector3 = ce - tri[0]; para.y = 0
					if n.dot(para) < 0: n = -n
					var l := .84 + .34 * clampf(n.dot(sd), -.4, 1.0); var alt: float = (tri[0].y + tri[1].y + tri[2].y) / 3.0 + 20.0
					var c := topo if gelo and alt > pico * (.52 + .12 * rng.randf()) else base
					g.pinta(Color(c.r * l, c.g * l, c.b * minf(1.05, l + .05)))
					var i0 := g.ver(tri[0], n); g.ver(tri[1], n); g.ver(tri[2], n); g.ix.append_array([i0, i0 + 1, i0 + 2, i0, i0 + 2, i0 + 1])
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.disable_fog = true
		add_child(g.no(m, false))

# ---------- vegetação e objetos ----------
func _k(c: Color, f: float) -> Color:
	var q := c.srgb_to_linear(); q.a = f
	return q

func _arvore(tipo: String) -> ArrayMesh:
	var g := Malha.new()
	match tipo:
		"redonda":
			g.pinta(_k(Color("6b4a33"), 0)); g.cone(Vector3.ZERO, Vector3(0, 2.6, 0), .32, .2, 6)
			g.pinta(_k(Color("3f8f3a"), .5)); g.esfera(Vector3(0, 4.0, 0), Vector3(2.0, 1.7, 2.0), 9, 6, .05, 1); g.esfera(Vector3(-1.3, 3.5, .5), Vector3(1.2, 1.0, 1.2), 7, 5, .05, 4); g.esfera(Vector3(1.2, 3.4, -.7), Vector3(1.25, 1.0, 1.2), 7, 5, .05, 6)
			g.pinta(_k(Color("57a845"), .8)); g.esfera(Vector3(.6, 5.3, .2), Vector3(1.5, 1.4, 1.5), 8, 6, .05, 2)
			g.pinta(_k(Color("74bf52"), 1)); g.esfera(Vector3(-.5, 5.9, -.3), Vector3(1.0, .9, 1.0), 7, 5, .05, 3)
		"pinheiro", "nevado":
			g.pinta(_k(Color("5a3f2e"), 0)); g.cone(Vector3.ZERO, Vector3(0, 1.8, 0), .28, .2, 6)
			for k in 4:
				var cc := Color("1f5a3c").lerp(Color("3f8a4a"), k / 3.0)
				g.pinta(_k(cc, .2 + k * .2)); g.cone(Vector3(0, 1.2 + k * 1.5, 0), Vector3(0, 3.7 + k * 1.55, 0), 2.0 - k * .42, 0.02, 8, true)
				if tipo == "nevado":
					g.pinta(_k(Color("f2f7ff"), .2 + k * .2)); g.cone(Vector3(0, 2.05 + k * 1.52, 0), Vector3(0, 3.8 + k * 1.55, 0), 1.42 - k * .30, 0.02, 8)
		"palmeira":
			g.pinta(_k(Color("8a6a48"), 0)); var q := Vector3.ZERO
			for k in 5:
				var nq := Vector3(.12 * k * k * .5, (k + 1) * 1.45, 0); g.cone(q, nq, .26 - k * .025, .235 - k * .025, 6); q = nq
			for k in 9:
				var a := TAU * k / 9.0; var d := Vector3(cos(a), 0, sin(a)); var l := Vector3(-d.z, 0, d.x) * .42
				g.pinta(_k(Color("3f9a3f") if k % 2 else Color("62b84a"), 1))
				var ca: float = .5 if k % 2 else .0; var m1 := q + d * 1.25 + Vector3.UP * (.65 - ca); var m2 := q + d * 2.5 + Vector3.UP * (.15 - ca * 1.4); var m3 := q + d * 3.3 - Vector3.UP * (1.0 + ca * 1.3); var dob := Vector3.UP * .16
				for w in [-1.0, 1.0]: # folha dobrada no meio
					g.quad(q + dob, m1 + dob, m1 + l * w, q + l * .3 * w, true); g.quad(m1 + dob, m2 + dob, m2 + l * .75 * w, m1 + l * w, true); g.quad(m2 + dob, m3, m3, m2 + l * .75 * w, true)
			g.pinta(_k(Color("7a4a24"), 1)); g.esfera(q - Vector3.UP * .25, Vector3(.35, .3, .35), 6, 4)
		"selva":
			g.pinta(_k(Color("5f4a38"), 0)); g.cone(Vector3.ZERO, Vector3(.4, 6.5, 0), .5, .28, 7)
			for k in 4:
				var a := k * 1.7; g.pinta(_k(Color("1f6a35").lerp(Color("55a83f"), k / 3.0), .7)); g.esfera(Vector3(cos(a) * 1.6 + .3, 6.6 + k * .55, sin(a) * 1.6), Vector3(2.3, 1.1, 2.3), 8, 5, .06, k)
		"cacto":
			g.pinta(_k(Color("3f7d46"), 0)); g.cone(Vector3.ZERO, Vector3(0, 3.6, 0), .38, .32, 8); g.esfera(Vector3(0, 3.6, 0), Vector3(.32, .3, .32), 8, 5)
			g.cone(Vector3(0, 1.6, 0), Vector3(1.0, 1.7, 0), .22, .22, 7); g.cone(Vector3(1.0, 1.6, 0), Vector3(1.0, 2.9, 0), .24, .2, 7); g.esfera(Vector3(1, 2.9, 0), Vector3(.2, .2, .2), 7, 4)
			g.cone(Vector3(0, 2.1, 0), Vector3(-.85, 2.2, 0), .2, .2, 7); g.cone(Vector3(-.85, 2.1, 0), Vector3(-.85, 3.1, 0), .22, .18, 7); g.esfera(Vector3(-.85, 3.1, 0), Vector3(.18, .18, .18), 7, 4)
		"rocha":
			g.pinta(_k(_cor("rocha"), 0)); g.esfera(Vector3(0, .5, 0), Vector3(1.6, 1.3, 1.4), 7, 5, .09, 5)
		"mesa":
			var cc := [Color("8f3f26"), Color("b85a34"), Color("cf7a48"), Color("a84c2c"), Color("d98c56")]
			for k in 5: g.pinta(_k(cc[k], 0)); g.cone(Vector3(0, k * 3.0 - 2, 0), Vector3(0, k * 3.0 + 1, 0), 9.0 - k * 1.1 + (k % 2) * .5, 8.4 - k * 1.1, 9, true)
		"arbusto":
			g.pinta(_k(_cor("ga").darkened(.18), .3)); g.esfera(Vector3(0, .4, 0), Vector3(.9, .6, .9), 7, 5, .08, 1); g.esfera(Vector3(.7, .3, .3), Vector3(.6, .45, .6), 6, 4, .08, 2)
		"capim":
			for k in 6:
				var a := k * 2.4; var d := Vector3(cos(a), 0, sin(a)); var l := Vector3(-d.z, 0, d.x) * .09; var o := d * .16 * (k % 3)
				g.pinta(_k(_cor("gb").lerp(_cor("ga"), k / 6.0).darkened(.10), .9)); g.quad(o - l, o + d * .22 + Vector3.UP * (.55 + .12 * (k % 3)), o + d * .22 + Vector3.UP * (.55 + .12 * (k % 3)), o + l, true)
		"flor":
			for k in 5:
				var o := Vector3(cos(k * 2.4), 0, sin(k * 2.4)) * (.25 + k * .13); var h := Vector3.UP * (.35 + .1 * (k % 3))
				g.pinta(_k(Color("3f8f3a"), .3)); g.quad(o - Vector3(.03, 0, 0), o + h, o + h, o + Vector3(.03, 0, 0), true)
				g.pinta(_k([Color("ff5f8a"), Color("ffd23a"), Color("ffffff")][k % 3], .8)); g.esfera(o + h, Vector3(.13, .09, .13), 5, 2)
		"poste":
			g.pinta(_k(Color("3a4162"), 0)); g.cone(Vector3.ZERO, Vector3(0, 7.5, 0), .13, .09, 6); g.caixa(Vector3(0, 7.5, -1.1), Vector3(.14, .12, 2.4))
		_: Cenario.arvore(self, g, tipo)
	return g.mesh()

func _espalhar(me: ArrayMesh, mat: Material, qtd: int, dmin: float, dmax: float, esc: Vector2, sombra := true, junto := 0.0) -> void:
	var tr: Array[Transform3D] = []
	qtd = int(qtd * [.45, .7, 1.0, 1.2][detalhe])
	var tent := 0
	while tr.size() < qtd and tent < qtd * 6:
		tent += 1
		var s := rng.randf() * p.L
		var lado := -1.0 if rng.randf() < 0.5 else 1.0
		var d := lado * lerpf(dmin, dmax, pow(rng.randf(), 1.7))
		if junto > 0.0 and _hgt.get_noise_2d(s * 3.0, d * 2.0) < junto: continue
		var q := p.ponto(s, d)
		var h := altura(q.x, q.z)
		if h.y < dmin - 1.0 or h.x < _nivel + .6: continue
		# reta principal: reserva espaço para boxes e arquibancadas
		if (s < 150.0 or s > p.L - 190.0) and absf(d) < 36.0: continue
		var y := h.x
		if h.y < 27.0 and absf(h.y - absf(d)) > 3.0: continue   # mais perto de outro trecho, que tem outra altura
		if h.y < 27.0: y = _altura_fita(h.y, p.ponto(s).y)
		q.y = y - .1
		var e := rng.randf_range(esc.x, esc.y)
		tr.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(e, e * rng.randf_range(.88, 1.15), e)), q))
	_multi(me, mat, tr, sombra, [], [], 190.0 if dmax < 40.0 else (520.0 if detalhe < 2 else 0.0))

func _altura_fita(d: float, y: float) -> float:
	if d < 12.5: return y - .12
	if d < 17.0: return y + lerpf(-.12, -.5, (d - 12.5) / 4.5)
	return y + lerpf(-.5, -2.2, clampf((d - 17.0) / 8.0, 0, 1))

func _multi(me: Mesh, mat: Material, tr: Array[Transform3D], sombra := true, cores: Array = [], custom: Array = [], alcance := 0.0) -> void:
	if tr.is_empty(): return
	# divide em blocos para a câmera descartar o que está fora da tela
	var blocos := {}
	for i in tr.size():
		var k := Vector2i(int(floorf(tr[i].origin.x / 170.0)), int(floorf(tr[i].origin.z / 170.0)))
		if not blocos.has(k): blocos[k] = []
		blocos[k].append(i)
	for k in blocos:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = cores.size() > 0; mm.use_custom_data = custom.size() > 0
		mm.mesh = me
		mm.instance_count = blocos[k].size()
		for j in blocos[k].size():
			var i: int = blocos[k][j]
			mm.set_instance_transform(j, tr[i])
			if cores.size() > 0: mm.set_instance_color(j, cores[i])
			if custom.size() > 0: mm.set_instance_custom_data(j, custom[i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm; mi.material_override = mat; mi.visibility_range_end = alcance
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)

func _predios(qtd: int, dmin: float, dmax: float, hmin: float, hmax: float, paleta: Array) -> void:
	var tr: Array[Transform3D] = []; var cs := []; var cu := []
	var postos: Array[Vector3] = []
	var tent := 0
	while tr.size() < qtd and tent < qtd * 8:
		tent += 1
		var s := rng.randf() * p.L
		var d := (-1.0 if rng.randf() < 0.5 else 1.0) * lerpf(dmin, dmax, rng.randf())
		if (s < 150.0 or s > p.L - 190.0) and absf(d) < 46.0: continue
		var q := p.ponto(s, d)
		var h := altura(q.x, q.z)
		if h.y < dmin - 2.0 or h.x < _nivel + .8: continue
		var ruim := false
		for o in postos:
			if Vector2(o.x - q.x, o.z - q.z).length() < 23.0: ruim = true; break
		if ruim: continue
		postos.append(q)
		var alt := lerpf(hmin, hmax, pow(rng.randf(), 1.8))
		var ty := Vector3(rng.randf_range(12, 19), alt, rng.randf_range(12, 19))
		var b := Basis.looking_at(p.direita(s), Vector3.UP)
		tr.append(Transform3D(b * Basis.from_scale(ty), Vector3(q.x, h.x + alt * .5 - 2.0, q.z)))
		var id := rng.randf()
		cs.append(paleta[rng.randi() % paleta.size()].srgb_to_linear()); cu.append(Color(id, 0, 0))
		if alt > 26.0: # topo recuado
			tr.append(Transform3D(b * Basis.from_scale(Vector3(ty.x * .62, 7, ty.z * .62)), Vector3(q.x, h.x + alt + 1.2, q.z)))
			cs.append(cs[-1]); cu.append(Color(id * .4, 0, 0))
	var bm := BoxMesh.new(); bm.size = Vector3.ONE
	_multi(bm, _sh("predio", {"noite": _noite()}), tr, false, cs, cu)

func _natureza() -> void:
	var mv := _sh("planta"); mats_vento.append(mv)
	var claros := [Color("f0e6d6"), Color("e8b89a"), Color("cfe0ea"), Color("f4d48a"), Color("dfe6ee"), Color("e79a86")]
	if t.estilo not in ["cidade", "neve", "porto", "vulcao", "lua"]: _espalhar(_arvore("capim"), mv, 700, 12.6, 34, Vector2(.8, 1.7), false)
	if t.estilo in ["costa", "pinheiro", "selva", "campo", "cereja", "parque"]: _espalhar(_arvore("flor"), mv, 260, 12.8, 30, Vector2(.8, 1.5), false, -.05)
	match t.estilo:
		"costa":
			_espalhar(_arvore("palmeira"), mv, 170, 15, 90, Vector2(.9, 1.35))
			_espalhar(_arvore("redonda"), mv, 150, 24, 170, Vector2(.9, 1.5), true, -.1)
			_espalhar(_arvore("arbusto"), mv, 160, 14, 60, Vector2(.7, 1.3), false)
			_predios(60, 48, 170, 12, 62, claros)
		"pinheiro":
			_espalhar(_arvore("pinheiro"), mv, 620, 17, 175, Vector2(.9, 1.9), true, -.15)
			_espalhar(_arvore("rocha"), mv, 90, 16, 120, Vector2(.5, 1.8))
			_espalhar(_arvore("arbusto"), mv, 140, 14, 50, Vector2(.7, 1.3), false)
			_predios(9, 45, 110, 7, 11, [Color("c98a5a"), Color("e8d8c0")])
		"deserto":
			_espalhar(_arvore("cacto"), mv, 170, 15, 130, Vector2(.8, 1.5))
			_espalhar(_arvore("rocha"), mv, 200, 14, 150, Vector2(.4, 2.2))
			_espalhar(_arvore("mesa"), mv, 26, 62, 190, Vector2(.8, 1.9), false)
		"cidade":
			_predios(170, 27, 180, 14, 95, [Color("2a3052"), Color("3a3566"), Color("232a45"), Color("453a5e")])
			_espalhar(_arvore("palmeira"), mv, 70, 15, 24, Vector2(.8, 1.1), false)
		"neve":
			_espalhar(_arvore("nevado"), mv, 560, 17, 175, Vector2(.9, 1.8), true, -.15)
			_espalhar(_arvore("rocha"), mv, 90, 16, 120, Vector2(.5, 1.8))
			_predios(8, 45, 100, 7, 10, [Color("a8623c"), Color("8a4a34")])
		"selva":
			_espalhar(_arvore("selva"), mv, 420, 18, 160, Vector2(.9, 1.7), true, -.2)
			_espalhar(_arvore("palmeira"), mv, 180, 15, 90, Vector2(.8, 1.3))
			_espalhar(_arvore("arbusto"), mv, 320, 13, 60, Vector2(.8, 1.9), false)
		_: Cenario.natureza(self, mv)

func _detalhes() -> void:
	# placas de freada, pneus nas curvas, outdoors e luzes
	var g := Malha.new(); var luz := Malha.new()
	for i in range(0, p.n, 2):
		var k := p.curva[i]
		if absf(k) > 0.016:
			var lado := -signf(k)
			var q := p.ponto(i * p.ds, lado * 10.6)
			var ba := Basis.looking_at(p.tan[i], Vector3.UP)
			g.pinta(Color("e8261c") if (i / 2) % 2 == 0 else Color("f4f6fa"))
			g.caixa(q + Vector3.UP * .45, Vector3(.9, 1.0, p.ds * 1.9), ba)
			var viz := p.curva[posmod(i - 4, p.n)]
			if absf(viz) <= 0.016: # entrada da curva: seta
				var s := i * p.ds + 22.0
				var c := p.ponto(s, lado * 13.4); var bb := Basis.looking_at(p.frente(i * p.ds), Vector3.UP)
				g.pinta(Color("141824")); g.caixa(c + Vector3.UP * 2.2, Vector3(5.6, 2.2, .2), bb)
				luz.pinta(Color("ffd23a"))
				for w in 3:
					var x := (w - 1) * 1.6; var dx := signf(k) * .55
					var a := func(px, py): return c + bb * Vector3(px, 2.2 + py, .14)
					luz.quad(a.call(x - dx, .75), a.call(x, .75), a.call(x + dx, 0), a.call(x, 0), true)
					luz.quad(a.call(x, 0), a.call(x + dx, 0), a.call(x, -.75), a.call(x - dx, -.75), true)
	var pal := [Color("1746c7"), Color("e8261c"), Color("0fa37a"), Color("f2b01e"), Color("7a35e8")]
	var nomes := ["VOLTZ", "PNEUS TITÃ", "GUARANÁ ZÁS", "NIMBUS", "BANCO ÁPICE", "TURBINA"]
	var s := 190.0; var w := 0
	while s < p.L - 230.0:
		var lado := -1.0 if w % 2 == 0 else 1.0
		if absf(p.curva_em(s)) < 0.008:
			var c := p.ponto(s, lado * 17.0); var bb := Basis.looking_at(p.frente(s), Vector3.UP) * Basis(Vector3.UP, lado * .35)
			if not _perto_da_pista(c, 13.0):
				g.pinta(Color("20242f"))
				for x in [-3.2, 3.2]: g.caixa(c + bb * Vector3(x, 1.6, 0), Vector3(.25, 4.6, .25), bb)
				g.pinta(pal[w % 5]); g.caixa(c + bb * Vector3(0, 4.6, 0), Vector3(8.4, 2.8, .25), bb)
				var l := _letreiro(nomes[w % 6], 1.5, Color.WHITE); add_child(l); l.transform = Transform3D(bb, c + bb * Vector3(0, 4.6, .16))
			w += 1
		s += 118.0
	add_child(g.no(_vc())); 
	var ml := StandardMaterial3D.new(); ml.vertex_color_use_as_albedo = true; ml.vertex_color_is_srgb = true; ml.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	add_child(luz.no(ml, false))
	if _noite() > 0:
		var tr: Array[Transform3D] = []; var lu := Malha.new()
		for i in range(0, p.n, 9):
			var lado := -1.0 if (i / 9) % 2 == 0 else 1.0
			var q := p.pos[i] + p.dir[i] * lado * 12.4
			var b := Basis.looking_at(-p.dir[i] * lado, Vector3.UP)
			tr.append(Transform3D(b, q)); lu.caixa(q + b * Vector3(0, 7.4, -2.0), Vector3(.5, .1, 1.3), b)
		_multi(_arvore("poste"), _sh("planta", {"vento": 0.0}), tr, false)
		add_child(lu.no(_emis(Color("cfe0ff"), 2.5), false))
	elif t.estilo == "costa":
		_roda_gigante(p.ponto(p.L * .5, 0) + Vector3(-120, 0, 90))
	if _noite() == 0 and not t.estilo in ["lua", "vulcao"]: _baloes()
	_marco()

# ---------- marco de cada pista ----------
## Lugar livre à frente da reta: longe do asfalto e perto o bastante para ser visto.
func _vista_livre(s: float, folga := 48.0, voltas := 0) -> Vector3:
	var o := p.ponto(s, 0); var f := p.frente(s); var d := p.direita(s)
	for q in [[230, -40], [230, 55], [270, -80], [270, 90], [190, -90], [190, 100], [310, 0], [150, -120], [150, 130], [90, -110], [90, 110]]:
		var c: Vector3 = o + f * q[0] + d * q[1]; var h := altura(c.x, c.z)
		if h.y > folga and h.y < 210.0: c.y = maxf(h.x, _nivel_agua()) - 1.5; return c
	return _vista_livre(s + p.L * .17, folga, voltas + 1) if voltas < 5 else Vector3.INF
func _nivel_agua() -> float: return float(t.nivel) if t.agua != "" else -90.0
## Partículas soltas no ar (brasas, fumaça), presas ao cenário.
func _part_ar(n: int, cor: Color, tam: float) -> CPUParticles3D:
	var q := CPUParticles3D.new(); q.amount = n; q.lifetime = 5.0; q.preprocess = 5.0; q.local_coords = true; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; q.emission_sphere_radius = 60.0
	q.direction = Vector3.UP; q.spread = 40; q.initial_velocity_min = 1; q.initial_velocity_max = 4; q.gravity = Vector3(0, .5, 0); q.scale_amount_min = .5; q.scale_amount_max = 1.2; q.color = cor
	var me := QuadMesh.new(); me.size = Vector2.ONE * tam * (1.0 if tam > 5.0 else .35); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.billboard_keep_scale = true; m.vertex_color_use_as_albedo = true; m.albedo_texture = Corrida3D.fofo(); me.material = m; q.mesh = me
	var gr := Gradient.new(); gr.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color(1, 1, 1, 0)]); gr.offsets = PackedFloat32Array([0, .25, 1]); q.color_ramp = gr
	add_child(q); q.position = p.ponto(70.0) + Vector3.UP * 6; return q
func _roda(n: Node3D, eixo: Vector3, seg: float) -> void:
	var b := n.basis; n.create_tween().set_loops().tween_method(func(a): n.basis = b * Basis(eixo, a), 0.0, TAU, seg)
func _marco() -> void:
	var c := _vista_livre(70.0)
	if c == Vector3.INF: return
	var olho := p.ponto(70.0, 0) - c; olho.y = 0; var ba := Basis.looking_at(-olho.normalized(), Vector3.UP)   # +Z do marco olha para a reta
	var n := Node3D.new(); n.transform = Transform3D(ba, c); add_child(n); var g := Malha.new()
	match String(p.info.tema):
		"costa": # farol listrado e veleiros
			g.pinta(Color("8a7f8f")); g.cone(Vector3(0, -6, 0), Vector3(0, 3, 0), 13, 9, 10, true)
			for i in 6: g.pinta(Color("ff4b4b") if i % 2 == 0 else Color("fff6e6")); g.cone(Vector3(0, 3 + i * 6, 0), Vector3(0, 9 + i * 6, 0), 6.0 - i * .45, 5.55 - i * .45, 18)
			g.pinta(Color("2b2240")); g.cone(Vector3(0, 39, 0), Vector3(0, 40, 0), 5.2, 5.2, 18, true); g.cone(Vector3(0, 45, 0), Vector3(0, 49.5, 0), 4.2, .2, 14); g.pinta(Color("ffe27a")); g.cone(Vector3(0, 40, 0), Vector3(0, 45, 0), 2.8, 2.8, 14)
			var fe := 0
			for i in 260:
				if fe >= 7: break
				var q := p.ponto(rng.randf() * p.L, 0) + Vector3(rng.randf_range(-190, 190), 0, rng.randf_range(-190, 190)); var h := altura(q.x, q.z)
				if h.y < 32.0 or h.x > _nivel_agua() - .8 or h.x < -60.0: continue
				fe += 1; var b := Malha.new(); b.pinta(Color("fff6e6")); b.caixa(Vector3(0, .5, 0), Vector3(3, 1.6, 9)); b.pinta(Color("7a4a2c")); b.cone(Vector3(0, 1, 0), Vector3(0, 14, 0), .2, .12, 5)
				b.pinta([Color("ff4b4b"), Color("ffc21a"), Color("ff4b8b"), Color("fff6e6")][fe % 4]); b.quad(Vector3(0, 13.5, -.2), Vector3(0, 2.4, -.2), Vector3(0, 2.4, -5), Vector3(0, 2.4, -5), true); b.pinta(Color("fff6e6")); b.quad(Vector3(0, 12, .3), Vector3(0, 2.4, 4.2), Vector3(0, 2.4, .3), Vector3(0, 2.4, .3), true)
				var bn := b.no(_vc(), false); bn.position = Vector3(q.x, _nivel_agua(), q.z); bn.rotation = Vector3(0, rng.randf() * TAU, -.07); add_child(bn)
				var tw := bn.create_tween().set_loops(); tw.tween_property(bn, "rotation:z", .07, 2.4 + fe * .2).set_trans(Tween.TRANS_SINE); tw.tween_property(bn, "rotation:z", -.07, 2.4 + fe * .2).set_trans(Tween.TRANS_SINE)
		"serra": # cataventos gigantes
			for i in 5:
				var q := c + ba * Vector3((i - 2) * 34.0, 0, -absf(i - 2) * 9.0 - (i % 2) * 16.0); var h := altura(q.x, q.z); q.y = maxf(h.x, c.y) - 1.0
				if h.y < 34.0: continue
				var tr := Malha.new(); tr.pinta(Color("fff6e6")); tr.cone(Vector3.ZERO, Vector3(0, 44, 0), 1.8, 1.0, 12); tr.pinta(Color("ff4b4b")); tr.cone(Vector3(0, 36, 0), Vector3(0, 39, 0), 1.22, 1.17, 12); tr.pinta(Color("e4dcec")); tr.caixa(Vector3(0, 44.6, -.6), Vector3(2, 2.2, 5))
				var tn := tr.no(_vc(), false); tn.transform = Transform3D(ba, q); add_child(tn); var pa := Malha.new(); pa.pinta(Color("ff4b4b")); pa.esfera(Vector3.ZERO, Vector3(1.2, 1.2, 1.2), 8, 6)
				for k in 3: var bk := Basis(Vector3.BACK, TAU * k / 3); pa.pinta(Color("fff6e6")); pa.caixa(bk * Vector3(0, 9, 0), Vector3(1.9, 17, .3), bk, .35); pa.pinta(Color("ff4b4b")); pa.caixa(bk * Vector3(0, 16.4, 0), Vector3(.9, 2.4, .34), bk, .8)
				var pn := pa.no(_vc(), false); pn.position = Vector3(0, 44.6, 2.6); tn.add_child(pn); pn.rotation.z = i * .7; _roda(pn, Vector3.BACK, 5.0 + i * .6)
		"canion": # viaduto com trem a vapor
			g.pinta(Color("7a3f2a"))
			for i in 15:
				var x := (i - 7) * 20.0; var no := n.transform * Vector3(x, 0, 0)
				if _perto_da_pista(no, 15.0): continue   # o viaduto passa por cima, sem pilar no asfalto
				g.caixa(Vector3(x, 7, 0), Vector3(2.2, 30, 3.2), Basis.IDENTITY, .7); g.tubo([Vector3(x, 6, 0), Vector3(x + 10, 20, 0), Vector3(x + 20, 6, 0)], .6, 4)
			g.pinta(Color("5a2c20")); g.caixa(Vector3(0, 22.6, 0), Vector3(300, 1.6, 5.4)); g.pinta(Color("e8b07a")); g.caixa(Vector3(0, 23.6, 2.6), Vector3(300, .4, .3))
			var tr := Malha.new(); tr.pinta(Color("d23145")); tr.caixa(Vector3(-2.5, 3.6, 0), Vector3(5, 5.2, 4.2)); tr.pinta(Color("1a0f2e")); tr.cone(Vector3(0, 2.8, 0), Vector3(8, 2.8, 0), 1.9, 1.9, 12, true); tr.cone(Vector3(6.5, 4, 0), Vector3(6.5, 7, 0), .6, 1.1, 10); tr.caixa(Vector3(2, .8, 0), Vector3(14, 1.4, 3.6)); tr.pinta(Color("ffc21a")); tr.cone(Vector3(8, 2.8, 0), Vector3(8.4, 2.8, 0), 1.0, .9, 10, true); tr.caixa(Vector3(-2.5, 6.4, 0), Vector3(5.8, .5, 4.8))
			for i in 5: tr.pinta([Color("2f7bff"), Color("ffb01f"), Color("17b8a8")][i % 3]); tr.caixa(Vector3(-13.5 - i * 13.0, 3.4, 0), Vector3(11.6, 4.4, 4)); tr.pinta(Color("fff6e6")); tr.caixa(Vector3(-13.5 - i * 13.0, 4.1, 2.02), Vector3(9.6, 1.3, .1)); tr.pinta(Color("1a0f2e")); tr.caixa(Vector3(-13.5 - i * 13.0, .8, 0), Vector3(12.6, 1.0, 3.2))
			var tn := tr.no(_vc(), false); tn.position = Vector3(-60, 23.4, 0); n.add_child(tn); var tw := tn.create_tween().set_loops(); tw.tween_property(tn, "position:x", 135.0, 13.0).from(-75.0); tw.tween_property(tn, "scale", Vector3.ONE * .01, .4); tw.tween_interval(5.0); tw.tween_property(tn, "position:x", -75.0, .01); tw.tween_property(tn, "scale", Vector3.ONE, .4)
		"neon": # dirigível com letreiro e torre de anéis
			g.pinta(Color("241a52")); g.cone(Vector3(0, -4, 0), Vector3(0, 74, 0), 7, 2.2, 10); var lu := Malha.new()
			for i in 6: var r := 13.0 - i * 1.5; var ar := []; for k in 25: ar.append(Vector3(cos(TAU * k / 24) * r, 24 + i * 9, sin(TAU * k / 24) * r)); if i < 6: lu.tubo(ar, .55, 4)
			n.add_child(lu.no(_emis(Color("16d8ff"), 2.0), false))
			var bl := Node3D.new(); add_child(bl); var ce := p.ponto(p.L * .3, 0) * .5 + p.ponto(p.L * .8, 0) * .5; bl.position = Vector3(ce.x, 78, ce.z); var b := Malha.new(); b.pinta(Color("ff2f92")); b.esfera(Vector3(150, 0, 0), Vector3(8, 8, 23), 16, 10); b.pinta(Color("2a1470")); b.caixa(Vector3(150, -8.6, 0), Vector3(4, 2.6, 9)); b.pinta(Color("16d8ff")); b.caixa(Vector3(150, 0, 21), Vector3(.8, 15, 6)); b.caixa(Vector3(150, 0, 21), Vector3(15, .8, 6))
			bl.add_child(b.no(_vc(), false)); for l in [-1, 1]: var le := _letreiro("PILOTO ZERO", 5.0, Color("fff6e6")); bl.add_child(le); le.transform = Transform3D(Basis(Vector3.UP, l * PI / 2), Vector3(150 + l * 8.4, .4, 0))
			_roda(bl, Vector3.UP, 95.0)
		"neve": # castelo de gelo e teleférico
			for q in [[0, 0, 9, 34], [-15, 3, 6, 24], [15, 3, 6, 24], [-26, 8, 5, 17], [26, 8, 5, 17]]:
				g.pinta(Color("a9dcf7")); g.cone(Vector3(q[0], -4, q[1]), Vector3(q[0], q[3], q[1]), q[2], q[2] * .82, 8); g.pinta(Color("ff4b8b") if q[0] == 0 else Color("5a7fe0")); g.cone(Vector3(q[0], q[3], q[1]), Vector3(q[0], q[3] * 1.62, q[1]), q[2] * 1.15, .1, 8); g.pinta(Color("fff6e6")); g.cone(Vector3(q[0], q[3] - .8, q[1]), Vector3(q[0], q[3] + .4, q[1]), q[2] * 1.1, q[2] * 1.18, 8)
			g.pinta(Color("8fc8ee")); g.caixa(Vector3(0, 5, 6), Vector3(52, 18, 5)); g.pinta(Color("3a5fb0")); g.caixa(Vector3(0, 4, 8.6), Vector3(7, 14, .5)); g.pinta(Color("ffe27a")); for x in [-19, -11, 11, 19]: g.caixa(Vector3(x, 8, 8.6), Vector3(2.2, 4.4, .4))
			g.pinta(Color("4a5578")); var a := Vector3(34, 32, 12); var z := Vector3(150, 74, -40)
			for f in [0.0, .5, 1.0]: var q := a.lerp(z, f); g.cone(Vector3(q.x, -20, q.z), q, 1.2, .7, 6)
			g.tubo([a, z], .18, 4)
			for i in 4:
				var cb := Malha.new(); cb.pinta([Color("ff4b4b"), Color("ffc21a")][i % 2]); cb.caixa(Vector3(0, -6, 0), Vector3(4, 4, 4)); cb.pinta(Color("e8f6ff")); cb.caixa(Vector3(0, -5.6, 0), Vector3(4.1, 1.6, 4.1)); cb.pinta(Color("4a5578")); cb.caixa(Vector3(0, -2, 0), Vector3(.3, 4, .3))
				var cn := cb.no(_vc(), false); n.add_child(cn); cn.position = a.lerp(z, i / 4.0); cn.create_tween().set_loops().tween_method(func(f): var u := fposmod(f + i * .25, 1.0); cn.position = a.lerp(z, u), 0.0, 1.0, 46.0)
		"selva": # pirâmide em degraus com tochas e araras
			for i in 7: var w := 52.0 - i * 6.6; g.pinta(Color("c9b88a") if i % 2 == 0 else Color("b3a273")); g.caixa(Vector3(0, -1 + i * 5.4, 0), Vector3(w, 5.4, w), Basis.IDENTITY, .95); g.pinta(Color("4fa84a")); g.caixa(Vector3(-w * .3, 1.75 + i * 5.4, w * .47), Vector3(w * .24, .5, 1.6))
			g.pinta(Color("8f7f58")); g.caixa(Vector3(0, 38, 0), Vector3(9, 7, 9)); g.pinta(Color("ffc21a")); g.caixa(Vector3(0, 42.4, 0), Vector3(11, 1.8, 11)); g.pinta(Color("1a0f2e")); g.caixa(Vector3(0, 37.4, 4.6), Vector3(3.4, 5, .2))
			g.pinta(Color("dccb9c")); for i in 24: g.caixa(Vector3(0, i * 1.5 - 1, 28.6 - i * 1.02), Vector3(9, 1.5, 1.6))
			var fo := Malha.new(); for x in [-6.5, 6.5]: fo.cone(Vector3(x, 36, 8), Vector3(x, 41, 8), 1.3, .1, 8)
			n.add_child(fo.no(_emis(Color("ff8a1f"), 2.0), false))
			var av := Node3D.new(); av.position = Vector3(0, 52, 0); n.add_child(av); var am := Malha.new()
			for i in 9: var q := Vector3(26 + (i % 3) * 5, sin(i * 2.1) * 5, 0).rotated(Vector3.UP, i * .23); am.pinta([Color("ff4b4b"), Color("2f7bff"), Color("ffc21a")][i % 3]); am.quad(q, q + Vector3(-3, 1.2, 1), q + Vector3(-2.6, 1.0, 2), q + Vector3(0, 0, 1.4), true); am.quad(q, q + Vector3(3, 1.2, 1), q + Vector3(2.6, 1.0, 2), q + Vector3(0, 0, 1.4), true)
			av.add_child(am.no(_vc(), false)); _roda(av, Vector3.UP, 16.0)
		_: Cenario.marco(self, n, g)
	if not g.v.is_empty(): n.add_child(g.no(_vc(), false))

func _roda_gigante(q: Vector3) -> void:
	for tent in 12:
		var h := altura(q.x, q.z)
		if h.y > 40.0 and h.x > -2.0: q.y = h.x; break
		q = p.ponto(rng.randf() * p.L, (-1.0 if tent % 2 else 1.0) * 70.0)
	var g := Malha.new(); g.pinta(Color("f4f6fa"))
	var ce := q + Vector3.UP * 26.0
	var pr := ce
	for k in 25:
		var a := TAU * k / 24.0; var z := ce + Vector3(cos(a) * 22, sin(a) * 22, 0)
		if k > 0: g.cone(pr, z, .35, .35, 5)
		if k % 2 == 0:
			g.cone(ce, z, .14, .14, 4)
			g.pinta([Color("e8261c"), Color("ffcf2e"), Color("1f8fe0"), Color("ff5fae")][k / 2 % 4]); g.caixa(z - Vector3.UP * 1.4, Vector3(2, 2, 2)); g.pinta(Color("f4f6fa"))
		pr = z
	for x in [-9, 9]: g.cone(q + Vector3(x, -2, 2), ce, .6, .5, 6)
	add_child(g.no(_vc(), false))

func _baloes() -> void:
	for k in 4:
		var g := Malha.new()
		var pal: Array = [[Color("ff5a3d"), Color("ffd23a")], [Color("1f8fe0"), Color("f4f6fa")], [Color("8a3ffc"), Color("d8ff3e")], [Color("0fa37a"), Color("ffe9b0")]][k]
		for w in 8:
			var a0 := TAU * w / 8.0; var a1 := TAU * (w + 1) / 8.0
			g.pinta(pal[w % 2])
			var ant := []
			for y in 8:
				var f := y / 7.0; var r := sin(pow(f, .8) * PI * .93 + .12) * 6.5; var h := f * 16.0 - 4.0
				var li := [Vector3(cos(a0) * r, h, sin(a0) * r), Vector3(cos(a1) * r, h, sin(a1) * r)]
				if y > 0: g.quad(ant[0], ant[1], li[1], li[0], true)
				ant = li
		g.pinta(Color("7a4a24")); g.caixa(Vector3(0, -6.6, 0), Vector3(1.8, 1.4, 1.8))
		for x in [-.8, .8]: g.cone(Vector3(x, -6, x), Vector3(x * 1.6, -3.6, x * 1.6), .05, .05, 3)
		var n := g.no(_vc(), false)
		var q := p.ponto(p.L * (k + .4) / 4.0, 0)
		n.position = q + Vector3(rng.randf_range(-90, 90), rng.randf_range(48, 85), rng.randf_range(-90, 90))
		n.name = "Balao%d" % k
		add_child(n)
		var tw := n.create_tween().set_loops()
		tw.tween_property(n, "position:y", n.position.y + 5.0, 6.0 + k).set_trans(Tween.TRANS_SINE)
		tw.tween_property(n, "position:y", n.position.y, 6.0 + k).set_trans(Tween.TRANS_SINE)
