class_name Carro3D
extends Node3D
## Monoposto. O modelo sai de tools/carroceiro.py; a frente aponta para -Z.

static var _pecas := {}
static var _traco: ShaderMaterial
var mat: ShaderMaterial
var mat_roda: ShaderMaterial
var corpo: MeshInstance3D
var asa_d: MeshInstance3D
var asa_t: MeshInstance3D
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
	if _pecas.is_empty():
		var cena: Node = preload("res://assets/carro/carro.glb").instantiate()
		for q in cena.find_children("*", "MeshInstance3D", true, false): _pecas[String(q.name)] = q.mesh
		cena.free()
	mat.set_shader_parameter("decalque", preload("res://assets/carro/decalque.png"))
	mat_roda.set_shader_parameter("letras", preload("res://assets/carro/pneu.png"))
	corpo = _no("corpo"); asa_d = _no("asa_d1"); asa_t = _no("asa_t1")
	for i in 4:
		var pv := Node3D.new()
		var lado := -1.0 if i % 2 == 0 else 1.0
		pv.position = Vector3(lado * (RODA_X_F if i < 2 else RODA_X_T), RAIO, EIXO_F if i < 2 else EIXO_T)
		add_child(pv)
		var r := MeshInstance3D.new()
		r.mesh = _pecas["roda_f" if i < 2 else "roda_t"]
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
	_assin = k; _nt = t; _nd = d; _malhas()

var _nt := 1; var _nd := 1; var _leve := false
func _malhas() -> void:
	var f := "_l" if _leve else ""
	corpo.mesh = _pecas["corpo" + f]; asa_t.mesh = _pecas["asa_t%d" % _nt + f]; asa_d.mesh = _pecas["asa_d%d" % _nd + f]
	for i in 4: rodas[i].mesh = _pecas[("roda_f" if i < 2 else "roda_t") + f]

func _no(n: String) -> MeshInstance3D:
	var q := MeshInstance3D.new(); q.mesh = _pecas[n]; q.material_override = mat; caixa.add_child(q); return q

## Número pintado no bico e na lateral. O carro do jogador leva o 0.
func numero(n: int) -> void:
	mat.set_shader_parameter("numero", Vector2i(n / 10 % 10 if n > 9 else -1, n % 10))

func cores(c1: Color, c2: Color, c3: Color, padrao := 1) -> void:
	for p in [["c1", c1], ["c2", c2], ["c3", c3], ["padrao", padrao], ["c_asa_t", c1], ["c_asa_d", c2], ["c_motor", c2], ["c_lado", c1]]:
		mat.set_shader_parameter(p[0], p[1])
	mat_roda.set_shader_parameter("aro", c3.lerp(Color("aeb6c8"), 0.5))

## Aplica pintura e peças do jogador (a cor do grau aparece em cada parte).
func do_jogador(prova := {}) -> void:
	var p := Jogo.pintura(); aparar()
	cores(p.c1, p.c2, p.c3, p.padrao)
	var e: Dictionary = Jogo.d.equip
	if not prova.is_empty(): e = e.duplicate(); e[prova.slot] = prova   # experimenta sem equipar
	var g := func(s): return e[s].g if e.has(s) else 0
	formato(g.call("asa_t"), g.call("asa_d"))
	var ct := func(s, base): return Dados.GRAU_COR[g.call(s)] if g.call(s) >= 2 else base
	mat.set_shader_parameter("c_asa_t", ct.call("asa_t", p.c1))
	mat.set_shader_parameter("c_asa_d", ct.call("asa_d", p.c2))
	mat.set_shader_parameter("c_motor", ct.call("motor", p.c2))
	mat.set_shader_parameter("c_lado", ct.call("carro", p.c1))
	mat_roda.set_shader_parameter("aro", Dados.GRAU_COR[maxi(1, g.call("pneus"))])

## Nos níveis mínimo e leve o carro do jogador também usa a malha simplificada.
func aparar() -> void:
	for q in [corpo, asa_d, asa_t] + rodas: q.lod_bias = [.3, .6, 1.0, 1.0][Mundo.detalhe]
## Carros dos rivais: menos detalhe conforme a distância e sem traço quando longe.
static var traco_max := 38.0
static var leve_max := 15.0   # além disso o rival usa a malha leve
var _tr := true
func leve(dist: float) -> void:
	var lv: bool = dist > leve_max + (-1.5 if _leve else 1.5)
	if lv != _leve: _leve = lv; _malhas()
	var on := dist < traco_max
	if on == _tr: return
	_tr = on; mat.next_pass = _traco if on else null; mat_roda.next_pass = _traco if on else null
func rival() -> void:
	for q in [corpo, asa_d, asa_t] + rodas: q.lod_bias = [.12, .22, .4, .4][Mundo.detalhe]
	# a sombra dos rivais sai de uma malha só, simples e um pouco menor para não manchar o próprio carro
	for q in [corpo, asa_d, asa_t] + rodas: q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var so := MeshInstance3D.new(); so.mesh = _pecas["sombra"]; so.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; so.scale = Vector3.ONE * .95; so.position.y = .01; caixa.add_child(so)

## Vira o holograma da volta recorde.
var _holo: ShaderMaterial
func fantasma() -> void:
	_holo = ShaderMaterial.new(); _holo.shader = preload("res://assets/shaders/fantasma.gdshader")
	_leve = true; formato(5, 5); _malhas()
	for q in [corpo, asa_d, asa_t] + rodas: q.material_override = _holo; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func some(f: float) -> void: _holo.set_shader_parameter("forca", f)

## À noite o carro ganha luz própria para não sumir no asfalto.
func noite(on: bool) -> void:
	for q in [mat, mat_roda]: q.set_shader_parameter("reflexo", 1.5 if on else 1.0)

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
