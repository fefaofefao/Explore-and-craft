class_name Malha
extends RefCounted
## Construtor de malhas por código. Cada vértice leva a "parte" no canal R da cor.
var v := PackedVector3Array()
var nn := PackedVector3Array()
var c := PackedColorArray()
var uv := PackedVector2Array()
var ix := PackedInt32Array()
var cor := Color.WHITE

func parte(p: int) -> Malha:
	cor = Color(p / 16.0, 0, 0)
	return self
func pinta(k: Color) -> Malha:
	cor = k
	return self

func ver(p: Vector3, n: Vector3, u := Vector2.ZERO) -> int:
	v.append(p); nn.append(n); c.append(cor); uv.append(u)
	return v.size() - 1

func quad(a: Vector3, b: Vector3, d: Vector3, e: Vector3, dupla := false) -> void:
	# a b d e em sentido horário visto de frente (padrão da Godot)
	var n := (d - a).cross(b - a).normalized()
	var i := ver(a, n, Vector2(0, 0)); ver(b, n, Vector2(1, 0)); ver(d, n, Vector2(1, 1)); ver(e, n, Vector2(0, 1))
	ix.append_array([i, i + 1, i + 2, i, i + 2, i + 3])
	if dupla: quad(e, d, b, a)

func caixa(ce: Vector3, t: Vector3, base := Basis.IDENTITY, afina := 1.0) -> void:
	var h := t * 0.5
	var p := []
	for y in [-1, 1]:
		var k: float = 1.0 if y < 0 else afina
		for q in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
			p.append(ce + base * Vector3(q[0] * h.x * k, y * h.y, q[1] * h.z * k))
	quad(p[4], p[5], p[6], p[7])
	quad(p[3], p[2], p[1], p[0])
	quad(p[7], p[6], p[2], p[3])
	quad(p[5], p[4], p[0], p[1])
	quad(p[4], p[7], p[3], p[0])
	quad(p[6], p[5], p[1], p[2])

## Casco liso entre seções: [z, x centro, meia largura, y base, y topo, expoente]
func loft(secs: Array, lados := 16, tampa := true) -> void:
	var ini := v.size()
	var ns := secs.size()
	var pts := []
	for s in secs:
		var anel := []
		var cy: float = (s[3] + s[4]) * 0.5
		var hy: float = (s[4] - s[3]) * 0.5
		for k in lados:
			var a := TAU * k / lados
			var e: float = 2.0 / s[5]
			var ca := cos(a); var sa := sin(a)
			anel.append(Vector3(s[1] + signf(ca) * pow(absf(ca), e) * s[2], cy + signf(sa) * pow(absf(sa), e) * hy, s[0]))
		pts.append(anel)
	for i in ns:
		for k in lados:
			var du: Vector3 = pts[i][(k + 1) % lados] - pts[i][(k - 1 + lados) % lados]
			var dv: Vector3 = pts[mini(i + 1, ns - 1)][k] - pts[maxi(i - 1, 0)][k]
			ver(pts[i][k], du.cross(dv).normalized())
	for i in ns - 1:
		for k in lados:
			var a := ini + i * lados + k
			var b := ini + i * lados + (k + 1) % lados
			ix.append_array([a, b + lados, b, a, a + lados, b + lados])
	if tampa:
		for ponta in [0, ns - 1]:
			var nz := Vector3(0, 0, -1 if ponta == 0 else 1)
			var m := Vector3.ZERO
			for q in pts[ponta]: m += q / lados
			var ci := ver(m, nz)
			for k in lados: ver(pts[ponta][k], nz)
			for k in lados:
				var a := ci + 1 + k
				var b := ci + 1 + (k + 1) % lados
				if ponta == 0: ix.append_array([ci, a, b])
				else: ix.append_array([ci, b, a])

func tubo(caminho: Array, r: float, lados := 6) -> void:
	for i in caminho.size() - 1:
		var a: Vector3 = caminho[i]
		var b: Vector3 = caminho[i + 1]
		cone(a, b, r, r, lados)

## Corpo de revolução em pé: perfil de [altura, raio].
func loft_reto(o: Vector3, perfil: Array, lados := 20) -> void:
	for i in perfil.size() - 1: cone(o + Vector3.UP * perfil[i][0], o + Vector3.UP * perfil[i + 1][0], perfil[i][1], perfil[i + 1][1], lados)
func cone(a: Vector3, b: Vector3, r0: float, r1: float, lados := 8, tampa := false) -> void:
	var z := (b - a).normalized()
	var x := z.cross(Vector3.UP if absf(z.y) < 0.9 else Vector3.RIGHT).normalized()
	var y := z.cross(x)
	var ini := v.size()
	for k in lados:
		var an := TAU * k / lados
		var n := x * cos(an) + y * sin(an)
		ver(a + n * r0, n); ver(b + n * r1, n)
	for k in lados:
		var p := ini + k * 2
		var q := ini + ((k + 1) % lados) * 2
		ix.append_array([p, p + 1, q + 1, p, q + 1, q])
	if tampa:
		for e in 2:
			var ce := a if e == 0 else b
			var ci := ver(ce, -z if e == 0 else z)
			for k in lados:
				var an := TAU * k / lados
				ver(ce + (x * cos(an) + y * sin(an)) * (r0 if e == 0 else r1), -z if e == 0 else z)
			for k in lados:
				var p := ci + 1 + k; var q := ci + 1 + (k + 1) % lados
				if e == 0: ix.append_array([ci, p, q])
				else: ix.append_array([ci, q, p])

func esfera(ce: Vector3, r: Vector3, an := 12, la := 8, ruido := 0.0, sem := 0) -> void:
	var ini := v.size()
	for j in la + 1:
		var t := PI * j / la
		for k in an + 1:
			var f := TAU * k / an
			var n := Vector3(sin(t) * cos(f), cos(t), sin(t) * sin(f))
			var q := 1.0
			if ruido > 0.0: q += ruido * (sin(n.x * 5.0 + sem) * cos(n.z * 4.0 + sem * 1.7) + sin(n.y * 6.0 + sem * 0.6))
			ver(ce + n * r * q, (n / r).normalized())
	for j in la:
		for k in an:
			var a := ini + j * (an + 1) + k
			ix.append_array([a, a + 1, a + an + 2, a, a + an + 2, a + an + 1])

## Aerofólio reto ao longo de X. perfil: curvatura para cima.
func aerofolio(x0: float, x1: float, ce: Vector3, corda: float, ang: float, esp := 0.035, dy := 0.0) -> void:
	var seg := 5
	var pa := []
	for lado in 2:
		var x: float = [x0, x1][lado]
		var top := []; var bot := []
		for k in seg + 1:
			var t := float(k) / seg - 0.5
			var cam := (0.25 - t * t) * -0.10 * corda
			var g := esp * (1.0 - pow(absf(t * 2.0), 3.0) * 0.8) * 0.5
			var z := t * corda
			var q := func(yy): return ce + Vector3(x, (dy if lado == 1 else 0.0) + (yy * cos(ang) + z * sin(ang)), z * cos(ang) - yy * sin(ang))
			top.append(q.call(cam + g)); bot.append(q.call(cam - g))
		pa.append([top, bot])
	for k in seg:
		quad(pa[0][0][k], pa[1][0][k], pa[1][0][k + 1], pa[0][0][k + 1])
		quad(pa[0][1][k + 1], pa[1][1][k + 1], pa[1][1][k], pa[0][1][k])
	quad(pa[0][0][seg], pa[1][0][seg], pa[1][1][seg], pa[0][1][seg])
	quad(pa[0][1][0], pa[1][1][0], pa[1][0][0], pa[0][0][0])

func junta(o: Malha, t: Transform3D) -> void:
	var b := v.size()
	for i in o.v.size():
		v.append(t * o.v[i]); nn.append((t.basis * o.nn[i]).normalized()); c.append(o.c[i]); uv.append(o.uv[i])
	for i in o.ix: ix.append(b + i)

func mesh(mat: Material = null, em: ArrayMesh = null) -> ArrayMesh:
	var m := em if em else ArrayMesh.new()
	if v.is_empty(): return m
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = nn; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_INDEX] = ix
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	if mat: m.surface_set_material(m.get_surface_count() - 1, mat)
	return m

func no(mat: Material, sombra := true) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	i.mesh = mesh(mat)
	i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return i
