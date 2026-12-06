class_name HullWord
extends RefCounted



















static var on: bool = not UserArgs.args.has("--oldhullword")
const APC_GUNS: = preload("res://scripts/vehicles/apc_guns.gd")



static func soft(t) -> bool:
	return t is Vehicle and (t as Vehicle).kind in APC_GUNS.THIN



static func holds_squad(t) -> bool:
	return on and t is Vehicle and not soft(t)



static func holds_man(m, t) -> bool:
	if not on or not (t is Vehicle) or soft(t) or m.body == null:
		return false
	if m.body.drone_op != null and is_instance_valid(m.body.drone_op):
		return false
	return not m.body.has_rocket()



static func anybody(men: Array, t) -> bool:
	for m in men:
		if not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body) or m.body.dead or m.body.downed:
			continue
		if not holds_man(m, t):
			return true
		if m.body.mortar_team != null or m.body.atgm_team != null:
			return true
	return false







const STAND_M: = 44.0
const CLOSER_M: = 14.0
const WALK_EVERY: = 3.0


const SPREAD_M: = 3.5
const SPREAD_N: = 7
const ASIDE_EVERY: = 12.0
static var _next_spot: = 0



static func given(b, t) -> void :
	if on and t is Vehicle and not soft(t) and b.body != null and b.body.has_rocket():
		b.word_hull = t
		b.word_walk_at = 0.0
		b.word_spot = _next_spot % SPREAD_N - SPREAD_N / 2
		_next_spot += 1



static func walk_in(b, now: float) -> void :
	if not on or b.word_hull != b.attack_hull or now < b.word_walk_at or b.body == null or not b.body.has_rocket():
		return
	b.word_walk_at = now + WALK_EVERY
	var h: Vehicle = b.attack_hull
	var from: Vector3 = eye(b)
	var d: = from.distance_to(h.global_position)
	var has_line: bool = d <= b.ARMOUR_SHOT_RANGE * b.roof_k and b._sees_hull(from, h)
	if has_line:

		if b.body.is_moving() or d < b.ROCKET_MIN_RANGE or b._armour_aim() != Vector3.INF:
			return
		b.word_walk_at = now + ASIDE_EVERY

	b._attack_seen = now
	var out: Vector3 = b.body.global_position - h.global_position
	out.y = 0.0
	out = out.normalized() if out.length_squared() > 0.01 else Vector3.FORWARD
	var to: float = d if has_line else minf(STAND_M * b.roof_k, maxf(d - CLOSER_M, b.ROCKET_MIN_RANGE + 4.0))
	var at: Vector3 = h.global_position + out * to + Vector3( - out.z, 0.0, out.x) * float(b.word_spot) * SPREAD_M
	at.y = 0.0
	if b.has_order() and b.body.is_moving() and Vector2(b.order_at.x - at.x, b.order_at.z - at.z).length() < 8.0:
		return
	if b.map != null and b.map.covers(at) and b.map.is_solid_world(at):
		var c: Vector2i = b.map.nearest_free(at)
		var q: Vector3 = b.map.fine_to_world(c.x, c.y)
		at = Vector3(q.x, 0.0, q.z)
	b._wall_issuing = true
	b.take_order(at)
	b._wall_issuing = false



static func eye(b) -> Vector3:
	if on and b.body.has_rocket():
		return LookOver.eye(b)
	return b.body.eye_position()
