extends Node3D
## Ensaio visual das pistas: vista.tscn -- <pasta> <tema|todas>
func _ready() -> void:
	RenderingServer.render_loop_enabled = false  # só desenha na hora da foto (exige --fixed-fps)
	Jogo.sem_salvar = true
	var arg := OS.get_cmdline_user_args()
	var cam := Camera3D.new(); add_child(cam); cam.fov = 72; cam.far = 3000
	for def in Dados.PISTAS:
		if arg[1] != "todas" and def.id != arg[1]: continue
		var t0 := Time.get_ticks_msec()
		var p := Pista.new(def); var m := Mundo.new(); add_child(m); m.montar(p)
		print(def.id, " montagem ms=", Time.get_ticks_msec() - t0)
		var cs := []
		for i in 4:
			var c := Carro3D.new(); m.add_child(c); cs.append(c)
			var r: Dictionary = Dados.RIVAIS[i * 2]
			c.cores(r.cor, r.cor2, r.cor2, 1 + i); c.formato(3 + i, 3 + i)
		var k := 0
		for s in [-34.0, p.portoes[1] - 40.0, p.L * .62]:
			for i in 4:
				var q: float = s + [0.0, 11.0, 18.0, 27.0][i]
				cs[i].position = p.ponto(q, p.linha_em(q) * .6 + [0, 2.5, -2.5, 0][i]); cs[i].look_at(cs[i].position + p.frente(q))
			cam.position = p.ponto(s - 7.5, p.linha_em(s) * .6) + Vector3.UP * 3.4
			cam.look_at(p.ponto(s + 9.0, p.linha_em(s) * .5) + Vector3.UP * 1.0)
			RenderingServer.render_loop_enabled = true
			for w in 4: await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png("%s/p_%s_%d.png" % [arg[0], def.id, k]); k += 1
			RenderingServer.render_loop_enabled = false
		var sb := p.L + Corrida.BOX_PARA; cs[0].do_jogador(); cs[0].position = p.ponto(sb, 13.0); cs[0].look_at(cs[0].position + p.frente(sb))
		for q in [[13.0, 7.0, 3.2], [-9.0, 6.0, 2.2], [30.0, 4.0, 3.0]]:
			cam.position = p.ponto(sb + q[0], q[1]) + Vector3.UP * q[2]; cam.look_at(p.ponto(sb, 13.6) + Vector3.UP * 1.0)
			RenderingServer.render_loop_enabled = true
			for w in 4: await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png("%s/b_%s_%d.png" % [arg[0], def.id, k]); k += 1
			RenderingServer.render_loop_enabled = false
		cam.position = p.ponto(28.0, -6.0) + Vector3.UP * 3.0; cam.look_at(p.ponto(42.0, -21.0) + Vector3.UP * 3.2); m.festa(1.0)
		RenderingServer.render_loop_enabled = true
		for w in 6: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/g_%s.png" % [arg[0], def.id]); RenderingServer.render_loop_enabled = false
		cam.position = p.ponto(30.0, 0) + Vector3.UP * 3.4; cam.look_at(p.ponto(90.0, 0) + Vector3.UP * 6)
		RenderingServer.render_loop_enabled = true
		for w in 5: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/m_%s.png" % [arg[0], def.id])
		var mc := m._vista_livre(70.0)
		if mc != Vector3.INF:
			var de := (p.ponto(70.0, 0) - mc); de.y = 0; cam.position = mc + de.normalized() * 95 + Vector3.UP * 34; cam.look_at(mc + Vector3.UP * 22)
			for w in 5: await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png("%s/n_%s.png" % [arg[0], def.id])
		RenderingServer.render_loop_enabled = false
		m.queue_free()
		await get_tree().process_frame
	get_tree().quit()
