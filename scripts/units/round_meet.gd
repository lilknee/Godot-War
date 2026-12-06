extends RefCounted
















































static var enabled: = not UserArgs.args.has("--oldhitbody")


const RESCUE_GUARD: = preload("res://scripts/ai/rescue_guard.gd")


const HEAD_DOWN: = 0.15

const HEAD_UP: = 0.17

const HEAD_R: = 0.13

const BODY_R: = 0.38


const PASSES: = 3



static var passed: = 0




static func applies(s: Soldier) -> bool:
	return enabled and s != null and not s.dead and not s.downed and not s._prone_cap_on\
	and not s.cover_entry_active() and s.carrier == null and not s.on_hull\
	and not s.seated and at_cover(s)




static func at_cover(s: Soldier) -> bool:
	var b = s.brain
	if b == null:
		return false
	if b.in_trench() or b.holds_a_house():
		return true
	var cp = b.cp
	return cp != null and s.global_position.distance_to(cp.position) < 1.2




static func meets(s: Soldier, from: Vector3, dir: Vector3, at: Vector3) -> bool:
	if not applies(s):
		return true
	var feet: = s.global_position
	var eye: = s.eye_position()
	var shoulder: = feet.y + s.eye_height() - HEAD_DOWN
	var top: = eye.y + HEAD_UP


	var t0: = maxf(from.distance_to(at) - 0.05, 0.0)
	var t1: = t0 + BODY_R * 2.0 + 0.1

	if _in_column(from, dir, t0, t1, Vector2(feet.x, feet.z), BODY_R, 
			feet.y - 1.0, shoulder):
		return true

	return _in_column(from, dir, t0, t1, Vector2(eye.x, eye.z), HEAD_R, shoulder, top)





static func _in_column(from: Vector3, dir: Vector3, t0: float, t1: float, c: Vector2, 
		r: float, lo: float, hi: float) -> bool:
	if hi <= lo:
		return false

	var o: = Vector2(from.x - c.x, from.z - c.y)
	var d: = Vector2(dir.x, dir.z)
	var dd: = d.dot(d)
	var a: = t0
	var b: = t1
	if dd < 1e-08:

		if o.length_squared() > r * r:
			return false
	else:
		var bq: = o.dot(d)
		var cq: = o.dot(o) - r * r
		var disc: = bq * bq - dd * cq
		if disc < 0.0:
			return false
		var sq: = sqrt(disc)
		a = maxf(a, ( - bq - sq) / dd)
		b = minf(b, ( - bq + sq) / dd)
		if a > b:
			return false

	var ya: = from.y + dir.y * a
	var yb: = from.y + dir.y * b
	return maxf(ya, yb) >= lo and minf(ya, yb) <= hi







static func resolve(space: PhysicsDirectSpaceState3D, q: PhysicsRayQueryParameters3D, 
		res: Dictionary, dir: Vector3) -> Dictionary:
	var guard: bool = RESCUE_GUARD.on
	if not enabled and not guard:
		return res
	var n: = 0
	while not res.is_empty() and n < PASSES:
		var c = res.collider
		if not (c is Soldier):
			return res
		var spared: bool = guard and RESCUE_GUARD.spared(c as Soldier, q.from, dir)
		if not spared and ( not enabled or meets(c as Soldier, q.from, dir, res.position)):
			return res
		var ex: Array[RID] = q.exclude.duplicate()
		ex.append((c as Soldier).get_rid())
		q.exclude = ex
		if not TickCrew.phase or TickCrew.tally(&"res://scripts/units/round_meet.gd:passed"):
			passed += 1
		res = space.intersect_ray(q)
		n += 1
	return res
