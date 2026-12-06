class_name TrenchDropTake
extends RefCounted
















































const FILE: = "res://Assets/trench_takes/trench_drop.fbx"

const RAW: = "res://_source/anims/actorcore_droph/Motion/parkour-droph.fbx"
const BAKED: = "res://Assets/trench_takes/trench_drop.res"
const ROOT_BONE: = "Root"

const FIRST: = 1.0 / 60.0

const RATE: = 60.0

const T_START: = 0.15
const T_END: = 1.85

const RAMP_IN: = 0.14
const RAMP_OUT: = 0.26

const OFF_DROP: = 0.04

const LAND_RISE: = 0.025

const JUNCTION_SPAN: = 0.12



const GATE_SLACK: = 0.03



const ARRIVE_MAX: = 4.48 * RAMP_IN * 0.5 + 0.1

const GATE_STUCK: = 30


const REACH_AHEAD: = 0.66
const ROOM_MIN: = 0.14
const ROOM_SCAN: = 2.5


const KEEP_REF: = "walking_gun"


static var enabled: = not UserArgs.args.has("--nodroptake")

static var _built: = false
static var _anim: Animation = null
static var _len: = 0.0

static var _bones: = PackedStringArray()
static var _hips_track: = -1
static var _hips_i: = -1


static var _travel: = PackedFloat32Array()
static var _ground: = PackedFloat32Array()

static var _edge: = 0.47

static var _off_u: = 0.33
static var _contact_u: = 0.58
static var _junction_u: = 0.6

static var _end_crouch: = 0.38
static var _summary: = "no trench drop take"



static func ready() -> bool:
	if _built:
		return _anim != null
	_built = true
	if not enabled:
		_summary = "trench drop take off (asked for with --droptake while being built)"
		return false
	if not ResourceLoader.exists(BAKED):
		_summary = "trench drop take not baked (tools/bake_trench_drop.gd)"
		return false
	var lib: = load(BAKED) as AnimationLibrary
	if lib == null or not lib.has_animation(&"drop"):
		_summary = "trench drop take: %s would not load" % BAKED
		return false
	_bones = lib.get_meta(&"bones", PackedStringArray())
	_travel = lib.get_meta(&"travel", PackedFloat32Array())
	_ground = lib.get_meta(&"ground", PackedFloat32Array())
	if _bones.is_empty() or _travel.size() < 2 or _ground.size() != _travel.size():
		_summary = "trench drop take: %s has no curves" % BAKED
		return false
	_edge = float(lib.get_meta(&"edge", _edge))
	_off_u = float(lib.get_meta(&"off_u", _off_u))
	_contact_u = float(lib.get_meta(&"contact_u", _contact_u))
	_junction_u = float(lib.get_meta(&"junction_u", _junction_u))
	_end_crouch = float(lib.get_meta(&"end_crouch", _end_crouch))
	_hips_i = _bones.find("Hips")
	_anim = lib.get_animation(&"drop")
	_len = _anim.length
	_hips_track = _bones.size() if _anim.get_track_count() > _bones.size() else -1
	_summary = "trench drop take: %.2f s, %d bones, the edge %.2f m ahead, off at %.0f%%, landed at %.0f%%" % [
		_len, _bones.size(), _edge, 100.0 * _off_u, 100.0 * _contact_u]
	return true



static func on() -> bool:
	if _built:
		return enabled and _anim != null
	return ready()


static func summary() -> String:
	ready()
	return _summary


static func length() -> float:
	return _len


static func edge() -> float:
	return _edge


static func _smooth(x: float) -> float:
	var c: = clampf(x, 0.0, 1.0)
	return c * c * (3.0 - 2.0 * c)


static func _read(curve: PackedFloat32Array, u: float) -> float:
	var n: = curve.size()
	if n == 0:
		return 0.0
	var x: = clampf(u, 0.0, 1.0) * float(n - 1)
	var i: = mini(int(x), n - 2)
	if i < 0:
		return curve[0]
	return lerpf(curve[i], curve[i + 1], x - float(i))



static func weight(u: float) -> float:
	if _len <= 0.0:
		return 0.0
	var x: = clampf(u, 0.0, 1.0) * _len
	var w: = minf(clampf(x / RAMP_IN, 0.0, 1.0), clampf((_len - x) / RAMP_OUT, 0.0, 1.0))
	return w * w * (3.0 - 2.0 * w)




static func land_crouch(u: float) -> float:
	var x: = clampf(u, 0.0, 1.0) * _len
	return _end_crouch * _smooth((x - (_len - RAMP_OUT - 0.12)) / 0.12)





static func lift_w(u: float) -> float:
	var a: = _smooth((_off_u - u) / 0.06)
	var b: = _smooth((u - _junction_u) / 0.06)
	return maxf(a, b)










static func path_point(from: Vector3, to: Vector3, crest: Vector3, dir: Vector3, u: float) -> Vector3:
	var f: = Vector2(dir.x, dir.z)
	if f.length_squared() < 1e-08:
		f = Vector2(0.0, 1.0)
	f = f.normalized()
	var side: = Vector2( - f.y, f.x)
	var d0: = Vector2(crest.x - from.x, crest.z - from.z).dot(f)
	var lead: = d0 - _edge
	var ease: = clampf(lead, -0.1, ARRIVE_MAX)
	var x: = clampf(u * _len / RAMP_IN, 0.0, 1.0)
	var arrive: = ease * (1.0 - (1.0 - x) * (1.0 - x)) + (lead - ease) * _smooth(u / maxf(_off_u, 0.01))
	var end_along: = _read(_travel, 1.0) + lead
	var rel: = Vector2(to.x - from.x, to.z - from.z)
	var air: = _smooth((u - _off_u) / maxf(_junction_u - _off_u, 0.01))
	var along: = _read(_travel, u) + arrive + (rel.dot(f) - end_along) * air
	var across: = rel.dot(side) * air
	var p: = Vector2(from.x, from.z) + f * along + side * across
	return Vector3(p.x, lerpf(from.y, to.y, _read(_ground, u)), p.y)




static func end_from(p: Vector3, crest: Vector3, dir: Vector3, inside_y: float) -> Vector3:
	var f: = Vector2(dir.x, dir.z)
	if f.length_squared() < 1e-08:
		return Vector3(p.x, inside_y, p.z)
	f = f.normalized()
	var d0: = Vector2(crest.x - p.x, crest.z - p.z).dot(f)
	var q: = Vector2(p.x, p.z) + f * (d0 - _edge + _read(_travel, 1.0))
	return Vector3(q.x, inside_y, q.y)








static func wait(s: Soldier, crossing: Dictionary) -> bool:
	if not on():
		return false
	var crest: Vector3 = crossing.get("crest", Vector3.INF)
	var dir: Vector3 = crossing.get("direction", Vector3.ZERO)
	var inside: Vector3 = crossing.get("inside", Vector3.INF)
	if not crest.is_finite() or not inside.is_finite() or Vector2(dir.x, dir.z).length_squared() < 1e-08:
		return false
	var p: = s.global_position
	var f: = Vector2(dir.x, dir.z).normalized()
	var d0: = Vector2(crest.x - p.x, crest.z - p.z).dot(f)
	var frame: = int(Engine.get_physics_frames())
	if frame - s.drop_wait_frame > 2:
		s.drop_wait_since = frame
		s.drop_wait_best = d0
	s.drop_wait_frame = frame
	if d0 < s.drop_wait_best - 0.02:
		s.drop_wait_best = d0
		s.drop_wait_since = frame
	var pace: = Vector2(s._planar_velocity.x, s._planar_velocity.z).length()
	if d0 > _edge + pace * RAMP_IN * 0.5 + GATE_SLACK and frame - s.drop_wait_since < GATE_STUCK:
		return true
	s.drop_wait_frame = -1000
	if s.game == null or s.game.trench == null:
		return false

	var room: = ROOM_SCAN
	var k: = 1
	while float(k) * 0.05 < ROOM_SCAN:
		var q: = Vector2(p.x, p.z) + f * (d0 + float(k) * 0.05)
		if not s.game.trench.contains_point(Vector3(q.x, 0.0, q.y)):
			room = float(k) * 0.05 - 0.025
			break
		k += 1
	var land: = minf(_read(_travel, 1.0) - _edge, room - REACH_AHEAD)
	if land >= ROOM_MIN:
		var e2: = Vector2(p.x, p.z) + f * (d0 + land)
		crossing["inside"] = Vector3(e2.x, inside.y, e2.y)
	return false





static func bone_map(skel: Skeleton3D) -> PackedInt32Array:
	var m: = PackedInt32Array()
	m.resize(_bones.size())
	for i in _bones.size():
		m[i] = skel.find_bone(_bones[i])
	return m




static func apply(skel: Skeleton3D, u: float, w: float, map: PackedInt32Array) -> void :
	if _anim == null or w <= 0.002:
		return
	var t: = clampf(u, 0.0, 1.0) * _len
	var n: = mini(map.size(), _bones.size())
	for i in n:
		var bone: int = map[i]
		if bone < 0:
			continue
		var q: Quaternion = _anim.rotation_track_interpolate(i, t)
		if w >= 0.998:
			skel.set_bone_pose_rotation(bone, q.normalized())
		else:
			skel.set_bone_pose_rotation(bone, skel.get_bone_pose_rotation(bone).slerp(q.normalized(), w))
	if _hips_track >= 0 and _hips_i >= 0 and _hips_i < n:
		var hb: int = map[_hips_i]
		if hb >= 0:
			var v: Vector3 = _anim.position_track_interpolate(_hips_track, t)
			skel.set_bone_pose_position(hb, skel.get_bone_pose_position(hb).lerp(v, w))



static func pose(p: SoldierPose, skel: Skeleton3D, w: float) -> void :
	if p.drop_map.size() != _bones.size():
		p.drop_map = bone_map(skel)
	apply(skel, p.trench_phase, w, p.drop_map)




static func _performance(lib: AnimationLibrary) -> StringName:
	var best: = &""
	var most: = -1
	for nm in lib.get_animation_list():
		var a: = lib.get_animation(nm)
		var keys: = 0
		for tr in a.get_track_count():
			keys += a.track_get_key_count(tr)
		if keys > most:
			most = keys
			best = nm
	return best



static func _track_of(glob: Array, bone: int) -> PackedVector3Array:
	var out: = PackedVector3Array()
	out.resize(glob.size())
	for k in glob.size():
		var g: Array[Transform3D] = glob[k]
		out[k] = g[bone].origin if bone >= 0 else Vector3.ZERO
	return out


static func _lerp_at(ts: PackedFloat32Array, vals: PackedFloat32Array, t: float) -> float:
	var n: = ts.size()
	if t <= ts[0]:
		return vals[0]
	if t >= ts[n - 1]:
		return vals[n - 1]
	var step: = ts[1] - ts[0]
	var x: = (t - ts[0]) / step
	var i: = mini(int(x), n - 2)
	return lerpf(vals[i], vals[i + 1], x - float(i))


static func _mean(ts: PackedFloat32Array, vals: PackedFloat32Array, a: float, b: float) -> float:
	var sum: = 0.0
	var cnt: = 0
	for k in ts.size():
		if ts[k] >= a and ts[k] <= b:
			sum += vals[k]
			cnt += 1
	return sum / float(maxi(cnt, 1))


static func _hermite(p0: float, v0: float, p1: float, v1: float, span: float, x: float) -> float:
	var u: = clampf(x / span, 0.0, 1.0)
	var u2: = u * u
	var u3: = u2 * u
	return (2.0 * u3 - 3.0 * u2 + 1.0) * p0 + (u3 - 2.0 * u2 + u) * span * v0\
	+ (-2.0 * u3 + 3.0 * u2) * p1 + (u3 - u2) * span * v1




static func bake_library(keep: Dictionary, report: = true) -> AnimationLibrary:
	var src_lib: = load(FILE) as AnimationLibrary
	if src_lib == null:
		push_error("trench drop: cannot load " + FILE)
		return null
	var take: = _performance(src_lib)
	var anim: = FluidTake.with_root(src_lib.get_animation(take), ROOT_BONE)
	var rig: = FluidTake.Rig.shared()
	if rig == null:
		return null
	var tracks: = rig.tracks_of(anim)
	var rot: Dictionary = tracks.rot
	var pos: Dictionary = tracks.pos
	var b_hips: = int(rig.bones.get("Hips", -1))
	var b_lt: = int(rig.bones.get("LeftToes", -1))
	var b_rt: = int(rig.bones.get("RightToes", -1))
	if b_hips < 0 or b_lt < 0 or b_rt < 0 or not pos.has("Hips"):
		push_error("trench drop: the rig or the take has no pelvis/toes")
		return null

	var b_ltip: = b_lt
	var b_rtip: = b_rt
	for i in rig.names.size():
		if rig.parent[i] == b_lt:
			b_ltip = i
		elif rig.parent[i] == b_rt:
			b_rtip = i
	var ms: = Soldier.MODEL_SCALE
	var g: = 9.81 / ms
	var depth: = TrenchNet.DEPTH / ms


	var step: = 1.0 / 240.0
	var ts: = PackedFloat32Array()
	var glob: Array = []
	var t: = FIRST
	while t <= anim.length + 1e-05:
		ts.append(t)
		glob.append(rig.pose(anim, tracks, t))
		t += step
	var hips: = _track_of(glob, b_hips)
	var lt: = _track_of(glob, b_lt)
	var rt: = _track_of(glob, b_rt)
	var ltip: = _track_of(glob, b_ltip)
	var rtip: = _track_of(glob, b_rtip)
	var n: = ts.size()
	var hy: = PackedFloat32Array()
	var hz: = PackedFloat32Array()
	var hx: = PackedFloat32Array()
	var lty: = PackedFloat32Array()
	var rty: = PackedFloat32Array()
	for k in n:
		hy.append(hips[k].y)
		hz.append(hips[k].z)
		hx.append(hips[k].x)
		lty.append(lt[k].y)
		rty.append(rt[k].y)
	var lt_ledge: = _mean(ts, lty, FIRST + 0.02, 0.25)
	var rt_ledge: = _mean(ts, rty, FIRST + 0.02, 0.25)
	var lt_ground: = _mean(ts, lty, anim.length - 0.2, anim.length)
	var rt_ground: = _mean(ts, rty, anim.length - 0.2, anim.length)
	var ledge: = 0.5 * ((lt_ledge - lt_ground) + (rt_ledge - rt_ground))


	var k_off: = -1
	for k in n:
		if ts[k] > 0.4 and lty[k] < lt_ledge - OFF_DROP and rty[k] < rt_ledge - OFF_DROP:
			k_off = k
			break
	if k_off < 0:
		push_error("trench drop: never leaves the ledge")
		return null
	var t_off: = ts[k_off]
	var edge_z: = ltip[k_off].z if lt[k_off].z < rt[k_off].z else rtip[k_off].z
	var k_land: = -1
	for k in range(k_off, n):
		if ts[k] > t_off + 0.2 and minf(lty[k] - lt_ground, rty[k] - rt_ground) < LAND_RISE:
			k_land = k
			break
	if k_land < 0:
		push_error("trench drop: never lands")
		return null
	var t_land: = ts[k_land]
	var hv: = func(tt: float) -> float:
		return (_lerp_at(ts, hy, tt + step) - _lerp_at(ts, hy, tt - step)) / (2.0 * step)

	var y0: = _lerp_at(ts, hy, t_off) - ledge
	var v0: float = hv.call(t_off)
	var best: = INF
	var tj: = t_land
	var air: = 0.3
	var tt: = t_land
	while tt <= t_land + JUNCTION_SPAN:
		var y1: = _lerp_at(ts, hy, tt) - depth
		var v1: float = hv.call(tt)
		var sp: = 0.12
		while sp <= 0.8:
			if tt - t_off - sp > 0.02:
				var a0: = (6.0 * (y1 - y0) - (4.0 * v0 + 2.0 * v1) * sp) / (sp * sp)
				var a1: = (-6.0 * (y1 - y0) + (2.0 * v0 + 4.0 * v1) * sp) / (sp * sp)
				var cost: = maxf(absf(a0 + g), absf(a1 + g))
				if cost < best:
					best = cost
					tj = tt
					air = sp
			sp += step
		tt += step
	var cut: = tj - t_off - air
	var y1j: = _lerp_at(ts, hy, tj) - depth
	var v1j: float = hv.call(tj)
	if T_END <= tj + 0.05 or T_START >= t_off - 0.1:
		push_error("trench drop: the window %.2f-%.2f does not hold the fall %.2f-%.2f" % [T_START, T_END, t_off, tj])
		return null
	var s_off: = t_off - T_START
	var s_j: = s_off + air
	var s_len: = (T_END - T_START) - cut
	var s_mid: = s_off + air * 0.5
	var dz: = _lerp_at(ts, hz, T_START + s_mid + cut) - _lerp_at(ts, hz, T_START + s_mid)
	var dx: = _lerp_at(ts, hx, T_START + s_mid + cut) - _lerp_at(ts, hx, T_START + s_mid)
	var z0: = _lerp_at(ts, hz, T_START)
	var x0: = _lerp_at(ts, hx, T_START)
	var hips_rest: Vector3 = rig.rest[b_hips].origin


	var out: = Animation.new()
	out.length = s_len
	out.loop_mode = Animation.LOOP_NONE
	out.step = 1.0 / RATE
	var bones: = PackedStringArray()
	var src_tr: = PackedInt32Array()
	for nm in rig.names:
		if rot.has(nm) and (keep.is_empty() or keep.has(nm)):
			bones.append(nm)
			src_tr.append(int(rot[nm]))
	for i in bones.size():
		var tr: = out.add_track(Animation.TYPE_ROTATION_3D)
		out.track_set_path(tr, anim.track_get_path(src_tr[i]))
	var hp: = out.add_track(Animation.TYPE_POSITION_3D)
	out.track_set_path(hp, anim.track_get_path(int(pos["Hips"])))
	var keys: = int(ceil(s_len * RATE)) + 1
	var travel: = PackedFloat32Array()
	var ground: = PackedFloat32Array()
	var timeline: = []
	for k in keys:
		var s: = minf(float(k) / RATE, s_len)
		var ta: = T_START + s
		var tb: = ta + cut
		var w: = 0.0
		var mode: = 0
		if s >= s_j:
			mode = 2
			w = 1.0
		elif s > s_off:
			mode = 1
			w = _smooth((s - s_off) / air)
		for i in bones.size():
			var q: Quaternion
			if mode == 0:
				q = anim.rotation_track_interpolate(src_tr[i], ta)
			elif mode == 2:
				q = anim.rotation_track_interpolate(src_tr[i], tb)
			else:
				var qa: = anim.rotation_track_interpolate(src_tr[i], ta).normalized()
				var qb: = anim.rotation_track_interpolate(src_tr[i], tb).normalized()
				q = qa.slerp(qb, w)


			q = FluidTake.fix_foot(bones[i], q, FluidTake.foot_fix_for(FILE))
			out.rotation_track_insert_key(i, s, q.normalized())
		var y_draw: = 0.0
		var y_ground: = 0.0
		var fwd: = 0.0
		var lat: = 0.0
		if mode == 0:
			y_draw = _lerp_at(ts, hy, ta) - ledge
			fwd = _lerp_at(ts, hz, ta) - z0
			lat = _lerp_at(ts, hx, ta) - x0
		elif mode == 2:
			y_draw = _lerp_at(ts, hy, tb) - depth
			y_ground = - depth
			fwd = _lerp_at(ts, hz, tb) - dz - z0
			lat = _lerp_at(ts, hx, tb) - dx - x0
		else:
			y_draw = _hermite(y0, v0, y1j, v1j, air, s - s_off)
			y_ground = - depth * _smooth((s - s_off) / air)
			fwd = lerpf(_lerp_at(ts, hz, ta), _lerp_at(ts, hz, tb) - dz, w) - z0
			lat = lerpf(_lerp_at(ts, hx, ta), _lerp_at(ts, hx, tb) - dx, w) - x0
		out.position_track_insert_key(hp, s, Vector3(hips_rest.x + lat, y_draw - y_ground, hips_rest.z))
		travel.append(fwd * ms)
		ground.append( - y_ground / depth)
		timeline.append([s, mode, ta, tb, w, y_draw * ms, y_ground * ms, fwd * ms])
	var lib: = AnimationLibrary.new()
	lib.add_animation(&"drop", out)
	var rest_hips: = hips_rest.y
	var end_crouch: = clampf((rest_hips - _lerp_at(ts, hy, T_END)) / SoldierPose.HIP_DROP, 0.0, 1.0)
	var edge_m: = (edge_z - z0) * ms
	lib.set_meta(&"bones", bones)
	lib.set_meta(&"travel", travel)
	lib.set_meta(&"ground", ground)
	lib.set_meta(&"edge", edge_m)
	lib.set_meta(&"off_u", s_off / s_len)
	lib.set_meta(&"contact_u", clampf((t_land - cut - T_START) / s_len, 0.0, 1.0))
	lib.set_meta(&"junction_u", s_j / s_len)
	lib.set_meta(&"end_crouch", end_crouch)
	lib.set_meta(&"cut", Vector2(t_off + air * 0.5, t_off + air * 0.5 + cut))
	lib.set_meta(&"air", air)
	lib.set_meta(&"window", Vector2(T_START, T_END))
	lib.set_meta(&"ledge", ledge * ms)
	lib.set_meta(&"take", String(take))
	if report:
		print("[bake] drop: the take '%s' %.2f s on our rig (motion x%.4f, man x%.3f); the ledge %.3f m (%.3f rig), the trench %.2f m" % [
			take, anim.length, rig.motion_scale, ms, ledge * ms, ledge, TrenchNet.DEPTH])
		print("[bake] drop: last toe off the edge %.3f s (the edge %.2f m ahead of his pelvis at %.2f s), first toe down %.3f s; the fall's curve %.3f -> %.3f s of the take in %.3f s: %.3f s cut; pull %.2f..%.2f m/s/s at the ends (g %.2f)" % [
			t_off, edge_m, T_START, t_land, t_off, tj, air, cut, 
			((6.0 * (y1j - y0) - (4.0 * v0 + 2.0 * v1j) * air) / (air * air)) * ms, 
			((-6.0 * (y1j - y0) + (2.0 * v0 + 4.0 * v1j) * air) / (air * air)) * ms, 9.81])
		print("[bake] drop: played %.2f -> %.2f s of the take = %.3f s; travel %.2f m, the end %.2f m past the edge; handed to a crouch of %.2f; %d bones, %d keys" % [
			T_START, T_END, s_len, travel[travel.size() - 1], travel[travel.size() - 1] - edge_m, end_crouch, bones.size(), keys])
		for row in timeline:
			var r: Array = row
			if int(round(float(r[0]) * RATE)) % 3 == 0 or int(r[1]) == 1:
				print("@@ s %.3f %s ta %.3f tb %.3f w %.2f | pelvis %+.3f (deck=0) capsule %+.3f | travel %.3f" % [
					float(r[0]), ["A", "fall", "B"][int(r[1])], float(r[2]), float(r[3]), float(r[4]), float(r[5]), 
					float(r[6]), float(r[7])])
	return lib
