class_name BlockGround
extends RefCounted
































const WALK_V: = 2.6
const WALK_W: = 2.2

const END_U: = 2.2
const END_W: = 2.0

const REACH: = 14.0
const SPUR_W: = 1.8


const ON_ROAD: = TownPlan.HIGHWAY_W * 0.5 * 0.9


const SETTLE: = 0.85
const DIRT: = 0.6
const DIRT_WAR: = 0.4





static func lay_all(arena: Arena) -> void :
	for pb in arena.blocks:
		if not is_instance_valid(pb) or pb.has_meta(&"ground_laid"):
			continue
		pb.set_meta(&"ground_laid", true)
		var mine: = _paths(arena, pb)
		_settle(arena, pb)

		pb.set_meta(&"foot_paths", mine)
		if arena.wall_foot != null:
			arena.wall_foot.add_building(pb.building)
		if arena.settle != null:
			for rd: TownPlan.Road in mine:
				arena.settle.stamp_path(Vector3(rd.a.x, 0.0, rd.a.y), Vector3(rd.b.x, 0.0, rd.b.y))
		if arena.plan != null:
			arena.plan.roads.append_array(mine)
		if CampaignBuild.timing:
			await CampaignBuild.point(&"block_ground")


static func _paths(arena: Arena, pb: PanelBlock) -> Array:
	var L: PanelLayout = pb.layout
	var out: Array = []
	var u0: = - END_U
	var u1: = L.length + END_U


	var a: = L.to_world(u0, - WALK_V)
	var b: = L.to_world(u1, - WALK_V)
	if not _clear(arena, a, b, WALK_W):
		a = L.to_world(0.4, - WALK_V)
		b = L.to_world(L.length - 0.4, - WALK_V)
	_add(out, a, b, WALK_W)
	for end_u: float in [u0, u1]:
		var yard_end: = L.to_world(end_u, - WALK_V)
		var street_end: = L.to_world(end_u, PanelLayout.DEPTH + WALK_V)

		if not _clear(arena, yard_end, street_end, END_W):
			continue
		_add(out, yard_end, street_end, END_W)


		var best_len: = INF
		var best_from: = Vector3.ZERO
		var best_to: = Vector3.ZERO
		var tries: Array = [[street_end, L.v_dir()], [yard_end, - L.v_dir()], 
			[(yard_end + street_end) * 0.5, L.u_dir() * signf(end_u)]]
		for t: Array in tries:
			var from: Vector3 = t[0]
			var hit = _reach_road(arena, from, t[1])
			if hit == null:
				continue
			var at: Vector3 = hit
			if at.distance_to(from) < best_len:
				best_len = at.distance_to(from)
				best_from = from
				best_to = at
		if best_len < INF:
			_add(out, best_from, best_to, SPUR_W)
	return out


static func _add(out: Array, a: Vector3, b: Vector3, w: float) -> void :
	if a.distance_to(b) < 0.3:
		return
	var rd: = TownPlan.Road.new(Vector2(a.x, a.z), Vector2(b.x, b.z), w, false, -1, 
		TownPlan.Road.Kind.PATH)
	rd.drawn = false
	out.append(rd)




static func _clear(arena: Arena, a: Vector3, b: Vector3, w: float) -> bool:
	var n: = maxi(1, int(ceil(a.distance_to(b) / 1.0)))
	var h: = w * 0.5
	for i in n + 1:
		var p: = a.lerp(b, float(i) / float(n))
		if not arena.ground_free(Rect2(p.x - h, p.z - h, w, w), 0.3, true):
			return false
	return true




static func _reach_road(arena: Arena, from: Vector3, dir: Vector3):
	if arena.field == null:
		return null
	var d: = dir.normalized()
	var step: = 0.5
	var h: = SPUR_W * 0.5
	var t: = step
	while t <= REACH:
		var p: = from + d * t
		if arena.field.distance_at(p) < ON_ROAD:
			return p
		if not arena.ground_free(Rect2(p.x - h, p.z - h, SPUR_W, SPUR_W), 0.3, true):
			return null
		t += step
	return null


static func _settle(arena: Arena, pb: PanelBlock) -> void :
	var r: Rect2 = pb.layout.rect
	var dirt: = clampf(DIRT + DIRT_WAR * float(pb.layout.war) / 3.0, 0.0, 1.0)
	arena.settle_ground([{"center": Vector3(r.get_center().x, 0.0, r.get_center().y), 
		"size": Vector3(r.size.x, 1.0, r.size.y)}], SETTLE, dirt)
