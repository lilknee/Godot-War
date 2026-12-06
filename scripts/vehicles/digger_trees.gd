class_name DiggerTrees
extends RefCounted


























static var on: bool = not UserArgs.args.has("--nodiggertrees")


const STEP: = 0.45



const AHEAD: = 1.15
const AHEAD_ARM: = 2.9

const MIN_SPEED: = 0.2

const BAND_PAD: = 0.5



static var pushes: = 0
static var felled: = 0
static var dozes: = 0
static var push_us_max: = 0



static func drives_over(v) -> bool:
	return on and v != null and int(v.kind) == Vehicle.Kind.EXCAVATOR


static func half_w() -> float:
	return Vehicle.HULL[Vehicle.Kind.EXCAVATOR].x * 0.5


static func half_l() -> float:
	return Vehicle.HULL[Vehicle.Kind.EXCAVATOR].z * 0.5





static func tick(v: Vehicle, before: Vector3) -> void :
	if v.game == null or v.tracks_dead or v.pit != null:
		return
	if absf(v._speed) < MIN_SPEED:
		return
	v._crush_acc += before.distance_to(v.global_position)
	if v._crush_acc < STEP:
		return
	v._crush_acc = 0.0
	push(v)



static func push(v: Vehicle) -> bool:
	if v.game == null or v.pit != null:
		return false
	var fwd: = - v.global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 1e-06:
		return false

	var way: = signf(v._speed) if absf(v._speed) > 0.05 else (-1.0 if v._reversing else 1.0)

	var rig: DiggerRig = v.digger_rig
	var ahead: = AHEAD_ARM if way > 0.0 and rig != null and rig.phase == DiggerRig.Ph.REST else AHEAD

	ahead = Vector2(ahead, 0.0).x

	var at: = v.global_position
	return fell(v.game, Vector3(at.x, 0.0, at.z), fwd.normalized() * way, ahead, false)




static func fell(g, centre: Vector3, lead: Vector3, ahead: float, replay: bool, quiet: = false) -> bool:
	if g == null or g.get("arena") == null or g.arena == null:
		return false
	var growth = g.arena.get("growth")
	if growth == null:
		return false

	if not growth.on_log.is_valid():
		growth.on_log = Callable(g, &"_on_log")
	var t0: = Time.get_ticks_usec()
	var crushed0: int = growth.logs_crushed
	var gone: Array = growth.fell_under_hull(centre, lead, half_w(), half_l(), ahead)
	push_us_max = maxi(push_us_max, Time.get_ticks_usec() - t0)
	if gone.is_empty() and growth.logs_crushed == crushed0:
		return false
	pushes += 1
	felled += gone.size()

	if not replay and Net.tells():
		NetDigger.rec_fell(centre, lead, ahead)
	if gone.is_empty():
		return true
	var dirty: = PackedInt32Array()
	var opened: Array = []
	for e: Dictionary in gone:
		if int(e.box) >= 0:
			dirty.append(int(e.box))
		var r: Rect2 = e.rect
		if r.size.x > 0.0:
			opened.append(r)
	if not dirty.is_empty() and g.has_method("_queue_geometry_update"):
		g._queue_geometry_update(dirty, opened)

	var audio = g.get("audio")
	if audio != null and not quiet:
		audio.play("digger_bite", centre + lead.normalized() * (half_l() + 0.6), randf_range(0.62, 0.74))
	return true








static func line_ok(v: Vehicle, a: Vector3, b: Vector3) -> bool:
	if v == null:
		return false
	return line_clear(v.game, v.map, a, b, v)




static func line_clear(g, m: TacticalMap, a: Vector3, b: Vector3, own = null) -> bool:
	if not on or g == null or m == null:
		return false
	if g.get("arena") == null or g.arena == null or g.arena.get("growth") == null:
		return false
	if not TacticalMap.use_vehicle_grid() or m.veh_solid.size() != m.N * m.N or m.solid.size() != m.N * m.N:
		return false
	if not m.covers(a) or not m.covers(b):
		return false

	if not _cells_ok(m, g.arena.growth, a, b):
		return false
	var half: = half_w()
	if Terraces.on and Terraces.crosses_face(a, b):
		return false
	if g.has_method("pit_crossed") and g.pit_crossed(a, b, half):
		return false
	if g.arena.line_crosses_building(a, b, half):
		return false
	return not _wreck_on(g, own, a, b, half) and not _box_on(g.arena, a, b, half)



static func spot_ok(v: Vehicle, p: Vector3) -> bool:
	return line_ok(v, p, p)



static func _box_on(arena, a: Vector3, b: Vector3, half: float) -> bool:
	var pa: = Vector2(a.x, a.z)
	var pb: = Vector2(b.x, b.z)
	for i in arena._doze_candidates(a, b, half * 2.0):
		var box: Dictionary = arena.boxes[i]
		if box.dead or box.get("tree_box", false):
			continue
		var sz: Vector3 = box.size
		if sz.y < 0.45:
			continue
		var c: Vector3 = box.center
		if Arena._seg_hits_rect(pa, pb, Vector2(c.x - sz.x * 0.5 - half, c.z - sz.z * 0.5 - half), 
				Vector2(c.x + sz.x * 0.5 + half, c.z + sz.z * 0.5 + half)):
			return true
	return false



static func _wreck_on(g, own, a: Vector3, b: Vector3, half: float) -> bool:
	var ab: = Vector2(b.x - a.x, b.z - a.z)
	var l2: = ab.length_squared()
	for w in g.vehicles:
		if w == own or not is_instance_valid(w) or not w.dead:
			continue
		var p: = Vector2(w.global_position.x - a.x, w.global_position.z - a.z)
		var t: = clampf(p.dot(ab) / l2, 0.0, 1.0) if l2 > 1e-06 else 0.0
		var r: float = Vehicle.HULL[w.kind].z * 0.5 + half
		if (p - ab * t).length_squared() < r * r:
			return true
	return false






static func _cells_ok(m: TacticalMap, growth, a: Vector3, b: Vector3) -> bool:
	var n: int = m.N
	var cell: = TacticalMap.CELL
	var org: float = m.ORIGIN
	var rad: = TacticalMap.VEHICLE_RADIUS
	var reach: = int(ceil(rad / cell))
	var r2: = (rad + cell * 0.5) * (rad + cell * 0.5)
	var vs: = m.veh_solid
	var so: = m.solid
	var vo: = m.veh_only if m.veh_only.size() == n * n else PackedByteArray()
	var io: = m.inf_only if m.inf_only.size() == n * n else PackedByteArray()
	var timber: = {}
	var timber_made: = false
	var judged: = {}
	var dx: = b.x - a.x
	var dz: = b.z - a.z
	var steps: = int(sqrt(dx * dx + dz * dz) / (cell * 0.7)) + 1
	for s in steps + 1:
		var px: = a.x + dx * float(s) / float(steps)
		var pz: = a.z + dz * float(s) / float(steps)
		var cx: = clampi(int((px - org) / cell), 0, n - 1)
		var cz: = clampi(int((pz - org) / cell), 0, n - 1)
		var k: = cz * n + cx
		if vs[k] == 0:
			continue
		if not vo.is_empty() and vo[k] == 1:
			return false

		if not timber_made:
			timber_made = true
			timber = growth.timber_cells(a, b, rad + BAND_PAD, TacticalMap.SOLDIER_RADIUS + cell, org, cell, n)
		for j in range(maxi(cz - reach, 0), mini(cz + reach, n - 1) + 1):
			for i in range(maxi(cx - reach, 0), mini(cx + reach, n - 1) + 1):
				var kk: = j * n + i
				if so[kk] == 0 or judged.has(kk):
					continue
				if not io.is_empty() and io[kk] == 1:
					continue
				var ox: = float(i - cx) * cell
				var oz: = float(j - cz) * cell
				if ox * ox + oz * oz > r2:
					continue
				if not timber.has(kk):
					return false
				judged[kk] = true
	return true







static func test_run(g, near: Vector3, reach: float, run: = 9.0, min_trees: = 1) -> Array:
	if not on or g == null or g.get("map") == null or g.map == null or g.get("arena") == null or g.arena == null\
	or g.arena.get("growth") == null:
		return []
	var m: TacticalMap = g.map
	var spots: PackedVector3Array = g.arena.growth.standing_at(near, reach)
	var order: Array = []
	for i in spots.size():
		order.append(i)
	order.sort_custom( func(x: int, y: int) -> bool:
		return spots[x].distance_squared_to(near) < spots[y].distance_squared_to(near))
	for n in mini(order.size(), 80):
		var t: Vector3 = spots[order[n]]
		t.y = 0.0
		for k in 8:
			var d: = Vector3(cos(TAU * float(k) / 8.0), 0.0, sin(TAU * float(k) / 8.0))
			var a: = t - d * run
			var b: = t + d * run
			if not m.covers(a) or not m.covers(b) or m.is_vehicle_blocked(a) or m.is_vehicle_blocked(b):
				continue
			if m.drive_clear(a, b) or not line_clear(g, m, a, b):
				continue
			if min_trees > 1 and _trees_on(spots, a, b) < min_trees:
				continue
			return [a, b]
	return []



static func _trees_on(spots: PackedVector3Array, a: Vector3, b: Vector3) -> int:
	var ab: = Vector2(b.x - a.x, b.z - a.z)
	var l2: = maxf(ab.length_squared(), 1e-06)
	var reach: = half_w() + 0.3
	var n: = 0
	for p in spots:
		var q: = Vector2(p.x - a.x, p.z - a.z)
		var t: = clampf(q.dot(ab) / l2, 0.0, 1.0)
		if (q - ab * t).length() <= reach:
			n += 1
	return n
