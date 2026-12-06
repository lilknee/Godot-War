class_name SpotFree
extends RefCounted














static var on: bool = not UserArgs.args.has("--oldspotfree")

const AFTER_ACTS: = 2

const RINGS: Array[float] = [1.0, 1.6, 2.4, 3.4, 4.6]
const BEARINGS: = 12

const CLIMB: = 1.3

const CLEAR: = 0.06

const GLIDE: = 9.0

static var freed: = 0



static func lift(br: SoldierBrain, b: Soldier, tried: = 0) -> Vector3:
	if not on or b.keeping_station() or not b.is_inside_tree() or b._cap == null:
		return Vector3.INF
	var at: = _find(br, b, tried)
	if at == Vector3.INF and heap_out_on:
		at = _out_of_heap(br, b)
		if at != Vector3.INF:
			heap_outs += 1
	if at == Vector3.INF:
		return at
	if not TickCrew.phase or TickCrew.tally(&"SpotFree.freed"):
		freed += 1
	b.velocity = Vector3.ZERO
	b.spot_veto = PackedVector3Array()
	b.spot_faces.clear()


	var tw: = b.create_tween()
	tw.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(b, "global_position", at, maxf(b.global_position.distance_to(at) / GLIDE, 0.15))
	return at











static var heap_out_on: = not UserArgs.args.has("--oldheapout")
const HEAP_REACH: = 14.0

static var heap_outs: = 0


static func _out_of_heap(br: SoldierBrain, b: Soldier) -> Vector3:
	var map = br.game.get("map") if br.game != null else null
	if map == null or b._cap == null:
		return Vector3.INF
	var here: = b.global_position
	var dss: = b.get_world_3d().direct_space_state
	var q: = PhysicsShapeQueryParameters3D.new()
	q.shape = b._cap.shape
	q.collision_mask = Soldier.BODY_MASK

	var top: = maxf(here.y, 0.0) + 2.5
	var way: = _way(b)
	var dirs: Array = []
	for k in 24:
		var a: = TAU * float(k) / 24.0
		dirs.append(Vector3(cos(a), 0.0, sin(a)))
	dirs.sort_custom( func(x: Vector3, y: Vector3) -> bool: return x.dot(way) > y.dot(way))
	var r: = 1.0
	while r <= HEAP_REACH:
		for d: Vector3 in dirs:
			var p: Vector3 = Vector3(here.x, 0.0, here.z) + d * r
			if not map.covers(p) or map.is_solid_world(p):
				continue
			var hit: = dss.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x, top, p.z), 
				Vector3(p.x, top - 8.0, p.z), Soldier.LAYER_WORLD))
			if hit.is_empty() or (hit.normal as Vector3).y < 0.7:
				continue
			var y: float = (hit.position as Vector3).y
			if y < WaterNet.WATER_Y + Soldier.SHORE_ABOVE:
				continue
			q.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, y + 0.86 + CLEAR, p.z))
			if not dss.intersect_shape(q, 1).is_empty():
				continue
			return Vector3(p.x, y + 0.02, p.z)
		r += 0.75
	return Vector3.INF



static func _way(b: Soldier) -> Vector3:
	var here: = b.global_position
	if b.path_index < b.path.size():
		var d: Vector3 = b.path[mini(b.path_index + 1, b.path.size() - 1)] - here
		d.y = 0.0
		if d.length_squared() > 0.01:
			return d.normalized()
	var pv: = Vector3(b._route_dir.x, 0.0, b._route_dir.z)
	if pv.length_squared() < 0.0001:
		pv = Vector3(b._planar_velocity.x, 0.0, b._planar_velocity.z)
	return pv.normalized() if pv.length_squared() > 0.0001 else Vector3.ZERO



static func _find(br: SoldierBrain, b: Soldier, tried: int) -> Vector3:
	var here: = b.global_position
	var way: = _way(b)
	var dss: = b.get_world_3d().direct_space_state
	var q: = PhysicsShapeQueryParameters3D.new()
	q.shape = b._cap.shape
	q.collision_mask = Soldier.BODY_MASK
	var map = br.game.get("map") if br.game != null else null
	var dirs: Array = []
	for k in BEARINGS:
		var a: = TAU * float(k) / float(BEARINGS)
		dirs.append(Vector3(cos(a), 0.0, sin(a)))
	dirs.sort_custom( func(x: Vector3, y: Vector3) -> bool: return x.dot(way) > y.dot(way))

	var first: = mini(tried, RINGS.size() - 1)
	for straight in ([true, false] if tried == 0 else [false]):
		for ri in range(first, RINGS.size()):
			var r: float = RINGS[ri]
			for d: Vector3 in dirs:
				var at: = _ground(dss, q, map, here, here + d * r, straight)
				if at != Vector3.INF:
					return at
	return Vector3.INF



static func _ground(dss: PhysicsDirectSpaceState3D, q: PhysicsShapeQueryParameters3D, map, here: Vector3, p: Vector3, 
		straight: bool) -> Vector3:
	if map != null:
		var c: Vector2i = map.world_to_fine(p)
		if c.x < 0 or c.y < 0 or c.x >= map.N or c.y >= map.N or map.solid[c.y * map.N + c.x] != 0:
			return Vector3.INF
	var hit: = dss.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x, here.y + CLIMB + 0.2, p.z), 
		Vector3(p.x, here.y - CLIMB, p.z), Soldier.LAYER_WORLD))
	if hit.is_empty() or (hit.normal as Vector3).y < 0.7:
		return Vector3.INF
	var y: = (hit.position as Vector3).y
	if y < WaterNet.WATER_Y + Soldier.SHORE_ABOVE and here.y >= WaterNet.WATER_Y + Soldier.SHORE_ABOVE:
		return Vector3.INF
	q.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, y + 0.86 + CLEAR, p.z))
	if not dss.intersect_shape(q, 1).is_empty():
		return Vector3.INF
	if straight:
		var lo: = here + Vector3.UP * 0.5
		var to: = Vector3(p.x, y + 0.5, p.z)
		if not dss.intersect_ray(PhysicsRayQueryParameters3D.create(lo, to, Soldier.LAYER_WORLD)).is_empty():
			return Vector3.INF
	return Vector3(p.x, y + 0.02, p.z)

















static var pocket_on: bool = not UserArgs.args.has("--oldpocket")
const POCKET_GAIN: = 1.5
const POCKET_RINGS: Array[float] = [0.8, 1.6, 2.4, 3.4, 4.6, 6.0]
const POCKET_TRIES: = 6

const POCKET_WET: = 0.3

static var pocket_leads: = 0
static var pocket_none: = 0



static func under_deck(g, p: Vector3) -> bool:
	if g == null or p.y > -0.6 or g.get("arena") == null or g.arena == null:
		return false
	for b in g.arena.bridges:
		if not is_instance_valid(b) or not b.built:
			continue
		var lo: Vector2 = b.local(p)
		if absf(lo.x) <= b.ramp_end() and absf(lo.y) <= Bridge.DECK_W * 0.5 + Bridge.SIDE_PAD\
		and p.y < float(b.deck_y) - 1.0:
			return true
	return false




static func lead_out(br: SoldierBrain, from: Vector3, dest: Vector3) -> PackedVector3Array:
	var out: = PackedVector3Array()
	var b: Soldier = br.body
	var map: TacticalMap = br.map

	if not pocket_on or b == null or map == null or map is TunnelMap or br.game == null or not b.is_inside_tree()\
	or b._cap == null:
		return out
	var flags: = [map.last_path_ok, map.last_path_partial, map.last_path_failed, map.last_path_deferred]
	var dss: = b.get_world_3d().direct_space_state
	var q: = PhysicsShapeQueryParameters3D.new()
	q.shape = b._cap.shape
	q.collision_mask = Soldier.BODY_MASK
	var arena = br.game.get("arena")
	var w = arena.get("water") if arena != null else null
	var way: = Vector3(dest.x - from.x, 0.0, dest.z - from.z)
	way = way.normalized() if way.length_squared() > 0.0001 else Vector3.ZERO
	var dirs: Array = []
	for k in 16:
		var a: = TAU * float(k) / 16.0
		dirs.append(Vector3(cos(a), 0.0, sin(a)))
	dirs.sort_custom( func(x: Vector3, y: Vector3) -> bool: return x.dot(way) > y.dot(way))
	var here_cell: Vector2i = map.nearest_free(from)
	var d0: = Vector2(dest.x - from.x, dest.z - from.z).length()



	var cands: Array = _deck_side_out(br.game, from)
	for r: float in POCKET_RINGS:
		for d: Vector3 in dirs:
			cands.append(from + d * r)
	var tries: = 0
	for c: Vector3 in cands:
		var at: = _ground(dss, q, map, from, c, true)
		if at == Vector3.INF:
			continue

		if w != null and (float(w.depth_at(Vector2(at.x, at.z))) > POCKET_WET or at.y < from.y - 0.3):
			continue

		if under_deck(br.game, at) or map.nearest_free(at) == here_cell:
			continue
		tries += 1
		var p: PackedVector3Array = map.find_path(at, dest)
		if not p.is_empty() and not map.last_path_deferred:
			var e: Vector3 = p[p.size() - 1]
			var gain: = d0 - Vector2(dest.x - e.x, dest.z - e.z).length()
			if not map.last_path_partial or gain > POCKET_GAIN + from.distance_to(at):
				out.append(at)
				out.append_array(p)
				if not TickCrew.phase or TickCrew.tally(&"SpotFree.pocket_leads"):
					pocket_leads += 1
				return out
		if tries >= POCKET_TRIES:
			break
	map.last_path_ok = flags[0]
	map.last_path_partial = flags[1]
	map.last_path_failed = flags[2]
	map.last_path_deferred = flags[3]
	if not TickCrew.phase or TickCrew.tally(&"SpotFree.pocket_none"):
		pocket_none += 1
	return out





static func _deck_side_out(g, from: Vector3) -> Array:
	var out: Array = []
	if g == null or g.get("arena") == null or g.arena == null:
		return out
	for b in g.arena.bridges:
		if not is_instance_valid(b) or not b.built:
			continue
		var lo: Vector2 = b.local(from)
		var reach: float = b.ramp_end()
		if absf(lo.x) > reach or absf(lo.y) > Bridge.DECK_W * 0.5 + Bridge.SIDE_PAD or from.y >= float(b.deck_y) - 1.0:
			continue
		var side: = 1.0 if lo.y >= 0.0 else -1.0
		var off: = Bridge.DECK_W * 0.5 + Bridge.SIDE_PAD + 0.9
		var toward: = 1.0 if lo.x >= 0.0 else -1.0
		for s2: float in [side, - side]:
			var a: float = lo.x
			for k in 14:
				out.append(b.origin + b.ax * a + b.sd * (s2 * off))
				a += toward * 1.5
				if absf(a) > reach + 3.0:
					break
	return out
