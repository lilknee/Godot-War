class_name RtsTos
extends RefCounted





























static var enabled: = not UserArgs.args.has("--noaitos")

const EXP_V2: = preload("res://scripts/logistics/exp_v2.gd")


const MIN_BASES: = 2

const POINTS: = 3


const PER_TARGET: = 3


const SAFE: = TosRocket.T_BLAST + 11.0


const PREP_FAR: = 120.0

const MEMORY: = 60.0

const GAP: = 26.0


static var stats: = {}

static var _burned: = {}


static func _stat(team: int, k: String, n: = 1) -> void :
	var st: Dictionary = stats.get(team, {})
	st[k] = int(st.get(k, 0)) + n
	stats[team] = st





static func want(cmd, team: int) -> int:
	if not enabled or not TosLauncher.enabled or cmd == null:
		return 0
	if not Faction.fields(Game.faction_of(team), Vehicle.Kind.TOS):
		return 0
	if int(cmd._bases(team)) < EXP_V2.tos_bases(team, MIN_BASES):
		return 0

	if not EXP_V2.tos_time_ok(cmd, team):
		return 0


	if _grads(cmd, team) < 1 and not RtsCards.tos_alone_on:
		return 0
	if not _worth_burning(cmd, team):
		return 0
	return clampi(int(RtsSettings.i().ai_tos_max), 0, 3)



static func have(cmd, team: int) -> int:
	var n: = 0
	for v: Vehicle in cmd.game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.kind == Vehicle.Kind.TOS:
			n += 1
	for fac: Facility in cmd.net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.kind == Facility.Kind.FACTORY:
			n += fac.queue.count(Vehicle.Kind.TOS)
	return n


static func _grads(cmd, team: int) -> int:
	var n: = 0
	for v: Vehicle in cmd.game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.kind == Vehicle.Kind.GRAD:
			n += 1
	return n



static func _worth_burning(cmd, team: int) -> bool:
	var pic = cmd._pic(team)
	if pic == null:
		return false
	if not (pic.bases as Dictionary).is_empty() or not (pic.sheds as Dictionary).is_empty():
		return true
	for id in pic.works:
		if int((pic.works[id] as Dictionary).get("team", team)) != team:
			return true
	return false




static func answer(cmd, team: int, hold: float) -> bool:
	var w: = want(cmd, team)
	if w <= 0:
		return false
	var h: = have(cmd, team)
	if w <= h:
		return false
	if not cmd._can_produce(team, Facility.Kind.FACTORY, Vehicle.Kind.TOS):
		return false
	if not cmd._order_unit(team, Facility.Kind.FACTORY, Vehicle.Kind.TOS, 
			hold + float(cmd._lorry_hold(team))):
		return false
	_stat(team, "bought")
	var notes = cmd.get("_last_note")
	if notes is Dictionary:
		notes[team] = "a TOS-1A, for the ground it cannot take: %d of %d" % [h + 1, w]
	return true






static func plan(fires, v: Vehicle, assaults: Array, now: float) -> bool:
	if not enabled or fires == null or v == null or not (v.launcher is TosLauncher):
		return false
	var l: = v.launcher as TosLauncher
	if not l.ready() or l.rounds <= l.reserve_rounds:
		return false
	_forget(now)
	var targets: Array = []
	var prep: = false

	for job in assaults:
		var at: Vector3 = job.at
		var bk: Vector3 = fires._bunker_near(v.team, at)
		if bk != Vector3.INF:
			at = bk
		var near: float = fires._nearest_friendly_distance(v.team, at)
		if near < SAFE or near > PREP_FAR:
			continue
		if _add(targets, at, l, fires, v.team, now):
			prep = true
		if targets.size() >= POINTS:
			break

	if targets.is_empty():
		var pic = fires.pictures.get(v.team)
		if pic != null:
			for id in pic.works:
				var w: Dictionary = pic.works[id]
				if int(w.get("team", v.team)) != v.team:
					_add(targets, w.at, l, fires, v.team, now)
				if targets.size() >= POINTS:
					break
			if targets.size() < POINTS:
				for id in pic.sheds:
					_add(targets, pic.sheds[id].at, l, fires, v.team, now)
					if targets.size() >= POINTS:
						break
			if targets.size() < POINTS:
				for id in pic.bases:
					_add(targets, pic.bases[id].at, l, fires, v.team, now)
					if targets.size() >= POINTS:
						break
			if targets.size() < POINTS:
				for k in _knots(pic):
					_add(targets, k, l, fires, v.team, now)
					if targets.size() >= POINTS:
						break
	if targets.is_empty():
		return false

	var pts: Array = []
	for t: Vector3 in targets:
		for p: Vector3 in TosLauncher.around(t, PER_TARGET):
			if _clear(p, l, fires, v.team):
				pts.append(p)
	if pts.is_empty() or not l.fire_plan(pts):
		return false
	for t in targets:
		_burned[_key(t)] = now
	_stat(v.team, "plans")
	_stat(v.team, "points", pts.size())
	if prep:
		_stat(v.team, "prep")
	return true



static func _clear(at: Vector3, l: TosLauncher, fires, team: int) -> bool:
	return l.refusal(at) == "" and fires._nearest_friendly_distance(team, at) >= SAFE\
	and not Surrender.holds_fire(fires.game, team, at, TosRocket.T_LETHAL + 10.0)




static func _add(targets: Array, at: Vector3, l: TosLauncher, fires, team: int, now: float) -> bool:
	if at == Vector3.INF:
		return false
	if _burned.has(_key(at)) and now - float(_burned[_key(at)]) < MEMORY:
		return false
	for p: Vector3 in targets:
		if p.distance_to(at) < GAP:
			return false
	if not _clear(at, l, fires, team):
		return false
	targets.append(at)
	return true



static func _knots(pic) -> Array:
	var out: Array = []
	var cs: Array = pic.contact_list()
	for c in cs:
		var n: = 0
		for o in cs:
			if (o.pos as Vector3).distance_to(c.pos) < 14.0:
				n += 1
		if n >= 4:
			out.append(c.pos)
	return out


static func _key(at: Vector3) -> Vector2i:
	return Vector2i(int(round(at.x / 10.0)), int(round(at.z / 10.0)))


static func _forget(now: float) -> void :
	for k in _burned.keys():
		if now - float(_burned[k]) > MEMORY:
			_burned.erase(k)


static func report(team: int) -> String:
	var st: Dictionary = stats.get(team, {})
	if st.is_empty():
		return ""
	return " tos[bought=%d plans=%d points=%d prep=%d]" % [int(st.get("bought", 0)), 
		int(st.get("plans", 0)), int(st.get("points", 0)), int(st.get("prep", 0))]
