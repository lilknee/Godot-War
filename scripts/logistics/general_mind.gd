class_name GeneralMind
extends RefCounted































const LOG_KEEP: = 40

const SEEN_EVERY: = 10.0

const PLAN_WORDS: = {"PROBE": "a look at", "RAID": "a raid on", "ASSAULT": "an assault on", 
	"ARMOUR": "an armoured attack on", "AIRBORNE": "an air assault on", "COMBINED": "a combined attack on"}
const PHASE_WORDS: = ["forming up", "on the march", "attacking", "holding what it took"]
const TARGET_WORDS: = {"heat": "the ground where they were last seen", "gate": "their start", 
	"sweep": "the ground round their start", "guns": "their mortar line", "town": "the town", 
	"shed": "one of their buildings", "base": "one of their bases", "ground": "open ground", "struct": "one of their bases"}
const TAG_WORDS: = {"ARMOUR_HEAVY": "they bring a lot of armour", "AIR": "they fly", "STATIC": "they sit still", 
	"RAIDER": "they hunt my lorries", "RUSHER": "they come early", "TURTLE": "they stay behind their defences", 
	"ARTY": "they have guns", "DRONES": "they use drones"}
const PART_WORDS: = ["the fire trench", "the gun positions", "the wire", "the obstacles", "the works behind", 
	"the last works", "nothing more"]

var cmd = null
var game: Node = null
var _rx: RegEx = null

var _log: = {}

var _was: = {}

var _said_n: = {}

var _snap: = {}

var _seen: = {}


func setup(c) -> void :
	cmd = c
	game = c.game if c != null else null
	_rx = RegEx.new()
	_rx.compile("^(\\*?)([A-Z]+) (.+) (-?[0-9.]+) \\(val (-?[0-9.]+) odds (inf|-?[0-9.]+)/(-?[0-9.]+) intel (-?[0-9.]+)\\)$")


func _clock() -> float:
	if game == null or not is_instance_valid(game):
		return 0.0
	var v: Variant = game.get("_round_t")
	return float(v) if v != null else 0.0


static func clock_words(secs: float) -> String:
	var s: int = maxi(int(secs), 0)
	@warning_ignore("integer_division")
	return "%d:%02d" % [s / 60, s % 60]



static func cap(text: String) -> String:
	return text.substr(0, 1).to_upper() + text.substr(1) if text != "" else text


static func target_words(name: String) -> String:
	if name.begins_with("point "):
		return name
	return String(TARGET_WORDS.get(name, name))



static func place_words(text: String) -> String:
	var at: = text.find("(")
	if at < 0 or text.find(")", at) < 0:
		return text
	var inside: = text.substr(at, text.find(")", at) - at + 1)
	if inside.find(", ") >= 0 or inside.count(",") != 1:
		return text
	return text.replace(inside, inside.replace(",", ", "))


static func plan_words(plan: String) -> String:
	return String(PLAN_WORDS.get(plan, plan.to_lower() + " on"))




func parse_why(why: String) -> Dictionary:
	var lead: = ""
	var body: = why.strip_edges()
	for _i in 3:
		if not (body.begins_with("build up") or body.begins_with("look first") or body.begins_with("idle ")):
			break
		var cut: = body.find(": ")
		if cut < 0:
			lead = (lead + "; " + body) if lead != "" else body
			body = ""
			break
		lead = (lead + "; " + body.substr(0, cut)) if lead != "" else body.substr(0, cut)
		body = body.substr(cut + 2)
	var rows: Array = []
	if body != "" and _rx != null:
		for part: String in body.split(" | ", false):
			var m: RegExMatch = _rx.search(part.strip_edges())
			if m == null:
				continue
			var r: String = m.get_string(6)
			rows.append({"best": m.get_string(1) == "*", "plan": m.get_string(2), "target": m.get_string(3), 
				"score": m.get_string(4).to_float(), "val": m.get_string(5).to_float(), 
				"ratio": INF if r == "inf" else r.to_float(), "want": m.get_string(7).to_float(), 
				"intel": m.get_string(8).to_float()})
	return {"lead": lead, "rows": rows}


static func _know_words(intel: float) -> String:
	if intel < 0.35:
		return "I hardly know the place."
	if intel < 0.7:
		return "I know the place in part."
	return "I know the place well."


static func _odds_words(ratio: float, want: float) -> String:
	if is_inf(ratio):
		return "Nobody is believed there."
	if ratio >= want:
		return "My odds there are %.1f to 1 and I want %.1f." % [ratio, want]
	return "My odds there are only %.1f to 1 and I want %.1f." % [ratio, want]



static func roles_words(roles: String) -> String:
	var names: = {"sec": "section", "tech": "technical", "armour": "tank", "carrier": "carrier", "mortar": "mortar", 
		"drone": "drone team", "gun": "battery", "hind": "aircraft"}
	var bits: = roles.strip_edges().split(" ", false)
	var out: = PackedStringArray()
	var i: = 0
	while i + 1 < bits.size():
		var n: = int(String(bits[i]))
		var what: = String(names.get(String(bits[i + 1]), String(bits[i + 1])))
		out.append("%d %s%s" % [n, what, "" if n == 1 else "s"])
		i += 2
	return ", ".join(out) if not out.is_empty() else roles



static func gate_words(gate: String) -> String:
	if gate == "":
		return ""
	if gate.begins_with("odds "):
		var bits: = gate.substr(5).split(" of ")
		if bits.size() == 2:
			var have: float = String(bits[0]).to_float()
			var want: float = String(bits[1]).to_float()
			return ("its odds are %.1f to 1 and it goes at %.1f" % [have, want]) if have < want\
			else ("it has its odds, %.1f to 1" % have)
	if gate.begins_with("gathering "):
		return "its men are still coming in (%s there)" % gate.substr(10)
	if gate.begins_with("too few"):
		return "too few men yet %s" % gate.substr(8)
	if gate.begins_with("waiting for its "):
		return "waiting for its %s" % roles_words(gate.substr(16))
	if gate == "nobody believed there":
		return "nobody is believed there, so it goes"
	if gate == "a look":
		return "it only goes to look"
	return gate


func _men_and_hulls(team: int) -> Array:
	var men: = 0
	for sq in cmd._my_squads(team):
		if is_instance_valid(sq):
			men += (sq.alive() as Array).size()
	var hulls: = 0
	if cmd.brain != null:
		hulls = (cmd.brain._fighting_hulls(team) as Array).size()


	var all_men: = 0
	var game = cmd.game
	if game != null and is_instance_valid(game):
		for s in game.soldiers:
			if is_instance_valid(s) and not s.dead and int(s.team) == team:
				all_men += 1
	return [men, hulls, maxi(all_men, men)]


func _believed(team: int) -> Array:
	var men: = 0.0
	var hulls: = 0.0
	if cmd.brain != null and cmd.brain.intel != null:
		var mix: Dictionary = cmd.brain.intel.mix_all(team)
		for r in mix:
			if int(r) >= RtsEstimator.Role.TANK and int(r) != RtsEstimator.Role.NONE:
				hulls += float(mix[r])
			else:
				men += float(mix[r])
	return [men, hulls]


func _seen_share(team: int) -> float:
	var have: Array = _seen.get(team, [])
	var now: = SimClock.ms() * 0.001
	if have.size() == 2 and now - float(have[1]) < SEEN_EVERY:
		return float(have[0])
	var pic = cmd._pic(team)
	var v: float = float(pic.explored_fraction()) if pic != null else 0.0
	_seen[team] = [v, now]
	return v


static func _count_words(n: float, one: String, many: String) -> String:
	var k: = roundi(n)
	if k <= 0:
		return "no %s" % many
	return "%d %s" % [k, one if k == 1 else many]




func observe(team: int) -> Dictionary:
	if cmd == null or not is_instance_valid(cmd) or not cmd.runs(team):
		return {}

	var p = cmd.generals.get(team)
	if p == null:
		return {}
	var brain = cmd.brain
	var now_lines: Array = []
	var mine: Array = _men_and_hulls(team)
	var theirs: Array = _believed(team)
	var losing: bool = brain != null and bool(brain.losing(team))
	var seen: float = _seen_share(team)
	var of_theirs: = "I believe they have about %s and %s" % [_count_words(float(theirs[0]), "man", "men"), 
		_count_words(float(theirs[1]), "fighting vehicle", "fighting vehicles")]
	if roundi(float(theirs[0])) <= 0 and roundi(float(theirs[1])) <= 0:
		of_theirs = "I have seen nothing of theirs yet"

	var my_men: = _count_words(float(mine[2]), "man", "men")
	if int(mine[2]) > int(mine[0]):
		my_men += " (%d of them in sections I can send)" % int(mine[0])
	now_lines.append({"k": "estimate", "head": "THE ESTIMATE", "text": "I have %s and %s. %s; I have seen %d%% of the map.%s" % [
		my_men, _count_words(float(mine[1]), "fighting vehicle", "fighting vehicles"), of_theirs, 
		roundi(seen * 100.0), " By the points and bases held, I think I am losing." if losing else ""]})

	var why: String = String(brain.explain(team)) if brain != null else ""
	var pw: Dictionary = parse_why(why)
	var rows: Array = pw.rows
	var best: = {}
	for r: Dictionary in rows:
		if bool(r.best):
			best = r
			break
	var lead: = String(pw.lead)
	var effort: = ""
	if lead.begins_with("build up"):
		effort = "Nothing I can win yet, so I am building up."
		if not best.is_empty():
			effort += " The best there is: %s %s. %s" % [plan_words(String(best.plan)), 
				target_words(String(best.target)), _odds_words(float(best.ratio), float(best.want))]
	elif not best.is_empty() and String(best.plan) == "PROBE":
		effort = "A look at %s: I do not know enough of it to attack yet." % target_words(String(best.target))
	elif not best.is_empty():
		effort = "%s %s. I rate it %.2f. %s %s" % [cap(plan_words(String(best.plan))), 
			target_words(String(best.target)), float(best.score), _odds_words(float(best.ratio), float(best.want)), 
			_know_words(float(best.intel))]
		if lead.begins_with("look first"):
			effort += " A look goes first."
		elif lead.begins_with("idle "):
			effort += " My army had stood idle, so it goes now."
	elif why == "nothing to choose from" or why == "-" or why == "":
		effort = "Nothing to choose from yet."
	else:
		effort = why
	now_lines.append({"k": "effort", "head": "HIS MAIN EFFORT", "text": effort})
	var others: = PackedStringArray()
	var rival: = false
	for r: Dictionary in rows:
		if r != best and others.size() < 2:
			others.append("%s %s (I rate it %.2f)" % [plan_words(String(r.plan)), target_words(String(r.target)), float(r.score)])
			if not best.is_empty() and float(r.score) > float(best.score):
				rival = true
	if not others.is_empty():
		var weighed: = cap("; ".join(others)) + "."

		if rival:
			weighed += " I am staying with my plan: another has to be %.2f times as good before I change." % float(RtsSettings.i().ai_switch)
		now_lines.append({"k": "weighed", "head": "ALSO WEIGHED", "text": weighed})

	var groups_now: = {}
	var force = cmd.war.force if cmd.war != null else null
	if force != null:
		for g: Dictionary in force._groups.get(force._k(team), []):
			var gid: = int(g.get("id", 0))
			var plan: = String(RtsForce.PLAN_NAME[clampi(int(g.get("plan", 0)), 0, RtsForce.PLAN_NAME.size() - 1)])
			var ph: int = clampi(int(g.get("phase", 0)), 0, PHASE_WORDS.size() - 1)

			var what: = "%s %s" % [plan_words(plan), place_words(String(force._tname(g.target)))]
			var text: = "%s: %s, %d of %d men" % [cap(what), String(PHASE_WORDS[ph]), int(force._men(g)), 
				int(g.get("men_want", 0))]
			var hulls: int = (g.get("hulls", []) as Array).size()
			if hulls > 0:
				text += " and %d vehicle%s" % [hulls, "" if hulls == 1 else "s"]
			if ph == RtsForce.Phase.FORM:
				var gw: = gate_words(String(g.get("gate", "")))
				if gw != "":
					text += "; %s" % gw
			now_lines.append({"k": "group%d" % gid, "head": "GROUP %d" % gid, "text": text + "."})
			groups_now[gid] = {"phase": ph, "what": what}

	var money: = "%d in the bank, about %+.1f a second." % [roundi(float(cmd.net.balance(team))), float(cmd.income_rate(team))]
	if cmd.economy != null:
		var sv: = String(cmd.economy.saving.get(team, ""))
		if sv != "":
			money += " Saving for %s." % sv
		var ps: Array = cmd.economy.pass_said.get(team, [])
		if ps.size() == 2 and String(ps[1]) != "":
			money += " Last: %s." % String(ps[1])
	now_lines.append({"k": "money", "head": "HIS MONEY", "text": money})

	var eng = cmd.engineer
	var digging: = ""
	if eng != null:
		var f = eng._current.get(team)
		if f != null and is_instance_valid(f):
			var rec: Dictionary = (eng._positions.get(team, {}) as Dictionary).get(f.get_instance_id(), {})
			if not rec.is_empty():
				var open_n: int = int(eng._open_works(team))
				var waiting: = "none of my work is staked on the map now"
				if open_n == 1:
					waiting = "1 piece of work is staked and not yet dug"
				elif open_n > 1:
					waiting = "%d pieces of work are staked and not yet dug" % open_n
				digging = "I am on %s of the position at (%d, %d); %s." % [
					String(PART_WORDS[clampi(int(rec.get("part", 0)), 0, PART_WORDS.size() - 1)]), 
					roundi(f.global_position.x), roundi(f.global_position.z), waiting]
		elif not (eng._positions.get(team, {}) as Dictionary).is_empty():
			digging = "Every position I have planned is staked."
	if digging != "":
		now_lines.append({"k": "spades", "head": "HIS SPADES", "text": digging})

	var tags: Array = []
	var opp = cmd.opponents.get(team)
	if opp != null:
		for t: String in RtsOpponent.TAGS:
			if bool(opp.has(t)):
				tags.append(t)
	if not tags.is_empty():
		var tw: = PackedStringArray()
		for t: String in tags:
			tw.append(String(TAG_WORDS.get(t, t.to_lower())))
		now_lines.append({"k": "them", "head": "WHAT HE MAKES OF THEM", "text": cap(", ".join(tw)) + "."})
	var note: String = String(cmd._last_note.get(team, ""))
	if _group_note(note):
		note = ""
	if note != "":
		now_lines.append({"k": "last", "head": "THE LAST THING", "text": cap(note) + "."})

	var numbers: Array = []
	var s: = RtsSettings.i()
	if brain != null:


		if brain._t0.has(team):
			numbers.append(["The odds he wants for an attack", "%.2f to 1 (a raid %.2f)%s" % [
				float(brain.threshold(team, RtsForce.Plan.ASSAULT)), float(brain.threshold(team, RtsForce.Plan.RAID)), 
				", lowered because he thinks he is losing" if losing else ""]])
		else:
			numbers.append(["The odds he wants for an attack", "%.2f to 1 (a raid %.2f)" % [float(s.ai_attack_ratio), float(s.ai_raid_ratio)]])
		numbers.append(["His doctrine", String((brain.doctrine(team) as Dictionary).get("name", ""))])
	numbers.append(["Kept out of an attack as his reserve", "%d%%" % roundi(float(s.ai_reserve) * 100.0)])
	numbers.append(["He stays with a plan", "%d s, unless another is %.2f times as good" % [roundi(float(s.ai_commit)), float(s.ai_switch)]])
	numbers.append(["He thinks again every", "%.1f s" % float(p.replan)])
	numbers.append(["He notices a thing after", "%d to %d s" % [roundi(float(s.ai_react_min)), roundi(float(s.ai_react_max))]])
	numbers.append(["A group that cannot mass is called off after", "%d s" % roundi(float(s.ai_mass_wait))])
	numbers.append(["A group pulls back", "under odds of %.1f, or with %d%% of it lost" % [float(s.ai_abort_ratio), roundi(float(s.ai_abort_losses) * 100.0)]])

	var was: Dictionary = _was.get(team, {})
	var effort_key: = "%s|%s|%s" % ["build" if lead.begins_with("build up") else "", String(best.get("plan", "")), 
		String(best.get("target", ""))]
	if not was.is_empty():
		if String(was.get("effort", "")) != effort_key:
			_say(team, "New main effort. " + effort)
		if bool(was.get("losing", false)) != losing:
			_say(team, "By the points and bases held, I now think I am losing." if losing else "I no longer think I am losing.")
		var wg: Dictionary = was.get("groups", {})
		for gid: int in groups_now:
			var gn: Dictionary = groups_now[gid]
			if not wg.has(gid):
				_say(team, "Group %d formed for %s." % [gid, String(gn.what)])
			elif int((wg[gid] as Dictionary).phase) != int(gn.phase):
				_say(team, "Group %d (%s) is now %s." % [gid, String(gn.what), String(PHASE_WORDS[int(gn.phase)])])
		for gid: int in wg:
			if not groups_now.has(gid):
				_say(team, "Group %d (%s) is over." % [gid, String((wg[gid] as Dictionary).what)])
		for t: String in tags:
			if not (was.get("tags", []) as Array).has(t):
				_say(team, "I have concluded that %s." % String(TAG_WORDS.get(t, t.to_lower())))
		if note != "" and String(was.get("note", "")) != note:
			_say(team, cap(note) + ".")
	_was[team] = {"effort": effort_key, "losing": losing, "groups": groups_now, "tags": tags, "note": note}
	var snap: = {"team": team, "general": String(p.label()), "now": now_lines, "numbers": numbers, "log": log_lines(team)}
	_snap[team] = snap
	return snap




static func _group_note(note: String) -> bool:
	if note.length() < 3 or note[0] != "F":
		return false
	var i: = 1
	while i < note.length() and note[i] >= "0" and note[i] <= "9":
		i += 1
	return i > 1 and i < note.length() and note[i] == " "


func _say(team: int, text: String) -> void :
	var l: Array = _log.get(team, [])
	l.append({"m": snappedf(_clock(), 0.1), "text": text})
	while l.size() > LOG_KEEP:
		l.pop_front()
	_log[team] = l
	_said_n[team] = int(_said_n.get(team, 0)) + 1



func log_lines(team: int) -> Array:
	var l: Array = (_log.get(team, []) as Array).duplicate()
	l.reverse()
	return l



func said_total(team: int) -> int:
	return int(_said_n.get(team, 0))




func lines_since(team: int, n0: int) -> Array:
	var l: Array = _log.get(team, [])
	var fresh: int = clampi(said_total(team) - n0, 0, l.size())
	return l.slice(l.size() - fresh)



func snapshot(team: int) -> Dictionary:
	return _snap.get(team, {})
