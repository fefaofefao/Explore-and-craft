class_name Telas
## Telas fora da corrida: início, garagem, loja, passe, ajustes e preparação da corrida.

class Base extends Control:
	var m            # Main
	var topo := 0.0
	func _init(main) -> void:
		m = main; topo = m.margem; set_anchors_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	func barra_topo() -> void:
		var h := UI.hb(10); h.set_anchors_preset(PRESET_TOP_WIDE); h.offset_left = 20; h.offset_right = -20; h.offset_top = topo + 8; add_child(h)
		var e := UI.est(Color("10182fe6"), Color("0a1022e6"), 16, Color(1, 1, 1, .18)); e.chanfro = 16
		var p := UI.painel(e, 18, 8); h.add_child(p); var hn := UI.hb(10); p.add_child(hn); hn.add_child(UI.icone("nemesis" if false else "trofeu", 32, UI.LIMA)); hn.add_child(UI.rot(Jogo.d.nome, 26, UI.TXT, UI.F_FOR))
		h.add_child(UI.mola())
		for t in ["moedas", "gemas"]:
			var b := UI.botao("", "escuro", (func(): m.gratis(t)) if Dados.MODO_TESTE else Callable(), "moeda" if t == "moedas" else "gema", 28, 60)
			var hb: HBoxContainer = b.get_node("H"); var l := UI.rot(UI.num(Jogo.d[t]), 28, UI.TXT, UI.F_NUM); l.custom_minimum_size.x = 56; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; hb.add_child(l)
			if Dados.MODO_TESTE: hb.add_child(UI.icone("mais", 24, UI.LIMA))
			h.add_child(b)
			var ant := [Jogo.d[t]]
			var at := func():
				if ant[0] == Jogo.d[t]: return
				var tw := l.create_tween(); tw.tween_method(func(x): l.text = UI.num(int(x)), float(ant[0]), float(Jogo.d[t]), .4); ant[0] = Jogo.d[t]
			Jogo.mudou.connect(at); tree_exiting.connect(func(): Jogo.mudou.disconnect(at))
		var c := UI.botao("", "escuro", func(): m.popup(Ajustes.new(m)), "engrenagem", 30, 60); c.custom_minimum_size.x = 64; h.add_child(c)
	func cabecalho(t: String) -> void:
		var h := UI.hb(16); h.position = Vector2(20, topo + 82); add_child(h)
		var b := UI.botao("", "escuro", func(): m.mostrar("inicio"), "voltar", 30, 64); b.custom_minimum_size.x = 68; h.add_child(b)
		h.add_child(UI.sombra(UI.rot(t, 48, UI.TXT, UI.F_TIT)))

# ================= INÍCIO =================
class Inicio extends Base:
	var _cofre: Button
	var _t := 0.0
	func _ready() -> void:
		barra_topo()
		var tt := UI.vb(-14); tt.set_anchors_preset(PRESET_TOP_WIDE); tt.offset_top = topo + 92; add_child(tt)
		tt.add_child(UI.sombra(UI.rot("PILOTO ZERO", 92, UI.TXT, UI.F_TIT, 1), 14)); tt.add_child(UI.sombra(UI.rot("o carro corre, você decide", 28, UI.LIMA, UI.F_FOR, 1), 8))
		# atalhos laterais
		var le := UI.vb(14); le.position = Vector2(20, topo + 270); add_child(le)
		_cofre = UI.botao("", "escuro", _coletar, "moeda", 30, 84); _cofre.get_node("H").add_child(UI.rot("Cofre", 24, UI.OURO, UI.F_FOR)); (_cofre.get_node("H").get_child(1) as Label).name = "C"; le.add_child(_cofre)
		if Dados.MODO_TESTE:
			var g := UI.botao("Ganhar", "ouro", func(): m.gratis("tudo"), "moeda", 28, 84); le.add_child(g); UI.pulsa(g)
		var ld := UI.vb(14); ld.set_anchors_preset(PRESET_TOP_RIGHT); ld.offset_left = -190; ld.offset_right = -20; ld.offset_top = topo + 270; add_child(ld)
		var n := Jogo.passe_pendente()
		var ps := UI.botao("Passe" + (" (%d)" % n if n > 0 else ""), "lima" if n > 0 else "escuro", func(): m.mostrar("passe"), "passe", 26, 84); ld.add_child(ps)
		if Jogo.d.nemesis != "":
			var e := UI.est(Color("3d1020e8"), Color("1a0a18e8"), 14, UI.CORAL, 2); e.chanfro = 16
			var pn := UI.painel(e, 12, 8); ld.add_child(pn); var vn := UI.vb(0); pn.add_child(vn)
			var hn := UI.hb(6); vn.add_child(hn); hn.add_child(UI.icone("nemesis", 28, UI.CORAL)); hn.add_child(UI.rot("Nêmesis", 22, UI.CORAL, UI.F_FOR)); vn.add_child(UI.rot(Jogo.d.nemesis, 21, UI.TXT, UI.F_FOR))
		# painel de baixo
		var p := UI.painel(null, 24, 20); p.set_anchors_preset(PRESET_BOTTOM_WIDE); p.offset_left = 20; p.offset_right = -20; p.offset_bottom = -26; p.grow_vertical = GROW_DIRECTION_BEGIN; add_child(p)
		var vb := UI.vb(14); p.add_child(vb)
		var h := UI.hb(20); vb.add_child(h); h.add_child(Desenhos.Emblema.new(Jogo.d.liga, 124))
		var vl := UI.vb(6); vl.size_flags_horizontal = SIZE_EXPAND_FILL; vl.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(vl)
		var h2 := UI.hb(8); vl.add_child(h2); h2.add_child(UI.rot(Dados.liga_nome(Jogo.d.liga), 42, UI.TXT, UI.F_TIT)); h2.add_child(UI.mola()); h2.add_child(UI.rot("%d/40 pts" % Jogo.d.pontos, 27, UI.TXT2, UI.F_NUM))
		var b := Desenhos.Barra.new(16); b.v = Jogo.d.pontos / 40.0; b.cor = UI.OURO; vl.add_child(b)
		var h3 := UI.hb(8); vl.add_child(h3)
		for q in [["Carro", UI.dec(Jogo.nota())], ["Corridas", str(Jogo.d.corridas)], ["Vitórias", str(Jogo.d.vitorias)]]:
			var x := UI.hb(6); x.size_flags_horizontal = SIZE_EXPAND_FILL; h3.add_child(x); x.add_child(UI.rot(q[0], 23, UI.TXT2)); x.add_child(UI.rot(q[1], 25, UI.TXT, UI.F_NUM))
		var bc := UI.botao("CORRER", "lima", func(): m.preparar(), "", 58, 128); vb.add_child(bc); UI.pulsa(bc, 1.015, .8)
		var hb := UI.hb(10); vb.add_child(hb)
		for q in [["Garagem", "garagem", "chave"], ["Loja", "loja", "loja"]]:
			var x := UI.botao(q[0], "azul", func(): m.mostrar(q[1]), q[2], 30, 88); x.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(x)
			if q[1] == "garagem" and (Jogo.pode_fundir() or _melhor()):
				var pt := Panel.new(); var ep := UI.est(UI.CORAL, UI.CORAL, 12, Color.WHITE, 2); pt.add_theme_stylebox_override("panel", ep); pt.size = Vector2(22, 22); pt.position = Vector2(8, -6); pt.mouse_filter = MOUSE_FILTER_IGNORE; x.add_child(pt)
		_pinta_cofre()
	func _melhor() -> bool:
		for p in Jogo.d.inv:
			if not Jogo.d.equip.has(p.slot) or p.v > Jogo.d.equip[p.slot].v: return true
		return false
	func _pinta_cofre() -> void:
		(_cofre.get_node("H").get_child(1) as Label).text = "Cofre +%s" % UI.num(Jogo.cofre())
	func _coletar() -> void:
		var q := Jogo.coletar_cofre()
		if q > 0: Som.toca("moeda"); m.toast("+%d moedas do patrocinador" % q, UI.OURO)
		else: m.toast("O cofre enche sozinho, até com o jogo fechado", UI.TXT2)
		_pinta_cofre()
	func _process(dt: float) -> void:
		_t += dt
		if _t > 2: _t = 0; _pinta_cofre()

# ================= GARAGEM =================
class Garagem extends Base:
	var of: Oficina
	var chips := {}
	var linhas: Control
	var corpo: VBoxContainer
	var aba := "inv"
	func _ready() -> void:
		of = m.fundo
		var ar := Control.new(); ar.set_anchors_preset(PRESET_FULL_RECT); ar.anchor_bottom = .44; add_child(ar)
		ar.gui_input.connect(func(e):
			if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index == 1): of.segurar(e.pressed)
			elif e is InputEventMouseMotion and e.button_mask & 1: of.arrastar(e.relative.x))
		barra_topo(); cabecalho("Garagem")
		linhas = Control.new(); linhas.set_anchors_preset(PRESET_FULL_RECT); linhas.mouse_filter = MOUSE_FILTER_IGNORE; add_child(linhas); linhas.draw.connect(_fios)
		var fd := Panel.new(); fd.set_anchors_preset(PRESET_FULL_RECT); fd.anchor_top = .425; fd.offset_top = 0; fd.offset_bottom = 60; fd.offset_left = -4; fd.offset_right = 4; var ef := UI.est(Color("121a36f8"), Color("090e1ffa"), 26, Color(1, 1, 1, .16), 2); fd.add_theme_stylebox_override("panel", ef); add_child(fd)
		corpo = UI.vb(12); corpo.set_anchors_preset(PRESET_FULL_RECT); corpo.anchor_top = .425; corpo.offset_top = 14; corpo.offset_left = 20; corpo.offset_right = -20; corpo.offset_bottom = -20; add_child(corpo)
		_montar()
	func _montar() -> void:
		for k in chips: chips[k].queue_free()
		chips = {}
		var pos := {"motor": [.04, 0], "asa_t": [.62, 0], "asa_d": [.028, 1], "pneus": [.352, 1], "carro": [.676, 1]}
		for s in Dados.SLOTS:
			var p = Jogo.d.equip.get(s); var g: int = p.g if p else 0; var cor: Color = Dados.GRAU_COR[g]
			var b := Button.new(); b.custom_minimum_size = Vector2(212, 78); b.size = Vector2(212, 78)
			for k in ["normal", "hover", "pressed"]:
				var e := UI.est(Color("131b36ee"), Color("0a1022ee"), 14, cor, 2.5); e.chanfro = 16
				if g >= 3: e.brilho = Color(cor, .4)
				b.add_theme_stylebox_override(k, e)
			b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
			var h := UI.hb(10); h.position = Vector2(12, 8); b.add_child(h); h.add_child(UI.icone(Dados.SLOT_INFO[s].icone, 44, cor if g else Color("4d587c")))
			var v := UI.vb(-4); h.add_child(v); v.add_child(UI.rot(Dados.SLOT_INFO[s].nome, 21, UI.TXT if g else UI.TXT2, UI.F_FOR))
			v.add_child(UI.rot("Grau %d   +%d" % [g, p.v] if p else "Vazio", 24, cor.lightened(.2) if g else Color("6b7390"), UI.F_NUM))
			var q: Array = pos[s]
			b.anchor_left = q[0]; b.anchor_right = q[0]; b.anchor_top = .30 if q[1] else 0.0; b.anchor_bottom = b.anchor_top
			b.position = Vector2(0, 0); b.offset_top = 38.0 if q[1] else topo + 166; b.offset_left = 0
			b.offset_right = 212; b.offset_bottom = b.offset_top + 78
			if p: b.pressed.connect(func(): Som.toca("clique", -6); m.popup(Ficha.new(m, p, true)))
			else: b.pressed.connect(func(): m.toast("Sorteie uma peça para este espaço", UI.TXT2))
			add_child(b); chips[s] = b
		for c in corpo.get_children(): corpo.remove_child(c); c.queue_free()
		var h1 := UI.hb(10); corpo.add_child(h1)
		var vn := UI.vb(-6); vn.size_flags_horizontal = SIZE_EXPAND_FILL; h1.add_child(vn)
		vn.add_child(UI.rot("Nota do carro", 21, UI.TXT2)); 
		var hn := UI.hb(10); vn.add_child(hn); hn.add_child(UI.rot(UI.dec(Jogo.nota()), 44, UI.LIMA, UI.F_TIT))
		var riv := Dados.forca_rivais(Jogo.d.liga); hn.add_child(UI.rot("rivais ~%s" % UI.dec(riv), 22, UI.VERDE if Jogo.nota() >= riv else UI.CORAL, UI.F_FOR))
		h1.add_child(UI.botao("Melhores", "verde", func():
			var n: int = Jogo.equipar_melhores()
			if n > 0: Som.toca("pistola"); m.toast("%d peças equipadas" % n, UI.VERDE); of.atualizar(); _montar()
			else: m.toast("Você já usa as melhores", UI.TXT2), "equipar", 25, 68))
		h1.add_child(UI.botao("Pintura", "azul", func(): m.popup(Pinturas.new(m)), "pincel", 25, 68))
		var ha := UI.hb(8); corpo.add_child(ha)
		for q in [["inv", "Inventário %d/%d" % [Jogo.d.inv.size(), Jogo.d.vagas]], ["dep", "Depósito %d/10" % Jogo.d.dep.size()]]:
			var b := UI.botao(q[1], "azul" if aba == q[0] else "escuro", func(): aba = q[0]; _montar(), "", 25, 60); b.size_flags_horizontal = SIZE_EXPAND_FILL; ha.add_child(b)
		var sc := ScrollContainer.new(); sc.size_flags_vertical = SIZE_EXPAND_FILL; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; corpo.add_child(sc)
		var g := GridContainer.new(); g.columns = 5; g.size_flags_horizontal = SIZE_EXPAND_FILL; g.add_theme_constant_override("h_separation", 9); g.add_theme_constant_override("v_separation", 9); sc.add_child(g)
		var lista: Array = Jogo.d[aba]
		for i in (Jogo.d.vagas if aba == "inv" else 10):
			var t: Control
			if i < lista.size():
				var p: Dictionary = lista[i]; t = tile(p); t.mouse_filter = MOUSE_FILTER_PASS
				t.pressed.connect(func(): Som.toca("clique", -6); m.popup(Ficha.new(m, p, false)))
			else:
				t = Panel.new(); t.add_theme_stylebox_override("panel", UI.est(Color("10172d"), Color("0c1224"), 14, Color("26304f"), 2)); t.mouse_filter = MOUSE_FILTER_PASS
			t.custom_minimum_size = Vector2(0, 128); t.size_flags_horizontal = SIZE_EXPAND_FILL; g.add_child(t)
		var hb := UI.hb(8); corpo.add_child(hb)
		var b1 := UI.custo(UI.botao("Sortear", "lima", _sortear.bind(1), "", 32, 94), "moeda", "50", UI.TINTA); b1.size_flags_horizontal = SIZE_EXPAND_FILL; b1.size_flags_stretch_ratio = 1.3; hb.add_child(b1)
		var b2 := UI.custo(UI.botao("×10", "ouro", _sortear.bind(10), "", 32, 94), "moeda", "500", UI.TINTA); b2.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(b2)
		var b3 := UI.botao("Fundir", "roxo", _fundir, "fundir", 28, 94); b3.disabled = not Jogo.pode_fundir(); b3.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(b3)
		var h4 := UI.hb(12); corpo.add_child(h4); var vx := UI.vb(6); vx.size_flags_horizontal = SIZE_EXPAND_FILL; h4.add_child(vx)
		var need := Dados.sorteios_para_nivel(Jogo.d.sort_nv)
		vx.add_child(UI.rot("Sorteio nível %d · faltam %d para subir" % [Jogo.d.sort_nv, need - Jogo.d.sort_xp], 21, UI.TXT2)); var ba := Desenhos.Barra.new(10); ba.v = float(Jogo.d.sort_xp) / need; ba.cor = UI.OURO; vx.add_child(ba)
		var bi := UI.botao("Chances", "escuro", func(): m.popup(Chances.new(m)), "", 22, 56); h4.add_child(bi)
		if Jogo.d.vagas < 40: h4.add_child(UI.custo(UI.botao("+5", "escuro", func():
			if Jogo.mais_vagas(): Som.toca("moeda"); _montar()
			else: Som.toca("erro", -6); m.toast("Gemas insuficientes", UI.CORAL), "", 22, 56), "gema", str(Jogo.custo_vagas()), UI.TXT, 22))
	func _fios() -> void:
		for s in chips:
			var b: Control = chips[s]; var q := of.ponto(s); var baixo: bool = b.position.y > q.y
			var a := b.position + Vector2(b.size.x * .5, 0 if baixo else b.size.y); var me := a + Vector2(0, -16 if baixo else 16)
			var cor: Color = Dados.GRAU_COR[Jogo.d.equip[s].g if Jogo.d.equip.has(s) else 0]
			linhas.draw_polyline(PackedVector2Array([a, me, q]), Color(cor, .9), 2.5, true); linhas.draw_circle(q, 7, cor, true, -1, true); linhas.draw_circle(q, 3, Color.WHITE, true, -1, true)
	func _process(_dt: float) -> void: linhas.queue_redraw()
	func _sortear(n: int) -> void:
		if Jogo.inv_cheio(): Som.toca("erro", -6); m.toast("Inventário cheio: funda ou venda peças", UI.CORAL); return
		var r: Array = Jogo.sortear(n)
		if r.is_empty(): Som.toca("erro", -6); m.toast("Moedas insuficientes", UI.CORAL); return
		_montar(); m.popup(Revelar.new(m, r, "Peça nova!" if r.size() == 1 else "%d peças novas" % r.size()))
	func _fundir() -> void:
		var r: Array = Jogo.fundir_tudo()
		if r.is_empty(): return
		_montar(); m.popup(Revelar.new(m, r, "Fusão concluída"))
	func mudou() -> void: of.atualizar(); _montar()
	static func tile(p: Dictionary) -> Button:
		var cor: Color = Dados.GRAU_COR[p.g]; var b := Button.new()
		for k in ["normal", "hover", "pressed"]:
			var e := UI.est(cor.darkened(.62), Color("0c1224"), 14, cor, 3); e.chanfro = 14
			if p.g >= 5: e.brilho = Color(cor, .45); e.brilho_t = 8
			b.add_theme_stylebox_override(k, e)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var i := UI.icone(Dados.SLOT_INFO[p.slot].icone, 58, cor.lightened(.35)); i.set_anchors_preset(PRESET_CENTER); i.offset_left = -29; i.offset_right = 29; i.offset_top = -34; i.offset_bottom = 24; b.add_child(i)
		var l := UI.rot(str(p.g), 26, cor.lightened(.3), UI.F_TIT); l.position = Vector2(10, 2); b.add_child(l)
		var v := UI.rot("+%d" % p.v, 24, UI.TXT, UI.F_NUM, 1); v.set_anchors_preset(PRESET_BOTTOM_WIDE); v.offset_top = -34; v.offset_bottom = -4; b.add_child(v)
		if p.tal != "": var s := UI.icone("estrela", 24, UI.OURO); s.set_anchors_preset(PRESET_TOP_RIGHT); s.offset_left = -34; s.offset_right = -10; s.offset_top = 14; s.offset_bottom = 38; b.add_child(s)
		var eq = Jogo.d.equip.get(p.slot)
		if (eq == null or p.v > eq.v) and p in Jogo.d.inv: var s := UI.icone("seta_cima", 22, UI.VERDE); s.set_anchors_preset(PRESET_BOTTOM_RIGHT); s.offset_left = -30; s.offset_right = -8; s.offset_top = -30; s.offset_bottom = -8; b.add_child(s)
		return b

# ================= JANELAS =================
class Janela extends Control:
	var m; var vb: VBoxContainer; var pn: PanelContainer
	func _init(main) -> void:
		m = main; set_anchors_preset(PRESET_FULL_RECT)
	func abrir(t: String, larg := 40.0) -> void:
		var f := ColorRect.new(); f.color = Color(.02, .03, .08, .78); f.set_anchors_preset(PRESET_FULL_RECT); add_child(f)
		f.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: fechar())
		pn = UI.painel(null, 26, 24); pn.set_anchors_preset(PRESET_HCENTER_WIDE); pn.anchor_top = .5; pn.anchor_bottom = .5; pn.offset_left = larg; pn.offset_right = -larg; pn.grow_vertical = GROW_DIRECTION_BOTH; add_child(pn)
		vb = UI.vb(16); pn.add_child(vb)
		var h := UI.hb(10); vb.add_child(h); var l := UI.rot(t, 42, UI.TXT, UI.F_TIT); l.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(l)
		var b := UI.botao("", "escuro", fechar, "x", 24, 56); b.custom_minimum_size.x = 60; h.add_child(b)
		UI.pop.call_deferred(pn, 0.0, .85)
	func fechar() -> void: queue_free()

class Ficha extends Janela:
	func _init(main, p: Dictionary, equipada: bool) -> void:
		super(main); var inf: Dictionary = Dados.SLOT_INFO[p.slot]; var cor: Color = Dados.GRAU_COR[p.g]
		abrir(inf.nome, 60)
		var h := UI.hb(20); vb.add_child(h); var t := Garagem.tile(p); t.custom_minimum_size = Vector2(150, 150); t.mouse_filter = MOUSE_FILTER_IGNORE; h.add_child(t)
		var v := UI.vb(4); v.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(v); v.add_child(UI.rot("Grau %d · %s" % [p.g, Dados.GRAU_NOME[p.g]], 30, cor.lightened(.2), UI.F_FOR))
		v.add_child(UI.rot("%s +%d" % [inf.attr, p.v], 36, UI.TXT, UI.F_TIT))
		var eq = Jogo.d.equip.get(p.slot)
		if not equipada:
			var dif: int = p.v - (eq.v if eq else 0); v.add_child(UI.rot(("▲" if false else "") + "%+d em relação à sua" % dif, 24, UI.VERDE if dif > 0 else (UI.CORAL if dif < 0 else UI.TXT2), UI.F_FOR))
		if p.tal != "":
			var e := UI.est(Color("3a2f10"), Color("201a0c"), 12, UI.OURO, 2); var q := UI.painel(e, 16, 10); vb.add_child(q); var hh := UI.hb(12); q.add_child(hh); hh.add_child(UI.icone("estrela", 36, UI.OURO)); var vv := UI.vb(0); hh.add_child(vv)
			vv.add_child(UI.rot(Dados.TALENTOS[p.tal].nome, 26, UI.OURO, UI.F_FOR)); vv.add_child(UI.rot(Dados.TALENTOS[p.tal].desc, 23, UI.TXT))
		if equipada: vb.add_child(UI.rot("Peça em uso no carro", 24, UI.TXT2, UI.F_TXT, 1)); return
		vb.add_child(UI.botao("Equipar", "lima", func(): Jogo.equipar(p); Som.toca("pistola"); m.tela_mudou(); fechar(), "equipar", 34, 96))
		var hb := UI.hb(10); vb.add_child(hb)
		var a := UI.custo(UI.botao("Vender", "escuro", func(): Jogo.vender(p); Som.toca("moeda"); m.tela_mudou(); fechar(), "", 27, 78), "moeda", "+" + UI.num(Jogo.valor_venda(p)), UI.OURO, 27); a.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(a)
		var b := UI.botao("Guardar" if p in Jogo.d.inv else "Retirar", "escuro", func():
			if Jogo.guardar(p): m.tela_mudou(); fechar()
			else: m.toast("Sem espaço", UI.CORAL), "cadeado", 27, 78); b.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(b)

class Revelar extends Janela:
	func _init(main, ps: Array, t: String) -> void:
		super(main); abrir(t, 50)
		var mx := 0
		for p in ps: mx = maxi(mx, p.g)
		Som.toca("peca" if mx < 4 else "fusao")
		if mx >= 4: Som.vibra(120)
		var g := GridContainer.new(); g.columns = 1 if ps.size() == 1 else mini(ps.size(), 4); g.size_flags_horizontal = SIZE_SHRINK_CENTER; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 12); vb.add_child(g)
		for i in ps.size():
			var x := Garagem.tile(ps[i]); var k := 230 if ps.size() == 1 else 136; x.custom_minimum_size = Vector2(k, k); x.mouse_filter = MOUSE_FILTER_IGNORE; g.add_child(x); UI.pop.call_deferred(x, .08 * i, 0.1)
		if ps.size() == 1:
			var p: Dictionary = ps[0]; vb.add_child(UI.rot("%s · Grau %d" % [Dados.SLOT_INFO[p.slot].nome, p.g], 32, Dados.GRAU_COR[p.g].lightened(.2), UI.F_FOR, 1)); vb.add_child(UI.rot("%s +%d" % [Dados.SLOT_INFO[p.slot].attr, p.v], 28, UI.TXT, UI.F_TXT, 1))
			if p.tal != "": vb.add_child(UI.rot(Dados.TALENTOS[p.tal].nome, 26, UI.OURO, UI.F_FOR, 1))
		var tem := false
		for p in ps:
			var eq = Jogo.d.equip.get(p.slot)
			if p in Jogo.d.inv and (eq == null or p.v > eq.v): tem = true
		var hb := UI.hb(10); vb.add_child(hb)
		if tem: var b := UI.botao("Equipar melhores", "lima", func(): Jogo.equipar_melhores(); Som.toca("pistola"); m.tela_mudou(); fechar(), "", 28, 88); b.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(b)
		var c := UI.botao("Continuar", "azul", fechar, "", 28, 88); c.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(c)

class Chances extends Janela:
	func _init(main) -> void:
		super(main); abrir("Chances", 60); vb.add_child(UI.rot("Sorteio nível %d. Cada nível melhora os graus altos." % Jogo.d.sort_nv, 23, UI.TXT2))
		var a := Dados.probabilidades(Jogo.d.sort_nv); var b := Dados.probabilidades(Jogo.d.sort_nv + 1)
		for i in a.size():
			if a[i] < .005 and b[i] < .005: continue
			var h := UI.hb(12); vb.add_child(h); var c: Color = Dados.GRAU_COR[i + 1]
			var l := UI.rot("%d  %s" % [i + 1, Dados.GRAU_NOME[i + 1]], 27, c.lightened(.2), UI.F_FOR); l.custom_minimum_size.x = 170; h.add_child(l)
			var ba := Desenhos.Barra.new(14); ba.v = a[i] / 100.0; ba.cor = c; h.add_child(ba)
			var v := UI.rot(UI.dec(a[i], 1) + "%", 26, UI.TXT, UI.F_NUM, 2); v.custom_minimum_size.x = 82; h.add_child(v)
			var d := UI.rot("%s%%" % UI.dec(b[i], 1), 22, UI.VERDE if b[i] > a[i] else UI.TXT2, UI.F_NUM, 2); d.custom_minimum_size.x = 74; h.add_child(d)
		vb.add_child(UI.rot("À direita: chance no próximo nível. Graus 9 e 10 só por fusão (3 iguais viram 1 melhor).", 21, UI.TXT2)); (vb.get_child(-1) as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

class Pinturas extends Janela:
	func _init(main) -> void: super(main); _m()
	func _m() -> void:
		for c in get_children(): remove_child(c); c.queue_free()
		abrir("Pintura", 40); var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 10); vb.add_child(g)
		for p in Dados.PINTURAS:
			var tem: bool = p.id in Jogo.d.pinturas; var uso: bool = Jogo.d.pintura == p.id
			var b := UI.botao("", "escuro", func():
				if not tem:
					if not Jogo.pagar("gemas", p.gemas): Som.toca("erro", -6); m.toast("Gemas insuficientes", UI.CORAL); return
					Jogo.d.pinturas.append(p.id); Som.toca("moeda")
				Jogo.d.pintura = p.id; Jogo.salvar(); m.tela_mudou(); _m(), "", 24, 170)
			b.size_flags_horizontal = SIZE_EXPAND_FILL
			if uso:
				for k in ["normal", "hover"]: var e: Estilo = b.get_theme_stylebox(k); e.borda = UI.LIMA; e.larg = 4
			var v := UI.vb(6); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.size_flags_vertical = SIZE_SHRINK_CENTER; b.get_node("H").add_child(v)
			var am := Control.new(); am.custom_minimum_size = Vector2(0, 74); am.mouse_filter = MOUSE_FILTER_IGNORE; v.add_child(am)
			am.draw.connect(func():
				var w := am.size.x; var i := 22.0
				am.draw_colored_polygon(PackedVector2Array([Vector2(i, 0), Vector2(w * .55 + i, 0), Vector2(w * .55 - i, 74), Vector2(0, 74)]), p.c1)
				am.draw_colored_polygon(PackedVector2Array([Vector2(w * .55 + i, 0), Vector2(w * .82 + i * .6, 0), Vector2(w * .82 - i, 74), Vector2(w * .55 - i, 74)]), p.c2)
				am.draw_colored_polygon(PackedVector2Array([Vector2(w * .82 + i * .6, 0), Vector2(w, 0), Vector2(w - i, 74), Vector2(w * .82 - i, 74)]), p.c3))
			v.add_child(UI.rot(p.nome, 25, UI.TXT, UI.F_FOR, 1))
			var h := UI.hb(6, 1); v.add_child(h)
			if uso: h.add_child(UI.rot("Em uso", 22, UI.LIMA, UI.F_FOR))
			elif tem: h.add_child(UI.rot("Usar", 22, UI.TXT2, UI.F_FOR))
			else: h.add_child(UI.icone("gema", 26)); h.add_child(UI.rot(str(p.gemas), 24, UI.TXT, UI.F_NUM))
			g.add_child(b)

class Ajustes extends Janela:
	func _init(main) -> void: super(main); _m()
	func _m() -> void:
		for c in get_children(): remove_child(c); c.queue_free()
		abrir("Ajustes", 60)
		for q in [["som", "Sons", "som"], ["musica", "Música", "musica"], ["vibra", "Vibração", "vibra"]]:
			var on: bool = Jogo.d[q[0]]
			var h := UI.hb(16); vb.add_child(h); h.add_child(UI.icone(q[2], 44, UI.LIMA if on else UI.TXT2)); var l := UI.rot(q[1], 30); l.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(l)
			var b := UI.botao("Ligado" if on else "Desligado", "lima" if on else "escuro", func(): Jogo.d[q[0]] = not Jogo.d[q[0]]; Som.atualizar_musica(); Jogo.salvar(); _m(), "", 25, 66); b.custom_minimum_size.x = 170; h.add_child(b)
		var hq := UI.hb(10); vb.add_child(hq); var lq := UI.rot("Gráficos", 30); lq.size_flags_horizontal = SIZE_EXPAND_FILL; hq.add_child(lq)
		for i in 3: hq.add_child(UI.botao(["Leve", "Alto", "Ultra"][i], "lima" if Jogo.d.qualidade == i else "escuro", func(): Jogo.d.qualidade = i; m.qualidade(); Jogo.salvar(); _m(), "", 24, 66))
		var hn := UI.hb(10); vb.add_child(hn); var ln := LineEdit.new(); ln.text = Jogo.d.nome; ln.max_length = 14; ln.size_flags_horizontal = SIZE_EXPAND_FILL; ln.custom_minimum_size.y = 72; ln.add_theme_font_override("font", UI.F_FOR); ln.add_theme_font_size_override("font_size", 28); ln.add_theme_stylebox_override("normal", UI.est(Color("0c1226"), Color("0c1226"), 12, Color("52608f")).margens(18, 8)); hn.add_child(ln)
		hn.add_child(UI.botao("Salvar nome", "azul", func():
			var s := ln.text.strip_edges()
			if s != "": Jogo.d.nome = s; Jogo.salvar(); m.tela_mudou(); m.toast("Nome salvo", UI.VERDE), "", 25, 72))
		vb.add_child(UI.rot("Piloto Zero " + str(ProjectSettings.get_setting("application/config/version")), 20, UI.TXT2, UI.F_TXT, 1))

# ================= LOJA =================
class Loja extends Base:
	func _ready() -> void:
		var f := Panel.new(); f.set_anchors_preset(PRESET_FULL_RECT); f.add_theme_stylebox_override("panel", UI.est(Color("243a86"), Color("0a0f22"), 0, Color(0, 0, 0, 0), 0)); add_child(f)
		barra_topo(); cabecalho("Loja")
		var sc := ScrollContainer.new(); sc.set_anchors_preset(PRESET_FULL_RECT); sc.offset_top = topo + 164; sc.offset_left = 20; sc.offset_right = -20; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; add_child(sc)
		var vb := UI.vb(16); vb.size_flags_horizontal = SIZE_EXPAND_FILL; sc.add_child(vb)
		if Dados.MODO_TESTE:
			vb.add_child(_tit("Só para você (modo teste)"))
			var h := UI.hb(12); vb.add_child(h)
			for q in [["moedas", 5000, "moeda"], ["gemas", 500, "gema"]]:
				var e := UI.est(Color("2a3f7a"), Color("121a38"), 20, UI.LIMA, 3); e.chanfro = 26; var p := UI.painel(e, 18, 16); p.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(p); var v := UI.vb(8); p.add_child(v)
				v.add_child(UI.icone(q[2], 110)); v.add_child(UI.rot(UI.num(q[1]), 44, UI.TXT, UI.F_TIT, 1))
				v.add_child(UI.botao("Grátis", "lima", func(): Jogo.ganhar(q[1] if q[0] == "moedas" else 0, q[1] if q[0] == "gemas" else 0); Jogo.salvar(); Som.toca("moeda"), "", 30, 80))
		vb.add_child(_tit("Caixas de peças"))
		for q in [["Caixa Azul", 3, 5, 60, "3aa8ff", "3 peças de grau 3 a 5"], ["Caixa Roxa", 5, 7, 180, "b15cff", "3 peças de grau 5 a 7"], ["Caixa Dourada", 7, 8, 420, "ffb01f", "3 peças de grau 7 ou 8"]]:
			var c := Color(q[4]); var e := UI.est(c.darkened(.55), Color("0f1630"), 20, c, 2.5); e.chanfro = 28; var p := UI.painel(e, 18, 14); vb.add_child(p); var h := UI.hb(18); p.add_child(h)
			var cx := Control.new(); cx.custom_minimum_size = Vector2(130, 116); cx.draw.connect(_caixa.bind(cx, c)); h.add_child(cx)
			var v := UI.vb(2); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(v); v.add_child(UI.rot(q[0], 34, UI.TXT, UI.F_TIT)); v.add_child(UI.rot(q[5], 23, UI.TXT2))
			var b := UI.custo(UI.botao("", "ouro", func():
				if Jogo.d.inv.size() + 3 > Jogo.d.vagas: Som.toca("erro", -6); m.toast("Precisa de 3 vagas no inventário", UI.CORAL); return
				if not Jogo.pagar("gemas", q[3]): Som.toca("erro", -6); m.toast("Gemas insuficientes", UI.CORAL); return
				var r := []
				for i in 3: r.append(Jogo.nova_peca(randi_range(q[1], q[2])))
				Jogo.d.inv.append_array(r); Jogo._arrumar(); Jogo.salvar(); m.popup(Revelar.new(m, r, q[0])), "", 28, 78), "gema", str(q[3]), UI.TINTA, 30); b.custom_minimum_size.x = 150; h.add_child(b); b.size_flags_vertical = SIZE_SHRINK_CENTER
		vb.add_child(_tit("Trocar gemas por moedas"))
		var h2 := UI.hb(12); vb.add_child(h2)
		for q in [[20, 400], [80, 1800], [200, 5000]]:
			var e := UI.est(Color("1d2a55"), Color("0f1630"), 18, Color("4a5fa0"), 2); e.chanfro = 20; var p := UI.painel(e, 12, 12); p.size_flags_horizontal = SIZE_EXPAND_FILL; h2.add_child(p); var v := UI.vb(6); p.add_child(v)
			v.add_child(UI.icone("moeda", 74)); v.add_child(UI.rot(UI.num(q[1]), 34, UI.TXT, UI.F_TIT, 1))
			v.add_child(UI.custo(UI.botao("", "azul", func():
				if Jogo.pagar("gemas", q[0]): Jogo.ganhar(q[1]); Jogo.salvar(); Som.toca("moeda")
				else: Som.toca("erro", -6); m.toast("Gemas insuficientes", UI.CORAL), "", 26, 68), "gema", str(q[0])))
		vb.add_child(UI.esp(40))
		for b in sc.find_children("*", "Control", true, false): b.mouse_filter = MOUSE_FILTER_PASS if b.mouse_filter == MOUSE_FILTER_STOP else b.mouse_filter
	func _caixa(c: Control, cor: Color) -> void:
		var p := func(x, y): return Vector2(x * c.size.x, y * c.size.y)
		c.draw_colored_polygon(PackedVector2Array([p.call(.5, .98), p.call(.06, .74), p.call(.06, .38), p.call(.5, .60)]), cor.darkened(.35)); c.draw_colored_polygon(PackedVector2Array([p.call(.5, .98), p.call(.94, .74), p.call(.94, .38), p.call(.5, .60)]), cor.darkened(.15))
		c.draw_colored_polygon(PackedVector2Array([p.call(.5, .62), p.call(.02, .36), p.call(.5, .08), p.call(.98, .36)]), cor.lightened(.25)); c.draw_colored_polygon(PackedVector2Array([p.call(.5, .52), p.call(.18, .355), p.call(.5, .18), p.call(.82, .355)]), cor.darkened(.6))
		c.draw_colored_polygon(PackedVector2Array([p.call(.42, .60), p.call(.58, .60), p.call(.58, .82), p.call(.5, .87), p.call(.42, .82)]), UI.LIMA)
		c.draw_circle(p.call(.5, .30), 9, Color(1, 1, 1, .9), true, -1, true)
	func _tit(t: String) -> Control:
		var h := UI.hb(12); var r := ColorRect.new(); r.color = UI.LIMA; r.custom_minimum_size = Vector2(7, 34); r.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(r); h.add_child(UI.rot(t, 32, UI.TXT, UI.F_TIT)); return h

# ================= PASSE =================
class Passe extends Base:
	var _rol := 0
	func _ready() -> void: _m()
	func _m() -> void:
		for c in get_children(): remove_child(c); c.queue_free()
		var f := Panel.new(); f.set_anchors_preset(PRESET_FULL_RECT); f.add_theme_stylebox_override("panel", UI.est(Color("4a2a8a"), Color("0a0f22"), 0, Color(0, 0, 0, 0), 0)); add_child(f)
		barra_topo(); cabecalho("Passe de corrida")
		var v := UI.vb(14); v.set_anchors_preset(PRESET_FULL_RECT); v.offset_top = topo + 164; v.offset_left = 20; v.offset_right = -20; v.offset_bottom = -20; add_child(v)
		var nv: int = Jogo.passe_nivel(); var h := UI.hb(14); v.add_child(h); h.add_child(UI.rot("Nível %d" % nv, 38, UI.LIMA, UI.F_TIT)); var b := Desenhos.Barra.new(20); b.v = 1.0 if nv >= 30 else (Jogo.d.passe_xp % 100) / 100.0; b.cor = UI.LIMA; h.add_child(b); h.add_child(UI.rot("%d/100" % (Jogo.d.passe_xp % 100), 26, UI.TXT2, UI.F_NUM))
		v.add_child(UI.rot("Missões", 30, UI.TXT, UI.F_TIT))
		for i in Jogo.d.missoes.size():
			var mi: Dictionary = Jogo.d.missoes[i]; var d: Dictionary = Dados.MISSOES[mi.id]; var ok: bool = mi.p >= d.meta
			var p := UI.painel(UI.est(Color("2a2358f0"), Color("171436f0"), 14, UI.LIMA if ok else Color("5a4fa0")), 16, 10); v.add_child(p); var hm := UI.hb(14); p.add_child(hm); var vm := UI.vb(6); vm.size_flags_horizontal = SIZE_EXPAND_FILL; hm.add_child(vm)
			vm.add_child(UI.rot(d.txt % d.meta, 26, UI.TXT, UI.F_FOR)); var hb := UI.hb(10); vm.add_child(hb); var ba := Desenhos.Barra.new(12); ba.v = float(mi.p) / d.meta; ba.cor = UI.CIANO; hb.add_child(ba); hb.add_child(UI.rot("%d/%d" % [mi.p, d.meta], 22, UI.TXT2, UI.F_NUM))
			if ok: hm.add_child(UI.botao("+%d XP" % d.xp, "lima", func(): Jogo.coletar_missao(i); Som.toca("moeda"); _m(), "", 26, 66))
			else: hm.add_child(UI.rot("+%d XP" % d.xp, 26, UI.TXT2, UI.F_NUM))
		v.add_child(UI.rot("Recompensas", 30, UI.TXT, UI.F_TIT))
		var sc := ScrollContainer.new(); sc.size_flags_vertical = SIZE_EXPAND_FILL; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; v.add_child(sc)
		var g := GridContainer.new(); g.columns = 4; g.size_flags_horizontal = SIZE_EXPAND_FILL; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 10); sc.add_child(g)
		for n in range(1, 31):
			var pr := Dados.premio_passe(n); var pego: bool = n in Jogo.d.passe_pego or float(n) in Jogo.d.passe_pego; var pode: bool = n <= nv and not pego
			var cor: Color = {"moedas": UI.OURO, "gemas": UI.CIANO, "peca": Color("b15cff")}[pr.tipo]
			var t := Button.new(); t.mouse_filter = MOUSE_FILTER_PASS; t.custom_minimum_size = Vector2(0, 156); t.size_flags_horizontal = SIZE_EXPAND_FILL
			for k in ["normal", "hover", "pressed"]:
				var e := UI.est(cor.darkened(.6), Color("0f1230"), 16, UI.LIMA if pode else cor.darkened(.35), 4 if pode else 2); e.chanfro = 18
				if pode: e.brilho = Color(UI.LIMA, .5)
				t.add_theme_stylebox_override(k, e)
			t.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
			var x := UI.vb(2); x.set_anchors_preset(PRESET_FULL_RECT); x.offset_top = 8; t.add_child(x); x.add_child(UI.rot(str(n), 22, UI.TXT2, UI.F_NUM, 1)); x.add_child(UI.icone({"moedas": "moeda", "gemas": "gema", "peca": "motor"}[pr.tipo], 66, Color.WHITE if pr.tipo != "peca" else cor.lightened(.3))); x.add_child(UI.rot("Grau %d" % pr.qtd if pr.tipo == "peca" else UI.num(pr.qtd), 25, UI.TXT, UI.F_NUM, 1))
			if pego: t.modulate = Color(1, 1, 1, .45); var ck := UI.icone("check", 60, UI.VERDE); ck.set_anchors_preset(PRESET_CENTER); ck.offset_left = -30; ck.offset_top = -30; t.add_child(ck)
			t.pressed.connect(func():
				var r: Dictionary = Jogo.pegar_passe(n)
				if r.is_empty(): return
				if r.has("erro"): m.toast(r.erro, UI.CORAL); return
				Som.toca("moeda"); _rol = sc.scroll_vertical; _m()
				if r.has("peca"): m.popup(Revelar.new(m, [r.peca], "Prêmio do passe")))
			g.add_child(t)
		(func(): if is_instance_valid(sc): sc.scroll_vertical = _rol).call_deferred()

# ================= PREPARAÇÃO =================
class Preparar extends Control:
	var m; var corpo: VBoxContainer; var pn: PanelContainer; var def: Dictionary; var sim: Corrida; var _g := false
	func _init(main) -> void: m = main; set_anchors_preset(PRESET_FULL_RECT)
	func _ready() -> void:
		var f := ColorRect.new(); f.color = Color(.02, .03, .08, .62); f.set_anchors_preset(PRESET_FULL_RECT); add_child(f)
		var ops := Dados.PISTAS.filter(func(p): return p.id != m.ultima_pista)
		def = ops.pick_random()
		if m.forcar_pista != "": def = Dados.pista(m.forcar_pista)
		m.ultima_pista = def.id
		pn = UI.painel(null, 24, 24); pn.set_anchors_preset(PRESET_HCENTER_WIDE); pn.anchor_top = .5; pn.anchor_bottom = .5; pn.offset_left = 24; pn.offset_right = -24; pn.grow_vertical = GROW_DIRECTION_BOTH; add_child(pn)
		corpo = UI.vb(16); pn.add_child(corpo)
		_roleta()
	func _roleta() -> void:
		corpo.add_child(UI.rot("SORTEANDO CIRCUITO", 42, UI.TXT, UI.F_TIT, 1))
		var ja := Control.new(); ja.custom_minimum_size = Vector2(0, 320); ja.clip_contents = true; corpo.add_child(ja)
		var fila := Control.new(); ja.add_child(fila); var L := 200.0; var alvo := 13
		var ix := Dados.PISTAS.find(def)
		for i in 17:
			var d: Dictionary = Dados.PISTAS[posmod(ix + i - alvo, 6)]; var c := Desenhos.Cartao.new(d, 5); c.position = Vector2(i * (L + 14), 10); c.size = Vector2(L, 300); fila.add_child(c)
			var l := UI.sombra(UI.rot(d.nome, 25, UI.TXT, UI.F_TIT, 1)); l.set_anchors_preset(PRESET_BOTTOM_WIDE); l.offset_top = -50; l.offset_bottom = -10; c.add_child(l)
		var q := Panel.new(); var e := UI.est(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 12, UI.LIMA, 6); e.brilho = Color(UI.LIMA, .6); q.add_theme_stylebox_override("panel", e); q.set_anchors_preset(PRESET_CENTER); q.offset_left = -L * .5 - 4; q.offset_right = L * .5 + 4; q.offset_top = -154; q.offset_bottom = 154; q.mouse_filter = MOUSE_FILTER_IGNORE; ja.add_child(q)
		await get_tree().process_frame
		var fim := -(alvo * (L + 14)) + ja.size.x * .5 - L * .5
		var ult := [0]
		var tw := create_tween(); tw.tween_method(func(x):
			fila.position.x = x; var k := int(-x / (L + 14))
			if k != ult[0]: ult[0] = k; Som.toca("clique", -10, 1.3), fim + (L + 14) * 11, fim, 1.9 if not Jogo.d.auto else .9).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func(): Som.toca("perfeito")); tw.tween_interval(.45); tw.tween_callback(_pronto)
	func _pronto() -> void:
		for c in corpo.get_children(): corpo.remove_child(c); c.queue_free()
		sim = Corrida.new(Desenhos.Cartao.pista(def), Jogo.dados_piloto(), Jogo.d.liga)
		var ca := Desenhos.Cartao.new(def, 9); ca.custom_minimum_size = Vector2(0, 330); corpo.add_child(ca)
		var et := UI.painel(UI.est(Color("0b1020d8"), Color("0b1020d8"), 10, UI.LIMA, 1.5), 14, 5); et.position = Vector2(12, 12); ca.add_child(et); et.add_child(UI.rot(def.bonus, 23, UI.LIMA, UI.F_FOR))
		var hn := UI.hb(10); corpo.add_child(hn); var ln := UI.rot(def.nome, 48, UI.TXT, UI.F_TIT); ln.size_flags_horizontal = SIZE_EXPAND_FILL; hn.add_child(ln); hn.add_child(UI.rot("%d voltas · %s km" % [sim.voltas, UI.dec(sim.pista.L / 1000.0)], 27, UI.TXT2, UI.F_NUM))
		# previsão
		var hp := UI.hb(12); corpo.add_child(hp); var ch: float = sim.chance_chuva; var agora: bool = sim.chuva > .3
		hp.add_child(UI.icone("chuva" if agora or ch > .5 else ("nuvem" if ch > .2 else "sol"), 44, UI.CIANO if agora or ch > .5 else UI.OURO))
		hp.add_child(UI.rot("Chovendo agora" if agora else "Chance de chuva: %d%%" % roundi(ch * 100), 27, UI.TXT, UI.F_FOR)); hp.add_child(UI.mola()); hp.add_child(UI.rot("Largada: %dº" % sim.eu.colocacao, 27, UI.TXT, UI.F_FOR))
		var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 6); corpo.add_child(g)
		for c in sim.carros:
			var eh: bool = c.nome == sim.nemesis and not c.jogador
			var p := UI.painel(UI.est(Color("3a4a1a") if c.jogador else (Color("4a1a2c") if eh else Color("1d2748")), Color("141c38"), 8, UI.LIMA if c.jogador else (UI.CORAL if eh else Color(1, 1, 1, .08)), 1.5), 10, 4); p.size_flags_horizontal = SIZE_EXPAND_FILL; g.add_child(p); var h := UI.hb(8); p.add_child(h)
			var r := ColorRect.new(); r.color = c.cor; r.custom_minimum_size = Vector2(7, 24); r.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(r)
			var l := UI.rot(c.nome, 23, UI.TXT, UI.F_FOR); l.size_flags_horizontal = SIZE_EXPAND_FILL; l.clip_text = true; h.add_child(l)
			if eh: h.add_child(UI.icone("nemesis", 26, UI.CORAL))
			h.add_child(UI.rot(UI.dec(c.nota), 23, UI.TXT2, UI.F_NUM))
		corpo.add_child(UI.rot("Pneu da largada", 25, UI.TXT2, UI.F_FOR))
		var hc := UI.hb(10); corpo.add_child(hc)
		var sug := "chuva" if agora else ("macio" if ch < .2 and def.efeito != "gasto" else "duro")
		sim.eu.composto = sug if Jogo.d.auto or agora else ("duro" if Jogo.d.composto == "chuva" else Jogo.d.composto)
		_pneus(hc)
		var b := UI.botao("PARA O GRID", "lima", _ir, "", 44, 112); corpo.add_child(b)
		UI.pop(pn, 0, .92)
		if Jogo.d.auto and not Jogo.sem_salvar: get_tree().create_timer(2.2).timeout.connect(func(): if is_instance_valid(self) and Jogo.d.auto: _ir())
	func _pneus(h: HBoxContainer) -> void:
		for c in h.get_children(): h.remove_child(c); c.queue_free()
		for k in Dados.COMPOSTOS: h.add_child(Hud.botao_pneu(k, sim.eu.composto == k, func(): sim.eu.composto = k; Jogo.d.composto = k; _pneus(h)))
	func _ir() -> void:
		if _g: return
		_g = true; m.correr(sim)
