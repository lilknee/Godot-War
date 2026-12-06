class_name RoomSmoke
extends Node3D


























static var on: bool = not UserArgs.args.has("--noroomsmoke")

static var keep_on: bool = not UserArgs.args.has("--nosmokekeepout")
static var _log: bool = UserArgs.args.has("--log") or UserArgs.args.has("--roomsmokelog")


static var in_rooms: = 0
static var beside_n: = 0
static var last: Dictionary = {}

static var keep_log: = false
static var kept: Array = []





const BODY_M: = 4.6


const S_MIN: = 0.46
const S_MAX: = 1.15

const MAX_PLATES: = 4
const STEP: = 0.66

const SETTLE_S: = 4.0

const PLATE_STEP_S: = 0.8

const DUR_MIN: = 0.9

const ROOM_TINT: = 0.87

const TRAIL_TINT: = Color(0.6, 0.59, 0.58, 0.0)

const CLIP: = 1.7

const RAG: = 0.22
const FEATHER: = 0.28

const GAP_REACH: = 0.45

const CUT_GROW: = 0.12




const THIN_M: = 0.9

const FILL_FROM: = 0.5
const FILL_RATE: = 1.15

const T_UP: = 1.4
const T_FULL: = 4.2
const T_THIN: = 17.5
const T_GONE: = 23.5

const DENSITY_MIN: = 0.3




const KEEP_R: = 26.0
const KEEP_MAX: = 6


const CQB_NEAR: = 5.0
const CQB_FAR: = 12.0
const CQB_K: = 0.78


const LOOK_RATE: = 3.5
const LOOK_EVERY: = 0.1

const SEAM: = 0.6

const IN_RING: = 2.4


const KEEP_THIN: = 0.6




const WALL_NEAR: = 2.0
const WALL_K: = 0.72

const WALL_LINGER_K: = 0.6

const BREACH_K: = 0.5

const ROOF_K: = 0.5


const TOP_M: = 2.75

const DOORWAY: = 1.1

const HALL_RUN: = 7.0
const TUNNEL_H: = 2.1
const TUNNEL_HALF: = 1.5

var game: Node = null
var smoke: BlockSmokeFX = null




static func of(g: Node):
	if g == null:
		return null
	var host = g.get("collapse_fx")
	if host == null or not is_instance_valid(host):
		return null
	var fx = (host as Node).get_node_or_null(^"RoomSmoke")
	if fx != null:
		return fx
	fx = load("res://scripts/fx/room_smoke.gd").new()
	fx.name = "RoomSmoke"
	fx.game = g
	(host as Node).add_child(fx)
	fx.smoke = BlockSmokeFX.new()
	fx.smoke.still = true
	fx.smoke.dust_value = BlockSmokeFX.WHITE_VALUE
	fx.add_child(fx.smoke)
	return fx





static func hold(c: SmokeCloud, at: Vector3) -> void :
	if not on or c == null or not c.is_inside_tree():
		return
	var g: = c.get_parent()
	if g == null or g.get("arena") == null or not g.has_method(&"_deck_under"):
		return
	var below: = TunnelNet.fx_layer(at) == TunnelNet.LAYER
	var room: = tunnel_room(g, at) if below else room_for(g, at)
	if not room.is_empty():
		_into(c, room)
		in_rooms += 1
		last = room
		_keep([at.snapped(Vector3.ONE * 0.01), (room.c as Vector3).snapped(Vector3.ONE * 0.01), 
			(room.half as Vector2).snapped(Vector2.ONE * 0.01), (room.gaps as Array).size()])
		if _log:
			print("[roomsmoke]%s canister at (%.1f, %.1f, %.1f): room %.1f x %.1f m, %.1f m high%s%s, %d ways out" % [_who(), 
				at.x, at.y, at.z, 2.0 * c.room_half.x, 2.0 * c.room_half.y, c.room_y.y - c.room_y.x, 
				" (walls found)" if room.get("probed", false) else "", ", its roof gone" if c.room_open else "", 
				c.room_gaps.size()])
		return
	if not below:
		beside(c, g, at)


static func _who() -> String:
	return "" if Net.role == Net.Role.OFF else (" host" if Net.role == Net.Role.HOST else " joiner")


static func _keep(row: Array) -> void :
	if keep_log and kept.size() < 64:
		kept.append(row)



static func room_for(g: Node, at: Vector3) -> Dictionary:
	var b: BuildingGen.Building = CqbHome.building_of(g, at, 0.0)
	if b == null or b.fallen:
		return {}
	var floor_y: float = g._deck_under(at)

	var space: = (g as Node3D).get_world_3d().direct_space_state
	var on_roof: = RoofStrike.deck_under(space, at) if space != null else NAN
	if not is_nan(on_roof) and on_roof > floor_y:
		return {}
	if b.hall != null:
		return _hall(g, b, at, floor_y)
	var room: = RoomBlast.room_of(g, at, floor_y, true)
	if room.is_empty():

		for p: Vector3 in _nudges(b, at):
			room = RoomBlast.room_of(g, p, floor_y, true)
			if not room.is_empty():
				break
	if room.is_empty():
		return {}
	if b.block != null and is_instance_valid(b.block):
		_corridor(b, at, room)
	room["gaps"] = _open_gaps(g, room)
	return room




static func _nudges(b: BuildingGen.Building, at: Vector3) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var q: = Vector2(at.x, at.z)
	if b.block == null and not b.rooms.is_empty() and not b.upstairs(at):
		var best: = DOORWAY
		var got: = Vector2.INF
		for r: BuildingGen.Room in b.rooms:
			var inner: = r.rect.grow(-0.3)
			if not inner.has_area():
				continue
			var p: = Vector2(clampf(q.x, inner.position.x, inner.end.x), clampf(q.y, inner.position.y, inner.end.y))
			var d: = p.distance_to(q)
			if d < best:
				best = d
				got = p
		if got.is_finite():
			out.append(Vector3(got.x, at.y, got.y))
		return out
	for i in 8:
		var a: = TAU * float(i) / 8.0
		out.append(at + Vector3(cos(a), 0.0, sin(a)) * 0.7)
	return out



static func _hall(g: Node, b: BuildingGen.Building, at: Vector3, floor_y: float) -> Dictionary:
	var r: = b.rect
	if not r.grow(-0.3).has_point(Vector2(at.x, at.z)):
		return {}
	var room: = RoomBlast._rect_room(r.grow(-0.35), floor_y)
	var eave: = 8.0
	if b.hall != null and is_instance_valid(b.hall) and (b.hall as Object).get("eave") != null:
		eave = float((b.hall as Object).get("eave"))
	room["b"] = b
	room["floor"] = floor_y
	room["ceil"] = floor_y + eave
	room["up"] = false
	room["hall"] = true
	var space: = (g as Node3D).get_world_3d().direct_space_state
	room["gaps"] = RoomBlast._gaps(space, at, room) if space != null and maxf(r.size.x, r.size.y) < 16.0 else []
	room["gaps"] = _open_gaps(g, room)
	return room




static func tunnel_room(g: Node, at: Vector3) -> Dictionary:
	var space: = (g as Node3D).get_world_3d().direct_space_state
	if space == null:
		return {}
	var floor_y: float = g._deck_under(at)
	var from: = Vector3(at.x, floor_y + 1.1, at.z)
	var q: = PhysicsRayQueryParameters3D.create(from, from, Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	var run: = PackedFloat32Array()
	for dir: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
		q.to = from + dir * HALL_RUN
		var hit: = space.intersect_ray(q)
		run.append(HALL_RUN if hit.is_empty() else maxf(from.distance_to(hit.position), 0.3))

	var cross: = 2 if run[0] + run[1] >= run[2] + run[3] else 0
	run[cross] = minf(run[cross], TUNNEL_HALF)
	run[cross + 1] = minf(run[cross + 1], TUNNEL_HALF)
	var half: = Vector2((run[0] + run[1]) * 0.5, (run[2] + run[3]) * 0.5)
	return {"c": Vector3(at.x + (run[0] - run[1]) * 0.5, floor_y, at.z + (run[2] - run[3]) * 0.5), "half": half, 
		"u": Vector2(1.0, 0.0), "floor": floor_y, "ceil": floor_y + TUNNEL_H, "gaps": [], "probed": true, "below": true}



static func _corridor(b: BuildingGen.Building, at: Vector3, room: Dictionary) -> void :
	var blk = b.block
	var L: PanelLayout = blk.layout
	var q: = L.to_local(at)
	var rv: = L.room_at_local(q)
	if rv.x < 0 or rv.y != PanelLayout.Room.HALL:
		return
	var lo: = maxf(q.x - HALL_RUN, 0.0)
	var hi: = minf(q.x + HALL_RUN, L.length)
	var rr: = L.room_rect(rv.x, rv.y)
	var w: = L.to_world((lo + hi) * 0.5, rr.get_center().y, float(room.floor))
	room["c"] = Vector3(w.x, float(room.floor), w.z)
	room["half"] = Vector2((hi - lo) * 0.5, rr.size.y * 0.5)




static func _open_gaps(g: Node, room: Dictionary) -> Array:
	var out: Array = []
	var space: = (g as Node3D).get_world_3d().direct_space_state
	if space == null:
		return out
	var q: = PhysicsRayQueryParameters3D.create(Vector3.ZERO, Vector3.ZERO, Soldier.LAYER_WORLD | VillageGlass.LAYER)
	q.collide_with_areas = false
	for gp: Array in room.get("gaps", []):
		var p: Vector3 = gp[0]
		var n: Vector3 = (gp[1] as Vector3).normalized()
		var y: = minf(p.y, float(gp[3]) + 1.5)
		q.from = Vector3(p.x, y, p.z) - n * 0.55
		q.to = Vector3(p.x, y, p.z) + n * 0.55
		if space.intersect_ray(q).is_empty():

			out.append([gp[0], gp[1], gp[2], gp[3], gp[4], float(gp[5]) * GAP_REACH])
	return out



static func _into(c: SmokeCloud, room: Dictionary) -> void :
	c.in_room = true
	c.room_c = room.c
	c.room_half = room.half
	c.room_u = room.u
	c.room_y = Vector2(float(room.floor), float(room.ceil))
	c.room_open = bool(room.get("open", false))
	if not c.room_open and not bool(room.get("hall", false)):
		c.room_y.y = minf(c.room_y.y, c.room_y.x + TOP_M)
	c.room_gaps = room.get("gaps", [])

	c._k = clampf(2.0 * minf(c.room_half.x, c.room_half.y) / (2.0 * SmokeCloud.RADIUS), 0.22, SmokeCloud.COVER_K)



static func cut_of(c: SmokeCloud) -> Dictionary:
	return {"c": c.room_c, "half": c.room_half + Vector2.ONE * CUT_GROW, "u": c.room_u, "floor": c.room_y.x, "ceil": c.room_y.y, 
		"gaps": c.room_gaps, "smoke": true}





static func beside(c: SmokeCloud, g: Node, at: Vector3) -> void :
	if not keep_on:
		return
	var ar = g.get("arena")
	if ar == null or ar.get("buildings") == null:
		return
	var rows: Array = []
	var q: = Vector2(at.x, at.z)
	for b: BuildingGen.Building in ar.buildings:
		if b == null or b.fallen or b.fob_owner != null:
			continue

		if _gap_to(b.rect, q) > KEEP_R or b.contains(at, 0.1):
			continue
		var walls: Array[Rect2] = b.wings if not b.wings.is_empty() else ([b.rect] as Array[Rect2])
		for i in walls.size():
			var d: = _gap_to(walls[i], q)
			if d < KEEP_R:
				rows.append([d, _joined(walls, i), float(b.centre.y), _top_of(g, b, i, walls[i]), b])
	if rows.is_empty():
		return
	rows.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
	var keep: = PackedFloat32Array()
	c.keep_b = []
	for j in mini(rows.size(), KEEP_MAX):
		var r: Rect2 = rows[j][1]
		var m: = r.get_center()
		keep.append_array(PackedFloat32Array([m.x, m.y, r.size.x * 0.5, r.size.y * 0.5, float(rows[j][2]) - 0.6, 
			float(rows[j][3])]))
		c.keep_b.append(rows[j][4])
	c.keep_out = keep
	c.keep_look = PackedFloat32Array()
	c.keep_look.resize(c.keep_b.size())
	beside_n += 1

	if c.take < 0:
		c._k *= near_k(float(rows[0][0]))
	_keep([at.snapped(Vector3.ONE * 0.01), keep.size() / 6, snappedf(c._k, 0.001)])
	if _log:
		print("[roomsmoke]%s canister at (%.1f, %.1f, %.1f): outside, kept out of %d, %.1f m from the nearest, size x%.2f" % [
			_who(), at.x, at.y, at.z, keep.size() / 6, float(rows[0][0]), c._k])



static func near_k(d: float) -> float:
	return lerpf(CQB_K, 1.0, clampf((d - CQB_NEAR) / (CQB_FAR - CQB_NEAR), 0.0, 1.0))







static func look(c: SmokeCloud, delta: float) -> void :

	if delta != INF:
		c.keep_wait -= delta
		if c.keep_wait > 0.0:
			return
	var g: = c.get_parent()
	var moved: = false
	for j in mini(c.keep_b.size(), c.keep_look.size()):
		var want: = opened(g, c.keep_b[j])
		var now: float = c.keep_look[j]
		if absf(want - now) > 0.004:
			c.keep_look[j] = want if delta == INF else move_toward(now, want, delta * LOOK_RATE)
			moved = true
	c.keep_wait = 0.0 if moved else LOOK_EVERY
	if moved and c._plate_slot >= 0:
		var fx: = ExplosionFX.current
		if fx != null and is_instance_valid(fx):
			fx.smoke_look(c._plate_slot, c.keep_out, c.keep_look)



static func opened(g: Node, b) -> float:
	if b == null or b.fallen:
		return 0.0
	if b.block != null and is_instance_valid(b.block):
		return 1.0 if int(b.block.focus) >= 0 else 0.0
	if RoofView.deck_house(b):
		return clampf(1.0 - float(b.floor_alpha), 0.0, 1.0)
	if b.roof != null and is_instance_valid(b.roof):
		return clampf(1.0 - float(b.roof_alpha), 0.0, 1.0)
	var rv = g.get("roof_view") if g != null else null
	return 1.0 if rv != null and rv.roofless_now().has(b) else 0.0




static func wall_k(g: Node, at: Vector3, kind: int, drone: = false) -> float:
	if not on or drone or kind != ExplosionFX.Kind.GRENADE or g == null:
		return 1.0
	return WALL_K if CqbHome.building_of(g, at, WALL_NEAR) != null else 1.0




static func ring(g: Node, at: Vector3, open_r: float) -> float:
	if not on or g == null or g.get("arena") == null:
		return open_r
	if CqbHome.building_of(g, at, 0.0) != null:
		return minf(open_r, IN_RING)
	if keep_on:
		var q: = Vector2(at.x, at.z)
		var near: = INF
		for b: BuildingGen.Building in g.arena.buildings:
			if b != null and not b.fallen and b.fob_owner == null:
				near = minf(near, _gap_to(b.rect, q))
		return open_r * near_k(near)
	return open_r




static func _joined(walls: Array[Rect2], i: int) -> Rect2:
	var out: = walls[i]
	for j in walls.size():
		if j == i:
			continue
		for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			var bit: = walls[i].grow_side(side, SEAM).intersection(walls[j])
			if not bit.has_area():
				continue
			var m: = out.merge(bit)

			var more: = m.intersection(walls[j]).get_area() - out.intersection(walls[j]).get_area()
			if absf(m.get_area() - out.get_area() - more) < 0.01:
				out = m
	return out


static func _gap_to(r: Rect2, q: Vector2) -> float:
	var dx: = maxf(maxf(r.position.x - q.x, q.x - r.end.x), 0.0)
	var dz: = maxf(maxf(r.position.y - q.y, q.y - r.end.y), 0.0)
	return sqrt(dx * dx + dz * dz)




static func _top_of(g: Node, b: BuildingGen.Building, i: int, wing: Rect2) -> float:
	var base: float = b.centre.y
	if b.block != null and is_instance_valid(b.block):
		return base + (b.block.layout as PanelLayout).roof_y()
	if b.hall != null and is_instance_valid(b.hall) and (b.hall as Object).get("eave") != null:
		return base + float((b.hall as Object).get("eave"))
	var h: = BuildingGen.WALL_H
	if i < b.wing_h.size() and b.wing_h[i] > 1.0:
		h = b.wing_h[i]
	if b.has_upper:
		var up: = wing.intersection(b.upper_rect) if b.upper_rect.has_area() else wing
		if up.has_area():
			var m: = up.get_center()
			var space: = (g as Node3D).get_world_3d().direct_space_state
			var q: = PhysicsRayQueryParameters3D.create(Vector3(m.x, b.upper_y + 14.0, m.y), 
				Vector3(m.x, b.upper_y + 1.6, m.y), Soldier.LAYER_WORLD | Soldier.LAYER_ROOF)
			q.collide_with_areas = false
			if space != null and not space.intersect_ray(q).is_empty():
				h = maxf(h, b.upper_y - base + BuildingGen.UPPER_H)
	return base + h + 0.5








static func plates_for(c: SmokeCloud, fx: ExplosionFX) -> Array:
	var h: = c.room_half
	var small: = 2.0 * minf(h.x, h.y)
	var long: = 2.0 * maxf(h.x, h.y)
	var s: = clampf(small / BODY_M, S_MIN, S_MAX)
	var n: = clampi(roundi(long / (s * BODY_M * STEP)), 1, MAX_PLATES)
	var dur: = clampf(sqrt(s), DUR_MIN, 1.0)
	var count: = fx.smoke_count()
	var along: = c.room_u if h.x >= h.y else Vector2( - c.room_u.y, c.room_u.x)
	var mid: = Vector2(c.room_c.x, c.room_c.z)
	var can: = Vector2(c.seat.x, c.seat.z)
	var here: = (can - mid).dot(along)

	var span: = minf(long, float(n) * s * BODY_M * STEP * 1.25)
	var shift: = clampf(here, - (long - span) * 0.5, (long - span) * 0.5)

	var spots: Array[float] = []
	for i in n:
		spots.append(shift + ((float(i) + 0.5) / float(n) - 0.5) * span)
	spots.sort_custom( func(x: float, y: float) -> bool: return absf(x - here) < absf(y - here))
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(floori(c.seat.x), floori(c.seat.y), floori(c.seat.z)))
	var deal: = ExplosionFX.smoke_pick(c.seat, count)
	if c.take >= 0 and c.take < count:
		deal = c.take
	var out: Array = []
	for i in n:
		var to: = mid + along * spots[i] + Vector2(rng.randf_range(-0.2, 0.2), rng.randf_range(-0.2, 0.2))
		out.append([PLATE_STEP_S * float(i), can if i == 0 else to.lerp(can, 0.25), to, posmod(deal + i, count), 
			s * rng.randf_range(0.94, 1.08), dur])
	return out




static func light(c: SmokeCloud, fx: ExplosionFX) -> bool:
	c.room_queue = plates_for(c, fx)
	if c.room_queue.is_empty() or not _light_one(c, fx, c.room_queue[0]):
		c.room_queue = []
		return false
	c._plate_life = 0.0
	for e: Array in c.room_queue:
		c._plate_life = maxf(c._plate_life, float(e[0]) + fx.smoke_duration(int(e[3])) * float(e[5]))
	c.room_queue.remove_at(0)
	var g: = c.get_parent()
	var pool = of(g)
	if pool != null and pool.smoke != null and not c.room_gaps.is_empty() and BlockSmokeFX.ready_to_draw():
		var rng: = RandomNumberGenerator.new()
		rng.seed = hash(Vector3i(roundi(c.seat.x * 8.0), roundi(c.seat.y * 8.0), roundi(c.seat.z * 8.0)))
		var wait: = 2.2 + 0.35 * minf(c.room_half.length(), 6.0)
		pool.smoke.leak(g, c.seat, c.room_gaps, wait, T_THIN + 1.5, rng)
	return true


static func _light_one(c: SmokeCloud, fx: ExplosionFX, e: Array) -> bool:
	var from: Vector2 = e[1]
	var cut: = cut_of(c)
	cut["from"] = from
	cut["to"] = e[2]
	var slot: = fx.smoke_plate(Vector3(from.x, c.room_y.x + 0.05, from.y), c.room_y.x, int(e[3]), float(e[4]), cut, float(e[5]))
	if slot < 0:
		return false
	c.room_slots.append(slot)
	if c._plate_slot < 0:
		c._plate_slot = slot
	if c._tint != SmokeCloud.TINT:
		fx.tint_smoke(slot, c._tint)
	return true



static func tick(c: SmokeCloud) -> void :
	while not c.room_queue.is_empty() and c.age >= float(c.room_queue[0][0]):
		var e: Array = c.room_queue[0]
		c.room_queue.remove_at(0)
		var fx: = ExplosionFX.current

		if fx != null and is_instance_valid(fx) and fx._free_bursts() > ExplosionFX.BURST_RESERVE:
			_light_one(c, fx, e)



static func found(c: SmokeCloud) -> void :
	var fx: = ExplosionFX.current
	if fx == null or not is_instance_valid(fx):
		return
	fx.smoke_found(c._plate_slot)
	for sl in c.room_slots:
		fx.smoke_found(sl)





static func density(age: float) -> float:
	if age < T_UP or age >= T_GONE:
		return 0.0
	if age < T_FULL:
		var u: = (age - T_UP) / (T_FULL - T_UP)
		return u * u * (3.0 - 2.0 * u)
	if age <= T_THIN:
		return 1.0
	return clampf(1.0 - (age - T_THIN) / (T_GONE - T_THIN), 0.0, 1.0)




static func hides(c: SmokeCloud, a: Vector3, b: Vector3) -> bool:
	var d: = density(c.age)
	if d < DENSITY_MIN:
		return false
	var ab: = b - a
	var run: = ab.length()
	if run < 0.05:
		return false
	var t0: = 0.0
	var t1: = 1.0

	var ux: float = c.room_u.x
	var uz: float = c.room_u.y
	var rx: float = a.x - c.room_c.x
	var rz: float = a.z - c.room_c.z
	var o: = rx * ux + rz * uz
	var v: = ab.x * ux + ab.z * uz
	var h: float = c.room_half.x
	if absf(v) < 1e-06:
		if absf(o) > h:
			return false
	else:
		var p: = ( - h - o) / v
		var q: = (h - o) / v
		t0 = maxf(t0, minf(p, q))
		t1 = minf(t1, maxf(p, q))
	o = rz * ux - rx * uz
	v = ab.z * ux - ab.x * uz
	h = c.room_half.y
	if absf(v) < 1e-06:
		if absf(o) > h:
			return false
	else:
		var p2: = ( - h - o) / v
		var q2: = (h - o) / v
		t0 = maxf(t0, minf(p2, q2))
		t1 = minf(t1, maxf(p2, q2))
	var lo: float = c.room_y.x - 0.1
	var hi: float = c.room_y.y
	if absf(ab.y) < 1e-06:
		if a.y < lo or a.y > hi:
			return false
	else:
		var p3: = (lo - a.y) / ab.y
		var q3: = (hi - a.y) / ab.y
		t0 = maxf(t0, minf(p3, q3))
		t1 = minf(t1, maxf(p3, q3))
	if t1 <= t0:
		return false

	var r: = FILL_FROM + FILL_RATE * c.age
	var m: = a - c.seat
	var bq: = m.dot(ab)
	var cq: = m.dot(m) - r * r
	var aq: = run * run
	var disc: = bq * bq - aq * cq
	if disc <= 0.0:
		return false
	var sq: = sqrt(disc)
	t0 = maxf(t0, ( - bq - sq) / aq)
	t1 = minf(t1, ( - bq + sq) / aq)
	return (t1 - t0) * run >= THIN_M / d



static func reach(c: SmokeCloud) -> float:
	var corner: = Vector2(absf(c.seat.x - c.room_c.x) + c.room_half.length(), absf(c.seat.z - c.room_c.z)
		+ c.room_half.length()).length()
	return minf(corner, FILL_FROM + FILL_RATE * c.age) + 0.5



static func cover_left(c: SmokeCloud) -> float:
	return clampf(T_GONE - (T_GONE - T_THIN) * DENSITY_MIN - c.age, 0.0, 999.0)




static func outside(keep: PackedFloat32Array, a: Vector3, b: Vector3, t0: float, t1: float) -> bool:
	var lo: = clampf(t0, 0.0, 1.0)
	var hi: = clampf(t1, 0.0, 1.0)
	if hi <= lo:
		return false
	var ab: = b - a
	var run: = ab.length()
	var left: = hi - lo
	for j in range(0, keep.size() - 5, 6):
		var s0: = lo
		var s1: = hi
		var o: = a.x - keep[j]
		var h: = keep[j + 2]
		if absf(ab.x) < 1e-06:
			if absf(o) > h:
				continue
		else:
			var p: = ( - h - o) / ab.x
			var q: = (h - o) / ab.x
			s0 = maxf(s0, minf(p, q))
			s1 = minf(s1, maxf(p, q))
		o = a.z - keep[j + 1]
		h = keep[j + 3]
		if absf(ab.z) < 1e-06:
			if absf(o) > h:
				continue
		else:
			var p2: = ( - h - o) / ab.z
			var q2: = (h - o) / ab.z
			s0 = maxf(s0, minf(p2, q2))
			s1 = minf(s1, maxf(p2, q2))
		if absf(ab.y) < 1e-06:
			if a.y < keep[j + 4] or a.y > keep[j + 5]:
				continue
		else:
			var p3: = (keep[j + 4] - a.y) / ab.y
			var q3: = (keep[j + 5] - a.y) / ab.y
			s0 = maxf(s0, minf(p3, q3))
			s1 = minf(s1, maxf(p3, q3))
		if s1 > s0:
			left -= s1 - s0
	return left * run >= minf(KEEP_THIN, (hi - lo) * run * 0.5)
