extends Node
## Fecha o jogo à força no meio da corrida e abre de novo: tools/retoma.sh
func esp(s: float) -> void: await get_tree().create_timer(s).timeout
func _ready() -> void:
	var fase: String = OS.get_cmdline_user_args()[0]
	if fase == "1": Jogo.d.visto = ["inicio", "n1100", "n1200", "g_garagem"]; Jogo.d.corridas = 9; Jogo.d.auto = true; Jogo.d.liga = 6; Jogo.salvar()
	var m = load("res://src/main.tscn").instantiate(); add_child(m); await esp(1.5)
	if fase == "1":
		m.forcar_pista = "porto"; for q in m.janelas.get_children(): q.queue_free()
		await esp(.2); m.preparar(); await esp(3.4); m.janelas.get_children().filter(func(q): return q is Telas.Preparar)[0]._ir()
		while not (m.tela is Hud and m.tela.sim.tempo > 26.0): await esp(.1)
		print("MORREU em %.1f s, posição %d, arquivo %s" % [m.tela.sim.tempo, m.tela.sim.eu.colocacao, FileAccess.file_exists(Jogo.ARQ_C)]); OS.kill(OS.get_process_id()); return
	var j = m.janelas.get_children().filter(func(q): return q is Telas.Retomar)
	print("janelas ", m.janelas.get_children().map(func(q): return [q.get_script().get_global_name(), q.get_class(), q is Telas.Retomar]))
	if j.is_empty(): print("RUIM: não ofereceu continuar"); get_tree().quit(); return
	var antes: int = Jogo.d.corridas; m.retomar(Jogo.corrida_guardada()); j[0].queue_free()
	while not m.tela is Hud: await esp(.1)
	await esp(.5); var h: Hud = m.tela; var t0 := h.sim.tempo; print("VOLTOU em %.1f s, pista %s, em pausa %s" % [t0, h.sim.pista.info.id, h._pausa != null])
	if h._pausa: h._pausa.queue_free(); h._pausa = null
	get_tree().paused = false; h.sim.auto = true
	var n := 0
	while h._conta.is_empty() and n < 3000: await esp(.1); n += 1
	print("RETOMA CERTO" if t0 > 18.0 and Jogo.d.corridas == antes + 1 and not FileAccess.file_exists(Jogo.ARQ_C) and Jogo.corrida_guardada().is_empty() else "RUIM: fim %s corridas %d->%d" % [h._conta.is_empty(), antes, Jogo.d.corridas]); get_tree().quit()
