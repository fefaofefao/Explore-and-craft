extends Node
## Toca 16 s de uma corrida imaginária e grava a mistura final: som.tscn -- <arquivo.wav>. Também confere o ajuste automático de gráficos.
func _ready() -> void:
	Jogo.sem_salvar = true; Jogo.d = Jogo.novo()
	var M: GDScript = load("res://src/main.gd"); var m = M.new(); add_child(m); await get_tree().process_frame
	var ns := []; Jogo.d.q_nivel = 2; Jogo.d.q_teto = 3
	for f in [60, 60, 45, 60, 45, 44, 60, 60]: m.avaliar(f); ns.append(Jogo.d.q_nivel)
	m.avaliar(25.0); ns.append(Jogo.d.q_nivel); m.fim_medicao(); print("níveis ", ns, " teto ", Jogo.d.q_teto, " fps ", Jogo.d.fps)
	assert(ns == [2, 2, 2, 2, 2, 1, 1, 1, 0])
	Jogo.d.q_nivel = 1; Jogo.d.q_teto = 3; for i in 9: m.avaliar(60.0)
	m.fim_medicao(); assert(Jogo.d.q_nivel == 2); print("subiu ok")
	m.queue_free(); await get_tree().create_timer(.3).timeout; Som.calar(); Som.musica("corrida")
	var gr := AudioEffectRecord.new(); AudioServer.add_bus_effect(0, gr); gr.set_recording_active(true)
	var t := 0.0
	while t < 16.0:
		var dt := get_process_delta_time(); t += dt
		var v := clampf(t * 11.0, 0, 92) if t < 9.0 else (92.0 - (t - 9.0) * 40.0 if t < 10.4 else 40.0 + (t - 10.4) * 9)
		Som.motor(v, .45 if t > 13 else 1.0, dt); Som.rival(clampf(1.0 - absf(t - 6.0) / 3.0, 0, 1), 70, (6.0 - t) * 10, .5); Som.multidao(clampf(1.0 - absf(t - 3.0) / 3.0, 0, 1) * .85); Som.pneu(.5 if t > 9.0 and t < 10.4 else 0.0)
		Som.tensao(.12 if t < 6 else 1.0, dt); Som.abafar(t > 13.0, dt)
		await get_tree().process_frame
	gr.set_recording_active(false); gr.get_recording().save_to_wav(OS.get_cmdline_user_args()[0]); get_tree().quit()
