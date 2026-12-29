extends Node
## Colocação média por pista, com carro do nível dos rivais: porpista.tscn -- estilo N   (nenhuma pista pode ser muito mais fácil)
const Sim := preload("res://tests/sim.gd")
func _ready() -> void:
	Jogo.sem_salvar = true; var a := OS.get_cmdline_user_args(); var N := int(a[1]); var s = Sim.new()
	for i in range(int(a[2]), int(a[3])):
		var def: Dictionary = Dados.PISTAS[i]; var p := Pista.new(def); var so := 0.0; var v := 0; var ul := 0
		for k in N: var c = s.correr(p, Dados.forca_rivais(8), 8, int(a[0]), 300 + k); so += c.eu.colocacao; v += int(c.eu.colocacao == 1); ul += c.ultrapassagens
		print("P %s media=%.2f vit=%d/%d ultrap=%.1f" % [def.id, so / N, v, N, float(ul) / N])
	get_tree().quit()
