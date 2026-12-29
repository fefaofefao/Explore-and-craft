extends Node
## Estado salvo do jogador e regras da garagem, liga, passe e missões.

signal mudou
signal nao_salvou   # disco cheio ou arquivo negado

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
		"som": true, "musica": true, "vibra": true, "replay": true, "ordem": "grau", "fusao_modo": "equil", "vel2": false, "auto": false, "qualidade": 1,
		"tutorial": false, "composto": "duro", "acerto": "meio", "cofre_t": Time.get_unix_time_from_system(), "recordes": {}, "parciais": {}, "seq": {"n": 0, "k": 0, "max": 0, "pego": 0}, "semanal": {"k": -1, "m": {}, "bau": false}, "gpu": "", "q_dia": "", "fantasmas": {}, "fantasma": true, "narrador": true, "gazetas": [],
		"pilotos": {"zero": {"e": 1, "c": 0}}, "piloto": "zero", "garantia": 0, "fichas": 1,
		"equipe": "pai", "contrato": {"r": 0, "ok": 0, "aum": 0}, "proposta": false,
		"dia": {"k": "", "m": [], "bau": false}, "presente": {"n": 0, "k": ""}, "stats": {}, "conq": {}, "copa": {"k": "", "p": 0, "t": 0}, "copa_fim": {},
		"sede": [], "proj_extra": 0, "titulo": "", "rosto": "", "rosto_cor": -1, "vol_som": 1.0, "vol_motor": 1.0, "vol_mus": 1.0, "pistas": {}, "rel": {}, "duelos": {}, "trofeus": [0, 0, 0, 0], "semana": {}, "jornal": {}, "vitrine": {"k": "", "p": [], "ok": []}, "qual_auto": true, "q_nivel": 2, "q_teto": 3, "q_versao": "", "fps": 0,
		"final": false, "visto": [], "ult_pistas": [], "videos": 0, "videos_dia": "", "rota_vista": 0,
	}

func carregar() -> void:
	var lido := {}
	for arq in [ARQ, ARQ + ".tmp", ARQ + ".bak"]:   # o .tmp só sobra inteiro se o jogo caiu entre as duas trocas de nome
		if FileAccess.file_exists(arq):
			var j = _ler(arq)
			if j is Dictionary and j.has("moedas"):
				lido = j; break
	_aplicar(lido)
func _aplicar(j: Dictionary) -> void:
	d = novo()
	for k in j: if d.has(k): d[k] = _tipo(d[k], j[k])
	for lista in [d.inv, d.dep, d.equip.values(), d.vitrine.get("p", [])]:
		for p in lista:
			p.g = int(p.g); p.uid = int(p.uid); p.v = int(p.v)
			if p.has("r"): p.r = int(p.r)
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
	for k in d.rel: for q in d.rel[k]: d.rel[k][q] = int(d.rel[k][q])
	for k in d.stats: d.stats[k] = int(d.stats[k])
	for k in d.seq: d.seq[k] = int(d.seq[k])
	d.semanal.k = int(d.semanal.k); for k in d.semanal.m: d.semanal.m[k].i = int(d.semanal.m[k].i); d.semanal.m[k].p = int(d.semanal.m[k].p)
	for k in d.pistas: d.pistas[k] = int(d.pistas[k])
	for q in [d.semana, d.jornal]: for k in q: q[k] = _tipo(0, q[k]) if q[k] is float else q[k]
	for q in [d.semana, d.jornal]: for z in ["riv", "pis"]: if q.has(z): for k in q[z]: q[z][k] = [int(q[z][k][0]), int(q[z][k][1])] if q[z][k] is Array else int(q[z][k])
	for k in d.duelos: d.duelos[k] = int(d.duelos[k])
	for i in 4: d.trofeus[i] = int(d.trofeus[i]) if i < d.trofeus.size() else 0
	if Dados.TITULOS.has(d.titulo): d.titulo += ":1"   # até a 1.8.0 cada conquista tinha um título só
	if titulo_nome() == "": d.titulo = ""
	for k in d.conq: d.conq[k] = int(d.conq[k])
	for q in [d.copa, d.presente]: for k in q: q[k] = _tipo(0 if k != "k" else "", q[k])
	if d.trofeus.max() == 0: for i in int(d.copa.t): d.trofeus[i] = 1   # troféus da Copa em andamento, ganhos antes de existir a estante
	for q in [d.copa.get("r", {}), d.copa_fim]: for k in q: q[k] = _tipo(0 if k != "nome" else "", q[k])
	for k in ["corridas", "vitorias", "podios"]: d.stats[k] = maxi(int(d.stats.get(k, 0)), d[k])   # salvos antigos já contam para as conquistas
	if d.equip.is_empty():
		for s in Dados.SLOTS:
			if s != "asa_d":
				d.equip[s] = nova_peca(1, s)
	while d.missoes.size() < 3: _nova_missao()

func _tipo(modelo, v):
	if modelo is int and v is float: return int(v)
	return v

static func _ler(arq: String):
	var j := JSON.new(); return j.data if j.parse(FileAccess.get_file_as_string(arq)) == OK else null

func salvar() -> void:
	if sem_salvar: return
	d.ultimo = Time.get_unix_time_from_system()
	# grava em arquivo novo e troca: uma queda no meio não perde o progresso
	var f := FileAccess.open(ARQ + ".tmp", FileAccess.WRITE)
	if f == null: nao_salvou.emit(); return
	# só troca o arquivo bom depois de conferir que o novo está inteiro: com o disco cheio ele sai cortado
	var tx := JSON.stringify(d); var foi := f.store_string(tx); f.flush(); foi = foi and f.get_error() == OK; f.close()
	if not foi or FileAccess.get_file_as_string(ARQ + ".tmp") != tx:
		DirAccess.remove_absolute(ARQ + ".tmp"); nao_salvou.emit(); return
	if FileAccess.file_exists(ARQ):
		DirAccess.rename_absolute(ARQ, ARQ + ".bak")
	DirAccess.rename_absolute(ARQ + ".tmp", ARQ)

# ---------- corrida interrompida ----------
const ARQ_C := "user://corrida.dat"
func guardar_corrida(c: Corrida, copa := "", duelo := {}) -> void:
	if sem_salvar or not c.largou or c.acabou or c.eu.fim >= 0.0: return
	var f := FileAccess.open(ARQ_C + ".tmp", FileAccess.WRITE)
	if f == null: return
	f.store_var({"n": d.corridas, "copa": copa, "duelo": duelo, "t": Time.get_unix_time_from_system(), "ver": ProjectSettings.get_setting("application/config/version"), "c": c.guardar()}); f.flush(); var foi := f.get_error() == OK; f.close()
	if foi: DirAccess.rename_absolute(ARQ_C + ".tmp", ARQ_C)
func esquecer_corrida() -> void:
	for a in [ARQ_C, ARQ_C + ".tmp"]: if FileAccess.file_exists(a): DirAccess.remove_absolute(a)
## {} se não há corrida para continuar: já terminou, é de outra versão, tem mais de 2 dias ou é de Copa encerrada.
func corrida_guardada() -> Dictionary:
	if not FileAccess.file_exists(ARQ_C): return {}
	var f := FileAccess.open(ARQ_C, FileAccess.READ); var g = f.get_var() if f and f.get_length() > 8 else null
	if g is Dictionary and g.get("n", -1) == d.corridas and g.get("ver", "") == ProjectSettings.get_setting("application/config/version") and Time.get_unix_time_from_system() - float(g.t) < 172800.0 and (g.copa == "" or (copa_aberta() and copa_info().id == g.copa)): return g
	esquecer_corrida(); return {}

# ---------- cópia do progresso ----------
const DO_APARELHO := ["gpu", "q_nivel", "q_teto", "q_dia", "q_versao", "qualidade", "qual_auto", "fps"]
## O progresso inteiro num texto que cabe numa mensagem. Fantasmas e jornais velhos ficam de fora: pesam e não fazem falta.
func codigo() -> String:
	var c := d.duplicate(true); for k in ["fantasmas", "parciais", "gazetas"] + DO_APARELHO: c.erase(k)
	var b := JSON.stringify(c).to_utf8_buffer(); var t := Marshalls.raw_to_base64(b.compress(FileAccess.COMPRESSION_DEFLATE))
	return "PZ1.%d.%s.%s" % [b.size(), t, (str(b.size()) + t).sha256_text().left(10)]
func ler_codigo(t: String) -> Dictionary:
	for x in [" ", "\n", "\r", "\t"]: t = t.replace(x, "")
	var q := t.split("."); if q.size() != 4 or q[0] != "PZ1" or (q[1] + q[2]).sha256_text().left(10) != q[3] or int(q[1]) > 4000000: return {}
	var j = JSON.parse_string(Marshalls.base64_to_raw(q[2]).decompress(int(q[1]), FileAccess.COMPRESSION_DEFLATE).get_string_from_utf8())
	return j if j is Dictionary and j.has("moedas") and j.has("equip") else {}
func importar(j: Dictionary) -> bool:
	for k in DO_APARELHO: j[k] = d[k]
	if not sem_salvar and FileAccess.file_exists(ARQ): DirAccess.copy_absolute(ARQ, ARQ + ".antes")   # o progresso trocado fica guardado
	_aplicar(j); esquecer_corrida(); salvar(); mudou.emit(); return true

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
	return (0.8 + d.liga * 0.12) * (1.4 if tem_no("cofrao") else 1.0)
func cofre_max() -> int:
	return int(renda_min() * 60 * 8)
func cofre() -> int:
	if float(d.cofre_t) > Time.get_unix_time_from_system() + 60.0: d.cofre_t = Time.get_unix_time_from_system()   # o relógio do celular voltou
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

func custo_sorteio() -> int:
	return int(Dados.custo_sorteio(d.liga) * (0.94 if tem_no("pechincha") else 1.0))

func sort_nivel() -> int:
	return mini(d.sort_nv, Dados.sorteio_max(d.liga))

func sortear(qtd := 1) -> Array:
	var saida := []
	for i in qtd:
		if inv_cheio() or not pagar("moedas", custo_sorteio()): break
		var pr := Dados.probabilidades(sort_nivel(), Dados.peca_teto(d.liga))
		var r := randf() * 100.0
		var g := 1
		for k in pr.size():
			r -= pr[k]
			if r <= 0.0: g = k + 1; break
		if tem_no("olheiro") and randf() < .12: g = mini(g + 1, Dados.premio_teto(d.liga))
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
	progresso("pecas")
	_arrumar(); salvar()
	return nova

## Estilos do "Fundir tudo": quem escolhe o projeto de cada par.
const FUSAO_MODOS := {"equil": ["Equilibrado", "Guarda talento e conjunto, força no resto"], "forca": ["Força", "Sempre a nota mais alta, sem talento"], "heranca": ["Herança", "Sempre mantém marca e talento"]}
func projeto_auto(a: Dictionary, b: Dictionary, modo: String) -> Dictionary:
	var ps := projetos(a, b)
	if modo == "forca": return ps[0]
	if modo == "heranca" or ps[1].tal != "": return ps[1]
	if equipada(a) or equipada(b):   # a peça do carro só troca de marca se não fechar conjunto
		var mk: String = d.equip[a.slot].mk
		if ps[1].mk == mk and int(marcas().get(mk, 0)) >= 2: return ps[1]
	return ps[0]
## Funde todos os pares em cascata, do menor grau para o maior. O depósito fica de fora.
func fundir_tudo(modo: String) -> Dictionary:
	var uid0: int = d.uid; var usadas := 0; var antes := nota()
	while true:
		var ps := pares().filter(func(p): return not no_teto(p[0]))
		if ps.is_empty(): break
		var q: Array = ps[-1]
		for p in q: if p.uid < uid0: usadas += 1
		if fundir(q[0], q[1], projeto_auto(q[0], q[1], modo)).is_empty(): break
	var novas: Array = (d.equip.values() + d.inv).filter(func(p): return p.uid >= uid0)
	novas.sort_custom(func(x, y): return x.g > y.g if x.g != y.g else x.v > y.v)
	return {"usadas": usadas, "novas": novas, "antes": antes, "depois": nota()}
## Volta ao retrato tirado antes da fusão (missões e contadores voltam junto).
func desfazer(retrato: Dictionary) -> void:
	d = retrato.duplicate(true); mudou.emit(); salvar()

# ---------- reforço: 5 níveis pagos com moedas e peças que sobram ----------
func ref_nivel(p: Dictionary) -> int: return int(p.get("r", 0))
## Peças do inventário que servem de material para p, da mais fraca para a mais forte. O depósito fica de fora,
## e também as reforçadas e as que são melhores que a do carro.
func ref_material(p: Dictionary) -> Array:
	var l: Array = d.inv.filter(func(q): return q.g >= p.g - Dados.REF_DIST and q.uid != p.uid and ref_nivel(q) == 0 and d.equip.has(q.slot) and q.v <= d.equip[q.slot].v)
	var par := {}; for q in pares(): if not no_teto(q[0]): par[q[0].uid] = 1; par[q[1].uid] = 1   # no mesmo grau, os pares que dá para fundir ficam por último
	l.sort_custom(func(a, b):
		if a.g != b.g: return a.g < b.g
		if par.has(a.uid) != par.has(b.uid): return par.has(b.uid)
		return a.v < b.v if a.v != b.v else a.uid < b.uid)
	return l
func ref_custo(p: Dictionary) -> Dictionary:   # {} no +5 ou abaixo do grau 4
	var r := ref_nivel(p)
	if r >= Dados.REF_MAX or p.g < Dados.REF_MIN: return {}
	return {"moedas": int(Dados.REF_MOEDAS[p.g] * Dados.REF_PRECO[r]), "pecas": Dados.REF_PECAS[r], "ganho": Dados.ref_ganho(p.g, r + 1)}
## "" quando dá para reforçar; senão, o que falta.
func trava_ref(p: Dictionary) -> String:
	if p.g < Dados.REF_MIN: return "Abre no grau %d" % Dados.REF_MIN
	var c := ref_custo(p)
	if c.is_empty(): return "Reforço completo"
	var f: int = c.pecas - ref_material(p).size()
	if f > 0: return "Falta%s %d peça%s de grau %d ou mais" % ["m" if f > 1 else "", f, "s" if f > 1 else "", p.g - Dados.REF_DIST]
	return "" if d.moedas >= c.moedas else "Faltam %d moedas" % (c.moedas - d.moedas)
func reforcar(p: Dictionary, grava := true) -> bool:
	if trava_ref(p) != "": return false
	var c := ref_custo(p); var mt := ref_material(p).slice(0, c.pecas)
	for q in mt: d.inv.erase(q)
	d.moedas -= c.moedas; p.v += c.ganho; p["r"] = ref_nivel(p) + 1; progresso("reforcos")
	if grava: _arrumar(); salvar()
	return true
## Reforça as peças do carro enquanto der, sempre a de nível mais baixo primeiro. Devolve quantos níveis subiu.
func reforcar_tudo() -> int:
	var n := 0
	while true:
		var l: Array = d.equip.values().filter(func(p): return trava_ref(p) == "")
		if l.is_empty(): break
		l.sort_custom(func(a, b): return ref_nivel(a) < ref_nivel(b) if ref_nivel(a) != ref_nivel(b) else a.uid < b.uid)
		reforcar(l[0], false); n += 1
	if n > 0: _arrumar(); salvar()
	return n
func pode_reforcar() -> bool: return d.equip.values().any(func(p): return trava_ref(p) == "")

# ---------- corrida ----------
func dados_piloto() -> Dictionary:
	var pt := pintura()
	var p: Dictionary = Dados.PILOTOS[d.piloto]
	return {"nome": d.nome, "cor": pt.c1, "cor2": pt.c2, "attr": atributos(), "talentos": talentos(), "marcas": marcas(), "sede": d.sede, "rel": d.rel, "safety": .3 if d.corridas >= 4 else 0.0, "dominadas": d.pistas.keys().filter(func(k): return d.pistas[k] == 7), "nemesis": d.nemesis,
		"hab": p.hab, "hv": p.v[d.pilotos[d.piloto].e - 1], "chefe": Dados.LIGA_INFO[Dados.liga_idx(d.liga)].chefe if d.final else ""}

func pintura() -> Dictionary:
	if d.pintura != "equipe": return Dados.pintura(d.pintura)
	return Dados.pintura_equipe(d.equipe)

func concluir_corrida(c: Corrida) -> Dictionary:
	var pos := c.eu.colocacao
	var antes := {"liga": d.liga, "pontos": d.pontos}
	var moedas := int(Dados.MOEDAS_POS[pos - 1] * (1.0 + 0.10 * d.liga))
	if tem_no("logo"): moedas = int(moedas * 1.08)
	if talentos().has("patrocinio"): moedas = int(moedas * (1.0 + 0.15 * talentos().patrocinio))
	var bonus := c.ultrapassagens * 3
	var venceu_nem := false
	if c.nemesis != "":
		for o in c.carros:
			if o.nome == c.nemesis and o.colocacao > pos: venceu_nem = true
	var extra_nem: int = 40 + d.liga * 4 if venceu_nem else 0
	var gemas := 5 if pos == 1 else (2 if pos <= 3 else 0)
	d.corridas += 1
	if pos == 1: d.vitorias += 1; progresso("vitorias")
	if pos <= 3 and c.choveu: progresso("molhada")
	if c.largada_boa: progresso("largadas")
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
	var ja_final: bool = d.final; var era_final: bool = d.final and c.copa == "" and c.duelo == 0; var final_ok := false
	var pts: int = Dados.PONTOS_POS[pos - 1]
	var degraus := []
	if c.duelo > 0: pts = 0
	elif era_final:
		for o in c.carros:
			if o.nome == c.chefe and o.colocacao > pos: final_ok = true
		if pos == 1: final_ok = true
		pts = 0
		if final_ok: d.final = false; d.pontos = 0; degraus.append(_sobe())
		else: d.final = false; d.pontos = 30; pts = -10
	else:
		if d.liga < 5 or c.copa != "": pts = maxi(0, pts)     # no Bronze e na Copa ninguém cai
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
		d.recordes[id] = c.melhor_volta; d.parciais[id] = c.parc_melhor.duplicate()
	if c.rastro_melhor.size() > 20 and (not d.fantasmas.has(id) or c.melhor_volta < d.fantasmas[id].t): d.fantasmas[id] = {"t": c.melhor_volta, "q": c.rastro_melhor.duplicate()}
	d.ult_pistas.erase(id); d.ult_pistas.push_front(id); d.ult_pistas = d.ult_pistas.slice(0, 6)
	var selos := _selar(c)
	var copa := _copa_corrida(pos, c.carros) if c.copa != "" else {}
	var mem := _lembrar(c); var duelo := _duelar(c)
	_semanal(c, pos); var dsem := _desafio_semana(c, pos); var dseq := _dia_seguido()
	if recorde: d.semana.rec = [id, c.melhor_volta]
	var xp: int = [40, 34, 30, 25, 22, 20, 18, 16][pos - 1]
	d.passe_xp += xp
	var total := moedas + bonus + extra_nem + c.moedas_extra + salario + bonus_eq + int(mem.conta)
	d.semana.moedas += total
	ganhar(total, gemas)
	salvar()
	return {"dsem": dsem, "dseq": dseq, "pos": pos, "moedas": moedas, "bonus": bonus, "nem": extra_nem, "nem_nome": c.nemesis, "aposta": c.moedas_extra, "conta": mem.conta, "rivais": mem.ev, "selos": selos, "gemas": gemas, "pts": pts,
		"antes": antes, "subiu": subiu, "degraus": degraus, "salario": salario, "bonus_eq": bonus_eq, "meta_ok": meta_ok, "total": total,
		"duelo": duelo, "era_final": era_final, "final_ok": final_ok, "abriu_final": d.final and not ja_final, "copa": copa, "chefe": c.chefe, "xp": xp, "recorde": recorde, "volta": c.melhor_volta, "ultra": c.ultrapassagens}

## Selos novos desta corrida, na pista em que ela aconteceu.
func _selar(c: Corrida) -> Array:
	var id: String = c.pista.info.id; var pos := c.eu.colocacao; var tem: int = d.pistas.get(id, 0); var novos := []
	var esp := false
	match id:
		"baia": esp = c.ultrapassagens >= 8
		"serra": esp = pos == 1 and c.acerto == "alta"
		"canion": esp = pos <= 3 and c.paradas == 0
		"neon": esp = c.fusoes_feitas >= 2
		"neve": esp = pos <= 3 and c.largada_boa
		"selva": esp = pos <= 3 and c.choveu
		"campo": esp = pos == 1 and c.acerto == "baixa"
		"porto": esp = pos <= 3 and c.box_perfeito > 0
		"cereja": esp = pos <= 3 and c.radios_resp >= 3
		"vulcao": esp = pos <= 3 and c.eu.pneu < .3
		"parque": esp = c.fusoes_feitas >= 3
		"lua": esp = pos == 1 and not c.voltou
	for i in 3:
		if [pos <= 3, pos == 1, esp][i] and not tem & (1 << i): tem |= 1 << i; novos.append(i); d.gemas += Dados.SELO_GEMAS[i]
	if not novos.is_empty(): d.pistas[id] = tem
	return novos

func selos_total() -> int:
	var n := 0
	for k in d.pistas: for i in 3: if d.pistas[k] & (1 << i): n += 1
	return n

# ---------- nome e título ----------
func titulo_nome(k: String = d.titulo) -> String:
	if Dados.TITULOS_EXTRA.has(k): return Dados.TITULOS_EXTRA[k][0]
	var q := k.split(":"); return Dados.TITULOS[q[0]][int(q[1]) - 1] if q.size() == 2 and Dados.TITULOS.has(q[0]) and int(q[1]) in [1, 2, 3] else ""
func titulo_nivel(k: String = d.titulo) -> int:   # 0 = nome da equipe
	if titulo_nome(k) == "": return 0
	return Dados.TITULOS_EXTRA[k][1] if Dados.TITULOS_EXTRA.has(k) else int(k.split(":")[1])
func _tem_extra(k: String) -> bool:
	var n := int(k.trim_prefix("selos")) if k.begins_with("selos") else int(k.right(1))
	if k.begins_with("liga"): return Dados.liga_idx(d.liga) >= n
	if k.begins_with("selos"): return d.pistas.values().filter(func(x): return int(x) == 7).size() >= n
	return duelos_feitos(n) == Dados.RIVAIS.size()
## Títulos ganhos, do mais raro para o mais comum.
func titulos() -> Array:
	var o := Dados.TITULOS_EXTRA.keys().filter(_tem_extra)
	for k in Dados.TITULOS: for n in int(d.conq.get(k, 0)): o.append("%s:%d" % [k, n + 1])
	o.sort_custom(func(a, b): return titulo_nivel(a) > titulo_nivel(b) if titulo_nivel(a) != titulo_nivel(b) else a < b); return o
## Próximo título de cada caminho que ainda falta: [chave, como ganhar, quanto já fez 0..1]
func titulos_faltam() -> Array:
	var o := []
	for k in Dados.TITULOS:
		var n := int(d.conq.get(k, 0)); if n >= 3: continue
		var me: int = Dados.CONQUISTAS[k].m[n]; var va := mini(conq_valor(k), me)
		o.append(["%s:%d" % [k, n + 1], "Pegue a medalha em Desafios" if va >= me else "%s (%s/%s)" % [Dados.CONQUISTAS[k].txt % me, va, me], float(va) / me])
	for k in Dados.TITULOS_EXTRA: if not _tem_extra(k): o.append([k, Dados.TITULOS_EXTRA[k][2], 0.0])
	o.sort_custom(func(a, b): return a[2] > b[2]); return o
func titulos_total() -> int: return Dados.TITULOS.size() * 3 + Dados.TITULOS_EXTRA.size()
## O rosto que aparece no perfil, na classificação e no pódio. Não muda a habilidade: essa é do titular.
func rosto() -> String: return d.rosto if d.rosto in Dados.ROSTOS else d.piloto
func rosto_cor() -> Color: return Dados.ROSTO_CORES[d.rosto_cor] if d.rosto_cor >= 0 and d.rosto_cor < Dados.ROSTO_CORES.size() else Dados.EQUIPES[d.equipe].c1

# ---------- duelos ----------
func duelos_feitos(nv := 1) -> int: return d.duelos.values().filter(func(n): return n >= nv).size()
## Por que o próximo duelo com este rival está fechado; "" se dá para desafiar.
## Pista da próxima corrida: quem acabou de abrir vem logo, e as últimas corridas não se repetem.
func sortear_pista(fora := "") -> Dictionary:
	var ab := Dados.pistas_abertas(d.liga).filter(func(p): return p.id != fora); var rec: Array = d.ult_pistas.slice(0, ab.size() / 2)
	var l := ab.filter(func(p): return not p.id in rec); if l.is_empty(): l = ab
	var novas := l.filter(func(p): return not d.recordes.has(p.id))
	return (novas if not novas.is_empty() and randf() < .6 else l).pick_random()
func trava_duelo(nome: String) -> String:
	var nv: int = d.duelos.get(nome, 0); if nv >= 3: return "Você já é a lenda aqui"
	var li: int = Dados.DUELOS[nv].liga   # o rival convida para a casa dele mesmo que a pista ainda não tenha aberto
	if d.liga < li: return "Abre em %s" % Dados.liga_nome(li)
	var q: Dictionary = d.rel.get(nome, {"v": 0, "d": 0}); var f: int = Dados.DUELO_ENCONTROS - int(q.v) - int(q.d)
	return "" if f <= 0 else ("Corra mais %d vez%s contra esse rival" % [f, "es" if f > 1 else ""])
func _duelar(c: Corrida) -> Dictionary:
	if c.duelo == 0: return {}
	var df: Dictionary = Dados.DUELOS[c.duelo - 1]; var pos := c.eu.colocacao; var frente := false
	for o in c.carros: if o.nome == c.chefe and not o.jogador and o.colocacao > pos: frente = true
	var ok: bool = frente and pos <= [8, 3, 1][c.duelo - 1]; var r := {"nome": c.chefe, "nv": c.duelo, "ok": ok, "g": 0, "pint": false, "lenda": false}
	if ok and int(d.duelos.get(c.chefe, 0)) < c.duelo:
		d.duelos[c.chefe] = c.duelo; r.g = df.gemas; d.gemas += df.gemas
		if c.duelo == 2 and not "r_" + c.chefe in d.pinturas: d.pinturas.append("r_" + c.chefe); r.pint = true
		if duelos_feitos(3) == Dados.RIVAIS.size() and not "lenda" in d.pinturas: d.pinturas.append("lenda"); r.lenda = true
	return r

# ---------- jornal da semana ----------
const JORNAL_MIN := 3; const JORNAL_GEMAS := 10
## Segunda-feira fecha a edição: o que você fez na semana vira a Gazeta do Grid.
func virar_semana() -> void:
	var k := (_dias() + 3) / 7
	if int(d.semana.get("k", -1)) == k: return
	if int(d.semana.get("n", 0)) >= JORNAL_MIN: d.jornal = d.semana.duplicate(true); d.jornal["liga1"] = d.liga
	d.semana = {"k": k, "n": 0, "v": 0, "p": 0, "u": 0, "moedas": 0, "liga0": d.liga, "riv": {}, "pis": {}}
func _semanal(c: Corrida, pos: int) -> void:
	virar_semana(); var s: Dictionary = d.semana
	s.n += 1; s.u += c.ultrapassagens
	if pos == 1: s.v += 1
	if pos <= 3: s.p += 1
	var id: String = c.pista.info.id; s.pis[id] = int(s.pis.get(id, 0)) + 1
	for o in c.carros:
		if o.jogador: continue
		var q: Array = s.riv.get(o.nome, [0, 0]); q[0 if o.colocacao > pos else 1] += 1; s.riv[o.nome] = q
func ler_jornal() -> void:
	if d.jornal.is_empty(): return
	d.gazetas.push_front(d.jornal); d.gazetas = d.gazetas.slice(0, 12)   # coleção do perfil
	d.jornal = {}; ganhar(0, JORNAL_GEMAS); salvar()

# ---------- vitrine ----------
func ver_vitrine() -> Dictionary:
	var k := "%s/%d" % [hoje(), Dados.liga_idx(d.liga)]
	if d.vitrine.k != k:
		var sl := Dados.SLOTS.duplicate(); sl.shuffle(); var ps := []; var te := Dados.peca_teto(d.liga)
		for i in 3: ps.append(nova_peca(maxi(1, te + Dados.VITRINE[i][0]), sl[i]))
		d.vitrine = {"k": k, "p": ps, "ok": [false, false, false]}; salvar()
	return d.vitrine
## "" se comprou; senão, o motivo.
func comprar_vitrine(i: int) -> String:
	var v := ver_vitrine()
	if v.ok[i]: return "Essa já é sua"
	if d.inv.size() >= d.vagas: return "Inventário cheio"
	if not pagar("gemas", Dados.VITRINE[i][1]): return "Gemas insuficientes"
	v.ok[i] = true; d.inv.append(v.p[i].duplicate()); _arrumar(); salvar(); return ""
## Devolve "" se deu certo; senão, o motivo.
func batizar(n: String) -> String:
	n = n.strip_edges().left(14)
	if n.length() < 2: return "Use pelo menos 2 letras"
	for r in Dados.RIVAIS: if r.nome.to_lower() == n.to_lower(): return "Esse nome já é de um rival"
	d.nome = n; mudou.emit(); salvar(); return ""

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
	return roundi(Dados.EQUIPES[d.equipe].sal * (1.0 + 0.15 * d.contrato.aum) * (1.3 if tem_no("agente") else 1.0))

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
## Sobe tudo que as moedas pagam: o titular primeiro, depois os mais raros.
func subir_estrelas(so_conta := false) -> Dictionary:
	var ids: Array = d.pilotos.keys(); ids.sort_custom(func(a, b):
		if (a == d.piloto) != (b == d.piloto): return a == d.piloto
		return Dados.PILOTOS[a].rar > Dados.PILOTOS[b].rar if Dados.PILOTOS[a].rar != Dados.PILOTOS[b].rar else a < b)
	var l := []; var gasto := 0; var total := 0   # total = o que custaria subir todos os prontos
	for id in ids:
		var p: Dictionary = d.pilotos[id]; var de: int = p.e; var e: int = p.e; var c: int = p.c; var sobe: int = p.e; var resta: int = p.c
		while e < 5 and c >= Dados.ESTRELA_COPIAS[e - 1]:
			var v: int = Dados.ESTRELA_MOEDAS[e - 1]; c -= Dados.ESTRELA_COPIAS[e - 1]; total += v; e += 1
			if sobe == e - 1 and gasto + v <= d.moedas: gasto += v; sobe = e; resta = c
		if sobe == de: continue
		l.append({"id": id, "de": de, "para": sobe})
		if not so_conta: p.e = sobe; p.c = resta
	if not so_conta and gasto > 0: pagar("moedas", gasto); mudou.emit(); salvar()
	return {"l": l, "gasto": gasto, "total": total}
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
	virar_dia()
	for m in d.dia.m:
		if m.id == id: m.p = mini(int(m.p) + q, diaria(m).q)
	d.stats[id] = int(d.stats.get(id, 0)) + q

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
		pr.qtd = mini(pr.qtd, Dados.premio_teto(d.liga)); var p := nova_peca(pr.qtd)
		d.inv.append(p)
		pr["peca"] = p
		_arrumar()
	else:
		d[pr.tipo] += pr.qtd
	d.passe_pego.append(nv)
	mudou.emit()
	salvar()
	return pr

# ---------- desafios do dia ----------
var dia_teste := ""       # os testes trocam a data por aqui
func hoje() -> String:
	return dia_teste if dia_teste != "" else Time.get_date_string_from_system()

# ---------- sequência de dias e desafio da semana ----------
## Faltar um dia não zera: cada dia perdido desconta dois.
func seq_viva() -> int:
	return maxi(0, d.seq.n - 2 * maxi(0, _dias() - d.seq.k - 1)) if d.seq.n > 0 else 0
## Conta o dia na primeira corrida dele. Devolve os dias seguidos, ou 0 se hoje já tinha contado.
func _dia_seguido() -> int:
	if d.seq.k > _dias() + 1: d.seq.k = _dias() - 1   # o relógio esteve adiantado: não deixa a sequência presa no futuro
	if d.seq.k >= _dias(): return 0
	d.seq.n = seq_viva() + 1; d.seq.k = _dias(); d.seq.max = maxi(d.seq.max, d.seq.n)
	return d.seq.n
func seq_marco(i: int) -> Array:   # [dias, fichas, gemas]
	var s: Array = Dados.SEQUENCIA
	return s[i] if i < s.size() else [30 * (i - s.size() + 2), s[-1][1], s[-1][2]]
func seq_pronta() -> bool: return d.seq.max >= seq_marco(d.seq.pego)[0]
func pegar_seq() -> Array:
	if not seq_pronta(): return []
	var q := seq_marco(d.seq.pego); d.seq.pego += 1; d.fichas += q[1]; ganhar(0, q[2]); salvar(); return q
func virar_semanal() -> void:
	var k := (_dias() + 3) / 7
	if d.semanal.k == k: return
	d.semanal = {"k": k, "m": {}, "bau": false}; var r := RandomNumberGenerator.new(); r.seed = hash([k, "semana"]); var ja := []
	for i in Dados.SEMANAIS.size(): ja.append(i)
	var ps := Dados.pistas_abertas(d.liga)   # até 6 pistas por semana: com as 12, o baú viraria trabalho
	for n in mini(6, ps.size()):
		var i: int = ja.pop_at(r.randi() % ja.size()); d.semanal.m[ps.pop_at(r.randi() % ps.size()).id] = {"i": i, "p": 0, "ok": false}
## {} se a pista não tem desafio nesta semana (abriu depois da segunda).
func semanal_de(id: String) -> Dictionary:
	virar_semanal()
	if not d.semanal.m.has(id): return {}
	var m: Dictionary = d.semanal.m[id]; var i: Dictionary = Dados.SEMANAIS[m.i]
	return {"txt": i.txt % i.q, "q": i.q, "p": mini(m.p, i.q), "ok": m.ok, "id": i.id}
func semanal_pronta() -> bool:
	virar_semanal(); return not d.semanal.bau and not d.semanal.m.is_empty() and d.semanal.m.values().all(func(x): return x.ok)
func abrir_bau_semana() -> bool:
	if not semanal_pronta(): return false
	d.semanal.bau = true; d.fichas += Dados.SEMANAL_BAU[0]; ganhar(0, Dados.SEMANAL_BAU[1]); salvar(); return true
func _desafio_semana(c: Corrida, pos: int) -> Dictionary:
	var id: String = c.pista.info.id; var s := semanal_de(id)
	if s.is_empty() or s.ok: return {}
	var q: int = {"podios": int(pos <= 3), "vitorias": int(pos == 1), "passar": c.ultrapassagens, "largadas": int(c.largada_boa), "box": c.box_perfeito, "fusoes": c.fusoes_feitas, "voltas": c.voltas}[s.id]
	if q == 0: return {}
	d.semanal.m[id].p += q; s.p = mini(d.semanal.m[id].p, s.q)
	if s.p >= s.q: s.ok = true; d.semanal.m[id].ok = true; d.gemas += Dados.SEMANAL_GEMAS
	return s

func virar_dia() -> void:
	var h := hoje()
	if d.dia.k == h: return
	var r := RandomNumberGenerator.new(); r.seed = hash([h, "dia"])
	var ms := []
	for g in Dados.DIARIAS: ms.append({"id": g[r.randi() % g.size()].id, "p": 0, "ok": false})
	d.dia = {"k": h, "m": ms, "bau": false}

func diaria(m: Dictionary) -> Dictionary:
	for g in Dados.DIARIAS:
		for q in g:
			if q.id == m.id: return q
	return {"id": m.id, "txt": "%d", "q": 1}

func pegar_diaria(i: int) -> int:
	virar_dia()
	var m: Dictionary = d.dia.m[i]
	if m.ok or int(m.p) < diaria(m).q: return 0
	m.ok = true
	var v := Dados.premio_diaria(d.liga); d.passe_xp += 20
	ganhar(v); salvar()
	return v

func bau_pronto() -> bool:
	return not d.dia.bau and d.dia.m.all(func(m): return m.ok)
func abrir_bau() -> bool:
	if not bau_pronto(): return false
	d.dia.bau = true; d.fichas += 1
	ganhar(0, 10); salvar()
	return true

func presente_pronto() -> bool:
	return d.presente.k != hoje()
## Devolve o que saiu: {tipo, qtd, peca?}. Com o inventário cheio, a peça vira moedas.
func pegar_presente() -> Dictionary:
	if not presente_pronto(): return {}
	var q: Array = Dados.PRESENTES[int(d.presente.n) % 7]; var o := {"tipo": q[0], "qtd": q[1]}
	if q[0] == "peca":
		if inv_cheio(): o = {"tipo": "moedas", "qtd": 300}
		else:
			var p := nova_peca(Dados.peca_teto(d.liga)); d.inv.append(p); o["peca"] = p; _arrumar()
	if o.tipo == "moedas": o.qtd = int(o.qtd * (1.0 + 0.10 * d.liga))
	if o.tipo != "peca": d[o.tipo] += o.qtd
	d.presente = {"n": int(d.presente.n) + 1, "k": hoje()}
	mudou.emit(); salvar()
	return o

# ---------- copa do fim de semana ----------
func _dias() -> int:
	return int(Time.get_unix_time_from_datetime_string(hoje() + "T12:00:00") / 86400.0)
## Copa da vez. A semana conta de sexta a quinta; as corridas valem de sexta a domingo.
func copa_info() -> Dictionary:
	return Dados.COPAS[((_dias() - 1) / 7) % Dados.COPAS.size()]
func copa_aberta() -> bool:
	return copa_falta() == 0 or copa_forcada
var copa_forcada := false   # botão do modo teste
func copa_falta() -> int:   # dias até sexta; 0 quando está aberta
	var s := (_dias() + 4) % 7   # 0 = domingo
	return 0 if s in [5, 6, 0] else 5 - s
func _copa_vira() -> void:
	var k := str((_dias() - 1) / 7)
	if d.copa.k == k: return
	_copa_fecha()
	d.copa = {"k": k, "p": 0, "t": 0, "n": 0, "r": {}}
## Fecha a classificação (na segunda, ou quando a semana vira) e guarda o prêmio.
func _copa_fecha() -> void:
	if int(d.copa.get("n", 0)) < 3 or int(d.copa.get("pago", 0)) == 1: return
	var ps := copa_tabela().find_custom(func(q): return q.eu) + 1; d.copa.pago = 1
	d.copa_fim = {"nome": Dados.COPAS[int(d.copa.k) % Dados.COPAS.size()].nome, "pos": ps, "g": Dados.COPA_PREMIO[ps - 1] if ps <= Dados.COPA_PREMIO.size() else 5}
func copa_tabela() -> Array:
	var l := [{"nome": d.nome, "p": int(d.copa.p), "eu": true}]
	for r in Dados.RIVAIS: l.append({"nome": r.nome, "p": int(d.copa.get("r", {}).get(r.nome, 0)), "eu": false})
	l.sort_custom(func(a, b): return a.p > b.p if a.p != b.p else (a.eu if a.eu != b.eu else a.nome < b.nome)); return l
## Prêmio da Copa que terminou: entrega uma vez e devolve os dados para o aviso.
func copa_resultado() -> Dictionary:
	_copa_vira()
	if not copa_aberta(): _copa_fecha()
	var f: Dictionary = d.copa_fim
	if f.is_empty(): return {}
	d.copa_fim = {}; ganhar(0, int(f.g)); salvar(); return f
func _copa_corrida(pos: int, carros := []) -> Dictionary:
	_copa_vira()
	d.copa.n = int(d.copa.get("n", 0)) + 1; var tab: Dictionary = d.copa.get("r", {}); d.copa.r = tab; var feitos := {}
	for o in carros: if not o.jogador: feitos[o.nome] = Dados.COPA_PONTOS[o.colocacao - 1]
	for r in Dados.RIVAIS: tab[r.nome] = int(tab.get(r.nome, 0)) + int(feitos.get(r.nome, Dados.COPA_PONTOS.pick_random()))   # quem não estava nesta corrida pontuou em outra
	var g: int = Dados.COPA_PONTOS[pos - 1]; d.copa.p += g; var novos := []
	while d.copa.t < Dados.COPA_TROFEUS.size() and d.copa.p >= Dados.COPA_TROFEUS[d.copa.t].p:
		var t: Dictionary = Dados.COPA_TROFEUS[d.copa.t]; d.trofeus[int(d.copa.t)] += 1; d.copa.t += 1; novos.append(t)
		d.moedas += int(t.moedas * (1.0 + 0.10 * d.liga)); d.gemas += t.gemas; d.fichas += t.fichas; d.proj_extra += t.projeto
		progresso("copas")
	return {"p": g, "novos": novos, "lugar": copa_tabela().find_custom(func(q): return q.eu) + 1}

# ---------- conquistas ----------
func conq_valor(id: String) -> int:
	return d.pilotos.size() if id == "pilotos" else int(d.stats.get(id, 0))
func conq_pronta(id: String) -> bool:
	var n := int(d.conq.get(id, 0))
	return n < 3 and conq_valor(id) >= Dados.CONQUISTAS[id].m[n]
func pegar_conquista(id: String) -> int:
	if not conq_pronta(id): return 0
	var n := int(d.conq.get(id, 0)); d.conq[id] = n + 1
	ganhar(0, Dados.CONQ_GEMAS[n]); salvar()
	return Dados.CONQ_GEMAS[n]

## Quantas coisas estão esperando o toque do jogador na tela de desafios.
func desafios_pendentes() -> int:
	virar_dia()
	var n := (1 if presente_pronto() else 0) + (1 if bau_pronto() else 0) + (1 if seq_pronta() else 0) + (1 if semanal_pronta() else 0)
	for m in d.dia.m: if not m.ok and int(m.p) >= diaria(m).q: n += 1
	for k in Dados.CONQUISTAS: if conq_pronta(k): n += 1
	return n

# ---------- sede da equipe ----------
func tem_no(id: String) -> bool:
	return id in d.sede
func projetos_livres() -> int:
	var t: int = d.liga + int(d.proj_extra)
	for r in Dados.SEDE:
		for i in 5: if tem_no(Dados.SEDE[r].nos[i][0]): t -= Dados.SEDE_CUSTO[i]
	return t
## "" quando dá para construir; senão, o motivo.
func trava_no(ramo: String, i: int) -> String:
	if tem_no(Dados.SEDE[ramo].nos[i][0]): return "Construído"
	if i > 0 and not tem_no(Dados.SEDE[ramo].nos[i - 1][0]): return "Construa o anterior"
	if i == 4:
		for r in Dados.SEDE: if tem_no(Dados.SEDE[r].nos[4][0]): return "Só uma especialização por vez"
	var falta: int = Dados.SEDE_CUSTO[i] - projetos_livres()
	if falta > 0: return "Falta %d ponto%s" % [falta, "s" if falta > 1 else ""]
	return ""
func construir(ramo: String, i: int) -> bool:
	if trava_no(ramo, i) != "": return false
	if Dados.SEDE[ramo].nos[i][0] == "cofrao": coletar_cofre()
	d.sede.append(Dados.SEDE[ramo].nos[i][0]); mudou.emit(); salvar()
	return true
func refazer_sede() -> bool:
	if d.sede.is_empty() or not pagar("gemas", Dados.SEDE_REFAZ): return false
	coletar_cofre()
	d.sede = []; mudou.emit(); salvar()
	return true
func sede_avisa() -> bool:
	for r in Dados.SEDE: for i in 5: if trava_no(r, i) == "": return true
	return false

# ---------- memória dos rivais ----------
func rel(nome: String) -> Dictionary:
	if not d.rel.has(nome): d.rel[nome] = {"v": 0, "d": 0, "h": 0}
	return d.rel[nome]
## Devolve {conta: moedas por vencer quem jurou vingança, ev: [[rival, "furia"|"conta"|"amigo"], ...]}
func premio_conta() -> int: return Dados.premio_diaria(d.liga)
func _lembrar(c: Corrida) -> Dictionary:
	var sai := {"conta": 0, "ev": []}
	# só guardam mágoa os dois que mais apanharam (2 golpes ou mais), um passo por corrida
	var alvos := c.golpes_dei.keys().filter(func(n): return int(c.golpes_dei[n]) >= 2); alvos.sort_custom(func(x, y): return int(c.golpes_dei[x]) > int(c.golpes_dei[y])); alvos = alvos.slice(0, 2)
	for o in c.carros:
		if o.jogador or not Dados.FALAS.has(o.nome): continue
		var r := rel(o.nome); var ganhei: bool = o.colocacao > c.eu.colocacao; var g := int(c.golpes_dei.get(o.nome, 0))
		var antes := int(r.h)
		if ganhei: r.v += 1
		else: r.d += 1
		if c.quebrou_tregua.has(o.nome): r.h -= 2
		elif o.nome in alvos: r.h -= 1
		elif c.tregua_ok.has(o.nome): r.h += 1
		elif ganhei and c.eu.colocacao <= 3 and randf() < .5: r.h += 1      # vitória limpa rende respeito
		elif r.h != 0 and randf() < .35: r.h -= signi(r.h)                    # com o tempo, esfria
		r.h = clampi(r.h, -3, 3)
		if int(r.get("c", 0)) == 1 and ganhei:       # conta acertada: paga e acalma
			r.c = 0; r.h = -1; sai.conta += premio_conta(); sai.ev.append([o.nome, "conta"])
		elif r.h <= -2 and antes > -2: r.c = 1; sai.ev.append([o.nome, "furia"])
		elif r.h >= 2 and int(r.get("a", 0)) == 0: r.a = 1; d.fichas += 1; sai.ev.append([o.nome, "amigo"])
	return sai
