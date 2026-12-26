extends Node
## Efeitos, música e motor.
var _sfx := {}
var _vozes: Array[AudioStreamPlayer] = []
var _i := 0
var _mus: AudioStreamPlayer
var _motor: AudioStreamPlayer
var _chuva: AudioStreamPlayer
var _atual := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_vozes.append(p)
	_mus = AudioStreamPlayer.new(); add_child(_mus)
	_motor = AudioStreamPlayer.new(); add_child(_motor)
	_chuva = AudioStreamPlayer.new(); add_child(_chuva)

func _carrega(n: String) -> AudioStream:
	if not _sfx.has(n):
		var s: AudioStream = null
		for e in [".wav", ".ogg"]:
			if ResourceLoader.exists("res://assets/audio/" + n + e):
				s = load("res://assets/audio/" + n + e)
		_sfx[n] = s
	return _sfx[n]

func toca(n: String, vol := 0.0, tom := 1.0) -> void:
	if not Jogo.d.get("som", true): return
	var s := _carrega(n)
	if s == null: return
	var p := _vozes[_i]
	_i = (_i + 1) % _vozes.size()
	p.stream = s
	p.volume_db = vol
	p.pitch_scale = tom
	p.play()

func musica(n: String) -> void:
	_atual = n
	if not Jogo.d.get("musica", true) or n == "":
		_mus.stop()
		return
	var s := _carrega(n)
	if s == null or (_mus.playing and _mus.stream == s): return
	if s is AudioStreamOggVorbis: s.loop = true
	_mus.stream = s
	_mus.volume_db = -11.0
	_mus.play()

func atualizar_musica() -> void:
	musica(_atual)

func _laco(p: AudioStreamPlayer, n: String) -> void:
	if p.playing: return
	var s := _carrega(n)
	if s == null: return
	if s is AudioStreamWAV:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_end = int(s.get_length() * s.mix_rate)
	elif s is AudioStreamOggVorbis: s.loop = true
	p.stream = s
	p.play()

## giro 0..1; vol 0..1
func motor(giro: float, vol: float) -> void:
	if vol <= 0.01 or not Jogo.d.get("som", true):
		_motor.stop()
		return
	_laco(_motor, "motor")
	_motor.pitch_scale = clampf(0.55 + giro * 1.35, 0.3, 2.6)
	_motor.volume_db = linear_to_db(vol) - 15.0

func chuva(v: float) -> void:
	if v <= 0.02 or not Jogo.d.get("som", true):
		_chuva.stop()
		return
	_laco(_chuva, "chuva")
	_chuva.volume_db = linear_to_db(v) - 14.0

func vibra(ms: int) -> void:
	if Jogo.d.get("vibra", true): Input.vibrate_handheld(ms)
