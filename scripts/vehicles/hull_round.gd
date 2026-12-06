class_name HullRound
extends RefCounted















static var on: bool = not UserArgs.args.has("--oldhullround")
const LOOK: = 18.0
const EVERY: = 0.4

const AFTER: = 3.0
const MARGIN: = 2.2
const STEPS: = [1.0, 1.6, 2.4, 3.4, 5.0]
static var rounds: = 0


static func tick(v: Vehicle, delta: float) -> void :
	v._round_t -= delta
	if v._round_t > 0.0:
		return
	v._round_t = EVERY
	if v.railed or v.heli != null or v.game == null or v.map == null or not v.has_orders() or v._reversing:
		return
	if v._route.is_empty() and v.dest == Vector3.INF:
		return
	var nose: = - v.global_transform.basis.z
	nose.y = 0.0
	if nose.length_squared() < 0.0001:
		return
	nose = nose.normalized()

	var leg: = v._current_leg() - v.global_position
	leg.y = 0.0
	var way: = leg.normalized() if leg.length_squared() > 1.0 else nose
	var blocker: = _in_the_way(v, way)
	if blocker != null:
		_go_round(v, blocker, way)



static func _in_the_way(v: Vehicle, way: Vector3) -> Vehicle:
	var best: Vehicle = null
	var best_along: = LOOK
	var here: = v.global_position
	var to_end: = v._to_end()
	var cut2: = LOOK * LOOK
	for o: Vehicle in v.game.vehicles:
		if o == v or not is_instance_valid(o) or o.heli != null:
			continue
		var dx: float = o.global_position.x - here.x
		var dz: float = o.global_position.z - here.z
		if dx * dx + dz * dz > cut2:
			continue
		var along: float = dx * way.x + dz * way.z
		if along <= 0.0 or along >= best_along or along > to_end:
			continue
		var lateral: = absf(dx * way.z - dz * way.x)
		if lateral > (Vehicle.HULL[v.kind].x + Vehicle.HULL[o.kind].x) * 0.5 + 1.0:
			continue

		if o.railed or (o.is_soft_skin() and Vehicle.lorry_ghost()):
			continue

		if absf(o._speed) > 0.6:
			var ofwd: = - o.global_transform.basis.z * signf(o._speed)
			ofwd.y = 0.0
			if ofwd.normalized().dot(way) > -0.3:
				continue
		best_along = along
		best = o
	return best


static func _go_round(v: Vehicle, o: Vehicle, way: Vector3) -> void :
	var right: = Vector3( - way.z, 0.0, way.x)
	var off: float = (o.global_position - v.global_position).dot(right)
	var coming: bool = absf(o._speed) > 0.6

	var first: = 1.0 if coming or absf(off) < 0.4 else - signf(off)
	var beside: float = (Vehicle.HULL[o.kind].x + Vehicle.HULL[v.kind].x) * 0.5 + MARGIN
	var past: float = Vehicle.HULL[o.kind].z * 0.5 + Vehicle.HULL[v.kind].z * 0.5 + 2.0
	for k in STEPS:
		for s in [first, - first]:
			var a: Vector3 = o.global_position + right * float(s) * beside * float(k)
			a.y = 0.0
			var b: Vector3 = a + way * past
			if _clear(v, v.global_position, a) and _clear(v, a, b) and _free_of_hulls(v, o, a, beside)\
			and _free_of_hulls(v, o, b, beside):
				_put(v, a, b, way)
				return



static func _clear(v: Vehicle, from: Vector3, to: Vector3) -> bool:
	var d: = to - from
	d.y = 0.0
	var len: = d.length()
	if len < 0.5:
		return true
	return v.map.drive_reach(from, d / len, len) >= len - 0.5


static func _free_of_hulls(v: Vehicle, o: Vehicle, p: Vector3, r: float) -> bool:
	for h: Vehicle in v.game.vehicles:
		if h == v or h == o or not is_instance_valid(h) or h.heli != null or h.railed:
			continue
		if h.global_position.distance_squared_to(p) < r * r:
			return false
	return true




static func _put(v: Vehicle, a: Vector3, b: Vector3, way: Vector3) -> void :
	var rest: = PackedVector3Array()
	var past: = false
	for i in range(mini(v._leg, v._route.size()), v._route.size()):
		var q: Vector3 = v._route[i]
		if past or (q - b).dot(way) > 1.0:
			rest.append(q)
			past = true
	if rest.is_empty():
		rest.append(v.dest)
	var nr: = PackedVector3Array([a, b])
	nr.append_array(rest)
	v._route = nr
	v._leg = 0
	v._stall_t = 0.0
	v._stall_n = 0
	v._round_t = AFTER
	rounds += 1






static var off_base_on: bool = not UserArgs.args.has("--oldrallyinside")
const BASE_CLEAR: = 7.0


static func off_base(v: Vehicle, at: Vector3) -> Vector3:
	if not off_base_on or v.game == null or v.game.get("supply") == null or v.railed or v.heli != null:
		return at
	if v.hull_ammo != null and v.hull_ammo.ordering:
		return at
	for f in v.game.supply.fobs:
		if not is_instance_valid(f):
			continue


		var r: Rect2 = f.road_rect() if v.kind == Vehicle.Kind.TRUCK else f.traffic_rect()
		if not r.has_point(Vector2(at.x, at.z)):
			continue
		var c: Vector2 = r.get_center()
		var from: = Vector2(v.global_position.x, v.global_position.z)
		if r.has_point(from):
			return at
		var d: = (from - c)
		if d.length_squared() < 0.01:
			d = Vector2.RIGHT
		var off: float = BASE_CLEAR + Vehicle.HULL[v.kind].z * 0.5
		var k: float = minf((r.size.x * 0.5 + off) / maxf(absf(d.x), 0.0001), (r.size.y * 0.5 + off) / maxf(absf(d.y), 0.0001))
		var p: = c + d * k
		var out: = Vector3(p.x, at.y, p.y)
		if v.map != null and v.map.covers(out):
			var cell: Vector2i = v.map.nearest_free(out)
			var w: Vector3 = v.map.fine_to_world(cell.x, cell.y)
			out = Vector3(w.x, at.y, w.z)
		return out
	return at
