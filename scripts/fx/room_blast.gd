class_name RoomBlast
extends Node3D




































static var on: = not UserArgs.args.has("--noroomblast")

static var vent_on: = not UserArgs.args.has("--noroomvent")


static var old_foot: = UserArgs.args.has("--oldroomfoot")



static var small: = not UserArgs.args.has("--oldroomblastsize")
const SMALL_TAKE: = 0.82
const SMALL_VENT: = 0.6
const SMALL_SEEP: = 0.5

const SMALL_STRIKE: = 0.7
static var _log: = UserArgs.args.has("--log") or UserArgs.args.has("--roomblastlog")

static var seen: = 0
static var last: Dictionary = {}


static var keep: = false
static var kept: Array = []

static var why: = ""
static var _probe_why: = ""



const KINDS: = [ExplosionFX.Kind.GRENADE, ExplosionFX.Kind.ROCKET]


const HALL_H: = 13.0

const CEIL_MAX: = 3.3

const OPEN_TOP: = 6.5

const EDGE_IN: = 0.15

const MIN_HALF: = 0.7

const MAX_HALF: = 7.5

const PROBES: = 36

const WALL_PROBE_H: = 1.25
const WINDOW_PROBE_H: = 1.65
const DOOR_PROBE_H: = 0.6

const OPEN_PAST: = 0.6


const ESCAPE_MAX: = 0.35
const WALL_GAP: = 0.45

const MAX_GAPS: = 6

const REACH_DOOR: = 1.5
const REACH_WINDOW: = 1.0

var game: Node = null
var smoke: BlockSmokeFX = null



static func of(g: Node) -> RoomBlast:
	if not on or g == null:
		return null
	var host = g.get("collapse_fx")
	if host == null or not is_instance_valid(host):
		return null
	var fx: = (host as Node).get_node_or_null(^"RoomBlast") as RoomBlast
	if fx != null:
		return fx
	fx = RoomBlast.new()
	fx.name = "RoomBlast"
	fx.game = g
	(host as Node).add_child(fx)
	fx.smoke = BlockSmokeFX.new()

	fx.smoke.still = true
	fx.add_child(fx.smoke)
	return fx







static func seat_of(g: Node, at: Vector3, kind: int, floor_y: float, grad: = false) -> Dictionary:
	why = ""
	if not on or g == null or grad or not KINDS.has(kind):
		why = "kind"
		return {}
	return room_of(g, at, floor_y)





static func room_of(g: Node, at: Vector3, floor_y: float, open_top: = false) -> Dictionary:
	why = ""
	if g == null or not (g is Node3D) or not (g as Node3D).is_inside_tree():
		return {}

	if TunnelNet.fx_layer(at) == TunnelNet.LAYER:
		why = "tunnel"
		return {}
	var b: BuildingGen.Building = CqbHome.building_of(g, at, 0.0)
	if b == null or b.fallen or b.hall != null:
		why = "no building"
		return {}
	var space: = (g as Node3D).get_world_3d().direct_space_state
	if space == null:
		return {}


	var cover: = _cover(space, at, floor_y)
	var open: = is_nan(cover)
	if (open and not open_top) or ( not open and cover - floor_y > HALL_H):
		why = "%s over a floor at %.2f" % ["nothing" if open else "cover %.2f" % cover, floor_y]
		return {}
	var upstairs: = b.upstairs(at)
	var room: = {}
	var ceil_y: = floor_y + BuildingGen.WALL_H
	if b.block != null:
		room = _block_room(b, at, floor_y)
		ceil_y = floor_y + PanelLayout.STOREY_H - 0.25
	elif not upstairs and not b.rooms.is_empty():

		var r: BuildingGen.Room = b.room_at(at)
		if r == null:
			why = "in no room of the plan (a wall, a doorway)"
			return {}
		room = _rect_room(r.rect, floor_y)
		ceil_y = (b.upper_y - BuildingGen.SLAB_T) if b.has_upper else floor_y + _wing_h(b, at)
	else:
		room = _probe_room(space, at, floor_y, b)
		ceil_y = floor_y + (BuildingGen.UPPER_H if upstairs else BuildingGen.WALL_H)
		if not open:
			ceil_y = minf(cover - 0.2, ceil_y)
	if room.is_empty() or not inside(room, at, EDGE_IN):
		why = ("no room: " + _probe_why) if room.is_empty() else "at its wall (%s in a %s room)" % [local(room, at), 
			room.half]
		return {}
	room["b"] = b
	room["floor"] = floor_y
	room["ceil"] = minf(ceil_y, floor_y + CEIL_MAX)
	if open:
		room["open"] = true
		room["ceil"] = floor_y + OPEN_TOP
	room["up"] = upstairs or (b.block != null and floor_y > 1.0)

	if at.y > float(room.ceil) - 0.05:
		why = "over its ceiling"
		return {}
	var gaps: Array = _plan_gaps(b, room) if not upstairs and b.block == null and not b.rooms.is_empty() else []
	for gp: Array in _gaps(space, at, room):
		var near: = false
		for q: Array in gaps:
			if (gp[0] as Vector3).distance_to(q[0]) < 1.0:
				near = true
				break
		if not near:
			gaps.append(gp)
	gaps.sort_custom( func(x: Array, y: Array) -> bool: return float(x[2]) > float(y[2]))
	if gaps.size() > MAX_GAPS:
		gaps.resize(MAX_GAPS)
	room["gaps"] = gaps
	return room




static func _cover(space: PhysicsDirectSpaceState3D, at: Vector3, floor_y: float) -> float:
	var q: = PhysicsRayQueryParameters3D.create(Vector3(at.x, floor_y + HALL_H + 6.0, at.z), 
		Vector3(at.x, floor_y + 1.9, at.z), Soldier.LAYER_WORLD | Soldier.LAYER_ROOF)
	q.collide_with_areas = false
	var h: = space.intersect_ray(q)
	return NAN if h.is_empty() else (h.position as Vector3).y



static func _wing_h(b: BuildingGen.Building, at: Vector3) -> float:
	var q: = Vector2(at.x, at.z)
	for i in b.wings.size():
		if b.wings[i].has_point(q) and i < b.wing_h.size() and b.wing_h[i] > 1.0:
			return b.wing_h[i]
	return BuildingGen.WALL_H




static func _plan_gaps(b: BuildingGen.Building, room: Dictionary) -> Array:
	var out: Array = []
	var floor_y: float = room.floor
	var c: Vector3 = room.c
	var h: Vector2 = room.half
	var seen: = {}
	for list: Array in [b.openings, b.doors, b.windows]:
		for o: BuildingGen.Opening in list:
			if o == null or seen.has(o.get_instance_id()):
				continue
			seen[o.get_instance_id()] = true
			var q: = local(room, o.pos)
			var e: = h - q.abs()

			if minf(e.x, e.y) < -0.45 or minf(e.x, e.y) > 0.45 or maxf( - e.x, - e.y) > 0.45:
				continue
			var n: = o.normal
			if Vector2(o.pos.x - c.x, o.pos.z - c.z).dot(Vector2(n.x, n.z)) < 0.0:
				n = - n
			var lo: = floor_y if o.is_door else floor_y + BuildingGen.SILL_H
			var hi: = floor_y + (o.wall_h - BuildingGen.LINTEL if o.is_door else BuildingGen.SILL_H + BuildingGen.WINDOW_H)
			out.append([Vector3(o.pos.x, (lo + hi) * 0.5, o.pos.z), n, o.width() * 0.5, lo, hi, 
				REACH_DOOR if o.is_door else REACH_WINDOW])
	return out



static func inside(room: Dictionary, p: Vector3, margin: = 0.0) -> bool:
	var q: = local(room, p)
	var h: Vector2 = room.half
	return absf(q.x) <= h.x - margin and absf(q.y) <= h.y - margin



static func local(room: Dictionary, p: Vector3) -> Vector2:
	var c: Vector3 = room.c
	var u: Vector2 = room.u
	var d: = Vector2(p.x - c.x, p.z - c.z)
	return Vector2(d.dot(u), d.dot(Vector2( - u.y, u.x)))



static func world(room: Dictionary, q: Vector2, y: float) -> Vector3:
	var c: Vector3 = room.c
	var u: Vector2 = room.u
	var v: = Vector2( - u.y, u.x)
	var w: = Vector2(c.x, c.z) + u * q.x + v * q.y
	return Vector3(w.x, y, w.y)



static func light_reach(room: Dictionary) -> float:
	var h: Vector2 = room.half
	return h.length() + 1.5


static func _rect_room(r: Rect2, floor_y: float) -> Dictionary:
	var c: = r.get_center()
	return {"c": Vector3(c.x, floor_y, c.y), "half": r.size * 0.5, "u": Vector2(1.0, 0.0), "probed": false}



static func _block_room(b: BuildingGen.Building, at: Vector3, floor_y: float) -> Dictionary:
	var blk = b.block
	if blk == null or not is_instance_valid(blk):
		return {}
	var L: PanelLayout = blk.layout
	var rv: = L.room_at_local(L.to_local(at))
	if rv.x < 0:
		return {}
	var rr: = L.room_rect(rv.x, rv.y)
	var c: = rr.get_center()
	var w: = L.to_world(c.x, c.y, floor_y)
	var ud: = L.u_dir()
	return {"c": Vector3(w.x, floor_y, w.z), "half": rr.size * 0.5, 
		"u": Vector2(ud.x, ud.z).normalized(), "probed": false}






static func _probe_room(space: PhysicsDirectSpaceState3D, at: Vector3, floor_y: float, 
		b: BuildingGen.Building) -> Dictionary:
	_probe_why = ""
	var h: = floor_y + WALL_PROBE_H
	var from: = Vector3(at.x, h, at.z)
	var side: = [INF, INF, INF, INF]
	var q: = PhysicsRayQueryParameters3D.create(from, from, Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	var free: = 0
	for i in PROBES:
		var a: = TAU * float(i) / float(PROBES)
		var dir: = Vector3(cos(a), 0.0, sin(a))
		q.to = from + dir * (MAX_HALF * 1.6)
		var hit: = space.intersect_ray(q)
		if hit.is_empty() or absf((hit.normal as Vector3).y) > 0.5:
			free += 1
			continue
		var d: = from.distance_to(hit.position)
		for s in 4:
			var n: Vector3 = [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD][s]
			var c: = dir.dot(n)
			if c > 0.76:
				side[s] = minf(side[s], d * c)
	if float(free) / float(PROBES) > ESCAPE_MAX:
		_probe_why = "open on %d of %d ways" % [free, PROBES]
		return {}
	var area: Rect2 = b.upper_rect if (b.upstairs(at) and b.upper_rect.has_area()) else b.rect
	var edge: = [area.end.x - at.x, at.x - area.position.x, area.end.y - at.z, at.z - area.position.y]
	for s in 4:
		if is_inf(side[s]):
			side[s] = edge[s]
		if side[s] < WALL_GAP:
			_probe_why = "a wall %.2f m off" % side[s]
			return {}
		side[s] = minf(side[s], MAX_HALF * 2.0)
	var x0: float = at.x - side[1]
	var x1: float = at.x + side[0]
	var z0: float = at.z - side[3]
	var z1: float = at.z + side[2]
	var half: = Vector2((x1 - x0) * 0.5, (z1 - z0) * 0.5)
	if half.x < MIN_HALF or half.y < MIN_HALF:
		_probe_why = "too narrow (%s)" % half
		return {}
	half = half.clamp(Vector2.ONE * MIN_HALF, Vector2.ONE * MAX_HALF)
	return {"c": Vector3((x0 + x1) * 0.5, floor_y, (z0 + z1) * 0.5), "half": half, "u": Vector2(1.0, 0.0), 
		"probed": true}






static func _gaps(space: PhysicsDirectSpaceState3D, at: Vector3, room: Dictionary) -> Array:
	var floor_y: float = room.floor
	var hw: = floor_y + WINDOW_PROBE_H
	var from: = Vector3(at.x, hw, at.z)
	var q: = PhysicsRayQueryParameters3D.create(from, from, Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	var free: = PackedByteArray()
	free.resize(PROBES)
	var wall_d: = PackedFloat32Array()
	wall_d.resize(PROBES)
	for i in PROBES:
		var a: = TAU * float(i) / float(PROBES)
		var dir: = Vector3(cos(a), 0.0, sin(a))
		var d: = _to_wall(room, at, dir)
		wall_d[i] = d
		q.to = from + dir * (d + OPEN_PAST)
		var hit: = space.intersect_ray(q)
		free[i] = 1 if hit.is_empty() else 0

	var start: = -1
	for i in PROBES:
		if free[i] == 0:
			start = i
			break
	if start < 0:
		return []
	var runs: Array = []
	var run: Array[int] = []
	for j in range(1, PROBES + 1):
		var i: = (start + j) % PROBES
		if free[i] == 1:
			run.append(i)
		elif not run.is_empty():
			runs.append(run)
			run = []
	if not run.is_empty():
		runs.append(run)
	var gaps: Array = []
	var u: Vector2 = room.u
	for r: Array in runs:
		var mid_i: int = r[r.size() / 2]
		var a: = TAU * float(mid_i) / float(PROBES)
		if r.size() % 2 == 0:
			a -= TAU * 0.5 / float(PROBES)
		var dir: = Vector3(cos(a), 0.0, sin(a))
		var d: = _to_wall(room, at, dir)
		var p: = at + dir * d

		var lq: = local(room, p)
		var h: Vector2 = room.half
		var n2: = Vector2.ZERO
		if absf(absf(lq.x) - h.x) < absf(absf(lq.y) - h.y):
			n2 = u * signf(lq.x)
		else:
			n2 = Vector2( - u.y, u.x) * signf(lq.y)
		var n: = Vector3(n2.x, 0.0, n2.y)
		var span: = float(r.size()) * TAU / float(PROBES)
		var w: = clampf(0.5 * span * d, 0.45, 1.6)

		q.from = Vector3(at.x, floor_y + DOOR_PROBE_H, at.z)
		q.to = q.from + dir * (d + OPEN_PAST)
		var door: = space.intersect_ray(q).is_empty()
		var lo: = floor_y if door else floor_y + BuildingGen.SILL_H - 0.05
		var hi: = floor_y + (2.25 if door else BuildingGen.SILL_H + BuildingGen.WINDOW_H)
		gaps.append([Vector3(p.x, (lo + hi) * 0.5, p.z), n, w, lo, hi, REACH_DOOR if door else REACH_WINDOW])
	gaps.sort_custom( func(x: Array, y: Array) -> bool: return float(x[2]) > float(y[2]))
	if gaps.size() > MAX_GAPS:
		gaps.resize(MAX_GAPS)
	return gaps



static func _to_wall(room: Dictionary, at: Vector3, dir: Vector3) -> float:
	var q: = local(room, at)
	var u: Vector2 = room.u
	var dl: = Vector2(Vector2(dir.x, dir.z).dot(u), Vector2(dir.x, dir.z).dot(Vector2( - u.y, u.x)))
	var h: Vector2 = room.half
	var t: = INF
	if absf(dl.x) > 0.0001:
		t = minf(t, ((h.x if dl.x > 0.0 else - h.x) - q.x) / dl.x)
	if absf(dl.y) > 0.0001:
		t = minf(t, ((h.y if dl.y > 0.0 else - h.y) - q.y) / dl.y)
	return clampf(t, 0.05, MAX_HALF * 2.0)




static func on_blast(g: Node, at: Vector3, room: Dictionary, kind: int, size: float, seed_v: int) -> void :
	seen += 1
	last = room
	if keep and kept.size() < 64:
		kept.append([at.snapped(Vector3.ONE * 0.01), (room.c as Vector3).snapped(Vector3.ONE * 0.01), room.half, 
			float(room.ceil) - float(room.floor), (room.gaps as Array).size()])
	var fx: = of(g)
	if fx != null:
		fx._vent(at, room, kind, size, seed_v)
	if _log:
		var h: Vector2 = room.half
		var ways: = PackedStringArray()
		for gp: Array in room.gaps:
			ways.append(("door %.1f" if float(gp[3]) <= float(room.floor) + 0.01 else "window %.1f") % (2.0 * float(gp[2])))
		print("[roomblast]%s %s at (%.1f, %.1f, %.1f): room %.1f x %.1f m%s, ceiling %.1f m over its floor, %s" % [
			"" if Net.role == Net.Role.OFF else (" host" if Net.role == Net.Role.HOST else " joiner"), 
			ExplosionFX.Kind.keys()[kind], at.x, at.y, at.z, 2.0 * h.x, 2.0 * h.y, 
			" (walls found)" if room.get("probed", false) else "", float(room.ceil) - float(room.floor), 
			"ways out: " + ", ".join(ways) if not ways.is_empty() else "no way out"])



func _vent(at: Vector3, room: Dictionary, kind: int, size: float, seed_v: int) -> void :
	if smoke == null or not vent_on or not BlockSmokeFX.ready_to_draw():
		return
	var gaps: Array = room.gaps
	if gaps.is_empty():
		return
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(roundi(at.x * 8.0), roundi(at.y * 8.0), roundi(at.z * 8.0))) ^ seed_v
	var k: = sqrt(clampf(size, 0.5, 2.5)) * (1.25 if kind == ExplosionFX.Kind.ROCKET else 1.0)

	var area: float = 4.0 * (room.half as Vector2).x * (room.half as Vector2).y
	var share: = clampf(14.0 / maxf(area, 4.0), 0.55, 1.15)
	smoke.vent(game, at, gaps, k * share * (SMALL_VENT if small else 1.0), rng, SMALL_SEEP if small else 1.0)
