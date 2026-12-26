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
		"pintura": "zero", "pinturas": ["zero"],
		"passe_xp": 0, "passe_pego": [],
		"missoes": [], "nemesis": "", "rixa": {}, "ultimo": 0.0,
		"som": true, "musica": true, "vibra": true, "vel2": false, "auto": false, "qualidade": 1,
		"tutorial": false, "composto": "duro", "cofre_t": Time.get_unix_time_from_system(), "recordes": {},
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
	return 4.0 + d.liga * 1.5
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
	var p := {"uid": d.uid, "slot": slot, "g": g, "v": maxi(1, roundi(base * randf_range(0.88, 1.16))), "tal": ""}
	d.uid += 1
	if g >= 3 and randf() < 0.35 + g * 0.06:
		p.tal = Dados.TALENTOS.keys().pick_random()
	return p

func atributos() -> Dictionary:
	var a := {}
	for s in Dados.SLOTS:
		a[s] = d.equip[s].v if d.equip.has(s) else 0
	return a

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
	return t

func inv_cheio() -> bool:
	return d.inv.size() >= d.vagas

func custo_vagas() -> int:
	return 50 + (d.vagas - 20) * 10

func mais_vagas() -> bool:
	if d.vagas >= 40 or not pagar("gemas", custo_vagas()): return false
	d.vagas += 5
	salvar()
	return true

func sortear(qtd := 1) -> Array:
	var saida := []
	for i in qtd:
		if inv_cheio() or not pagar("moedas", Dados.CUSTO_SORTEIO): break
		var pr := Dados.probabilidades(d.sort_nv)
		var r := randf() * 100.0
		var g := 1
		for k in pr.size():
			r -= pr[k]
			if r <= 0.0: g = k + 1; break
		var p := nova_peca(g)
		d.inv.append(p)
		saida.append(p)
		d.sort_xp += 1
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
	return int(12 * pow(1.75, p.g - 1))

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

## Junta 3 peças do mesmo grau em 1 do grau seguinte, até acabar.
func fundir_tudo() -> Array:
	var feitas := []
	var g := 1
	while g < Dados.GRAU_MAX:
		var iguais = d.inv.filter(func(p): return p.g == g)
		if iguais.size() < 3:
			g += 1
			continue
		iguais.sort_custom(func(a, b): return a.v < b.v)
		var slots := []
		for i in 3:
			slots.append(iguais[i].slot)
			d.inv.erase(iguais[i])
		var nova := nova_peca(g + 1, slots.pick_random())
		d.inv.append(nova)
		feitas.append(nova)
	# só interessa mostrar o que sobrou
	feitas = feitas.filter(func(p): return p in d.inv)
	_arrumar()
	salvar()
	return feitas

func pode_fundir() -> bool:
	var c := {}
	for p in d.inv:
		c[p.g] = int(c.get(p.g, 0)) + 1
		if c[p.g] >= 3 and p.g < Dados.GRAU_MAX: return true
	return false

# ---------- corrida ----------
func dados_piloto() -> Dictionary:
	var pt := Dados.pintura(d.pintura)
	return {"nome": d.nome, "cor": pt.c1, "cor2": pt.c2, "attr": atributos(), "talentos": talentos(), "nemesis": d.nemesis}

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
	var pts: int = Dados.PONTOS_POS[pos - 1]
	d.corridas += 1
	if pos == 1: d.vitorias += 1
	if pos <= 3: d.podios += 1; progresso("podios")
	progresso("corridas")
	progresso("passar", c.ultrapassagens)
	progresso("fusoes", c.fusoes_feitas)
	progresso("radio", c.radios_resp)
	progresso("box", c.box_perfeito)
	if venceu_nem: progresso("nemesis")
	d.pontos += pts
	var subiu := false
	while d.pontos >= Dados.PONTOS_DIV:
		d.pontos -= Dados.PONTOS_DIV
		d.liga += 1
		subiu = true
		gemas += 25 if d.liga % 5 == 0 and d.liga <= 25 else 8
	d.pontos = maxi(0, d.pontos)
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
	ganhar(moedas + bonus + extra_nem + c.moedas_extra, gemas)
	salvar()
	return {"pos": pos, "moedas": moedas, "bonus": bonus, "nem": extra_nem, "nem_nome": c.nemesis, "aposta": c.moedas_extra, "gemas": gemas, "pts": pts,
		"antes": antes, "subiu": subiu, "xp": xp, "recorde": recorde, "volta": c.melhor_volta, "ultra": c.ultrapassagens}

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
		var p := nova_peca(pr.qtd)
		d.inv.append(p)
		pr["peca"] = p
		_arrumar()
	else:
		d[pr.tipo] += pr.qtd
	d.passe_pego.append(nv)
	mudou.emit()
	salvar()
	return pr
