class_name WheelPark
extends RefCounted

















static var on: bool = not UserArgs.args.has("--oldwheelface")
const STEP: = 3.0
const DETOUR: = 2.5



const LEAD: = 8.0

const RADIUS_MIN: = 6.5
const RADIUS_PER_M: = 1.15

const DRIVEN_K: = 1.1

static var laid: = 0
static var why: = ""








static func radius(v: Vehicle) -> float:
	var r: = maxf(RADIUS_MIN, float(Vehicle.HULL[v.kind].z) * RADIUS_PER_M)
	var turn: = float(Vehicle.TURN_RATE[v.kind])
	if turn > 0.01:
		r = maxf(r, float(Vehicle.TOP_SPEED[v.kind]) / turn * DRIVEN_K)
	return r



static func wants(v: Vehicle) -> bool:
	return on and v != null and is_instance_valid(v) and not v.dead and not v.tracks_dead and v.heli == null\
	and not v.can_face()




static func path(v: Vehicle, spot: Vector3, face: Vector3) -> PackedVector3Array:
	var out: = PackedVector3Array()
	why = "not a wheeled hull that drives"
	if not wants(v):
		return out
	why = "no bearing"
	var h1: = Vector2(face.x, face.z)
	if h1.length_squared() < 0.0001:
		return out
	h1 = h1.normalized()
	var nose: = - v.global_transform.basis.z
	var h0: = Vector2(nose.x, nose.z)
	if h0.length_squared() < 0.0001:
		return out
	h0 = h0.normalized()
	var p0: = Vector2(v.global_position.x, v.global_position.z)
	var p1: = Vector2(spot.x, spot.z)
	var straight: = p0.distance_to(p1)
	why = "already there"
	if straight < Vehicle.ARRIVE:
		return out
	var r: = radius(v)

	var p1l: = p1 - h1 * LEAD
	var best: Array = []
	var best_len: = INF
	for w in [[1, 1], [-1, -1], [1, -1], [-1, 1]]:
		var c: = _word(p0, h0, p1l, h1, r, int(w[0]), int(w[1]))
		if not c.is_empty() and float(c[0]) < best_len:
			best_len = float(c[0])
			best = c
	if best.is_empty():
		why = "no word fits"
		return out
	if best_len + LEAD > straight * DETOUR + r * TAU:
		why = "too far round (%.0f m against %.0f)" % [best_len + LEAD, straight * DETOUR + r * TAU]
		return out
	why = "nothing to lay"
	var pts: = _lay(p0, h0, r, best)
	if pts.is_empty():
		return out
	var lead_n: = int(ceil(LEAD / STEP))
	for i in range(1, lead_n + 1):
		pts.append(p1l + h1 * (LEAD * float(i) / float(lead_n)))

	var arena = v.game.get("arena") if v.game != null else null
	var half: float = float(arena.half) - 6.0 if arena != null else INF
	var prev: = Vector3(p0.x, 0.0, p0.y)
	for q: Vector2 in pts:
		var w3: = Vector3(q.x, 0.0, q.y)
		if absf(w3.x) > half or absf(w3.z) > half:
			why = "off the map at %s" % str(w3.round())
			return PackedVector3Array()
		if not v._corridor_clear(prev, w3):
			why = "blocked between %s and %s" % [str(prev.round()), str(w3.round())]
			return PackedVector3Array()
		out.append(w3)
		prev = w3
	why = ""
	return out





static func _word(p0: Vector2, h0: Vector2, p1: Vector2, h1: Vector2, r: float, s0: int, s1: int) -> Array:
	var c0: = p0 + _left(h0) * r * float(s0)
	var c1: = p1 + _left(h1) * r * float(s1)
	var dv: = c1 - c0
	var d: = dv.length()
	var t: = Vector2.ZERO
	if s0 == s1:
		if d < 0.0001:
			t = h0
		else:
			t = dv / d
	else:
		if d < 2.0 * r + 0.0001:
			return []
		var u: = dv / d
		var a: = asin(clampf(2.0 * r / d, -1.0, 1.0))

		t = u.rotated(a * float(s0))


	var q0: = c0 - _left(t) * r * float(s0)
	var q1: = c1 - _left(t) * r * float(s1)
	var a0: = _turned(p0 - c0, q0 - c0, s0)
	var a1: = _turned(q1 - c1, p1 - c1, s1)
	var length: = r * a0 + q0.distance_to(q1) + r * a1
	return [length, c0, c1, q0, q1, s0, s1, a0, a1]



static func _lay(p0: Vector2, h0: Vector2, r: float, w: Array) -> Array:
	var pts: Array = []
	var c0: Vector2 = w[1]
	var c1: Vector2 = w[2]
	var q0: Vector2 = w[3]
	var q1: Vector2 = w[4]
	var s0: = int(w[5])
	var s1: = int(w[6])
	var a0: = float(w[7])
	var a1: = float(w[8])

	var n0: = int(floor(a0 * r / STEP))
	for i in range(1, n0 + 1):
		pts.append(c0 + (p0 - c0).rotated(float(s0) * float(i) * STEP / r))
	pts.append(q0)

	var run: = q0.distance_to(q1)
	var dir: = (q1 - q0) / run if run > 0.0001 else Vector2.ZERO
	var ns: = int(floor(run / STEP))
	for i in range(1, ns + 1):
		pts.append(q0 + dir * float(i) * STEP)
	pts.append(q1)

	var n1: = int(floor(a1 * r / STEP))
	for i in range(1, n1 + 1):
		pts.append(c1 + (q1 - c1).rotated(float(s1) * float(i) * STEP / r))
	var end: = c1 + (q1 - c1).rotated(float(s1) * a1)
	pts.append(end)

	var kept: Array = []
	for q: Vector2 in pts:
		if kept.is_empty() or (kept[kept.size() - 1] as Vector2).distance_to(q) > 0.6:
			kept.append(q)
	return kept



static func _left(v: Vector2) -> Vector2:
	return Vector2( - v.y, v.x)



static func _turned(a: Vector2, b: Vector2, s: int) -> float:
	var ang: = a.angle_to(b) * float(s)
	if ang < 0.0:
		ang += TAU
	return ang if ang < TAU - 0.0001 else 0.0
