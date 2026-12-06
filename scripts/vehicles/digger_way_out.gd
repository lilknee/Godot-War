class_name DiggerWayOut
extends RefCounted

































static var on: bool = not UserArgs.args.has("--olddiggerstand")

const ROOM: = 3.0

const STEP: = 1.0

const AWAY: = 55.0

const CELLS_MAX: = 2600


static var asked: = 0
static var refused: = 0
static var walled: = 0

static var last_us: = 0
static var most_cells: = 0




static func free_after(map, stand: Vector3, square: Rect2) -> bool:
	asked += 1
	var t0: = Time.get_ticks_usec()
	var out: = _free(map, stand, square)
	last_us = Time.get_ticks_usec() - t0
	if not out:
		refused += 1
	return out



static func free_now(map, at: Vector3) -> bool:
	return _free(map, at, Rect2(at.x, at.z, 0.0, 0.0), false)


static func _free(map, stand: Vector3, square: Rect2, wall: = true) -> bool:
	if map == null or map.clearance.is_empty() or map.veh_solid.is_empty():
		return true
	var n: int = map.N
	var mid: = square.get_center()
	var shut: = square.grow(ROOM) if wall else square
	var away2: = AWAY * AWAY

	var buckets: Array = []
	buckets.resize(int(AWAY) + 2)
	var seen: = {Vector2i.ZERO: true}
	var d0: = int(Vector2(stand.x, stand.z).distance_to(mid))
	if d0 >= int(AWAY):
		return true
	buckets[d0] = [Vector2i.ZERO]
	var top: = d0
	var cells: = 0
	while top >= 0:
		if buckets[top] == null or (buckets[top] as Array).is_empty():
			top -= 1
			continue
		var a: Vector2i = (buckets[top] as Array).pop_back()
		cells += 1
		if cells > CELLS_MAX:
			most_cells = maxi(most_cells, cells)
			return true
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var b: = a + d
			if seen.has(b):
				continue
			seen[b] = true
			var px: = stand.x + float(b.x) * STEP
			var pz: = stand.z + float(b.y) * STEP
			if wall and shut.has_point(Vector2(px, pz)):
				continue
			var p: = Vector3(px, 0.0, pz)
			if not map.covers(p):
				continue
			var c: Vector2i = map.world_to_fine(p)
			var k: = c.y * n + c.x
			if map.veh_solid[k] == 1 or map.clearance[k] < ROOM:
				continue
			var dx: = px - mid.x
			var dz: = pz - mid.y
			var dd: = dx * dx + dz * dz
			if dd >= away2:
				most_cells = maxi(most_cells, cells)
				return true
			var bi: = int(sqrt(dd))
			if buckets[bi] == null:
				buckets[bi] = []
			(buckets[bi] as Array).append(b)
			if bi > top:
				top = bi
	most_cells = maxi(most_cells, cells)
	return false
