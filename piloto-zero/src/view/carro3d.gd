class_name Carro3D
extends Node3D
## Monoposto construído por código. A frente aponta para -Z.

static var _corpos := {}
static var _traco: ShaderMaterial
static var _roda_f: ArrayMesh
static var _roda_t: ArrayMesh
var mat: ShaderMaterial
var mat_roda: ShaderMaterial
var corpo: MeshInstance3D
var rodas: Array[MeshInstance3D] = []
var pivos: Array[Node3D] = []
var caixa: Node3D          # balança com a suspensão
var _ang := 0.0
var _assin := ""

const EIXO_F := -1.62
const EIXO_T := 1.38
const RODA_X_F := 0.86
const RODA_X_T := 0.84
const RAIO := 0.37

func _init() -> void:
	mat = ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/carro.gdshader")
	mat_roda = ShaderMaterial.new()
	mat_roda.shader = preload("res://assets/shaders/roda.gdshader")
	if _traco == null: _traco = ShaderMaterial.new(); _traco.shader = preload("res://assets/shaders/contorno.gdshader")
	mat.next_pass = _traco; mat_roda.next_pass = _traco
	caixa = Node3D.new()
	add_child(caixa)
	corpo = MeshInstance3D.new()
	corpo.material_override = mat
	caixa.add_child(corpo)
	if _roda_f == null:
		_roda_f = _roda(0.33)
		_roda_t = _roda(0.43)
	for i in 4:
		var pv := Node3D.new()
		var lado := -1.0 if i % 2 == 0 else 1.0
		pv.position = Vector3(lado * (RODA_X_F if i < 2 else RODA_X_T), RAIO, EIXO_F if i < 2 else EIXO_T)
		add_child(pv)
		var r := MeshInstance3D.new()
		r.mesh = _roda_f if i < 2 else _roda_t
		r.material_override = mat_roda
		if lado < 0: pv.rotation.y = 0.0
		pv.add_child(r)
		pivos.append(pv)
		rodas.append(r)
	formato(1, 1)

## Formato das asas conforme o grau da peça (0 = sem peça).
func formato(g_t: int, g_d: int) -> void:
	var t := 0 if g_t <= 0 else (1 if g_t < 4 else (2 if g_t < 7 else 3))
	var d := 0 if g_d <= 0 else (1 if g_d < 4 else (2 if g_d < 7 else 3))
	var k := "%d_%d" % [t, d]
	if k == _assin: return
	_assin = k
	if not _corpos.has(k): _corpos[k] = _corpo(t, d)
	corpo.mesh = _corpos[k]

func cores(c1: Color, c2: Color, c3: Color, padrao := 1) -> void:
	for p in [["c1", c1], ["c2", c2], ["c3", c3], ["padrao", padrao], ["c_asa_t", c1], ["c_asa_d", c2], ["c_motor", c2], ["c_lado", c1]]:
		mat.set_shader_parameter(p[0], p[1])
	mat_roda.set_shader_parameter("aro", c3.lerp(Color("aeb6c8"), 0.5))

## Aplica pintura e peças do jogador (a cor do grau aparece em cada parte).
func do_jogador() -> void:
	var p := Jogo.pintura()
	cores(p.c1, p.c2, p.c3, p.padrao)
	var e: Dictionary = Jogo.d.equip
	var g := func(s): return e[s].g if e.has(s) else 0
	formato(g.call("asa_t"), g.call("asa_d"))
	var ct := func(s, base): return Dados.GRAU_COR[g.call(s)] if g.call(s) >= 2 else base
	mat.set_shader_parameter("c_asa_t", ct.call("asa_t", p.c1))
	mat.set_shader_parameter("c_asa_d", ct.call("asa_d", p.c2))
	mat.set_shader_parameter("c_motor", ct.call("motor", p.c2))
	mat.set_shader_parameter("c_lado", ct.call("carro", p.c1))
	mat_roda.set_shader_parameter("aro", Dados.GRAU_COR[maxi(1, g.call("pneus"))])

func pneu(cor: Color) -> void:
	mat_roda.set_shader_parameter("anel", cor)

func brilho(c: Color, f: float) -> void:
	mat.set_shader_parameter("brilho", Color(c.r, c.g, c.b, f))

func animar(dt: float, v: float, volante: float, inclina := 0.0, mergulho := 0.0) -> void:
	_ang = fposmod(_ang - v / RAIO * dt, TAU)
	for i in 4:
		rodas[i].rotation.x = _ang
		if i < 2: pivos[i].rotation.y = lerpf(pivos[i].rotation.y, volante, minf(1.0, dt * 10.0))
	mat_roda.set_shader_parameter("giro", clampf(v / 25.0, 0.0, 1.0))
	var t := Time.get_ticks_msec() * 0.001
	var vib := sin(t * 61.0) * 0.004 * clampf(v / 60.0, 0.0, 1.0)
	caixa.rotation.z = lerpf(caixa.rotation.z, inclina, minf(1.0, dt * 7.0))
	caixa.rotation.x = lerpf(caixa.rotation.x, mergulho, minf(1.0, dt * 6.0))
	caixa.position.y = vib

static func _roda(larg: float) -> ArrayMesh:
	var m := Malha.new()
	# perfil torneado: [x, raio, parte]
	var h := larg * 0.5
	var perfil := [[-h * 0.55, 0.0, 2], [-h * 0.75, 0.20, 2], [-h * 0.96, 0.235, 2], [-h * 0.98, 0.25, 0], [-h, 0.268, 0], [-h, 0.272, 1], [-h, 0.300, 1], [-h, 0.304, 0], [-h * 0.92, 0.345, 0], [-h * 0.72, 0.37, 0],
		[h * 0.72, 0.37, 0], [h * 0.92, 0.345, 0], [h, 0.304, 0], [h, 0.300, 1], [h, 0.272, 1], [h, 0.268, 0], [h * 0.98, 0.25, 0], [h * 0.96, 0.235, 2], [h * 0.75, 0.20, 2], [h * 0.55, 0.0, 2]]
	var N := 20
	for i in perfil.size() - 1:
		var a = perfil[i]; var b = perfil[i + 1]
		m.parte(a[2] if a[2] == b[2] else 0)
		var nl := Vector2(b[1] - a[1], -(b[0] - a[0]))
		nl = -nl.normalized()
		var ini := m.v.size()
		for k in N + 1:
			var an := TAU * k / N
			var rd := Vector3(0, cos(an), sin(an))
			var n := (Vector3(nl.x, 0, 0) + rd * nl.y).normalized()
			m.ver(Vector3(a[0], 0, 0) + rd * a[1], n)
			m.ver(Vector3(b[0], 0, 0) + rd * b[1], n)
		for k in N:
			var p := ini + k * 2
			m.ix.append_array([p, p + 3, p + 1, p, p + 2, p + 3])
	return m.mesh()

static func _corpo(t: int, d: int) -> ArrayMesh:
	var m := Malha.new()
	# monocoque + bico
	m.parte(1)
	m.loft([[-2.62, 0, .07, .25, .33, 2.2], [-2.5, 0, .13, .22, .38, 2.4], [-2.1, 0, .17, .21, .45, 2.6], [-1.6, 0, .22, .20, .55, 2.8], [-1.1, 0, .29, .16, .64, 3.0],
		[-.72, 0, .35, .13, .69, 3.2], [-.35, 0, .40, .11, .70, 3.4], [.1, 0, .42, .10, .70, 3.4], [.5, 0, .40, .10, .72, 3.0], [1.0, 0, .30, .12, .62, 2.6], [1.6, 0, .16, .16, .50, 2.4], [1.95, 0, .09, .2, .42, 2.2]], 20)
	# capô do motor com tomada de ar
	m.loft([[.42, 0, .15, .55, 1.04, 2.4], [.55, 0, .20, .5, 1.06, 2.4], [.9, 0, .21, .45, .98, 2.2], [1.35, 0, .15, .40, .80, 2.1], [1.75, 0, .09, .34, .62, 2.0], [2.0, 0, .05, .3, .5, 2.0]], 16)
	m.quad(Vector3(0, .98, .85), Vector3(0, .90, 1.85), Vector3(0, .55, 1.95), Vector3(0, .8, .85), true) # barbatana
	# laterais
	for l in [-1.0, 1.0]:
		m.parte(1)
		m.loft([[-.42, l * .60, .19, .30, .60, 3.4], [-.30, l * .61, .235, .24, .625, 3.4], [.15, l * .60, .24, .17, .61, 3.2], [.65, l * .52, .21, .14, .53, 2.8], [1.1, l * .38, .16, .13, .42, 2.4], [1.45, l * .24, .10, .14, .33, 2.2]], 14)
		m.parte(0)
		m.caixa(Vector3(l * .60, .455, -.425), Vector3(.31, .20, .02))
		m.parte(5)
		m.caixa(Vector3(l * .845, .40, .02), Vector3(.02, .07, .75), Basis(Vector3.UP, l * -.02))
		m.caixa(Vector3(l * .60, .625, -.02), Vector3(.20, .012, .45), Basis(Vector3.RIGHT, .03))
		m.parte(0) # defletores e assoalho
		m.caixa(Vector3(l * .70, .26, -.62), Vector3(.02, .32, .26), Basis(Vector3.UP, l * .35))
		m.caixa(Vector3(l * .58, .20, -.78), Vector3(.02, .22, .22), Basis(Vector3.UP, l * .3))
		m.caixa(Vector3(l * .43, .085, .35), Vector3(.86, .03, 1.9))
		m.caixa(Vector3(l * .85, .13, .55), Vector3(.02, .09, 1.3))
		# espelhos
		m.parte(1); m.caixa(Vector3(l * .56, .76, -.42), Vector3(.17, .08, .06))
		m.parte(0); m.tubo([Vector3(l * .36, .68, -.38), Vector3(l * .5, .74, -.40)], .012, 4)
		# suspensão
		for e in [[EIXO_F, RODA_X_F, .20, .50], [EIXO_T, RODA_X_T, .18, .42]]:
			var z: float = e[0]
			for y in [e[2], e[3]]:
				m.tubo([Vector3(l * .15, y, z - .26), Vector3(l * (e[1] - .12), lerpf(y, .37, .4), z)], .018, 4)
				m.tubo([Vector3(l * .15, y, z + .26), Vector3(l * (e[1] - .12), lerpf(y, .37, .4), z)], .018, 4)
			m.parte(8); m.tubo([Vector3(l * .18, e[3] + .04, z), Vector3(l * (e[1] - .12), .28, z)], .014, 4); m.parte(0)
	# tampa do motor (cor do grau)
	m.parte(4)
	m.loft([[.46, 0, .10, 1.035, 1.085, 2.5], [.62, 0, .14, 1.035, 1.10, 2.5], [.95, 0, .13, .955, 1.015, 2.5], [1.3, 0, .06, .83, .855, 2.2]], 10)
	m.parte(0); m.caixa(Vector3(0, .93, .415), Vector3(.20, .15, .02))
	# cockpit
	m.loft([[-.55, 0, .20, .66, .715, 3], [-.4, 0, .25, .66, .735, 3], [.2, 0, .27, .66, .745, 3], [.42, 0, .22, .66, .76, 3]], 12)
	m.parte(8); m.caixa(Vector3(0, .74, -.42), Vector3(.20, .10, .02), Basis(Vector3.RIGHT, -.4))
	m.parte(6); m.esfera(Vector3(0, .90, .10), Vector3(.155, .165, .18), 16, 10)
	m.parte(7)
	for k in 6: # viseira
		var a0 := lerpf(-1.15, 1.15, k / 6.0); var a1 := lerpf(-1.15, 1.15, (k + 1) / 6.0)
		var q := func(a, y, r): return Vector3(sin(a) * .155 * r, .90 + y, .10 - cos(a) * .18 * r)
		m.quad(q.call(a0, .055, 1.0), q.call(a1, .055, 1.0), q.call(a1, -.035, 1.05), q.call(a0, -.035, 1.05))
	m.parte(10); m.caixa(Vector3(0, 1.065, .10), Vector3(.05, .012, .22))
	# halo
	m.parte(0)
	var h := []
	for k in 11:
		var a := lerpf(-PI * .5, PI * .5, k / 10.0)
		h.append(Vector3(sin(a) * .30, .985 - absf(sin(a)) * .06, .32 - cos(a) * .66))
	m.tubo(h, .028, 6)
	m.tubo([Vector3(0, .985, -.34), Vector3(0, .70, -.52)], .022, 6)
	# escape, difusor, luz
	m.parte(8); m.cone(Vector3(0, .46, 1.9), Vector3(0, .47, 2.16), .055, .065, 10)
	m.parte(0)
	for k in 7: m.caixa(Vector3((k - 3) * .15, .17, 1.92), Vector3(.018, .18, .42), Basis(Vector3.RIGHT, .22))
	m.caixa(Vector3(0, .20, 1.85), Vector3(1.0, .02, .5), Basis(Vector3.RIGHT, -.28))
	m.parte(9); m.caixa(Vector3(0, .33, 2.12), Vector3(.13, .09, .03))
	# --- asa dianteira ---
	m.parte(0)
	for l in [-1.0, 1.0]: m.caixa(Vector3(l * .10, .20, -2.52), Vector3(.02, .14, .20))
	if d == 0:
		m.aerofolio(-.62, .62, Vector3(0, .13, -2.55), .26, -.05)
	else:
		var n := d + 1
		for l in [-1.0, 1.0]:
			m.parte(0); m.aerofolio(minf(0, l * .97), maxf(0, l * .97), Vector3(0, .11, -2.62), .28, -.03)
			m.parte(3)
			for k in n:
				var x0: float = l * .16; var x1: float = l * .97
				m.aerofolio(minf(x0, x1), maxf(x0, x1), Vector3(0, .15 + k * .052, -2.50 + k * .115), .15, -.22 - k * .13, .022)
			m.caixa(Vector3(l * .985, .20, -2.46), Vector3(.022, .22 + d * .02, .52))
			if d >= 2: m.caixa(Vector3(l * .90, .32, -2.36), Vector3(.17, .015, .22), Basis(Vector3.RIGHT, .2))
			if d >= 3:
				m.caixa(Vector3(l * .24, .46, -2.16), Vector3(.24, .014, .16), Basis(Vector3.RIGHT, .25))
				m.parte(10); m.caixa(Vector3(l * 1.0, .30, -2.46), Vector3(.012, .03, .50))
	# --- asa traseira ---
	m.parte(0)
	m.caixa(Vector3(0, .62, 1.98), Vector3(.035, .52, .16), Basis(Vector3.RIGHT, -.18))
	if t == 0:
		m.aerofolio(-.45, .45, Vector3(0, .80, 2.05), .26, -.12)
	else:
		var y := .92 + t * .02
		m.parte(2)
		m.aerofolio(-.60, .60, Vector3(0, y - .06, 1.98), .32, -.10, .04)
		m.aerofolio(-.60, .60, Vector3(0, y + .07, 2.20), .20, -.55, .03)
		if t >= 2: m.aerofolio(-.60, .60, Vector3(0, y - .30, 2.06), .20, -.30, .03)
		for l in [-1.0, 1.0]:
			m.caixa(Vector3(l * .61, y - .13, 2.06), Vector3(.025, .52, .56))
			if t >= 3:
				m.caixa(Vector3(l * .70, y + .10, 2.12), Vector3(.18, .015, .22), Basis(Vector3.RIGHT, .3))
				m.caixa(Vector3(l * .34, 1.03, .92), Vector3(.30, .015, .18), Basis(Vector3.RIGHT, .15))
				m.parte(10); m.caixa(Vector3(l * .625, y + .08, 2.06), Vector3(.012, .035, .54)); m.parte(2)
	return m.mesh()
