class_name HouseFobRoute
extends RefCounted

















const NEAR_ENOUGH: = 2.0


static var bottom_outs: = 0
static var ins: = 0
static var downs: = 0
static var outs: = 0


static func splice(br, from: Vector3, dest: Vector3, speed: float) -> bool:
	if FobHouse.all.is_empty() or not FobHouse.enabled:
		return false
	var s = br.body
	if s == null or not is_instance_valid(s):
		return false
	var h_from = FobHouse.house_below(from)
	var h_dest_below = FobHouse.house_below(dest)
	if h_from != null:
		return _from_below(br, s, h_from, h_dest_below, dest, speed)

	if out_on and h_dest_below == null and _out_by_the_bottom(br, s, from, dest, speed):
		return true
	var h = h_dest_below if h_dest_below != null else FobHouse.house_at(dest)
	if h == null or h.fallen or not h.raised or h.fob == null or not is_instance_valid(h.fob)\
	or int(h.fob.team) != int(s.team):
		return false
	var in_house: bool = (h.b.rect as Rect2).grow(0.05).has_point(Vector2(from.x, from.z)) and from.y > -0.55
	if in_house:
		if h_dest_below == null or not h.hatch_open:
			return false
		var pts: = PackedVector3Array()





		var blk = h.b.get("block")
		if blk != null and FobHouse.mouths_fix and blk.get("graph") != null:
			pts = blk.graph.route(from, h.hatch_top())
		else:
			pts = _ground_route(br, from, h.hatch_top())
		if pts.is_empty():
			return false
		pts.append(h.hatch_foot())
		pts.append(dest)
		s.follow(pts, speed)
		downs += 1
		return true

	var m: Dictionary = h.mouth_near(from)
	if m.is_empty():
		return false
	if h_dest_below == null and not h.hatch_open:
		return false
	var route: = _ground_route(br, from, m.out)
	if route.is_empty():
		return false
	route.append(m. in )
	if h_dest_below != null:
		route.append(dest)
		s.follow(route, speed)
	else:
		route.append(h.hatch_foot())
		route.append(h.hatch_top())
		s.follow(route, speed)
		BasementWalk.owe(s, dest, speed)
	ins += 1
	return true












static var out_on: bool = not UserArgs.args.has("--oldhouseout")


static func _out_by_the_bottom(br, s, from: Vector3, dest: Vector3, speed: float) -> bool:
	if from.y <= -0.55:
		return false
	var h = FobHouse.house_at(from)
	if h == null or h.fallen or not h.raised or not h.hatch_open or h.fob == null or not is_instance_valid(h.fob)\
	or int(h.fob.team) != int(s.team):
		return false
	if FobHouse.house_at(dest) == h:
		return false
	var m: Dictionary = h.mouth_near(dest)
	if m.is_empty():
		return false
	var pts: = _ground_route(br, from, h.hatch_top())
	if pts.is_empty():
		return false
	pts.append(h.hatch_foot())
	pts.append(m. in )
	pts.append(m.out)
	s.follow(pts, speed)
	BasementWalk.owe(s, dest, speed)
	outs += 1
	bottom_outs += 1
	return true


static func _from_below(br, s, h, h_dest_below, dest: Vector3, speed: float) -> bool:
	if h_dest_below == h:
		s.follow(PackedVector3Array([dest]), speed)
		return true
	var up: bool = h.raised and not h.fallen and h.hatch_open\
	and (h.b.rect as Rect2).grow(0.05).has_point(Vector2(dest.x, dest.z)) and dest.y > -0.55
	if up:
		s.follow(PackedVector3Array([h.hatch_foot(), h.hatch_top()]), speed)
		BasementWalk.owe(s, dest, speed)
		outs += 1
		return true
	var m: Dictionary = h.mouth_near(dest)
	if m.is_empty():
		return false
	s.follow(PackedVector3Array([m. in , m.out]), speed)
	BasementWalk.owe(s, dest, speed)
	outs += 1
	return true




static func _ground_route(br, from: Vector3, to: Vector3) -> PackedVector3Array:
	var out: = PackedVector3Array()
	var ground_from: = from
	var from_b = br._storey_of(from)
	if from_b != null:
		out.append_array(RoofWalk.to_head(from_b, from))
		out.append(from_b.stair_foot)
		ground_from = from_b.stair_foot
	var map = br.map
	if map == null:
		return PackedVector3Array()
	map.apply_weights(br.body.team)
	var mid: PackedVector3Array = map.find_path(ground_from, to)


	if mid.is_empty() or map.last_path_deferred:
		return PackedVector3Array()
	var last: Vector3 = mid[mid.size() - 1]
	if map.last_path_partial and Vector2(last.x - to.x, last.z - to.z).length() > NEAR_ENOUGH:
		return PackedVector3Array()
	out.append_array(mid)
	if out.is_empty() or Vector2(out[out.size() - 1].x - to.x, out[out.size() - 1].z - to.z).length() > 0.3:
		out.append(to)
	return out
