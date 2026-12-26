extends Node3D
## Raiz do jogo: troca de telas, fundo 3D, transições e avisos.
var ui: CanvasLayer
var tela: Control
var janelas: Control
var veu: ColorRect
var fundo: Node3D
var nome_tela := ""
var margem := 0.0
var ultima_pista := ""
var forcar_pista := ""
var _ocupado := false
var _cam_ini: Camera3D
var _t := 0.0
var _toasts: VBoxContainer

func _ready() -> void:
	randomize()
	Engine.max_fps = 60
	get_viewport().get_window().size_changed.connect(_margens)
	ui = CanvasLayer.new(); add_child(ui)
	_margens(); qualidade()
	janelas = Control.new(); janelas.set_anchors_preset(Control.PRESET_FULL_RECT); janelas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toasts = UI.vb(8); _toasts.set_anchors_preset(Control.PRESET_TOP_WIDE); _toasts.offset_top = margem + 160
	veu = ColorRect.new(); veu.color = UI.TINTA; veu.set_anchors_preset(Control.PRESET_FULL_RECT); veu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(janelas); ui.add_child(_toasts); ui.add_child(veu)
	mostrar("inicio")

func _margens() -> void:
	var j := get_window().size; var s := DisplayServer.get_display_safe_area()
	margem = 14.0
	if OS.has_feature("mobile") and j.x > 0: margem = maxf(14.0, s.position.y * 720.0 / j.x + 6.0)

func qualidade() -> void:
	var q: int = Jogo.d.qualidade
	get_viewport().scaling_3d_scale = [0.62, 0.85, 1.0][q]
	get_viewport().msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][q]

func _escurece(a: float, t := .22) -> void:
	var tw := create_tween(); tw.tween_property(veu, "color:a", a, t); await tw.finished

func _limpa() -> void:
	if tela: tela.hide(); tela.process_mode = Node.PROCESS_MODE_DISABLED; tela.queue_free(); tela = null # sem desenhar nem processar até sumir
	for j in janelas.get_children(): j.queue_free()

func _troca_fundo(n: Node3D) -> void:
	if fundo and fundo != n: remove_child(fundo); fundo.queue_free()
	fundo = n; _cam_ini = null

func mostrar(n: String) -> void:
	if _ocupado: return
	_ocupado = true
	var grupo := {"inicio": "pista", "loja": "", "passe": "", "pilotos": "", "carreira": "", "garagem": "oficina"}
	var troca3d: bool = grupo[n] != "" and (fundo == null or fundo.get_meta("g", "") != grupo[n])
	if troca3d: await _escurece(1.0, .15 if fundo else 0.0); await get_tree().process_frame
	_limpa()
	if troca3d:
		if grupo[n] == "oficina": var o := Oficina.new(); _troca_fundo(o); add_child(o)
		else: _fundo_pista()
		fundo.set_meta("g", grupo[n])
	nome_tela = n
	match n:
		"inicio": tela = Telas.Inicio.new(self)
		"garagem": tela = Telas.Garagem.new(self)
		"loja": tela = Telas.Loja.new(self)
		"passe": tela = Telas.Passe.new(self)
		"pilotos": tela = Carreira.Pilotos.new(self)
		"carreira": tela = Carreira.new(self)
	ui.add_child(tela); ui.move_child(tela, 0)
	Som.motor(0, 0); Som.chuva(0); Som.musica("menu")
	_ocupado = false
	if veu.color.a > 0: _escurece(0.0, .3)
	if n == "garagem" and not "oficina" in Jogo.d.visto and not Jogo.sem_salvar:
		Jogo.d.visto.append("oficina"); Jogo.salvar()
		popup(Carreira.Dialogo.new([["livia", "LÍVIA", "Oficina nova! Agora 2 peças do mesmo tipo e grau já se fundem, e a que está no carro também vale."],
			["livia", "LÍVIA", "Em cada fusão você escolhe um de 3 projetos. E de olho na marca: 2 ou 4 peças iguais ligam um bônus de conjunto."]]))
	if n == "inicio" and not "inicio" in Jogo.d.visto and not Jogo.sem_salvar: _abertura()

## Primeira vez: o pai apresenta o carro e a carreira.
func _abertura() -> void:
	Jogo.d.visto.append("inicio"); Jogo.salvar()
	if Jogo.d.corridas > 0:
		popup(Carreira.Dialogo.new([["pai", "SEU PAI", "Pintei tudo de novo enquanto você corria! Agora tem pilotos para contratar e equipes de olho em você."], ["livia", "LÍVIA", "E olha a tela Carreira: dá para ver cada degrau, cada prêmio e cada chefe até o topo."]])); return
	popup(Carreira.Dialogo.new([["pai", "SEU PAI", "Esse carro era meu. Hoje ele é seu. Eu cuido do motor, você cuida do resto."],
		["livia", "LÍVIA", "Oi! Sou a Lívia, sua engenheira. O carro anda sozinho. Você decide a estratégia: cartas, pneus, ataque e box."],
		["pai", "SEU PAI", "Salário eu não posso pagar… mas se você for bem, logo uma equipe de verdade vai ligar. Vamos nessa?"]]))

func _fundo_pista() -> void:
	var def: Dictionary = Dados.pista(ultima_pista) if ultima_pista != "" else Dados.PISTAS[randi() % 6]
	ultima_pista = def.id
	var p := Desenhos.Cartao.pista(def)
	var mu := Mundo.new(); _troca_fundo(mu); add_child(mu); mu.montar(p)
	var c := Carro3D.new(); c.name = "Carro"; mu.add_child(c); c.do_jogador(); c.noite(mu._noite() != 0); c.pneu(Dados.COMPOSTOS.macio.cor)
	var s := p.L * .34
	for i in 40: # procura uma reta para estacionar
		if absf(p.curva_em(s)) + absf(p.curva_em(s + 25)) < .006: break
		s += 9.0
	c.position = p.ponto(s, 0.5); c.look_at(c.position + p.frente(s)); c.rotate_y(.5)
	_cam_ini = Camera3D.new(); _cam_ini.fov = 62; _cam_ini.far = 2600; mu.add_child(_cam_ini); _cam_ini.make_current(); _t = 0.0
	_gira_camera()

func _gira_camera() -> void:
	var c: Node3D = fundo.get_node("Carro"); var a := 2.6 + sin(_t * .16) * .55
	_cam_ini.position = c.position + Vector3(0, 2.0, 0) + c.basis * Vector3(sin(a) * 7.6, .35, cos(a) * 7.6)
	_cam_ini.look_at(c.position + Vector3.UP * .35)

func _process(dt: float) -> void:
	_t += dt
	if _cam_ini and is_instance_valid(_cam_ini): _gira_camera()

func tela_mudou() -> void:
	if tela is Telas.Garagem or tela is Carreira.Pilotos: tela.mudou()
	elif nome_tela == "inicio": mostrar("inicio")

func popup(j: Control) -> void: janelas.add_child(j)

func toast(t: String, cor := UI.TXT) -> void:
	for c in _toasts.get_children(): c.queue_free()
	var e := UI.est(UI.TINTA, UI.TINTA, 14, cor, 3); var p := UI.painel(e, 22, 10); p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(UI.rot(t, 27, cor, UI.F_FOR)); _toasts.add_child(p); UI.pop.call_deferred(p)
	var tw := p.create_tween(); tw.tween_interval(1.7); tw.tween_property(p, "modulate:a", 0.0, .3); tw.tween_callback(p.queue_free)

## Botão de dinheiro do modo teste.
func gratis(t: String) -> void:
	match t:
		"moedas": Jogo.ganhar(1000); toast("+1.000 moedas", UI.OURO)
		"gemas": Jogo.ganhar(0, 100); toast("+100 gemas", UI.CIANO)
		_: Jogo.ganhar(1000, 100); toast("+1.000 moedas e +100 gemas", UI.OURO)
	Som.toca("moeda"); Jogo.salvar()

func preparar() -> void:
	if janelas.get_child_count() > 0: return
	if Jogo.d.proposta: popup(Carreira.Propostas.new(self, func(): (func(): popup(Telas.Preparar.new(self))).call_deferred())); return
	popup(Telas.Preparar.new(self))

func correr(sim: Corrida) -> void:
	if _ocupado: return
	_ocupado = true
	await _escurece(1.0); await get_tree().process_frame
	_limpa()
	var v := Corrida3D.new(); v.set_meta("g", "corrida"); _troca_fundo(v); add_child(v); v.montar(sim)
	Som.musica("")
	var h := Hud.new(); tela = h; ui.add_child(h); ui.move_child(h, 0); h.montar(v, margem); h.sair.connect(_sair)
	nome_tela = "corrida"; _ocupado = false
	await get_tree().process_frame
	_escurece(0.0, .4)

func _sair(d: String) -> void:
	if d == "corrida":
		await _ir_para("inicio"); preparar()
	else: mostrar(d)
func _ir_para(n: String) -> void:
	await mostrar(n)

func _notification(q: int) -> void:
	if q == NOTIFICATION_WM_GO_BACK_REQUEST:
		if janelas and janelas.get_child_count() > 0: janelas.get_child(-1).queue_free()
		elif nome_tela in ["garagem", "loja", "passe", "pilotos", "carreira"]: mostrar("inicio")
		elif nome_tela == "inicio": Jogo.salvar(); get_tree().quit()
		elif nome_tela == "corrida": toast("Termine a corrida para sair", UI.TXT2)
