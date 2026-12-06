class_name RoadNet
extends RefCounted


















const MIN_W: = 3.5


const ENTRY_R: = 35.0

var _astar: = AStar2D.new()
var _n: = 0
var _roads_n: = -1
var _arena_id: = 0

static var _net: RoadNet = null

static var asked: = 0
static var found: = 0



static func of(arena: Arena) -> RoadNet:
	if arena == null or arena.plan == null:
		return null
	var id: = arena.get_instance_id()
	if _net == null or _net._arena_id != id or _net._roads_n != arena.plan.roads.size():
		_net = RoadNet.new()
		_net._arena_id = id
		_net._build(arena.plan.roads)
	return _net


func _build(roads: Array) -> void :
	_roads_n = roads.size()
	var ids: = {}
	for r in roads:
		if not r.drawn or r.width < MIN_W or r.kind == TownPlan.Road.Kind.PATH:
			continue
		var ka: = Vector2i(roundi(r.a.x * 2.0), roundi(r.a.y * 2.0))
		var kb: = Vector2i(roundi(r.b.x * 2.0), roundi(r.b.y * 2.0))
		if ka == kb:
			continue
		var ia: int = ids.get(ka, -1)
		if ia < 0:
			ia = _n
			ids[ka] = ia
			_astar.add_point(ia, r.a)
			_n += 1
		var ib: int = ids.get(kb, -1)
		if ib < 0:
			ib = _n
			ids[kb] = ib
			_astar.add_point(ib, r.b)
			_n += 1
		if not _astar.are_points_connected(ia, ib):
			_astar.connect_points(ia, ib, true)






func way(from: Vector3, to: Vector3) -> PackedVector3Array:
	var out: = PackedVector3Array()
	asked += 1
	if _n < 2:
		return out
	var f2: = Vector2(from.x, from.z)
	var t2: = Vector2(to.x, to.z)
	var on: = _astar.get_closest_position_in_segment(f2)
	var off: = _astar.get_closest_position_in_segment(t2)
	if on.distance_to(f2) > ENTRY_R or off.distance_to(t2) > ENTRY_R:
		return out
	var ia: = _astar.get_closest_point(on)
	var ib: = _astar.get_closest_point(off)
	if ia < 0 or ib < 0 or ia == ib:
		return out
	var path: = _astar.get_point_path(ia, ib)
	if path.size() < 2:
		return out
	var k0: = 0
	if on.distance_to(path[1]) < path[0].distance_to(path[1]):
		k0 = 1
	var k1: = path.size() - 1
	if off.distance_to(path[k1 - 1]) < path[k1].distance_to(path[k1 - 1]):
		k1 -= 1
	out.append(Vector3(on.x, 0.0, on.y))
	for k in range(k0, k1 + 1):
		out.append(Vector3(path[k].x, 0.0, path[k].y))
	out.append(Vector3(off.x, 0.0, off.y))
	found += 1
	return out
