extends "res://tests/vida.gd"
## Conta quem se redesenha durante a corrida (por segundo). uso: desenha.tscn -- [semente] [corridas] [liga]
var ct := {}
func _enter_tree() -> void: get_tree().node_added.connect(_liga)
func _liga(n: Node) -> void:
	if n is CanvasItem: n.draw.connect(func():
		if m and m.nome_tela == "corrida": var k := _nome(n); ct[k] = ct.get(k, 0) + 1)
func _nome(n: Node) -> String:
	var t: String = n.get_class(); if n.get_script(): t = n.get_script().get_global_name() if n.get_script().get_global_name() != "" else t + "*" + str(n.get_script().get_instance_id() % 1000)
	if n is Label: t += "(" + n.text.left(9).replace("\n", " ") + ")" if false else ""
	var pa := n.get_parent(); return "%s < %s < %s" % [t, pa.get_class() if pa else "", pa.get_parent().get_class() if pa and pa.get_parent() else ""]
func _linha(k: int, s: float, med: int, pior: int) -> void:
	if s < 0: return
	if s > 60 and s < 70: 
		var q := ct.keys(); q.sort_custom(func(a, b): return ct[a] > ct[b]); var tot := 0
		for x in q: tot += ct[x]
		print("total por s ", tot / (s + 1)); for x in q.slice(0, 16): print("D %.1f/s  %s" % [ct[x] / (s + 1), x])
		get_tree().quit()
