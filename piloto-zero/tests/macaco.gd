extends Node
## Toca botões ao acaso em todas as telas e na corrida, atrás de erros. uso: macaco.tscn -- [semente] [toques] [liga]
var m
func _botoes(n: Node, o: Array) -> void:
	for c in n.get_children():
		if c is CanvasItem and not c.visible: continue
		if c is Button and not c.disabled and c.is_visible_in_tree(): o.append(c)
		_botoes(c, o)
func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	var a := OS.get_cmdline_user_args(); seed(int(a[0])); var N := int(a[1]); var usados := {}; var telas := {}; var corr := 0
	Jogo.sem_salvar = true; Jogo.d = Jogo.novo(); for i in 3: Jogo._nova_missao()
	Jogo.d.moedas = 60000; Jogo.d.gemas = 9000; Jogo.d.liga = int(a[2]); Jogo.d.pontos = 34; Jogo.d.passe_xp = 900
	if Dados.tem_final(Jogo.d.liga): Jogo.d.pontos = 40; Jogo.d.final = true
	m = load("res://src/main.tscn").instantiate(); add_child(m)
	var ant := ""
	for i in N:
		for k in randi_range(1, 14): await get_tree().process_frame
		var alvo: Node = m.janelas if m.janelas.get_child_count() > 0 else m
		var o := []; _botoes(alvo, o)
		if m.nome_tela == "corrida" and is_instance_valid(m.tela):
			if m.tela._res == null and randf() < .35: Engine.time_scale = 1.0
			if m.tela._res != null and ant != "res": corr += 1; ant = "res"
			if m.tela._res == null: ant = ""
		if m.nome_tela == "inicio" and m.janelas.get_child_count() == 0 and randf() < .3:
			m.preparar(); for k in 45: await get_tree().process_frame
			if m.janelas.get_child_count() > 0 and m.janelas.get_child(-1).has_method("_ir"): m.janelas.get_child(-1)._ir()
			for k in 20: await get_tree().process_frame
			continue
		telas[m.nome_tela] = int(telas.get(m.nome_tela, 0)) + 1
		var r := randf()
		if r < .04 and (m.nome_tela != "inicio" or m.janelas.get_child_count() > 0): m._notification(NOTIFICATION_WM_GO_BACK_REQUEST); continue
		if r < .10 and m.janelas.get_child_count() > 0:
			var e := InputEventMouseButton.new(); e.pressed = true; e.button_index = 1; var j = m.janelas.get_child(-1); j.gui_input.emit(e); if j.get_child_count() > 0 and j.get_child(0) is Control: j.get_child(0).gui_input.emit(e)
			continue
		if o.is_empty(): continue
		var b: Button = o.pick_random(); usados[b.get_script() if false else str(b.tooltip_text) + str(b.get_child_count())] = 1; b.pressed.emit()
		if Jogo.d.moedas < 0 or Jogo.d.gemas < 0: print("SCRIPT ERROR: saldo negativo")
	print("macaco ok: ", telas, " corridas ", corr, " liga ", Jogo.d.liga, " inv ", Jogo.d.inv.size(), " pilotos ", Jogo.d.pilotos.size(), " nos ", Performance.get_monitor(Performance.OBJECT_NODE_COUNT)); get_tree().quit()
