extends Node
## Confere os traçados: comprimento, distância entre trechos vizinhos, curva mais fechada e tempo de volta.
const Sim := preload("res://tests/sim.gd")
func _ready() -> void:
	Jogo.sem_salvar = true
	for def in Dados.PISTAS:
		var p := Pista.new(def); var perto := 1e9; var onde := Vector2.ZERO
		for i in range(0, p.n, 2):
			for j in range(i + 2, p.n, 2):
				var a := mini(j - i, p.n - j + i) * p.ds
				if a < 90.0: continue
				var q := Vector2(p.pos[i].x - p.pos[j].x, p.pos[i].z - p.pos[j].z).length()
				if q < perto: perto = q; onde = Vector2(p.pos[i].x, p.pos[i].z) / 1.25
		var k := 0.0; for x in p.curva: k = maxf(k, absf(x))
		var c = Sim.new().correr(p, Dados.forca_rivais(10), 10, 2, 7)
		print("%s L=%d perto=%d em %s raio=%d corrida=%.1f volta=%.1f favor=%.1f %s" % [def.id, p.L, perto, onde, 1.0 / k, c.tempo, c.melhor_volta, p.retas, "RUIM" if perto < 45.0 or 1.0 / k < 11.0 else "ok"])
	get_tree().quit()
