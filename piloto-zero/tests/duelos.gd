extends Node
## Chance de vencer cada nível de duelo com corridas completas. uso: duelos.tscn -- <nível 1-3> <estilo 0-2> [voltas pelos 12 rivais]
const Sim := preload("res://tests/sim.gd")
func _ready() -> void:
	Jogo.sem_salvar = true; Jogo.d = Jogo.novo(); var a := OS.get_cmdline_user_args(); var nv := int(a[0]); var es := int(a[1]); var n := int(a[2]) if a.size() > 2 else 2
	var s = Sim.new(); var li: int = [3, 12, 27][nv - 1]; var ps := {}; var sai := "duelo %d estilo %s:" % [nv, ["auto", "aleat", "bom"][es]]
	for mu in [1.0, 1.3]:
		var v := 0; var t := 0
		for q in n: for r in Dados.RIVAIS:
			var id: String = Dados.FICHA[r.nome][0]; if not ps.has(id): ps[id] = Pista.new(Dados.pista(id))
			var c: Corrida = s.correr(ps[id], Dados.forca_rivais(li) * mu, li, es, 300 + t, {"chefe": r.nome, "duelo": nv}); t += 1; var ch: int = c.carros.filter(func(o): return o.nome == r.nome)[0].colocacao
			if c.eu.colocacao < ch and c.eu.colocacao <= [8, 3, 1][nv - 1]: v += 1
		sai += "  carro x%.1f vence %d%%" % [mu, 100 * v / t]
	print(sai); get_tree().quit()
