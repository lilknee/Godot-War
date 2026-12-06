class_name TrenchRats
extends Node3D


















































const SHADER: = "res://shaders/rat.gdshader"

static var enabled: = not UserArgs.args.has("--norats")
static var log_on: = UserArgs.args.has("--log")


const HIDE: = 0
const MOVE: = 1
const PAUSE: = 2
const SNIFF: = 3
const REAR: = 4
const GROOM: = 5
const NIBBLE: = 6
const FREEZE: = 7
const EASE_IN: = 1
const EASE_OUT: = 2


const IN: = 0
const OUT: = 1
const FLEE: = 2
const HOME: = 3



const STRIDE_WALK: = 0.085
const STRIDE_RUN: = 0.21
const RUN_FROM: = 0.55
const RUN_FULL: = 1.15


const MAX_RATS: = 48


const BURROW_CELL: = 9.0
const BURROW_SHARE: = 0.55

const PER_BURROW: = Vector2i(1, 3)

const ARRIVE_AFTER: = Vector2(75.0, 200.0)



const LANE_CLEAR: = 0.065

const BODY_CLEAR: = 0.045

const LEG: = 0.42
const LEG_FAR: = 1.6

const WALK: = Vector2(0.2, 0.38)
const SCURRY: = Vector2(0.75, 1.3)
const SPRINT: = Vector2(1.9, 2.6)


const HOME_R: = 15.0
const OUT_FOR: = Vector2(25.0, 95.0)
const IN_FOR: = Vector2(6.0, 30.0)

const CROSSINGS: = 3

const FLEE_REACH: = 9.0
const HOME_REACH: = 12.0






const MAN_MOVING: = 3.4
const MAN_STILL: = 1.15
const MAN_MOVING_SPEED: = 0.45
const HULL_NEAR: = 10.0
const HEAR_BASE: = 4.0
const HEAR_PER: = 12.0
const HEAR_MIN: = 0.35
const QUIET_BASE: = 6.0
const QUIET_PER: = 10.0

const SCAN_EVERY: = 0.25
const SOUND_CELL: = 12.0
const SOUND_DEAD_MS: = 350


const FOOD_R: = 14.0


const STEP_US: = 600

class Rat:
	var burrow: = -1
	var p0: = Vector3.ZERO
	var yaw: = 0.0
	var t0: = -1000000.0
	var dur: = 1.0
	var dist: = 0.0
	var rise: = 0.0
	var act: = 0
	var ease: = 0
	var phase: = 0.0
	var turn: = 0.0
	var size: = 1.0
	var seed: = 0.0
	var state: = 0


	var side: = 1
	var bout: = 0.0
	var pace: = 0.5

	var calm_at: = 0.0
	var home_at: = 0.0
	var owed: = false


	var trail: = PackedFloat32Array()

	var food: = Vector3.INF

	var fresh: = false
	var threat: = Vector3.INF

var game: Node = null
var runs: TrenchRuns = null
var rats: Array[Rat] = []




var _b_hole: = PackedVector3Array()
var _b_door: = PackedVector3Array()
var _b_nrm: = PackedVector2Array()
var _b_want: = PackedInt32Array()
var _b_ready: = PackedFloat32Array()
var _b_chunk: Array[Vector2i] = []
var _b_alive: = PackedByteArray()
var _b_key: = {}

var _door_grid: = {}

var _mm: MultiMesh = null
var _mmi: MultiMeshInstance3D = null
var _holes: MultiMesh = null
var _holes_mi: MultiMeshInstance3D = null
var _mat: ShaderMaterial = null
var _hole_mat: ShaderMaterial = null
var _finding_home: = false
var _rng: = RandomNumberGenerator.new()

var _chunk_seen: = {}







var _redo: Array[Vector2i] = []

var _redo_at: = 0

var _redo_hot: = 0
const BURROW_US: = 2000
static var burrow_slice_on: = UserArgs.args.has("--burrowslice")
var _scan_at: = 0.0
var _rehome_at: = 0.0
var _sync_at: = 0.0
var _log_at: = 0.0
var _holes_due: = INF
var _first_fill: = true
var _threats: = PackedVector4Array()
var _food: = PackedVector3Array()
var _last_pos: = {}
var _sound_seen: = {}
var _next: = 0
var _dirty: = false
var _buf: = PackedFloat32Array()


var plans: = 0
var plan_us: = 0
var scares: = 0
var heard_n: = 0
var uploads: = 0

static var _rat_mesh: ArrayMesh = null
static var _hole_mesh: ArrayMesh = null



static func now() -> float:
	return TreeBlast.now()


func setup(g: Node, r: TrenchRuns, map_seed: int) -> void :
	game = g
	runs = r
	_rng.seed = hash(map_seed * 7907 + 1601)
	_build_draw()
	_find_burrows(true)
	_stage_args()


func _build_draw() -> void :
	var shader: Shader = load(SHADER)
	_mat = ShaderMaterial.new()
	_mat.shader = shader
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.use_custom_data = true
	_mm.mesh = rat_mesh()
	_mm.instance_count = MAX_RATS
	_mm.visible_instance_count = 0
	_buf.resize(MAX_RATS * 20)
	_mmi = MultiMeshInstance3D.new()
	_mmi.name = "Rats"
	_mmi.multimesh = _mm
	_mmi.material_override = _mat
	_mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(_mmi)
	_hole_mat = ShaderMaterial.new()
	_hole_mat.shader = shader
	_hole_mat.set_shader_parameter(&"is_hole", true)
	_holes = MultiMesh.new()
	_holes.transform_format = MultiMesh.TRANSFORM_3D
	_holes.mesh = hole_mesh()
	_holes_mi = MultiMeshInstance3D.new()
	_holes_mi.name = "RatHoles"
	_holes_mi.multimesh = _holes
	_holes_mi.material_override = _hole_mat
	_holes_mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_holes_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_holes_mi)

	var span: = runs.half if runs != null else 400.0
	var box: = AABB(Vector3( - span, -3.0, - span), Vector3(span * 2.0, 6.0, span * 2.0))
	_mmi.custom_aabb = box
	_holes_mi.custom_aabb = box












func _find_burrows(first: bool) -> void :
	if runs == null:
		return


	if _redo.is_empty():
		var vers: Dictionary = runs._chunk_ver
		for ck: Vector2i in runs._chunk_st:
			var v: int = vers.get(ck, 0)
			if int(_chunk_seen.get(ck, -1)) != v:
				_chunk_seen[ck] = v
				_redo.append(ck)
		for ck: Vector2i in _chunk_seen.keys():
			if not runs._chunk_st.has(ck):
				_chunk_seen.erase(ck)
				_redo.append(ck)





		_redo_hot = 0
		if burrow_slice_on and not _redo.is_empty():
			var homes: = {}
			for r in rats:
				if r.burrow >= 0 and r.burrow < _b_chunk.size():
					homes[_b_chunk[r.burrow]] = true
			var f: = _focus()
			var near: = Rect2(Vector2(f.x, f.z), Vector2.ZERO).grow(_view_reach() + HOME_R + FLEE_REACH)
			var span: float = TrenchRuns.TILE * float(TrenchRuns.CHUNK)
			var hot: Array[Vector2i] = []
			var rest: Array[Vector2i] = []
			for ck: Vector2i in _redo:
				var cr: = Rect2(Vector2(float(ck.x) * span - runs.half, float(ck.y) * span - runs.half), Vector2(span, span))
				if homes.has(ck) or cr.intersects(near):
					hot.append(ck)
				else:
					rest.append(ck)
			_redo = hot
			_redo.append_array(rest)
			_redo_hot = hot.size()
	if _redo.is_empty():
		return
	var t: = now()
	var t_us: = Time.get_ticks_usec()
	var looked: = 0
	while _redo_at < _redo.size():
		if looked > 0 and _redo_at >= _redo_hot and not first and burrow_slice_on\
		and Time.get_ticks_usec() - t_us > BURROW_US:
			break
		var ck: Vector2i = _redo[_redo_at]
		_redo_at += 1
		looked += 1
		var kept: = {}
		if runs._chunk_st.has(ck):
			var r: Vector2i = runs._chunk_st[ck]
			var best: = {}
			for i in range(r.x, mini(r.y, runs._st_pos.size())):
				var s: Vector2 = runs._st_pos[i]
				var cell: = Vector2i(floori(s.x / BURROW_CELL), floori(s.y / BURROW_CELL))
				var h: = _hash2(roundi(s.x * 4.0), roundi(s.y * 4.0))
				if not best.has(cell) or h < (best[cell] as Vector2).x:
					best[cell] = Vector2(h, float(i))
			for cell: Vector2i in best:
				if _hash2(cell.x * 31 + 7, cell.y * 17 + 3) >= BURROW_SHARE:
					continue
				var i: = int((best[cell] as Vector2).y)
				if i < runs._st_board.size() and runs._st_board[i] == 1:
					continue
				var b: = _add_burrow(i, ck, 0.0 if first else t + lerpf(ARRIVE_AFTER.x, 
					ARRIVE_AFTER.y, _hash2(cell.x, cell.y * 7 + 1)))
				if b >= 0:
					kept[b] = true

		for b in _b_chunk.size():
			if _b_alive[b] == 1 and _b_chunk[b] == ck and not kept.has(b):
				_b_alive[b] = 0
				_b_key.erase(_key(_b_hole[b]))
				for rat in rats:
					if rat.burrow == b:
						_evict(rat)
	if _redo_at >= _redo.size():
		_redo.clear()
		_redo_at = 0
	_upload_holes()


static func _key(p: Vector3) -> Vector3i:
	return Vector3i(roundi(p.x * 1000.0), roundi(p.y * 1000.0), roundi(p.z * 1000.0))




func _evict(r: Rat) -> void :
	r.burrow = -1
	r.owed = true





func _add_burrow(i: int, ck: Vector2i, ready_at: float) -> int:
	var s: Vector2 = runs._st_pos[i]
	var m: Vector2 = runs._st_nrm[i]
	var m3: = Vector3(m.x, 0.0, m.y)





	var sec: = runs.section(s, false)
	var p0: = Vector3(s.x, 0.0, s.y)
	var row1: = p0 + m3 * sec[2] + Vector3.UP * sec[3]
	var row2: = p0 + m3 * sec[4] + Vector3.UP * sec[5]
	var fil: = sec[8]

	var floor_at: = s - m * (fil + LANE_CLEAR + 0.04)
	if runs.sdf(floor_at.x, floor_at.y) > - (fil + LANE_CLEAR):
		return -1
	var up: = (row2 - row1).normalized()
	var along: = Vector3( - m.y, 0.0, m.x)
	var out: = along.cross(up).normalized()
	if out.dot(m3) > 0.0:
		out = - out
	var hole: = row1.lerp(row2, 0.12) + out * 0.006
	var key: = _key(hole)
	if _b_key.has(key):
		var old: int = _b_key[key]
		_b_chunk[old] = ck
		return old
	var b: = _b_hole.size()
	_b_hole.append(hole)
	_b_door.append(Vector3(floor_at.x, - TrenchRuns.DEPTH, floor_at.y))
	_b_nrm.append(m)
	_b_want.append(PER_BURROW.x + mini(int(_hash2(roundi(s.x * 4.0) + 11, roundi(s.y * 4.0))
		* float(PER_BURROW.y - PER_BURROW.x + 1)), PER_BURROW.y - PER_BURROW.x))
	_b_ready.append(ready_at)
	_b_chunk.append(ck)
	_b_alive.append(1)
	_b_key[key] = b
	return b



func _upload_holes() -> void :
	var t: = now()
	var live: Array[int] = []
	_holes_due = INF
	for b in _b_hole.size():
		if _b_alive[b] == 0:
			continue
		if _b_ready[b] <= t:
			live.append(b)
		else:
			_holes_due = minf(_holes_due, _b_ready[b])
	_door_grid.clear()
	for b in live:
		var dk: = Vector2i(floori(_b_door[b].x / 2.0), floori(_b_door[b].z / 2.0))
		if not _door_grid.has(dk):
			_door_grid[dk] = []
		(_door_grid[dk] as Array).append(b)
	_holes.instance_count = live.size()
	for k in live.size():
		var b: = live[k]
		var m: = _b_nrm[b]
		var hole: = _b_hole[b]
		var into: = Vector3( - m.x, 0.0, - m.y)
		var x: = Vector3( - m.y, 0.0, m.x)

		var z: = (into + Vector3.UP * 0.12).normalized()
		var y: = z.cross(x).normalized()
		var hs: = 0.9 + 0.35 * _hash2(roundi(hole.x * 8.0), roundi(hole.z * 8.0))
		_holes.set_instance_transform(k, Transform3D(Basis(x * hs, y * hs, z), hole))


func _live(b: int, t: float) -> bool:
	return b >= 0 and b < _b_alive.size() and _b_alive[b] == 1 and _b_ready[b] <= t







func _rehome(t: float) -> void :
	var focus: = _focus()
	var fx: = Vector2(focus.x, focus.z)
	var reach: = _view_reach()
	var near: Array = []
	for b in _b_hole.size():
		if not _live(b, t):
			continue
		var d: = Vector2(_b_hole[b].x, _b_hole[b].z).distance_to(fx)
		if d <= reach:
			near.append(Vector2(d, float(b)))
	if near.is_empty():
		return
	near.sort()
	var have: = {}
	for r in rats:
		if r.burrow >= 0:
			have[r.burrow] = int(have.get(r.burrow, 0)) + 1
	for e: Vector2 in near:
		var b: = int(e.y)
		var want: = _b_want[b] - int(have.get(b, 0))
		while want > 0:
			var r: = _spare(fx, reach)
			if r == null:
				return
			if r.burrow >= 0:
				have[r.burrow] = int(have.get(r.burrow, 1)) - 1
			_home_on(r, b, t)
			have[b] = int(have.get(b, 0)) + 1
			want -= 1





func _spare(fx: Vector2, reach: float) -> Rat:
	if rats.size() < MAX_RATS:
		var r: = Rat.new()
		r.size = _rng.randf_range(0.86, 1.12)
		r.seed = _rng.randf_range(0.0, 0.98)
		r.phase = _rng.randf()
		rats.append(r)
		return r
	var best: Rat = null
	var far: = reach * 1.25
	for r in rats:
		if r.state != IN and r.burrow >= 0:
			continue
		var at: = _b_hole[r.burrow] if r.burrow >= 0 else Vector3(1000000.0, 0.0, 1000000.0)
		var d: = Vector2(at.x, at.z).distance_to(fx)
		if d > far:
			far = d
			best = r
	return best




func _home_on(r: Rat, b: int, t: float) -> void :
	r.burrow = b
	r.state = IN
	r.food = Vector3.INF
	r.bout = 0.0
	r.trail = PackedFloat32Array([0.0])
	r.calm_at = t + _rng.randf_range(0.5, 9.0)
	r.act = HIDE
	r.yaw = _yaw_of( - Vector3(_b_nrm[b].x, 0.0, _b_nrm[b].y))
	_set_leg(r, _b_hole[b], r.yaw, t, 0.5, 0.0, 0.0, HIDE, 0)
	if _first_fill and _rng.randf() < 0.65:
		_out_already(r, b, t)




func _out_already(r: Rat, b: int, t: float) -> void :
	var p: = Vector2(_b_door[b].x, _b_door[b].z)
	r.side = 1 if _rng.randf() < 0.5 else -1
	var go: = _rng.randf_range(0.0, 6.0)
	var walked: = 0.0
	while walked < go:
		var q: = _along(p, r.side, _lane_at(p), 0.5)
		if q == Vector2.INF:
			break
		walked += p.distance_to(q)
		p = q
	r.trail = PackedFloat32Array([walked * float(r.side)])
	r.state = OUT
	r.home_at = t + _rng.randf_range(OUT_FOR.x, OUT_FOR.y)
	r.act = PAUSE
	r.yaw = _yaw_of(_tangent(p, r.side))
	_set_leg(r, Vector3(p.x, - TrenchRuns.DEPTH, p.y), r.yaw, t, _rng.randf_range(0.5, 4.0), 
		0.0, 0.0, SNIFF if _rng.randf() < 0.5 else PAUSE, 0)


func _focus() -> Vector3:
	if _stage_at != Vector3.INF:
		return _stage_at
	if game != null and game.has_method(&"camera_focus"):
		return game.camera_focus()
	return Vector3.ZERO




func _view_reach() -> float:
	var z: = 33.0
	if game != null:

		z = float(game.call(&"view_zoom")) if game.has_method(&"view_zoom") else float(game.get("_cam_zoom"))
	return clampf(z * 1.25 + 12.0, 22.0, 95.0)


func _on_screen(p: Vector3) -> bool:
	var f: = _focus()
	return Vector2(p.x - f.x, p.z - f.z).length() < _view_reach()





func _nrm(p: Vector2) -> Vector2:
	return runs.normal_at(p.x, p.y)


func _tangent(p: Vector2, side: int) -> Vector3:
	var n: = _nrm(p)
	var t: = Vector2( - n.y, n.x) * float(side)
	return Vector3(t.x, 0.0, t.y)




func _lane_at(p: Vector2) -> float:
	var d: = runs.sdf(p.x, p.y)
	var n: = _nrm(p)
	var s: = p + n * ( - d)
	if runs._boarded(s, n, runs.run_at(s)):
		return LANE_CLEAR
	return TrenchRuns.FILLET * (0.45 + 0.9 * runs._vnoise(s.x / 1.1, s.y / 1.1, 6)) + LANE_CLEAR




func _along(p: Vector2, side: int, lane: float, step: float) -> Vector2:
	var n: = _nrm(p)
	if n == Vector2.ZERO:
		return Vector2.INF
	var st: = step
	for tries in 3:
		var tg: = Vector2( - n.y, n.x) * float(side)
		var q: = p + tg * st
		for k in 2:
			var nq: = _nrm(q)
			if nq == Vector2.ZERO:
				return Vector2.INF
			q -= nq * (runs.sdf(q.x, q.y) + lane)

		var nq2: = _nrm(q)
		if nq2 != Vector2.ZERO and nq2.dot(n) < 0.82 and tries < 2:
			st *= 0.5
			continue
		var mid: = (p + q) * 0.5
		if runs.sdf(q.x, q.y) > - BODY_CLEAR or runs.sdf(mid.x, mid.y) > - BODY_CLEAR:
			return Vector2.INF
		if q.distance_squared_to(p) < 0.0025:
			return Vector2.INF
		return q
	return Vector2.INF




func _across(p: Vector2) -> Vector2:
	var n: = _nrm(p)
	if n == Vector2.ZERO:
		return Vector2.INF
	var lo: = INF
	var passed: = false
	var k: = 0.1
	var was: = runs.sdf(p.x, p.y)
	while k < 3.2:
		var q: = p - n * k
		var d: = runs.sdf(q.x, q.y)
		if d > 0.0:
			return Vector2.INF
		if d < lo - 0.01:
			lo = d
		elif d > lo + 0.05:
			passed = true
		var lane: = _lane_at(q)
		if passed and d >= - lane:


			var f: = clampf(( - lane - was) / maxf(d - was, 0.001), 0.0, 1.0)
			var at: = p - n * (k - 0.1 + 0.1 * f)
			return at if runs.sdf(at.x, at.y) <= - BODY_CLEAR else Vector2.INF
		was = d
		k += 0.1
	return Vector2.INF


static func _yaw_of(dir: Vector3) -> float:
	return atan2(dir.x, dir.z)




func _wall_seen(p: Vector2) -> bool:
	if game == null or not game.has_method(&"view_up"):
		return true
	var v: Vector3 = game.view_up()
	var n: = _nrm(p)
	return n.x * v.x + n.y * v.z > 0.0






func _set_leg(r: Rat, from: Vector3, yaw: float, t: float, dur: float, dist: float, 
		rise: float, act: int, ease: int) -> void :

	if r.act == MOVE and r.dist > 0.0:
		r.phase = fposmod(r.phase + r.dist / _stride(r.dist / maxf(r.dur, 0.001)), 1.0)
	r.turn = wrapf(r.yaw - yaw, - PI, PI) if r.act != HIDE else 0.0
	r.p0 = from
	r.yaw = yaw
	r.t0 = t
	r.dur = maxf(dur, 0.05)
	r.dist = dist
	r.rise = rise
	r.act = act
	r.ease = ease
	_dirty = true


static func _stride(pace: float) -> float:
	return lerpf(STRIDE_WALK, STRIDE_RUN, smoothstep(RUN_FROM, RUN_FULL, pace))


static func _ease_s(u: float, ease: int) -> float:
	match ease:
		EASE_IN:
			return u * u * (2.0 - u)
		EASE_OUT:
			return u * (1.0 + u - u * u)
		3:
			return u * u * (3.0 - 2.0 * u)
	return u



static func pos_at(r: Rat, t: float) -> Vector3:
	var u: = clampf((t - r.t0) / maxf(r.dur, 0.001), 0.0, 1.0)
	var s: = _ease_s(u, r.ease)
	return r.p0 + Vector3(sin(r.yaw), 0.0, cos(r.yaw)) * (r.dist * s) + Vector3.UP * (r.rise * s)




func _run_on(r: Rat, t: float, pace: float) -> bool:
	var here: = pos_at(r, t)
	var p: = Vector2(here.x, here.z)
	var leg: = LEG if _on_screen(here) else LEG_FAR
	var q: = _along(p, r.side, _lane_at(p), minf(leg, maxf(r.bout, 0.12)))
	if q == Vector2.INF:
		return false
	var d: = p.distance_to(q)
	r.bout -= d
	if not r.trail.is_empty():
		r.trail[r.trail.size() - 1] += d * float(r.side)
	var from_stand: = not (r.act == MOVE and r.dist > 0.0 and (r.ease & EASE_OUT) == 0)
	var ease: = (EASE_IN if from_stand else 0) | (EASE_OUT if r.bout <= 0.05 else 0)

	var k: = 1.0 + (0.5 if (ease & EASE_IN) != 0 else 0.0) + (0.5 if (ease & EASE_OUT) != 0 else 0.0)
	_set_leg(r, Vector3(p.x, - TrenchRuns.DEPTH, p.y), _yaw_of(Vector3(q.x - p.x, 0.0, q.y - p.y)), 
		t, d / pace * k, d, 0.0, MOVE, ease)
	return true



func _step_to(r: Rat, t: float, to: Vector3, pace: float) -> void :
	var here: = pos_at(r, t)
	var dir: = Vector3(to.x - here.x, 0.0, to.z - here.z)
	var d: = dir.length()
	if d < 0.02:
		_idle(r, t)
		return
	_set_leg(r, Vector3(here.x, - TrenchRuns.DEPTH, here.z), _yaw_of(dir), t, d / pace * 1.5, d, 
		0.0, MOVE, EASE_IN | EASE_OUT)




func _idle(r: Rat, t: float, food: = false) -> void :
	var here: = pos_at(r, t)
	var x: = _rng.randf()
	var act: = PAUSE
	var dur: = _rng.randf_range(0.4, 2.2)
	if food:
		act = NIBBLE if x < 0.7 else SNIFF
		dur = _rng.randf_range(1.5, 5.0)
	elif x < 0.42:
		act = SNIFF
		dur = _rng.randf_range(0.6, 2.4)
	elif x < 0.52:
		act = REAR
		dur = _rng.randf_range(1.2, 2.8)
	elif x < 0.58 and t > r.calm_at + 15.0:
		act = GROOM
		dur = _rng.randf_range(2.5, 6.5)
	if not _on_screen(here):
		dur *= 2.5
	_set_leg(r, here, r.yaw, t, dur, 0.0, 0.0, act, 0)








func idle_step() -> bool:
	if runs == null:
		return false
	var t: = now()
	var t_us: = Time.get_ticks_usec()
	var did: = false
	if t >= _sync_at:
		_sync_at = t + 1.0
		_find_burrows(false)
		did = true
	if t >= _holes_due:
		_upload_holes()
	if t >= _rehome_at:
		_rehome_at = t + 1.5
		_rehome(t)
		_first_fill = _first_fill and rats.is_empty()
		did = true
	if t >= _scan_at:
		_scan_at = t + SCAN_EVERY
		_scan(t)
		did = true
	var n: = rats.size()
	var ran: = 0
	for k in n:
		var i: = (_next + k) % n
		var r: = rats[i]
		if not r.owed and t < r.t0 + r.dur:
			continue
		if ran > 0 and Time.get_ticks_usec() - t_us > STEP_US:
			_next = i
			break
		var p0: = Time.get_ticks_usec()
		r.owed = false
		_decide(r, t)
		plan_us += Time.get_ticks_usec() - p0
		plans += 1
		ran += 1
	if _dirty:
		_upload()
		did = true
	if log_on and t >= _log_at:
		_log_at = t + 10.0
		print("[rats] %s" % summary())
	return did or ran > 0


func _decide(r: Rat, t: float) -> void :
	if r.burrow < 0:


		var b: = _nearest_burrow(pos_at(r, t)) if r.act != HIDE else -1
		if b < 0:
			r.state = IN
			_set_leg(r, r.p0, r.yaw, t, 3600.0, 0.0, 0.0, HIDE, 0)
			return
		r.burrow = b
		r.trail = PackedFloat32Array()
		r.state = HOME
	match r.state:
		IN:
			_decide_in(r, t)
		OUT:
			_decide_out(r, t)
		FLEE:
			_decide_flee(r, t)
		_:
			_decide_home(r, t)


func _decide_in(r: Rat, t: float) -> void :
	var b: = r.burrow
	if t < r.calm_at or not _live(b, t) or _danger_at(_b_door[b], 0.5):
		var wait: = maxf(r.calm_at - t, 0.0) + _rng.randf_range(0.5, 3.0)
		_set_leg(r, _b_hole[b], r.yaw, t, wait, 0.0, 0.0, HIDE, 0)
		return

	var door: = _b_door[b]
	var hole: = _b_hole[b]
	var flat: = Vector3(door.x - hole.x, 0.0, door.z - hole.z)
	var inside: = hole - flat.normalized() * 0.08
	var d: = Vector2(flat.x, flat.z).length() + 0.08
	r.state = OUT
	r.home_at = t + _rng.randf_range(OUT_FOR.x, OUT_FOR.y)
	r.side = 1 if _rng.randf() < 0.5 else -1
	r.bout = 0.0
	r.trail = PackedFloat32Array([0.0])
	r.food = Vector3.INF
	r.yaw = _yaw_of(flat)
	_set_leg(r, inside, r.yaw, t, d / 0.9, d, door.y - inside.y, MOVE, EASE_IN | EASE_OUT)


func _decide_out(r: Rat, t: float) -> void :
	var here: = pos_at(r, t)
	if r.bout > 0.05 and r.act == MOVE:
		if _run_on(r, t, r.pace):
			return
		r.bout = 0.0
		r.side = - r.side
	if t >= r.home_at:
		r.state = HOME
		_decide_home(r, t)
		return
	var p: = Vector2(here.x, here.z)

	if r.food == Vector3.INF and not _food.is_empty() and t > r.calm_at and _rng.randf() < 0.4:
		r.food = _food_near(here)
	if r.food != Vector3.INF:
		var to: = Vector2(r.food.x - here.x, r.food.z - here.z)
		if to.length() < 0.45:
			_idle(r, t, true)
			return
		var at: = r.food - Vector3(to.x, 0.0, to.y).normalized() * 0.28
		if to.length() < 1.3 and runs.sdf(at.x, at.z) <= - BODY_CLEAR:
			_step_to(r, t, at, _rng.randf_range(WALK.x, WALK.y))
			return
	var away: = absf(r.trail[0]) > HOME_R if r.trail.size() == 1 else false
	if r.act == MOVE and _rng.randf() < 0.55 and not away:
		_idle(r, t)
		return

	if r.act != MOVE and r.trail.size() <= CROSSINGS\
	and _rng.randf() < (0.05 if _wall_seen(p) else 0.32):
		var q: = _across(p)
		if q != Vector2.INF:
			var dir: = Vector3(q.x - p.x, 0.0, q.y - p.y)
			r.trail.append(0.0)
			r.side = 1 if _rng.randf() < 0.5 else -1
			_set_leg(r, here, _yaw_of(dir), t, 
				dir.length() / _rng.randf_range(SCURRY.x, SCURRY.y) * 1.5, 
				dir.length(), 0.0, MOVE, EASE_IN | EASE_OUT)
			return

	if r.food != Vector3.INF:
		r.side = 1 if _tangent(p, 1).dot(r.food - here) >= 0.0 else -1
	elif away:
		r.side = -1 if r.trail[0] > 0.0 else 1
	elif _rng.randf() < 0.22:
		r.side = - r.side
	if _blocked(here, r.side):
		r.side = - r.side
	r.bout = _rng.randf_range(0.4, 3.2)
	r.pace = _rng.randf_range(WALK.x, WALK.y) if _rng.randf() < 0.35\
	else _rng.randf_range(SCURRY.x, SCURRY.y)
	if not _run_on(r, t, r.pace):
		r.side = - r.side
		if not _run_on(r, t, r.pace):
			r.bout = 0.0
			_idle(r, t)







func _decide_flee(r: Rat, t: float) -> void :
	if r.fresh:
		r.fresh = false
		var here: = pos_at(r, t)
		var p: = Vector2(here.x, here.z)
		var thing_side: = 1 if _tangent(p, 1).dot(r.threat - here) >= 0.0 else -1
		var gap: = Vector2(r.threat.x - here.x, r.threat.z - here.z).length()
		var away: = _hole_along(p, - thing_side, FLEE_REACH, t)
		var toward: = _hole_along(p, thing_side, minf(FLEE_REACH, gap - 1.5), t)\
		if gap > 2.5 else Vector2(-1.0, INF)
		var pick: = away
		var side: = - thing_side
		if toward.x >= 0.0 and (away.x < 0.0 or toward.y + 2.0 < away.y):
			pick = toward
			side = thing_side
		r.side = side
		if pick.x >= 0.0:
			r.burrow = int(pick.x)
			r.bout = pick.y + 0.3
			r.trail = PackedFloat32Array([ - float(side) * pick.y])
		else:
			r.bout = _rng.randf_range(2.5, 7.0)
	if r.bout > 0.05:
		if _live(r.burrow, t) and _at_door(r, t):
			_go_in(r, t)
			return
		if _run_on(r, t, r.pace):
			return
		r.bout = 0.0
	if r.act == MOVE:
		_set_leg(r, pos_at(r, t), r.yaw, t, _rng.randf_range(0.4, 1.6), 0.0, 0.0, FREEZE, 0)
		return
	r.state = HOME if t < r.calm_at else OUT
	if r.state == HOME:
		_decide_home(r, t)
	else:
		_idle(r, t)





func _decide_home(r: Rat, t: float) -> void :
	if not _live(r.burrow, t):
		r.burrow = -1
		r.owed = true
		_idle(r, t)
		return
	if _at_door(r, t):
		_go_in(r, t)
		return
	var here: = pos_at(r, t)
	var p: = Vector2(here.x, here.z)
	if r.act == MOVE and r.bout > 0.05:
		if _run_on(r, t, r.pace):
			return
		r.bout = 0.0
	var a: = _hole_along(p, 1, HOME_REACH, t)
	var b: = _hole_along(p, -1, HOME_REACH, t)
	var pick: = a if a.y <= b.y else b
	if pick.x >= 0.0:
		r.burrow = int(pick.x)
		r.side = 1 if pick == a else -1
		r.bout = pick.y + 0.3
		r.trail = PackedFloat32Array([ - float(r.side) * pick.y])
		if r.state != FLEE:
			r.pace = _rng.randf_range(SCURRY.x, SCURRY.y)
		if _live(r.burrow, t) and _at_door(r, t):
			_go_in(r, t)
			return
		if _run_on(r, t, r.pace):
			return
		r.bout = 0.0
	if r.trail.is_empty():

		var door: = _b_door[r.burrow]
		if p.distance_to(Vector2(door.x, door.z)) < 1.2:
			_step_to(r, t, door, _rng.randf_range(SCURRY.x, SCURRY.y))
			return
		r.side = 1 if _tangent(p, 1).dot(door - here) >= 0.0 else -1
		r.bout = minf(p.distance_to(Vector2(door.x, door.z)), 2.0)
		r.pace = _rng.randf_range(SCURRY.x, SCURRY.y)
		if not _run_on(r, t, r.pace):
			r.trail = PackedFloat32Array([0.0])
			_idle(r, t)
		return
	var left: = r.trail[r.trail.size() - 1]
	if absf(left) < 0.15:
		if r.trail.size() > 1:

			var q: = _across(p)
			r.trail.remove_at(r.trail.size() - 1)
			if q != Vector2.INF:
				var dir: = Vector3(q.x - p.x, 0.0, q.y - p.y)
				_set_leg(r, here, _yaw_of(dir), t, 
					dir.length() / _rng.randf_range(SCURRY.x, SCURRY.y) * 1.5, 
					dir.length(), 0.0, MOVE, EASE_IN | EASE_OUT)
				return


		r.trail = PackedFloat32Array()
		if _finding_home:
			r.trail = PackedFloat32Array([0.0])
			_idle(r, t)
			return
		_finding_home = true
		_decide_home(r, t)
		_finding_home = false
		return
	if r.bout <= 0.05 or r.act != MOVE:
		r.side = -1 if left > 0.0 else 1
		r.bout = minf(absf(left), 3.0)
		r.pace = r.pace if r.state == FLEE else _rng.randf_range(SCURRY.x, SCURRY.y)
	if not _run_on(r, t, r.pace):
		r.trail = PackedFloat32Array()
		r.bout = 0.0
		_set_leg(r, here, r.yaw, t, _rng.randf_range(0.3, 1.0), 0.0, 0.0, SNIFF, 0)






func _hole_along(p: Vector2, side: int, reach: float, t: float) -> Vector2:
	var b: = _door_near(p, t, 0.45)
	if b >= 0:
		return Vector2(float(b), 0.0)
	var walked: = 0.0
	var q: = p
	while walked < reach:
		var nx: = _along(q, side, _lane_at(q), 0.6)
		if nx == Vector2.INF:
			break
		walked += q.distance_to(nx)
		q = nx
		b = _door_near(q, t, 0.45)
		if b >= 0:
			return Vector2(float(b), walked)
	return Vector2(-1.0, INF)


func _door_near(q: Vector2, t: float, r: float) -> int:
	var k: = Vector2i(floori(q.x / 2.0), floori(q.y / 2.0))
	var best: = -1
	var gap: = r
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			for b: int in _door_grid.get(Vector2i(k.x + dx, k.y + dz), []):
				if not _live(b, t):
					continue
				var d: = Vector2(_b_door[b].x - q.x, _b_door[b].z - q.y).length()
				if d < gap:
					gap = d
					best = b
	return best


func _at_door(r: Rat, t: float) -> bool:
	var here: = pos_at(r, t)
	var door: = _b_door[r.burrow]
	return Vector2(here.x - door.x, here.z - door.z).length() < 0.32




func _go_in(r: Rat, t: float) -> void :
	var here: = pos_at(r, t)
	var hole: = _b_hole[r.burrow]
	var flat: = Vector3(hole.x - here.x, 0.0, hole.z - here.z)
	var inside: = hole + flat.normalized() * 0.1
	var dir: = Vector3(inside.x - here.x, 0.0, inside.z - here.z)
	r.state = IN
	r.bout = 0.0
	r.food = Vector3.INF
	r.calm_at = maxf(r.calm_at, t + _rng.randf_range(IN_FOR.x, IN_FOR.y))
	_set_leg(r, here, _yaw_of(dir), t, dir.length() / 1.1 + 0.05, dir.length(), 
		inside.y - here.y, MOVE, EASE_IN)


func _nearest_burrow(p: Vector3) -> int:
	var best: = -1
	var gap: = 12.0
	var t: = now()
	for b in _b_hole.size():
		if not _live(b, t):
			continue
		var d: = Vector2(_b_door[b].x - p.x, _b_door[b].z - p.z).length()
		if d < gap:
			gap = d
			best = b
	return best








func _scan(t: float) -> void :
	_threats.clear()
	_food.clear()
	var lo: = Vector2.INF
	var hi: = - Vector2.INF
	for r in rats:
		if r.burrow < 0:
			continue
		var p: = pos_at(r, t) if r.state != IN else _b_door[r.burrow]
		lo = lo.min(Vector2(p.x, p.z))
		hi = hi.max(Vector2(p.x, p.z))
	if lo == Vector2.INF or game == null:
		_last_pos.clear()
		return
	lo -= Vector2.ONE * (HULL_NEAR + FOOD_R)
	hi += Vector2.ONE * (HULL_NEAR + FOOD_R)
	var seen: = {}
	for s: Soldier in game.soldiers:
		if s == null or not is_instance_valid(s) or not s.visible or s.below:
			continue
		var p: = s.global_position
		if p.x < lo.x or p.z < lo.y or p.x > hi.x or p.z > hi.y:
			continue
		if s.dead:

			if runs.sdf(p.x, p.z) < -0.15:
				_food.append(Vector3(p.x, - TrenchRuns.DEPTH, p.z))
			continue
		var id: = s.get_instance_id()
		var was: Vector3 = _last_pos.get(id, p)
		seen[id] = p
		var moving: = Vector2(p.x - was.x, p.z - was.z).length() / SCAN_EVERY > MAN_MOVING_SPEED
		_threats.append(Vector4(p.x, p.z, MAN_MOVING if moving else MAN_STILL, 0.0))
	_last_pos = seen
	for v: Vehicle in game.vehicles:
		if v == null or not is_instance_valid(v) or not v.visible:
			continue
		var p: = v.global_position
		if p.x < lo.x or p.z < lo.y or p.x > hi.x or p.z > hi.y:
			continue
		_threats.append(Vector4(p.x, p.z, HULL_NEAR, 1.0))
	if _threats.is_empty():
		return
	for r in rats:
		if r.state == IN or r.state == FLEE or r.burrow < 0:
			continue
		var p: = pos_at(r, t)
		for th in _threats:
			if Vector2(th.x - p.x, th.y - p.z).length() < th.z:
				_frighten(r, t, Vector3(th.x, 0.0, th.y), 1.6 if th.w > 0.5 else 0.6)
				break





func _frighten(r: Rat, t: float, from: Vector3, loud: float) -> void :
	if r.state == IN or r.burrow < 0:
		return
	var here: = pos_at(r, t)
	scares += 1
	r.calm_at = maxf(r.calm_at, t + (QUIET_BASE + QUIET_PER * loud) * _rng.randf_range(0.7, 1.3))
	r.food = Vector3.INF
	var p: = Vector2(here.x, here.z)
	var tg: = _tangent(p, 1)
	var thing_side: = 1 if tg.dot(from - here) >= 0.0 else -1
	r.state = FLEE
	r.pace = _rng.randf_range(SPRINT.x, SPRINT.y)


	r.fresh = true
	r.threat = from
	r.side = - thing_side
	r.bout = 0.0
	_set_leg(r, here, r.yaw, t, _rng.randf_range(0.04, 0.16), 0.0, 0.0, FREEZE, 0)
	r.owed = false




func _blocked(p: Vector3, side: int) -> bool:
	var tg: = _tangent(Vector2(p.x, p.z), side)
	for th in _threats:
		var to: = Vector3(th.x - p.x, 0.0, th.y - p.z)
		if to.length() < th.z + 2.0 and to.dot(tg) > 0.0:
			return true
	return false


func _danger_at(p: Vector3, extra: float) -> bool:
	for th in _threats:
		if Vector2(th.x - p.x, th.y - p.z).length() < th.z + extra:
			return true
	return false


func _food_near(p: Vector3) -> Vector3:
	var best: = Vector3.INF
	var gap: = FOOD_R
	for f in _food:
		var d: = Vector2(f.x - p.x, f.z - p.z).length()
		if d < gap:
			gap = d
			best = f
	return best






func heard(at: Vector3, loud: float) -> void :
	if loud < HEAR_MIN or rats.is_empty():
		return
	var reach: = HEAR_BASE + HEAR_PER * loud
	if loud < 1.4:
		var ck: = Vector2i(floori(at.x / SOUND_CELL), floori(at.z / SOUND_CELL))
		var ms: = SimClock.ms()
		if ms - int(_sound_seen.get(ck, -100000)) < SOUND_DEAD_MS:
			return
		if _sound_seen.size() > 256:
			_sound_seen.clear()
		_sound_seen[ck] = ms
	heard_n += 1
	var t: = now()
	for r in rats:
		if r.burrow < 0:
			continue
		var p: = _b_hole[r.burrow] if r.state == IN else pos_at(r, t)
		var d: = Vector2(p.x - at.x, p.z - at.z).length()
		if d > reach:
			continue
		var quiet: = (QUIET_BASE + QUIET_PER * loud) * (1.0 - 0.5 * d / reach)\
		* _rng.randf_range(0.75, 1.3)
		r.calm_at = maxf(r.calm_at, t + quiet)
		if r.state == OUT or r.state == HOME:
			_frighten(r, t, at, loud)





func _upload() -> void :
	_dirty = false
	uploads += 1
	var n: = rats.size()
	for i in n:
		var r: = rats[i]
		var o: = i * 20
		var c: = cos(r.yaw) * r.size
		var s: = sin(r.yaw) * r.size


		_buf[o] = c
		_buf[o + 1] = 0.0
		_buf[o + 2] = s
		_buf[o + 3] = r.p0.x
		_buf[o + 4] = 0.0
		_buf[o + 5] = r.size
		_buf[o + 6] = 0.0
		_buf[o + 7] = r.p0.y
		_buf[o + 8] = - s
		_buf[o + 9] = 0.0
		_buf[o + 10] = c
		_buf[o + 11] = r.p0.z
		_buf[o + 12] = r.turn
		_buf[o + 13] = r.rise
		_buf[o + 14] = r.phase
		_buf[o + 15] = 1.0
		_buf[o + 16] = r.t0
		_buf[o + 17] = r.dur
		_buf[o + 18] = r.dist
		_buf[o + 19] = float(r.act * 4 + r.ease) + r.seed
	_mm.buffer = _buf
	_mm.visible_instance_count = n



func out_count() -> int:
	var k: = 0
	for r in rats:
		if r.state != IN:
			k += 1
	return k


func burrow_count() -> int:
	var k: = 0
	for b in _b_alive.size():
		if _b_alive[b] == 1:
			k += 1
	return k


func summary() -> String:
	return "burrows=%d rats=%d out=%d plans=%d us/plan=%.1f scares=%d heard=%d uploads=%d" % [
		burrow_count(), rats.size(), out_count(), plans, 
		float(plan_us) / maxf(float(plans), 1.0), scares, heard_n, uploads]


static func _hash2(a: int, b: int) -> float:
	var h: = (a * 73856093) ^ (b * 19349663)
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 16777215) / float(16777216)








static func rat_mesh() -> ArrayMesh:
	if _rat_mesh != null:
		return _rat_mesh
	var v: = PackedVector3Array()
	var nm: = PackedVector3Array()
	var uv: = PackedVector2Array()
	var uv2: = PackedVector2Array()
	var idx: = PackedInt32Array()

	var body: = [
		[0.118, 0.003, 0.003, 0.029], 
		[0.11, 0.008, 0.0075, 0.031], 
		[0.096, 0.0128, 0.0118, 0.0345], 
		[0.08, 0.0172, 0.0152, 0.039], 
		[0.064, 0.0205, 0.0182, 0.043], 
		[0.048, 0.0222, 0.02, 0.045], 
		[0.032, 0.0238, 0.0222, 0.046], 
		[0.014, 0.029, 0.027, 0.047], 
		[-0.008, 0.0345, 0.032, 0.049], 
		[-0.034, 0.0395, 0.0372, 0.0505], 
		[-0.06, 0.0425, 0.04, 0.051], 
		[-0.082, 0.04, 0.037, 0.048], 
		[-0.098, 0.033, 0.03, 0.044], 
		[-0.108, 0.022, 0.02, 0.0395], 
		[-0.114, 0.009, 0.009, 0.035], 
	]
	var seg: = 12
	var z_nose: = 0.118
	var z_root: = -0.114
	var rows: Array[PackedInt32Array] = []
	for ring: Array in body:
		var z: float = ring[0]
		var w: float = ring[1]
		var h: float = ring[2]
		var cy: float = ring[3]
		var along: = (z_nose - z) / (z_nose - z_root)
		var row: = PackedInt32Array()
		for j in seg:
			var a: = TAU * float(j) / float(seg)
			var sx: = cos(a)
			var sy: = sin(a)

			var yy: = sy * (0.86 if sy < 0.0 else 1.0)
			row.append(v.size())
			v.append(Vector3(sx * w, cy + yy * h, z))
			nm.append(Vector3(sx / maxf(w, 0.001), yy / maxf(h, 0.001), 0.0).normalized())
			uv.append(Vector2(along, 0.0))
			uv2.append(Vector2.ZERO)
		rows.append(row)
	for i in rows.size() - 1:
		_band(idx, rows[i], rows[i + 1], seg)
	var tip: = v.size()
	v.append(Vector3(0.0, 0.029, 0.1205))
	nm.append(Vector3(0.0, 0.0, 1.0))
	uv.append(Vector2(0.0, 0.0))
	uv2.append(Vector2.ZERO)
	_cap(idx, rows[0], tip, seg)

	var tail_seg: = 6
	var tail_len: = 0.205
	var trows: Array[PackedInt32Array] = []
	var steps: = 14
	for k in steps + 1:
		var f: = float(k) / float(steps)
		var z: = z_root + 0.002 - f * tail_len
		var r: = lerpf(0.006, 0.0011, pow(f, 0.85))
		var cy: = lerpf(0.034, 0.0045, smoothstep(0.0, 0.32, f))
		var row: = PackedInt32Array()
		for j in tail_seg:
			var a: = TAU * float(j) / float(tail_seg)
			row.append(v.size())
			v.append(Vector3(cos(a) * r, cy + sin(a) * r, z))
			nm.append(Vector3(cos(a), sin(a), 0.0))
			uv.append(Vector2(1.0 + f, 1.0))
			uv2.append(Vector2.ZERO)
		trows.append(row)
	for i in trows.size() - 1:
		_band(idx, trows[i], trows[i + 1], tail_seg)
	var ttip: = v.size()
	v.append(Vector3(0.0, 0.0045, z_root + 0.002 - tail_len - 0.004))
	nm.append(Vector3(0.0, 0.0, -1.0))
	uv.append(Vector2(2.0, 1.0))
	uv2.append(Vector2.ZERO)
	_cap(idx, trows[trows.size() - 1], ttip, tail_seg)

	for side: float in [1.0, -1.0]:
		var c: = Vector3(0.015 * side, 0.061, 0.052)
		var fwd: = Vector3(0.55 * side, 0.15, 0.82).normalized()
		var ax: = Vector3.UP.cross(fwd).normalized()
		var ay: = fwd.cross(ax).normalized()
		var centre: = v.size()
		v.append(c - fwd * 0.0025)
		nm.append(fwd)
		uv.append(Vector2(0.2, 2.0))
		uv2.append(Vector2.ZERO)
		var ring: = PackedInt32Array()
		for j in 10:
			var a: = TAU * float(j) / 10.0
			var rr: = 0.0105 * (1.0 + 0.12 * sin(a))
			var p: = c + ax * cos(a) * rr * 0.9 + ay * sin(a) * rr\
			- Vector3(0.0, 0.004, 0.0) * maxf( - sin(a), 0.0)
			ring.append(v.size())
			v.append(p)
			nm.append((fwd + (p - c).normalized() * 0.35).normalized())
			uv.append(Vector2(0.2, 2.0))
			uv2.append(Vector2.ZERO)
		for j in 10:
			idx.append_array(PackedInt32Array([centre, ring[j], ring[(j + 1) % 10]]))


	var hips: = [Vector3(0.017, 0.028, 0.012), Vector3(-0.017, 0.028, 0.012), 
		Vector3(0.024, 0.032, -0.07), Vector3(-0.024, 0.032, -0.07)]
	for leg in 4:
		var hip: Vector3 = hips[leg]
		var hind: = leg >= 2
		var sx: = 1.0 if leg % 2 == 0 else -1.0
		var ankle: = hip + Vector3(0.006 * sx, - hip.y + 0.006, -0.004 if hind else 0.006)
		var r0: = 0.0075 if hind else 0.0055
		var r1: = 0.003 if hind else 0.0025
		var lrows: Array[PackedInt32Array] = []
		for k in 3:
			var f: = float(k) / 2.0
			var c: = hip.lerp(ankle, f)
			var r: = lerpf(r0, r1, f)
			var row: = PackedInt32Array()
			for j in 5:
				var a: = TAU * float(j) / 5.0
				row.append(v.size())
				v.append(c + Vector3(cos(a) * r, 0.0, sin(a) * r))
				nm.append(Vector3(cos(a), 0.0, sin(a)))
				uv.append(Vector2(0.5, 3.0))
				uv2.append(Vector2(float(leg), f))
			lrows.append(row)
		for i in 2:
			_band(idx, lrows[i], lrows[i + 1], 5)
		var heel: = ankle + Vector3(0.0, -0.004, -0.01 if hind else -0.002)
		var toe: = ankle + Vector3(0.002 * sx, -0.005, 0.026 if hind else 0.012)
		var fw: = 0.0055 if hind else 0.005
		var q0: = v.size()
		for p: Vector3 in [heel + Vector3(fw * 0.6, 0.0, 0.0), heel - Vector3(fw * 0.6, 0.0, 0.0), 
				toe - Vector3(fw, 0.0, 0.0), toe + Vector3(fw, 0.0, 0.0)]:
			v.append(p + Vector3(0.0, 0.0012, 0.0))
			nm.append(Vector3.UP)
			uv.append(Vector2(0.5, 4.0))
			uv2.append(Vector2(float(leg), 1.0))
		idx.append_array(PackedInt32Array([q0, q0 + 1, q0 + 2, q0, q0 + 2, q0 + 3]))
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nm
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_INDEX] = idx
	_rat_mesh = ArrayMesh.new()
	_rat_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return _rat_mesh


static func _band(idx: PackedInt32Array, a: PackedInt32Array, b: PackedInt32Array, n: int) -> void :
	for j in n:
		var j2: = (j + 1) % n
		idx.append_array(PackedInt32Array([a[j], b[j], b[j2], a[j], b[j2], a[j2]]))


static func _cap(idx: PackedInt32Array, ring: PackedInt32Array, tip: int, n: int) -> void :
	for j in n:
		idx.append_array(PackedInt32Array([tip, ring[(j + 1) % n], ring[j]]))





static func hole_mesh() -> ArrayMesh:
	if _hole_mesh != null:
		return _hole_mesh
	var v: = PackedVector3Array()
	var nm: = PackedVector3Array()
	var uv: = PackedVector2Array()
	var idx: = PackedInt32Array()
	v.append(Vector3(0.0, -0.002, -0.012))
	nm.append(Vector3(0.0, 0.0, 1.0))
	uv.append(Vector2(0.0, 5.0))
	var n: = 14
	for ring_i in 2:
		var f: = 0.55 if ring_i == 0 else 1.0
		for j in n:
			var a: = TAU * float(j) / float(n)
			var rag: = 1.0 + 0.16 * sin(a * 3.0 + 1.3) + 0.08 * sin(a * 5.0)
			v.append(Vector3(cos(a) * 0.034 * rag * f, sin(a) * 0.026 * rag * f - 0.002, 
				-0.008 * (1.0 - f)))
			nm.append(Vector3(0.0, 0.0, 1.0))
			uv.append(Vector2(f, 5.0))
	for j in n:
		var j2: = (j + 1) % n
		idx.append_array(PackedInt32Array([0, 1 + j, 1 + j2, 
			1 + j, 1 + n + j, 1 + n + j2, 1 + j, 1 + n + j2, 1 + j2]))
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nm
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = idx
	_hole_mesh = ArrayMesh.new()
	_hole_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return _hole_mesh











var _stage: = ""
var _stage_at: = Vector3.INF
var _stage_t: = 0.0
var _stage_every: = 7.0
var _stage_zoom: = 7.5
var _staged: = false


func _stage_args() -> void :
	for a in UserArgs.args:
		if a == "--rattest" or a.begins_with("--rattest="):
			_stage = a.get_slice("=", 1) if a.contains("=") else "walk"
	if _stage == "":
		set_process(false)
		return
	for a in UserArgs.args:
		if a.begins_with("--ratzoom="):
			_stage_zoom = float(a.get_slice("=", 1))
		elif a.begins_with("--ratevery="):
			_stage_every = float(a.get_slice("=", 1))
		elif a.begins_with("--at="):
			var xz: = a.get_slice("=", 1).split(",")
			if xz.size() >= 2:
				_stage_at = Vector3(float(xz[0]), 0.0, float(xz[1]))
	set_process(true)


func _process(delta: float) -> void :
	if TreeBlast.clock_pin < 0.0:
		TreeBlast.clock_pin = Time.get_ticks_msec() * 0.001
	TreeBlast.clock_pin += delta
	RenderingServer.global_shader_parameter_set(&"veh_clock", TreeBlast.clock_pin)
	if not _staged:
		_staged = _stage_frame()
		return
	_stage_t -= delta
	if _stage_t > 0.0 or (_stage != "scare" and _stage != "blast"):
		return
	_stage_t = _stage_every
	var off: = Vector3(_rng.randf_range(-3.0, 3.0), 0.0, _rng.randf_range(-3.0, 3.0))
	if _stage == "blast":
		off = off.normalized() * 12.0
	heard(_stage_at + off, 0.75 if _stage == "scare" else 2.0)
	print("[rats] staged %s at (%.1f, %.1f): %s" % [_stage, _stage_at.x + off.x, 
		_stage_at.z + off.z, summary()])




func _stage_frame() -> bool:
	if game == null or _b_hole.is_empty():
		return false
	var look: = _stage_at if _stage_at != Vector3.INF else _focus()
	var best: = -1
	var gap: = INF
	for b in _b_hole.size():
		if _b_alive[b] == 0:
			continue
		var d: = Vector2(_b_door[b].x - look.x, _b_door[b].z - look.z).length()
		if not _wall_seen(Vector2(_b_door[b].x, _b_door[b].z)):
			d += 25.0


		var ar = game.get("arena")
		if ar != null and ar.growth != null and not ar.growth.trees_near(_b_door[b], 7.0).is_empty():
			d += 60.0
		if d < gap:
			gap = d
			best = b
	if best < 0:
		return false
	var door: = _b_door[best]
	_stage_at = Vector3(door.x, 0.0, door.z)
	var t: = now()
	for b in _b_ready.size():
		_b_ready[b] = minf(_b_ready[b], t)
	_upload_holes()
	if game.has_method(&"look_at_ground"):
		game.look_at_ground(_stage_at)
	game.set("_zoom_to", _stage_zoom)
	game.set("_cam_zoom", _stage_zoom)
	if game.has_method(&"_apply_camera"):
		game.call(&"_apply_camera")

	for r in rats:
		if r.state == IN:
			r.burrow = -1
	_first_fill = true
	_rehome(t)
	_first_fill = false
	_stage_t = 4.0
	print("[rats] staged on the hole at (%.1f, %.1f): %s" % [door.x, door.z, summary()])
	return true
