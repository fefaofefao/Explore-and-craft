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
var aba_desafios := "hoje"
var _copa := ""
var _duelo := {}
var _ocupado := false
var _cam_ini: Camera3D
var _t := 0.0
var _toasts: VBoxContainer

func _ready() -> void:
	randomize()
	Engine.max_fps = 60
	if Jogo.d.q_versao != str(ProjectSettings.get_setting("application/config/version")): Jogo.d.q_versao = str(ProjectSettings.get_setting("application/config/version")); Jogo.d.q_teto = 3  # versão nova: mede de novo
	get_viewport().get_window().size_changed.connect(_margens)
	ui = CanvasLayer.new(); add_child(ui)
	_margens(); qualidade()
	janelas = Control.new(); janelas.set_anchors_preset(Control.PRESET_FULL_RECT); janelas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toasts = UI.vb(8); _toasts.set_anchors_preset(Control.PRESET_TOP_WIDE); _toasts.offset_top = margem + 160
	veu = ColorRect.new(); veu.color = UI.TINTA; veu.set_anchors_preset(Control.PRESET_FULL_RECT); veu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(janelas); ui.add_child(_toasts); ui.add_child(veu)
	Jogo.nao_salvou.connect(_nao_salvou)
	await mostrar("inicio")   # a troca de tela fecha as janelas: o relatório só pode abrir depois dela
	if not Jogo.sem_salvar:
		var r := Diario.relatorio(); Diario.ligar()
		if r != "":
			if Jogo.d.qual_auto and Jogo.d.q_nivel > 0: Jogo.d.q_nivel -= 1; Jogo.d.q_teto = Jogo.d.q_nivel; Jogo.d.q_dia = Jogo.hoje(); Jogo.salvar(); qualidade()
			popup(Telas.Travou.new(self, r))
		var g := Jogo.corrida_guardada(); if not g.is_empty(): popup(Telas.Retomar.new(self, g))

var _aviso_t := -60000
func _nao_salvou() -> void:
	if Time.get_ticks_msec() - _aviso_t < 60000: return
	_aviso_t = Time.get_ticks_msec(); toast.call_deferred("Sem espaço no celular: não deu para salvar", UI.CORAL)

func _margens() -> void:
	var j := get_window().size; var s := DisplayServer.get_display_safe_area()
	margem = 14.0
	if OS.has_feature("mobile") and j.x > 0: margem = maxf(14.0, s.position.y / minf(j.x / 720.0, j.y / 1600.0) + 6.0)   # tela larga tem faixas ao lado: aí quem manda é a altura

## Primeira vez neste aparelho: placa de vídeo modesta já começa no nível leve, sem esperar engasgar.
static func nivel_da_gpu(g: String) -> int:
	var s := g.to_lower(); var r := RegEx.new(); r.compile("(\\d{2,4})"); var x := r.search(s); var n := int(x.get_string(1)) if x else 0
	if "powervr" in s or "mali-t" in s or "mali-4" in s: return 0 if "mali" in s or "ge8" in s else 1
	if "adreno" in s: return 0 if n < 612 else (1 if n < 642 else 2)
	if "mali-g" in s: return 0 if n < 57 else (1 if n in [57, 68, 610, 615] else 2)
	return 2
func qualidade() -> void:
	var gpu := RenderingServer.get_video_adapter_name()
	if Jogo.d.gpu != gpu and gpu != "":
		if Jogo.d.qual_auto and (Jogo.d.gpu != "" or Jogo.d.fps == 0): Jogo.d.q_nivel = nivel_da_gpu(gpu); Jogo.d.q_teto = 3
		Jogo.d.gpu = gpu
	var q := nivel()
	# telas de 1440 pontos ou mais: o 3D para em 1080 de largura (no Ultra a placa desenhava quase o dobro sem ganho visível)
	get_viewport().scaling_3d_scale = [0.55, 0.68, 0.85, 1.0][q] * minf(1.0, 1080.0 / maxf(1.0, get_window().size.x))
	get_viewport().msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][q]
	if nome_tela != "corrida": RenderingServer.directional_shadow_atlas_set_size(1024 if q < 2 else 2048, true)   # no meio da corrida não recria a sombra
	Mundo.detalhe = q; Carro3D.traco_max = [16.0, 26.0, 38.0, 38.0][q]; Carro3D.leve_max = [8.0, 11.0, 15.0, 24.0][q]
	var mu: Mundo = fundo if fundo is Mundo else (fundo.mundo if fundo is Corrida3D else null)
	if mu: mu.qualidade()

## 0 a 3. No automático quem decide é a medição feita durante as corridas.
static func nivel() -> int:
	return clampi(int(Jogo.d.q_nivel), 0, 3) if Jogo.d.qual_auto else [0, 2, 3][int(Jogo.d.qualidade)]

var _jan_t := 0; var _jan_n := 0; var _ruins := 0; var _boas := 0; var _soma := 0.0; var _jans := 0
func _mede() -> void:
	if nome_tela != "corrida" or _ocupado or Jogo.sem_salvar: _jan_t = 0; return
	var agora := Time.get_ticks_msec()
	if _jan_t == 0: _jan_t = agora + 2000; _jan_n = 0; return   # os 2 primeiros segundos são de carga
	if agora < _jan_t: _jan_n = 0; return
	_jan_n += 1
	if agora - _jan_t < 2500: return
	var fps := _jan_n * 1000.0 / (agora - _jan_t); Diario.anotar(fps, "nível %d" % nivel()); avaliar(fps); _jan_t = agora; _jan_n = 0

## Recebe os quadros por segundo de uma janela de 2,5 s. Desce na hora; só sobe entre corridas.
func avaliar(fps: float) -> void:
	_soma += fps; _jans += 1
	if not Jogo.d.qual_auto: return
	_boas = _boas + 1 if fps >= 57.0 else 0
	_ruins = _ruins + (2 if fps < 34.0 else 1) if fps < 49.0 else 0
	if _ruins >= 2 and Jogo.d.q_nivel > 0:
		Jogo.d.q_nivel -= 1; Jogo.d.q_teto = Jogo.d.q_nivel; Jogo.d.q_dia = Jogo.hoje(); _ruins = 0; _boas = 0; _jan_t = Time.get_ticks_msec() + 800; qualidade()
func fim_medicao() -> void:
	if _jans > 0: Jogo.d.fps = int(round(_soma / _jans))
	if Jogo.d.q_teto < 3 and Jogo.d.q_dia != Jogo.hoje(): Jogo.d.q_teto = 3   # a queda pode ter sido calor: em outro dia vale tentar de novo
	if Jogo.d.qual_auto and _boas >= 8 and Jogo.d.q_nivel < Jogo.d.q_teto: Jogo.d.q_nivel += 1; qualidade()
	_soma = 0.0; _jans = 0; _boas = 0; _ruins = 0; _jan_t = 0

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
	var grupo := {"inicio": "pista", "loja": "", "passe": "", "pilotos": "", "carreira": "", "desafios": "", "sede": "sede", "garagem": "oficina"}
	var troca3d: bool = grupo[n] != "" and (fundo == null or fundo.get_meta("g", "") != grupo[n])
	if troca3d: await _escurece(1.0, .15 if fundo else 0.0); await get_tree().process_frame
	_limpa()
	if troca3d:
		if grupo[n] == "oficina": var o := Oficina.new(); _troca_fundo(o); add_child(o)
		elif grupo[n] == "sede": var se := Sede3D.new(); se.topo = margem; _troca_fundo(se); add_child(se)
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
		"desafios": tela = Desafios.new(self, aba_desafios); aba_desafios = "hoje"
		"sede": tela = Desafios.Sede.new(self)
	ui.add_child(tela); ui.move_child(tela, 0)
	Som.calar(); Som.musica("menu")
	if n == "inicio": Som.ambiente(Dados.pista(ultima_pista).tema, .8)
	_ocupado = false
	if veu.color.a > 0: _escurece(0.0, .3)
	if n == "garagem" and not "oficina" in Jogo.d.visto and not Jogo.sem_salvar:
		Jogo.d.visto.append("oficina"); Jogo.salvar()
		popup(Carreira.Dialogo.new([["livia", "LÍVIA", "Oficina nova! Agora 2 peças do mesmo tipo e grau já se fundem, e a que está no carro também vale."],
			["livia", "LÍVIA", "Fundir junta os pares num toque; para escolher o projeto, toque na peça. E de olho na marca: 2 ou 4 peças iguais ligam um bônus de conjunto."]]))
	elif n == "garagem" and not "reforco" in Jogo.d.visto and not Jogo.sem_salvar and Jogo.d.equip.values().any(func(p): return p.g >= Dados.REF_MIN):
		Jogo.d.visto.append("reforco"); Jogo.salvar()
		popup(Carreira.Dialogo.new([["livia", "LÍVIA", "Novidade! Do grau 4 em diante, cada peça aceita 5 reforços. Toque em Reforçar: custa moedas e as peças que estão sobrando."],
			["pai", "SEU PAI", "Quando você funde, a peça sobe de grau e o reforço recomeça. Mas ela já nasce mais forte do que era, pode confiar."]]))
	if TUTOR.has(n) and not n in Jogo.d.visto and not Jogo.sem_salvar:
		Jogo.d.visto.append(n); Jogo.salvar(); popup(Carreira.Dialogo.new(TUTOR[n]))
	if n == "inicio":
		var cf := Jogo.copa_resultado()
		if not cf.is_empty():
			var top: bool = cf.pos <= 3
			popup(Carreira.Dialogo.new([["livia" if not top else Jogo.rosto(), "FIM DA " + cf.nome.to_upper(), ("Você fechou a Copa em %dº! Pódio de fim de semana. " if top else "Você fechou a Copa em %dº. ") % cf.pos + "Prêmio: %d gemas." % cf.g]])); Som.toca("vitoria" if top else "moeda", -4)
	if n == "inicio":
		Jogo.virar_semana()
		if not Jogo.d.jornal.is_empty(): popup(Desafios.Jornal.new(self))
	if n == "inicio" and Jogo.d.corridas > 0 and "inicio" in Jogo.d.visto and not "n160" in Jogo.d.visto and not Jogo.sem_salvar:
		Jogo.d.visto.append("n160"); Jogo.salvar()
		popup(Carreira.Dialogo.new([["livia", "LÍVIA", "Novidade! Cada pista tem 3 selos. Junte os três e você passa a dominá-la. Estão em Desafios, na aba Pistas."],
			["pai", "SEU PAI", "E a sede agora se vê de verdade, com obra e tudo. Ah, toque no seu rosto lá em cima para escolher nome e título."]]))
	elif n == "inicio" and Jogo.d.corridas > 3 and "n160" in Jogo.d.visto and not "n170" in Jogo.d.visto and not Jogo.sem_salvar and Dados.RIVAIS.any(func(r): return Jogo.trava_duelo(r.nome) == ""):
		Jogo.d.visto.append("n170"); Jogo.salvar()
		popup(Carreira.Dialogo.new([["livia", "LÍVIA", "Tem rival querendo te enfrentar! Em Desafios, na aba Rivais, toque em quem tiver a etiqueta Duelo."],
			["livia", "LÍVIA", "É sempre na pista de casa do rival. Se perder, nada sai da carreira. Se ganhar a Rixa, a pintura do carro é sua."]]))
	elif n == "inicio" and Jogo.d.corridas in [1, 2, 3] and not "g_garagem" in Jogo.d.visto and not Jogo.sem_salvar:
		Jogo.d.visto.append("g_garagem"); Jogo.salvar()
		popup(Carreira.Dialogo.new([["livia", "LÍVIA", "Bela estreia! Com as moedas da corrida, sorteie peças na Garagem: duas iguais se fundem numa melhor."], ["pai", "SEU PAI", "Depois toque em Melhores, que eu monto tudo no carro. Carro forte, corrida mais fácil!"]], func(): mostrar.call_deferred("garagem")))
	elif n == "inicio" and Jogo.d.corridas >= 4 and "n1100" in Jogo.d.visto and not "n1200" in Jogo.d.visto and not Jogo.sem_salvar:
		Jogo.d.visto.append("n1200"); Jogo.salvar(); var ab := Dados.pistas_abertas(Jogo.d.liga).size()
		popup(Carreira.Dialogo.new([["livia", "LÍVIA", "O calendário cresceu: agora são 12 pistas, cada uma com a própria regra! Você já tem %d abertas; as outras vêm com a carreira." % ab],
			["pai", "SEU PAI", "E se o celular fechar o jogo no meio da corrida, você continua de onde parou. Nos Ajustes dá para levar o progresso para outro celular."]]))
	elif n == "inicio" and Jogo.d.corridas >= 4 and "inicio" in Jogo.d.visto and not "n1100" in Jogo.d.visto and not Jogo.sem_salvar:
		Jogo.d.visto.append("n1100"); Jogo.salvar()
		popup(Carreira.Dialogo.new([["livia", "LÍVIA", "Agora pode entrar o safety car! Ninguém passa, o box fica barato e, na relargada, você toca quando ficar verde."],
			["livia", "LÍVIA", "E a sua volta recorde corre com você, como um carro transparente. Dá para desligar em Ajustes."],
			["pai", "SEU PAI", "Cada pista tem um desafio por semana. E correr todo dia aumenta sua sequência. Olha em Desafios!"]]))
	if n == "inicio" and not "inicio" in Jogo.d.visto and not Jogo.sem_salvar: _abertura()

## Explicação curta na primeira visita de cada tela.
const TUTOR := {
	"desafios": [["livia", "LÍVIA", "Aqui ficam os motivos para voltar: um presente por dia e três tarefas. Faça as três e o baú abre."],
		["livia", "LÍVIA", "De sexta a domingo tem Copa, com regra diferente e sem risco para a sua carreira. E veja em Rivais quem está de olho em você!"]],
	"sede": [["pai", "SEU PAI", "Cada degrau da carreira rende 1 ponto de obra. Dá para investir na pista, no box ou nos negócios."],
		["pai", "SEU PAI", "Não dá para ter tudo cedo: escolha um caminho. Se mudar de ideia, dá para refazer com gemas."]],
}
## Primeira vez: o pai apresenta o carro e a carreira.
func _abertura() -> void:
	Jogo.d.visto.append_array(["inicio", "n160"]); Jogo.salvar()
	if Jogo.d.corridas > 0:
		popup(Carreira.Dialogo.new([["pai", "SEU PAI", "Pintei tudo de novo enquanto você corria! Agora tem pilotos para contratar e equipes de olho em você."], ["livia", "LÍVIA", "E olha a tela Carreira: dá para ver cada degrau, cada prêmio e cada chefe até o topo."]])); return
	popup(Carreira.Dialogo.new([["pai", "SEU PAI", "Esse carro era meu. Hoje ele é seu. Eu cuido do motor, você cuida do resto."],
		["livia", "LÍVIA", "Oi! Sou a Lívia, sua engenheira. O carro anda sozinho. Você decide a estratégia: cartas, pneus, ataque e box."],
		["pai", "SEU PAI", "Salário eu não posso pagar… mas se você for bem, logo uma equipe de verdade vai ligar. Vamos nessa?"]]))

func _fundo_pista() -> void:
	var def: Dictionary = Dados.pista(ultima_pista) if ultima_pista != "" else Dados.pistas_abertas(Jogo.d.liga).pick_random()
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
	_t += dt; Diario.bate(); _mede()
	if _cam_ini and is_instance_valid(_cam_ini): _gira_camera()

func tela_mudou() -> void:
	if tela is Telas.Garagem or tela is Carreira.Pilotos: tela.mudou()
	elif nome_tela == "inicio": mostrar("inicio")

## Redesenha a tela atual sem transição (nome ou título mudou).
func refaz_topo() -> void:
	if tela is Desafios or tela is Desafios.Sede: tela._m()
	else: mostrar.call_deferred(nome_tela)

func popup(j: Control) -> void: janelas.add_child(j)

## Mostra no carro a peça da vitrine, antes de comprar.
func provar_vitrine(i: int) -> void:
	var p: Dictionary = Jogo.ver_vitrine().p[i]
	await mostrar("garagem")
	if tela is Telas.Garagem: tela.provar(p, i)
## Refaz só a loja, sem trocar o fundo nem fechar a janela aberta.
func mostrar_loja() -> void:
	if nome_tela == "loja": for c in tela.get_children(): tela.remove_child(c); c.queue_free()
	if nome_tela == "loja": tela._ready()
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

func preparar(copa := "", duelo := {}) -> void:
	if janelas.get_child_count() > 0: return
	_copa = copa; _duelo = duelo
	if not duelo.is_empty(): popup(Telas.Preparar.new(self, "", duelo)); return
	if copa != "": popup(Telas.Preparar.new(self, copa)); return
	if Jogo.d.proposta: popup(Carreira.Propostas.new(self, func(): (func(): popup(Telas.Preparar.new(self))).call_deferred())); return
	popup(Telas.Preparar.new(self))

func correr(sim: Corrida) -> void:
	if _ocupado: return
	_ocupado = true
	await _escurece(1.0); await get_tree().process_frame
	_limpa()
	var v := Corrida3D.new(); v.set_meta("g", "corrida"); _troca_fundo(v); add_child(v); v.montar(sim)
	Som.musica("")
	var h := Hud.new(); tela = h; ui.add_child(h); ui.move_child(h, 0); h.guardar.connect(guardar_corrida.bind(sim)); h.montar(v, margem); h.sair.connect(_sair); h.pausou.connect(func(on): Diario.pausar(on); _jan_t = 0)
	nome_tela = "corrida"; _ocupado = false
	if not Jogo.sem_salvar:
		var j := get_window().size
		Diario.comecar("%s · Android %s · %s\n%s · tela %dx%d · nível %d · %s · 2x %s · auto %s" % [ProjectSettings.get_setting("application/config/version"), OS.get_version(), OS.get_model_name(), RenderingServer.get_video_adapter_name(), j.x, j.y, nivel(), sim.pista.info.id, Jogo.d.vel2, Jogo.d.auto])
	await get_tree().process_frame
	_escurece(0.0, .4)

## Volta para a corrida que ficou pela metade, com o mundo como estava.
func retomar(g: Dictionary) -> void:
	_copa = g.copa; _duelo = g.duelo; ultima_pista = g.c.pista
	correr(Corrida.retomar(g.c, Desenhos.Cartao.pista(Dados.pista(g.c.pista))))
## Progresso trocado: refaz o começo com os dados novos.
func recomecar() -> void: Som.volumes(); Som.atualizar_musica(); nome_tela = ""; mostrar.call_deferred("inicio")
func guardar_corrida(s: Corrida) -> void: Jogo.guardar_corrida(s, _copa, _duelo)

func _sair(d: String) -> void:
	Diario.terminar(); fim_medicao(); nome_tela = ""; qualidade(); Jogo.salvar()
	if d == "revanche":
		await _ir_para("inicio"); preparar("", _duelo)
	elif d == "corrida":
		await _ir_para("inicio"); preparar(_copa if Jogo.copa_aberta() else "")
	else: mostrar(d)
func _ir_para(n: String) -> void:
	await mostrar(n)

func _notification(q: int) -> void:
	if q == NOTIFICATION_APPLICATION_PAUSED: Diario.pausar(true); _jan_t = 0
	elif q == NOTIFICATION_APPLICATION_RESUMED:
		if not get_tree().paused: Diario.pausar(false)   # em pausa, quem religa é o botão Continuar
		_jan_t = 0
	elif q == NOTIFICATION_EXIT_TREE: Diario.desligar()
	if q == NOTIFICATION_WM_GO_BACK_REQUEST:
		if janelas and janelas.get_child_count() > 0:
			var j := janelas.get_child(-1)
			if j.has_method("fechar"): j.fechar()   # o mesmo caminho do X: guarda o nome digitado e respeita a proposta
			elif not (j is Telas.Preparar and j._g): j.queue_free()
		elif nome_tela in ["garagem", "loja", "passe", "pilotos", "carreira", "desafios", "sede"]: mostrar("inicio")
		elif nome_tela == "inicio": Jogo.salvar(); get_tree().quit()
		elif nome_tela == "corrida" and tela is Hud: tela.pausar()
