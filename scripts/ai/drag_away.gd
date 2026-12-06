class_name DragAway
extends RefCounted
























static var on: = not UserArgs.args.has("--olddragway")



const REACH: = 160.0


const GIVE: = 1.5

const BACK: = [10.0, 7.0, 4.0]

const BACK_TURN: = 35.0



static func in_reach(threats: Array, here: Vector3) -> Array:
	var out: Array = []
	for t in threats:
		var q: Vector3 = t
		if _flat(here, q) <= REACH:
			out.append(q)
	return out if not out.is_empty() else threats




static func allowed(here: Vector3, p: Vector3, threats: Array) -> bool:
	if threats.is_empty():
		return true
	var near_here: = INF
	var near_p: = INF
	var gain: = 0.0
	for t in threats:
		var q: Vector3 = t
		var dh: = _flat(here, q)
		var dp: = _flat(p, q)
		near_here = minf(near_here, dh)
		near_p = minf(near_p, dp)
		gain += dp - dh
	return near_p >= near_here - GIVE and gain / float(threats.size()) >= - GIVE





static func back_spots(here: Vector3, threats: Array, space: PhysicsDirectSpaceState3D) -> Array:
	var away: = Vector3.ZERO
	for t in threats:
		var q: Vector3 = t
		var d: = Vector3(here.x - q.x, 0.0, here.z - q.z)
		var l: = d.length()
		if l > 0.5:
			away += d / (l * l)
	if away.length_squared() < 1e-10:
		return []
	away = away.normalized()
	var out: Array = []
	for r in BACK:
		out.append(_on_ground(here + away * float(r), here.y, space))
	for r in BACK:
		for sgn in [1.0, -1.0]:
			var dir: = away.rotated(Vector3.UP, deg_to_rad(BACK_TURN) * float(sgn))
			out.append(_on_ground(here + dir * float(r), here.y, space))
	return out




static func _on_ground(p: Vector3, y: float, space: PhysicsDirectSpaceState3D) -> Vector3:
	var out: = Vector3(p.x, y, p.z)
	if space == null:
		return out
	var q: = PhysicsRayQueryParameters3D.create(Vector3(p.x, y + 3.0, p.z), Vector3(p.x, y - 6.0, p.z), 
		Soldier.LAYER_WORLD)
	var hit: = space.intersect_ray(q)
	if not hit.is_empty():
		out.y = (hit.position as Vector3).y
	return out



const PAST: = 2.5

const ROUTE_ON: = 1.0








static func astray(b: Soldier, c: Soldier, from: Vector3, dest: Vector3, pending: Vector3, mapped: bool) -> int:
	if from == Vector3.INF or dest == Vector3.INF:
		return 0
	var foreign: = b.keeping_station()
	if mapped and not foreign and b.path_index < b.path.size() and pending == Vector3.INF:
		foreign = b.route_goal == Vector3.INF or _flat(b.route_goal, dest) > ROUTE_ON
	if not foreign:
		return 0
	if _flat(c.global_position, from) > _flat(dest, from) + PAST:
		return 2
	return 1




const NEARER: = 4.0




static func nearer(now: Vector3, from: Vector3, threats: Array) -> float:
	if threats.is_empty() or from == Vector3.INF:
		return 0.0
	var was: = INF
	var is_now: = INF
	for t in threats:
		var q: Vector3 = t
		was = minf(was, _flat(from, q))
		is_now = minf(is_now, _flat(now, q))
	return was - is_now


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
