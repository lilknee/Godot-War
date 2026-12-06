class_name GeneralStrategy
extends RefCounted



























static var on: bool = not UserArgs.args.has("--nogeneralstrategy")


const SQUAD_CARDS: = preload("res://scripts/logistics/squad_cards.gd")


static var _cmd_id: = 0

static var _medic: = {}

static var counts: = {}

static var words: = {}


static func _fresh(cmd) -> void :
	var id: int = (cmd as Object).get_instance_id() if cmd != null else 0
	if id != _cmd_id:
		_cmd_id = id
		_medic.clear()
		counts.clear()
		words.clear()



static func of(cmd, team: int) -> CommanderPersonality:
	if cmd == null:
		return null
	return cmd.general(team) as CommanderPersonality



static func w(p: CommanderPersonality, key: StringName, off: float) -> float:
	if not on or p == null:
		return off
	return float(p.get(key))



static func w_of(cmd, team: int, key: StringName, off: float) -> float:
	return w(of(cmd, team), key, off)



static func note(cmd, team: int, what: String, n: = 1) -> void :
	_fresh(cmd)
	var c: Dictionary = counts.get(team, {})
	c[what] = int(c.get(what, 0)) + n
	counts[team] = c


static func count(team: int, what: String) -> int:
	return int((counts.get(team, {}) as Dictionary).get(what, 0))









static func medic_ok(cmd, team: int, kind: String, alive: int) -> bool:
	var p: = of(cmd, team)
	if not on or p == null or (p.medic_rebuy <= 0.0 and p.medic_most <= 0):
		return true
	_fresh(cmd)
	var mine: Dictionary = _medic.get(team, {})
	var l: Dictionary = mine.get(kind, {"bought": 0, "alive": 0, "lost": 0, "lost_t": - INF})
	var now: float = cmd._now()
	if alive < int(l.alive):
		l.lost = int(l.lost) + int(l.alive) - alive
		l.lost_t = now
	l.alive = alive
	mine[kind] = l
	_medic[team] = mine
	if p.medic_most > 0 and int(l.bought) >= p.medic_most:
		return false
	if p.medic_rebuy > 0.0 and now - float(l.lost_t) < p.medic_rebuy:
		return false
	return true



static func medic_bought(cmd, team: int, kind: String) -> void :
	var p: = of(cmd, team)
	if not on or p == null or (p.medic_rebuy <= 0.0 and p.medic_most <= 0):
		return
	_fresh(cmd)
	var mine: Dictionary = _medic.get(team, {})
	var l: Dictionary = mine.get(kind, {"bought": 0, "alive": 0, "lost": 0, "lost_t": - INF})
	l.bought = int(l.bought) + 1
	l.alive = int(l.alive) + 1
	mine[kind] = l
	_medic[team] = mine
	note(cmd, team, kind)




static func medic_care(cmd, team: int) -> float:
	return w_of(cmd, team, &"medic_care", 0.0)



static func known_near(cmd, team: int, at: Vector3, r: float) -> bool:
	if cmd == null or r <= 0.0:
		return false
	var pic = cmd._pic(team)
	if pic == null:
		return false
	var r2: = r * r
	for c in pic.contact_list():
		if (c.pos as Vector3).distance_squared_to(at) < r2:
			return true
	for h in pic.hull_list():
		if ((h as Dictionary).at as Vector3).distance_squared_to(at) < r2:
			return true
	return false







static var full_pool_on: bool = UserArgs.args.has("--poolspend") and not UserArgs.args.has("--oldpoolwait")








static func squad_pick(cmd, team: int, unit: int, urgent: bool, mix: Array) -> int:
	if urgent or unit < 0 or cmd == null or w_of(cmd, team, &"squad_save", 0.0) < 0.5:
		return unit



	if full_pool_on and cmd.net != null and SupplyNet.manpower_enabled()\
	and cmd.net.men(team) >= cmd.net.men_max(team) * RtsSettings.i().ai_pool_spend:
		note(cmd, team, "pool_spends")
		return unit
	var w: Array = SQUAD_CARDS.squad_mix(mix)
	var have: Dictionary = SQUAD_CARDS.standing(cmd.game, team)
	var total: = 0.0
	var n: = 0.0
	var ok: Array = [false, false, false]
	for i in 3:
		ok[i] = float(w[i]) > 0.0 and bool(cmd._unit_allowed(team, Facility.Kind.BARRACKS, SQUAD_CARDS.UNIT_BASE + i))
		if ok[i]:
			total += float(w[i])
		n += float(have.get(i, 0))
	if total <= 0.0:
		return unit
	var most: = -1
	var most_gap: = - INF
	for i in 3:
		if not ok[i]:
			continue
		var gap: float = float(w[i]) / total * (n + 1.0) - float(have.get(i, 0))
		if gap > most_gap:
			most_gap = gap
			most = i
	if most < 0 or SQUAD_CARDS.UNIT_BASE + most == unit:
		return unit
	note(cmd, team, "squad_saves")
	return -1







static func summary(cmd, team: int) -> String:
	var p: = of(cmd, team)
	if not on or p == null:
		return ""
	var held: = PackedStringArray()
	var own: = CommanderPersonality.new()
	for k: String in CommanderPersonality.STRATEGY:
		var v: float = float(p.get(k))
		if not is_equal_approx(v, float(own.get(k))):
			held.append("%s=%s" % [k, String.num(v, 2)])
	var c: Dictionary = counts.get(team, {}) if _cmd_id == (cmd as Object).get_instance_id() else {}
	var did: = PackedStringArray()
	for k: String in c:
		did.append("%s=%d" % [k, int(c[k])])
	var more: String = String(words.get(team, "")) if _cmd_id == (cmd as Object).get_instance_id() else ""
	if held.is_empty() and did.is_empty() and more == "":
		return ""
	return " strat[%s%s]%s" % [" ".join(held), (" | " + " ".join(did)) if not did.is_empty() else "", 
		(" " + more) if more != "" else ""]
