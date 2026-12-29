class_name Carreira
extends Telas.Base
## A estrada da carreira: um degrau por parada, seis lugares, um chefe no fim de cada um.
## Aqui também ficam propostas de equipe, cerimônia de subida e diálogos.

const PASSO := 196.0
const FAIXA := 150.0        # placa de cada liga
const COR_ZONA := ["ffd9a0", "cfe0ff", "ffe88a", "b5f5ea", "c3d6ff", "ffc4dc"]
var rol: ScrollContainer
var mapa: Control
var pino: Control
var _pos := 0.0:            # posição do pino em degraus
	set(x): _pos = x; _poe_pino()
var _t := 0.0

static func ultimo() -> int: return maxi(27, Jogo.d.liga + 2)
func _altura() -> float: return _y(-1) + 60.0
func _y(n: float) -> float:
	# de baixo para cima; cada liga abre espaço para a sua placa
	var tot := ultimo()
	var placas := func(x: float) -> float: return clampf(floorf(x / 5.0) + 1.0, 0.0, 6.0)
	return 90.0 + (tot - n) * PASSO + (6.0 - placas.call(maxf(n, -1.0))) * FAIXA
func _x(n: float) -> float: return 344.0 + sin(n * 1.15 + .6) * 150.0
func _ponto(n: float) -> Vector2:
	var a := floorf(n); var f := n - a; f = f * f * (3 - 2 * f) if f > 0 else 0.0
	return Vector2(_x(n), lerpf(_y(a), _y(a + 1), n - a))

func _ready() -> void:
	add_child(UI.fundo(Color("ffd9a0"), Color("f0b870")))
	rol = ScrollContainer.new(); rol.set_anchors_preset(PRESET_FULL_RECT); rol.offset_bottom = -NAV_ALT; rol.offset_top = topo + 82; rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; rol.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; add_child(rol)
	mapa = Control.new(); mapa.custom_minimum_size = Vector2(720, _altura()); mapa.mouse_filter = MOUSE_FILTER_PASS; rol.add_child(mapa); mapa.draw.connect(_estrada)
	for z in 6: _placa(z)
	for n in range(0, ultimo() + 1): _parada(n)
	pino = Control.new(); pino.mouse_filter = MOUSE_FILTER_IGNORE; mapa.add_child(pino)
	pino.draw.connect(func():
		for k in 2:
			var c := UI.TINTA if k == 0 else UI.LIMA; var g := 0.0 if k == 0 else 6.0
			pino.draw_colored_polygon(PackedVector2Array([Vector2(-26 + g, -34), Vector2(26 - g, -34), Vector2(0, 4 - g * 1.4)]), c))
	var q := UI.quadro(Jogo.rosto(), UI.LIMA, 108, 24); q.position = Vector2(-54, -138); pino.add_child(q)
	var f := UI.est(UI.TINTA, UI.TINTA, 0, UI.TINTA, 0); var ft := UI.painel(f, 0, 0); ft.set_anchors_preset(PRESET_TOP_WIDE); ft.offset_bottom = topo + 82; ft.mouse_filter = MOUSE_FILTER_IGNORE; add_child(ft)
	barra_topo(); barra_nav("carreira")
	var de: int = clampi(Jogo.d.rota_vista, 0, Jogo.d.liga); _pos = de
	await get_tree().process_frame
	await get_tree().process_frame
	_rola()
	if de < Jogo.d.liga:
		var tw := create_tween(); tw.tween_interval(.5); tw.tween_callback(func(): Som.toca("nitro", -8))
		tw.tween_property(self, "_pos", float(Jogo.d.liga), minf(3.0, .9 * (Jogo.d.liga - de))).set_trans(Tween.TRANS_SINE)
		tw.tween_callback(func(): Som.toca("perfeito"); UI.pop(q, 0, 1.4))
	Jogo.d.rota_vista = Jogo.d.liga; Jogo.salvar()

func _rola() -> void: rol.scroll_vertical = int(_ponto(_pos).y - rol.size.y * .58)
func _poe_pino() -> void:
	if pino == null: return
	pino.position = _ponto(_pos) + Vector2(0, -58 + sin(_t * 3.0) * 6.0)
func _process(dt: float) -> void:
	_t += dt; _poe_pino()
	if _pos != roundf(_pos): _rola()

func _estrada() -> void:
	var tot := ultimo()
	# faixas de cor de cada lugar
	for z in 6:
		var cima := 0.0 if z == 5 else _y(z * 5 + 5) + PASSO * .5 + FAIXA - 46
		var baixo := _altura() if z == 0 else _y(z * 5) + PASSO * .5 + FAIXA - 46
		var c := Color(COR_ZONA[z]); mapa.draw_rect(Rect2(0, cima, 720, baixo - cima), c)
		var r := RandomNumberGenerator.new(); r.seed = z + 3
		for k in 26:  # manchas de retícula
			var o := Vector2(r.randf() * 720, r.randf_range(cima, baixo)); var t := r.randf_range(4, 11)
			for i in 3:
				for j in 3: 
					if o.y + j * 20 < baixo: mapa.draw_circle(o + Vector2(i * 20, j * 20), t * (1.0 - .18 * (i + j)), c.darkened(.07), true, -1, true)
	var p := PackedVector2Array(); var feito := PackedVector2Array()
	for i in range(0, tot * 12 + 1):
		var q := _ponto(i / 12.0); p.append(q)
		if i / 12.0 <= Jogo.d.liga: feito.append(q)
	mapa.draw_polyline(p, UI.TINTA, 66, true); mapa.draw_polyline(p, Color("6a5a86"), 52, true)
	if feito.size() > 1: mapa.draw_polyline(feito, UI.CORAL, 52, true)
	for i in range(0, p.size() - 1, 2): mapa.draw_line(p[i], p[i].lerp(p[i + 1], .8), UI.PAPEL, 5, true)

func _placa(z: int) -> void:
	var inf: Dictionary = Dados.LIGA_INFO[z]; var y := _y(z * 5) + PASSO * .5 - 4
	var ab: bool = Jogo.d.liga >= z * 5
	var p := UI.painel(UI.papel(Dados.LIGA_COR[z] if ab else Color("cbbfd6"), 18, 7), 18, 6); p.position = Vector2(26, y + 8); p.custom_minimum_size = Vector2(660, 0); p.mouse_filter = MOUSE_FILTER_IGNORE; mapa.add_child(p)
	var h := UI.hb(12); p.add_child(h); var v := UI.vb(-6); v.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(v)
	v.add_child(UI.rot("LIGA %s · %s" % [Dados.LIGAS[z].to_upper(), inf.lugar], 23, UI.INK, UI.F_FOR)); v.add_child(UI.rot(inf.titulo, 36, UI.INK, UI.F_GRA))
	if not ab: h.add_child(UI.icone("cadeado", 48, UI.INK))
	elif inf.chefe != "": h.add_child(UI.quadro(Dados.rival(inf.chefe).foto, UI.PAPEL, 76))

func _parada(n: int) -> void:
	var q := _ponto(n); var ab: bool = n <= Jogo.d.liga
	var e := UI.liga(n, 148); e.position = q - Vector2(74, 74); mapa.add_child(e)
	if not ab: e.modulate = Color(.55, .50, .66, 1)
	# o que este degrau dá: do lado com mais espaço
	var dir := q.x < 360
	var v := UI.vb(4); mapa.add_child(v); v.custom_minimum_size.x = 250
	v.position = Vector2(q.x + 84 if dir else q.x - 84 - 250, q.y - (128 if n % 5 == 0 and n > 0 else 44)); v.alignment = BoxContainer.ALIGNMENT_CENTER
	var pr := Dados.premio_liga(n)
	if n == 0: v.add_child(_chip([["", "Tudo começa aqui", ""]], ab, dir)); return
	var it := [["moeda", UI.num(pr.moedas), ""], ["gema", str(pr.gemas), ""]]
	if pr.ficha: it.append(["ficha", "1", ""])
	if pr.peca: it.append(["motor", "G%d" % pr.peca, "t"])
	v.add_child(_chip(it, ab, dir))
	for t in novidades(n): v.add_child(_nota(t, ab, dir))
	var larg := v.get_combined_minimum_size().x   # prêmio comprido não passa da borda
	if dir: v.position.x = minf(v.position.x, 712.0 - larg)
	else: v.position.x = maxf(q.x - 84 - larg, 8.0)
	if Dados.tem_final(n):
		var inf: Dictionary = Dados.LIGA_INFO[n / 5]; v.add_child(_nota("Final contra %s" % inf.chefe, n < Jogo.d.liga, dir, true))
func _chip(it: Array, feito: bool, dir: bool) -> Control:
	var p := UI.painel(UI.est(Color("e2d3ee") if feito else UI.PAPEL, UI.PAPEL, 12, UI.TINTA, 3.5), 9, 3); (p.get_theme_stylebox("panel") as Estilo).b = (p.get_theme_stylebox("panel") as Estilo).a; p.mouse_filter = MOUSE_FILTER_IGNORE; p.size_flags_horizontal = SIZE_SHRINK_BEGIN if dir else SIZE_SHRINK_END
	var h := UI.hb(4); p.add_child(h)
	for x in it:
		if x[0] != "": h.add_child(UI.icone(x[0], 28, UI.INK if x[2] == "t" else Color.WHITE))
		h.add_child(UI.rot(x[1] + " ", 22, UI.INK, UI.F_FOR))
	if feito: h.add_child(UI.icone("check", 24, Color("168a45")))
	return p
func _nota(t: String, feito: bool, dir: bool, chefe := false) -> Control:
	var p := UI.selo(t, Color("e2d3ee") if feito else (UI.CORAL if chefe else UI.OURO), 21, UI.TXT if chefe and not feito else UI.INK); p.size_flags_horizontal = SIZE_SHRINK_BEGIN if dir else SIZE_SHRINK_END; return p

## O que passa a existir no jogo ao chegar neste degrau.
static func novidades(n: int) -> Array:
	var o := []
	for p in Dados.PISTAS:
		if p.liga == n and n > 0: o.append("Pista: " + p.nome)
	for k in Dados.EQUIPES:
		if Dados.EQUIPES[k].liga == n and n > 0: o.append("Novas equipes"); break
	if n > 0 and n <= 25 and n % 5 == 0: o.append("Oficina nova")
	if n > 0 and n <= 25 and Dados.peca_teto(n) > Dados.peca_teto(n - 1): o.append("Peças até grau %d" % Dados.fusao_teto(n))
	if n == 25: o.append("Peças até grau 10")
	return o

# ================= PROPOSTAS DE EQUIPE =================
class Propostas extends Telas.Janela:
	var _apos: Callable
	func _init(main, apos := Callable()) -> void:
		super(main); _apos = apos
		var eq: String = Jogo.d.equipe; var pai: bool = eq == "pai"; var pode: bool = Jogo.d.proposta or (pai and Jogo.d.liga >= 2)
		abrir("EQUIPES" if not pode else "PROPOSTAS", 20)
		var fala := ""
		if not pode and pai: fala = "Por enquanto a equipe somos nós dois. Eu banco, você acelera! Em %s começam a te ligar." % Dados.liga_nome(2)
		elif not pode: fala = "Contrato em dia! Faltam %d corridas com a %s." % [Jogo.d.contrato.r, Dados.EQUIPES[eq].nome]
		elif pai: fala = "Tem gente querendo te pagar para correr! Escolhe com calma. A garagem é sempre sua."
		elif Jogo.d.contrato.ok >= 5: fala = "Eles adoraram você: %d metas em %d corridas. Renovar já vem com aumento!" % [Jogo.d.contrato.ok, Dados.CONTRATO]
		else: fala = "Contrato no fim. Bateu %d metas de %d. E agora, para onde vamos?" % [Jogo.d.contrato.ok, Dados.CONTRATO]
		vb.add_child(Carreira.balao("pai", "SEU PAI", fala))
		var ids: Array = Jogo.propostas() if pode else [eq]
		for k in ids: vb.add_child(_cartao(k, pode))
		if pode:
			vb.add_child(UI.rot("Contrato de %d corridas. O prêmio da pista é sempre seu." % Dados.CONTRATO, 22, UI.INK2, UI.F_TXT, 1))
			vb.add_child(UI.botao("Agora não: fico com meu pai" if pai else "Voltar para a garagem do pai", "escuro", func(): _fica(), "", 25, 66))
	func _fica() -> void:
		Jogo.d.proposta = false
		if not "proposta" in Jogo.d.visto: Jogo.d.visto.append("proposta")
		if Jogo.d.equipe != "pai": Jogo.d.equipe = "pai"; Jogo.d.contrato = {"r": 0, "ok": 0, "aum": 0}
		Jogo.salvar(); _fim()
	func _fim() -> void:
		m.tela_mudou()
		if _apos.is_valid(): _apos.call()
		queue_free()
	func _cartao(k: String, pode: bool) -> Control:
		var e: Dictionary = Dados.EQUIPES[k]; var atual: bool = k == Jogo.d.equipe
		var p := UI.painel(UI.papel(Color.WHITE, 18, 6, false), 14, 12); var v := UI.vb(8); p.add_child(v)
		var h := UI.hb(14); v.add_child(h); h.add_child(UI.emblema("eq_" + k, 104)); var vt := UI.vb(-2); vt.size_flags_horizontal = SIZE_EXPAND_FILL; vt.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(vt)
		vt.add_child(UI.rot(e.nome, 32, UI.INK, UI.F_GRA)); vt.add_child(UI.rot("“%s”" % e.lema, 22, UI.INK2, UI.F_TXT))
		if k == "pai": vt.add_child(UI.rot("Sem salário e sem cobrança", 24, UI.INK, UI.F_FOR)); return p
		var aum: int = Jogo.renovacao_aumento() if atual and pode else (Jogo.d.contrato.aum if atual else 0)
		var g := UI.hb(8); v.add_child(g)
		for q in [["POR CORRIDA", "+%d" % roundi(e.sal * (1.0 + .15 * aum)), "c8ff2e"], ["META: TOP %d" % e.meta if e.meta > 1 else "META: VENCER", "+%d" % e.bonus, "ffc21a"]]:
			var x := UI.painel(UI.est(Color(q[2]), Color(q[2]), 12, UI.TINTA, 3), 10, 4); x.size_flags_horizontal = SIZE_EXPAND_FILL; g.add_child(x); var vx := UI.vb(-6); x.add_child(vx); vx.add_child(UI.rot(q[0], 20, UI.INK, UI.F_FOR, 1))
			var hx := UI.hb(6, 1); vx.add_child(hx); hx.add_child(UI.rot(q[1], 34, UI.INK, UI.F_NUM)); hx.add_child(UI.icone("moeda", 32))
		var hp := UI.hb(8); v.add_child(hp); hp.add_child(UI.icone("estrela", 28, Color("e08a00"))); hp.add_child(UI.rot(Dados.TALENTOS[e.perk].desc, 24, UI.INK, UI.F_FOR))
		if pode: v.add_child(UI.botao("Renovar" if atual else "Assinar", "lima" if not atual else "ouro", func():
			Jogo.assinar(k); Som.toca("subiu"); Som.vibra(80); m.toast("Contrato assinado: %s" % e.nome, UI.LIMA); _fim(), "", 32, 80))
		return p
	func fechar() -> void:
		if _apos.is_valid() and Jogo.d.proposta: return   # com contrato vencido é preciso decidir
		super()

## Fala de personagem em balão, com o retrato ao lado.
static func balao(foto: String, nome: String, fala: String, cor := UI.OURO, tam := 118.0) -> Control:
	var h := UI.hb(16); h.add_child(UI.quadro(foto, cor, tam, 20))
	var p := UI.painel(UI.est(Color.WHITE, Color.WHITE, 18, UI.TINTA, 4), 18, 10); p.size_flags_horizontal = Control.SIZE_EXPAND_FILL; p.size_flags_vertical = Control.SIZE_SHRINK_CENTER; p.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(p)
	p.draw.connect(func(): # rabicho do balão
		var y := p.size.y * .55
		p.draw_colored_polygon(PackedVector2Array([Vector2(5, y - 16), Vector2(-15, y + 4), Vector2(5, y + 12)]), UI.TINTA); p.draw_colored_polygon(PackedVector2Array([Vector2(7, y - 10), Vector2(-7, y + 3), Vector2(7, y + 7)]), Color.WHITE))
	var v := UI.vb(-2); p.add_child(v); v.add_child(UI.rot(nome, 21, UI.INK2, UI.F_FOR))
	var l := UI.rot(fala, 26, UI.INK, UI.F_FOR); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 60; v.add_child(l)
	return h

# ================= DIÁLOGO =================
class Dialogo extends Control:
	var _falas: Array; var _i := -1; var _fim: Callable; var _cx: Control
	## falas: [[retrato, nome, texto], ...]
	func _init(falas: Array, fim := Callable()) -> void:
		_falas = falas; _fim = fim; set_anchors_preset(PRESET_FULL_RECT)
	func _ready() -> void:
		var f := ColorRect.new(); f.color = Color(.10, .06, .18, .72); f.set_anchors_preset(PRESET_FULL_RECT); add_child(f)
		f.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: _prox())
		_prox()
	func _prox() -> void:
		_i += 1
		if _cx: _cx.queue_free()
		if _i >= _falas.size():
			if _fim.is_valid(): _fim.call()
			queue_free(); return
		var q: Array = _falas[_i]; Som.toca("carta", -6)
		_cx = UI.vb(0); _cx.set_anchors_preset(PRESET_BOTTOM_WIDE); _cx.offset_left = 22; _cx.offset_right = -28; _cx.offset_bottom = -150; _cx.grow_vertical = GROW_DIRECTION_BEGIN; add_child(_cx)
		var r := UI.foto(q[0], 400); r.size_flags_horizontal = SIZE_SHRINK_BEGIN; _cx.add_child(r)
		var p := UI.painel(UI.papel(UI.PAPEL, 24, 8), 26, 18); _cx.add_child(p); p.mouse_filter = MOUSE_FILTER_IGNORE; var v := UI.vb(8); p.add_child(v)
		var s := UI.selo(q[1], UI.CORAL, 26, UI.TXT); s.size_flags_horizontal = SIZE_SHRINK_BEGIN; v.add_child(s)
		var l := UI.rot(q[2], 34, UI.INK, UI.F_FOR); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(l)
		v.add_child(UI.botao("Continuar" if _i < _falas.size() - 1 else "Bora!", "lima", _prox, "", 32, 84))
		l.visible_ratio = 0.0; l.create_tween().tween_property(l, "visible_ratio", 1.0, minf(1.1, q[2].length() * .018))
		r.modulate.a = 0; r.create_tween().tween_property(r, "modulate:a", 1.0, .15); UI.pop.call_deferred(p, 0.0, .9)

class ChancesP extends Telas.Janela:
	func _init(main) -> void:
		super(main); abrir("Chances", 50)
		for r in 4:
			var n: int = Dados.PILOTOS.values().filter(func(p): return p.rar == r).size(); var c: Color = Dados.PIL_COR[r]; var h := UI.hb(12); vb.add_child(h)
			var l := UI.rot(Dados.PIL_RAR[r], 28, c.darkened(.3), UI.F_FOR); l.custom_minimum_size.x = 140; h.add_child(l); var ba := Desenhos.Barra.new(14); ba.v = Dados.PIL_CHANCE[r] / 100.0; ba.cor = c; h.add_child(ba)
			var v := UI.rot("%d%%" % int(Dados.PIL_CHANCE[r]), 28, UI.INK, UI.F_NUM, 2); v.custom_minimum_size.x = 76; h.add_child(v); vb.add_child(UI.rot("%d pilotos, %s%% cada um" % [n, UI.dec(Dados.PIL_CHANCE[r] / n, 1)], 21, UI.INK2))
		var g := UI.rot("Em %d sorteios sem Épico ou Lendário, o próximo é garantido. Piloto repetido vira figurinha para subir estrelas." % Dados.PIL_GARANTIA, 22, UI.INK2); g.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; vb.add_child(g)

# ================= CERIMÔNIA DE SUBIDA =================
class Promocao extends Control:
	signal fechou
	var _g: Array; var _k := -1; var _cx: Control; var _fu: ColorRect
	func _init(degraus: Array) -> void: _g = degraus; set_anchors_preset(PRESET_FULL_RECT)
	func _ready() -> void: _prox()
	func _prox() -> void:
		_k += 1
		if _k >= _g.size(): fechou.emit(); queue_free(); return
		if _cx: _cx.queue_free()
		if _fu: _fu.queue_free()
		var d: Dictionary = _g[_k]; var n: int = d.n; var z := Dados.liga_idx(n); var nova_liga: bool = n % 5 == 0 and n <= 25; var cor: Color = Dados.LIGA_COR[z]; var inf: Dictionary = Dados.LIGA_INFO[z]
		_fu = UI.fundo(cor, cor.darkened(.35), Vector2(.5, .36)); _fu.mouse_filter = MOUSE_FILTER_STOP; add_child(_fu); _fu.modulate.a = 0; _fu.create_tween().tween_property(_fu, "modulate:a", 1.0, .2)
		_cx = Control.new(); _cx.set_anchors_preset(PRESET_FULL_RECT); _cx.mouse_filter = MOUSE_FILTER_IGNORE; add_child(_cx)
		var t := UI.sombra(UI.rot("NOVA LIGA!" if nova_liga else "SUBIU!", 100 if nova_liga else 124, UI.TXT, UI.F_GRA, 1), 30); t.set_anchors_preset(PRESET_TOP_WIDE); t.anchor_top = .06; t.anchor_bottom = .06; t.offset_bottom = 170; t.rotation = -.035; _cx.add_child(t)
		# emblema antigo treme, estoura e vira o novo
		var ca := Control.new(); ca.set_anchors_preset(PRESET_CENTER); ca.anchor_top = .36; ca.anchor_bottom = .36; ca.mouse_filter = MOUSE_FILTER_IGNORE; _cx.add_child(ca)
		var ve := UI.liga(n - 1, 330); ve.position = Vector2(-165, -165); ve.pivot_offset = Vector2(165, 165); ve.size = Vector2(330, 330); ca.add_child(ve)
		var no := UI.liga(n, 430); no.position = Vector2(-215, -215); no.pivot_offset = Vector2(215, 215); no.size = Vector2(430, 430); no.scale = Vector2.ZERO; ca.add_child(no)
		var es := Estouro.new(); ca.add_child(es); ca.move_child(es, 0)
		var pn := UI.painel(UI.papel(UI.PAPEL, 26, 9), 24, 18); pn.set_anchors_preset(PRESET_BOTTOM_WIDE); pn.offset_left = 22; pn.offset_right = -30; pn.offset_bottom = -44; pn.grow_vertical = GROW_DIRECTION_BEGIN; _cx.add_child(pn); pn.modulate.a = 0
		var v := UI.vb(12); pn.add_child(v)
		v.add_child(UI.rot(Dados.liga_nome(n).to_upper(), 58, UI.INK, UI.F_GRA, 1))
		v.add_child(UI.rot(("%s · %s" % [inf.titulo, inf.lugar]) if nova_liga else inf.titulo, 28, UI.INK2, UI.F_FOR, 1))
		var h := UI.hb(10, 1); v.add_child(h); var pr := []
		for q in [["moeda", d.moedas, Color.WHITE], ["gema", d.gemas, Color.WHITE], ["ficha", d.ficha, Color.WHITE]]:
			if q[1] > 0: pr.append(_premio(UI.icone(q[0], 62, q[2]), "+%s" % UI.num(q[1])))
		if d.has("item"): pr.append(_premio(UI.icone(Dados.SLOT_INFO[d.item.slot].icone, 62, UI.INK), "Grau %d" % d.item.g, Dados.GRAU_COR[d.item.g]))
		pr.append(_premio(UI.quadro("zero", UI.LIMA, 62, 12), "Figurinha"))
		for x in pr: h.add_child(x)
		var nv := Carreira.novidades(n)
		if not nv.is_empty():
			var hf := HFlowContainer.new(); hf.alignment = FlowContainer.ALIGNMENT_CENTER; hf.add_theme_constant_override("h_separation", 10); hf.add_theme_constant_override("v_separation", 8); v.add_child(hf)
			for x in nv: hf.add_child(UI.selo("Liberou " + x[0].to_lower() + x.substr(1), UI.CIANO, 24))
		var fala: Array = ["livia", "LÍVIA", ["Cada degrau conta. O próximo já está logo ali!", "Os números não mentem: você está melhorando.", "Guarda essa sensação. E vamos buscar mais uma!", "Telemetria diz: 100% de estilo."][n % 4]]
		if nova_liga: fala = [Dados.rival(inf.chefe).foto, inf.chefe.to_upper(), inf.fala] if inf.chefe != "" else ["pai", "SEU PAI", "Do quintal até aqui. Eu sempre soube. Que orgulho!"]
		v.add_child(Carreira.balao(fala[0], fala[1], fala[2], UI.CORAL if nova_liga and inf.chefe != "" else UI.CIANO, 104))
		v.add_child(UI.botao("BORA!", "lima", _prox, "", 46, 108))
		UI.pop.call_deferred(t, 0.0, .4)
		var tw := create_tween(); tw.tween_interval(.35)
		for i in 9: tw.tween_property(ve, "rotation", (.09 if i % 2 else -.09) * (1 + i * .12), .05); if i % 3 == 0: tw.tween_callback(func(): Som.toca("bip", -8, 1.0 + i * .08))
		tw.tween_callback(func(): ve.visible = false; es.solta(cor.lightened(.6)); Som.toca("subiu"); Som.toca("torcida", -4); Som.vibra(220))
		tw.tween_property(no, "scale", Vector2.ONE, .45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func(): UI.pop(pn, 0, .9))
		for i in pr.size(): tw.tween_callback(func(): UI.pop(pr[i], 0, .3); Som.toca("moeda", -6, 1.0 + i * .1)); tw.tween_interval(.10)
		tw.tween_property(no, "rotation", .05, 1.0).set_trans(Tween.TRANS_SINE)
	func _premio(ic: Control, t: String, cor := Color.WHITE) -> Control:
		var p := UI.painel(UI.est(cor, cor, 14, UI.TINTA, 4), 12, 6); p.custom_minimum_size.x = 104; var v := UI.vb(0); p.add_child(v); v.add_child(ic); v.add_child(UI.rot(t, 25, UI.INK, UI.F_FOR, 1)); return p

class Estouro extends Control:
	var _f := 1.0; var _c := Color.WHITE
	func _ready() -> void: mouse_filter = MOUSE_FILTER_IGNORE
	func solta(c: Color) -> void:
		_c = c; var tw := create_tween(); tw.tween_method(func(x): _f = x; queue_redraw(), 0.0, 1.0, .5).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		_on = true
	var _on := false
	func _draw() -> void:
		if not _on: return
		for k in 2: # estrela de "POW" atrás do emblema
			var p := PackedVector2Array(); var r := (300.0 if k == 0 else 278.0) * _f
			for i in 32: p.append(Vector2.from_angle(i * TAU / 32 + .1) * r * (1.0 if i % 2 == 0 else .74 + .06 * sin(i * 3.0)))
			if r > 4: draw_colored_polygon(p, UI.TINTA if k == 0 else _c)

# ================= PILOTOS =================
class Pilotos extends Telas.Base:
	var sel := ""
	var corpo: Control
	var _rol := 0
	func _ready() -> void: sel = Jogo.d.piloto; add_child(UI.fundo(Color("8a5cff"), Color("5a2fe0"))); _m()
	func mudou() -> void: _m()
	func _m() -> void:
		if corpo: _rol = corpo.get_meta("sc").scroll_vertical if is_instance_valid(corpo.get_meta("sc")) else 0; corpo.queue_free()
		corpo = Telas.Base.new(m); add_child(corpo)
		corpo.barra_topo(); corpo.titulo("PILOTOS", UI.OURO, "%d de %d" % [Jogo.d.pilotos.size(), Dados.PILOTOS.size()]); corpo.barra_nav("pilotos")
		var v := UI.vb(12); v.set_anchors_preset(PRESET_FULL_RECT); v.offset_top = topo + 164; v.offset_left = 16; v.offset_right = -22; v.offset_bottom = -NAV_ALT - 14; corpo.add_child(v)
		v.add_child(_destaque())
		var sc := ScrollContainer.new(); sc.size_flags_vertical = SIZE_EXPAND_FILL; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; v.add_child(sc); corpo.set_meta("sc", sc)
		var g := GridContainer.new(); g.columns = 4; g.size_flags_horizontal = SIZE_EXPAND_FILL; g.add_theme_constant_override("h_separation", 9); g.add_theme_constant_override("v_separation", 9); sc.add_child(g)
		var ids := Dados.PILOTOS.keys(); ids.sort_custom(func(a, b): 
			var ta: bool = Jogo.d.pilotos.has(a); var tb: bool = Jogo.d.pilotos.has(b)
			return ta if ta != tb else (Dados.PILOTOS[a].rar > Dados.PILOTOS[b].rar if Dados.PILOTOS[a].rar != Dados.PILOTOS[b].rar else a < b))
		for id in ids: g.add_child(_mini(id))
		(func(): if is_instance_valid(sc): sc.scroll_vertical = _rol).call_deferred()
		# contratação
		var p := UI.painel(UI.papel(UI.PAPEL, 20, 6, false), 14, 10); v.add_child(p); var vp := UI.vb(8); p.add_child(vp)
		var h0 := UI.hb(10); vp.add_child(h0); h0.add_child(UI.rot("Peneira de pilotos", 27, UI.INK, UI.F_FOR)); h0.add_child(UI.mola()); h0.add_child(UI.rot("Épico garantido em %d" % (Dados.PIL_GARANTIA - Jogo.d.garantia), 23, Color("8a2fe0"), UI.F_FOR))
		var h := UI.hb(8); vp.add_child(h)
		if Jogo.d.fichas > 0:
			var bf := UI.botao("Usar ficha (%d)" % Jogo.d.fichas, "rosa", _sorteia.bind(1, true), "ficha", 28, 84); bf.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(bf); UI.pulsa(bf, 1.02, .5)
		else:
			var b1 := UI.custo(UI.botao("×1", "lima", _sorteia.bind(1, false), "", 30, 84), "moeda", UI.num(Dados.PIL_CUSTO), UI.INK); b1.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(b1)
		var b2 := UI.custo(UI.botao("×10", "ouro", _sorteia.bind(10, false), "", 30, 84), "moeda", UI.num(Dados.PIL_CUSTO * 9), UI.INK); b2.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(b2)
		var es := Jogo.subir_estrelas(true)
		if es.total > 0 and v.get_child_count() > 2: v.add_child(_lote(es)); v.move_child(v.get_child(-1), 1)
		h0.add_child(UI.botao("Chances", "escuro", func(): m.popup(ChancesP.new(m)), "", 21, 50))
	## Subir todas as estrelas prontas de uma vez.
	func _lote(es: Dictionary) -> Control:
		var b := UI.botao("Subir todas as estrelas", "verde", func(): subir_tudo(m); _m(), "estrela", 28, 78); UI.custo(b, "moeda", UI.num(es.gasto if es.gasto > 0 else es.total), UI.INK, 28); if es.l.is_empty(): b.modulate = Color(1, 1, 1, .7)
		return b
	static func subir_tudo(m) -> void:
		var r := Jogo.subir_estrelas()
		if r.l.is_empty(): Som.toca("erro", -6); m.toast("Moedas insuficientes: faltam %s" % UI.num(r.total - Jogo.d.moedas), UI.CORAL); return
		Som.toca("fusao"); Som.vibra(120); m.popup(Subiram.new(r))
	func _destaque() -> Control:
		var d: Dictionary = Dados.PILOTOS[sel]; var tem: bool = Jogo.d.pilotos.has(sel); var e: int = Jogo.d.pilotos[sel].e if tem else 1; var cor: Color = Dados.PIL_COR[d.rar]
		var p := UI.painel(UI.papel(UI.PAPEL, 24, 8), 16, 14); var v := UI.vb(10); p.add_child(v); var h := UI.hb(16); v.add_child(h)
		var q := UI.quadro(sel, cor, 224, 22); h.add_child(q); if not tem: q.get_child(0).modulate = Color(.12, .07, .2)
		var x := UI.vb(3); x.size_flags_horizontal = SIZE_EXPAND_FILL; x.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(x)
		var s := UI.selo(Dados.PIL_RAR[d.rar], cor, 21, UI.INK if d.rar in [0, 3] else UI.TXT); s.size_flags_horizontal = SIZE_SHRINK_BEGIN; x.add_child(s)
		x.add_child(UI.rot(d.nome, 32, UI.INK, UI.F_GRA)); var es := UI.estrelas(e if tem else 0, 34); es.size_flags_horizontal = SIZE_SHRINK_BEGIN; x.add_child(es)
		var bio := UI.rot(d.bio, 22, UI.INK2, UI.F_TXT); bio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; x.add_child(bio)
		var r := Dados.pil_ritmo(sel, e); x.add_child(UI.rot("Ritmo +%s%% na nota do carro" % UI.dec(r), 23, UI.INK, UI.F_FOR))
		var pa := UI.painel(UI.est(UI.LIMA, UI.LIMA, 14, UI.TINTA, 4), 14, 6); v.add_child(pa); var va := UI.vb(-4); pa.add_child(va)
		va.add_child(UI.rot(d.titulo.to_upper(), 23, UI.INK, UI.F_FOR)); var t := UI.rot(Dados.pil_desc(sel, e), 25, UI.INK, UI.F_FOR); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; va.add_child(t)
		if not tem: v.add_child(UI.rot("Ainda não está na sua equipe. Tente na peneira!", 24, UI.INK2, UI.F_FOR, 1)); return p
		if e < 5: va.add_child(UI.rot("Próxima estrela: " + Dados.pil_desc(sel, e + 1), 20, Color("3f5a00"), UI.F_TXT)); (va.get_child(-1) as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var hb := UI.hb(8); v.add_child(hb); var uso: bool = sel == Jogo.d.piloto
		var b := UI.botao("Titular" if uso else "Escalar", "escuro" if uso else "lima", func(): Jogo.escolher_piloto(sel); Som.toca("pistola"); _m(), "check" if uso else "", 28, 78); b.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(b)
		if e < 5:
			var pre: int = Dados.ESTRELA_COPIAS[e - 1]; var ok := Jogo.pode_estrela(sel)
			var bu := UI.custo(UI.botao("%d/%d" % [Jogo.d.pilotos[sel].c, pre], "ouro", func():
				if not Jogo.pode_estrela(sel): m.toast("Faltam figurinhas: repita o piloto na peneira" if sel != "zero" else "Zero ganha figurinha subindo na carreira"); return
				if not Jogo.dar_estrela(sel): Som.toca("erro", -6); m.toast("Moedas insuficientes", UI.CORAL); return
				Som.toca("fusao"); Som.vibra(120); m.toast("%s subiu para %d estrelas!" % [d.nome, Jogo.d.pilotos[sel].e], UI.OURO); _m(), "estrela", 28, 78), "moeda", UI.num(Dados.ESTRELA_MOEDAS[e - 1]), UI.INK, 26); bu.size_flags_horizontal = SIZE_EXPAND_FILL; bu.size_flags_stretch_ratio = 1.5; hb.add_child(bu)
			if not ok: bu.modulate = Color(1, 1, 1, .75)
		return p
	func _mini(id: String) -> Control:
		var d: Dictionary = Dados.PILOTOS[id]; var tem: bool = Jogo.d.pilotos.has(id); var cor: Color = Dados.PIL_COR[d.rar]
		var b := Button.new(); b.custom_minimum_size = Vector2(0, 206); b.size_flags_horizontal = SIZE_EXPAND_FILL; b.mouse_filter = MOUSE_FILTER_PASS
		for k in ["normal", "hover", "pressed"]:
			var e := UI.est(UI.PAPEL if tem else Color("b9a4e6"), UI.PAPEL, 16, UI.TINTA, 4); e.b = e.a
			if id == sel: e.brilho = UI.LIMA; e.brilho_t = 10
			b.add_theme_stylebox_override(k, e)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var v := UI.vb(0); v.set_anchors_preset(PRESET_FULL_RECT); v.offset_top = 9; b.add_child(v)
		var q := UI.quadro(id, cor, 128, 13); v.add_child(q); if not tem: q.get_child(0).modulate = Color(.12, .07, .2)
		v.add_child(UI.rot({"Doutora": "Dra. Íris", "Rei": "Rei Otto"}.get(d.nome.split(" ")[0], d.nome.split(" ")[0]), 23, UI.INK, UI.F_FOR, 1)); v.add_child(UI.estrelas(Jogo.d.pilotos[id].e if tem else 0, 21))
		if id == Jogo.d.piloto: var s := UI.selo("TITULAR", UI.LIMA, 17); s.position = Vector2(-2, -4); b.add_child(s)
		elif Jogo.pode_estrela(id): var pi := UI.painel(UI.est(UI.VERDE, UI.VERDE, 10, UI.TINTA, 3), 4, 4); pi.mouse_filter = MOUSE_FILTER_IGNORE; pi.add_child(UI.icone("seta_cima", 24, UI.TINTA)); pi.set_anchors_preset(PRESET_TOP_RIGHT); pi.grow_horizontal = GROW_DIRECTION_BEGIN; pi.offset_right = -14; pi.offset_top = 14; b.add_child(pi)
		b.pressed.connect(func(): Som.toca("clique", -6); sel = id; _m())
		return b
	func _sorteia(n: int, ficha: bool) -> void:
		var r: Array = Jogo.sortear_pilotos(n, ficha)
		if r.is_empty(): Som.toca("erro", -6); m.toast("Moedas insuficientes", UI.CORAL); return
		var melhor: Dictionary = r[0]
		for x in r:
			if x.novo and (not melhor.novo or Dados.PILOTOS[x.id].rar > Dados.PILOTOS[melhor.id].rar): melhor = x
		sel = melhor.id; _m(); m.popup(Contratado.new(r, m))

## Quem subiu de estrela no lote.
class Subiram extends Control:
	var _r: Dictionary
	func _init(r: Dictionary) -> void: _r = r; set_anchors_preset(PRESET_FULL_RECT)
	func _ready() -> void:
		add_child(UI.fundo(Color("ffc33a"), Color("ff8f1f"))); var p := UI.painel(null, 20, 20); p.set_anchors_preset(PRESET_HCENTER_WIDE); p.anchor_top = .5; p.anchor_bottom = .5; p.offset_left = 24; p.offset_right = -30; p.grow_vertical = GROW_DIRECTION_BOTH; add_child(p)
		var v := UI.vb(14); p.add_child(v); v.add_child(UI.rot("SUBIRAM DE ESTRELA!", 40, UI.INK, UI.F_GRA, 1)); var n: int = _r.l.size(); var g := GridContainer.new(); g.columns = clampi(n, 1, 4); g.size_flags_horizontal = SIZE_SHRINK_CENTER; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 14); v.add_child(g)
		for i in n:
			var x: Dictionary = _r.l[i]; var k := UI.vb(4); g.add_child(k); k.add_child(UI.quadro(x.id, Dados.PIL_COR[Dados.PILOTOS[x.id].rar], 136, 16)); k.add_child(UI.estrelas(x.para, 24)); k.add_child(UI.rot("%d → %d" % [x.de, x.para], 23, Color("168a45"), UI.F_FOR, 1)); UI.pop.call_deferred(k, i * .06, .3)
		var h := UI.hb(6, 1); v.add_child(h); h.add_child(UI.rot("Gastou %s" % UI.num(_r.gasto), 25, UI.INK2, UI.F_FOR)); h.add_child(UI.icone("moeda", 30))
		if _r.total > _r.gasto: v.add_child(UI.rot("Ainda há estrelas prontas: faltam moedas", 23, UI.INK2, UI.F_FOR, 1))
		v.add_child(UI.botao("Boa!", "lima", queue_free, "", 34, 92)); Som.toca("vitoria", -6)

class Contratado extends Control:
	var m
	var _r: Array; var _i := -1; var _cx: Control
	func _init(r: Array, main = null) -> void: _r = r; m = main; set_anchors_preset(PRESET_FULL_RECT)
	func _ready() -> void:
		gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: _prox())
		_prox()
	func _prox() -> void:
		_i += 1
		if _i > 0 and _r.size() > 1 and _i < _r.size():
			while _i < _r.size() and not _r[_i].novo and Dados.PILOTOS[_r[_i].id].rar < 2: _i += 1   # repetidos comuns vão direto para o resumo
		if _cx: _cx.queue_free()
		if _i > _r.size() or (_i == _r.size() and _r.size() == 1): queue_free(); return
		_cx = Control.new(); _cx.set_anchors_preset(PRESET_FULL_RECT); _cx.mouse_filter = MOUSE_FILTER_IGNORE; add_child(_cx)
		if _i == _r.size(): _resumo(); return
		var x: Dictionary = _r[_i]; var d: Dictionary = Dados.PILOTOS[x.id]; var cor: Color = Dados.PIL_COR[d.rar]
		_cx.add_child(UI.fundo(cor, cor.darkened(.35), Vector2(.5, .42)))
		var es := Estouro.new(); es.set_anchors_preset(PRESET_CENTER); es.anchor_top = .42; es.anchor_bottom = .42; _cx.add_child(es)
		var f := UI.foto(x.id, 640); f.set_anchors_preset(PRESET_CENTER); f.anchor_top = .42; f.anchor_bottom = .42; f.offset_left = -320; f.offset_right = 320; f.offset_top = -400; f.offset_bottom = 240; _cx.add_child(f)
		var v := UI.vb(8); v.set_anchors_preset(PRESET_HCENTER_WIDE); v.anchor_top = .42; v.anchor_bottom = .42; v.offset_left = 30; v.offset_right = -36; v.offset_top = 206; v.offset_bottom = 206; v.grow_vertical = GROW_DIRECTION_END; _cx.add_child(v)
		var s := UI.selo(Dados.PIL_RAR[d.rar].to_upper(), UI.OURO if d.rar == 3 else UI.PAPEL, 34, UI.INK, UI.F_GRA); s.size_flags_horizontal = SIZE_SHRINK_CENTER; v.add_child(s)
		v.add_child(UI.sombra(UI.rot(d.nome.to_upper(), 66 if d.nome.length() < 11 else 54, UI.TXT, UI.F_GRA, 1), 24))
		var p := UI.painel(UI.papel(UI.PAPEL, 20, 7), 20, 12); v.add_child(p); var vp := UI.vb(2); p.add_child(vp)
		if x.novo: vp.add_child(UI.rot("NOVO NA EQUIPE!", 26, Color("168a45"), UI.F_FOR, 1))
		else: vp.add_child(UI.rot("Já está no nível máximo e virou moedas" if x.troco else "Repetido: junte figurinhas para ganhar estrelas", 23, UI.INK2, UI.F_FOR, 1)); vp.add_child(_ganho(x, 36))
		var t := UI.rot(Dados.pil_desc(x.id, Jogo.d.pilotos[x.id].e), 28, UI.INK, UI.F_FOR, 1); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; vp.add_child(t)
		v.add_child(UI.sombra(UI.rot("Toque para continuar", 24, UI.TXT, UI.F_FOR, 1), 8))
		for c in v.find_children("*", "Control", true, false): c.mouse_filter = MOUSE_FILTER_IGNORE
		Som.toca("fusao" if d.rar >= 2 else "peca"); if d.rar >= 1: Som.vibra(60 + d.rar * 50)
		es.solta(cor.lightened(.6)); UI.pop.call_deferred(f, 0.0, .2); UI.pop.call_deferred(p, .15, .8)
	func _resumo() -> void:
		_cx.add_child(UI.fundo(Color("8a5cff"), Color("5a2fe0"))); var p := UI.painel(null, 20, 20); p.set_anchors_preset(PRESET_HCENTER_WIDE); p.anchor_top = .5; p.anchor_bottom = .5; p.offset_left = 24; p.offset_right = -30; p.grow_vertical = GROW_DIRECTION_BOTH; p.mouse_filter = MOUSE_FILTER_IGNORE; _cx.add_child(p)
		var v := UI.vb(14); p.add_child(v); v.add_child(UI.rot("CONTRATADOS", 40, UI.INK, UI.F_GRA, 1)); var g := GridContainer.new(); g.columns = 5; g.add_theme_constant_override("h_separation", 8); g.add_theme_constant_override("v_separation", 10); g.size_flags_horizontal = SIZE_SHRINK_CENTER; v.add_child(g)
		var total := 0; var figs := 0
		for i in _r.size():
			var x: Dictionary = _r[i]; var k := UI.vb(0); g.add_child(k); k.add_theme_constant_override("separation", 5); var q := UI.quadro(x.id, Dados.PIL_COR[Dados.PILOTOS[x.id].rar], 112, 14); k.add_child(q); k.add_child(_ganho(x, 23)); k.add_child(_falta(x)); total += x.troco; figs += 0 if x.novo or x.troco else 1
			if x.troco: var s := UI.selo("NÍVEL MÁX", UI.TINTA, 14, UI.OURO); s.set_anchors_preset(PRESET_CENTER_BOTTOM); s.grow_horizontal = GROW_DIRECTION_BOTH; s.grow_vertical = GROW_DIRECTION_BEGIN; s.offset_bottom = -5; q.add_child(s)
			UI.pop.call_deferred(k, i * .05, .3)
		for q in [[figs, "figurinha", "%d %s: servem para subir estrelas" % [figs, "figurinha" if figs == 1 else "figurinhas"], UI.AZUL], [total, "moeda", "%s moedas de pilotos no nível máximo" % UI.num(total), Color.WHITE]]:
			if q[0] == 0: continue
			var h := UI.hb(8, 1); v.add_child(h); h.add_child(UI.icone(q[1], 30, q[3])); h.add_child(UI.rot(q[2], 23, UI.INK, UI.F_FOR))
		var es := Jogo.subir_estrelas(true)
		if not es.l.is_empty() and m: v.add_child(UI.custo(UI.botao("Subir todas as estrelas", "verde", func(): queue_free(); Pilotos.subir_tudo(m); m.tela_mudou(), "estrela", 28, 84), "moeda", UI.num(es.gasto), UI.INK, 28))
		v.add_child(UI.botao("Continuar", "lima", queue_free, "", 34, 92)); Som.toca("moeda")
	## Quanto falta de figurinha para a próxima estrela deste piloto.
	func _falta(x: Dictionary) -> Control:
		var pl: Dictionary = Jogo.d.pilotos[x.id]; var v := UI.vb(1); v.mouse_filter = MOUSE_FILTER_IGNORE; v.custom_minimum_size.y = 34
		if pl.e >= 5: return v
		var q: int = Dados.ESTRELA_COPIAS[pl.e - 1]; var ok: bool = pl.c >= q; var b := Desenhos.Barra.new(9); b.v = clampf(float(pl.c) / q, 0, 1); b.cor = UI.VERDE if ok else UI.AZUL; v.add_child(b)
		var h := UI.hb(3, 1); v.add_child(h); h.add_child(UI.rot("pronta!" if ok else "%d/%d" % [pl.c, q], 19, Color("168a45") if ok else UI.INK2, UI.F_FOR)); h.add_child(UI.icone("estrela", 18, UI.OURO.darkened(.1))); return v
	## O que este piloto rendeu: contratação nova, figurinha ou moedas. Cada um com cor e ícone próprios.
	func _ganho(x: Dictionary, tam: int) -> Control:
		var cor: Color = UI.LIMA if x.novo else (UI.OURO if x.troco else Color("bfe0ff"))
		var p := UI.painel(UI.est(cor, cor, 9, UI.TINTA, 3), 7, 1); p.size_flags_horizontal = SIZE_SHRINK_CENTER; p.mouse_filter = MOUSE_FILTER_IGNORE; var h := UI.hb(4, 1); p.add_child(h)
		if x.novo: h.add_child(UI.rot("NOVO", tam, UI.TINTA, UI.F_FOR, 1)); return p
		h.add_child(UI.rot("+" + (UI.num(x.troco) if x.troco else "1"), tam, UI.TINTA, UI.F_NUM, 1)); h.add_child(UI.icone("moeda" if x.troco else "figurinha", tam * 1.15, Color.WHITE if x.troco else UI.TINTA)); return p
