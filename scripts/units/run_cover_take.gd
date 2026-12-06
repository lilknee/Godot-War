class_name RunCoverTake
extends RefCounted

















































const FILE: = "res://Assets/run_cover_takes/take_cover.fbx"

const RAW: = "res://_source/anims/actorcore_takecover/unpacked/Combination/take-cover/take-cover.fbx"

const BAKED: = "res://Assets/run_cover_takes/run_cover_takes.res"
const ROOT_BONE: = "Root"

const FIRST: = 1.0 / 60.0


const KNEEL: = 2.1
const HOLD_END: = 4.8
const TURN_END: = 6.4
const END: = 7.88

const SEAM: = 0.4

const RATE: = 60.0


const PLANT_LIFT: = 0.04
const PLANT_SPEED: = 0.45

const ORDER: Array[String] = ["in", "hold", "turn", "out"]

const KEEP_REF: = "walking_gun"

const REAXE: = Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))




static var enabled: = not UserArgs.args.has("--noruncovertake")



class Row extends RefCounted:
	var key: = ""
	var index: = 0
	var clip: = &""
	var length: = 0.0
	var loop: = false

	var from: = 0.0
	var n: = 0


	var pos: = PackedVector2Array()
	var turn: = PackedFloat32Array()
	var hips_y: = PackedFloat32Array()


	var speed: = PackedFloat32Array()
	var arc: = PackedFloat32Array()
	var turn_arc: = PackedFloat32Array()

	var foot: = [PackedVector2Array(), PackedVector2Array()]
	var planted: = [PackedByteArray(), PackedByteArray()]


	var feat: Array = []


	var twist0: = 0.0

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

	func _v2(c: PackedVector2Array, p: float) -> Vector2:
		if n < 2 or c.size() != n:
			return Vector2.ZERO
		var x: = _x(p)
		var i: = int(x)
		if i >= n - 1:
			return c[n - 1]
		return c[i].lerp(c[i + 1], x - float(i))

	func pos_at(p: float) -> Vector2:
		return _v2(pos, p)

	func turn_at(p: float) -> float:
		return _f(turn, p)

	func hips_at(p: float) -> float:
		return _f(hips_y, p)

	func speed_at(p: float) -> float:
		return _f(speed, p)

	func arc_at(p: float) -> float:
		return _f(arc, p)

	func turn_arc_at(p: float) -> float:
		return _f(turn_arc, p)

	func foot_at(i: int, p: float) -> Vector2:
		return _v2(foot[i], p)

	func planted_at(i: int, p: float) -> bool:
		var c: PackedByteArray = planted[i]
		if c.is_empty():
			return false
		return c[clampi(roundi(_x(p)), 0, c.size() - 1)] != 0


	func phase_of(src_t: float) -> float:
		return clampf((src_t - from) / maxf(length, 0.01), 0.0, 1.0)


	func src_of(p: float) -> float:
		return from + clampf(p, 0.0, 1.0) * length

	func feature_at(p: float) -> PackedVector3Array:
		var m: = feat.size()
		if m == 0:
			return PackedVector3Array()
		var x: = clampf(p, 0.0, 1.0) * float(m - 1)
		var i: = int(x)
		if i >= m - 1:
			return feat[m - 1]
		var a: PackedVector3Array = feat[i]
		var b: PackedVector3Array = feat[i + 1]
		var u: = x - float(i)
		var out: = PackedVector3Array()
		out.resize(a.size())
		for k in a.size():
			out[k] = a[k].lerp(b[k], u)
		return out


	func best_phase(target: PackedVector3Array, p0: float, p1: float) -> Array:
		var m: = feat.size()
		if m == 0 or target.is_empty():
			return [p0, INF]
		var best: = p0
		var best_d: = INF
		var i0: = clampi(int(floor(p0 * float(m - 1))), 0, m - 1)
		var i1: = clampi(int(ceil(p1 * float(m - 1))), 0, m - 1)
		for i in range(i0, i1 + 1):
			var d: = FluidTake.pose_distance(feat[i], target)
			if d < best_d:
				best_d = d
				best = float(i) / float(m - 1)
		return [best, best_d]


static var _rows: Array[Row] = []
static var _by_key: = {}
static var _lib: AnimationLibrary = null
static var _built: = false
static var _summary: = "no run-into-cover takes"


static var kr: = Quaternion.IDENTITY
static var k_stray: = Vector2.ZERO


static var kneel_hips: = 0.43
static var kneel_head: = 0.96
static var kneel_back: = 0.2



static func rows() -> Array[Row]:
	if _built:
		return _rows
	_built = true
	if not enabled:
		_summary = "run-into-cover takes off (asked for with --runcovertake)"
		return _rows
	if not ResourceLoader.exists(BAKED):
		_summary = "run-into-cover takes not baked (tools/bake_run_cover_take.gd)"
		return _rows
	_lib = load(BAKED) as AnimationLibrary
	if _lib == null:
		_summary = "run-into-cover takes: %s would not load" % BAKED
		return _rows
	var meta: Dictionary = _lib.get_meta(&"rows", {})
	kr = _lib.get_meta(&"kr", Quaternion.IDENTITY)
	k_stray = _lib.get_meta(&"k_stray", Vector2.ZERO)
	kneel_hips = float(_lib.get_meta(&"kneel_hips", 0.43))
	kneel_head = float(_lib.get_meta(&"kneel_head", 0.96))
	kneel_back = float(_lib.get_meta(&"kneel_back", 0.2))
	for i in ORDER.size():
		var key: = ORDER[i]
		var m: Dictionary = meta.get(key, {})
		var clip: = StringName("runcover_" + key)
		if m.is_empty() or not _lib.has_animation(clip):
			continue
		var r: = Row.new()
		r.key = key
		r.index = i
		r.clip = clip
		r.length = float(m.get("length", _lib.get_animation(clip).length))
		r.loop = bool(m.get("loop", false))
		r.from = float(m.get("from", 0.0))
		r.pos = m.get("pos", PackedVector2Array())
		r.turn = m.get("turn", PackedFloat32Array())
		r.hips_y = m.get("hips_y", PackedFloat32Array())
		r.speed = m.get("speed", PackedFloat32Array())
		r.arc = m.get("arc", PackedFloat32Array())
		r.turn_arc = m.get("turn_arc", PackedFloat32Array())
		r.foot = [m.get("foot_l", PackedVector2Array()), m.get("foot_r", PackedVector2Array())]
		r.planted = [m.get("plant_l", PackedByteArray()), m.get("plant_r", PackedByteArray())]
		r.feat = m.get("feat", [])
		r.twist0 = float(m.get("twist0", 0.0))
		r.n = r.pos.size()
		_rows.append(r)
		_by_key[key] = r
	_summary = "%d of %d run-into-cover takes" % [_rows.size(), ORDER.size()]
	return _rows


static func summary() -> String:
	rows()
	return _summary



static func ready() -> bool:
	rows()
	for key in ORDER:
		if not _by_key.has(key):
			return false
	return true


static func row(key: String) -> Row:
	rows()
	return _by_key.get(key, null)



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
		push_error("run cover take: cannot load " + FILE)
		return out
	var take_name: = String(source_take(lib))
	var src_len: = lib.get_animation(take_name).length
	var whole: = FluidTake.prepare("runcover_whole", FILE, Vector2(FIRST, src_len), {
		"take": take_name, "root_bone": ROOT_BONE, "root": FluidTake.Root.KEEP})
	if whole == null:
		return out
	var tracks: = rig.tracks_of(whole.anim)
	var hips: int = rig.bones["Hips"]
	var rh: int = rig.bones["RightHand"]


	var gk: = rig.pose(whole.anim, tracks, KNEEL)
	var hk: Transform3D = gk[hips]
	var k_spot: = Vector3(hk.origin.x, 0.0, hk.origin.z)
	var k_head: = FluidTake.twist_y(hk.basis.orthonormalized())


	var raw: = RawTake.open(RAW)
	if raw == null:
		push_error("run cover take: cannot read the raw file for the M4 (%s)" % RAW)
		return out
	var ks: Array[Quaternion] = []
	var t: = 0.1
	while t <= src_len - 0.05:
		var ours: Basis = (rig.pose(whole.anim, tracks, t)[rh] as Transform3D).basis.orthonormalized()
		var m4: = raw.m4_at(t).basis.orthonormalized()
		ks.append((ours.inverse() * m4).get_rotation_quaternion())
		t += 0.1
	raw.close()
	var k_mean: = ks[0]
	for i in range(1, ks.size()):
		var q: = ks[i]
		if k_mean.dot(q) < 0.0:
			q = - q
		k_mean = k_mean.slerp(q, 1.0 / float(i + 1)).normalized()
	var worst: = 0.0
	var sum: = 0.0
	for q in ks:
		var d: = rad_to_deg(k_mean.angle_to(q))
		worst = maxf(worst, d)
		sum += d
	var kr_q: = (Basis(k_mean) * REAXE).get_rotation_quaternion()


	var windows: = {"in": Vector2(FIRST, KNEEL), "hold": Vector2(KNEEL, HOLD_END), "turn": Vector2(HOLD_END, TURN_END), 
		"out": Vector2(TURN_END, minf(END, src_len))}
	var meta: = {}
	for key: String in ORDER:
		var w: Vector2 = windows[key]
		var looped: = key == "hold"
		var c: = FluidTake.prepare(key, FILE, w, {"take": take_name, "root_bone": ROOT_BONE, 
			"root": FluidTake.Root.STRIP, "loop": looped, "unyaw": true, "face": true})
		if c == null:
			continue
		var clip: = StringName("runcover_" + key)
		var a: = c.bake(clip, keep)
		if a == null:
			continue
		if looped:
			_close_on_start(a)
		out.add_animation(clip, a)
		var m: = _measure(whole, rig, tracks, w, k_spot, k_head, key == "in" or key == "turn")
		m["length"] = c.length
		m["loop"] = c.loop
		m["from"] = c.from
		m["twist0"] = c.twist0
		meta[key] = m


	var lf: int = rig.bones["LeftFoot"]
	var rf: int = rig.bones["RightFoot"]
	var unturn: = Basis(Vector3.UP, - k_head)
	var heel: = 0.0
	for b in [lf, rf]:
		var rel: = unturn * ((gk[b] as Transform3D).origin - hk.origin)
		heel = minf(heel, rel.z)
	out.set_meta(&"kneel_hips", hk.origin.y)
	out.set_meta(&"kneel_head", (gk[rig.bones["Head"]] as Transform3D).origin.y)
	out.set_meta(&"kneel_back", - heel)
	out.set_meta(&"rows", meta)
	out.set_meta(&"kr", kr_q)
	out.set_meta(&"k_stray", Vector2(sum / float(maxi(ks.size(), 1)), worst))
	out.set_meta(&"source", FILE)
	return out




static func _close_on_start(a: Animation) -> void :
	var from: = a.length - SEAM
	for tr in a.get_track_count():
		var ty: = a.track_get_type(tr)
		if ty != Animation.TYPE_ROTATION_3D and ty != Animation.TYPE_POSITION_3D:
			continue
		var first: Variant = a.track_get_key_value(tr, 0) if a.track_get_key_count(tr) > 0 else null
		if first == null:
			continue
		for k in a.track_get_key_count(tr):
			var kt: = a.track_get_key_time(tr, k)
			if kt <= from:
				continue
			var u: = clampf((kt - from) / SEAM, 0.0, 1.0)
			var s: = u * u * (3.0 - 2.0 * u)
			if ty == Animation.TYPE_ROTATION_3D:
				var q: Quaternion = a.track_get_key_value(tr, k)
				var q0: Quaternion = first
				if q.dot(q0) < 0.0:
					q0 = - q0
				a.track_set_key_value(tr, k, q.slerp(q0, s).normalized())
			else:
				var v: Vector3 = a.track_get_key_value(tr, k)
				a.track_set_key_value(tr, k, v.lerp(first, s))




static func _measure(whole: FluidTake, rig: FluidTake.Rig, tracks: Dictionary, w: Vector2, k_spot: Vector3, 
		k_head: float, features: bool) -> Dictionary:
	var hips: int = rig.bones["Hips"]
	var feet: = [int(rig.bones["LeftFoot"]), int(rig.bones["RightFoot"])]
	var fb: = PackedInt32Array()
	for nm in FluidTake.FEATURE_BONES:
		fb.append(int(rig.bones.get(nm, -1)))
	var unturn_k: = Basis(Vector3.UP, - k_head)
	var n: = maxi(int(ceil((w.y - w.x) * RATE)) + 1, 8)
	var pos: = PackedVector2Array()
	var turn: = PackedFloat32Array()
	var hips_y: = PackedFloat32Array()
	var foot_l: = PackedVector2Array()
	var foot_r: = PackedVector2Array()
	var fh_l: = PackedFloat32Array()
	var fh_r: = PackedFloat32Array()
	var feat: Array = []
	pos.resize(n)
	turn.resize(n)
	hips_y.resize(n)
	foot_l.resize(n)
	foot_r.resize(n)
	fh_l.resize(n)
	fh_r.resize(n)
	var prev: = 0.0
	for k in n:
		var t: = lerpf(w.x, w.y, float(k) / float(n - 1))
		var g: = rig.pose(whole.anim, tracks, t)
		var hb: Transform3D = g[hips]
		var rel: = unturn_k * (Vector3(hb.origin.x, 0.0, hb.origin.z) - k_spot)
		pos[k] = Vector2( - rel.x, rel.z)
		var tw: = wrapf(FluidTake.twist_y(hb.basis.orthonormalized()) - k_head, - PI, PI)
		if k > 0:
			tw = prev + wrapf(tw - prev, - PI, PI)
		turn[k] = tw
		prev = tw
		hips_y[k] = hb.origin.y
		var fl: = unturn_k * (Vector3((g[feet[0]] as Transform3D).origin.x, 0.0, (g[feet[0]] as Transform3D).origin.z) - k_spot)
		var fr: = unturn_k * (Vector3((g[feet[1]] as Transform3D).origin.x, 0.0, (g[feet[1]] as Transform3D).origin.z) - k_spot)
		foot_l[k] = Vector2( - fl.x, fl.z)
		foot_r[k] = Vector2( - fr.x, fr.z)
		fh_l[k] = (g[feet[0]] as Transform3D).origin.y
		fh_r[k] = (g[feet[1]] as Transform3D).origin.y
		if features:
			var unturn: = Basis(Vector3.UP, - FluidTake.twist_y(hb.basis.orthonormalized()))
			var f: = PackedVector3Array()
			f.resize(fb.size() + 1)
			for j in fb.size():
				var b: int = fb[j]
				f[j] = Vector3.ZERO if b < 0 else unturn * ((g[b] as Transform3D).origin - hb.origin)
			f[fb.size()] = Vector3(0.0, hb.origin.y, 0.0)
			feat.append(f)

	var dt: = (w.y - w.x) / float(n - 1)
	var speed: = PackedFloat32Array()
	var arc: = PackedFloat32Array()
	var turn_arc: = PackedFloat32Array()
	speed.resize(n)
	arc.resize(n)
	turn_arc.resize(n)
	arc[0] = 0.0
	turn_arc[0] = 0.0
	for k in range(1, n):
		arc[k] = arc[k - 1] + pos[k].distance_to(pos[k - 1])
		turn_arc[k] = turn_arc[k - 1] + absf(turn[k] - turn[k - 1])
	for k in n:
		var a: = maxi(k - 1, 0)
		var b: = mini(k + 1, n - 1)
		speed[k] = pos[b].distance_to(pos[a]) / (dt * float(b - a))
	var plants: = []
	var fps: = [foot_l, foot_r]
	var fhs: = [fh_l, fh_r]
	for i in 2:
		var h: PackedFloat32Array = fhs[i]
		var fp: PackedVector2Array = fps[i]
		var pl: = PackedByteArray()
		pl.resize(n)
		var lo: = INF
		for k in n:
			lo = minf(lo, h[k])
		for k in n:
			var a: = maxi(k - 1, 0)
			var b: = mini(k + 1, n - 1)
			var v: = fp[b].distance_to(fp[a]) / (dt * float(b - a))
			pl[k] = 1 if h[k] < lo + PLANT_LIFT and v < PLANT_SPEED else 0
		plants.append(pl)
	return {"pos": pos, "turn": turn, "hips_y": hips_y, "speed": speed, "arc": arc, "turn_arc": turn_arc, 
		"foot_l": foot_l, "foot_r": foot_r, "plant_l": plants[0], "plant_r": plants[1], "feat": feat}



static func describe() -> String:
	var out: = []
	out.append("kr strays %.1f deg on average, %.1f at worst; knelt pelvis %.2f m, head %.2f m, heels %.2f m behind"
		%[k_stray.x, k_stray.y, kneel_hips, kneel_head, kneel_back])
	for key in ORDER:
		var r: Row = row(key)
		if r == null:
			out.append("%-5s MISSING" % key)
			continue
		var plants: = ""
		for i in 2:
			var run: = ""
			var on: = false
			for k in (r.planted[i] as PackedByteArray).size():
				var pl: bool = (r.planted[i] as PackedByteArray)[k] != 0
				if pl != on:
					run += "%s%.2f" % ["+" if pl else "-", r.from + r.length * float(k) / float(maxi(r.n - 1, 1))]
					on = pl
			plants += " %s[%s]" % ["L" if i == 0 else "R", run]
		var p0: = r.pos_at(0.0)
		var p1: = r.pos_at(1.0)
		out.append("%-5s %.2f s from %.2f%s  pelvis (%+.2f, %+.2f) -> (%+.2f, %+.2f)  turn %+.0f -> %+.0f deg  hips %.2f -> %.2f  along %.2f m%s"
			%[key, r.length, r.from, " loop" if r.loop else "", p0.x, p0.y, p1.x, p1.y, rad_to_deg(r.turn_at(0.0)), 
				rad_to_deg(r.turn_at(1.0)), r.hips_at(0.0), r.hips_at(1.0), r.arc_at(1.0), plants])
	return "\n".join(out)




class RawTake extends RefCounted:
	var scene: Node = null
	var skel: Skeleton3D = null
	var anim: Animation = null
	var tracks: = []
	var m4: = -1

	func close() -> void :
		if scene != null and is_instance_valid(scene):
			scene.free()
		scene = null
		skel = null

	static func open(path: String) -> RawTake:
		var doc: = FBXDocument.new()
		var st: = FBXState.new()
		if doc.append_from_file(ProjectSettings.globalize_path(path), st) != OK:
			return null
		var scene: Node = doc.generate_scene(st)
		if scene == null:
			return null
		var r: = RawTake.new()
		r.scene = scene
		var sk: = scene.find_children("*", "Skeleton3D", true, false)
		var ap: = scene.find_children("*", "AnimationPlayer", true, false)
		if sk.is_empty() or ap.is_empty():
			scene.free()
			return null
		r.skel = sk[0]
		var player: AnimationPlayer = ap[0]
		var most: = -1
		for nm in player.get_animation_list():
			var a0: = player.get_animation(nm)
			var keys: = 0
			for ti in a0.get_track_count():
				keys += a0.track_get_key_count(ti)
			if keys > most:
				most = keys
				r.anim = a0
		r.m4 = r.skel.find_bone("m4_018_0_")
		if r.anim == null or r.m4 < 0:
			scene.free()
			return null
		for ti in r.anim.get_track_count():
			var b: = r.skel.find_bone(str(r.anim.track_get_path(ti)).get_slice(":", 1))
			if b >= 0:
				r.tracks.append([ti, b, r.anim.track_get_type(ti)])
		return r


	func m4_at(t: float) -> Transform3D:
		for tr in tracks:
			match int(tr[2]):
				Animation.TYPE_POSITION_3D:
					skel.set_bone_pose_position(tr[1], anim.position_track_interpolate(tr[0], t))
				Animation.TYPE_ROTATION_3D:
					skel.set_bone_pose_rotation(tr[1], anim.rotation_track_interpolate(tr[0], t))
				Animation.TYPE_SCALE_3D:
					skel.set_bone_pose_scale(tr[1], anim.scale_track_interpolate(tr[0], t))
		var x: = Transform3D.IDENTITY
		var b: = m4
		while b >= 0:
			x = skel.get_bone_pose(b) * x
			b = skel.get_bone_parent(b)
		return x
