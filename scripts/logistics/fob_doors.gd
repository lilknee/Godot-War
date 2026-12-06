class_name FobDoors
extends RefCounted





































static var on: bool = not UserArgs.args.has("--oldfobdoor")


const SIDE_M: = 6.0
const SIDES: = ["SOUTH", "EAST", "NORTH", "WEST"]




static func offs(f: Fob) -> Array[Vector3]:
	var out: Array[Vector3] = []
	if f == null or not is_instance_valid(f) or f.post or f.outpost != null or f.house != null:
		return out
	var s: Vector3 = Fob._v(f.layout().dropoff)
	var d: = absf(s.z)
	if d < 1.0:
		return out
	var north_x: = - s.x
	if f.hesco != null:

		var gates: Array = f.hesco.plan.gates
		if gates.size() > 1:
			north_x = (gates[1] as Vector3).x
	out.append(s)
	out.append(Vector3(d, 0.0, 0.0))
	out.append(Vector3(north_x, 0.0, - d))
	out.append(Vector3( - d, 0.0, 0.0))
	return out



static func side(f: Fob) -> int:
	var os: = offs(f)
	if os.is_empty():
		return 0
	var at: = f.delivery_point() - f.global_position
	var best: = 0
	for k in os.size():
		if Vector2(at.x - os[k].x, at.z - os[k].z).length() < Vector2(at.x - os[best].x, at.z - os[best].z).length():
			best = k
	return best





static func open(net, c: Vector3, p: Vector3, rects: Array) -> bool:
	var g = net.game
	if g == null or g.arena == null:
		return true
	var half: float = g.arena.half
	if absf(p.x) + 3.0 > half or absf(p.z) + 3.0 > half:
		return false
	var q: = Vector2(p.x, p.z)
	for r: Rect2 in rects:
		if r.has_point(q):
			return false
	if net.river != null:
		var w: WaterNet = g.arena.water
		if w != null and w.edge_at(q) < RiverRoads.KEEP:
			return false
	if Terraces.on and Terraces.cur != null:
		var top = Terraces.cur.terrace_at(Vector2(c.x, c.z))
		if Terraces.cur.terrace_at(q) != top:
			return false

		if top == null:
			if Terraces.rock_near(p, 3.0):
				return false
		elif not Terraces.cur.top_roomy(q):
			return false
	return true



static func _off(net, f: Fob) -> Array:
	var rects: Array = net._obstacles()
	rects.erase(f.road_rect().grow(SupplyNet.GRADE_W * 0.5))
	return rects



static func hung(net, f: Fob) -> bool:
	for o in net.fobs:
		if o == f or not is_instance_valid(o):
			continue
		var lk: Dictionary = net.links.get(o.get_instance_id(), {})
		var to = lk.get("to", null)

		if typeof(to) != TYPE_NIL and is_instance_valid(to) and to == f and not (lk.get("roads", []) as Array).is_empty():
			return true
	return false



static func order(net, f: Fob, to: Vector3) -> Array[Vector3]:
	var rows: Array = []
	var os: = offs(f)
	if os.is_empty():
		return []
	var rects: = _off(net, f)
	for k in os.size():
		var p: = f.global_position + os[k]
		if not open(net, f.global_position, p, rects):
			continue
		var d: float = net._way(p, to)
		rows.append([d if d < INF else 1000000000.0 + Vector2(p.x - to.x, p.z - to.z).length(), k])
	rows.sort_custom( func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]) if float(a[0]) != float(b[0]) else int(a[1]) < int(b[1]))
	var out: Array[Vector3] = []
	for r: Array in rows:
		out.append(os[int(r[1])])
	return out



static func pick(net, f: Fob, to: Vector3) -> Vector3:
	if not on or not to.is_finite() or hung(net, f):
		return f.delivery_point()
	var o: = order(net, f, to)
	if not o.is_empty():
		f.set_door(o[0])
	return f.delivery_point()





static func best_road(net, f: Fob, to: Vector3) -> Array:
	var at: = Vector2(to.x, to.z)
	var was: = f.delivery_point() - f.global_position
	if not on or not to.is_finite() or offs(f).is_empty() or hung(net, f):
		return net._road_between(Vector2(f.global_position.x + was.x, f.global_position.z + was.z), at, SupplyNet.ROAD_W)
	var best: Array = []
	var best_len: = INF
	var best_o: = was
	var first: = INF
	var asked: = 0

	var most: = 2 if net.river != null or net.rock_roads != null else 4
	var had: = false
	for o: Vector3 in order(net, f, to):
		if asked >= most:
			break
		had = had or Vector2(o.x - was.x, o.z - was.z).length() < 0.05
		var p: = Vector2(f.global_position.x + o.x, f.global_position.z + o.z)
		var line: = p.distance_to(at)

		if not best.is_empty() and (line >= best_len - 2.0 or best_len <= first * WINDS + 8.0):
			continue
		var r: Array = net._road_between(p, at, SupplyNet.ROAD_W)
		if r.is_empty():
			continue
		asked += 1
		var ln: float = SupplyNet._length_of(r)
		if first == INF:
			first = line
		if ln < best_len - 2.0:
			best = r
			best_len = ln
			best_o = o
	if not best.is_empty():
		f.set_door(best_o)
	elif not had:

		best = net._road_between(Vector2(f.global_position.x + was.x, f.global_position.z + was.z), at, SupplyNet.ROAD_W)
	return best



const WINDS: = 1.2




static func any_open_at(net, c: Vector3, main: bool) -> bool:
	var rects: Array = net._obstacles()
	var d: = Fob.door_off(main)
	var x: = HescoPlan.gate_x(main) if HescoFob.on else 0.0
	for o: Vector3 in [Vector3(x, 0.0, d), Vector3(d, 0.0, 0.0), Vector3( - x, 0.0, - d), Vector3( - d, 0.0, 0.0)]:
		if open(net, c, c + o, rects):
			return true
	return false





static func gap(f: Fob, p: Vector3) -> float:
	var best: = Vector2(p.x - f.delivery_point().x, p.z - f.delivery_point().z).length()
	if on:
		for o: Vector3 in offs(f):
			best = minf(best, Vector2(p.x - f.global_position.x - o.x, p.z - f.global_position.z - o.z).length())
	return best



static func by_side(f: Fob, p: Vector3) -> bool:
	if not on or f.post or f.outpost != null:
		return false
	return f.road_rect().grow(SIDE_M).has_point(Vector2(p.x, p.z))








static func home_by(net, f: Fob, at: Vector3, road: PackedVector3Array) -> PackedVector3Array:
	if not on or road.is_empty() or not is_instance_valid(f):
		return road
	var os: = offs(f)
	if os.is_empty():
		return road
	var c: = f.global_position
	var p: = Vector2(at.x - c.x, at.z - c.z)
	var door: = f.delivery_point() - c
	var to: = Vector2(door.x, door.z)
	if p.distance_to(to) < AT_STAND or Vector2(road[0].x - c.x, road[0].z - c.z).distance_to(to) > 4.0\
	or not f.road_rect().grow(RING_M).has_point(Vector2(at.x, at.z)):
		return road

	for i in range(1, road.size()):
		var on_it: = Geometry2D.get_closest_point_to_segment(Vector2(at.x, at.z), Vector2(road[i - 1].x, road[i - 1].z), Vector2(road[i].x, road[i].z))
		if on_it.distance_to(Vector2(at.x, at.z)) < 3.0:
			return road
	var d: = absf(os[0].z)
	var sp: = _ring_s(p, d)
	var sd: = _ring_s(to, d)
	var fwd: = fposmod(sd - sp, 8.0 * d)
	var rects: = _off(net, f)
	var bx: = SupplyNet._unpack(rects)
	var door_open: = open(net, c, c + door, rects)
	for way: int in ([1, -1] if fwd <= 4.0 * d else [-1, 1]):
		var pts: Array[Vector2] = [_ring_at(sp, d)]
		var gone: = 0.0
		var total: = fwd if way > 0 else 8.0 * d - fwd

		for k in 5:
			var s0: = floorf(sp / (2.0 * d)) * 2.0 * d if way < 0 else ceilf(sp / (2.0 * d)) * 2.0 * d
			var corner: = s0 + float(way) * 2.0 * d * float(k)
			gone = absf(corner - sp)
			if gone >= total:
				break
			pts.append(_ring_at(fposmod(corner, 8.0 * d), d))
		pts.append(_ring_at(sd, d))
		var ok: = true
		for k in range(1, pts.size()):

			if k == pts.size() - 1 and not door_open:
				continue
			var a: = pts[k - 1] + Vector2(c.x, c.z)
			var b: = pts[k] + Vector2(c.x, c.z)
			if not open(net, c, Vector3(b.x, 0.0, b.y), rects) or SupplyNet._hits(a, b, bx):
				ok = false
				break
		if not ok:
			continue
		var out: = PackedVector3Array()
		for q: Vector2 in pts:
			var w: = Vector3(q.x + c.x, 0.0, q.y + c.z)
			if out.is_empty() or out[out.size() - 1].distance_to(w) > 0.6:
				out.append(w)
		out.append_array(road)
		return out
	return road



const AT_STAND: = 7.0
const RING_M: = 14.0




static func _ring_s(p: Vector2, d: float) -> float:
	var m: = maxf(absf(p.x), absf(p.y))
	var q: = p * (d / m) if m > 0.01 else Vector2(0.0, d)
	if absf(q.y) >= absf(q.x):
		return (q.x + d) if q.y < 0.0 else (4.0 * d + (d - q.x))
	return (2.0 * d + (q.y + d)) if q.x > 0.0 else (6.0 * d + (d - q.y))


static func _ring_at(s: float, d: float) -> Vector2:
	var t: = fposmod(s, 8.0 * d)
	if t < 2.0 * d:
		return Vector2(t - d, - d)
	if t < 4.0 * d:
		return Vector2(d, t - 3.0 * d)
	if t < 6.0 * d:
		return Vector2(5.0 * d - t, d)
	return Vector2( - d, 7.0 * d - t)





const APPROACH_M: = 45.0

const IN_MORE: = 1.0



static func stand_near(net, f: Fob, p: Vector3) -> Vector3:
	var o: Array[Vector3] = order(net, f, p)
	return f.global_position + o[0] if not o.is_empty() else f.delivery_point()




static func war_in(f: Fob, v: Vehicle) -> bool:
	var p: = v.global_position
	if gap(f, p) < SupplyNet.ARRIVE + IN_MORE:
		return true
	return absf(v._speed) < SupplyNet.STAND_V and f.road_rect().grow(WAR_SIDE_M).has_point(Vector2(p.x, p.z))


const WAR_SIDE_M: = 13.0
