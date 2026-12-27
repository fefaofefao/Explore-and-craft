extends Node
## Corre várias corridas seguidas pela tela de verdade e mostra o que cresce. uso: vida.tscn -- [semente] [corridas] [liga]
## Colunas: corrida, segundo, nós, órfãos, objetos, recursos, memória (MB), vídeo (MB), ms do quadro, pior quadro (ms)
var m; var mao := false
func _botoes(n: Node, o: Array) -> void:
	for c in n.get_children():
		if c is CanvasItem and not c.visible: continue
		if c is Button and not c.disabled: o.append(c)
		_botoes(c, o)
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); seed(int(a[0])); var N := int(a[1]); mao = a.size() > 3 and a[3] == "mao"
	Jogo.sem_salvar = true; Jogo.d = Jogo.novo(); Jogo.d.liga = int(a[2]); Jogo.d.auto = not mao; Jogo.d.corridas = 20; Jogo.d.visto = ["inicio", "oficina", "n160", "n170", "n1100", "sede", "desafios"]; Jogo.d.tutorial = true
	for i in 3: Jogo._nova_missao()
	m = load("res://src/main.tscn").instantiate(); add_child(m); await get_tree().create_timer(1.0).timeout
	for k in N:
		for j in m.janelas.get_children(): j.free()
		Jogo.d.proposta = false; m.preparar(); for w in 900:
			await get_tree().process_frame
			if m.janelas.get_child_count() > 0 and m.janelas.get_child(-1).get("sim") != null: break
		if m.janelas.get_child_count() > 0 and m.janelas.get_child(-1).has_method("_ir"): m.janelas.get_child(-1)._ir()
		await get_tree().create_timer(2.0).timeout; print("tela ", m.nome_tela)
		var t0 := Time.get_ticks_usec(); var pior := 0; var soma := 0; var n := 0; var seg := 0.0; var prox := 6.0
		while seg < 400.0:
			await get_tree().process_frame
			if mao and randf() < .002 and DisplayServer.get_name() != "headless": Jogo.d.q_nivel = randi() % 4; m.qualidade(); print("nivel ", Jogo.d.q_nivel)
			if mao and n % 25 == 0 and m.nome_tela == "corrida" and is_instance_valid(m.tela):
				if m.tela.sim.auto: m.tela._auto()
				if m.tela.sim.pode_rebobinar() and randf() < .1: m.tela.sim.rebobinas += 1; m.tela.b_reb.pressed.emit()
				var o := []; _botoes(m.tela, o)
				if not o.is_empty() and m.tela.get("_res") == null: o.pick_random().pressed.emit()
				if m.janelas.get_child_count() > 0: for j in m.janelas.get_children(): j.queue_free()
			var t := Time.get_ticks_usec(); var q := t - t0; t0 = t; pior = maxi(pior, q); soma += q; n += 1; seg += 1.0 / 60
			if seg >= prox: _linha(k, seg, soma / n, pior); prox += 12.0; pior = 0; soma = 0; n = 0
			if is_instance_valid(m.tela) and m.nome_tela == "corrida" and m.tela.get("_res") != null: break
		_linha(k, seg, soma / maxi(n, 1), pior); m.mostrar("inicio"); await get_tree().create_timer(2.0).timeout
		_linha(k, -1, 0, 0)
	get_tree().quit()
func _linha(k: int, s: float, med: int, pior: int) -> void:
	var p := func(x): return Performance.get_monitor(x)
	var rss := 0.0
	for l in FileAccess.open("/proc/self/status", FileAccess.READ).get_as_text(true).split("\n"): if l.begins_with("VmRSS"): rss = l.to_int() / 1024.0
	print("V %d %5.0f nos %d orf %d obj %d rec %d mem %.1f vid %.1f ms %.1f pior %.1f rss %.0f" % [k, s, p.call(Performance.OBJECT_NODE_COUNT), p.call(Performance.OBJECT_ORPHAN_NODE_COUNT), p.call(Performance.OBJECT_COUNT), p.call(Performance.OBJECT_RESOURCE_COUNT), p.call(Performance.MEMORY_STATIC) / 1048576.0, p.call(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, med / 1000.0, pior / 1000.0, rss])
