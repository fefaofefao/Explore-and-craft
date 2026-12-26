extends Node
## Efeitos, música e motor.
var _sfx := {}
var _vozes: Array[AudioStreamPlayer] = []
var _i := 0
var _mus: AudioStreamPlayer
var _motor: AudioStreamPlayer
var _chuva: AudioStreamPlayer
var _atual := ""
var _tocando := ""
var _motor2: AudioStreamPlayer
var _rival: AudioStreamPlayer
var _gente: AudioStreamPlayer
var _pneu: AudioStreamPlayer
var _amb: AudioStreamPlayer
var _amb_n := ""
var grau_motor := 1      # peça de motor equipada: do ronco rouco ao grito agudo
var _pan: AudioEffectPanner
var _filtros: Array[AudioEffectLowPassFilter] = []
var _sinc: AudioStreamSynchronized
var _tensao := 0.0
var _abafa := 0.0
var _marcha := 0
var _troca := 0.0
var _giro := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_vozes.append(p)
	_mus = AudioStreamPlayer.new(); add_child(_mus)
	_motor = AudioStreamPlayer.new(); add_child(_motor)
	_chuva = AudioStreamPlayer.new(); add_child(_chuva); _amb = AudioStreamPlayer.new(); add_child(_amb)
	_motor2 = AudioStreamPlayer.new(); add_child(_motor2); _rival = AudioStreamPlayer.new(); add_child(_rival); _gente = AudioStreamPlayer.new(); add_child(_gente); _pneu = AudioStreamPlayer.new(); add_child(_pneu)
	var be := AudioServer.bus_count; AudioServer.add_bus(be); AudioServer.set_bus_name(be, "Efeitos")
	for q in _vozes + [_chuva, _gente, _pneu, _amb]: q.bus = "Efeitos"
	for n in ["Musica", "Motor", "Rival"]:
		var b := AudioServer.bus_count; AudioServer.add_bus(b); AudioServer.set_bus_name(b, n)
		var f := AudioEffectLowPassFilter.new(); AudioServer.add_bus_effect(b, f); AudioServer.set_bus_effect_enabled(b, 0, false); _filtros.append(f)
	_pan = AudioEffectPanner.new(); AudioServer.add_bus_effect(AudioServer.get_bus_index("Rival"), _pan)
	_mus.bus = "Musica"; _motor.bus = "Motor"; _motor2.bus = "Motor"; _rival.bus = "Rival"
	volumes()

## Níveis escolhidos em Ajustes (1 = mistura original).
func volumes() -> void:
	for q in [["Efeitos", "vol_som"], ["Motor", "vol_motor"], ["Rival", "vol_motor"], ["Musica", "vol_mus"]]:
		var v: float = Jogo.d.get(q[1], 1.0); AudioServer.set_bus_volume_db(AudioServer.get_bus_index(q[0]), linear_to_db(maxf(v, .0001)))
## Acelerada curta para ouvir o nível escolhido.
func amostra_motor() -> void:
	if _motor.playing: return
	var tw := create_tween(); tw.tween_method(func(x): motor(x, 1.0), 20.0, 62.0, .9); tw.tween_callback(func(): motor(0, 0))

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
		_mus.stop(); _tocando = ""
		return
	if _mus.playing and _tocando == n: return
	var s: AudioStream
	if n == "corrida": s = _camadas()
	else: s = _carrega(n); if s is AudioStreamOggVorbis: s.loop = true
	if s == null: return
	_tocando = n; _mus.stream = s; _mus.volume_db = -10.0 if n == "corrida" else -11.0
	_mus.play()

## A música da corrida são duas faixas em sincronia: a base e a camada que entra quando a disputa aperta.
func _camadas() -> AudioStream:
	if _sinc == null:
		_sinc = AudioStreamSynchronized.new(); _sinc.stream_count = 2
		for i in 2:
			var o := _carrega(["corrida_base", "corrida_forca"][i]) as AudioStreamOggVorbis; o.loop = true; _sinc.set_sync_stream(i, o)
	_tensao = 0.35; _sinc.set_sync_stream_volume(1, linear_to_db(_tensao))
	return _sinc

## 0 = correndo sozinho, 1 = roda com roda na última volta.
func tensao(alvo: float, dt: float) -> void:
	if _sinc == null or _tocando != "corrida": return
	_tensao = move_toward(_tensao, clampf(alvo, 0.0, 1.0), dt * (.9 if alvo > _tensao else .28))
	_sinc.set_sync_stream_volume(1, linear_to_db(maxf(.001, _tensao)))

## Abafa música e motores enquanto o jogador decide.
func abafar(on: bool, dt: float) -> void:
	_abafa = move_toward(_abafa, 1.0 if on else 0.0, dt * 5.0)
	for i in _filtros.size():
		var b := AudioServer.get_bus_index(["Musica", "Motor", "Rival"][i])
		AudioServer.set_bus_effect_enabled(b, 0, _abafa > .01); _filtros[i].cutoff_hz = 20000.0 * pow(700.0 / 20000.0, _abafa)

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

## Motor do jogador: 8 marchas, com um laço grave e um agudo que se misturam conforme o giro.
const MARCHAS := [15.0, 26.0, 37.0, 48.0, 59.0, 70.0, 82.0, 104.0]
func motor(v: float, vol: float, dt := 0.016, parado := 0.0) -> void:
	if vol <= 0.01 or not Jogo.d.get("som", true):
		_motor.stop(); _motor2.stop(); return
	_laco(_motor, "motor"); _laco(_motor2, "motor_alto")
	var m := 0
	while m < 7 and v > MARCHAS[m]: m += 1
	if m < _marcha and v > MARCHAS[m] - 3.0: m = _marcha   # não fica trocando no limite
	if m != _marcha:
		if m > _marcha: _troca = .09; toca("marcha", -17, randf_range(.9, 1.1))
		_marcha = m
	_troca = maxf(0.0, _troca - dt)
	var alvo := clampf(v / MARCHAS[m], .30, 1.08) if v > 1.0 else .30 + parado
	if _troca > 0.0: alvo *= .82
	_giro = lerpf(_giro, alvo, minf(1.0, dt * 14.0))
	var tom := .42 + _giro * (.72 + m * .055); var alto := smoothstep(.50, .98, _giro)
	var gr := (clampi(grau_motor, 1, 10) - 1) / 9.0; tom *= .93 + gr * .17; alto = clampf(alto + (gr - .3) * .16 * _giro, 0.0, 1.0)
	_motor.pitch_scale = tom; _motor2.pitch_scale = tom
	_motor.volume_db = linear_to_db(vol * cos(alto * PI * .42)) - 15.0; _motor2.volume_db = linear_to_db(maxf(.001, vol * sin(alto * PI * .5))) - 17.0

## Rival mais próximo: perto = alto; aproxima = agudo, afasta = grave; lado = -1..1.
func rival(perto: float, vel: float, chegando: float, lado: float) -> void:
	if perto <= 0.02 or not Jogo.d.get("som", true): _rival.stop(); return
	_laco(_rival, "motor_alto")
	_rival.pitch_scale = clampf((.72 + vel / 170.0) * (1.0 + clampf(chegando / 90.0, -.16, .16)), .4, 2.0); _rival.volume_db = linear_to_db(perto * perto) - 17.0; _pan.pan = clampf(lado, -.8, .8)

func _nivel(p: AudioStreamPlayer, n: String, v: float, db: float, tom := 1.0) -> void:
	if v <= 0.02 or not Jogo.d.get("som", true): p.stop(); return
	_laco(p, n); p.volume_db = linear_to_db(v) + db; p.pitch_scale = tom
func multidao(v: float) -> void: _nivel(_gente, "multidao", v, -15.0)
## Som do lugar: mar, mata, vento, cidade. Cada tema de pista tem o seu.
func ambiente(tema: String, v: float) -> void:
	if tema != _amb_n: _amb.stop(); _amb_n = tema
	_nivel(_amb, "amb_" + tema, v if tema != "" else 0.0, -15.0)
func pneu(v: float) -> void: _nivel(_pneu, "pneu", v, -21.0, .9 + v * .2)
func calar() -> void:
	motor(0, 0); rival(0, 0, 0, 0); multidao(0); pneu(0); chuva(0); ambiente("", 0); abafar(false, 1.0)

func chuva(v: float) -> void:
	if v <= 0.02 or not Jogo.d.get("som", true):
		_chuva.stop()
		return
	_laco(_chuva, "chuva")
	_chuva.volume_db = linear_to_db(v) - 14.0

func vibra(ms: int) -> void:
	if Jogo.d.get("vibra", true): Input.vibrate_handheld(ms)
