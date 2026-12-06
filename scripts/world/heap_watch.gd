class_name HeapWatch
extends RefCounted




















static var on: bool = not UserArgs.args.has("--oldheapwatch")

const HEAP_GROUND: = preload("res://scripts/world/heap_ground.gd")
const EVERY_S: = 2.0
const STILL_M: = 0.6
const LOOKS: = 2

const TOP_Y: = 2.4

static var freed: = 0

static var _rects: Array[Rect2] = []
static var _arena_id: = 0
static var _t: = 0.0

static var _stood: = {}



static func note(g: Game, rects: Array[Rect2]) -> void :
	if not on or g == null or g.arena == null:
		return
	_same_map(g)
	for r in rects:
		if not _rects.has(r):
			_rects.append(r)


static func _same_map(g: Game) -> void :
	var id: int = g.arena.get_instance_id()
	if id != _arena_id:
		_arena_id = id
		_rects.clear()
		_stood.clear()
		_t = g.sim_time












static var built_on: bool = not UserArgs.args.has("--oldheapbuilt")
static var _scanned_id: = 0

static var built: = 0


static func _scan_built(g: Game) -> void :
	var id: int = g.arena.get_instance_id()
	if id == _scanned_id:
		return
	_scanned_id = id
	built = 0

	if not built_on or HEAP_GROUND.floor_on:
		return
	var boxes: Array = g.arena.boxes
	for blk in g.arena.blocks:
		if not is_instance_valid(blk) or blk.get("rubbles") == null:
			continue
		for heap in blk.rubbles:
			if heap == null:
				continue
			for bid: int in heap.boxes:
				if bid < 0 or bid >= boxes.size():
					continue
				var b: Dictionary = boxes[bid]
				if bool(b.get("dead", false)):
					continue
				var c: Vector3 = b.center
				var z: Vector3 = b.size
				var r: = Rect2(c.x - z.x * 0.5, c.z - z.z * 0.5, z.x, z.z)
				if not _rects.has(r):
					_rects.append(r)
					built += 1



static func pump(g: Game, _delta: float) -> bool:
	if not on or g == null or g.arena == null or g.map == null or Net.puppet():
		return false
	_same_map(g)
	_scan_built(g)
	var ground: bool = HEAP_GROUND.floor_on and not (g.arena.blocks as Array).is_empty()
	if _rects.is_empty() and not ground:
		return false


	var now: float = g.sim_time
	if now < _t:
		_t = now
	if now - _t < EVERY_S:
		return false
	_t = now
	_same_map(g)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	if ground:
		_ground_look(g, space)
	if _rects.is_empty():
		return true
	var seen: = {}
	for s in g.soldiers:
		if not is_instance_valid(s) or s.dead or s.stowed() or s.carrier != null:
			continue
		var p: Vector3 = s.global_position
		var here: = Vector2(p.x, p.z)
		var inside: = false
		for r in _rects:
			if r.has_point(here):
				inside = true
				break
		if not inside:
			continue
		if not _in_heap(g, space, s, p):
			continue
		var id: int = s.get_instance_id()
		var was: Array = _stood.get(id, [])
		var looks: = 1
		if was.size() == 2 and (was[0] as Vector3).distance_to(p) <= STILL_M:
			looks = int(was[1]) + 1
		if looks >= LOOKS:
			if _set_down(g, s, p):
				continue
		seen[id] = [p, looks]
	_stood = seen
	return true




static func _in_heap(g: Game, space: PhysicsDirectSpaceState3D, s: Soldier, p: Vector3) -> bool:
	if p.y < -0.6:
		return false
	if p.y <= TOP_Y:
		return p.y > 0.5 or g.map.is_solid_world(Vector3(p.x, 0.0, p.z))
	var q: = PhysicsRayQueryParameters3D.create(p + Vector3(0.0, 0.5, 0.0), p - Vector3(0.0, 0.9, 0.0), Soldier.LAYER_WORLD)
	q.exclude = [s.get_rid()]
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty():
		return false
	var n: Node = hit.get("collider") as Node
	var up: = 0
	while n != null and up < 4:
		var nm: String = String(n.name)
		if nm.begins_with("Rubble") or nm.begins_with("Heap"):
			return true
		n = n.get_parent()
		up += 1
	return false




static func _set_down(g: Game, s: Soldier, p: Vector3) -> bool:
	var here: = Vector2(p.x, p.z)
	var cell: Vector2i = g.map.nearest_free(Vector3(p.x, 0.0, p.z))
	var w: Vector3 = g.map.fine_to_world(cell.x, cell.y)
	var to: = Vector2(w.x, w.z)
	var ok: bool = to.distance_to(here) <= Game.HEAP_FREE_REACH
	for r in _rects:
		if r.grow(Sandbags.BODY_R).has_point(to):
			ok = false
			break
	if not ok:
		var patch: = Rect2()
		for r in _rects:
			if r.grow(Game.HEAP_FREE_REACH).has_point(here):
				patch = r if patch.size.x <= 0.0 else patch.merge(r)
		var best_d: = INF
		var c: = patch.get_center()
		var out_r: float = maxf(patch.size.x, patch.size.y) * 0.5 + 1.6
		for k in 16:
			var cand: Vector2 = c + Vector2.from_angle(TAU * float(k) / 16.0) * out_r
			var c3: = Vector3(cand.x, 0.0, cand.y)
			if g.map.is_solid_world(c3) or not g.map.covers(c3):
				continue
			var d: float = cand.distance_to(here)
			if d < best_d:
				best_d = d
				to = cand
		ok = best_d < INF
	if not ok:
		return false
	s.global_position = Vector3(to.x, 0.0, to.y)
	s.velocity = Vector3.ZERO
	s.reset_physics_interpolation()
	freed += 1
	last_line = "%s set down off a heap's boxes at (%.1f, %.1f), %.1f m, from %.1f m up" % [s.name, to.x, to.y, to.distance_to(here), p.y]
	if g._log:
		print("[heapwatch] %s set down off the heap at (%.1f, %.1f), %.1f m, from %.1f m up" % [s.name, to.x, to.y, to.distance_to(here), p.y])
	return true















const GO_LOOKS: = 3
const GO_FAILS: = 2


const UNDER_M: = 0.45

const GROUND_CELL: = 32.0
static var _waits: = {}

static var stood_up: = 0

static var ground_freed: = 0

static var last_line: = ""


static func _ground_look(g: Game, space: PhysicsDirectSpaceState3D) -> void :


	var cells: = {}
	for blk in g.arena.blocks:
		if not is_instance_valid(blk) or blk.get("rubbles") == null or (blk.rubbles as Array).is_empty():
			continue
		for heap in blk.rubbles:
			if heap == null or not bool(heap.on_ground):
				continue
			var r: Rect2 = heap.reach
			for cx in range(floori(r.position.x / GROUND_CELL), floori(r.end.x / GROUND_CELL) + 1):
				for cz in range(floori(r.position.y / GROUND_CELL), floori(r.end.y / GROUND_CELL) + 1):
					var key: = Vector2i(cx, cz)
					if not cells.has(key):
						cells[key] = []
					(cells[key] as Array).append([heap, blk])
	if cells.is_empty():
		_waits.clear()
		return
	var seen: = {}
	for s in g.soldiers:
		if not is_instance_valid(s) or s.dead or s.stowed() or s.carrier != null:
			continue
		var p: Vector3 = s.global_position
		if p.y <= -0.6:
			continue
		var near = cells.get(Vector2i(floori(p.x / GROUND_CELL), floori(p.z / GROUND_CELL)))
		if near == null:
			continue

		var q: = Vector2(p.x, p.z)
		var his = null
		var top: = - INF
		for e: Array in near:
			var heap = e[0]
			if not (heap.reach as Rect2).has_point(q):
				continue
			var t: float = heap.top_at(p)
			if t == - INF or t <= top:
				continue

			var blk = e[1]
			if (blk.layout.rect as Rect2).has_point(q) and HEAP_GROUND.floor_under(blk, Vector3(p.x, 400.0, p.z)):
				continue
			top = t
			his = heap
		if his == null:
			continue




		if top > 0.12 and top - p.y >= UNDER_M:
			s.global_position = Vector3(p.x, top + 0.14, p.z)
			s.velocity.y = 0.0
			s.reset_physics_interpolation()
			stood_up += 1
			last_line = "%s was %.1f m under the top of a block's heap at %.0f,%.0f: stood on it" % [s.name, top - p.y, p.x, p.z]
			if PlayLog.on:
				PlayLog.note("STUCK", last_line)
			continue

		if s.downed or top <= 0.12 or absf(p.y - top) > 0.6:
			continue
		var br: = s.brain as SoldierBrain
		if br == null or s.is_moving():
			continue

		var st: int = br.state
		if st != SoldierBrain.State.ADVANCE and st != SoldierBrain.State.MOVE_TO_COVER\
		and st != SoldierBrain.State.REPOSITION and st != SoldierBrain.State.MANOEUVRE\
		and st != SoldierBrain.State.WITHDRAW and st != SoldierBrain.State.RESCUE_GO:
			continue



		if br._path_fail_streak < GO_FAILS:
			continue
		var id: int = s.get_instance_id()
		var was: Array = _waits.get(id, [])
		var looks: = 1
		if was.size() == 2 and (was[0] as Vector3).distance_to(p) <= STILL_M:
			looks = int(was[1]) + 1
		if looks >= GO_LOOKS and _set_off(g, space, s, p, his):
			continue
		seen[id] = [p, looks]
	_waits = seen



static func _set_off(g: Game, space: PhysicsDirectSpaceState3D, s: Soldier, p: Vector3, heap) -> bool:
	var reach: Rect2 = (heap.reach as Rect2).grow(0.8)
	var here: = Vector2(p.x, p.z)
	var way: = Vector2.ZERO
	var to: Vector3 = (s.brain as SoldierBrain).order_at
	if to != Vector3.INF:
		way = Vector2(to.x - p.x, to.z - p.z).normalized()
	var best: = Vector2.INF
	var best_c: = INF
	for k in 16:
		var d: = Vector2.from_angle(TAU * float(k) / 16.0)
		var r: = 1.0
		while r < 40.0 and reach.has_point(here + d * r):
			r += 1.0
		var c: = here + d * (r + 0.6)
		var c3: = Vector3(c.x, 0.0, c.y)
		if not g.map.covers(c3) or g.map.is_solid_world(c3):
			continue
		var cost: = r - d.dot(way) * 3.0
		if cost < best_c:
			best_c = cost
			best = c
	if best == Vector2.INF:
		return false
	var y: = 0.0
	var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(best.x, 6.0, best.y), 
		Vector3(best.x, -1.0, best.y), Soldier.LAYER_WORLD))
	if not hit.is_empty():
		y = maxf((hit.position as Vector3).y, 0.0)
	s.global_position = Vector3(best.x, y + 0.03, best.y)
	s.velocity = Vector3.ZERO
	s.reset_physics_interpolation()
	freed += 1
	ground_freed += 1
	var line: = "%s stood on a block's heap at %.0f,%.0f, %.1f m up, meaning to go and not going (routes refused %d): set down beside it at %.1f,%.1f" % [
		s.name, p.x, p.z, p.y, (s.brain as SoldierBrain)._path_fail_streak, best.x, best.y]
	last_line = "%s [state %s, his own order %s, a route asked and not yet given %s]" % [line, (s.brain as SoldierBrain).state_name(), 
		str((s.brain as SoldierBrain).has_order()), str((s.brain as SoldierBrain)._path_pending_dest != Vector3.INF)]
	if PlayLog.on:
		PlayLog.note("STUCK", line)
	if g._log:
		print("[heapwatch] " + line)
	return true
