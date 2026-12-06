class_name DragTake
extends RefCounted



























































const FILE: = "res://Assets/drag_takes/r06_belt_drag_m.fbx"

const BAKED: = "res://Assets/drag_takes/drag_takes.res"
const ROOT_BONE: = "Root"

const FIRST: = 1.0 / 60.0



const T_IN: = 0.42
const T_GRAB: = 1.52
const T_TAKE: = 1.73
const T_HOLD: = 1.85
const T_IN_END: = 1.96

const LOOP_IN: = Vector2(3.6, 8.25)
const LOOP_LEN: = Vector2(1.5, 4.4)




const LOOP_PIN: = Vector2(3.6 + 10.0 / 30.0, 3.6 + 119.0 / 30.0)


const SEAM: = 0.32

const RATE: = 30.0









const MATE_FILE: = "res://Assets/drag_takes/c02_walk_b.fbx"
const MATE_LOOP: = Vector2(2.68, 5.23)
const MATE_SEAM: = 0.5

const ORDER: Array[String] = ["in_l", "grab_l", "haul_l", "in_r", "grab_r", "haul_r", "mate_walk", "mate_out"]

const DRAG_ROWS: = 6

const KEEP_REF: = "walking_gun"





static var enabled: = not UserArgs.args.has("--nodragtake")



class Row extends RefCounted:
	var key: = ""
	var index: = 0

	var clip: = &""

	var part: = ""
	var side: = 1.0

	var length: = 0.0
	var loop: = false
	var n: = 0

	var arc: = PackedFloat32Array()

	var mid: = PackedVector3Array()
	var hl: = PackedVector3Array()
	var hr: = PackedVector3Array()


	var hips_y: = PackedFloat32Array()
	var sh_y: = PackedFloat32Array()
	var yaw: = PackedFloat32Array()


	var path: = PackedVector3Array()

	var travel: = 0.0

	var hold_p: = 0.0
	var take_p: = 0.0

	var from: = 0.0


	func phase_of(src_t: float) -> float:
		return clampf((src_t - from) / maxf(length, 0.01), 0.0, 1.0)

	func _x(p: float) -> float:
		return (fposmod(p, 1.0) if loop else clampf(p, 0.0, 1.0)) * float(n - 1)

	func _f(c: PackedFloat32Array, p: float) -> float:
		if n < 2 or c.size() != n:
			return 0.0
		var x: = _x(p)
		var i: = int(x)
		if i >= n - 1:
			return c[n - 1]
		return lerpf(c[i], c[i + 1], x - float(i))

	func _v(c: PackedVector3Array, p: float) -> Vector3:
		if n < 2 or c.size() != n:
			return Vector3.ZERO
		var x: = _x(p)
		var i: = int(x)
		if i >= n - 1:
			return c[n - 1]
		return c[i].lerp(c[i + 1], x - float(i))

	func mid_at(p: float) -> Vector3:
		return _v(mid, p)

	func hand_at(side_i: int, p: float) -> Vector3:
		return _v(hl if side_i == 0 else hr, p)

	func hips_at(p: float) -> float:
		return _f(hips_y, p)

	func shoulders_at(p: float) -> float:
		return _f(sh_y, p)

	func yaw_at(p: float) -> float:
		return _f(yaw, p)

	func path_at(p: float) -> Vector3:
		return _v(path, p)


	func arc_at(p: float) -> float:
		if loop:
			var laps: = floorf(p)
			return laps * travel + _f(arc, p - laps)
		return _f(arc, p)


	func speed_at(p: float) -> float:
		if n < 2 or length <= 0.0:
			return 0.0
		var dp: = 1.5 / float(n - 1)
		var a: = p - dp
		var b: = p + dp
		if not loop:
			a = maxf(a, 0.0)
			b = minf(b, 1.0)
		if b - a < 1e-05:
			return 0.0
		return (arc_at(b) - arc_at(a)) / ((b - a) * length)



	func advance(p: float, metres: float) -> float:
		if n < 2 or travel <= 1e-05:
			return p
		var want: = arc_at(p) + maxf(metres, 0.0)
		if loop:
			var laps: = floorf(want / travel)
			return laps + _phase_of(want - laps * travel)
		return _phase_of(minf(want, travel))

	func _phase_of(a: float) -> float:
		var lo: = 0
		var hi: = n - 1
		while hi - lo > 1:
			var m: = (lo + hi) >> 1
			if arc[m] <= a:
				lo = m
			else:
				hi = m
		var span: = arc[hi] - arc[lo]
		var u: = 0.0 if span <= 1e-06 else clampf((a - arc[lo]) / span, 0.0, 1.0)
		return (float(lo) + u) / float(n - 1)


static var _rows: Array[Row] = []
static var _by_key: = {}
static var _lib: AnimationLibrary = null
static var _built: = false
static var _summary: = "no drag takes"

static var loop_window: = Vector2.ZERO



static func rows() -> Array[Row]:
	if _built:
		return _rows
	_built = true
	if not enabled:
		_summary = "drag takes off (--nodragtake)"
		return _rows
	if not ResourceLoader.exists(BAKED):
		_summary = "drag takes not baked (tools/bake_drag_take.gd)"
		return _rows
	_lib = load(BAKED) as AnimationLibrary
	if _lib == null:
		_summary = "drag takes: %s would not load" % BAKED
		return _rows
	var meta: Dictionary = _lib.get_meta(&"rows", {})
	loop_window = _lib.get_meta(&"loop", Vector2.ZERO)
	for i in ORDER.size():
		var key: = ORDER[i]
		var m: Dictionary = meta.get(key, {})
		var clip: = StringName("drag_" + key)
		if m.is_empty() or not _lib.has_animation(clip):
			continue
		var r: = Row.new()
		r.key = key
		r.index = i
		r.clip = clip

		var mate: = key.begins_with("mate_")
		r.part = key.get_slice("_", 1) if mate else key.get_slice("_", 0)
		r.side = 0.0 if mate else (1.0 if key.ends_with("_r") else -1.0)
		r.length = float(m.get("length", _lib.get_animation(clip).length))
		r.loop = bool(m.get("loop", false))
		r.arc = m.get("arc", PackedFloat32Array())
		r.mid = m.get("mid", PackedVector3Array())
		r.hl = m.get("hl", PackedVector3Array())
		r.hr = m.get("hr", PackedVector3Array())
		r.hips_y = m.get("hips_y", PackedFloat32Array())
		r.sh_y = m.get("sh_y", PackedFloat32Array())
		r.yaw = m.get("yaw", PackedFloat32Array())
		r.path = m.get("path", PackedVector3Array())
		r.n = r.arc.size()
		r.travel = float(m.get("travel", 0.0))
		r.hold_p = float(m.get("hold_p", 0.0))
		r.take_p = float(m.get("take_p", 0.0))
		r.from = float(m.get("from", 0.0))
		_rows.append(r)
		_by_key[key] = r
	_summary = "%d of %d drag takes" % [_rows.size(), ORDER.size()]
	return _rows


static func summary() -> String:
	rows()
	return _summary



static func ready() -> bool:
	rows()
	for i in DRAG_ROWS:
		if not _by_key.has(ORDER[i]):
			return false
	return true



static func mate_ready() -> bool:
	rows()
	return _by_key.has("mate_walk") and _by_key.has("mate_out")


static func row(key: String) -> Row:
	rows()
	return _by_key.get(key, null)



static func row_for(part: String, side: float) -> Row:
	return row(part + ("_r" if side >= 0.0 else "_l"))



static func clip_index(key: String) -> int:
	var i: = ORDER.find(key)
	return i + 1 if i >= 0 else 0


static func row_at(i: int) -> Row:
	if i <= 0 or i > ORDER.size():
		return null
	return row(ORDER[i - 1])




static func extend(lib: AnimationLibrary) -> void :
	if rows().is_empty() or _lib == null:
		return
	for r in _rows:
		if not lib.has_animation(r.clip):
			lib.add_animation(r.clip, _lib.get_animation(r.clip))






static func source_take(lib: AnimationLibrary) -> StringName:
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




static func bake_library(keep: Dictionary) -> AnimationLibrary:
	var out: = AnimationLibrary.new()
	var lib: = load(FILE) as AnimationLibrary
	var rig: = FluidTake.Rig.shared()
	if lib == null or rig == null:
		push_error("drag take: cannot load " + FILE)
		return out
	var take_name: = String(source_take(lib))
	var src_len: = lib.get_animation(take_name).length
	var whole: = FluidTake.prepare("drag_whole", FILE, Vector2(FIRST, src_len), {
		"take": take_name, "root_bone": ROOT_BONE, "root": FluidTake.Root.KEEP})
	if whole == null:
		return out
	var tracks: = rig.tracks_of(whole.anim)
	var hips: int = rig.bones["Hips"]

	var g0: = rig.pose(whole.anim, tracks, LOOP_IN.x)
	var g1: = rig.pose(whole.anim, tracks, src_len)
	var way: Vector3 = (g1[hips] as Transform3D).origin - (g0[hips] as Transform3D).origin
	way.y = 0.0
	if way.length() < 0.5:
		push_error("drag take: the take goes nowhere (%.2f m): is its root bone mapped?" % way.length())
		return out
	way = way.normalized()
	var loop_w: = LOOP_PIN if LOOP_PIN != Vector2.ZERO else find_loop(whole.anim, rig)
	if loop_w == Vector2.ZERO:
		push_error("drag take: no loop found in the haul")
		return out
	var windows: = {"in": Vector2(T_IN, T_IN_END), "grab": Vector2(T_GRAB, loop_w.x), "haul": loop_w}
	var meta: = {}

	for key: String in ORDER.slice(0, DRAG_ROWS):
		var part: = key.get_slice("_", 0)
		var left: = key.ends_with("_l")
		var run_in: = part == "in"


		var mirror: = left != run_in
		var w: Vector2 = windows[part]

		var his_way: = Vector3( - way.x if mirror else way.x, 0.0, way.z)


		var turn: = - atan2(his_way.x, his_way.z) if run_in else PI - atan2(his_way.x, his_way.z)
		var c: = FluidTake.prepare(key, FILE, w, {"take": take_name, "root_bone": ROOT_BONE, 
			"root": FluidTake.Root.STRIP, "loop": part == "haul", "mirror": mirror, "turn": turn})
		if c == null:
			continue
		var clip: = StringName("drag_" + key)
		var a: = c.bake(clip, keep)
		if a == null:
			continue
		if part == "haul":


			var lead: = FluidTake.prepare(key + "_lead", FILE, Vector2(w.x - SEAM, w.x), {"take": take_name, 
				"root_bone": ROOT_BONE, "root": FluidTake.Root.STRIP, "loop": false, "mirror": mirror, 
				"turn": turn})
			var b: = lead.bake(&"lead", keep) if lead != null else null
			if b != null:
				_close_loop(a, b)
		out.add_animation(clip, a)
		var m: = _measure(c, rig, his_way, his_way if run_in else - his_way, w.x if part == "haul" else T_HOLD)
		m["length"] = c.length
		m["loop"] = c.loop
		m["from"] = c.from
		m["hold_p"] = clampf((T_HOLD - c.from) / c.length, 0.0, 1.0) if part != "haul" else 0.0
		m["take_p"] = clampf((T_TAKE - c.from) / c.length, 0.0, 1.0) if part != "haul" else 0.0
		meta[key] = m
	_bake_mates(out, meta, rig, keep)
	out.set_meta(&"rows", meta)
	out.set_meta(&"loop", loop_w)
	out.set_meta(&"source", FILE)
	return out




static func _bake_mates(out: AnimationLibrary, meta: Dictionary, rig: FluidTake.Rig, keep: Dictionary) -> void :
	var lib: = load(MATE_FILE) as AnimationLibrary
	if lib == null:
		push_warning("drag take: no mates' take at " + MATE_FILE)
		return
	var take_name: = String(source_take(lib))
	var src_len: = lib.get_animation(take_name).length
	var whole: = FluidTake.prepare("mate_whole", MATE_FILE, Vector2(0.0, src_len), {
		"take": take_name, "root_bone": ROOT_BONE, "root": FluidTake.Root.KEEP})
	if whole == null:
		return
	var tracks: = rig.tracks_of(whole.anim)
	var hips: int = rig.bones["Hips"]
	var g0: = rig.pose(whole.anim, tracks, MATE_LOOP.x)
	var g1: = rig.pose(whole.anim, tracks, MATE_LOOP.y)
	var way: Vector3 = (g1[hips] as Transform3D).origin - (g0[hips] as Transform3D).origin
	way.y = 0.0
	if way.length() < 0.2:
		push_error("drag take: the mates' walk goes nowhere (%.2f m)" % way.length())
		return
	way = way.normalized()
	var turn: = PI - atan2(way.x, way.z)
	for key in ["mate_walk", "mate_out"]:
		var walk: bool = key == "mate_walk"
		var w: = MATE_LOOP if walk else Vector2(MATE_LOOP.y, src_len)
		var c: = FluidTake.prepare(key, MATE_FILE, w, {"take": take_name, "root_bone": ROOT_BONE, 
			"root": FluidTake.Root.STRIP, "loop": walk, "turn": turn})
		if c == null:
			continue
		var clip: = StringName("drag_" + key)
		var a: = c.bake(clip, keep)
		if a == null:
			continue
		if walk:
			var lead: = FluidTake.prepare(key + "_lead", MATE_FILE, Vector2(w.x - MATE_SEAM, w.x), {"take": take_name, 
				"root_bone": ROOT_BONE, "root": FluidTake.Root.STRIP, "loop": false, "turn": turn})
			var b: = lead.bake(&"lead", keep) if lead != null else null
			if b != null:
				_close_loop(a, b)
		var lifted: = _lift_to_floor(a, rig, walk)
		print("[bake]   %s: its pelvis lifted up to %.3f m (rig) where a sole would go under the floor" % [key, lifted])
		out.add_animation(clip, a)
		var m: = _measure(c, rig, way, - way, w.x)
		m["length"] = c.length
		m["loop"] = c.loop
		m["from"] = c.from
		m["hold_p"] = 0.0
		m["take_p"] = 0.0
		meta[key] = m









const FLOOR_EASE: = 0.2


static func _lift_to_floor(a: Animation, rig: FluidTake.Rig, loop: bool) -> float:
	var tr: = rig.tracks_of(a)
	if not (tr.pos as Dictionary).has("Hips"):
		return 0.0
	var ht: int = tr.pos["Hips"]
	var n: = a.track_get_key_count(ht)
	if n < 2:
		return 0.0
	var g0: = rig.pose(a, {"rot": {}, "pos": {}}, 0.0)
	var feet: = []
	for sd in [["LeftFoot", "LeftToes"], ["RightFoot", "RightToes"]]:
		if not rig.bones.has(sd[0]) or not rig.bones.has(sd[1]):
			continue
		var fi: int = rig.bones[sd[0]]
		var ti: int = rig.bones[sd[1]]
		var ar: Vector3 = (g0[fi] as Transform3D).origin
		var tr0: Vector3 = (g0[ti] as Transform3D).origin
		var fwd: = Vector3(tr0.x - ar.x, 0.0, tr0.z - ar.z)
		fwd = fwd.normalized() if fwd.length_squared() > 1e-08 else Vector3(0, 0, 1)
		feet.append([fi, (g0[fi] as Transform3D).affine_inverse() * Vector3(ar.x - fwd.x * 0.05, 0.0, ar.z - fwd.z * 0.05), 
			ti, (g0[ti] as Transform3D).affine_inverse() * Vector3(tr0.x, 0.0, tr0.z), 
			(g0[ti] as Transform3D).affine_inverse() * Vector3(tr0.x + fwd.x * 0.07, 0.0, tr0.z + fwd.z * 0.07)])
	if feet.is_empty():
		return 0.0
	var under: = PackedFloat32Array()
	var times: = PackedFloat32Array()
	under.resize(n)
	times.resize(n)
	for k in n:
		var t: = a.track_get_key_time(ht, k)
		times[k] = t
		var g: = rig.pose(a, tr, t)
		var lo: = INF
		for f in feet:
			var fg: Transform3D = g[f[0]]
			var tg: Transform3D = g[f[2]]
			lo = minf(lo, minf((fg * (f[1] as Vector3)).y, minf((tg * (f[3] as Vector3)).y, (tg * (f[4] as Vector3)).y)))
		under[k] = maxf(0.0, - lo)


	var length: = a.length
	var half: = FLOOR_EASE * 0.5
	var held: = PackedFloat32Array()
	held.resize(n)
	for k in n:
		var m: = 0.0
		for j in n:
			var d: = absf(times[j] - times[k])
			if loop:
				d = minf(d, length - d)
			if d <= half:
				m = maxf(m, under[j])
		held[k] = m
	var most: = 0.0
	for k in n:
		var s: = 0.0
		var c: = 0
		for j in n:
			var d: = absf(times[j] - times[k])
			if loop:
				d = minf(d, length - d)
			if d <= half:
				s += held[j]
				c += 1
		var lift: = s / float(maxi(c, 1))
		most = maxf(most, lift)
		var v: Vector3 = a.track_get_key_value(ht, k)
		v.y += lift / maxf(rig.motion_scale, 0.001)
		a.track_set_key_value(ht, k, v)
	return most






static func _close_loop(a: Animation, lead: Animation) -> void :
	var from: = a.length - lead.length
	for tr in a.get_track_count():
		var ty: = a.track_get_type(tr)
		var other: = lead.find_track(a.track_get_path(tr), ty)
		if other < 0:
			continue
		for k in a.track_get_key_count(tr):
			var t: = a.track_get_key_time(tr, k)
			if t <= from:
				continue
			var u: = clampf((t - from) / lead.length, 0.0, 1.0)
			var s: = u * u * (3.0 - 2.0 * u)
			var lt: = u * lead.length
			if ty == Animation.TYPE_ROTATION_3D:
				var q: Quaternion = a.track_get_key_value(tr, k)
				a.track_set_key_value(tr, k, q.slerp(lead.rotation_track_interpolate(other, lt), s).normalized())
			elif ty == Animation.TYPE_POSITION_3D:
				var v: Vector3 = a.track_get_key_value(tr, k)
				a.track_set_key_value(tr, k, v.lerp(lead.position_track_interpolate(other, lt), s))





static func _measure(c: FluidTake, rig: FluidTake.Rig, way: Vector3, ahead: Vector3, ref_t: float) -> Dictionary:
	var tracks: = rig.tracks_of(c.anim)
	var hips: int = rig.bones["Hips"]
	var lh: int = rig.bones.get("LeftHand", -1)
	var rh: int = rig.bones.get("RightHand", -1)
	var ls: int = rig.bones.get("LeftUpperArm", -1)
	var rs: int = rig.bones.get("RightUpperArm", -1)
	var right: = ahead.cross(Vector3.UP).normalized()
	var facing: = atan2(ahead.x, ahead.z)
	var n: = maxi(int(ceil(c.length * RATE)) + 1, 8)
	var arc: = PackedFloat32Array()
	var mid: = PackedVector3Array()
	var hl: = PackedVector3Array()
	var hr: = PackedVector3Array()
	var hips_y: = PackedFloat32Array()
	var sh_y: = PackedFloat32Array()
	var yaw: = PackedFloat32Array()
	var path: = PackedVector3Array()
	arc.resize(n)
	mid.resize(n)
	hl.resize(n)
	hr.resize(n)
	hips_y.resize(n)
	sh_y.resize(n)
	yaw.resize(n)
	path.resize(n)
	var spots: Array[Vector3] = []
	var start: = Vector3.ZERO
	var far: = 0.0
	for k in n:
		var t: = c.from + c.length * float(k) / float(n - 1)
		var g: = rig.pose(c.anim, tracks, t)
		var hb: Transform3D = g[hips]
		var spot: = Vector3(hb.origin.x, 0.0, hb.origin.z)
		if k == 0:
			start = spot
		spots.append(spot)
		far = maxf(far, (spot - start).dot(way))
		arc[k] = far
		var a: Vector3 = (g[lh] as Transform3D).origin - spot
		var b: Vector3 = (g[rh] as Transform3D).origin - spot
		hl[k] = Vector3(a.dot(right), a.y, a.dot(ahead))
		hr[k] = Vector3(b.dot(right), b.y, b.dot(ahead))
		mid[k] = (hl[k] + hr[k]) * 0.5
		hips_y[k] = hb.origin.y
		sh_y[k] = ((g[ls] as Transform3D).origin.y + (g[rs] as Transform3D).origin.y) * 0.5
		yaw[k] = wrapf(FluidTake.twist_y(hb.basis) - facing, - PI, PI)
	var gr: = rig.pose(c.anim, tracks, ref_t)
	var end: = Vector3((gr[hips] as Transform3D).origin.x, 0.0, (gr[hips] as Transform3D).origin.z)
	for k in n:
		var d: = spots[k] - end
		path[k] = Vector3(d.dot(right), 0.0, d.dot(ahead))
	return {"arc": arc, "mid": mid, "hl": hl, "hr": hr, "hips_y": hips_y, "sh_y": sh_y, "yaw": yaw, 
		"path": path, "travel": far}







static func find_loop(anim: Animation, rig: FluidTake.Rig) -> Vector2:
	var tracks: = rig.tracks_of(anim)
	var hips: int = rig.bones["Hips"]
	var fb: = PackedInt32Array()
	for nm in FluidTake.FEATURE_BONES:
		fb.append(int(rig.bones.get(nm, -1)))
	var step: = 1.0 / RATE
	var feats: Array[PackedVector3Array] = []
	var times: = PackedFloat32Array()
	var heads: = PackedFloat32Array()
	var t: = LOOP_IN.x
	while t <= minf(LOOP_IN.y, anim.length - 0.12):
		var g: = rig.pose(anim, tracks, t)
		var hb: Transform3D = g[hips]
		var tw: = FluidTake.twist_y(hb.basis)
		var unturn: = Basis(Vector3.UP, - tw)
		var f: = PackedVector3Array()
		f.resize(fb.size() + 1)
		for j in fb.size():
			var b: int = fb[j]
			f[j] = Vector3.ZERO if b < 0 else unturn * ((g[b] as Transform3D).origin - hb.origin)
		f[fb.size()] = Vector3(0.0, hb.origin.y, 0.0)
		feats.append(f)
		times.append(t)
		heads.append(tw)
		t += step
	var lead: = 3
	var best: = Vector2.ZERO
	var best_d: = INF
	for i in feats.size():
		for j in range(i + int(LOOP_LEN.x / step), feats.size() - lead):
			var secs: = times[j] - times[i]
			if secs > LOOP_LEN.y:
				break
			var turned: = wrapf(heads[j] - heads[i], - PI, PI)
			var d: = FluidTake.pose_distance(feats[i], feats[j])\
			+ FluidTake.pose_distance(feats[i + lead], feats[j + lead]) + 2.0 * turned * turned\
			- 0.0035 * secs
			if d < best_d:
				best_d = d
				best = Vector2(times[i], times[j])
	return best



static func describe() -> String:
	var out: = []
	out.append("the loop: %.2f -> %.2f s of the file" % [loop_window.x, loop_window.y])
	for key in ORDER:
		var r: Row = row(key)
		if r == null:
			out.append("%-7s MISSING" % key)
			continue
		var m0: = r.mid_at(0.0)
		var m1: = r.mid_at(1.0)
		out.append("%-7s %5.2f s %s  goes %.2f m (%.2f m/s)  hands (right %+.2f up %.2f ahead %+.2f) -> (%+.2f %.2f %+.2f)  shoulders %.2f -> %.2f m  turned %+.0f -> %+.0f deg%s"
			%[key, r.length, "loop" if r.loop else "once", r.travel, r.travel / maxf(r.length, 0.01), 
				m0.x, m0.y, m0.z, m1.x, m1.y, m1.z, r.shoulders_at(0.0), r.shoulders_at(1.0), 
				rad_to_deg(r.yaw_at(0.0)), rad_to_deg(r.yaw_at(1.0)), 
				("  starts back at %.2f" % r.hold_p) if r.part == "grab" else ""])
	return "\n".join(out)
