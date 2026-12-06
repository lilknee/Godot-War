class_name GarrisonHunt
extends RefCounted
































static var on: bool = not UserArgs.args.has("--oldgarrisonhunt")
static var log_on: = UserArgs.args.has("--garrisonhuntlog")
static var stats: = {"noted": 0, "begun": 0, "ended_down": 0, "ended_time": 0, "ended_order": 0, "ended_far": 0}
const META: = &"garrison_hunt"

const NEAR_M: = 40.0

const HUNT_S: = 75.0
const KEEP_S: = 120.0

const TELL_S: = 0.8


const AGAIN_S: = 6.0
const AGAIN_TRIES: = 3
const SAME_DOOR_M: = 30.0


static func _now() -> float:
	return float(SimClock.ms()) * 0.001


static func _building(sq: Squad):
	if sq.block_clear != null and sq.block_clear.b != null:
		return sq.block_clear.b
	if sq.breach_at == Vector3.INF or sq.game == null or sq.game.get("arena") == null or sq.game.arena == null:
		return null
	var into: Vector3 = sq.breach_into if sq.breach_into != Vector3.INF else sq.cmd_at
	return sq.game.arena.building_at(into, 0.6)



static func _off_walls(b, p: Vector3) -> float:
	var r: Rect2 = b.rect
	var dx: float = maxf(maxf(r.position.x - p.x, p.x - r.end.x), 0.0)
	var dz: float = maxf(maxf(r.position.y - p.z, p.z - r.end.y), 0.0)
	return Vector2(dx, dz).length()



static func note(sq: Squad) -> void :
	if not on or sq == null or sq.game == null or sq.game.get("soldiers") == null:
		return
	var b = _building(sq)
	if b == null or not is_instance_valid(b):
		return
	var st: Dictionary = sq.get_meta(META, {})
	if st.is_empty() or st.get("b") != b:
		st = {"b": b, "men": {}, "t": _now(), "hunting": false}
	st.t = _now()

	if sq.block_clear == null and sq.breach_at != Vector3.INF:
		st.door = sq.breach_at
	var men: Dictionary = st.men
	for e in sq.game.soldiers:
		if not is_instance_valid(e) or e.dead or int(e.team) == int(sq.team):
			continue
		if b.contains(e.global_position) and not men.has(e.get_instance_id()):
			men[e.get_instance_id()] = weakref(e)
			stats["noted"] = int(stats["noted"]) + 1
	sq.set_meta(META, st)




static func _quarry(sq: Squad, st: Dictionary) -> Soldier:
	var b = st.get("b")
	if b == null or not is_instance_valid(b):
		return null
	var from: Vector3 = sq.centre()
	var best: Soldier = null
	var best_d: = INF
	var men: Dictionary = st.men
	for id in men.keys():
		var e = (men[id] as WeakRef).get_ref()
		if e == null or not is_instance_valid(e) or e.dead:
			men.erase(id)
			continue
		if e.downed or e.surrendered:
			continue
		var p: Vector3 = e.global_position
		if b.contains(p) or _off_walls(b, p) > NEAR_M:
			continue
		var d: = from.distance_to(p)
		if d < best_d:
			best_d = d
			best = e
	return best



static func _take_in(sq: Squad, st: Dictionary) -> void :
	var b = st.get("b")
	if b == null or not is_instance_valid(b) or sq.game == null or sq.game.get("soldiers") == null:
		return
	var men: Dictionary = st.men
	for e in sq.game.soldiers:
		if not is_instance_valid(e) or e.dead or int(e.team) == int(sq.team):
			continue
		if not men.has(e.get_instance_id()) and b.contains(e.global_position):
			men[e.get_instance_id()] = weakref(e)
			stats["noted"] = int(stats["noted"]) + 1



static func _again(sq: Squad, st: Dictionary, live: Array, now: float) -> bool:
	var b = st.get("b")
	if b == null or not is_instance_valid(b) or bool(b.get("fallen")):
		return false
	if int(st.get("again", 0)) >= AGAIN_TRIES or now - float(st.t) < AGAIN_S or live.is_empty():
		return false
	var held: = 0
	var men: Dictionary = st.men
	for id in men.keys():
		var e = (men[id] as WeakRef).get_ref()
		if e == null or not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		if b.contains(e.global_position):
			held += 1
	if held == 0 or (live.size() < 2 and held > 1):
		return false
	var ours_in: = 0
	for m in live:
		if m != null and m.body != null and b.contains(m.body.global_position):
			ours_in += 1
	st.again = int(st.get("again", 0)) + 1
	st.t = now
	if ours_in > 0:

		if sq.clear_block(b):
			stats["again_clear"] = int(stats.get("again_clear", 0)) + 1
			PlayLog.note("CLEAR", "%s: %d of theirs still in the house: the clear again from where it stands (%d of %d)" % [sq.name, 
				held, int(st.again), AGAIN_TRIES])
			if log_on:
				print("[garrisonhunt] %s: at it again from inside, %d of theirs in it (%d of %d)" % [sq.name, held, int(st.again), AGAIN_TRIES])
			sq.set_meta(META, st)
			return true
		sq.set_meta(META, st)
		return false
	var doors: Array = b.doors if not (b.doors as Array).is_empty() else b.entries()
	if doors.is_empty():
		sq.set_meta(META, st)
		return false
	var from: Vector3 = sq.centre()
	var last: Vector3 = st.get("door", Vector3.INF)
	var best = null
	var best_d: = INF
	var other: = false
	for o in doors:
		var sp: Vector3 = o.stack_point()
		var d: float = from.distance_to(sp)
		var same: bool = last != Vector3.INF and Vector2(sp.x - last.x, sp.z - last.z).length() < 1.5
		if same and doors.size() > 1:
			d += SAME_DOOR_M
		if d < best_d:
			best_d = d
			best = o
			other = last != Vector3.INF and not same
	sq.block_clear = null
	sq.breach = Squad.Breach.NONE
	sq.breach_at = best.stack_point()
	sq.breach_into = best.inside_point()
	sq.cmd = Squad.Cmd.ASSAULT
	sq.cmd_at = Vector3(b.centre.x, 0.0, b.centre.z)
	sq.objective = sq.cmd_at
	stats["again_door"] = int(stats.get("again_door", 0)) + 1
	if other:
		stats["again_other_door"] = int(stats.get("again_other_door", 0)) + 1
	PlayLog.note("CLEAR", "%s: the house is still held and its men are out of it: at it again%s (%d of %d)" % [sq.name, 
		", by another door" if other else "", int(st.again), AGAIN_TRIES])
	if log_on:
		print("[garrisonhunt] %s: at it again%s, %d of theirs in it (%d of %d)" % [sq.name, ", by another door" if other else "", 
			held, int(st.again), AGAIN_TRIES])
	sq.set_meta(META, st)
	return true



static func tick(sq: Squad, _live: Array) -> void :
	if not on or sq == null or not sq.has_meta(META):
		return
	var st: Dictionary = sq.get_meta(META)
	var now: = _now()

	if sq.breach_at != Vector3.INF or sq.block_clear != null:
		if bool(st.get("hunting", false)):
			st.hunting = false
			sq.set_meta(META, st)
		st.t = now
		return
	if not bool(st.get("hunting", false)):
		if now - float(st.t) > KEEP_S:
			sq.remove_meta(META)
			return

		if sq.cmd != Squad.Cmd.HOLD and sq.cmd != Squad.Cmd.ASSAULT and sq.cmd != Squad.Cmd.NONE:
			return


		_take_in(sq, st)
		if _again(sq, st, _live, now):
			return
		var q: = _quarry(sq, st)
		if q == null:
			return
		st.hunting = true
		st.since = now
		st.tell = - INF
		st.at = Vector3.INF
		stats["begun"] = int(stats["begun"]) + 1
		PlayLog.note("CLEAR", "%s: the house is empty and one of its men is %.0f m outside it: after him" % [sq.name, 
			_off_walls(st.b, q.global_position)])
		if log_on:
			print("[garrisonhunt] %s begins: %s %.1f m off the walls" % [sq.name, q.name, _off_walls(st.b, q.global_position)])

	var mine: bool = sq.cmd == Squad.Cmd.ASSAULT and (st.at == Vector3.INF or sq.cmd_at.distance_to(st.at as Vector3) < 0.5)
	if bool(st.hunting) and st.at != Vector3.INF and not mine:
		_end(sq, st, "ended_order", false)
		return
	var q2: = _quarry(sq, st)
	if q2 == null:
		_end(sq, st, "ended_down", true)
		return
	if now - float(st.since) > HUNT_S:
		_end(sq, st, "ended_time", true)
		return
	var p: Vector3 = q2.global_position
	if now - float(st.tell) >= TELL_S:
		st.tell = now
		sq.report_contact(q2, p, now, null)
	var at: = Vector3(p.x, 0.0, p.z)
	if st.at == Vector3.INF or (st.at as Vector3).distance_to(at) > 3.0:
		sq.breach_at = Vector3.INF
		sq.breach_into = Vector3.INF
		sq.breach = Squad.Breach.NONE
		sq.cmd = Squad.Cmd.ASSAULT
		sq.cmd_at = at
		sq.objective = at
		st.at = at
	sq.set_meta(META, st)


static func _end(sq: Squad, st: Dictionary, why: String, hold: bool) -> void :
	stats[why] = int(stats[why]) + 1
	if hold and sq.cmd == Squad.Cmd.ASSAULT:
		sq.cmd = Squad.Cmd.HOLD
		sq.cmd_at = sq.centre()
		sq.objective = sq.cmd_at
	if log_on:
		print("[garrisonhunt] %s ends: %s" % [sq.name, why])
	st.hunting = false
	st.at = Vector3.INF

	st.t = _now() if why != "ended_time" else - INF
	sq.set_meta(META, st)
