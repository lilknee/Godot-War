class_name GeneralLearn
extends RefCounted























const ROSTER: = preload("res://scripts/logistics/general_roster.gd")
const LEAGUE: = "res://scripts/modes/general_league.gd"


const T95: = [6.314, 2.92, 2.353, 2.132, 2.015, 1.943, 1.895, 1.86, 1.833, 1.812, 1.796, 1.782, 1.771, 1.761, 
	1.753, 1.746, 1.74, 1.734, 1.729, 1.725, 1.721, 1.717, 1.714, 1.711, 1.708, 1.706, 1.703, 1.701, 1.699, 1.697]
const T99: = [31.82, 6.965, 4.541, 3.747, 3.365, 3.143, 2.998, 2.896, 2.821, 2.764, 2.718, 2.681, 2.65, 2.624, 
	2.602, 2.583, 2.567, 2.552, 2.539, 2.528, 2.518, 2.508, 2.5, 2.492, 2.485, 2.479, 2.473, 2.467, 2.462, 2.457]


const MIN_PAIRS_SURE: = 4
const MIN_PAIRS_LEAN: = 2

const MIN_FIELD: = 8

const SD_FLOOR: = 0.05

const MIN_MOVED: = 12
const Z_SURE: = 2.576
const Z_LEAN: = 1.645

const TRIALS_FIRST: = 24
const TRIALS_MORE: = 16
const MAX_PICKS: = 5

const CH_MIN_PAIRS: = 5
const CH_MAX_PAIRS: = 16
const CH_T_WIN: = 3.0
const CH_T_LOSE: = -0.5

const WON_AT: = 0.55


static func tcrit(table: Array, n: int) -> float:
	var df: int = maxi(1, n - 1)
	return float(table[mini(df, table.size()) - 1])



static func mean_se(xs: Array) -> Array:
	var n: = xs.size()
	if n == 0:
		return [0.0, 0.0, 0]
	var m: = 0.0
	for x in xs:
		m += float(x)
	m /= float(n)
	if n < 2:
		return [m, 0.0, n]
	var v: = 0.0
	for x in xs:
		v += (float(x) - m) * (float(x) - m)
	v /= float(n - 1)
	var sd: float = maxf(sqrt(v), SD_FLOOR)
	return [m, sd / sqrt(float(n)), n]



static func call_pairs(margins: Array) -> Dictionary:
	var ms: = mean_se(margins)
	var m: = float(ms[0])
	var se: = float(ms[1])
	var n: = int(ms[2])
	if n < MIN_PAIRS_LEAN or se <= 0.0:
		return {"n": n, "mean": snappedf(m, 0.0001), "se": snappedf(se, 0.0001), "t": 0.0, "call": "too early"}
	var t: = m / se
	var said: = "level so far"
	if n >= MIN_PAIRS_SURE and t >= tcrit(T99, n):
		said = "BEATS"
	elif n >= MIN_PAIRS_SURE and t <= - tcrit(T99, n):
		said = "LOSES TO"
	elif t >= tcrit(T95, n):
		said = "leaning ahead of"
	elif t <= - tcrit(T95, n):
		said = "leaning behind"
	return {"n": n, "mean": snappedf(m, 0.0001), "se": snappedf(se, 0.0001), "t": snappedf(t, 0.001), "call": said}



static func call_field(scores: Array) -> String:
	var ms: = mean_se(scores)
	var n: = int(ms[2])
	if n < MIN_FIELD or float(ms[1]) <= 0.0:
		return "too early"
	var t: = (float(ms[0]) - 0.5) / float(ms[1])
	if t >= tcrit(T99, n):
		return "AHEAD OF THE FIELD"
	if t <= - tcrit(T99, n):
		return "BEHIND THE FIELD"
	if t >= tcrit(T95, n):
		return "leaning ahead"
	if t <= - tcrit(T95, n):
		return "leaning behind"
	return "level"



static func legs_of(records: Array) -> Array:
	var out: Array = []
	for r in records:
		if not (r is Dictionary) or not ((r as Dictionary).get("league") is Dictionary):
			continue
		var b: Dictionary = r.league
		if not bool(b.get("counts", false)):
			continue
		var sc: Array = b.get("score", [0.5, 0.5])
		var x: Array = b.get("x", [{}, {}])
		out.append({"j": int(b.j), "kind": String(b.kind), "leg": int(b.leg), "gen": int(b.get("gen", 0)), 
			"ids": [String((b.ids as Array)[0]), String((b.ids as Array)[1])], 
			"names": [String((b.names as Array)[0]), String((b.names as Array)[1])], 
			"score": [float(sc[0]), float(sc[1])], "x": x, "won": String(r.get("outcome", "")) == "won"})
	out.sort_custom( func(a: Dictionary, b: Dictionary) -> bool:
		if int(a.j) != int(b.j):
			return int(a.j) < int(b.j)
		return int(a.leg) < int(b.leg))
	return out



static func pairs_of(legs: Array) -> Dictionary:
	var by: = {}
	for l: Dictionary in legs:
		var d: Dictionary = by.get(int(l.j), {})
		d[int(l.leg)] = l
		by[int(l.j)] = d
	var out: = {}
	for j: int in by:
		var d: Dictionary = by[j]
		if d.has(0) and d.has(1):
			out[j] = [d[0], d[1]]
	return out



static func pair_margin(pair: Array, who: String) -> float:
	var s: = 0.0
	for l: Dictionary in pair:
		s += float((l.score as Array)[0]) if String((l.ids as Array)[0]) == who else float((l.score as Array)[1])
	return s / 2.0 - 0.5



static func table(legs: Array, order: Array) -> Dictionary:
	var lg: Array = []
	for l: Dictionary in legs:
		if String(l.kind) == "L":
			lg.append(l)
	var pairs: = pairs_of(lg)
	var rows: Array = []
	for g: String in order:
		var scores: Array = []
		var wins: = 0
		var w: = 0
		var d: = 0
		var lost: = 0
		var form: = ""
		for l: Dictionary in lg:
			for side in 2:
				if String((l.ids as Array)[side]) == g:
					var sc: = float((l.score as Array)[side])
					scores.append(sc)
					if bool(l.won) and sc >= 0.999:
						wins += 1

					if sc >= WON_AT:
						w += 1
						form += "W"
					elif sc <= 1.0 - WON_AT:
						lost += 1
						form += "L"
					else:
						d += 1
						form += "D"
		var ms: = mean_se(scores)
		var vs: Array = []
		if g != "default":
			var js: Array = pairs.keys()
			js.sort()
			for j: int in js:
				var p: Array = pairs[j]
				var ids: Array = (p[0] as Dictionary).ids
				if ids.has(g) and ids.has("default"):
					vs.append(pair_margin(p, g))
		rows.append({"id": g, "played": int(ms[2]), "wins": wins, "w": w, "d": d, "l": lost, "pts": 3 * w + d, 
			"form": form.right(5), "score": snappedf(float(ms[0]), 0.0001), 
			"se": snappedf(float(ms[1]), 0.0001), "field": call_field(scores), 
			"vs_default": call_pairs(vs) if g != "default" else {}})
	rows.sort_custom( func(a: Dictionary, b: Dictionary) -> bool:
		var ka: float = - float(a.score) if int(a.played) > 0 else 1.0
		var kb: float = - float(b.score) if int(b.played) > 0 else 1.0
		if not is_equal_approx(ka, kb):
			return ka < kb
		return String(a.id) < String(b.id))
	var heads: = {}
	var js2: Array = pairs.keys()
	js2.sort()
	for j: int in js2:
		var p: Array = pairs[j]
		var two: Array = ((p[0] as Dictionary).ids as Array).duplicate()
		two.sort()
		var key: = "%s v %s" % [String(two[0]), String(two[1])]
		var list: Array = heads.get(key, [])
		list.append(pair_margin(p, String(two[0])))
		heads[key] = list
	var head_calls: = {}
	var hk: Array = heads.keys()
	hk.sort()
	for k: String in hk:
		head_calls[k] = call_pairs(heads[k])
	return {"rows": rows, "pairs": pairs.size(), "legs": lg.size(), "heads": head_calls}



static func trials(legs: Array, gen: int, keys: Array) -> Dictionary:
	var tl: Array = []
	var ys: Array = []
	for l: Dictionary in legs:
		if String(l.kind) == "T" and int(l.gen) == gen:
			tl.append(l)
			ys.append(float((l.score as Array)[0]) - 0.5)
	var n: = ys.size()
	var my: = 0.0
	for y in ys:
		my += float(y)
	my = my / float(n) if n > 0 else 0.0
	var v: = 0.0
	if n > 1:
		for y in ys:
			v += (float(y) - my) * (float(y) - my)
		v /= float(n - 1)
	v = maxf(v, SD_FLOOR * SD_FLOOR)
	var steps: Array = []
	for k: String in keys:
		var suu: = 0.0
		var sll: = 0.0
		var sul: = 0.0
		var suy: = 0.0
		var sly: = 0.0
		var nu: = 0
		var nl: = 0
		for i in n:
			var l: Dictionary = tl[i]
			var y: = float(ys[i])
			var x0: = int(((l.x as Array)[0] as Dictionary).get(k, 0))
			var x1: = int(((l.x as Array)[1] as Dictionary).get(k, 0))
			var du: = float((1 if x0 > 0 else 0) - (1 if x1 > 0 else 0))
			var dl: = float((1 if x0 < 0 else 0) - (1 if x1 < 0 else 0))
			suu += du * du
			sll += dl * dl
			sul += du * dl
			suy += du * y
			sly += dl * y
			if du != 0.0:
				nu += 1
			if dl != 0.0:
				nl += 1
		var det: = suu * sll - sul * sul
		var bu: = 0.0
		var bl: = 0.0
		var seu: = 0.0
		var sel: = 0.0
		if det > 1e-09:
			bu = (suy * sll - sly * sul) / det
			bl = (sly * suu - suy * sul) / det
			seu = sqrt(v * sll / det)
			sel = sqrt(v * suu / det)
		else:
			bu = suy / suu if suu > 0.0 else 0.0
			bl = sly / sll if sll > 0.0 else 0.0
			seu = sqrt(v / suu) if suu > 0.0 else 0.0
			sel = sqrt(v / sll) if sll > 0.0 else 0.0
		for part: Array in [[1, bu, seu, nu], [-1, bl, sel, nl]]:
			var b: = float(part[1])
			var se: = float(part[2])
			var moved: = int(part[3])
			var z: float = b / se if se > 0.0 else 0.0
			var said: = "too early"
			if moved >= MIN_MOVED:
				said = "no sign"
				if z >= Z_SURE:
					said = "BETTER"
				elif z >= Z_LEAN:
					said = "leaning better"
				elif z <= - Z_SURE:
					said = "WORSE"
				elif z <= - Z_LEAN:
					said = "leaning worse"
			steps.append({"key": k, "level": int(part[0]), "effect": snappedf(b, 0.0001), "se": snappedf(se, 0.0001), 
				"z": snappedf(z, 0.001), "moved": moved, "call": said})
	return {"legs": n, "spread": snappedf(sqrt(v), 0.0001), "steps": steps}



static func trial_keys() -> Array:
	var keys: Array = []
	for k: String in ROSTER.GENES:

		if not ROSTER.TRIAL.has(k):
			continue
		if (ROSTER.GENES[k] as Dictionary).has("lo") or (ROSTER.GENES[k] as Dictionary).has("hi"):
			keys.append(k)
	keys.sort()
	return keys




static func digest(state: Dictionary, records: Array, order: Array = [], keys: Array = []) -> Dictionary:
	var real: = order.is_empty()
	if order.is_empty():
		order = ROSTER.ids()
	if keys.is_empty():
		keys = trial_keys()
	var st: Dictionary = state.duplicate(true)
	var gen: = int(st.get("gen", 0))
	var legs: = legs_of(records)
	st["table"] = table(legs, order)
	var tr: = trials(legs, gen, keys)
	var log: Array = st.get("log", [])
	var barred: Dictionary = st.get("barred", {})
	var ch: Dictionary = st.get("challenge", {})
	if String(ch.get("id", "")) != "":
		var cl: Array = []
		for l: Dictionary in legs:
			if String(l.kind) == "C" and int(l.gen) == gen and (l.ids as Array).has(String(ch.id)):
				cl.append(l)
		var cp: = pairs_of(cl)
		var js: Array = cp.keys()
		js.sort()
		var margins: Array = []
		for j: int in js:
			margins.append(pair_margin(cp[j], String(ch.id)))
		var res: = call_pairs(margins)
		ch["pairs"] = res
		var verdict: = ""
		var n: = int(res.n)
		if n >= CH_MIN_PAIRS and float(res.t) >= maxf(CH_T_WIN, tcrit(T99, n)):
			verdict = "promoted"
		elif n >= CH_MIN_PAIRS and float(res.t) <= CH_T_LOSE:
			verdict = "dropped"
		elif n >= CH_MAX_PAIRS:
			verdict = "not shown better"
		if verdict == "promoted":
			gen += 1
			log.append({"what": "promoted", "gen": gen, "id": String(ch.id), "picks": ch.get("picks", []), "pairs": res, 
				"legs": legs.size()})
			var cpicks: Array = st.get("champion_picks", [])
			cpicks.append_array(ch.get("picks", []))
			st["champion_picks"] = cpicks
			st["gen"] = gen
			st["promote"] = String(ch.id)
			if real and st.get("challenger") is Dictionary and not (st.challenger as Dictionary).is_empty():
				var c2: Dictionary = (st.challenger as Dictionary).duplicate(true)
				c2["id"] = "champion-%d" % gen
				c2["name"] = "THE CHAMPION %d" % gen
				c2["says"] = "the default with the numbers the league's trials found and a challenge proved"
				st["champion"] = c2
			st["challenger"] = {}
			barred = {}
			ch = {}
			tr = trials(legs, gen, keys)
		elif verdict != "":
			for p: Dictionary in ch.get("picks", []):
				var bk: = "%s:%d" % [String(p.key), int(p.level)]
				barred[bk] = int(barred.get(bk, 0)) + 1
			log.append({"what": verdict, "gen": gen, "id": String(ch.id), "picks": ch.get("picks", []), "pairs": res, 
				"legs": legs.size()})
			st["last_failed_at"] = int(tr.legs)
			st["challenger"] = {}
			ch = {}
	if String(ch.get("id", "")) == "":
		var need: int = TRIALS_FIRST if not st.has("last_failed_at") else int(st.last_failed_at) + TRIALS_MORE
		if int(tr.legs) >= need:
			var best: = {}
			for s: Dictionary in tr.steps:
				var said: = String(s["call"])
				if said != "BETTER" and said != "leaning better":
					continue
				if int(barred.get("%s:%d" % [String(s.key), int(s.level)], 0)) > 0 and said != "BETTER":
					continue
				if not best.has(String(s.key)) or float(s.z) > float((best[String(s.key)] as Dictionary).z):
					best[String(s.key)] = s
			var picks: Array = best.values()
			picks.sort_custom( func(a: Dictionary, b: Dictionary) -> bool:
				if not is_equal_approx(float(a.z), float(b.z)):
					return float(a.z) > float(b.z)
				return String(a.key) < String(b.key))
			if picks.size() > MAX_PICKS:
				picks.resize(MAX_PICKS)
			if not picks.is_empty():
				var num: = int(st.get("challengers", 0)) + 1
				st["challengers"] = num
				var plist: Array = []
				var x: = {}
				for p: Dictionary in picks:
					plist.append({"key": String(p.key), "level": int(p.level)})
					x[String(p.key)] = int(p.level)
				ch = {"id": "challenger-%d" % num, "picks": plist, "from_legs": int(tr.legs), "pairs": call_pairs([])}
				log.append({"what": "challenger", "gen": gen, "id": String(ch.id), "picks": plist, "legs": legs.size()})
				if real:
					var champ: Dictionary = st.get("champion", {})
					if champ.is_empty():
						champ = ROSTER.general("default")
					var made: Dictionary = load(LEAGUE).moved(champ, x, String(ch.id), "THE CHALLENGER %d" % num)
					made["says"] = "%s with the %d steps the trials lean toward" % [String(champ.get("name", "THE DEFAULT")), plist.size()]
					st["challenger"] = made

	var firsts: Array = []
	for l: Dictionary in legs:
		firsts.append(float((l.score as Array)[0]))
	var sm: = mean_se(firsts)
	st["seat"] = {"n": int(sm[2]), "mean": snappedf(float(sm[0]), 0.0001), "se": snappedf(float(sm[1]), 0.0001)}
	st["trials"] = tr
	st["challenge"] = ch
	st["barred"] = barred
	while log.size() > 60:
		log.pop_front()
	st["log"] = log
	st["legs"] = legs.size()
	return st







static func name_of(id: String, state: Dictionary = {}) -> String:
	if ROSTER.ROSTER.has(id):
		return String(ROSTER.ROSTER[id].name)
	for part: String in ["champion", "challenger"]:
		var g: Dictionary = state.get(part, {})
		if String(g.get("id", "")) == id:
			return String(g.get("name", id))
	return id.to_upper()



static func step_words(key: String, level: int, base: Dictionary = {}) -> String:
	if not ROSTER.GENES.has(key):
		return "%s %s" % [key, "lower" if level < 0 else "higher"]
	var spec: Dictionary = ROSTER.GENES[key]
	var own: = float(ROSTER.default_of(key))
	var to: = float(spec.get("lo", own)) if level < 0 else float(spec.get("hi", own))
	var book: Dictionary = base.get("dials" if ROSTER.is_dial(key) else "fields", {})
	var from: = float(book.get(key, own))
	return "%s: %s (%s where he has %s)" % [String(spec.says), "LOWER" if to < own else "HIGHER", 
		num(float(ROSTER.fit(key, from + (to - own)))), num(from)]


static func num(v: float) -> String:
	if absf(v - round(v)) < 0.0005:
		return str(int(round(v)))
	return ("%.2f" % v).trim_suffix("0")



static func page(state: Dictionary) -> String:
	var out: = PackedStringArray()
	var t: Dictionary = state.get("table", {})
	out.append("THE GENERALS' LEAGUE  ·  %d matches counted  ·  generation %d  ·  the champion: %s" % [int(state.get("legs", 0)), 
		int(state.get("gen", 0)), String((state.get("champion", {}) as Dictionary).get("name", "THE DEFAULT"))])
	out.append("")
	out.append("THE TABLE (a league match scores 1 for a win, 0 for a loss, and between 0.05 and 0.95 by who is ahead when nobody won)")
	out.append("| general | matches | wins | score | against the field | against the default (whole pairs) |")
	out.append("|---|---|---|---|---|---|")
	for r: Dictionary in t.get("rows", []):
		if int(r.played) == 0:
			out.append("| %s | 0 | - | not played yet | - | - |" % name_of(String(r.id), state))
			continue
		var vd: Dictionary = r.get("vs_default", {})
		var vs: = "-"
		if not vd.is_empty():
			vs = "%s, %d pairs, %+.2f" % [String(vd["call"]), int(vd.n), float(vd.mean)] if int(vd.n) > 0 else "not played"
		out.append("| %s | %d | %d | %.2f ± %.2f | %s | %s |" % [name_of(String(r.id), state), int(r.played), int(r.wins), 
			float(r.score), float(r.se), String(r.field), vs])
	var seat: Dictionary = state.get("seat", {})
	if int(seat.get("n", 0)) > 0:
		out.append("")
		out.append("THE SEAT: the side that sits first has scored %.2f ± %.2f over %d matches (a half would be no advantage). Every pair is played from both seats, so it cancels." % [
			float(seat.mean), float(seat.se), int(seat.n)])
	out.append("")
	var tr: Dictionary = state.get("trials", {})
	out.append("WHAT THE TRIALS SAY (%d trial matches this generation; a number's step against leaving it alone)" % int(tr.get("legs", 0)))
	var steps: Array = (tr.get("steps", []) as Array).duplicate()
	steps.sort_custom( func(a: Dictionary, b: Dictionary) -> bool:
		return absf(float(a.z)) > absf(float(b.z)))
	var said: = 0
	var champ: Dictionary = state.get("champion", {})
	for s: Dictionary in steps:
		var c: = String(s["call"])
		if c == "too early" or c == "no sign":
			continue
		out.append("  %s  %+.2f ± %.2f of the score (%d matches)  ·  %s" % [c, float(s.effect), float(s.se), int(s.moved), 
			step_words(String(s.key), int(s.level), champ)])
		said += 1
	if said == 0:
		out.append("  nothing yet: no step stands out from luck")
	out.append("")
	var ch: Dictionary = state.get("challenge", {})
	if String(ch.get("id", "")) != "":
		var pr: Dictionary = ch.get("pairs", {})
		out.append("THE CHALLENGER (%s): the champion with" % String(ch.id))
		for p: Dictionary in ch.get("picks", []):
			out.append("  %s" % step_words(String(p.key), int(p.level), champ))
		out.append("  his challenge so far: %d whole pairs, %+.2f a pair, %s" % [int(pr.get("n", 0)), float(pr.get("mean", 0.0)), 
			String(pr.get("call", "too early"))])
	else:
		out.append("THE CHALLENGER: none yet")
	out.append("")
	out.append("THE LOG")
	for e: Dictionary in state.get("log", []):
		out.append("  %s: %s (generation %d, %d matches counted)" % [String(e.what), String(e.get("id", "")), int(e.get("gen", 0)), int(e.get("legs", 0))])
	return "\n".join(out) + "\n"
