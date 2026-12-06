class_name DoorLine
extends RefCounted


























static var on: bool = not UserArgs.args.has("--nocqbhome") and not UserArgs.args.has("--olddoorline")

const CQB_DIALS: = preload("res://scripts/ai/cqb_dials.gd")


const LEAD: = 0.75

const ZONE: = 1.35


const CATCH: = 0.35

const STOREY: = 1.4

const SAME: = 0.12


static var threaded: = 0
static var refused: = 0



static func thread(br: SoldierBrain, p: PackedVector3Array, from: Vector3) -> PackedVector3Array:
	if not on or br == null or p.is_empty() or br.game == null:
		return p
	var pts: = PackedVector3Array()
	pts.append(from)
	pts.append_array(p)

	var blds: Array[BuildingGen.Building] = []
	for i: int in pts.size():
		_touch(br.game, pts[i], blds)
		if i + 1 < pts.size():
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[i + 1]
			if Vector2(b.x - a.x, b.z - a.z).length() > 3.0:
				_touch(br.game, (a + b) * 0.5, blds)
	if blds.is_empty():
		return p
	var changed: = false
	for bld: BuildingGen.Building in blds:
		for o: BuildingGen.Opening in bld.openings:
			if not o.is_door:
				continue
			var got: PackedVector3Array = _through(br, bld, o, pts)
			if got.size() > 0:
				pts = got
				changed = true
	if not changed:
		return p
	var out: = PackedVector3Array()
	for i: int in range(1, pts.size()):
		out.append(pts[i])
	return out


static func _touch(game: Node, at: Vector3, blds: Array[BuildingGen.Building]) -> void :
	var b: BuildingGen.Building = CqbHome.building_of(game, at, 1.2)
	if b != null and not b.fallen and not blds.has(b):
		blds.append(b)




static func _through(br: SoldierBrain, bld: BuildingGen.Building, o: BuildingGen.Opening, pts: PackedVector3Array) -> PackedVector3Array:
	var n: = Vector3(o.normal.x, 0.0, o.normal.z)
	if n.length_squared() < 0.0001:
		return PackedVector3Array()
	n = n.normalized()
	var along: = Vector3( - n.z, 0.0, n.x)
	var half: float = o.width() * 0.5
	var c: Vector3 = o.pos
	for i: int in range(pts.size() - 1):
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var sa: float = Vector2(a.x - c.x, a.z - c.z).dot(Vector2(n.x, n.z))
		var sb: float = Vector2(b.x - c.x, b.z - c.z).dot(Vector2(n.x, n.z))
		if sa * sb >= 0.0:
			continue
		var t: float = sa / (sa - sb)
		var x: Vector3 = a + (b - a) * t
		var lat: float = absf(Vector2(x.x - c.x, x.z - c.z).dot(Vector2(along.x, along.z)))
		if lat > half + CATCH:
			continue

		if bld.has_upper and x.y > float(bld.upper_y) - 0.6:
			continue
		if absf(a.y - b.y) > STOREY:
			continue
		return _splice(br, pts, i, c, n, half, sa > 0.0, x.y)
	return PackedVector3Array()











static func _splice(br: SoldierBrain, pts: PackedVector3Array, i: int, c: Vector3, n: Vector3, half: float, 
		from_out: bool, y: float) -> PackedVector3Array:
	var sgn: float = 1.0 if from_out else -1.0
	var along: = Vector3( - n.z, 0.0, n.x)
	var last_i: int = pts.size() - 1

	var lo: int = i
	while lo > 0 and _side(pts[lo], c, n) * sgn >= -0.05 and _flat(pts[lo], c) < CQB_DIALS.door_zone:
		lo -= 1

	var hi: int = i + 1
	while hi < last_i and _side(pts[hi], c, n) * sgn <= 0.05 and _flat(pts[hi], c) < CQB_DIALS.door_zone:
		hi += 1
	var before: Vector3 = pts[lo]
	var after: Vector3 = pts[hi]
	var out_b: float = _side(before, c, n) * sgn
	var lat_b: float = absf(Vector2(before.x - c.x, before.z - c.z).dot(Vector2(along.x, along.z)))
	var in_a: float = - _side(after, c, n) * sgn
	var lat_a: float = absf(Vector2(after.x - c.x, after.z - c.z).dot(Vector2(along.x, along.z)))
	var put: = PackedVector3Array()
	var k_out: float = -1.0
	var lead: float = CQB_DIALS.door_lead
	if out_b > lead + 0.2:
		k_out = lead
	elif lat_b > half:
		k_out = clampf(out_b - 0.1, 0.0, lead)
	if k_out >= 0.0:
		var first: = Vector3(c.x + n.x * k_out * sgn, y, c.z + n.z * k_out * sgn)
		if before.distance_to(first) > SAME:
			put.append(first)
	if in_a > lead + 0.2 or lat_a > half:
		var second: = Vector3(c.x - n.x * lead * sgn, y, c.z - n.z * lead * sgn)
		if after.distance_to(second) > SAME:
			put.append(second)
	if put.is_empty():
		return PackedVector3Array()


	var legs: = PackedVector3Array()
	legs.append(before)
	legs.append_array(put)
	legs.append(after)
	for k: int in range(legs.size() - 1):
		var crosses: bool = _side(legs[k], c, n) * _side(legs[k + 1], c, n) < 0.0
		if not _walkable(br, legs[k], legs[k + 1], not crosses):
			_count(&"DoorLine.refused")
			return PackedVector3Array()
	var out: = PackedVector3Array()
	for k: int in range(0, lo + 1):
		out.append(pts[k])
	out.append_array(put)
	for k: int in range(hi, pts.size()):
		out.append(pts[k])
	_count(&"DoorLine.threaded")
	return out


static func _flat(p: Vector3, c: Vector3) -> float:
	return Vector2(p.x - c.x, p.z - c.z).length()


static func _side(p: Vector3, c: Vector3, n: Vector3) -> float:
	return Vector2(p.x - c.x, p.z - c.z).dot(Vector2(n.x, n.z))




static func _walkable(br: SoldierBrain, a: Vector3, b: Vector3, rays: bool) -> bool:
	if br.map != null and not br.map.walk_clear(a, b):
		return false
	if not rays:
		return true
	var s: Soldier = br.body
	if s == null or not s.is_inside_tree():
		return true
	var dss: PhysicsDirectSpaceState3D = s.get_world_3d().direct_space_state
	for h: float in [0.45, 1.2]:
		var rq: = PhysicsRayQueryParameters3D.create(Vector3(a.x, a.y + h, a.z), Vector3(b.x, b.y + h, b.z), Soldier.LAYER_WORLD)
		rq.collide_with_areas = false
		if not dss.intersect_ray(rq).is_empty():
			return false
	return true


static func _count(what: StringName) -> void :
	if TickCrew.phase and not TickCrew.tally(what):
		return
	if what == &"DoorLine.threaded":
		threaded += 1
	elif what == &"DoorLine.refused":
		refused += 1
