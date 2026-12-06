class_name RtsScud
extends RefCounted























static var enabled: = not UserArgs.args.has("--noaiscud")

const MIN_BASES: = 2
const MAX_STANDING: = 1


const SAFE: = ScudMissile.SAFE

const PREP_FAR: = 260.0

const MEMORY: = 120.0

const KNOT: = 5


static var stats: = {}
static var _hit: = {}


static func _stat(team: int, k: String, n: = 1) -> void :
	var st: Dictionary = stats.get(team, {})
	st[k] = int(st.get(k, 0)) + n
	stats[team] = st





static func want(cmd, team: int) -> int:
	if not enabled or not Vehicle.SCUD_HULL.enabled or cmd == null:
		return 0
	if not Faction.fields(Game.faction_of(team), Vehicle.Kind.SCUD):
		return 0
	if int(cmd._bases(team)) < MIN_BASES:
		return 0
	if not _worth_a_missile(cmd, team):
		return 0
	return MAX_STANDING



static func have(cmd, team: int) -> int:
	var n: = 0
	for v: Vehicle in cmd.game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.kind == Vehicle.Kind.SCUD:
			n += 1
	for fac: Facility in cmd.net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.kind == Facility.Kind.FACTORY:
			n += fac.queue.count(Vehicle.Kind.SCUD)
	for c: Dictionary in cmd.net._calls.get(team, []):
		if int(c.get("kind", -1)) == Vehicle.Kind.SCUD:
			n += 1
	return n



static func _worth_a_missile(cmd, team: int) -> bool:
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
	if not cmd._can_produce(team, Facility.Kind.FACTORY, Vehicle.Kind.SCUD):
		return false
	if not cmd._order_unit(team, Facility.Kind.FACTORY, Vehicle.Kind.SCUD, hold + float(cmd._lorry_hold(team))):
		return false
	_stat(team, "bought")
	var notes = cmd.get("_last_note")
	if notes is Dictionary:
		notes[team] = "a Scud, for the bases and sheds it has seen: %d of %d" % [h + 1, w]
	return true






static func plan(fires, v: Vehicle, assaults: Array, now: float) -> bool:
	if not enabled or fires == null or v == null or not (v.launcher is ScudLauncher):
		return false
	var l: = v.launcher as ScudLauncher
	if not l.ready() or l.stance != ScudLauncher.Stance.TRAVEL or v.has_orders():
		return false
	_forget(now)
	var pic = fires.pictures.get(v.team)
	var at: = Vector3.INF
	var why: = ""
	if pic != null:
		for id in pic.bases:
			if _ok(pic.bases[id].at, l, fires, v.team, now):
				at = pic.bases[id].at
				why = "base"
				break
		if at == Vector3.INF:
			for id in pic.sheds:
				if _ok(pic.sheds[id].at, l, fires, v.team, now):
					at = pic.sheds[id].at
					why = "shed"
					break
	if at == Vector3.INF:
		for job in assaults:
			var p: Vector3 = job.at
			var near: float = fires._nearest_friendly_distance(v.team, p)
			if near >= SAFE and near <= PREP_FAR and _ok(p, l, fires, v.team, now):
				at = p
				why = "prep"
				break
	if at == Vector3.INF and pic != null:
		for k in _knots(pic):
			if _ok(k, l, fires, v.team, now):
				at = k
				why = "knot"
				break
	if at == Vector3.INF:
		return false
	if not l.fire_mission(at, ScudLauncher.SCUD_SHEAF):
		return false
	_hit[_key(at)] = now
	_stat(v.team, "launches")
	_stat(v.team, why)
	return true



static func _ok(at: Vector3, l: ScudLauncher, fires, team: int, now: float) -> bool:
	if at == Vector3.INF:
		return false
	if _hit.has(_key(at)) and now - float(_hit[_key(at)]) < MEMORY:
		return false
	return l.refusal(at) == "" and fires._nearest_friendly_distance(team, at) >= SAFE\
	and not Surrender.holds_fire(fires.game, team, at, ScudMissile.BLAST + 10.0)



static func _knots(pic) -> Array:
	var out: Array = []
	var cs: Array = pic.contact_list()
	for c in cs:
		var n: = 0
		for o in cs:
			if (o.pos as Vector3).distance_to(c.pos) < ScudMissile.LETHAL:
				n += 1
		if n > KNOT:
			out.append(c.pos)
	return out


static func _key(at: Vector3) -> Vector2i:
	return Vector2i(int(round(at.x / 20.0)), int(round(at.z / 20.0)))


static func _forget(now: float) -> void :
	for k in _hit.keys():
		if now - float(_hit[k]) > MEMORY:
			_hit.erase(k)


static func report(team: int) -> String:
	var st: Dictionary = stats.get(team, {})
	if st.is_empty():
		return ""
	return " scud[bought=%d launches=%d base=%d shed=%d prep=%d knot=%d]" % [int(st.get("bought", 0)), 
		int(st.get("launches", 0)), int(st.get("base", 0)), int(st.get("shed", 0)), int(st.get("prep", 0)), 
		int(st.get("knot", 0))]
