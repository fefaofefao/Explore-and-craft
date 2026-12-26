class_name Pista
extends RefCounted
## Geometria da pista: amostras uniformes, linha de corrida e perfil de velocidade.

const MEIA := 7.0          # meia largura do asfalto
const LINHA_MAX := 4.9     # limite lateral da linha ideal
const G_LAT := 40.0
const FREIO := 34.0

var info: Dictionary
var n := 0
var ds := 4.0
var L := 0.0
var pos := PackedVector3Array()
var tan := PackedVector3Array()
var dir := PackedVector3Array()    # vetor para a direita
var curva := PackedFloat32Array()  # curvatura com sinal (+ = direita)
var linha := PackedFloat32Array()
var vcurva := PackedFloat32Array()
var portoes: Array[float] = []
var retas := 0.0                   # +1 pista de retas, -1 pista de curvas

func _init(def: Dictionary) -> void:
	info = def
	_amostrar()
	_linha_ideal()
	_velocidades()
	retas = float(info.get("retas", 0.0))
	for f in [0.13, 0.45, 0.76]:
		portoes.append(f * L)

func _cr(a: Vector2, b: Vector2, c: Vector2, d: Vector2, t: float) -> Vector2:
	# Catmull-Rom centrípeta (evita laços em pontos próximos)
	var t0 := 0.0
	var t1 := t0 + sqrt(a.distance_to(b))
	var t2 := t1 + sqrt(b.distance_to(c))
	var t3 := t2 + sqrt(c.distance_to(d))
	var u := lerpf(t1, t2, t)
	var a1 := a * ((t1 - u) / (t1 - t0)) + b * ((u - t0) / (t1 - t0))
	var a2 := b * ((t2 - u) / (t2 - t1)) + c * ((u - t1) / (t2 - t1))
	var a3 := c * ((t3 - u) / (t3 - t2)) + d * ((u - t2) / (t3 - t2))
	var b1 := a1 * ((t2 - u) / (t2 - t0)) + a2 * ((u - t0) / (t2 - t0))
	var b2 := a2 * ((t3 - u) / (t3 - t1)) + a3 * ((u - t1) / (t3 - t1))
	return b1 * ((t2 - u) / (t2 - t1)) + b2 * ((u - t1) / (t2 - t1))

func _amostrar() -> void:
	var p: Array[Vector2] = []
	for q in info.pts:
		p.append(Vector2(q[0], q[1]) * 1.25)
	var fino := PackedVector2Array()
	var m := p.size()
	for i in m:
		for k in 24:
			fino.append(_cr(p[(i - 1 + m) % m], p[i], p[(i + 1) % m], p[(i + 2) % m], k / 24.0))
	var ac := PackedFloat32Array([0.0])
	for i in fino.size():
		ac.append(ac[i] + fino[i].distance_to(fino[(i + 1) % fino.size()]))
	L = ac[ac.size() - 1]
	n = int(round(L / 4.0))
	ds = L / n
	var j := 0
	var fase: float = info.seed
	for i in n:
		var s := i * ds
		while ac[j + 1] < s:
			j += 1
		var f := (s - ac[j]) / maxf(ac[j + 1] - ac[j], 0.0001)
		var v := fino[j].lerp(fino[(j + 1) % fino.size()], f)
		var u := s / L * TAU
		var longe: float = smoothstep(130.0, 300.0, minf(s, L - s))
		var h: float = (sin(u * 2.0 + fase) + 0.6 * sin(u * 3.0 + fase * 2.1) + 0.35 * sin(u * 5.0 + fase)) * 0.55 * float(info.relevo) * longe
		pos.append(Vector3(v.x, h, v.y))
	for i in n:
		var t := (pos[(i + 1) % n] - pos[(i - 1 + n) % n]).normalized()
		tan.append(t)
		dir.append(Vector3(-t.z, 0, t.x).normalized())
	var bruta := PackedFloat32Array()
	for i in n:
		var t0 := tan[(i - 1 + n) % n]
		var t1 := tan[(i + 1) % n]
		bruta.append(Vector2(t0.x, t0.z).angle_to(Vector2(t1.x, t1.z)) / (2.0 * ds))
	curva = _suave(bruta, 2)

func _suave(a: PackedFloat32Array, r: int) -> PackedFloat32Array:
	var o := PackedFloat32Array()
	var m := a.size()
	for i in m:
		var t := 0.0
		for k in range(-r, r + 1):
			t += a[(i + k + m) % m]
		o.append(t / (2 * r + 1))
	return o

func _linha_ideal() -> void:
	linha.resize(n)
	var px := PackedVector2Array()
	var rx := PackedVector2Array()
	for i in n:
		px.append(Vector2(pos[i].x, pos[i].z))
		rx.append(Vector2(dir[i].x, dir[i].z))
	# relaxa o caminho como um elástico, preso à largura da pista
	for _it in 90:
		for i in n:
			var a := (i - 3 + n) % n
			var b := (i + 3) % n
			var meio := (px[a] + rx[a] * linha[a] + px[b] + rx[b] * linha[b]) * 0.5
			var alvo := (meio - px[i]).dot(rx[i])
			linha[i] = clampf(lerpf(linha[i], alvo, 0.8), -LINHA_MAX, LINHA_MAX)
	linha = _suave(linha, 3)

func _velocidades() -> void:
	vcurva.resize(n)
	var p2 := PackedVector2Array()
	for i in n:
		var q := pos[i] + dir[i] * linha[i]
		p2.append(Vector2(q.x, q.z))
	var k := PackedFloat32Array()
	for i in n:
		var a := p2[i] - p2[(i - 2 + n) % n]
		var b := p2[(i + 2) % n] - p2[i]
		k.append(absf(a.angle_to(b)) / maxf((a.length() + b.length()) * 0.5, 0.1))
	k = _suave(k, 2)
	for i in n:
		vcurva[i] = clampf(sqrt(G_LAT / maxf(k[i], 0.0001)), 20.0, 130.0)
	# frenagem: propaga para trás
	for i in range(2 * n - 1, -1, -1):
		var a := i % n
		var b := (i + 1) % n
		vcurva[a] = minf(vcurva[a], sqrt(vcurva[b] * vcurva[b] + 2.0 * FREIO * ds))

func _f(a: PackedFloat32Array, s: float) -> float:
	var x := fposmod(s, L) / ds
	var i := int(x) % n
	return lerpf(a[i], a[(i + 1) % n], x - floorf(x))

func linha_em(s: float) -> float: return _f(linha, s)
func vcurva_em(s: float) -> float: return _f(vcurva, s)
func curva_em(s: float) -> float: return _f(curva, s)

func ponto(s: float, d := 0.0) -> Vector3:
	var x := fposmod(s, L) / ds
	var i := int(x) % n
	var j := (i + 1) % n
	var f := x - floorf(x)
	return pos[i].lerp(pos[j], f) + dir[i].lerp(dir[j], f).normalized() * d

func frente(s: float) -> Vector3:
	var x := fposmod(s, L) / ds
	var i := int(x) % n
	return tan[i].lerp(tan[(i + 1) % n], x - floorf(x)).normalized()

func direita(s: float) -> Vector3:
	var x := fposmod(s, L) / ds
	var i := int(x) % n
	return dir[i].lerp(dir[(i + 1) % n], x - floorf(x)).normalized()
