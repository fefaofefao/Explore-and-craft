extends Node
## Triângulos e chamadas de desenho na largada e em corrida, qualidade de celular. uso: peso.tscn -- [pista]
func _ready() -> void:
	Jogo.sem_salvar = true; Jogo.d = Jogo.novo(); for s in Dados.SLOTS: Jogo.d.equip[s] = Jogo.nova_peca(9, s)
	var a := OS.get_cmdline_user_args(); var sim := Corrida.new(Pista.new(Dados.pista(a[0] if a.size() else "baia")), Jogo.dados_piloto(), 20, 4)
	if a.size() > 1: Mundo.detalhe = int(a[1]); Carro3D.traco_max = [16.0, 26.0, 38.0, 38.0][Mundo.detalhe]
	var v := Corrida3D.new(); add_child(v); v.montar(sim)
	v.set_process(true); RenderingServer.render_loop_enabled = false  # só desenha nos quadros medidos; exige --fixed-fps
	for f in 260:
		if f == 170: sim.largar(.5); v.modo_cam = "perseguir"
		if f in [2, 165, 200, 255]:
			for sem in [false, true]:
				for c in v.carros: c.process_mode = PROCESS_MODE_INHERIT; for q in c.find_children("*", "MeshInstance3D", true, false): q.layers = 0 if sem else 1
				RenderingServer.render_loop_enabled = true; await get_tree().process_frame; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; RenderingServer.render_loop_enabled = false
				print("quadro %d %s: %d mil triângulos, %d desenhos" % [f, "sem carros" if sem else "completo  ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
			for c in v.carros: for q in c.find_children("*", "MeshInstance3D", true, false): q.layers = 1
		await get_tree().process_frame
	get_tree().quit()
