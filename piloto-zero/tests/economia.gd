extends Node
## Simula carreiras inteiras com as regras reais do Jogo e a tabela de colocações medida em medir.tscn.
## uso: economia.tscn -- [carreiras por perfil]
const T := {"auto": [[2, 4, 4, 8, 4, 8, 8, 21], [7, 9, 5, 12, 5, 7, 8, 7], [17, 11, 7, 8, 9, 4, 3, 1]],
	"boa": [[11, 9, 9, 6, 8, 3, 9, 5], [24, 10, 7, 6, 7, 1, 3, 2], [32, 13, 4, 4, 2, 1, 2, 2]]}
var ganhos := true   # falso = como era antes das tarefas do dia e da sede
var R := RandomNumberGenerator.new()
func pos(ratio: float, hab: float) -> int:
	var x := clampf(log(ratio) / log(1.4) + 1.0, -0.3, 2.3); var i := clampi(int(floorf(x)), 0, 1); var f := x - i
	var p := []; var s := 0.0
	for k in 8:
		var a: float = lerpf(float(T.auto[i][k]), float(T.auto[i + 1][k]), f); var b: float = lerpf(float(T.boa[i][k]), float(T.boa[i + 1][k]), f)
		p.append(maxf(.2, lerpf(a, b, hab))); s += p[k]
	var r := R.randf() * s
	for k in 8:
		r -= p[k]
		if r <= 0: return k + 1
	return 8
func carreira(hab: float, ads: bool, c: Corrida) -> Dictionary:
	Jogo.d = Jogo.novo(); for i in 3: Jogo._nova_missao()
	var marco := {}; var por := {}; var g1 := {}; var gt := {}; var cheio := {}; var rl := {}; var refs := 0; var n := 0; var rel := []; var gasto := 0; var vit := 0
	while Jogo.d.liga < 25 and n < 900:
		n += 1; var ratio := Jogo.nota() / Dados.forca_rivais(Jogo.d.liga); if n % 10 == 0: rel.append(ratio)
		var li := Dados.liga_idx(Jogo.d.liga); if not por.has(li): por[li] = []
		por[li].append(ratio); var te := Dados.fusao_teto(Jogo.d.liga)   # 1ª peça no limite da liga e carro inteiro nele
		if not g1.has(li) and Jogo.d.equip.values().any(func(x): return x.g >= te): g1[li] = por[li].size()
		if not gt.has(li) and Jogo.d.equip.size() == 5 and Jogo.d.equip.values().all(func(x): return x.g >= te): gt[li] = por[li].size()
		var q := pos(ratio, hab); if q == 1: vit += 1
		var ch: String = Dados.LIGA_INFO[Dados.liga_idx(Jogo.d.liga)].chefe if Jogo.d.final else ""
		if n % 12 == 1: # dia novo a cada 12 corridas: presente, tarefas, conquistas e obras na sede
			Jogo.dia_teste = Time.get_date_string_from_unix_time(1767225600 + 86400 * (n / 12)); Jogo.virar_dia(); if ganhos: Jogo.pegar_presente()
		c.chefe = ch; c.largada_boa = R.randf() < .4; c.eu.colocacao = q; c.ultrapassagens = 5; var k := 1; c.ordem.clear()
		for o in c.carros:
			if o == c.eu: continue
			if k == q: k += 1
			o.colocacao = k; k += 1
		c.ordem = c.carros.duplicate(); c.ordem.sort_custom(func(a, b): return a.colocacao < b.colocacao)
		if ch != "":
			var tem := false
			for o in c.carros: if o.nome == ch: tem = true
			if not tem: (c.carros[1] if c.carros[1] != c.eu else c.carros[2]).nome = ch
		var ant: int = Jogo.d.liga; var r := Jogo.concluir_corrida(c)
		if ads: Jogo.ganhar(r.total)
		if ganhos:
			for i in 3: Jogo.pegar_diaria(i)
			Jogo.abrir_bau()
			for q2 in Dados.CONQUISTAS: Jogo.pegar_conquista(q2)
			for i in 5: for ra in Dados.SEDE: if Jogo.trava_no(ra, i) == "": Jogo.construir(ra, i)
			if n % 10 == 5 and int(n / 10) < 36: # um duelo a cada 10 corridas, com chance pela habilidade: gasta a corrida e não rende pontos
				var al: Array = Dados.RIVAIS.filter(func(x): Jogo.rel(x.nome); return Jogo.trava_duelo(x.nome) == "")
				if not al.is_empty():
					n += 1; var rv: String = al.pick_random().nome; var nv: int = Jogo.d.duelos.get(rv, 0)
					if R.randf() < [.5, .3, .2][nv] + hab * .25: Jogo.d.duelos[rv] = nv + 1; Jogo.d.gemas += Dados.DUELOS[nv].gemas
			var vi := Jogo.ver_vitrine()   # compra a peça da vitrine que mais melhora o carro
			for i in 3:
				var pc: Dictionary = vi.p[i]
				if not vi.ok[i] and pc.v > (Jogo.d.equip[pc.slot].v if Jogo.d.equip.has(pc.slot) else 0) * 1.1 and Jogo.d.gemas >= Dados.VITRINE[i][1]: Jogo.comprar_vitrine(i)
			while Jogo.d.gemas >= 130 and Jogo.d.inv.size() < Jogo.d.vagas - 3: # gemas viram caixa roxa
				Jogo.d.gemas -= 130; for i in 3: Jogo.d.inv.append(Jogo.nova_peca(maxi(1, Dados.peca_teto(Jogo.d.liga) - randi() % 2)))
		for l in range(ant + 1, Jogo.d.liga + 1): if l % 5 == 0: marco[l] = n
		for i in 3: Jogo.coletar_missao(i)
		for l in range(1, Jogo.passe_nivel() + 1): Jogo.pegar_passe(l)
		if Jogo.d.proposta: Jogo.assinar(Jogo.propostas()[-1] if randf() < .7 else Jogo.propostas()[0])
		if n % 6 == 0: Jogo.d.cofre_t = 0.0; Jogo.d.moedas += mini(Jogo.cofre(), int(Jogo.renda_min() * 60 * 5))  # volta ao jogo a cada ~6 corridas, 5 h depois
		# gasta como uma pessoa razoável: piloto de vez em quando, resto em peças
		if Jogo.d.fichas > 0: Jogo.sortear_pilotos(1, true)
		if n % 12 == 0 and Jogo.d.moedas > 800: Jogo.sortear_pilotos(1)
		for id in Jogo.d.pilotos.keys(): if Jogo.pode_estrela(id) and Jogo.d.moedas > 1500: Jogo.dar_estrela(id)
		var melhor: String = Jogo.d.piloto
		for id in Jogo.d.pilotos: if Dados.pil_ritmo(id, Jogo.d.pilotos[id].e) > Dados.pil_ritmo(melhor, Jogo.d.pilotos[melhor].e): melhor = id
		Jogo.d.piloto = melhor
		while Jogo.d.moedas >= Jogo.custo_sorteio():
			Jogo.equipar_melhores()
			if Jogo.d.inv.size() > 8: _funde(); Jogo.equipar_melhores()
			if Jogo.d.inv.size() > 16: for p in Jogo.d.inv.duplicate(): if p.g <= Dados.peca_teto(Jogo.d.liga) - 2: Jogo.vender(p)
			if Jogo.d.inv.size() >= 20: Jogo.vender(Jogo.d.inv[-1])
			refs += Jogo.reforcar_tudo()
			if Jogo.d.moedas < Jogo.custo_sorteio(): break
			var a: int = Jogo.d.moedas; Jogo.sortear(1); gasto += 1
			if Jogo.d.moedas >= a: break
		_funde(); Jogo.equipar_melhores(); refs += Jogo.reforcar_tudo(); rl[li] = refs; var sr := 0; for x in Jogo.d.equip.values(): sr += Jogo.ref_nivel(x) if x.g >= te else 0
		if sr >= 25 and not cheio.has(li): cheio[li] = por[li].size()
	return {"cheio": cheio, "rl": rl, "por": por, "g1": g1, "gt": gt, "n": n, "m": marco, "rel": rel, "sort": gasto, "v": float(vit) / n, "sobra": Jogo.d.moedas}
func _funde() -> void:
	while Jogo.pode_fundir():
		var p: Array = Jogo.pares()[0]; Jogo.fundir(p[0], p[1], Jogo.projetos(p[0], p[1])[randi() % 3])
func _ready() -> void:
	Jogo.sem_salvar = true; R.seed = 7; seed(7)
	var a := OS.get_cmdline_user_args(); var N := int(a[0]) if a.size() > 0 else 6
	ganhos = not (a.size() > 2 and a[2] == "sem")
	Jogo.d = Jogo.novo(); var c := Corrida.new(Pista.new(Dados.PISTAS[0]), Jogo.dados_piloto(), 0, 3)
	var so := int(a[1]) if a.size() > 1 else -1; var i_ := -1
	for q in [["automatico", 0.0, false], ["medio", .5, false], ["bom", 1.0, false], ["medio+anuncio", .5, true], ["bom+anuncio", 1.0, true]]:
		i_ += 1
		if so >= 0 and so != i_: continue
		var ns := []; var ms := {5: 0, 10: 0, 15: 0, 20: 0, 25: 0}; var v := 0.0; var rel := []; var lg := []; for k in 5: lg.append([0.0, [], [], 0, [], 0.0])
		for i in N:
			var r := carreira(q[1], q[2], c); ns.append(r.n); v += r.v / N; rel = r.rel
			for k in 5:
				if r.por.has(k): for x in r.por[k]: lg[k][0] += x; lg[k][3] += 1
				if r.g1.has(k): lg[k][1].append(r.g1[k])
				if r.cheio.has(k): lg[k][4].append(r.cheio[k])
				if r.rl.has(k): lg[k][5] += (r.rl[k] - r.rl.get(k - 1, 0)) / float(N)
				if r.gt.has(k): lg[k][2].append(r.gt[k])
			for l in r.m: ms[l] += r.m[l] / float(N)
		ns.sort(); print("%-14s mediana %d  (%d a %d)  vitórias %d%%  ligas em %s" % [q[0], ns[N / 2], ns[0], ns[-1], v * 100, ms.values().map(func(x): return roundi(x))]); print("   carro/rivais: ", rel.slice(0, 40, 3).map(func(x): return snappedf(x, .01)))
		for k in 5: for z in [1, 2, 4]: lg[k][z].sort()
		var me := func(l: Array) -> String: return "%s (%d/%d)" % [l[l.size() / 2] if l else "-", l.size(), N]
		for k in 5: print("   liga %d: carro/rivais %.2f · corridas %.0f · grau no limite %s · tudo +5 %s · reforços %.0f" % [k, lg[k][0] / maxi(1, lg[k][3]), lg[k][3] / float(N), me.call(lg[k][2]), me.call(lg[k][4]), lg[k][5]])
	get_tree().quit()
