class_name BlockRoute
extends RefCounted

















const UPPER_Y: = PanelLayout.STOREY_H - 0.9



const HEAP_GROUND: = preload("res://scripts/world/heap_ground.gd")











static func block_at(game: Node, p: Vector3):
	if game == null or p.y < UPPER_Y:
		return null
	var b = block_over(game, p)
	if b != null and HEAP_GROUND.floor_on and not HEAP_GROUND.floor_under(b, p):
		return null
	return b




static func block_over(game: Node, p: Vector3):
	if game == null:
		return null
	var arena = game.get("arena")
	if arena == null:
		return null
	var blocks = arena.get("blocks")
	if blocks == null or (blocks as Array).is_empty():
		return null
	var q: = Vector2(p.x, p.z)
	for b in _near(blocks, q):
		if is_instance_valid(b) and (b.layout.rect as Rect2).grow(0.4).has_point(q):
			return b
	return null







const CELL: = 16.0
static var _cells: = {}
static var _cells_of: Array = []
static var _cells_n: = -1


static func _near(blocks: Array, q: Vector2) -> Array:
	if not is_same(blocks, _cells_of) or blocks.size() != _cells_n:
		_cells.clear()
		_cells_of = blocks
		_cells_n = blocks.size()
		for b in blocks:
			if not is_instance_valid(b):
				continue
			var r: Rect2 = (b.layout.rect as Rect2).grow(0.4)
			for cx in range(floori(r.position.x / CELL), floori(r.end.x / CELL) + 1):
				for cz in range(floori(r.position.y / CELL), floori(r.end.y / CELL) + 1):
					var k: = Vector2i(cx, cz)
					if not _cells.has(k):
						_cells[k] = []
					(_cells[k] as Array).append(b)
	return _cells.get(Vector2i(floori(q.x / CELL), floori(q.y / CELL)), [])





static func stair_for(game: Node, a: Vector3, b: Vector3) -> PackedVector3Array:
	if game == null:
		return PackedVector3Array()
	var arena = game.get("arena")
	if arena == null:
		return PackedVector3Array()
	var blocks = arena.get("blocks")
	if blocks == null:
		return PackedVector3Array()
	var qa: = Vector2(a.x, a.z)
	var qb: = Vector2(b.x, b.z)
	for blk in blocks:
		if not is_instance_valid(blk):
			continue
		var r: Rect2 = (blk.layout.rect as Rect2).grow(0.4)
		if r.has_point(qa) and r.has_point(qb):
			return blk.graph.stair_leg(a, b)
	return PackedVector3Array()




static func splice(brain, from: Vector3, dest: Vector3, speed: float) -> bool:
	var game = brain.game
	var fb = block_at(game, from)
	var tb = block_at(game, dest)
	if fb == null and tb == null:
		return false
	var body = brain.body
	if fb != null and fb == tb:
		body.follow(fb.graph.route(from, dest), speed)
		return true
	var out: = PackedVector3Array()
	var ground_from: = from
	var ground_to: = dest
	if fb != null:
		var down: PackedVector3Array = fb.graph.route_out(from, dest)





		if down.is_empty() and from.y > UPPER_Y:
			brain._path_fail_streak += 1
			return true
		out.append_array(down)
		ground_from = fb.graph.exit(from, dest)
	if tb != null:
		ground_to = tb.graph.entry(dest, ground_from)
	var map = brain.map
	if map != null:
		map.apply_weights(body.team)
		var mid: PackedVector3Array = map.find_path(ground_from, ground_to)
		if mid.is_empty():
			if brain._large_battle_ai() and map.last_path_deferred:
				brain._path_fail_streak += 1
				if out.is_empty():
					return true
				body.follow(out, speed)
				return true
			if not brain._straight_ok(ground_from, ground_to):
				brain._path_fail_streak += 1
				if not out.is_empty():
					body.follow(out, speed)
				return true
			out.append(ground_to)
		elif map.last_path_partial:

			out.append_array(mid)
			body.follow(out, speed)
			return true
		else:
			mid[mid.size() - 1] = ground_to
			out.append_array(mid)
	else:
		out.append(ground_to)
	if tb != null:
		out.append_array(tb.graph.route_in(dest, ground_from))
	body.follow(out, speed)
	return true
