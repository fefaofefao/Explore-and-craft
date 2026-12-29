class_name Desafios
extends Telas.Base
## Motivos para voltar: tarefas do dia, copa do fim de semana, conquistas e a memória dos rivais.
const ABAS := [["hoje", "Hoje", "alvo"], ["copa", "Copa", "trofeu"], ["metas", "Medalhas", "estrela"], ["pistas", "Pistas", "rota"], ["rivais", "Rivais", "nemesis"]]
var aba := "hoje"
var _rol := 0
var _sc: ScrollContainer

func _init(main, a := "hoje") -> void:
	super(main); aba = a
func _ready() -> void: _m()
func _m() -> void:
	for c in get_children(): remove_child(c); c.queue_free()
	var fd: Array = {"hoje": ["ffc33a", "ff8f1f"], "copa": ["6b8bff", "3a49d8"], "metas": ["2fd9b4", "0c9c8c"], "pistas": ["b06bff", "6a2fd0"], "rivais": ["ff6a6a", "c92a4a"]}[aba]
	add_child(UI.fundo(Color(fd[0]), Color(fd[1])))
	barra_topo(); titulo("DESAFIOS", UI.PAPEL); barra_nav("")
	var v := UI.vb(12); v.set_anchors_preset(PRESET_FULL_RECT); v.offset_top = topo + 164; v.offset_left = 16; v.offset_right = -20; v.offset_bottom = -NAV_ALT - 8; add_child(v)
	var ha := UI.hb(7); v.add_child(ha)
	for q in ABAS:
		var b := UI.botao("", "tinta" if q[0] == aba else "escuro", func(): aba = q[0]; _rol = 0; _m(), "", 22, 92); b.size_flags_horizontal = SIZE_EXPAND_FILL; b.size_flags_stretch_ratio = 1.0; ha.add_child(b)
		var hb0: Control = b.get_node("H"); hb0.offset_left = 2; hb0.offset_right = -2; var vt := UI.vb(-4); vt.size_flags_vertical = SIZE_SHRINK_CENTER; hb0.add_child(vt); vt.add_child(UI.icone(q[2], 38, UI.LIMA if q[0] == aba else UI.INK)); vt.add_child(UI.rot(q[1], 21, UI.TXT if q[0] == aba else UI.INK, UI.F_FOR, 1))
		if q[0] != aba and _avisa(q[0]):
			UI.conta(b)
	_sc = ScrollContainer.new(); _sc.size_flags_vertical = SIZE_EXPAND_FILL; _sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; _sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; v.add_child(_sc)
	var vb := UI.vb(12); vb.size_flags_horizontal = SIZE_EXPAND_FILL; _sc.add_child(vb)
	call("_" + aba, vb); vb.add_child(UI.esp(20))
	for b in _sc.find_children("*", "Control", true, false): if b.mouse_filter == MOUSE_FILTER_STOP: b.mouse_filter = MOUSE_FILTER_PASS
	(func(): if is_instance_valid(_sc): _sc.scroll_vertical = _rol).call_deferred()
func _refaz() -> void:
	_rol = _sc.scroll_vertical; _m()
static func _avisa(a: String) -> bool:
	Jogo.virar_dia()
	match a:
		"hoje": return Jogo.seq_pronta() or Jogo.presente_pronto() or Jogo.bau_pronto() or Jogo.d.dia.m.any(func(m): return not m.ok and int(m.p) >= Jogo.diaria(m).q)
		"copa": return Jogo.copa_aberta() and "copa" + Jogo.d.copa.k not in Jogo.d.visto and int(Jogo.d.copa.t) < 4
		"pistas": return Jogo.semanal_pronta()
		"metas": return Dados.CONQUISTAS.keys().any(func(k): return Jogo.conq_pronta(k))
	return false
func _selo(t: String) -> Control:
	var s := UI.selo(t, UI.TINTA, 27, UI.LIMA); s.size_flags_horizontal = SIZE_SHRINK_BEGIN; return s

# ---------- hoje ----------
func _hoje(v: VBoxContainer) -> void:
	Jogo.virar_dia()
	v.add_child(_selo("Presente do dia"))
	var p := UI.painel(UI.papel(UI.PAPEL, 20, 7), 14, 12); v.add_child(p); var vp := UI.vb(12); p.add_child(vp)
	var g := UI.hb(6); vp.add_child(g); var n: int = int(Jogo.d.presente.n) % 7; var pronto := Jogo.presente_pronto()
	if not pronto: n = 7 if n == 0 else n   # o de hoje já foi: marca até ele
	for i in 7:
		var q: Array = Dados.PRESENTES[i]; var pego := i < n; var vez: bool = i == n and pronto
		var c := UI.painel(UI.est(UI.LIMA if vez else UI.PAPEL2, UI.LIMA if vez else UI.PAPEL2, 12, UI.TINTA, 3), 2, 6); c.size_flags_horizontal = SIZE_EXPAND_FILL; g.add_child(c); var vc := UI.vb(0); c.add_child(vc)
		vc.add_child(UI.rot("Dia %d" % (i + 1), 18, UI.INK2, UI.F_FOR, 1)); vc.add_child(UI.icone({"moedas": "moeda", "gemas": "gema", "peca": "motor", "fichas": "ficha"}[q[0]], 54))
		vc.add_child(UI.rot("Peça" if q[0] == "peca" else ("Ficha" if q[0] == "fichas" else UI.num(int(q[1] * (1.0 + 0.10 * Jogo.d.liga)) if q[0] == "moedas" else q[1])), 20, UI.INK, UI.F_NUM, 1))
		if pego: c.modulate = Color(1, 1, 1, .45)
	if pronto:
		var b := UI.botao("Abrir presente", "lima", func():
			var o := Jogo.pegar_presente()
			if o.is_empty(): return
			Som.toca("subiu", -4); _refaz()
			if o.has("peca"): m.popup(Telas.Revelar.new(m, [o.peca], "Presente do dia"))
			else: m.toast({"moedas": "+%s moedas", "gemas": "+%s gemas", "fichas": "+%s ficha de piloto"}[o.tipo] % UI.num(o.qtd), UI.OURO), "", 32, 84); vp.add_child(b); UI.pulsa(b, 1.02, .6)
	else: vp.add_child(UI.rot("Volte amanhã para o próximo. Faltar um dia não zera nada!", 22, UI.INK2, UI.F_FOR, 1))
	v.add_child(_sequencia())
	v.add_child(_selo("Tarefas de hoje"))
	for i in 3:
		var mi: Dictionary = Jogo.d.dia.m[i]; var d := Jogo.diaria(mi); var ok: bool = int(mi.p) >= d.q
		v.add_child(_linha(d.txt % d.q, mi.p, d.q, ok, mi.ok, "moeda", Dados.premio_diaria(Jogo.d.liga), func():
			var g2 := Jogo.pegar_diaria(i)
			if g2 > 0: Som.toca("moeda"); m.toast("+%d moedas e +20 XP do passe" % g2, UI.OURO); _refaz()))
	var fe: int = Jogo.d.dia.m.filter(func(x): return x.ok).size()
	var pb := UI.painel(UI.papel(UI.OURO if Jogo.bau_pronto() else UI.PAPEL, 20, 7), 16, 10); v.add_child(pb); var h := UI.hb(16); pb.add_child(h)
	h.add_child(UI.icone("caixa_ouro", 104)); var x := UI.vb(2); x.size_flags_horizontal = SIZE_EXPAND_FILL; x.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(x)
	x.add_child(UI.rot("Baú do dia", 32, UI.INK, UI.F_GRA)); x.add_child(UI.rot("Já aberto. Tem outro amanhã!" if Jogo.d.dia.bau else "1 ficha de piloto e 10 gemas · %d de 3" % fe, 22, UI.INK2, UI.F_FOR))
	if Jogo.bau_pronto():
		var bb := UI.botao("Abrir", "coral", func(): if Jogo.abrir_bau(): Som.toca("vitoria", -4); m.toast("+1 ficha de piloto e +10 gemas", UI.OURO); _refaz(), "", 30, 80); h.add_child(bb); UI.pulsa(bb, 1.05, .4)

## Dias seguidos correndo, com os marcos em uma trilha.
func _sequencia() -> Control:
	var n := Jogo.seq_viva(); var hoje: bool = Jogo.d.seq.k == Jogo._dias(); var ok := Jogo.seq_pronta()
	var p := UI.painel(UI.papel(UI.LIMA if ok else UI.PAPEL, 20, 7), 14, 12); var v := UI.vb(10); p.add_child(v); var h := UI.hb(12); v.add_child(h)
	h.add_child(UI.icone("fogo", 70, Color("ff7a1f") if hoje else Color("c9b8a0"))); var x := UI.vb(-4); x.size_flags_horizontal = SIZE_EXPAND_FILL; x.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(x)
	x.add_child(UI.rot("%d dia%s seguido%s" % [n, "" if n == 1 else "s", "" if n == 1 else "s"] if n > 0 else "Sequência de dias", 31, UI.INK, UI.F_GRA)); x.add_child(UI.rot("Hoje já contou. Até amanhã!" if hoje else "Termine uma corrida hoje para contar", 22, UI.INK2, UI.F_FOR))
	if ok:
		var b := UI.botao("Pegar", "coral", func():
			var q := Jogo.pegar_seq(); if q.is_empty(): return
			Som.toca("vitoria", -4); m.toast("%d dias! %s+%d gemas" % [q[0], "+%d ficha%s e " % [q[1], "s" if q[1] > 1 else ""] if q[1] else "", q[2]], UI.OURO); _refaz(), "", 29, 78); h.add_child(b); UI.pulsa(b, 1.05, .4)
	var ht := UI.hb(6); v.add_child(ht); var ini := maxi(0, Jogo.d.seq.pego - 3)
	for i in range(ini, ini + 4):
		var q := Jogo.seq_marco(i); var foi: bool = i < Jogo.d.seq.pego; var cor := UI.OURO if i == Jogo.d.seq.pego else UI.PAPEL2; var c := UI.painel(UI.est(cor, cor, 12, UI.TINTA, 3), 4, 4); c.size_flags_horizontal = SIZE_EXPAND_FILL; ht.add_child(c); var vc := UI.vb(0); c.add_child(vc)
		vc.add_child(UI.rot("%d dias" % q[0], 21, UI.INK, UI.F_FOR, 1)); var hc := UI.hb(3, 1); vc.add_child(hc)
		if foi: hc.add_child(UI.icone("check", 30, Color("168a45"))); c.modulate = Color(1, 1, 1, .6); continue
		if q[1] > 0: hc.add_child(UI.icone("ficha", 30)); hc.add_child(UI.rot(str(q[1]), 21, UI.INK, UI.F_NUM))
		hc.add_child(UI.icone("gema", 26)); hc.add_child(UI.rot(str(q[2]), 21, UI.INK, UI.F_NUM))
	v.add_child(UI.rot("Perdeu um dia? A conta só recua um pouco, não zera.", 20, UI.INK2, UI.F_TXT, 1)); return p
## Faixa do desafio da semana de uma pista: na preparação, na lista de pistas e no resultado.
static func semana_pill(s: Dictionary) -> Control:
	var cor := UI.LIMA if s.ok else Color("dcc8ff"); var p := UI.painel(UI.est(cor, cor, 12, UI.TINTA, 3), 10, 4); p.mouse_filter = MOUSE_FILTER_IGNORE; var h := UI.hb(8); p.add_child(h); h.add_child(UI.icone("calendario", 30, UI.TINTA))
	var l := UI.rot(s.txt, 22, UI.INK, UI.F_FOR); l.size_flags_horizontal = SIZE_EXPAND_FILL; l.clip_text = true; l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; h.add_child(l)
	if s.ok: h.add_child(UI.icone("check", 30, Color("168a45")))
	else: h.add_child(UI.rot("%d/%d" % [s.p, s.q], 23, UI.INK, UI.F_NUM))
	h.add_child(UI.rot("+%d" % Dados.SEMANAL_GEMAS, 22, UI.INK, UI.F_NUM)); h.add_child(UI.icone("gema", 26)); return p

func _linha(t: String, p: int, q: int, ok: bool, pego: bool, icon: String, val: int, f: Callable) -> Control:
	var c := UI.painel(UI.papel(UI.LIMA if ok and not pego else UI.PAPEL, 16, 5, false), 16, 9); var h := UI.hb(14); c.add_child(h)
	var x := UI.vb(6); x.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(x); x.add_child(UI.rot(t, 26, UI.INK, UI.F_FOR))
	var hb := UI.hb(10); x.add_child(hb); var b := Desenhos.Barra.new(14); b.v = clampf(float(p) / q, 0, 1); b.cor = UI.CIANO; hb.add_child(b); hb.add_child(UI.rot("%d/%d" % [mini(p, q), q], 22, UI.INK2, UI.F_NUM))
	if pego: h.add_child(UI.icone("check", 54, UI.VERDE)); c.modulate = Color(1, 1, 1, .7)
	elif ok: var bt := UI.custo(UI.botao("", "lima", f, "", 26, 70), icon, "+%d" % val, UI.INK, 28); bt.custom_minimum_size.x = 150; h.add_child(bt)
	else: h.add_child(UI.rot("+%d" % val, 26, UI.INK2, UI.F_NUM)); h.add_child(UI.icone(icon, 34))
	return c

# ---------- copa ----------
func _copa(v: VBoxContainer) -> void:
	Jogo._copa_vira()
	var c := Jogo.copa_info(); var ab := Jogo.copa_aberta(); var pt: int = Jogo.d.copa.p; var tr: int = Jogo.d.copa.t
	if ab and "copa" + Jogo.d.copa.k not in Jogo.d.visto:
		Jogo.d.visto = Jogo.d.visto.filter(func(x): return not x.begins_with("copa")); Jogo.d.visto.append("copa" + Jogo.d.copa.k); Jogo.salvar()
	var p := UI.painel(UI.papel(c.cor, 24, 8), 14, 14); v.add_child(p); var vp := UI.vb(8); p.add_child(vp); vp.add_child(Desenhos.Capa.new(c, 270))
	var falta := Jogo.copa_falta(); vp.add_child(UI.sombra(UI.rot("Aberta até domingo" if falta == 0 else ("Abre amanhã!" if falta == 1 else "Abre na sexta, em %d dias" % falta), 24, UI.LIMA, UI.F_FOR), 8))
	if ab:
		var b := UI.botao("CORRER NA COPA", "lima", func(): m.preparar(c.id), "bandeira", 40, 108); vp.add_child(b); UI.pulsa(b, 1.015, .7)
	elif Dados.MODO_TESTE: vp.add_child(UI.botao("Abrir agora (modo teste)", "escuro", func(): Jogo.copa_forcada = true; _refaz(), "", 26, 74))
	var nota := UI.rot("Aqui ninguém perde pontos de carreira. Cada corrida soma pontos na Copa, do 1º (10) ao 8º (1).", 22, UI.TXT, UI.F_FOR); nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; UI.sombra(nota, 6); vp.add_child(nota)
	v.add_child(_selo("Seus pontos: %d" % pt))
	for i in Dados.COPA_TROFEUS.size():
		var t: Dictionary = Dados.COPA_TROFEUS[i]; var tem := i < tr
		var q := UI.painel(UI.papel(UI.PAPEL, 18, 6, false), 14, 10); v.add_child(q); var hq := UI.hb(14); q.add_child(hq)
		hq.add_child(UI.icone("trofeu", 70, t.cor)); var y := UI.vb(6); y.size_flags_horizontal = SIZE_EXPAND_FILL; y.size_flags_vertical = SIZE_SHRINK_CENTER; hq.add_child(y)
		y.add_child(UI.rot("Troféu %s" % t.nome, 28, UI.INK, UI.F_GRA)); var hb := UI.hb(10); y.add_child(hb); var ba := Desenhos.Barra.new(14); ba.v = clampf(float(pt) / t.p, 0, 1); ba.cor = t.cor; hb.add_child(ba); hb.add_child(UI.rot("%d/%d" % [mini(pt, t.p), t.p], 22, UI.INK2, UI.F_NUM))
		for z in [["moedas", "moeda"], ["gemas", "gema"], ["fichas", "ficha"], ["projeto", "sede"]]:
			if t[z[0]] > 0: hq.add_child(UI.icone(z[1], 48, Color.WHITE if z[1] != "sede" else UI.AZUL)); hq.add_child(UI.rot("+%s" % UI.num(int(t[z[0]] * (1.0 + 0.10 * Jogo.d.liga)) if z[0] == "moedas" else t[z[0]]), 28, UI.INK, UI.F_NUM))
		if tem: hq.add_child(UI.icone("check", 50, UI.VERDE))
	v.add_child(_selo("Classificação da Copa"))
	var ptb := UI.painel(UI.papel(UI.PAPEL, 18, 6, false), 10, 10); v.add_child(ptb); var vt := UI.vb(3); ptb.add_child(vt)
	vt.add_child(UI.rot("Fecha na segunda: 1º 60, 2º 35, 3º 20 gemas (mínimo de 3 corridas)", 20, UI.INK2, UI.F_FOR, 1))
	var i2 := 0
	for q in Jogo.copa_tabela():
		i2 += 1; var fc: Color = UI.LIMA if q.eu else (Color("ffe9b0") if i2 <= 3 else UI.PAPEL2)
		var li := UI.painel(UI.est(fc, fc, 9, Color(0, 0, 0, 0), 0), 10, 3); vt.add_child(li); var hl := UI.hb(10); li.add_child(hl)
		var np := UI.rot(str(i2), 25, UI.INK, UI.F_NUM, 1); np.custom_minimum_size.x = 34; hl.add_child(np); hl.add_child(UI.quadro(Jogo.rosto() if q.eu else Dados.rival(q.nome).foto, UI.LIMA if q.eu else Dados.rival(q.nome).cor, 42, 9))
		var nn := UI.rot(q.nome, 25, UI.INK, UI.F_FOR); nn.size_flags_horizontal = SIZE_EXPAND_FILL; nn.clip_text = true; hl.add_child(nn); hl.add_child(UI.rot("%d pts" % q.p, 25, UI.INK, UI.F_NUM))

# ---------- pistas ----------
func _pistas(v: VBoxContainer) -> void:
	Jogo.virar_semanal(); var ms: Array = Jogo.d.semanal.m.values(); var fs: int = ms.filter(func(x): return x.ok).size(); var pr := Jogo.semanal_pronta()
	v.add_child(_selo("Desafio da semana"))
	var ps := UI.painel(UI.papel(UI.OURO if pr else UI.PAPEL, 20, 7), 16, 10); v.add_child(ps); var hs0 := UI.hb(16); ps.add_child(hs0); hs0.add_child(UI.icone("caixa_roxa", 104)); var xs := UI.vb(4); xs.size_flags_horizontal = SIZE_EXPAND_FILL; xs.size_flags_vertical = SIZE_SHRINK_CENTER; hs0.add_child(xs)
	xs.add_child(UI.rot("Baú da semana", 32, UI.INK, UI.F_GRA)); xs.add_child(UI.rot("Já aberto. Segunda tem outro!" if Jogo.d.semanal.bau else "%d fichas e %d gemas" % Dados.SEMANAL_BAU, 23, UI.INK2, UI.F_FOR))
	var hs1 := UI.hb(10); xs.add_child(hs1); var bs := Desenhos.Barra.new(14); bs.v = float(fs) / maxi(1, ms.size()); bs.cor = UI.ROXO; hs1.add_child(bs); hs1.add_child(UI.rot("%d/%d pistas" % [fs, ms.size()], 22, UI.INK2, UI.F_NUM))
	if pr: var bb := UI.botao("Abrir", "coral", func(): if Jogo.abrir_bau_semana(): Som.toca("vitoria", -4); m.toast("+%d fichas de piloto e +%d gemas" % Dados.SEMANAL_BAU, UI.OURO); _refaz(), "", 30, 80); hs0.add_child(bb); UI.pulsa(bb, 1.05, .4)
	v.add_child(_selo("%d de %d selos" % [Jogo.selos_total(), Dados.PISTAS.size() * 3]))
	var l := UI.rot("Junte os 3 selos de uma pista para dominá-la: +1 troca de cartas sempre que correr lá.", 23, UI.TXT, UI.F_FOR); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(UI.sombra(l, 7))
	for def in Dados.PISTAS:
		var ab: bool = def.liga <= Jogo.d.liga; var n: int = Jogo.d.pistas.get(def.id, 0); var dom := n == 7
		var p := UI.painel(UI.papel(UI.OURO if dom else UI.PAPEL, 20, 7), 12, 12); v.add_child(p); var vp := UI.vb(8); p.add_child(vp); var h := UI.hb(14); vp.add_child(h)
		var ca := Desenhos.Cartao.new(def, 5); ca.custom_minimum_size = Vector2(212, 158); h.add_child(ca); var x := UI.vb(4); x.size_flags_horizontal = SIZE_EXPAND_FILL; x.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(x)
		var hn := UI.hb(8); x.add_child(hn); var ln := UI.rot(def.nome, 29, UI.INK, UI.F_GRA); ln.size_flags_horizontal = SIZE_EXPAND_FILL; ln.clip_text = true; hn.add_child(ln)
		if dom: hn.add_child(UI.selo("Dominada", UI.LIMA, 18))
		elif Jogo.d.recordes.has(def.id): hn.add_child(UI.rot(UI.tempo(Jogo.d.recordes[def.id]).replace(".", ","), 21, UI.INK2, UI.F_NUM))
		if not ab: x.add_child(UI.rot("Abre em %s" % Dados.liga_nome(def.liga), 24, UI.INK2, UI.F_FOR)); ca.modulate = Color(.55, .5, .65); continue
		var ds := Jogo.semanal_de(def.id); if not ds.is_empty(): vp.add_child(semana_pill(ds))
		for i in 3:
			var tem := bool(n & (1 << i)); var hs := UI.hb(8); x.add_child(hs); hs.add_child(Selo.new(i, tem, 34)); var ls := UI.rot(Dados.selo_nome(def.id, i), 22, UI.INK if tem else UI.INK2, UI.F_FOR); ls.size_flags_horizontal = SIZE_EXPAND_FILL; ls.clip_text = true; hs.add_child(ls)
			if not tem: hs.add_child(UI.rot("+%d" % Dados.SELO_GEMAS[i], 21, UI.INK2, UI.F_NUM)); hs.add_child(UI.icone("gema", 26))
## Carimbo redondo: pódio, vitória e desafio da pista.
class Selo extends Control:
	var i: int; var on: bool
	func _init(q: int, tem: bool, t := 36.0) -> void:
		i = q; on = tem; custom_minimum_size = Vector2(t, t); mouse_filter = MOUSE_FILTER_IGNORE; size_flags_vertical = SIZE_SHRINK_CENTER
		var ic := UI.icone(["bandeira", "trofeu", "estrela"][q], t * .56, UI.TINTA if tem else Color("b9a9c9")); ic.position = Vector2(t, t) * .22; ic.size = Vector2(t, t) * .56; add_child(ic)
	func _draw() -> void:
		var c := size * .5; var r := custom_minimum_size.x * .5; draw_circle(c, r, UI.TINTA if on else Color("b9a9c9"), true, -1, true); draw_circle(c, r - 3, [Color("e8843c"), UI.OURO, UI.CIANO][i] if on else UI.PAPEL2, true, -1, true)

# ---------- conquistas ----------
func _metas(v: VBoxContainer) -> void:
	var ids := Dados.CONQUISTAS.keys(); var feitas := 0
	for k in ids: feitas += int(Jogo.d.conq.get(k, 0))
	v.add_child(_selo("%d de %d medalhas" % [feitas, ids.size() * 3]))
	ids.sort_custom(func(a, b): return Jogo.conq_pronta(a) and not Jogo.conq_pronta(b))
	for k in ids:
		var c: Dictionary = Dados.CONQUISTAS[k]; var n: int = int(Jogo.d.conq.get(k, 0)); var val := Jogo.conq_valor(k); var i := mini(n, 2); var ok := Jogo.conq_pronta(k)
		var p := UI.painel(UI.papel(UI.LIMA if ok else UI.PAPEL, 16, 5, false), 14, 9); v.add_child(p); var h := UI.hb(14); p.add_child(h)
		h.add_child(Medalha.new(n)); var x := UI.vb(3); x.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(x)
		x.add_child(UI.rot(c.nome, 27, UI.INK, UI.F_GRA)); x.add_child(UI.rot("Completa!" if n >= 3 else c.txt % c.m[i], 22, UI.INK2, UI.F_FOR))
		if n < 3: var hb := UI.hb(10); x.add_child(hb); var b := Desenhos.Barra.new(12); b.v = clampf(float(val) / c.m[i], 0, 1); b.cor = UI.OURO; hb.add_child(b); hb.add_child(UI.rot("%s/%s" % [UI.num(mini(val, c.m[i])), UI.num(c.m[i])], 21, UI.INK2, UI.F_NUM))
		if ok:
			var bt := UI.custo(UI.botao("", "lima", func(): var g := Jogo.pegar_conquista(k); if g > 0: Som.toca("perfeito"); m.toast("+%d gemas" % g, UI.CIANO); _refaz(), "", 26, 70), "gema", "+%d" % Dados.CONQ_GEMAS[n], UI.INK, 28); bt.custom_minimum_size.x = 140; h.add_child(bt)
		elif n < 3: h.add_child(UI.rot("+%d" % Dados.CONQ_GEMAS[n], 25, UI.INK2, UI.F_NUM)); h.add_child(UI.icone("gema", 34))
class Medalha extends Control:
	var n := 0
	func _init(k: int) -> void: n = k; custom_minimum_size = Vector2(76, 76); mouse_filter = MOUSE_FILTER_IGNORE; size_flags_vertical = SIZE_SHRINK_CENTER
	func _draw() -> void:
		var c := size * .5; var cor: Color = [Color("d9c5a5"), Color("e8843c"), Color("c3cde6"), Color("ffc21a")][n]
		for k in 2: draw_colored_polygon(PackedVector2Array([c + Vector2(-20 + k * 24, 10), c + Vector2(-4 + k * 24, 10), c + Vector2(4 + k * 20, 40), c + Vector2(-26 + k * 22, 40)]), UI.TINTA if n == 0 else UI.CORAL.darkened(.1 + .15 * k))
		draw_circle(c - Vector2(0, 6), 32, UI.TINTA, true, -1, true); draw_circle(c - Vector2(0, 6), 27, cor, true, -1, true); draw_circle(c - Vector2(0, 6), 21, cor.darkened(.16), true, -1, true)
		var p := PackedVector2Array()
		for i in 10: p.append(c - Vector2(0, 6) + Vector2.from_angle(-PI / 2 + i * PI / 5) * (16.0 if i % 2 == 0 else 7.5))
		draw_colored_polygon(p, UI.PAPEL if n > 0 else Color("bfa988"))

# ---------- rivais ----------
func _rivais(v: VBoxContainer) -> void:
	var p := UI.painel(UI.papel(UI.PAPEL, 18, 6, false), 16, 10); v.add_child(p)
	var t := UI.rot("Eles lembram de você. Golpes repetidos deixam o rival irritado; furioso, ele mira em você. Corrida limpa e trégua rendem respeito, e ele passa a mirar nos outros.", 23, UI.INK, UI.F_FOR); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; p.add_child(t)
	var hd := UI.hb(10); v.add_child(hd); hd.add_child(_selo("Duelos")); hd.add_child(UI.mola())
	for i in 3: hd.add_child(Fita.new(i, true, 40)); var lq := UI.sombra(UI.rot("%d/12" % Jogo.duelos_feitos(i + 1), 24, UI.TXT, UI.F_NUM), 8); lq.size_flags_vertical = SIZE_SHRINK_CENTER; hd.add_child(lq)
	var ls := Dados.RIVAIS.duplicate(); ls.sort_custom(func(a, b): return _n(a) > _n(b))
	for r in ls:
		var q: Dictionary = Jogo.d.rel.get(r.nome, {"v": 0, "d": 0, "h": 0}); var novo: bool = q.v + q.d == 0; var h: int = q.h; var nem: bool = r.nome == Jogo.d.nemesis
		var c := UI.painel(UI.papel(Color("ffd0cc") if nem else UI.PAPEL, 18, 6, false), 12, 10); v.add_child(c); var hb := UI.hb(14); c.add_child(hb)
		c.mouse_filter = MOUSE_FILTER_PASS; c.gui_input.connect(func(e): if e is InputEventMouseButton and e.button_index == 1: _clica(e, r.nome))
		hb.add_child(UI.quadro(r.foto, r.cor, 104, 16)); var x := UI.vb(0); x.size_flags_horizontal = SIZE_EXPAND_FILL; x.size_flags_vertical = SIZE_SHRINK_CENTER; hb.add_child(x)
		var hn := UI.hb(8); x.add_child(hn); hn.add_child(UI.rot(r.nome, 29, UI.INK, UI.F_GRA))
		var du: int = Jogo.d.duelos.get(r.nome, 0)
		for i in 3: if i < du: hn.add_child(Fita.new(i, true, 32))
		if Jogo.trava_duelo(r.nome) == "": hn.add_child(UI.selo("Duelo!", UI.LIMA, 19))
		if nem: hn.add_child(UI.icone("nemesis", 28, UI.CORAL.darkened(.15)))
		if novo: x.add_child(UI.rot("Vocês ainda não correram juntos", 22, UI.INK2, UI.F_FOR)); continue
		var hs := UI.hb(8); x.add_child(hs); hs.add_child(Rosto.new(h)); hs.add_child(UI.rot(Dados.humor_nome(h), 24, Dados.humor_cor(h), UI.F_FOR))
		if h <= -1 or h >= 1:
			var f := UI.rot("“%s”" % Dados.FALAS[r.nome][0 if h < 0 else 1], 21, UI.INK2, UI.F_TXT); f.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; x.add_child(f)
		if int(q.get("c", 0)) == 1: x.add_child(UI.rot("Termine na frente: +%d moedas" % Jogo.premio_conta(), 21, Color("d02a3a"), UI.F_FOR))
		var vs := UI.vb(-6); vs.size_flags_vertical = SIZE_SHRINK_CENTER; vs.custom_minimum_size.x = 120; hb.add_child(vs); vs.add_child(UI.rot("%d × %d" % [q.v, q.d], 36, Color("168a45") if q.v > q.d else (UI.INK if q.v == q.d else Color("d02a3a")), UI.F_NUM, 1)); vs.add_child(UI.rot("você × rival", 18, UI.INK2, UI.F_TXT, 1))
var _y0 := 0.0
func _clica(e: InputEventMouseButton, nome: String) -> void:
	if e.pressed: _y0 = e.global_position.y
	elif absf(e.global_position.y - _y0) < 14.0: Som.toca("clique", -6); m.popup(FichaRival.new(m, nome))
func _n(r: Dictionary) -> int:
	var q = Jogo.d.rel.get(r.nome); return (1000 if r.nome == Jogo.d.nemesis else 0) + (absi(q.h) * 100 + q.v + q.d if q else -1)
## Quem é o rival, o retrospecto e os três duelos.
class FichaRival extends Telas.Janela:
	func _init(main, nome: String) -> void:
		super(main); var r := Dados.rival(nome); var f: Array = Dados.FICHA[nome]; var q: Dictionary = Jogo.d.rel.get(nome, {"v": 0, "d": 0, "h": 0}); var pi := Dados.pista(f[0]); var es: Array = Dados.ESTILO_TXT[r.estilo]
		abrir(nome, 28)
		var h := UI.hb(18); vb.add_child(h); h.add_child(UI.quadro(r.foto, r.cor, 190, 24)); var x := UI.vb(6); x.size_flags_horizontal = SIZE_EXPAND_FILL; x.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(x)
		var hs := UI.hb(8); x.add_child(hs); hs.add_child(Rosto.new(int(q.h))); hs.add_child(UI.rot(Dados.humor_nome(int(q.h)), 27, Dados.humor_cor(int(q.h)), UI.F_FOR))
		x.add_child(UI.rot(es[0], 27, UI.INK, UI.F_FOR)); _txt(x, es[1], 22)
		var hc := UI.hb(8); x.add_child(hc); hc.add_child(UI.icone("rota", 28, UI.INK2)); hc.add_child(UI.rot("Casa: " + pi.nome, 23, UI.INK2, UI.F_FOR))
		_txt(vb, f[1], 25, UI.INK)
		# retrospecto: a barra mostra quem leva a melhor
		var t: int = int(q.v) + int(q.d); var hr := UI.hb(12); vb.add_child(hr); hr.add_child(UI.rot("Você %d" % q.v, 26, Color("168a45"), UI.F_NUM)); var ba := Desenhos.Barra.new(20); ba.v = .5 if t == 0 else float(q.v) / t; ba.cor = UI.LIMA; ba.fundo = UI.CORAL if t > 0 else ba.fundo; hr.add_child(ba); hr.add_child(UI.rot("%d %s" % [q.d, nome.split(" ")[-1] if nome.length() > 10 else nome], 26, Color("d02a3a"), UI.F_NUM))
		var nv: int = Jogo.d.duelos.get(nome, 0); var tr := Jogo.trava_duelo(nome)
		for i in 3:
			var d: Dictionary = Dados.DUELOS[i]; var feito := i < nv; var vez := i == nv; var p := UI.painel(UI.est(d.cor if feito else (Color.WHITE if vez else UI.PAPEL2), d.cor if feito else (Color.WHITE if vez else UI.PAPEL2), 14, UI.TINTA, 4 if vez else 3), 14, 8); vb.add_child(p); var hd := UI.hb(14); p.add_child(hd)
			hd.add_child(Fita.new(i, feito, 56)); var xd := UI.vb(-2); xd.size_flags_horizontal = SIZE_EXPAND_FILL; hd.add_child(xd); xd.add_child(UI.rot(d.nome, 28, UI.INK, UI.F_GRA)); xd.add_child(UI.rot(d.meta if i <= nv or Jogo.d.liga >= d.liga else "Abre em " + Dados.liga_nome(d.liga), 22, UI.INK2 if not feito else UI.INK, UI.F_FOR))
			if feito: hd.add_child(UI.icone("check", 40, UI.INK))
			else:
				var xp := UI.vb(-4); xp.size_flags_vertical = SIZE_SHRINK_CENTER; hd.add_child(xp); var hg := UI.hb(6, 2); xp.add_child(hg); hg.add_child(UI.rot("+%d" % d.gemas, 25, UI.INK, UI.F_NUM)); hg.add_child(UI.icone("gema", 28))
				if i == 1: xp.add_child(UI.rot("+ pintura", 20, UI.INK2, UI.F_FOR, 2))
		if nv == 1: vb.add_child(_amostra(Dados.pintura_rival(nome)))
		if tr == "": vb.add_child(UI.botao("DESAFIAR", "coral", func(): fechar(); (func(): m.preparar("", {"nome": nome, "nv": nv + 1})).call_deferred(), "nemesis", 36, 96)); vb.add_child(UI.rot("Duelo não tira pontos da carreira", 21, UI.INK2, UI.F_TXT, 1))
		else: vb.add_child(UI.rot(tr, 25, UI.INK2, UI.F_FOR, 1))
	func _txt(c: Control, t: String, tam: int, cor := UI.INK2) -> void:
		var l := UI.rot(t, tam, cor, UI.F_TXT); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; c.add_child(l)
	func _amostra(p: Dictionary) -> Control:
		var h := UI.hb(12); h.add_child(UI.rot("Pintura em jogo:", 23, UI.INK, UI.F_FOR)); var c := Control.new(); c.custom_minimum_size = Vector2(0, 34); c.size_flags_horizontal = SIZE_EXPAND_FILL; c.mouse_filter = MOUSE_FILTER_IGNORE; h.add_child(c)
		c.draw.connect(func():
			var w := c.size.x; c.draw_rect(Rect2(0, 0, w * .6, 34), p.c1); c.draw_rect(Rect2(w * .6, 0, w * .27, 34), p.c2); c.draw_rect(Rect2(w * .87, 0, w * .13, 34), p.c3); c.draw_rect(Rect2(0, 0, w, 34), UI.TINTA, false, 4))
		return h
## Gazeta do Grid: a semana do jogador contada como primeira página.
class Jornal extends Control:
	const SEPIA := Color("f3e6c8"); const TINTA_J := Color("2a1c33")
	var m; var ed := -1   # ed >= 0: edição antiga, da coleção
	func _init(main, e := -1) -> void: m = main; ed = e; set_anchors_preset(PRESET_FULL_RECT)
	## [manchete, linha fina], do fato mais forte para o mais comum
	static func manchete(j: Dictionary, nome: String) -> Array:
		var n: String = nome.to_upper(); var lg := Dados.liga_idx(int(j.liga1))
		if lg > Dados.liga_idx(int(j.liga0)): return ["%s CHEGA À LIGA %s!" % [n, Dados.LIGAS[lg].to_upper()], "Bairro inteiro parou para ver a subida"]
		if j.v * 2 >= j.n and j.v >= 3: return ["QUEM PARA %s?" % n, "Foram %d vitórias em %d corridas" % [j.v, j.n]]
		if j.p * 2 >= j.n: return ["PÓDIO VIROU ENDEREÇO DE %s" % n, "Subiu %d vezes em %d corridas" % [j.p, j.n]]
		if j.u >= j.n * 7: return ["%s NÃO CONHECE A PALAVRA FILA" % n, "%d ultrapassagens na semana" % j.u]
		if j.liga1 > j.liga0: return ["DEGRAU POR DEGRAU, %s SOBE" % n, "Agora em %s, e contando" % Dados.liga_nome(int(j.liga1))]
		return ["SEMANA DURA, CABEÇA ERGUIDA", "%s promete voltar com tudo" % nome]
	static func rivais(j: Dictionary) -> Array: # [freguês, pedra no sapato]
		var a := ["", ""]; var b := [0, 0]
		var ns: Array = j.riv.keys(); ns.sort()
		for r in ns: for i in 2: var s: int = int(j.riv[r][i]) - int(j.riv[r][1 - i]); if s > b[i]: b[i] = s; a[i] = r
		return a
	func _ready() -> void:
		var j: Dictionary = Jogo.d.jornal if ed < 0 else Jogo.d.gazetas[ed]; var f := ColorRect.new(); f.color = Color(.10, .06, .18, .86); f.set_anchors_preset(PRESET_FULL_RECT); add_child(f)
		var p := UI.painel(UI.papel(SEPIA, 6, 10), 28, 24); p.set_anchors_preset(PRESET_HCENTER_WIDE); p.anchor_top = .5; p.anchor_bottom = .5; p.offset_left = 26; p.offset_right = -32; p.grow_vertical = GROW_DIRECTION_BOTH; add_child(p); var v := UI.vb(12); p.add_child(v)
		v.add_child(UI.rot("GAZETA DO GRID", 62, TINTA_J, UI.F_GRA, 1)); _fio(v, 5)
		var hd := UI.hb(8); v.add_child(hd); hd.add_child(UI.rot("Edição nº %d" % (int(j.k) % 1000), 20, TINTA_J, UI.F_TXT)); hd.add_child(UI.mola()); hd.add_child(UI.rot("Fofoca, graxa e velocidade", 20, TINTA_J, UI.F_TXT)); hd.add_child(UI.mola()); hd.add_child(UI.rot("Grátis", 20, TINTA_J, UI.F_TXT)); _fio(v, 2)
		var mt := manchete(j, Jogo.d.nome); var l := UI.rot(mt[0], 50, TINTA_J, UI.F_GRA, 1); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.add_theme_constant_override("line_spacing", -16); v.add_child(l); var l2 := UI.rot(mt[1], 27, TINTA_J, UI.F_FOR, 1); l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(l2)
		# foto: a pista mais corrida, com você na frente
		var pi := "baia"; for k in Dados.PISTAS.map(func(q): return q.id): if int(j.pis.get(k, 0)) > int(j.pis.get(pi, 0)): pi = k
		var ft := Control.new(); ft.custom_minimum_size = Vector2(0, 300); ft.clip_contents = true; v.add_child(ft); var arq := "res://assets/capas/p_%s.webp" % pi; ft.draw.connect(func(): Desenhos.cobre(ft, arq); ft.draw_rect(Rect2(Vector2.ZERO, ft.size), Color(.95, .8, .5, .16)); ft.draw_rect(Rect2(Vector2(2, 2), ft.size - Vector2(4, 4)), TINTA_J, false, 5))
		var eu := UI.foto(Jogo.rosto(), 290); eu.position = Vector2(18, 20); eu.size = Vector2(290, 290); ft.add_child(eu)
		var lg := UI.selo(Dados.pista(pi).nome, UI.LIMA, 22); lg.set_anchors_preset(PRESET_BOTTOM_RIGHT); lg.grow_horizontal = GROW_DIRECTION_BEGIN; lg.grow_vertical = GROW_DIRECTION_BEGIN; lg.offset_right = -14; lg.offset_bottom = -14; ft.add_child(lg)
		var g := UI.hb(8); v.add_child(g)
		for q in [["Corridas", j.n], ["Vitórias", j.v], ["Pódios", j.p], ["Passou", j.u], ["Moedas", j.moedas]]:
			var x := UI.vb(-6); x.size_flags_horizontal = SIZE_EXPAND_FILL; g.add_child(x); x.add_child(UI.rot(UI.num(int(q[1])), 34, TINTA_J, UI.F_NUM, 1)); x.add_child(UI.rot(q[0], 20, TINTA_J, UI.F_TXT, 1))
		if j.has("rec"): var lr := UI.selo("VOLTA RECORDE  %s em %s" % [UI.tempo(j.rec[1]).replace(".", ","), Dados.pista(j.rec[0]).nome], UI.OURO, 24); lr.size_flags_horizontal = SIZE_SHRINK_CENTER; v.add_child(lr)
		_fio(v, 2); var rv := rivais(j); var hr := UI.hb(14); v.add_child(hr)
		for i in 2:
			if rv[i] == "": continue
			var h := UI.hb(10); h.size_flags_horizontal = SIZE_EXPAND_FILL; hr.add_child(h); h.add_child(UI.quadro(Dados.rival(rv[i]).foto, Dados.rival(rv[i]).cor, 92, 10)); var x := UI.vb(-4); x.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(x)
			x.add_child(UI.rot(["FREGUÊS DA SEMANA", "PEDRA NO SAPATO"][i], 19, Color("168a45") if i == 0 else Color("c02438"), UI.F_FOR)); x.add_child(UI.rot(rv[i], 28, TINTA_J, UI.F_GRA)); var t: Array = j.riv[rv[i]]; x.add_child(UI.rot("%d × %d para %s" % [t[i], t[1 - i], "você" if i == 0 else "o rival"], 21, TINTA_J, UI.F_TXT))
		var b := UI.botao("LER E GUARDAR   +%d" % Jogo.JORNAL_GEMAS, "lima", func(): Jogo.ler_jornal(); Som.toca("moeda"); queue_free(), "gema", 32, 92); v.add_child(b)
		if ed >= 0:
			b.queue_free(); var hb := UI.hb(10); v.add_child(hb); var tr := func(k: int): m.popup(Desafios.Jornal.new(m, k)); queue_free()
			var ba := UI.botao("Anterior", "escuro", tr.bind(ed + 1), "", 27, 84); ba.disabled = ed + 1 >= Jogo.d.gazetas.size()
			var bp := UI.botao("Seguinte", "escuro", tr.bind(ed - 1), "", 27, 84); bp.disabled = ed == 0
			for q in [ba, UI.botao("Fechar", "lima", queue_free, "", 27, 84), bp]: q.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(q); if q.disabled: q.modulate.a = .4
		Som.toca("jornal"); p.resized.connect(func(): p.pivot_offset = p.size * .5); p.scale = Vector2(.1, .1); p.rotation = -TAU * 1.5
		var tw := p.create_tween().set_parallel(); tw.tween_property(p, "scale", Vector2.ONE, .6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); tw.tween_property(p, "rotation", -.012, .6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	func _fio(v: Control, h: float) -> void: var c := ColorRect.new(); c.color = TINTA_J; c.custom_minimum_size.y = h; c.mouse_filter = MOUSE_FILTER_IGNORE; v.add_child(c)
	func _exit_tree() -> void: if ed < 0 and not Jogo.d.jornal.is_empty(): Jogo.ler_jornal()   # fechado pelo botão voltar: também conta como lido
## Medalha de duelo: bronze, prata ou ouro, com fita.
class Fita extends Control:
	var i: int; var on: bool
	func _init(q: int, tem: bool, t := 40.0) -> void: i = q; on = tem; custom_minimum_size = Vector2(t, t); mouse_filter = MOUSE_FILTER_IGNORE; size_flags_vertical = SIZE_SHRINK_CENTER
	func _draw() -> void:
		var t := custom_minimum_size.x; var c := Vector2(size.x * .5, size.y * .5 + t * .14); var r := t * .34; var cor: Color = Dados.DUELOS[i].cor if on else UI.PAPEL2; var b := UI.TINTA if on else Color("a797b8")
		for s in [-1, 1]: draw_colored_polygon(PackedVector2Array([c + Vector2(s * t * .06, -r * .6), c + Vector2(s * t * .34, -t * .62), c + Vector2(s * t * .12, -t * .62), c + Vector2(-s * t * .08, -r * .9)]), (UI.CORAL if s < 0 else UI.AZUL) if on else b)
		draw_circle(c, r, b, true, -1, true); draw_circle(c, r - t * .06, cor, true, -1, true); draw_arc(c, r - t * .12, -2.6, -1.2, 10, cor.lightened(.6), t * .045, true)
		if not on: return
		var p := PackedVector2Array()
		for k in 10: p.append(c + Vector2.from_angle(-PI / 2 + k * TAU / 10) * r * (.52 if k % 2 == 0 else .24))
		draw_colored_polygon(p, cor.darkened(.45))
## Carinha do humor, desenhada.
class Rosto extends Control:
	var h := 0
	func _init(k: int) -> void: h = k; custom_minimum_size = Vector2(34, 34); mouse_filter = MOUSE_FILTER_IGNORE; size_flags_vertical = SIZE_SHRINK_CENTER
	func _draw() -> void:
		var c := size * .5; var cor: Color = Color("ff5a4b") if h <= -2 else (Color("ffa63a") if h == -1 else (Color("ffe07a") if h == 0 else Color("7fe07a")))
		draw_circle(c, 17, UI.TINTA, true, -1, true); draw_circle(c, 14, cor, true, -1, true)
		for s in [-1, 1]:
			draw_circle(c + Vector2(s * 5, -2), 2.3, UI.TINTA, true, -1, true)
			if h < 0: draw_line(c + Vector2(s * 9, -9), c + Vector2(s * 3, -6), UI.TINTA, 2.5, true)
		var cv := clampf(h * 1.8, -4, 4); var p := PackedVector2Array()
		for i in 9: var x := -6.0 + i * 1.5; p.append(c + Vector2(x, 6.5 - cv * (x * x / 36.0 - .5)))
		draw_polyline(p, UI.TINTA, 2.5, true)

# ================= SEDE DA EQUIPE =================
class Sede extends Telas.Base:
	const ALT3D := 596.0
	var sel := ["pista", 0]
	func _ready() -> void:
		for r in Dados.SEDE: # começa mostrando algo que dá para construir
			for i in 5: if Jogo.trava_no(r, i) == "" and sel == ["pista", 0]: sel = [r, i]
		_m()
	func _m() -> void:
		for c in get_children(): remove_child(c); c.queue_free()
		var se: Sede3D = m.fundo
		var fd := Panel.new(); fd.set_anchors_preset(PRESET_FULL_RECT); fd.offset_top = topo + ALT3D; fd.offset_left = -6; fd.offset_right = 6; fd.offset_bottom = 60; fd.mouse_filter = MOUSE_FILTER_IGNORE
		var ef := UI.papel(Color("2c46b8"), 26, 0); ef.sombra = Vector2.ZERO; fd.add_theme_stylebox_override("panel", ef); add_child(fd)
		barra_topo(); titulo("SEDE", UI.CIANO); barra_nav(""); se.marcar(Dados.SEDE[sel[0]].nos[sel[1]][0])
		var liv := Jogo.projetos_livres()
		var ch := UI.painel(UI.papel(UI.PAPEL, 14, 4, false), 12, 5); ch.set_anchors_preset(PRESET_TOP_RIGHT); ch.grow_horizontal = GROW_DIRECTION_BEGIN; ch.offset_right = -20; ch.offset_top = topo + 92; add_child(ch); var hc := UI.hb(8); ch.add_child(hc)
		hc.add_child(UI.icone("sede", 40, UI.AZUL)); hc.add_child(UI.rot("%d ponto%s" % [liv, "" if liv == 1 else "s"], 28, UI.INK, UI.F_FOR))
		var v := UI.vb(12); v.set_anchors_preset(PRESET_FULL_RECT); v.offset_top = topo + ALT3D - 20; v.offset_left = 16; v.offset_right = -20; v.offset_bottom = -NAV_ALT - 14; add_child(v)
		var h := UI.hb(10); h.size_flags_vertical = SIZE_EXPAND_FILL; v.add_child(h)
		for r in Dados.SEDE:
			var s: Dictionary = Dados.SEDE[r]; var col := UI.vb(0); col.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(col)
			var tt := UI.selo(s.nome, s.cor, 27, UI.TINTA); tt.size_flags_horizontal = SIZE_SHRINK_CENTER; col.add_child(tt)
			var ar := Ramo.new(r, self); ar.size_flags_vertical = SIZE_EXPAND_FILL; col.add_child(ar)
		# detalhe do item escolhido
		var no: Array = Dados.SEDE[sel[0]].nos[sel[1]]; var tr := Jogo.trava_no(sel[0], sel[1]); var tem := Jogo.tem_no(no[0])
		var p := UI.painel(UI.papel(UI.PAPEL, 22, 8), 18, 14); v.add_child(p); var vp := UI.vb(6); p.add_child(vp)
		var hn := UI.hb(10); vp.add_child(hn); hn.add_child(UI.rot(no[1], 34, UI.INK, UI.F_GRA)); hn.add_child(UI.mola()); if sel[1] == 4: hn.add_child(UI.selo("Especialização", Dados.SEDE[sel[0]].cor, 20))
		var d := UI.rot(no[2], 27, UI.INK, UI.F_FOR); d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; d.custom_minimum_size.y = 40; vp.add_child(d)
		var hb := UI.hb(10); vp.add_child(hb)
		if tr == "":
			var c: int = Dados.SEDE_CUSTO[sel[1]]
			var b := UI.botao("Construir por %d ponto%s" % [c, "s" if c > 1 else ""], "lima", func(): if Jogo.construir(sel[0], sel[1]): Som.toca("fusao"); Som.vibra(90); m.toast("%s construído!" % no[1], UI.LIMA); m.fundo.atualizar(); _m(), "sede", 28, 84); b.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(b)
		else:
			var l := UI.rot(tr, 26, Color("168a45") if tem else UI.INK2, UI.F_FOR); l.custom_minimum_size.y = 84; l.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(l)
		if not Jogo.d.sede.is_empty():
			hb.add_child(UI.custo(UI.botao("Refazer", "escuro", _refazer, "", 24, 84), "gema", str(Dados.SEDE_REFAZ), UI.INK, 26))
		vp.add_child(UI.rot("Ganhe 1 ponto a cada degrau da carreira", 21, UI.INK2, UI.F_TXT, 1))
	func _refazer() -> void:
		var j := Telas.Janela.new(m); m.popup(j); j.abrir("Refazer a sede?", 50)
		var t := UI.rot("Todos os pontos voltam para você escolher de novo.", 28, UI.INK, UI.F_FOR); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; j.vb.add_child(t)
		j.vb.add_child(UI.custo(UI.botao("Refazer", "coral", func():
			if Jogo.refazer_sede(): Som.toca("rebobina", -6); m.toast("Pontos devolvidos", UI.CIANO); j.fechar(); m.fundo.atualizar(); _m()
			else: Som.toca("erro", -6); m.toast("Gemas insuficientes", UI.CORAL), "", 30, 88), "gema", str(Dados.SEDE_REFAZ), UI.TXT))
	## Uma coluna da árvore: itens ligados por uma linha, de cima para baixo.
	class Ramo extends Control:
		var r: String; var t
		func _init(ramo: String, tela) -> void: r = ramo; t = tela; mouse_filter = MOUSE_FILTER_IGNORE; resized.connect(_m)
		func _y(i: int) -> float: return 12.0 + (size.y - 14.0) / 5.0 * i
		func _m() -> void:
			for c in get_children(): remove_child(c); c.queue_free()
			var s: Dictionary = Dados.SEDE[r]; var alt := (size.y - 14.0) / 5.0 - 11.0
			for i in 5:
				var tem := Jogo.tem_no(s.nos[i][0]); var tr := Jogo.trava_no(r, i); var on: bool = t.sel == [r, i]
				var b := Button.new(); b.position = Vector2(4, _y(i)); b.size = Vector2(size.x - 8, alt); add_child(b)
				var cor: Color = s.cor if tem else (UI.PAPEL if tr == "" else Color("8e9be0"))
				for k in ["normal", "hover", "pressed"]:
					var e := UI.est(cor, cor, 18, UI.TINTA, 5)
					if on: e.brilho = UI.LIMA; e.brilho_t = 12
					b.add_theme_stylebox_override(k, e)
				b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
				var v := UI.vb(2); v.set_anchors_preset(PRESET_FULL_RECT); v.offset_left = 4; v.offset_right = -4; v.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_child(v)
				if alt > 84: v.add_child(UI.icone(Dados.SEDE_ICONE[s.nos[i][0]], 40, UI.TINTA if tem or tr == "" else Color("4a55a8")))
				var l := UI.rot(s.nos[i][1], 22, UI.INK, UI.F_FOR, 1); l.clip_text = true; v.add_child(l)
				if not tem and alt > 116: v.add_child(UI.rot("%d ponto%s" % [Dados.SEDE_CUSTO[i], "s" if Dados.SEDE_CUSTO[i] > 1 else ""], 19, UI.INK if tr != "" else UI.INK2, UI.F_FOR, 1))
				if tem or tr != "": var mk := UI.icone("check" if tem else "cadeado", 24, UI.TINTA if tem else Color("4a55a8")); mk.set_anchors_preset(PRESET_TOP_RIGHT); mk.offset_left = -34; mk.offset_right = -10; mk.offset_top = 9; mk.offset_bottom = 33; b.add_child(mk)
				b.pressed.connect(func(): Som.toca("clique", -6); t.sel = [r, i]; t._m())
			queue_redraw()
		func _draw() -> void:
			var s: Dictionary = Dados.SEDE[r]
			for i in 4:
				var x := size.x * .5; var a := _y(i) + 30; var b := _y(i + 1) + 10
				draw_line(Vector2(x, a), Vector2(x, b), UI.TINTA, 18); draw_line(Vector2(x, a), Vector2(x, b), s.cor if Jogo.tem_no(s.nos[i][0]) else Color("8e9be0"), 9)
