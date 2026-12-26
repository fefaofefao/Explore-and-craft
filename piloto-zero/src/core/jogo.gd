extends Node
## Estado salvo do jogador e regras da garagem, liga, passe e missões.

signal mudou

const ARQ := "user://piloto_zero.json"
var d := {}
var sem_salvar := false   # usado pelos testes e capturas

func _ready() -> void:
	carregar()

func novo() -> Dictionary:
	return {
		"v": 1, "nome": "Piloto Zero", "moedas": 300, "gemas": 50,
		"equip": {}, "inv": [], "dep": [], "vagas": 20, "uid": 1,
		"sort_nv": 1, "sort_xp": 0,
		"liga": 0, "pontos": 0, "corridas": 0, "vitorias": 0, "podios": 0,
		"pintura": "equipe", "pinturas": ["equipe", "zero"],
		"passe_xp": 0, "passe_pego": [],
		"missoes": [], "nemesis": "", "rixa": {}, "ultimo": 0.0,
		"som": true, "musica": true, "vibra": true, "vel2": false, "auto": false, "qualidade": 1,
		"tutorial": false, "composto": "duro", "acerto": "meio", "cofre_t": Time.get_unix_time_from_system(), "recordes": {},
		"pilotos": {"zero": {"e": 1, "c": 0}}, "piloto": "zero", "garantia": 0, "fichas": 1,
		"equipe": "pai", "contrato": {"r": 0, "ok": 0, "aum": 0}, "proposta": false,
		"final": false, "visto": [], "videos": 0, "videos_dia": "", "rota_vista": 0,
	}

func carregar() -> void:
	d = novo()
	for arq in [ARQ, ARQ + ".bak"]:
		if FileAccess.file_exists(arq):
			var j = JSON.parse_string(FileAccess.get_file_as_string(arq))
			if j is Dictionary and j.has("moedas"):
				for k in j:
					if d.has(k): d[k] = _tipo(d[k], j[k])
				break
	for lista in [d.inv, d.dep, d.equip.values()]:
		for p in lista:
			p.g = int(p.g); p.uid = int(p.uid); p.v = int(p.v)
	# salvos antigos: as peças ainda não tinham marca
	for lista in [d.inv, d.dep, d.equip.values()]:
		for p in lista:
			if not Dados.MARCAS.has(p.get("mk", "")): p["mk"] = Dados.MARCAS.keys()[(p.uid * 7 + p.g) % 4]
	# salvos da versão 1.0: ganham a pintura da equipe e os campos novos
	if not "equipe" in d.pinturas: d.pinturas.push_front("equipe")
	for k in d.pilotos: d.pilotos[k].e = int(d.pilotos[k].e); d.pilotos[k].c = int(d.pilotos[k].c)
	for k in d.contrato: d.contrato[k] = int(d.contrato[k])
	if not Dados.EQUIPES.has(d.equipe): d.equipe = "pai"
	if not d.pilotos.has(d.piloto): d.piloto = "zero"
	if d.equip.is_empty():
		for s in Dados.SLOTS:
			if s != "asa_d":
				d.equip[s] = nova_peca(1, s)
	while d.missoes.size() < 3: _nova_missao()

func _tipo(modelo, v):
	if modelo is int and v is float: return int(v)
	return v

func salvar() -> void:
	if sem_salvar: return
	d.ultimo = Time.get_unix_time_from_system()
	# grava em arquivo novo e troca: uma queda no meio não perde o progresso
	var f := FileAccess.open(ARQ + ".tmp", FileAccess.WRITE)
	if f == null: return
	f.store_string(JSON.stringify(d))
	f.close()
	if FileAccess.file_exists(ARQ):
		DirAccess.rename_absolute(ARQ, ARQ + ".bak")
	DirAccess.rename_absolute(ARQ + ".tmp", ARQ)

func _notification(q: int) -> void:
	if q == NOTIFICATION_APPLICATION_PAUSED or q == NOTIFICATION_WM_CLOSE_REQUEST:
		if not d.is_empty(): salvar()

func ganhar(moedas: int, gemas := 0) -> void:
	d.moedas += moedas
	d.gemas += gemas
	mudou.emit()

func pagar(tipo: String, qtd: int) -> bool:
	if d[tipo] < qtd: return false
	d[tipo] -= qtd
	mudou.emit()
	return true

# ---------- cofre do patrocinador (renda parada) ----------
func renda_min() -> float:
	return 0.8 + d.liga * 0.12
func cofre_max() -> int:
	return int(renda_min() * 60 * 8)
func cofre() -> int:
	var min_pass: float = maxf(0.0, Time.get_unix_time_from_system() - float(d.cofre_t)) / 60.0
	return mini(cofre_max(), int(min_pass * renda_min()))
func coletar_cofre() -> int:
	var q := cofre()
	if q > 0:
		d.cofre_t = Time.get_unix_time_from_system()
		ganhar(q)
		salvar()
	return q

# ---------- peças ----------
func nova_peca(g: int, slot := "") -> Dictionary:
	if slot == "": slot = Dados.SLOTS.pick_random()
	var base: float = Dados.GRAU_VALOR[g]
	var p := {"uid": d.uid, "slot": slot, "g": g, "v": maxi(1, roundi(base * randf_range(0.88, 1.16))), "tal": "", "mk": Dados.MARCAS.keys().pick_random()}
	d.uid += 1
	if g >= 3 and randf() < 0.35 + g * 0.06:
		p.tal = Dados.TALENTOS.keys().pick_random()
	return p

## Notas do carro já com o ritmo do piloto escolhido.
func atributos() -> Dictionary:
	var a := {}
	for s in Dados.SLOTS:
		a[s] = (d.equip[s].v if d.equip.has(s) else 0) * bonus_piloto()
	return a

func bonus_piloto() -> float:
	var e: int = d.pilotos[d.piloto].e; var p: Dictionary = Dados.PILOTOS[d.piloto]
	return 1.0 + (Dados.pil_ritmo(d.piloto, e) + (p.v[e - 1] if p.hab == "equilibrio" else 0.0)) / 100.0

func nota() -> float:
	var t := 0.0
	for s in Dados.SLOTS: t += atributos()[s]
	return t / 5.0

func grau_medio() -> float:
	var t := 0.0
	for s in d.equip: t += d.equip[s].g
	return t / 5.0

func talentos() -> Dictionary:
	var t := {}
	for s in d.equip:
		var k: String = d.equip[s].tal
		if k != "": t[k] = int(t.get(k, 0)) + 1
	var pk: String = Dados.EQUIPES[d.equipe].perk
	if pk != "": t[pk] = int(t.get(pk, 0)) + 1
	return t

## Quantas peças de cada marca estão no carro.
func marcas() -> Dictionary:
	var c := {}
	for s in d.equip: c[d.equip[s].mk] = int(c.get(d.equip[s].mk, 0)) + 1
	return c

func inv_cheio() -> bool:
	return d.inv.size() >= d.vagas

func custo_vagas() -> int:
	return 50 + (d.vagas - 20) * 10

func mais_vagas() -> bool:
	if d.vagas >= 40 or not pagar("gemas", custo_vagas()): return false
	d.vagas += 5
	salvar()
	return true

func sort_nivel() -> int:
	return mini(d.sort_nv, Dados.sorteio_max(d.liga))

func sortear(qtd := 1) -> Array:
	var saida := []
	for i in qtd:
		if inv_cheio() or not pagar("moedas", Dados.custo_sorteio(d.liga)): break
		var pr := Dados.probabilidades(sort_nivel(), Dados.peca_teto(d.liga))
		var r := randf() * 100.0
		var g := 1
		for k in pr.size():
			r -= pr[k]
			if r <= 0.0: g = k + 1; break
		var p := nova_peca(g)
		d.inv.append(p)
		saida.append(p)
		if d.sort_nv < Dados.sorteio_max(d.liga): d.sort_xp += 1
		if d.sort_xp >= Dados.sorteios_para_nivel(d.sort_nv):
			d.sort_xp = 0
			d.sort_nv += 1
	if saida.size() > 0:
		progresso("sorteios", saida.size())
		_arrumar()
		salvar()
	return saida

func _arrumar() -> void:
	d.inv.sort_custom(func(a, b): return a.g > b.g or (a.g == b.g and a.v > b.v))
	mudou.emit()

func equipar(p: Dictionary) -> void:
	d.inv.erase(p)
	d.dep.erase(p)
	if d.equip.has(p.slot): d.inv.append(d.equip[p.slot])
	d.equip[p.slot] = p
	_arrumar()
	salvar()

func equipar_melhores() -> int:
	var n := 0
	for s in Dados.SLOTS:
		var m = null
		for p in d.inv:
			if p.slot == s and (m == null or p.v > m.v): m = p
		if m != null and (not d.equip.has(s) or m.v > d.equip[s].v):
			equipar(m)
			n += 1
	return n

func valor_venda(p: Dictionary) -> int:
	return int(6 * pow(1.5, p.g - 1))

func vender(p: Dictionary) -> void:
	d.inv.erase(p)
	d.dep.erase(p)
	ganhar(valor_venda(p))
	salvar()

func guardar(p: Dictionary) -> bool:
	if p in d.inv:
		if d.dep.size() >= 10: return false
		d.inv.erase(p); d.dep.append(p)
	else:
		if inv_cheio(): return false
		d.dep.erase(p); d.inv.append(p)
	_arrumar()
	salvar()
	return true

# ---------- fusão: 2 peças do mesmo tipo e grau viram 1 do grau seguinte ----------
func equipada(p: Dictionary) -> bool:
	return d.equip.has(p.slot) and d.equip[p.slot].uid == p.uid

## Peças que combinam com p. A que está no carro também vale.
func parceiras(p: Dictionary) -> Array:
	var o := []
	if d.equip.has(p.slot) and d.equip[p.slot].g == p.g and not equipada(p): o.append(d.equip[p.slot])
	for q in d.inv:
		if q.slot == p.slot and q.g == p.g and q.uid != p.uid: o.append(q)
	return o

func no_teto(p: Dictionary) -> bool:
	return p.g >= Dados.fusao_teto(d.liga)

## Todos os pares possíveis, do maior grau para o menor. Os travados pela liga vêm no fim.
func pares() -> Array:
	var grupos := {}
	for p in d.equip.values() + d.inv:
		var k := "%s%d" % [p.slot, p.g]
		if not grupos.has(k): grupos[k] = []
		grupos[k].append(p)
	var o := []
	for k in grupos:
		var l: Array = grupos[k]
		for i in range(0, l.size() - 1, 2): o.append([l[i], l[i + 1]])
	o.sort_custom(func(a, b): return a[0].g > b[0].g if no_teto(a[0]) == no_teto(b[0]) else not no_teto(a[0]))
	return o

func pode_fundir() -> bool:
	var ps := pares()
	return not ps.is_empty() and not no_teto(ps[0][0])

## Os 3 projetos oferecidos para um par. Saem sempre iguais para as mesmas peças: fechar e abrir não muda.
func projetos(a: Dictionary, b: Dictionary) -> Array:
	var r := RandomNumberGenerator.new(); r.seed = hash([mini(a.uid, b.uid), maxi(a.uid, b.uid), a.g])
	var g: int = a.g + 1; var base: float = Dados.GRAU_VALOR[g]; var minimo: int = maxi(a.v, b.v) + 1
	var forte: Dictionary = a if a.v >= b.v else b
	var com_tal: Dictionary = forte if forte.tal != "" else (a if a.tal != "" else b)
	var ms := Dados.MARCAS.keys(); var ts := Dados.TALENTOS.keys()
	var outras := ms.filter(func(k): return k != a.mk and k != b.mk)
	var novos := ts.filter(func(k): return k != a.tal and k != b.tal)
	var tal_novo: String = novos[r.randi() % novos.size()] if g >= 3 else ""
	return [
		{"id": "forca", "nome": "Força bruta", "desc": "A nota mais alta, sem talento", "v": maxi(minimo, roundi(base * r.randf_range(1.12, 1.2))), "tal": "", "mk": ms[r.randi() % 4]},
		{"id": "heranca", "nome": "Herança", "desc": "Mantém marca e talento", "v": maxi(minimo, roundi(base * r.randf_range(0.98, 1.06))), "tal": com_tal.tal, "mk": com_tal.mk if com_tal.tal != "" else forte.mk},
		{"id": "prototipo", "nome": "Protótipo", "desc": "Marca nova" + (" e talento novo" if tal_novo != "" else ""), "v": maxi(minimo, roundi(base * r.randf_range(0.9, 0.98))), "tal": tal_novo, "mk": outras[r.randi() % outras.size()]},
	]

func fundir(a: Dictionary, b: Dictionary, pj: Dictionary) -> Dictionary:
	if a.uid == b.uid or a.slot != b.slot or a.g != b.g or no_teto(a): return {}
	var no_carro := equipada(a) or equipada(b)
	var nova := {"uid": d.uid, "slot": a.slot, "g": a.g + 1, "v": pj.v, "tal": pj.tal, "mk": pj.mk}
	d.uid += 1
	d.inv.erase(a); d.inv.erase(b)
	if no_carro: d.equip[a.slot] = nova
	else: d.inv.append(nova)
	_arrumar(); salvar()
	return nova

## Atalho para as sobras: junta sozinho o que está abaixo da peça do carro, sem gastar nada que importa.
func par_sobra() -> Array:
	for p in pares():
		var a: Dictionary = p[0]; var b: Dictionary = p[1]
		if no_teto(a) or equipada(a) or equipada(b) or not d.equip.has(a.slot): continue
		if a.g < d.equip[a.slot].g and maxi(a.v, b.v) < d.equip[a.slot].v: return p
	return []
func fundir_sobras() -> Array:
	var feitas := []
	while true:
		var p := par_sobra()
		if p.is_empty(): break
		feitas.append(fundir(p[0], p[1], projetos(p[0], p[1])[0]))
	return feitas.filter(func(p): return p in d.inv)

# ---------- corrida ----------
func dados_piloto() -> Dictionary:
	var pt := pintura()
	var p: Dictionary = Dados.PILOTOS[d.piloto]
	return {"nome": d.nome, "cor": pt.c1, "cor2": pt.c2, "attr": atributos(), "talentos": talentos(), "marcas": marcas(), "nemesis": d.nemesis,
		"hab": p.hab, "hv": p.v[d.pilotos[d.piloto].e - 1], "chefe": Dados.LIGA_INFO[Dados.liga_idx(d.liga)].chefe if d.final else ""}

func pintura() -> Dictionary:
	if d.pintura != "equipe": return Dados.pintura(d.pintura)
	return Dados.pintura_equipe(d.equipe)

func concluir_corrida(c: Corrida) -> Dictionary:
	var pos := c.eu.colocacao
	var antes := {"liga": d.liga, "pontos": d.pontos}
	var moedas := int(Dados.MOEDAS_POS[pos - 1] * (1.0 + 0.10 * d.liga))
	if talentos().has("patrocinio"): moedas = int(moedas * (1.0 + 0.15 * talentos().patrocinio))
	var bonus := c.ultrapassagens * 3
	var venceu_nem := false
	if c.nemesis != "":
		for o in c.carros:
			if o.nome == c.nemesis and o.colocacao > pos: venceu_nem = true
	var extra_nem: int = 40 + d.liga * 4 if venceu_nem else 0
	var gemas := 5 if pos == 1 else (2 if pos <= 3 else 0)
	d.corridas += 1
	if pos == 1: d.vitorias += 1
	if pos <= 3: d.podios += 1; progresso("podios")
	progresso("corridas")
	progresso("passar", c.ultrapassagens)
	progresso("fusoes", c.fusoes_feitas)
	progresso("radio", c.radios_resp)
	progresso("box", c.box_perfeito)
	if venceu_nem: progresso("nemesis")
	# contrato com a equipe
	var eq: Dictionary = Dados.EQUIPES[d.equipe]
	var salario := salario_atual(); var meta_ok: bool = eq.meta > 0 and pos <= eq.meta
	var bonus_eq: int = eq.bonus if meta_ok else 0
	if d.equipe != "pai":
		d.contrato.r -= 1
		if meta_ok: d.contrato.ok += 1
		if d.contrato.r <= 0: d.proposta = true
	# carreira
	var era_final: bool = d.final; var final_ok := false
	var pts: int = Dados.PONTOS_POS[pos - 1]
	var degraus := []
	if era_final:
		for o in c.carros:
			if o.nome == c.chefe and o.colocacao > pos: final_ok = true
		if pos == 1: final_ok = true
		pts = 0
		if final_ok: d.final = false; d.pontos = 0; degraus.append(_sobe())
		else: d.final = false; d.pontos = 30; pts = -10
	else:
		if d.liga < 5: pts = maxi(0, pts)     # no Bronze ninguém cai
		d.pontos = maxi(0, d.pontos + pts)
		while d.pontos >= Dados.PONTOS_DIV:
			if Dados.tem_final(d.liga): d.pontos = Dados.PONTOS_DIV; d.final = true; break
			d.pontos -= Dados.PONTOS_DIV
			degraus.append(_sobe())
	var subiu := not degraus.is_empty()
	if d.liga >= 2 and d.equipe == "pai" and not "proposta" in d.visto: d.proposta = true
	# rixa: quem chega logo à frente vira candidato a Nêmesis
	if pos > 1:
		var o := c.ordem[pos - 2]
		d.rixa[o.nome] = int(d.rixa.get(o.nome, 0)) + 1
		if d.rixa[o.nome] >= 2 and (d.nemesis == "" or d.rixa[o.nome] > int(d.rixa.get(d.nemesis, 0))):
			d.nemesis = o.nome
	if venceu_nem:
		d.rixa[c.nemesis] = maxi(0, int(d.rixa.get(c.nemesis, 0)) - 1)
		if d.rixa[c.nemesis] == 0: d.nemesis = ""
	var recorde := false
	var id: String = c.pista.info.id
	if c.melhor_volta > 0 and (not d.recordes.has(id) or c.melhor_volta < d.recordes[id]):
		recorde = d.recordes.has(id)
		d.recordes[id] = c.melhor_volta
	var xp: int = [40, 34, 30, 25, 22, 20, 18, 16][pos - 1]
	d.passe_xp += xp
	var total := moedas + bonus + extra_nem + c.moedas_extra + salario + bonus_eq
	ganhar(total, gemas)
	salvar()
	return {"pos": pos, "moedas": moedas, "bonus": bonus, "nem": extra_nem, "nem_nome": c.nemesis, "aposta": c.moedas_extra, "gemas": gemas, "pts": pts,
		"antes": antes, "subiu": subiu, "degraus": degraus, "salario": salario, "bonus_eq": bonus_eq, "meta_ok": meta_ok, "total": total,
		"era_final": era_final, "final_ok": final_ok, "abriu_final": d.final and not era_final, "chefe": c.chefe, "xp": xp, "recorde": recorde, "volta": c.melhor_volta, "ultra": c.ultrapassagens}

## Sobe um degrau da carreira e entrega o prêmio.
func _sobe() -> Dictionary:
	d.liga += 1
	var p := Dados.premio_liga(d.liga)
	d.moedas += p.moedas; d.gemas += p.gemas; d.fichas += p.ficha
	p["n"] = d.liga
	if p.peca > 0:
		var x := nova_peca(p.peca)
		d.inv.append(x); p["item"] = x; _arrumar()
	d.pilotos.zero.c += 1
	return p

# ---------- equipe ----------
func salario_atual() -> int:
	return roundi(Dados.EQUIPES[d.equipe].sal * (1.0 + 0.15 * d.contrato.aum))

## Equipes que oferecem contrato agora: as da sua liga, e a atual se gostou de você.
func propostas() -> Array:
	var li := 0
	for k in Dados.EQUIPES:
		var l: int = Dados.EQUIPES[k].liga
		if l <= d.liga: li = maxi(li, l)
	var o := Dados.EQUIPES.keys().filter(func(k): return Dados.EQUIPES[k].liga == li and k != "pai" and k != d.equipe)
	if d.equipe != "pai": o.push_front(d.equipe)
	return o
func renovacao_aumento() -> int:
	return mini(4, d.contrato.aum + (1 if d.contrato.ok >= 5 else 0))
func assinar(id: String) -> void:
	var aum := renovacao_aumento() if id == d.equipe else 0
	d.equipe = id; d.contrato = {"r": Dados.CONTRATO, "ok": 0, "aum": aum}
	d.proposta = false
	if not "proposta" in d.visto: d.visto.append("proposta")
	d.pintura = "equipe"
	mudou.emit(); salvar()

# ---------- pilotos ----------
func sortear_pilotos(n: int, com_ficha := false) -> Array:
	var o := []
	if com_ficha:
		if d.fichas < n: return o
		d.fichas -= n
	elif not pagar("moedas", Dados.PIL_CUSTO * n - (Dados.PIL_CUSTO if n >= 10 else 0)): return o
	for i in n:
		d.garantia += 1
		var r := randf() * 100.0; var rar := 0
		for k in 4:
			r -= Dados.PIL_CHANCE[k]
			if r <= 0.0: rar = k; break
		if d.garantia >= Dados.PIL_GARANTIA: rar = maxi(rar, 2)
		if rar >= 2: d.garantia = 0
		var ids := Dados.PILOTOS.keys().filter(func(k): return k != "zero" and Dados.PILOTOS[k].rar == rar)
		var id: String = ids.pick_random()
		var novo_p: bool = not d.pilotos.has(id); var troco := 0
		if novo_p: d.pilotos[id] = {"e": 1, "c": 0}
		elif d.pilotos[id].e >= 5: troco = [100, 200, 500, 1500][rar]; d.moedas += troco
		else: d.pilotos[id].c += 1
		o.append({"id": id, "novo": novo_p, "troco": troco})
	mudou.emit(); salvar()
	return o
func pode_estrela(id: String) -> bool:
	if not d.pilotos.has(id) or d.pilotos[id].e >= 5: return false
	return d.pilotos[id].c >= Dados.ESTRELA_COPIAS[d.pilotos[id].e - 1]
func dar_estrela(id: String) -> bool:
	if not pode_estrela(id): return false
	var e: int = d.pilotos[id].e
	if not pagar("moedas", Dados.ESTRELA_MOEDAS[e - 1]): return false
	d.pilotos[id].c -= Dados.ESTRELA_COPIAS[e - 1]; d.pilotos[id].e += 1
	mudou.emit(); salvar()
	return true
func escolher_piloto(id: String) -> void:
	if d.pilotos.has(id): d.piloto = id; mudou.emit(); salvar()

# ---------- vídeos premiados ----------
## Aqui entra o AdMob no futuro. No modo teste o prêmio sai na hora, sem vídeo.
const VIDEOS_DIA := 12
func video_disponivel() -> bool:
	var hoje := Time.get_date_string_from_system()
	if d.videos_dia != hoje: d.videos_dia = hoje; d.videos = 0
	return Dados.MODO_TESTE and d.videos < VIDEOS_DIA
func ver_video(premio: Callable) -> void:
	if not video_disponivel(): return
	d.videos += 1
	premio.call()
	salvar()

# ---------- passe e missões ----------
func _nova_missao() -> void:
	var usadas = d.missoes.map(func(m): return m.id)
	var livres := Dados.MISSOES.keys().filter(func(k): return not k in usadas)
	d.missoes.append({"id": livres.pick_random(), "p": 0})

func progresso(id: String, q := 1) -> void:
	for m in d.missoes:
		if m.id == id: m.p = mini(int(m.p) + q, Dados.MISSOES[id].meta)

func coletar_missao(i: int) -> void:
	var m: Dictionary = d.missoes[i]
	if m.p < Dados.MISSOES[m.id].meta: return
	d.passe_xp += Dados.MISSOES[m.id].xp
	_nova_missao()
	d.missoes[i] = d.missoes.pop_back()
	mudou.emit()
	salvar()

func passe_nivel() -> int:
	return mini(Dados.PASSE_NIVEIS, d.passe_xp / Dados.PASSE_XP)

func passe_pendente() -> int:
	var t: int = passe_nivel() - d.passe_pego.size()
	for m in d.missoes:
		if m.p >= Dados.MISSOES[m.id].meta: t += 1
	return t

func pegar_passe(nv: int) -> Dictionary:
	if nv > passe_nivel() or float(nv) in d.passe_pego or nv in d.passe_pego: return {}
	var pr := Dados.premio_passe(nv)
	if pr.tipo == "peca":
		if inv_cheio(): return {"erro": "Inventário cheio"}
		pr.qtd = mini(pr.qtd, Dados.fusao_teto(d.liga)); var p := nova_peca(pr.qtd)
		d.inv.append(p)
		pr["peca"] = p
		_arrumar()
	else:
		d[pr.tipo] += pr.qtd
	d.passe_pego.append(nv)
	mudou.emit()
	salvar()
	return pr
