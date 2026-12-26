extends Node
## Abre um save da versão 1.0 e confere que nada se perdeu.
func _ready() -> void:
	var a: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0])); Jogo.sem_salvar = true
	var f := FileAccess.open(Jogo.ARQ, FileAccess.WRITE); f.store_string(JSON.stringify(a)); f.close(); Jogo.carregar(); DirAccess.remove_absolute(Jogo.ARQ)
	for k in ["moedas", "gemas", "liga", "pontos", "corridas", "nome"]: print(k, " ", a[k], " -> ", Jogo.d[k], "" if str(a[k]) == str(Jogo.d[k]) or float(a[k]) == float(Jogo.d[k]) else "  DIFERENTE")
	print("inv ", a.inv.size(), " -> ", Jogo.d.inv.size(), "  equip ", a.equip.size(), " -> ", Jogo.d.equip.size(), " piloto ", Jogo.d.piloto, " equipe ", Jogo.d.equipe, " fichas ", Jogo.d.fichas)
	var m = load("res://src/main.tscn").instantiate(); add_child(m)
	for t in ["garagem", "pilotos", "carreira", "loja", "passe", "inicio"]: 
		for i in 20: await get_tree().process_frame
		m.mostrar(t)
	for i in 20: await get_tree().process_frame
	print("janelas ", m.janelas.get_child_count()); get_tree().quit()
