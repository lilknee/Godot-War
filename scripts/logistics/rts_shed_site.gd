class_name RtsShedSite
extends RefCounted





























static var jar_on: bool = not UserArgs.args.has("--oldshedjar")
static var site_on: bool = not UserArgs.args.has("--oldshedsite")




static var pad_order_on: bool = not UserArgs.args.has("--oldpadorder")


const HANDS_R: = 90.0

const HANDS_MIN: = 4

const MOVE_AFTER: = 60.0
const MOVE_GAP: = 20.0

var econ = null
var cmd = null

var _due: = {}

var _work: = {}

var _moved_t: = {}

var _by_hands: = {}
var _moved: = {}
var placed_by_hands: = 0
var moved_n: = 0


func setup(e) -> void :
	econ = e
	cmd = e.cmd





static func jar_key(what: String) -> String:
	if not jar_on:
		return what
	var i: = what.find(" (")
	return what.substr(0, i) if i > 0 else what




func factory_due(team: int, due_now: bool) -> bool:
	if not jar_on or cmd == null:
		return due_now
	if cmd.net.facility_count(team, Facility.Kind.FACTORY) > 0:
		_due.erase(team)
		return due_now
	if due_now:
		_due[team] = true
	return due_now or _due.has(team)



func held(team: int) -> float:
	if not jar_on or cmd == null or not _due.has(team):
		return 0.0
	if cmd.net.facility_count(team, Facility.Kind.FACTORY) > 0 or cmd._staking(team, Facility.Kind.FACTORY):
		return 0.0
	var j: Dictionary = econ._jar.get(team, {})
	if jar_key(String(j.get("what", ""))) != "the factory":
		return 0.0
	return float(j.get("v", 0.0))





func hands(team: int, at: Vector3) -> int:
	var n: = 0
	for s in cmd.game.soldiers:
		if s == null or not is_instance_valid(s) or s.team != team or s.dead or s.downed:
			continue
		var p: Vector3 = s.global_position
		if Vector2(p.x - at.x, p.z - at.z).length() <= HANDS_R:
			n += 1
	return n



static func theirs_near(c, team: int, at: Vector3, r: float) -> bool:
	var pic = c._pic(team)
	if pic == null:
		return false
	for m: Dictionary in pic.bases.values():
		if Vector2((m.at as Vector3).x - at.x, (m.at as Vector3).z - at.z).length() <= r:
			return true
	for m: Dictionary in pic.sheds.values():
		if Vector2((m.at as Vector3).x - at.x, (m.at as Vector3).z - at.z).length() <= r:
			return true
	return false



func _fought(team: int, f: Fob) -> bool:
	cmd.base_contested(team, f)
	return cmd._now() - float(cmd._fought.get(f.get_instance_id(), - INF)) < RtsCommander.HUB_QUIET



func _base_of(team: int, at: Vector3) -> Fob:
	var best: Fob = null
	var bd: = INF
	for f: Fob in cmd.net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0 or not cmd.net.is_live(f):
			continue
		var d: float = Vector2(f.global_position.x - at.x, f.global_position.z - at.z).length()
		if d < bd:
			bd = d
			best = f
	return best




func site(team: int, kind: int, at: Vector3) -> Vector3:
	if not site_on or cmd == null or kind == Facility.Kind.SILO or kind == Facility.Kind.MEDIC_TENT:
		return at
	var was: Fob = _base_of(team, at) if at != Vector3.INF else null
	if was != null and hands(team, was.global_position) >= HANDS_MIN:
		return at
	var p: = better(team, kind, was)
	if p == Vector3.INF:
		return at
	placed_by_hands += 1
	_by_hands[team] = int(_by_hands.get(team, 0)) + 1
	if cmd.game.get("_log") == true or OS.get_cmdline_user_args().has("--shedsitelog"):
		print("[shedsite] %s %s behind its hands at (%.0f,%.0f): %s" % [Game.TEAM_NAME[team], 
			Facility.KIND_NAME[kind], p.x, p.z, ("not by the base at (%.0f,%.0f), %d hands there" % [
				was.global_position.x, was.global_position.z, hands(team, was.global_position)]) if was != null
			else "the old choice had no legal spot"])
	return p




func better(team: int, kind: int, not_this: Fob) -> Vector3:
	var keep_off: float = RtsCommander.HUB_THEIRS_R * maxf(RtsSettings.i().ai_shed_safe, 0.0)
	var cands: Array = []
	for f: Fob in cmd.net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0 or not cmd.net.is_live(f)\
		or f == not_this:
			continue
		var n: = hands(team, f.global_position)
		if n < HANDS_MIN or _fought(team, f):
			continue
		cands.append([n, f])
	cands.sort_custom( func(a, b) -> bool: return int(a[0]) > int(b[0]))
	for c in cands:
		var p: Vector3 = cmd._ring_site(team, kind, [c[1]], keep_off)
		if p != Vector3.INF:
			return p
	return Vector3.INF





func _done(f: Facility) -> float:
	var tr = cmd.game.get("trench")
	if tr == null or f.site_cell.x <= -9000:
		return 0.0
	return float(tr.work_progress(f.site_cell))




func step(team: int) -> void :
	if not site_on or cmd == null:
		return
	var now: float = cmd._now()
	for fac in cmd.net.facilities.duplicate():
		if not is_instance_valid(fac) or fac.team != team or fac.built or fac.hp <= 0.0:
			continue
		var f: = fac as Facility
		if f.kind == Facility.Kind.SILO or f.kind == Facility.Kind.MEDIC_TENT:
			continue
		var id: int = f.get_instance_id()
		var done: = _done(f)
		var rec: Array = _work.get(id, [])
		if rec.is_empty() or done > float(rec[0]) + 0.001 or f.builders > 0:
			_work[id] = [done, now]
			continue
		if now - float(rec[1]) < MOVE_AFTER or now - float(_moved_t.get(team, - INF)) < MOVE_GAP:
			continue
		var was: = _base_of(team, f.global_position)
		if was != null and hands(team, was.global_position) >= HANDS_MIN:
			continue
		if better(team, f.kind, was) == Vector3.INF:
			continue
		_work.erase(id)
		_moved_t[team] = now
		moved_n += 1
		_moved[team] = int(_moved.get(team, 0)) + 1
		var back: float = float(Facility.cost(f.kind))
		print("[shedsite] %s calls off its %s at (%.0f,%.0f): nobody on it for %d s, %.0f%% built; %.0f back, to go where its men are" % [
			Game.TEAM_NAME[team], Facility.KIND_NAME[f.kind], f.global_position.x, f.global_position.z, 
			roundi(now - float(rec[1])), done * 100.0, back])
		cmd.net.on_facility_lost(f)
		cmd.net.credit(team, back)
	for id in _work.keys():
		if not is_instance_valid(instance_from_id(id)):
			_work.erase(id)



func summary(team: int) -> String:
	var h: = int(_by_hands.get(team, 0))
	var m: = int(_moved.get(team, 0))
	if h == 0 and m == 0:
		return ""
	return " | sheds by hands %d moved %d" % [h, m]




static func pad_order(pads: Array) -> void :
	if not pad_order_on or pads.size() < 2:
		return
	var keyed: Array = []
	for i in pads.size():
		var p = pads[i]
		var r: = 2
		if p is Fob:
			r = 3 if bool(p.post) else 0
		elif int(p.kind) == Facility.Kind.FACTORY:
			r = 1
		keyed.append([r, i, p])
	keyed.sort_custom( func(a: Array, b: Array) -> bool:
		return int(a[0]) < int(b[0]) or (int(a[0]) == int(b[0]) and int(a[1]) < int(b[1])))
	for i in pads.size():
		pads[i] = keyed[i][2]
