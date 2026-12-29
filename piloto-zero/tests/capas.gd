extends Node3D
## Tira as fotos usadas nas capas: capas.tscn -- <pasta>   (acabamento em tools/capas.py)
func _ready() -> void:
	RenderingServer.render_loop_enabled = false; Jogo.sem_salvar = true
	var pasta: String = OS.get_cmdline_user_args()[0]
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; get_viewport().scaling_3d_scale = 1.0; get_viewport().msaa_3d = Viewport.MSAA_4X
	var cam := Camera3D.new(); add_child(cam); cam.far = 3000
	# [arquivo, pista, chuva, posição na volta, câmera (à frente, lado, altura), mira (à frente, lado, altura), fov, carros [ds, d, giro]]
	for q in [["copa_relampago", "baia", 0.0, .03, [10, 3.4, .75], [0, 1.3, 1.1], 33, [[0, 0, 0], [-9, 3.0, 0], [-17, -3, 0]]],
			["copa_chuva", "selva", 1.0, .04, [9, 3.6, .9], [-1, .9, 1.0], 36, [[0, 0, 0], [-8, -3.2, 0], [-15, 2.5, 0]]],
			["copa_caos", "canion", 0.0, .05, [9.5, 0, 1.6], [0, .5, .9], 38, [[0, -2.6, .10], [-1.5, 2.6, -.16], [-9, .2, .3], [-15, -3.5, 0], [-17, 3.2, 0]]],
			["copa_noite", "neon", 0.2, .04, [9.5, 3.8, 1.0], [-2, .7, 1.3], 37, [[0, 0, 0], [-10, -3.0, 0]]],
			["p_baia", "baia", 0.0, 0.0, [-34, 2, 5.0], [30, -4, 3.5], 62, [[-8, -2, 0], [6, 2, 0]]], ["p_serra", "serra", 0.0, .30, [-20, 1, 5.0], [40, 0, 5.0], 62, [[2, 0, 0], [16, 2, 0]]],
			["p_canion", "canion", 0.0, .55, [-20, 1, 5.0], [40, 0, 5.0], 62, [[2, 0, 0], [16, 2, 0]]], ["p_neon", "neon", 0.0, 0.0, [-34, 2, 4.0], [30, -4, 6.0], 62, [[-8, -2, 0], [6, 2, 0]]],
			["p_neve", "neve", 0.0, .28, [-20, 1, 5.0], [40, 0, 5.0], 62, [[2, 0, 0], [16, 2, 0]]], ["p_selva", "selva", 0.0, .30, [-20, 1, 5.0], [40, 0, 5.0], 62, [[2, 0, 0], [16, 2, 0]]],
			["p_campo", "campo", 0.0, .0, [30, 0, 4.2], [100, 8, 9.0], 58, [[44, 1.5, 0], [60, -2.5, 0]]],
			["p_porto", "porto", 0.0, .0, [30, 0, 4.2], [100, 0, 9.0], 58, [[44, 1.5, 0], [60, -2.5, 0]]],
			["p_cereja", "cereja", 0.0, .45, [-20, 1, 5.0], [40, 0, 5.5], 62, [[2, 0, 0], [16, 2, 0]]],
			["p_vulcao", "vulcao", 0.0, .0, [30, 0, 4.2], [100, 14, 15.0], 58, [[44, 1.5, 0], [60, -2.5, 0]]],
			["p_parque", "parque", 0.0, .0, [30, 0, 4.2], [100, -10, 13.0], 58, [[44, 1.5, 0], [60, -2.5, 0]]],
			["p_lua", "lua", 0.0, .0, [30, 0, 4.2], [100, 10, 16.0], 58, [[44, 1.5, 0], [60, -2.5, 0]]]]:
		if OS.get_cmdline_user_args().size() > 1 and not q[0] in OS.get_cmdline_user_args().slice(1): continue
		var p := Pista.new(Dados.pista(q[1])); var m := Mundo.new(); add_child(m); m.montar(p)
		for i in 60: m.clima(q[2])
		var s: float = p.L * q[3]; var k := 0
		for c in q[7]:
			var v := Carro3D.new(); m.add_child(v); var r: Dictionary = Dados.RIVAIS[(k * 5 + q[0].length()) % 12]; k += 1
			if k == 1: v.cores(Color("2f6bff"), Color("fff6e6"), Color("c8ff2e"), 2)
			else: v.cores(r.cor, r.cor2, r.cor2, 1 + k % 4)
			v.formato(6, 6); v.numero(0 if k == 1 else 10 + k * 7); v.pneu(Dados.COMPOSTOS["chuva" if q[2] > .5 else "macio"].cor); v.noite(m._noite() != 0)
			v.position = p.ponto(s + c[0], c[1]); v.look_at(v.position + p.frente(s + c[0])); v.rotate_y(c[2])
		cam.fov = q[6]; cam.position = p.ponto(s + q[4][0], q[4][1]) + Vector3.UP * q[4][2]; cam.look_at(p.ponto(s + q[5][0], q[5][1]) + Vector3.UP * q[5][2]); cam.make_current()
		RenderingServer.render_loop_enabled = true
		for w in 5: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [pasta, q[0]]); RenderingServer.render_loop_enabled = false
		m.queue_free(); await get_tree().process_frame
	get_tree().quit()
