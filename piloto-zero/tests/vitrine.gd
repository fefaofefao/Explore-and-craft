extends Node3D
## Fotos do carro de perto: vitrine.tscn -- <pasta>
func _ready() -> void:
	Jogo.sem_salvar = true; Jogo.d = Jogo.novo(); for s in Dados.SLOTS: Jogo.d.equip[s] = Jogo.nova_peca(1, s)
	var a := OS.get_cmdline_user_args(); var p := Pista.new(Dados.pista("serra")); var mu := Mundo.new(); add_child(mu); mu.montar(p)
	var c := Carro3D.new(); mu.add_child(c); c.do_jogador(); c.pneu(Dados.COMPOSTOS.macio.cor)
	var s := p.L * .34; c.position = p.ponto(s, .5); c.look_at(c.position + p.frente(s))
	var cam := Camera3D.new(); cam.fov = 50; add_child(cam); cam.make_current(); var i := 0
	for q in [[2.85, 1.7, 6.2, 1], [2.1, 1.0, 6.0, 1], [.6, 1.9, 6.4, 5], [0.0, 2.6, 7.0, 9], [1.55, .7, 3.0, 9], [2.75, 1.25, 2.6, 9]]:
		c.formato(q[3], q[3]); if i == 3: c.cores(Color("2f6bff"), Color.WHITE, Color("ffd400"), 1); c.numero(47)
		cam.position = c.position + c.basis * Vector3(sin(q[0]) * q[2], q[1], cos(q[0]) * q[2]); cam.look_at(c.position + Vector3.UP * .45 + (c.basis * Vector3(0, .2, -.6) if q[2] < 4 else Vector3.ZERO))
		for w in 4: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/v%d.png" % [a[0], i]); i += 1
	get_tree().quit()
