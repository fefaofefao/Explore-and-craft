class_name Diario
extends RefCounted
## Caixa-preta: durante a corrida anota quadros por segundo, memória e a última etapa. Se o jogo cair ou
## congelar, a abertura seguinte acha o arquivo sem o "fim" e mostra o relatório ao jogador.
const ARQ := "user://diario.json"
const ARQ_TRAVA := "user://trava.txt"
static var marca := ""             # última etapa em que o jogo entrou
static var _ativo := false; static var _ini := 0; static var _lin := []; static var _info := ""
static var _bate := 0; static var _fio: Thread; static var _sai := false; static var _erros: Erros

class Erros extends Logger:
	var lista := {}; var tr := Mutex.new()
	func _log_error(fn: String, arq: String, lin: int, cod: String, por: String, _e: bool, _t: int, _b: Array[ScriptBacktrace]) -> void:
		var k := "%s:%d %s" % [arq.get_file(), lin, (por if por != "" else cod).left(90)]
		tr.lock(); if lista.has(k) or lista.size() < 8: lista[k] = int(lista.get(k, 0)) + 1
		tr.unlock()
	func _log_message(_m: String, _e: bool) -> void: pass
	func texto() -> String:
		tr.lock(); var s := ""; for k in lista: s += "\nerro %d× %s" % [lista[k], k]
		tr.unlock(); return s

static func ligar() -> void:
	if _erros == null: _erros = Erros.new(); OS.add_logger(_erros)
	if _fio == null: _sai = false; _fio = Thread.new(); _fio.start(_vigia)
static func desligar() -> void:
	if _fio: _sai = true; _fio.wait_to_finish(); _fio = null
	if _erros: OS.remove_logger(_erros); _erros = null

static func comecar(info: String) -> void:
	_info = info; _lin = []; _ini = Time.get_ticks_msec(); marca = "início"; bate(); _ativo = true; anotar(0.0)
static func bate() -> void: _bate = Time.get_ticks_msec()
## Uma linha a cada janela de medição; guarda as 14 últimas.
static func anotar(fps: float, extra := "") -> void:
	if not _ativo: return
	_lin.append("%3d s · %2d q/s · uso %d · livre %d · vídeo %d · nós %d%s" % [(Time.get_ticks_msec() - _ini) / 1000, roundi(fps), _uso(), int(OS.get_memory_info().get("available", 0)) / 1048576, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), " · " + extra if extra != "" else ""])
	if _lin.size() > 14: _lin.pop_front()
	_grava(false)
## Memória do processo em MB (o contador da engine vem zerado na versão final).
static func _uso() -> int:
	var f := FileAccess.open("/proc/self/statm", FileAccess.READ)
	if f == null: return 0
	var p := f.get_line().split(" "); return int(p[1]) * 4096 / 1048576 if p.size() > 1 else 0
static func terminar() -> void:
	if _ativo: _ativo = false; _grava(true)
	_lin = []
## O Android pode fechar o jogo em segundo plano: isso não conta como travamento.
static func pausar(on: bool) -> void:
	if _lin.is_empty(): return
	if on:
		if _ativo: _ativo = false; _grava(true)
	else: bate(); _ativo = true; _grava(false)
static func _grava(fim: bool) -> void:
	var f := FileAccess.open(ARQ, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"fim": fim, "info": _info, "marca": marca, "lin": _lin, "err": _erros.texto() if _erros else ""})); f.close()

## Roda à parte: se o jogo para de responder por 5 s durante a corrida, registra em que etapa foi.
static func _vigia() -> void:
	var avisou := false
	while not _sai:
		OS.delay_msec(250)
		var par := Time.get_ticks_msec() - _bate
		if not _ativo or par < 5000: avisou = false; continue
		if avisou: continue
		avisou = true; var f := FileAccess.open(ARQ_TRAVA, FileAccess.WRITE)
		if f: f.store_string("Congelou na etapa: %s, aos %d s" % [marca, (_bate - _ini) / 1000]); f.close()

## Texto do último travamento, ou "" se a última corrida terminou bem. Consome os arquivos.
static func relatorio() -> String:
	if not FileAccess.file_exists(ARQ): return ""
	var d = JSON.parse_string(FileAccess.get_file_as_string(ARQ)); var t := FileAccess.get_file_as_string(ARQ_TRAVA) if FileAccess.file_exists(ARQ_TRAVA) else ""
	DirAccess.remove_absolute(ARQ); if t != "": DirAccess.remove_absolute(ARQ_TRAVA)
	if not d is Dictionary: return ""
	if d.get("fim", true): return ""
	return "%s\n%s\n%s%s" % [d.info, t if t != "" else "Fechou depois da etapa: %s" % d.marca, "\n".join(PackedStringArray(d.lin)), d.err]
