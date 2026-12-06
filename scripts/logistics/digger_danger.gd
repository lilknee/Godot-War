class_name DiggerDanger
extends RefCounted

















const KILL_R: = 90.0
const KILL_MEMORY: = 300.0
const QUIET_R: = 130.0


const QUIET_CACHE_MS: = 500

static var _qcache: = {}







static var on: bool = UserArgs.args.has("--diggerdanger") and not UserArgs.args.has("--olddiggerdanger")



static func note(cmd, team: int) -> void :
	if not on or cmd == null or cmd.game == null:
		return
	var rec: Dictionary = cmd.get_meta(&"digger_kills", {})
	var seen: Dictionary = rec.get("seen", {})
	var mine: Array = rec.get(team, [])
	var changed: = false
	for v in cmd.game.vehicles:
		if not is_instance_valid(v) or not v.dead or int(v.team) != team or int(v.kind) != Vehicle.Kind.EXCAVATOR:
			continue
		var id: int = v.get_instance_id()
		if seen.has(id):
			continue
		seen[id] = true
		mine.append([v.global_position, SimClock.ms()])
		changed = true
		if cmd.game.get("_log") == true:
			print("[digger] %s its digger died at (%.0f,%.0f): no digger of its works there for %d s while theirs are near" % [
				Game.TEAM_NAME[team], v.global_position.x, v.global_position.z, int(KILL_MEMORY)])
	if changed:
		rec["seen"] = seen
		rec[team] = mine
		cmd.set_meta(&"digger_kills", rec)



static func unsafe(game, team: int, at: Vector3) -> bool:
	if not on or game == null:
		return false
	var cmd = game.get("rts_commander")
	if cmd == null or not is_instance_valid(cmd):
		return false
	var mine: Array = (cmd.get_meta(&"digger_kills", {}) as Dictionary).get(team, [])
	if mine.is_empty():
		return false
	var now: = SimClock.ms()
	for k: Array in mine:
		if float(now - int(k[1])) > KILL_MEMORY * 1000.0:
			continue
		var p: Vector3 = k[0]
		if Vector2(p.x - at.x, p.z - at.z).length() > KILL_R:
			continue

		if not GeneralSight.on or not _quiet_at(game, team, p, now):
			return true
	return false



static func _quiet_at(game, team: int, p: Vector3, now: int) -> bool:
	var key: = Vector3i(roundi(p.x), team, roundi(p.z))
	var e: Variant = _qcache.get(key)
	if e != null and now - int((e as Array)[0]) < QUIET_CACHE_MS:
		return bool((e as Array)[1])
	if _qcache.size() > 64:
		_qcache.clear()
	var q: = quiet(game, team, p)
	_qcache[key] = [now, q]
	return q



static func quiet(game, team: int, at: Vector3) -> bool:
	var r2: = QUIET_R * QUIET_R
	for s in game.soldiers:
		if not is_instance_valid(s) or s.team == team or s.dead or s.surrendered:
			continue
		var d: = Vector2(s.global_position.x - at.x, s.global_position.z - at.z)
		if d.length_squared() <= r2:
			return false
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or int(v.team) == team or int(v.team) < 0:
			continue
		var d: = Vector2(v.global_position.x - at.x, v.global_position.z - at.z)
		if d.length_squared() <= r2:
			return false
	return true
