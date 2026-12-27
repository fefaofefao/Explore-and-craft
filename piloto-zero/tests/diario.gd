extends Node
## Caixa-preta: queda, congelamento, erro de script, fim normal e pausa do Android.
var ruins := 0
func ok(n: String, c: bool) -> void:
	if not c: ruins += 1; print("RUIM ", n)
func _ready() -> void:
	Jogo.sem_salvar = true; Diario.relatorio(); Diario.ligar()
	Diario.comecar("info"); Diario.anotar(58, "nível 3"); Diario.marca = "evento x"; Diario.anotar(12); push_error("teste de erro"); Diario.anotar(3)
	var r := Diario.relatorio(); ok("queda", "info" in r and "3 q/s" in r and "evento x" in r); ok("erro", "teste de erro" in r); ok("uma vez só", Diario.relatorio() == "")
	Diario.comecar("i2"); Diario.anotar(60); Diario.terminar(); ok("fim normal", Diario.relatorio() == "")
	Diario.comecar("i3"); Diario.anotar(60); Diario.pausar(true); ok("segundo plano", Diario.relatorio() == "")
	Diario.pausar(false); ok("voltou e caiu", "i3" in Diario.relatorio())
	Diario.comecar("i4"); Diario.marca = "simulação"; OS.delay_msec(5700); var t := Diario.relatorio(); ok("congelou", "Congelou na etapa: simulação" in t); print(r); print(t)
	Diario.terminar(); Diario.relatorio(); Diario.desligar(); print("DIARIO CERTO" if ruins == 0 else "RUINS %d" % ruins); get_tree().quit()
