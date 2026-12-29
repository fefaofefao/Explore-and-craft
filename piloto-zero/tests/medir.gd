extends Node
## Mede a colocação média conforme liga, relação carro/rivais e jeito de jogar. Saída: liga,estilo,mult,pos1..pos8
const Sim := preload("res://tests/sim.gd")
func _ready() -> void:
	Jogo.sem_salvar = true
	var a := OS.get_cmdline_user_args(); var liga := int(a[0]); var estilo := int(a[1]); var N := int(a[2]) if a.size() > 2 else 24
	var s = Sim.new(); var ps := []
	for def in Dados.PISTAS: ps.append(Pista.new(def))
	for mult in [0.7, 1.0, 1.4]:
		var h := [0, 0, 0, 0, 0, 0, 0, 0]
		for k in N: h[s.correr(ps[k % ps.size()], Dados.forca_rivais(liga) * mult, liga, estilo, 100 + k).eu.colocacao - 1] += 1
		print("M,%d,%d,%.2f,%s" % [liga, estilo, mult, ",".join(h.map(func(x): return str(x)))])
	get_tree().quit()
