extends Node
## Disco cheio não pode apagar o progresso. Rodar com tools/disco.sh (precisa de uma pasta de 1 MB).
func _ready() -> void:
	Jogo.sem_salvar = false; Jogo.d.moedas = 4321; Jogo.salvar(); var av := [0]; Jogo.nao_salvou.connect(func(): av[0] += 1)
	var b := PackedByteArray(); b.resize(4096); var f := FileAccess.open("user://lixo", FileAccess.WRITE)
	for i in 400: f.store_buffer(b); f.flush()
	f.close(); Jogo.d.moedas = 5000; for i in 3: Jogo.salvar()
	Jogo.carregar(); var cheio: int = Jogo.d.moedas; DirAccess.remove_absolute("user://lixo")
	Jogo.d.moedas = 6000; Jogo.salvar(); Jogo.carregar(); var livre: int = Jogo.d.moedas
	# queda entre as duas trocas de nome
	DirAccess.rename_absolute(Jogo.ARQ, Jogo.ARQ + ".tmp"); Jogo.carregar(); var meio: int = Jogo.d.moedas
	print("DISCO CERTO" if cheio == 4321 and av[0] == 3 and livre == 6000 and meio == 6000 else "DISCO RUIM %s" % [[cheio, av, livre, meio]]); get_tree().quit()
