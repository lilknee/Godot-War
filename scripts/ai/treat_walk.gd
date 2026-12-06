class_name TreatWalk
extends RefCounted





















static var on: = not UserArgs.args.has("--oldtreatwalk")


const SIDE: = 0.58


const REACH: = 1.35
const REACH_LIP: = 1.75
const REACH_UP: = 1.4

const WALK_SLACK: = 6.0



const IN_CHANNEL: = -0.45


const CHANNEL_OK: = -0.35
const ARRIVE_CHANNEL: = 0.5

const ARRIVE: = 0.22


static var placed: = 0
static var from_here: = 0




static func station(b: SoldierBrain, c: Soldier) -> Vector3:
	if not on or b == null or c == null or b.body == null:
		return Vector3.INF
	var me: Vector3 = b.body.global_position
	var wound: Vector3 = c.wound_point()
	var chest: Vector3 = c.lying_chest()
	var side: Vector3 = c.global_transform.basis.x * SIDE
	side.y = 0.0
	var to_me: = Vector3(me.x - wound.x, 0.0, me.z - wound.z)
	var toward: Vector3 = to_me.normalized() * SIDE if to_me.length_squared() > 0.0001 else side
	var runs: TrenchRuns = _runs(b)
	var in_channel: bool = runs != null and me.y < -0.5 and runs.sdf(me.x, me.z) < 0.0



	var last: Array[Vector3] = [wound + toward]
	if in_channel:

		var q: = Vector3(wound.x, me.y, wound.z)
		var flat_me: = Vector3(me.x, me.y, me.z)
		var deep: = Vector3.INF
		var deep_d: = CHANNEL_OK
		for k in 18:
			var dq: = runs.sdf(q.x, q.z)
			if dq < IN_CHANNEL:
				deep = q
				break
			if dq < deep_d:
				deep_d = dq
				deep = q
			q = q.move_toward(flat_me, 0.15)
		if deep != Vector3.INF:
			last.append(deep)
	var tiers: Array = [[wound + side, wound - side], [chest + side, chest - side], last]
	for tier: Array in tiers:
		var best: = Vector3.INF
		var best_d: = INF
		for p0: Vector3 in tier:
			var p: = Vector3(p0.x, me.y, p0.z)
			if not _reachable(b, runs, in_channel, me, p):
				continue
			var d: = Vector2(p.x - me.x, p.z - me.z).length()
			if d < best_d:
				best_d = d
				best = p
		if best != Vector3.INF:
			placed += 1
			return best
	return Vector3.INF



static func walk_max(b: SoldierBrain, at: Vector3) -> float:
	if not on or b == null or at == Vector3.INF:
		return WALK_SLACK
	var me: Vector3 = b.body.global_position
	return WALK_SLACK + Vector2(at.x - me.x, at.z - me.z).length() / Soldier.WALK_SPEED



static func work_here(b: SoldierBrain, c: Soldier) -> bool:
	if not on or b == null or c == null:
		return false
	var me: Vector3 = b.body.global_position
	var wound: Vector3 = c.wound_point()
	var reach: float = REACH_LIP if _in_channel(b) and wound.y > me.y + 0.6 else REACH
	if Vector2(wound.x - me.x, wound.z - me.z).length() > reach or absf(wound.y - me.y) > REACH_UP:
		return false
	from_here += 1
	return true



static func arrive_r(b: SoldierBrain) -> float:
	if not on or b == null:
		return ARRIVE
	return ARRIVE_CHANNEL if _in_channel(b) else ARRIVE


static func _in_channel(b: SoldierBrain) -> bool:
	var runs: TrenchRuns = _runs(b)
	if runs == null:
		return false
	var me: Vector3 = b.body.global_position
	return me.y < -0.5 and runs.sdf(me.x, me.z) < 0.0


static func _runs(b: SoldierBrain) -> TrenchRuns:
	var g = b.game
	if g == null or g.get(&"trench") == null or g.trench.runs == null:
		return null
	return g.trench.runs


static func _reachable(b: SoldierBrain, runs: TrenchRuns, in_channel: bool, me: Vector3, p: Vector3) -> bool:
	if in_channel:
		return runs.sdf(p.x, p.z) < CHANNEL_OK and runs._clear(Vector2(me.x, me.z), Vector2(p.x, p.z), 0.2)
	var map: TacticalMap = b.map
	if map == null:
		return true
	if map.covers(p) and map.is_solid_world(p):
		return false

	if runs != null and runs.sdf(p.x, p.z) < 0.0 and me.y > -0.5:
		return false
	if not map.covers(p) or not map.covers(me):
		return true
	return map.walk_clear(me, p)


static func line() -> String:
	return "[treat] stations placed %d, worked from where he stood %d" % [placed, from_here]
