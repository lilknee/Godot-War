class_name ScootTake
extends RefCounted
























































const FILE: = "res://Assets/scoot_takes/hit_and_scoot_to_cover.fbx"


const RAW: = "res://_source/anims/actorcore_scoot/hit-and-scoot-to-cover.fbx"

const BAKED: = "res://Assets/scoot_takes/scoot_takes.res"
const ROOT_BONE: = "Root"

const FIRST: = 1.0 / 60.0

const IN_FROM: = 2.45
const LOOP: = Vector2(6.17, 7.52)
const END: = 11.48

const SEAM: = 0.32

const RATE: = 60.0
const ORDER: Array[String] = ["in", "push", "out", "in_m", "push_m", "out_m"]

const KEEP_REF: = "walking_gun"







const RIFLE_FROM: = 2.6
const RIFLE_DOWN: = 9.4

const REAXE: = Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))

const MIRROR_X: = Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1))




static var enabled: = not UserArgs.args.has("--noscoottake")



class Row extends RefCounted:
	var key: = ""
	var index: = 0

	var clip: = &""

	var length: = 0.0
	var loop: = false
	var from: = 0.0
	var n: = 0



	var path: = PackedVector3Array()
	var arc: = PackedFloat32Array()
	var hips_y: = PackedFloat32Array()
	var axis: = PackedFloat32Array()
	var twist: = PackedFloat32Array()


	var feat: Array = []

	var travel: = 0.0
	var lap: = Vector3.ZERO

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

	func _a(c: PackedFloat32Array, p: float) -> float:
		if n < 2 or c.size() != n:
			return 0.0
		var x: = _x(p)
		var i: = int(x)
		if i >= n - 1:
			return c[n - 1]
		return c[i] + wrapf(c[i + 1] - c[i], - PI, PI) * (x - float(i))

	func _v(c: PackedVector3Array, p: float) -> Vector3:
		if n < 2 or c.size() != n:
			return Vector3.ZERO
		var x: = _x(p)
		var i: = int(x)
		if i >= n - 1:
			return c[n - 1]
		return c[i].lerp(c[i + 1], x - float(i))


	func path_at(p: float) -> Vector3:
		if loop:
			var laps: = floorf(p)
			return lap * laps + _v(path, p - laps)
		return _v(path, p)

	func arc_at(p: float) -> float:
		if loop:
			var laps: = floorf(p)
			return laps * float(arc[n - 1] if n > 0 else 0.0) + _f(arc, p - laps)
		return _f(arc, p)

	func hips_at(p: float) -> float:
		return _f(hips_y, p)

	func axis_at(p: float) -> float:
		return _a(axis, p)

	func twist_at(p: float) -> float:
		return _a(twist, p)


	func phase_of(src_t: float) -> float:
		return clampf((src_t - from) / maxf(length, 0.01), 0.0, 1.0)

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


	func best_phase(target: PackedVector3Array, p0: float, p1: float) -> float:
		var m: = feat.size()
		if m == 0 or target.is_empty():
			return p0
		var best: = p0
		var best_d: = INF
		var i0: = clampi(int(floor(p0 * float(m - 1))), 0, m - 1)
		var i1: = clampi(int(ceil(p1 * float(m - 1))), 0, m - 1)
		for i in range(i0, i1 + 1):
			var d: = FluidTake.pose_distance(feat[i], target)
			if d < best_d:
				best_d = d
				best = float(i) / float(m - 1)
		return best


static var _rows: Array[Row] = []
static var _by_key: = {}
static var _lib: AnimationLibrary = null
static var _built: = false
static var _summary: = "no scoot takes"

static var turn: = 0.0
static var loop_window: = Vector2.ZERO


static var kr: = Quaternion.IDENTITY
static var kr_m: = Quaternion.IDENTITY
static var kr_stray: = Vector2.ZERO



static func rows() -> Array[Row]:
	if _built:
		return _rows
	_built = true
	if not enabled:
		_summary = "scoot takes off (asked for with --scoottake)"
		return _rows
	if not ResourceLoader.exists(BAKED):
		_summary = "scoot takes not baked (tools/bake_scoot_take.gd)"
		return _rows
	_lib = load(BAKED) as AnimationLibrary
	if _lib == null:
		_summary = "scoot takes: %s would not load" % BAKED
		return _rows
	var meta: Dictionary = _lib.get_meta(&"rows", {})
	turn = float(_lib.get_meta(&"turn", 0.0))
	loop_window = _lib.get_meta(&"loop", Vector2.ZERO)
	kr = _lib.get_meta(&"kr", Quaternion.IDENTITY)
	kr_m = _lib.get_meta(&"kr_m", Quaternion.IDENTITY)
	kr_stray = _lib.get_meta(&"kr_stray", Vector2.ZERO)
	for i in ORDER.size():
		var key: = ORDER[i]
		var m: Dictionary = meta.get(key, {})
		var clip: = StringName("scoot_" + key)
		if m.is_empty() or not _lib.has_animation(clip):
			continue
		var r: = Row.new()
		r.key = key
		r.index = i
		r.clip = clip
		r.length = float(m.get("length", _lib.get_animation(clip).length))
		r.loop = bool(m.get("loop", false))
		r.from = float(m.get("from", 0.0))
		r.path = m.get("path", PackedVector3Array())
		r.arc = m.get("arc", PackedFloat32Array())
		r.hips_y = m.get("hips_y", PackedFloat32Array())
		r.axis = m.get("axis", PackedFloat32Array())
		r.twist = m.get("twist", PackedFloat32Array())
		r.feat = m.get("feat", [])
		r.n = r.path.size()
		r.travel = float(m.get("travel", 0.0))
		r.lap = m.get("lap", Vector3.ZERO)
		_rows.append(r)
		_by_key[key] = r
	_summary = "%d of %d scoot takes" % [_rows.size(), ORDER.size()]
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
		push_error("scoot take: cannot load " + FILE)
		return out
	var take_name: = String(source_take(lib))
	var src_len: = lib.get_animation(take_name).length
	var hips: int = rig.bones["Hips"]
	var windows: = {"in": Vector2(IN_FROM, LOOP.x), "push": LOOP, "out": Vector2(LOOP.y, minf(END, src_len))}
	var meta: = {}
	var t_turn: = 0.0
	var raw: = RawTake.open(RAW)
	if raw == null:
		push_error("scoot take: cannot read the raw file for the M4 (%s)" % RAW)
		return out

	var guns: Array[Basis] = []
	for side: String in ["", "_m"]:
		var mirror: = side == "_m"
		var whole: = FluidTake.prepare("scoot_whole" + side, FILE, Vector2(FIRST, src_len), {
			"take": take_name, "root_bone": ROOT_BONE, "root": FluidTake.Root.KEEP, "mirror": mirror})
		if whole == null:
			return out
		var tracks: = rig.tracks_of(whole.anim)

		var g0: = rig.pose(whole.anim, tracks, LOOP.x)
		var g1: = rig.pose(whole.anim, tracks, LOOP.y)
		var way: Vector3 = (g1[hips] as Transform3D).origin - (g0[hips] as Transform3D).origin
		way.y = 0.0
		if way.length() < 0.15:
			push_error("scoot take: the loop goes nowhere (%.2f m): is its root bone mapped?" % way.length())
			return out
		way = way.normalized()
		var turn_s: = PI - atan2(way.x, way.z)
		if not mirror:
			t_turn = turn_s

		var hand: int = rig.bones["LeftHand" if mirror else "RightHand"]
		var ks: Array[Quaternion] = []
		var tr: = RIFLE_FROM
		var k: = 0
		while tr <= RIFLE_DOWN - 0.1:
			var ours: Basis = (rig.pose(whole.anim, tracks, tr)[hand] as Transform3D).basis.orthonormalized()
			var gun: Basis
			if not mirror:
				gun = (raw.m4_at(tr).basis.orthonormalized() * REAXE).orthonormalized()
				guns.append(gun)
			else:
				gun = MIRROR_X * guns[mini(k, guns.size() - 1)] * MIRROR_X
			ks.append((ours.inverse() * gun).get_rotation_quaternion())
			tr += 0.1
			k += 1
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
		out.set_meta(&"kr_m" if mirror else &"kr", k_mean)
		if not mirror:
			out.set_meta(&"kr_stray", Vector2(sum / float(maxi(ks.size(), 1)), worst))
		for part: String in ["in", "push", "out"]:
			var key: = part + side
			var w: Vector2 = windows[part]
			var looped: = part == "push"
			var c: = FluidTake.prepare(key, FILE, w, {"take": take_name, "root_bone": ROOT_BONE, 
				"root": FluidTake.Root.STRIP, "loop": looped, "turn": turn_s, "mirror": mirror})
			if c == null:
				continue
			var clip: = StringName("scoot_" + key)
			var a: = c.bake(clip, keep)
			if a == null:
				continue
			if looped:
				var lead: = FluidTake.prepare(key + "_lead", FILE, Vector2(w.x - SEAM, w.x), {"take": take_name, 
					"root_bone": ROOT_BONE, "root": FluidTake.Root.STRIP, "loop": false, "turn": turn_s, 
					"mirror": mirror})
				var b: = lead.bake(&"lead", keep) if lead != null else null
				if b != null:
					_close_loop(a, b)
			out.add_animation(clip, a)
			var m: = _measure(whole, rig, tracks, w, turn_s, part == "in")
			m["length"] = c.length
			m["loop"] = c.loop
			m["from"] = c.from
			meta[key] = m
	raw.close()
	out.set_meta(&"rows", meta)
	out.set_meta(&"turn", t_turn)
	out.set_meta(&"loop", LOOP)
	out.set_meta(&"source", FILE)
	return out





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




static func _measure(whole: FluidTake, rig: FluidTake.Rig, tracks: Dictionary, w: Vector2, t_turn: float, 
		features: bool) -> Dictionary:
	var hips: int = rig.bones["Hips"]
	var head: int = rig.bones.get("Head", -1)
	var fb: = PackedInt32Array()
	for nm in FluidTake.FEATURE_BONES:
		fb.append(int(rig.bones.get(nm, -1)))
	var tb: = Basis(Vector3.UP, t_turn)
	var n: = maxi(int(ceil((w.y - w.x) * RATE)) + 1, 8)
	var path: = PackedVector3Array()
	var arc: = PackedFloat32Array()
	var hips_y: = PackedFloat32Array()
	var axis: = PackedFloat32Array()
	var twist: = PackedFloat32Array()
	var feat: Array = []
	path.resize(n)
	arc.resize(n)
	hips_y.resize(n)
	axis.resize(n)
	twist.resize(n)
	var spot0: = Vector3.ZERO
	var last: = Vector3.ZERO
	var along: = 0.0
	for k in n:
		var t: = lerpf(w.x, w.y, float(k) / float(n - 1))
		var g: = rig.pose(whole.anim, tracks, t)
		var hb: Transform3D = g[hips]
		var spot: Vector3 = tb * Vector3(hb.origin.x, 0.0, hb.origin.z)
		if k == 0:
			spot0 = spot
			last = spot
		along += spot.distance_to(last)
		last = spot
		path[k] = spot - spot0
		arc[k] = along
		hips_y[k] = hb.origin.y
		var hd: Vector3 = tb * (((g[head] as Transform3D).origin - hb.origin) if head >= 0 else Vector3.FORWARD)
		axis[k] = atan2(hd.x, hd.z)
		var tw: = FluidTake.twist_y((tb * hb.basis).orthonormalized())
		twist[k] = tw
		if features:
			var unturn: = Basis(Vector3.UP, - FluidTake.twist_y(hb.basis))
			var f: = PackedVector3Array()
			f.resize(fb.size() + 1)
			for j in fb.size():
				var b: int = fb[j]
				f[j] = Vector3.ZERO if b < 0 else unturn * ((g[b] as Transform3D).origin - hb.origin)
			f[fb.size()] = Vector3(0.0, hb.origin.y, 0.0)
			feat.append(f)
	var end: = path[n - 1]
	return {"path": path, "arc": arc, "hips_y": hips_y, "axis": axis, "twist": twist, "feat": feat, 
		"travel": Vector2(end.x, end.z).length(), "lap": Vector3(end.x, 0.0, end.z)}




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
		for nm in player.get_animation_list():
			if not String(nm).begins_with("0_"):
				r.anim = player.get_animation(nm)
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



static func describe() -> String:
	var out: = []
	out.append("the take turned %+.0f deg, the loop %.2f -> %.2f s of the file" % [rad_to_deg(turn), loop_window.x, 
		loop_window.y])
	for key in ORDER:
		var r: Row = row(key)
		if r == null:
			out.append("%-5s MISSING" % key)
			continue
		var e: = r.path_at(1.0)
		out.append("%-5s %5.2f s %s  goes %.2f m (to x %+.2f z %+.2f), along %.2f m  pelvis %.2f -> %.2f m  body line %+.0f -> %+.0f deg"
			%[key, r.length, "loop" if r.loop else "once", r.travel, e.x, e.z, r.arc_at(0.999), 
				r.hips_at(0.0), r.hips_at(1.0), rad_to_deg(r.axis_at(0.0)), rad_to_deg(r.axis_at(1.0))])
	return "\n".join(out)
