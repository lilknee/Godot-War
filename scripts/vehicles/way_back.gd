class_name WayBack
extends RefCounted




























static var on: bool = not UserArgs.args.has("--nowayback")

static var trace: bool = UserArgs.args.has("--wbtrace")

enum Mode{LINE, STRAIGHT, TRACKS}
const MODE_NAME: = ["LINE", "STRAIGHT", "TRACKS"]


const LOOK: = 4.0

const ARRIVE: = 1.4

const SLOW_IN: = 7.0

const SWING: = deg_to_rad(95.0)

const PACE: = 1.0

const STALL_S: = 1.6

const NUDGE_S: = 1.0
const NUDGE_K: = 0.8
const GIVE_UP: = 4

const TRAIL_STEP: = 4.0
const TRAIL_MAX: = 26

const BACK_OUT: = 40.0

const BACK_MIN: = 6.0

const POINT_GAP: = 3.0
const POINTS_MAX: = 48
const DETOURS_MAX: = 6


static var started: = 0
static var finished: = 0
static var gave_up: = 0
static var nudges: = 0
static var detours: = 0

var v = null
var mode: int = Mode.LINE

var path: = PackedVector3Array()

var _cum: = PackedFloat32Array()

var face_end: = Vector3.INF

var seg: = 0
var _at: = Vector3.INF
var left: = INF
var _stall_t: = 0.0
var _stalls: = 0
var _nudge_t: = 0.0
var _nudge_dir: = 1.0


var held: = false
var after: = Vector3.INF


static func _flat(p: Vector3) -> Vector3:
	return Vector3(p.x, 0.0, p.z)



static func _closest(p: Vector3, a: Vector3, b: Vector3) -> Vector3:
	var ab: = Vector3(b.x - a.x, 0.0, b.z - a.z)
	var l2: = ab.length_squared()
	if l2 < 1e-06:
		return _flat(a)
	var t: = clampf(Vector3(p.x - a.x, 0.0, p.z - a.z).dot(ab) / l2, 0.0, 1.0)
	return _flat(a) + ab * t


static func _ground(hulls: Array) -> Array:
	var out: Array = []
	for h in hulls:
		if h != null and is_instance_valid(h) and h is Vehicle and not h.dead and h.heli == null:
			out.append(h)
	return out




static func order(hulls: Array, pts: PackedVector3Array, m: int) -> int:
	if not on:
		return 0
	var ground: = _ground(hulls)
	if ground.is_empty():
		return 0
	var n: = 0
	if m == Mode.TRACKS:
		for h in ground:
			if back_out(h, BACK_OUT):
				n += 1
		return n
	for e in plan(ground, pts, m):
		if send(e[0], e[1], m):
			n += 1
	return n





static func plan(ground: Array, pts: PackedVector3Array, m: int) -> Array:
	var out: Array = []
	var flat: = PackedVector3Array()
	for p in pts:
		if p.is_finite():
			flat.append(_flat(p))
	if flat.is_empty() or ground.is_empty():
		return out
	if m == Mode.STRAIGHT:
		flat = PackedVector3Array([flat[flat.size() - 1]])
	var lead = ground[0]
	var best: = INF
	for h in ground:
		var d: float = _flat(h.global_position).distance_squared_to(flat[0])
		if d < best:
			best = d
			lead = h
	var lp: = _flat(lead.global_position)
	for h in ground:
		var off: Vector3 = _flat(h.global_position) - lp
		var way: = PackedVector3Array()
		for p in flat:
			way.append(p + off)
		out.append([h, way])
	return out




static func ends(hulls: Array, pts: PackedVector3Array, m: int) -> Array:
	var out: Array = []
	for e in plan(_ground(hulls), pts, m):
		var h = e[0]
		var way: PackedVector3Array = _join(_flat(h.global_position), e[1])
		if way.size() < 2:
			continue
		var end: = _end_ground(h, way[way.size() - 1])
		var back: = way[way.size() - 2] - way[way.size() - 1]
		back.y = 0.0
		var face: = back.normalized() if back.length_squared() > 0.01 else - _flat(h.global_transform.basis.z)
		out.append([h, end, face])
	return out





static func send(h, way: PackedVector3Array, m: int = Mode.LINE) -> bool:
	if not on or h == null or not is_instance_valid(h) or h.dead or h.heli != null or h.tracks_dead\
	or h.railed or h.net_puppet or h.factory_departing() or way.is_empty():
		return false
	if h.pit != null and is_instance_valid(h.pit):
		h.order_to(way[way.size() - 1])
		return true
	var full: = _clean(h, _join(_flat(h.global_position), way))
	if full.size() < 2:
		return false
	var wb: = WayBack.new()
	wb.v = h
	wb.mode = m
	wb.path = full
	var cum: = PackedFloat32Array()
	cum.resize(full.size())
	cum[0] = 0.0
	for i in range(1, full.size()):
		cum[i] = cum[i - 1] + full[i - 1].distance_to(full[i])
	wb._cum = cum
	var n: = full.size()
	var back: = full[n - 2] - full[n - 1]
	back.y = 0.0
	wb.face_end = back.normalized() if back.length_squared() > 0.01 else Vector3.INF

	h.cancel_orders()
	h.way_back = wb

	h.dest = full[n - 1]

	if h.hull_direct != null:
		h.hull_direct.ordered(full[n - 1])

	if m != Mode.TRACKS:
		h.trail = PackedVector3Array()



	_errands(h, full[n - 1])
	if h.way_back != wb:

		return false
	started += 1
	return true



static func _errands(h, end: Vector3) -> void :
	if h.ammo != null:
		h.ammo.on_order(end)
	if h.radar != null:
		h.radar.on_order(end)
	if h.bridger != null:
		h.bridger.on_order(end)
	if h.digger != null:
		h.digger.on_order(end)




static func _join(here: Vector3, way: PackedVector3Array) -> PackedVector3Array:
	var out: = PackedVector3Array([here])
	if way.size() == 1:
		out.append(way[0])
		return out
	var best: = INF
	var bi: = 0
	var bp: = way[0]
	for i in range(way.size() - 1):
		var p: = _closest(here, way[i], way[i + 1])
		var d: = here.distance_squared_to(p)
		if d < best:
			best = d
			bi = i
			bp = p
	if bp.distance_to(here) > 1.0:
		out.append(bp)
	for i in range(bi + 1, way.size()):
		out.append(way[i])
	return out




static func _end_ground(h, p: Vector3) -> Vector3:
	var at: = _flat(p)
	if Terraces.on:
		at = Terraces.hull_ground(at)
	at = HullRound.off_base(h, at)
	var g = h.game
	if g != null and g.has_method("pit_hole_free"):
		at = g.pit_hole_free(at)
	return _flat(at)




static func _clean(h, raw: PackedVector3Array) -> PackedVector3Array:
	if raw.size() < 2:
		return raw
	var thin: = PackedVector3Array([raw[0]])
	for i in range(1, raw.size()):
		var p: = raw[i]
		if i == raw.size() - 1 or p.distance_to(thin[thin.size() - 1]) >= POINT_GAP:
			thin.append(p)
	if thin.size() > POINTS_MAX:
		var keep: = PackedVector3Array()
		var step: = float(thin.size() - 1) / float(POINTS_MAX - 1)
		for k in POINTS_MAX:
			keep.append(thin[mini(int(round(float(k) * step)), thin.size() - 1)])
		thin = keep
	thin[thin.size() - 1] = _end_ground(h, thin[thin.size() - 1])
	var map = h.map
	if map != null:
		for i in range(1, thin.size()):
			if map.covers(thin[i]):
				thin[i] = _flat(map.nearest_free_vehicle(thin[i]))
	var out: = PackedVector3Array([thin[0]])
	var routed: = 0
	for i in range(1, thin.size()):
		var a: = out[out.size() - 1]
		var b: = thin[i]
		if map != null and routed < DETOURS_MAX and h._on_grid(a) and h._on_grid(b) and not map.drive_clear(a, b):
			routed += 1
			var r: PackedVector3Array = map.find_vehicle_path(a, b)
			if not r.is_empty():
				detours += 1
				for q in r:
					var qf: = _flat(q)
					if qf.distance_to(out[out.size() - 1]) > 0.5:
						out.append(qf)
				if out[out.size() - 1].distance_to(b) > 0.5:
					out.append(b)
				continue
		if b.distance_to(a) > 0.3:
			out.append(b)
	return out




static func back_out(h, dist: float = BACK_OUT) -> bool:
	if not on or h == null or not is_instance_valid(h) or h.dead or h.heli != null:
		return false
	var here: = _flat(h.global_position)
	var way: = PackedVector3Array([here])
	var t: PackedVector3Array = h.trail
	var run: = 0.0
	var last: = here
	var keep: = t.size()
	for k in range(t.size() - 1, -1, -1):
		var p: = t[k]
		var d: = last.distance_to(p)
		if d < 0.5:
			keep = k
			continue
		if run + d >= dist:
			way.append(last + (p - last) * ((dist - run) / d))
			run = dist
			keep = k + 1
			break
		way.append(p)
		run += d
		last = p
		keep = k
	if run < BACK_MIN:
		way = _straight_back(h, here, dist)
		keep = t.size()
	if way.size() < 2:
		return false
	var ok: = send(h, way, Mode.TRACKS)
	if ok:
		var rest: PackedVector3Array = h.trail
		rest.resize(clampi(keep, 0, rest.size()))
		h.trail = rest
	return ok




static func _straight_back(h, here: Vector3, dist: float) -> PackedVector3Array:
	var tail: Vector3 = h.global_transform.basis.z
	tail.y = 0.0
	if tail.length_squared() < 1e-06:
		return PackedVector3Array()
	tail = tail.normalized()
	var map = h.map
	var d: = dist
	while d >= BACK_MIN:
		var p: = here + tail * d
		if map == null or not h._on_grid(here) or not h._on_grid(p) or map.drive_clear(here, p):
			return PackedVector3Array([here, p])
		d -= 4.0
	return PackedVector3Array([here, here + tail * BACK_MIN])




static func crumb(h) -> void :
	if h.way_back != null:
		return
	var p: = _flat(h.global_position)
	var n: int = h.trail.size()
	if n > 0 and (h.trail[n - 1] as Vector3).distance_squared_to(p) < TRAIL_STEP * TRAIL_STEP:
		return
	var t: PackedVector3Array = h.trail
	t.append(p)
	if t.size() > TRAIL_MAX:
		t.remove_at(0)
	h.trail = t






func drive(delta: float) -> Vector2:
	if _nudge_t > 0.0:
		_nudge_t -= delta
		return Vector2(_nudge_dir, Vehicle.REVERSE_SPEED[v.kind] * NUDGE_K)
	var here: = _flat(v.global_position)
	_project(here)
	if left <= ARRIVE:
		finish(true)
		return Vector2.ZERO
	var to: = _ahead(LOOK) - here
	if to.length_squared() < 0.01:
		return Vector2.ZERO



	var back: float = v._bearing( - to)
	var sgn: = -1.0 if v._speed < -0.01 else 1.0
	var steer: = clampf(back / Vehicle.STEER_FULL, -1.0, 1.0) * sgn
	var top: float = Vehicle.REVERSE_SPEED[v.kind] * PACE
	var want: float
	if absf(back) > SWING:
		want = top * (0.12 if v.kind in Vehicle.NEUTRAL_STEER else 0.5)
	else:
		want = top * (1.0 - 0.5 * absf(back) / SWING)
	want = minf(want, lerpf(0.5, top, clampf((left - ARRIVE) / SLOW_IN, 0.0, 1.0)))
	return Vector2(steer, - want)



func _project(here: Vector3) -> void :
	var n: = path.size()
	var best: = INF
	var bi: = seg
	var bt: = 0.0
	for i in range(seg, mini(seg + 3, n - 1)):
		var a: = path[i]
		var ab: = path[i + 1] - a
		var l2: = ab.length_squared()
		var t: = 0.0 if l2 < 1e-06 else clampf((here - a).dot(ab) / l2, 0.0, 1.0)
		var d: = here.distance_squared_to(a + ab * t)
		if d < best:
			best = d
			bi = i
			bt = t
	seg = bi
	_at = path[bi].lerp(path[bi + 1], bt)
	left = _cum[n - 1] - lerpf(_cum[bi], _cum[bi + 1], bt)



func _ahead(look: float) -> Vector3:
	var i: = seg
	var p: = _at
	var rest: = look
	while i < path.size() - 1:
		var b: = path[i + 1]
		var d: = p.distance_to(b)
		if d >= rest and d > 0.0001:
			return p + (b - p) * (rest / d)
		rest -= d
		p = b
		i += 1
	return path[path.size() - 1]



func remaining() -> PackedVector3Array:
	var out: = PackedVector3Array([_at if _at != Vector3.INF else path[0]])
	for i in range(seg + 1, path.size()):
		out.append(path[i])
	return out




func stall(delta: float, before: Vector3, want: float) -> void :


	var turn_jam: bool = v._nd and v._turn_block_t > Vehicle.TURN_BLOCK_S
	if _nudge_t > 0.0 or (absf(want) < 0.05 and not turn_jam)\
	or ( not turn_jam and (HullMotion.moving(v, before, want, delta) if v._nd else\
	before.distance_to(v.global_position) > absf(v._speed) * delta * 0.4)):
		_stall_t = 0.0
		return
	if turn_jam:
		v._turn_block_t = 0.0
		_stall_t = STALL_S
	_stall_t += delta
	if _stall_t < STALL_S:
		return
	_stall_t = 0.0
	if Vehicle.friend_ghost and v._ghost_friend():
		return

	var crush_k: int = AmmoHull.crush_kind(v.kind, Game.faction_of(v.team))
	if crush_k in Vehicle.CRUSHERS and v.pit == null and v._crush_at(Vehicle.CRUSH_STALL_POWER[crush_k]):
		return
	_stalls += 1
	if _stalls > GIVE_UP:
		gave_up += 1
		finish(false)
		return
	nudges += 1
	_nudge_t = NUDGE_S
	_nudge_dir = 1.0 if _stalls % 2 == 1 else -1.0



static func ended_outside(h, by: String) -> void :
	var wb = h.way_back
	print("[wayback] trace: %s ended hull %d's way by %s, %.1f m of it left, at (%.0f, %.0f)" % [str(h.name), 
		h.get_instance_id(), by, float(wb.left) if wb != null else -1.0, h.global_position.x, h.global_position.z])
	print_stack()




func finish(reached: bool = true) -> void :
	if v == null or not is_instance_valid(v) or v.way_back != self:
		return
	v.way_back = null
	v.stop()
	if reached:
		finished += 1

	if after != Vector3.INF:
		v.order_to(after)
		return
	if reached and face_end != Vector3.INF and v.can_face():
		v.face_dir = face_end
