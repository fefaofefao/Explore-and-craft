extends Node
func _ready() -> void:
	Jogo.sem_salvar = false
	Jogo.d.moedas = 987654; Jogo.salvar(); Jogo.salvar()
	print("existe ", FileAccess.file_exists(Jogo.ARQ), " bak ", FileAccess.file_exists(Jogo.ARQ + ".bak"))
	Jogo.d.moedas = 1; Jogo.carregar(); print("moedas ", Jogo.d.moedas)
	for f in ["", ".bak"]: DirAccess.remove_absolute(Jogo.ARQ + f)
	get_tree().quit()
