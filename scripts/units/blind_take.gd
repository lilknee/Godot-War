class_name BlindTake
extends RefCounted




















































const FILE: = "res://Assets/blind_takes/cover_kneel_shoot_and_surrender.fbx"

const RAW: = "res://_source/anims/actorcore_blindfire/Combination/cover-kneel-shoot-and-surrender/cover-kneel-shoot-and-surrender.fbx"

const BAKED: = "res://Assets/blind_takes/blind_takes.res"
const ROOT_BONE: = "Root"

const FIRST: = 1.0 / 60.0


const SETS: Array[Dictionary] = [
	{"up": Vector2(2.05, 2.85), "fire": Vector2(2.85, 4.35), "down": Vector2(4.35, 4.95)}, 
	{"up": Vector2(5.0, 5.65), "fire": Vector2(5.65, 9.55), "down": Vector2(9.55, 10.15)}, 
]

const ROOT_AT_T: = 2.05

const LOOP_IN: = Vector2(5.7, 9.5)
const LOOP_LEN: = Vector2(1.6, 3.6)

const RATE: = 60.0

const ORDER: Array[String] = ["up1", "fire1", "down1", "up2", "fire2", "down2", "loop", "hold", "cycle"]






const CYCLE_A: = Vector2(0.3, 2.0)
const CYCLE_B: = Vector2(9.4, 10.2)







const REST_B: = Vector2(4.7, 5.05)
const SPLICE_IN: = Vector2(4.25, 4.5)
const SPLICE_OUT: = Vector2(6.8, 9.55)
const SPLICE_XF: = 0.25



const HOLD: = Vector2(0.25, 2.05)

const KEEP_REF: = "walking_gun"

const REAXE: = Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))





static var enabled: = not UserArgs.args.has("--noblindtake")



class Row extends RefCounted:
	var key: = ""
	var index: = 0
	var clip: = &""

	var part: = ""
	var set_n: = 0
	var length: = 0.0
	var loop: = false
	var n: = 0


	var wrist: = PackedVector3Array()
	var rifle: = PackedVector4Array()
	var chest: = PackedVector4Array()
	var chest_p: = PackedVector3Array()
	var lwrist: = PackedVector3Array()
	var hips_y: = PackedFloat32Array()
	var head_y: = PackedFloat32Array()

	var from: = 0.0


	var entry_t: = 0.0
	var cut_t: = 0.0

	func _x(t: float) -> float:
		var u: = fposmod(t, length) / length if loop else clampf(t / maxf(length, 0.0001), 0.0, 1.0)
		return u * float(n - 1)

	func wrist_at(t: float) -> Vector3:
		if n < 2:
			return Vector3.ZERO
		var x: = _x(t)
		var i: = mini(int(x), n - 2)
		return wrist[i].lerp(wrist[i + 1], x - float(i))

	func lwrist_at(t: float) -> Vector3:
		if n < 2 or lwrist.size() != n:
			return Vector3.ZERO
		var x: = _x(t)
		var i: = mini(int(x), n - 2)
		return lwrist[i].lerp(lwrist[i + 1], x - float(i))

	func chest_p_at(t: float) -> Vector3:
		if n < 2:
			return Vector3.ZERO
		var x: = _x(t)
		var i: = mini(int(x), n - 2)
		return chest_p[i].lerp(chest_p[i + 1], x - float(i))

	func rifle_at(t: float) -> Quaternion:
		return _q(rifle, t)

	func chest_at(t: float) -> Quaternion:
		return _q(chest, t)

	func _q(c: PackedVector4Array, t: float) -> Quaternion:
		if n < 2 or c.size() != n:
			return Quaternion.IDENTITY
		var x: = _x(t)
		var i: = mini(int(x), n - 2)
		var a: = Quaternion(c[i].x, c[i].y, c[i].z, c[i].w)
		var b: = Quaternion(c[i + 1].x, c[i + 1].y, c[i + 1].z, c[i + 1].w)
		return a.slerp(b, x - float(i))

	func hips_at(t: float) -> float:
		if n < 2:
			return 0.0
		var x: = _x(t)
		var i: = mini(int(x), n - 2)
		return lerpf(hips_y[i], hips_y[i + 1], x - float(i))


static var _rows: Array[Row] = []
static var _by_key: = {}
static var _lib: AnimationLibrary = null
static var _built: = false
static var _summary: = "no blind fire takes"


static var kr: = Quaternion.IDENTITY
static var k_stray: = Vector2.ZERO
static var turn: = 0.0
static var loop_window: = Vector2.ZERO

static var pitch: = 0.0


static var cycle_win: = Vector2.ZERO
static var c_fire: Array[Vector2] = []
static var c_down: Array[Vector2] = []
static var c_up: Array[Vector2] = []
static var c_entry: = PackedFloat32Array([0.0, 0.0])
static var c_cut: = PackedFloat32Array([0.0, 0.0])



static var muzzle_lo: = 1.05
static var chest_lo: = 0.85



static func rows() -> Array[Row]:
	if _built:
		return _rows
	_built = true
	if not enabled:
		_summary = "blind fire takes off (asked for with --blindtake while being built)"
		return _rows
	if not ResourceLoader.exists(BAKED):
		_summary = "blind fire takes not baked (tools/bake_blind_take.gd)"
		return _rows
	_lib = load(BAKED) as AnimationLibrary
	if _lib == null:
		_summary = "blind fire takes: %s would not load" % BAKED
		return _rows
	var meta: Dictionary = _lib.get_meta(&"rows", {})
	kr = _lib.get_meta(&"kr", Quaternion.IDENTITY)
	k_stray = _lib.get_meta(&"k_stray", Vector2.ZERO)
	turn = float(_lib.get_meta(&"turn", 0.0))
	loop_window = _lib.get_meta(&"loop", Vector2.ZERO)
	pitch = float(_lib.get_meta(&"pitch", 0.0))
	muzzle_lo = float(_lib.get_meta(&"muzzle_lo", muzzle_lo))
	chest_lo = float(_lib.get_meta(&"chest_lo", chest_lo))
	cycle_win = _lib.get_meta(&"cycle", Vector2.ZERO)
	for i in ORDER.size():
		var key: = ORDER[i]
		var m: Dictionary = meta.get(key, {})
		var clip: = StringName("blind_" + key)
		if m.is_empty() or not _lib.has_animation(clip):
			continue
		var r: = Row.new()
		r.key = key
		r.index = i
		r.clip = clip
		r.part = key.rstrip("12")
		r.set_n = 2 if key == "loop" else int(key.right(1))
		r.length = float(m.get("length", _lib.get_animation(clip).length))
		r.loop = bool(m.get("loop", false))
		r.wrist = m.get("wrist", PackedVector3Array())
		r.lwrist = m.get("lwrist", PackedVector3Array())
		r.rifle = m.get("rifle", PackedVector4Array())
		r.chest = m.get("chest", PackedVector4Array())
		r.chest_p = m.get("chest_p", PackedVector3Array())
		r.hips_y = m.get("hips_y", PackedFloat32Array())
		r.head_y = m.get("head_y", PackedFloat32Array())
		r.n = r.wrist.size()
		r.from = float(m.get("from", 0.0))
		r.entry_t = float(m.get("entry_t", 0.0))
		r.cut_t = float(m.get("cut_t", r.length))
		_rows.append(r)
		_by_key[key] = r
	_summary = "%d of %d blind fire takes" % [_rows.size(), ORDER.size()]

	c_fire.assign(_lib.get_meta(&"c_fire", []))
	c_down.assign(_lib.get_meta(&"c_down", []))
	c_up.assign(_lib.get_meta(&"c_up", []))
	c_entry = _lib.get_meta(&"c_entry", PackedFloat32Array([0.0, 0.0]))
	c_cut = _lib.get_meta(&"c_cut", PackedFloat32Array([0.0, 0.0]))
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



static func clip(key: String) -> Animation:
	rows()
	return _lib.get_animation(StringName("blind_" + key)) if _lib != null else null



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
		var mc: = mirror_clip(r.clip)
		if _lib.has_animation(mc) and not lib.has_animation(mc):
			lib.add_animation(mc, _lib.get_animation(mc))













const MIRROR: = "_m"


static func mirror_clip(clip: StringName) -> StringName:
	return StringName(String(clip) + MIRROR)



static var _mirrors: = -1


static func has_mirrors() -> bool:
	if _mirrors >= 0:
		return _mirrors == 1
	rows()
	_mirrors = 1 if _lib != null and not _rows.is_empty() else 0
	for r in _rows:
		if not _lib.has_animation(mirror_clip(r.clip)):
			_mirrors = 0
	return _mirrors == 1



static func other_side(bone: String) -> String:
	if bone.contains("Left"):
		return bone.replace("Left", "Right")
	if bone.contains("Right"):
		return bone.replace("Right", "Left")
	return bone



static func mirrored(a: Animation) -> Animation:
	var out: = Animation.new()
	out.length = a.length
	out.loop_mode = a.loop_mode
	out.step = a.step
	for tr in a.get_track_count():
		var ty: = a.track_get_type(tr)
		var path: = str(a.track_get_path(tr))
		var node: = path.get_slice(":", 0)
		var bone: = path.get_slice(":", 1)
		var nt: = out.add_track(ty)
		out.track_set_path(nt, NodePath(node + ":" + other_side(bone)))
		out.track_set_interpolation_type(nt, a.track_get_interpolation_type(tr))
		out.track_set_interpolation_loop_wrap(nt, a.track_get_interpolation_loop_wrap(tr))
		for k in a.track_get_key_count(tr):
			var kt: = a.track_get_key_time(tr, k)
			var v = a.track_get_key_value(tr, k)
			match ty:
				Animation.TYPE_ROTATION_3D:
					var q: Quaternion = v
					out.rotation_track_insert_key(nt, kt, Quaternion(q.x, - q.y, - q.z, q.w))
				Animation.TYPE_POSITION_3D:
					var at: Vector3 = v
					out.position_track_insert_key(nt, kt, Vector3( - at.x, at.y, at.z))
				Animation.TYPE_SCALE_3D:
					out.scale_track_insert_key(nt, kt, v)
				_:
					out.track_insert_key(nt, kt, v, a.track_get_key_transition(tr, k))
	return out



static func add_mirrors(lib: AnimationLibrary) -> int:
	var made: = 0
	for key in ORDER:
		var clip: = StringName("blind_" + key)
		if not lib.has_animation(clip):
			continue
		var mc: = mirror_clip(clip)
		if lib.has_animation(mc):
			lib.remove_animation(mc)
		lib.add_animation(mc, mirrored(lib.get_animation(clip)))
		made += 1
	return made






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
		push_error("blind take: cannot load " + FILE)
		return out
	var take_name: = String(source_take(lib))
	var src_len: = lib.get_animation(take_name).length
	var whole: = FluidTake.prepare("blind_whole", FILE, Vector2(FIRST, src_len), {
		"take": take_name, "root_bone": ROOT_BONE, "root": FluidTake.Root.KEEP})
	if whole == null:
		return out
	var tracks: = rig.tracks_of(whole.anim)
	var hips_pos: int = tracks.pos.get("Hips", -1)
	if hips_pos < 0:
		push_error("blind take: no pelvis track")
		return out
	var root_at: Vector3 = whole.anim.position_track_interpolate(hips_pos, ROOT_AT_T)
	var rh: int = rig.bones["RightHand"]


	var raw: = RawTake.open(RAW)
	if raw == null:
		push_error("blind take: cannot read the raw file for the M4 (%s)" % RAW)
		return out
	var ks: Array[Quaternion] = []
	for s in SETS:
		var w: Vector2 = s.fire
		var t: = w.x + 0.1
		while t <= w.y - 0.1:
			var ours: Basis = (rig.pose(whole.anim, tracks, t)[rh] as Transform3D).basis.orthonormalized()
			var m4: = raw.m4_at(t).basis.orthonormalized()
			ks.append((ours.inverse() * m4).get_rotation_quaternion())
			t += 0.1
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
	raw.close()
	var kr_q: = (Basis(k_mean) * REAXE).get_rotation_quaternion()


	var yaw_sum: = 0.0
	var pitch_sum: = 0.0
	var yaw_n: = 0
	for s in SETS:
		var w: Vector2 = s.fire
		var t: = w.x
		while t <= w.y:
			var hb: Basis = (rig.pose(whole.anim, tracks, t)[rh] as Transform3D).basis.orthonormalized()
			var bore: = (hb * Basis(kr_q)).z
			yaw_sum += atan2(bore.x, bore.z)
			pitch_sum += asin(clampf(bore.y, -1.0, 1.0))
			yaw_n += 1
			t += 1.0 / 30.0
	var turn_r: = - yaw_sum / float(maxi(yaw_n, 1))
	var pitch_r: = pitch_sum / float(maxi(yaw_n, 1))


	var loop_w: = find_loop(whole.anim, rig, kr_q)

	var windows: = {}
	for i in SETS.size():
		var s: Dictionary = SETS[i]
		windows["up%d" % (i + 1)] = s.up
		windows["fire%d" % (i + 1)] = s.fire
		windows["down%d" % (i + 1)] = s.down
	windows["loop"] = loop_w
	windows["hold"] = HOLD
	windows["cycle"] = Vector2(0.3, 2.05)
	var meta: = {}


	var ra: = find_cycle(whole.anim, rig, kr_q, Vector2(0.3, 2.05), REST_B)
	var sp: = find_cycle(whole.anim, rig, kr_q, SPLICE_IN, SPLICE_OUT)
	var segs: = [[ra.x, ra.y, 0.0], [ra.y, sp.y, 0.0], [sp.x, ra.y, SPLICE_XF]]
	for key: String in ORDER:
		var w: Vector2 = windows[key]
		var is_loop: = key == "loop" or key == "hold" or key == "cycle"
		var c: = FluidTake.prepare(key, FILE, w, {"take": take_name, "root_bone": ROOT_BONE, 
			"root": FluidTake.Root.STRIP, "loop": is_loop, "turn": turn_r})
		if c == null:
			continue
		var clip: = StringName("blind_" + key)
		var a: = bake_composite(whole, segs, keep, turn_r, RATE, clip) if key == "cycle" else bake_at(c, clip, keep, RATE)
		if a == null:
			continue
		if is_loop and key != "cycle":
			_close_loop(a, rig)
		out.add_animation(clip, a)
		var m: = _measure(a, rig, Basis(kr_q))
		m["length"] = a.length
		m["loop"] = is_loop
		m["from"] = c.from

		if key.begins_with("up") or key.begins_with("down"):
			m[("entry_t" if key.begins_with("up") else "cut_t")] = _past_chest(m, c.length, key.begins_with("up"))
		meta[key] = m

	var mlo: = INF
	var clo: = INF
	for key in ["fire1", "fire2", "loop"]:
		var m: Dictionary = meta.get(key, {})
		var wr: PackedVector3Array = m.get("wrist", PackedVector3Array())
		var rq: PackedVector4Array = m.get("rifle", PackedVector4Array())
		var cp: PackedVector3Array = m.get("chest_p", PackedVector3Array())
		for i in wr.size():
			var b: = Basis(Quaternion(rq[i].x, rq[i].y, rq[i].z, rq[i].w))
			mlo = minf(mlo, (wr[i] + b * (Vector3(0.0, 0.03, 0.55) - SoldierPose.GRIP_R)).y)
			clo = minf(clo, cp[i].y)


	var la: = ra.y - ra.x
	var lb: = sp.y - ra.y
	var up1: Dictionary = meta.get("up1", {})
	var up2: Dictionary = meta.get("up2", {})
	var dn1: Dictionary = meta.get("down1", {})
	var s1: Dictionary = SETS[0]
	var s2: Dictionary = SETS[1]
	var o1: = - ra.x
	var o2: = la - ra.y
	var c_fire: = [Vector2((s1.fire as Vector2).x + o1, (s1.fire as Vector2).y + o1), 
		Vector2((s2.fire as Vector2).x + o2, la + lb - SPLICE_XF)]
	var c_down: = [Vector2((s1.down as Vector2).x + o1, la), Vector2(la + lb - SPLICE_XF, la + lb + (ra.y - sp.x))]
	var c_up: = [Vector2((s1.up as Vector2).x + o1, (s1.up as Vector2).y + o1), 
		Vector2((s2.up as Vector2).x + o2, (s2.up as Vector2).y + o2)]
	var cut1: = float(dn1.get("cut_t", 0.13))
	out.set_meta(&"cycle", Vector2(ra.x, ra.y))
	out.set_meta(&"cycle_splice", Vector2(sp.x, sp.y))
	out.set_meta(&"cycle_d", Vector2(ra.z, sp.z))
	out.set_meta(&"c_fire", c_fire)
	out.set_meta(&"c_down", c_down)
	out.set_meta(&"c_up", c_up)
	out.set_meta(&"c_entry", PackedFloat32Array([(s1.up as Vector2).x + float(up1.get("entry_t", 0.0)) + o1, 
		(s2.up as Vector2).x + float(up2.get("entry_t", 0.0)) + o2]))
	out.set_meta(&"c_cut", PackedFloat32Array([(s1.down as Vector2).x + o1 + cut1, 
		la + lb + ((s1.down as Vector2).x - sp.x) + cut1]))
	out.set_meta(&"muzzle_lo", mlo)
	out.set_meta(&"chest_lo", clo)
	out.set_meta(&"rows", meta)
	out.set_meta(&"kr", kr_q)
	out.set_meta(&"k_stray", Vector2(sum / float(maxi(ks.size(), 1)), worst))
	out.set_meta(&"turn", turn_r)
	out.set_meta(&"pitch", pitch_r)
	out.set_meta(&"loop", loop_w)
	out.set_meta(&"source", FILE)
	return out




static func bake_at(c: FluidTake, clip: StringName, keep: Dictionary, rate: float) -> Animation:
	var base: = c.bake(clip, keep)
	if base == null or rate <= FluidTake.SAMPLE_FPS + 0.5:
		return base


	var rig: = FluidTake.Rig.shared()
	var tracks: = rig.tracks_of(c.anim)
	var a: = Animation.new()
	a.length = c.length
	a.loop_mode = base.loop_mode
	a.step = 1.0 / rate
	var steps: = maxi(2, int(ceil(c.length * rate)) + 1)
	var hips_rest: Vector3 = rig.rest[rig.bones["Hips"]].origin
	var hips_pos: int = tracks.pos.get("Hips", -1)
	var start: Vector3 = (c.root_at if c.root_at.is_finite() else
		c.anim.position_track_interpolate(hips_pos, c.from)) * c.motion_scale
	for tr in base.get_track_count():
		var path: = base.track_get_path(tr)
		var bone: = str(path).get_slice(":", 1)
		var ty: = base.track_get_type(tr)
		var nt: = a.add_track(ty)
		a.track_set_path(nt, path)
		var src_rot: int = tracks.rot.get(bone, -1)
		var rest_q: Quaternion = rig.rest[rig.bones[bone]].basis.get_rotation_quaternion()
		for k in steps:
			var u: = float(k) / float(steps - 1)
			var t: = c.length * u
			var st: = c.from + c.length * u
			if ty == Animation.TYPE_ROTATION_3D:
				var q: Quaternion = c.anim.rotation_track_interpolate(src_rot, st) if src_rot >= 0 else rest_q
				if bone == "Hips" and c.turn != 0.0:
					q = Quaternion(Vector3.UP, c.turn) * q


				if src_rot >= 0 and c.foot_deg != 0.0:
					q = FluidTake.fix_foot(bone, q, c.foot_deg)
				a.rotation_track_insert_key(nt, t, q.normalized())
			elif ty == Animation.TYPE_POSITION_3D:
				var v: = hips_rest
				if hips_pos >= 0:
					var mp: Vector3 = c.anim.position_track_interpolate(hips_pos, st) * c.motion_scale
					v.y = mp.y
					if c.root_mode == FluidTake.Root.KEEP:
						var kept: = Basis(Vector3.UP, c.turn) * Vector3(mp.x - start.x, 0.0, mp.z - start.z)
						v.x = hips_rest.x + kept.x
						v.z = hips_rest.z + kept.z
				a.position_track_insert_key(nt, t, v / c.motion_scale)
	return a






static func bake_composite(whole: FluidTake, segs: Array, keep: Dictionary, turn_r: float, rate: float, 
		clip: StringName) -> Animation:
	var rig: = FluidTake.Rig.shared()
	var tracks: = rig.tracks_of(whole.anim)
	var starts: = PackedFloat32Array()
	var total: = 0.0
	for sg: Array in segs:
		starts.append(total)
		total += float(sg[1]) - float(sg[0])
	var a: = Animation.new()
	a.length = total
	a.loop_mode = Animation.LOOP_LINEAR
	a.step = 1.0 / rate
	var steps: = maxi(2, int(ceil(total * rate)) + 1)
	var hips_rest: Vector3 = rig.rest[rig.bones["Hips"]].origin
	var hips_pos: int = tracks.pos.get("Hips", -1)

	var srcs: Array = []
	for k in steps:
		var u: = total * float(k) / float(steps - 1)
		var i: = segs.size() - 1
		for j in segs.size():
			if u < starts[j] + float(segs[j][1]) - float(segs[j][0]):
				i = j
				break
		var here: = float(segs[i][0]) + (u - starts[i])
		var pair: = [[here, 1.0]]
		if i + 1 < segs.size() and float(segs[i + 1][2]) > 0.0:
			var xf: = float(segs[i + 1][2])
			var t_in: = starts[i + 1]
			if u >= t_in - xf:
				var w: = clampf((u - (t_in - xf)) / xf, 0.0, 1.0)
				w = w * w * (3.0 - 2.0 * w)
				pair = [[here, 1.0 - w], [float(segs[i + 1][0]) - (t_in - u), w]]
		srcs.append(pair)
	for bone in keep:
		if not rig.bones.has(bone):
			continue
		var src_rot: int = tracks.rot.get(bone, -1)
		var is_hips: bool = bone == "Hips"
		if src_rot < 0 and not is_hips:
			continue
		var rt: = a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(rt, "%GeneralSkeleton:" + bone)
		var pt: = -1
		if is_hips:
			pt = a.add_track(Animation.TYPE_POSITION_3D)
			a.track_set_path(pt, "%GeneralSkeleton:Hips")
		var rest_q: Quaternion = rig.rest[rig.bones[bone]].basis.get_rotation_quaternion()
		for k in steps:
			var t: = total * float(k) / float(steps - 1)
			var pair: Array = srcs[k]
			var q: = Quaternion.IDENTITY
			var y: = 0.0
			for n in pair.size():
				var st: = float(pair[n][0])
				var wt: = float(pair[n][1])
				var qs: Quaternion = whole.anim.rotation_track_interpolate(src_rot, st) if src_rot >= 0 else rest_q
				q = qs if n == 0 else q.slerp(qs, wt)
				if is_hips and hips_pos >= 0:
					var yy: = (whole.anim.position_track_interpolate(hips_pos, st) * whole.motion_scale).y
					y = yy if n == 0 else lerpf(y, yy, wt)
			if is_hips and turn_r != 0.0:
				q = Quaternion(Vector3.UP, turn_r) * q

			if src_rot >= 0 and whole.foot_deg != 0.0:
				q = FluidTake.fix_foot(bone, q, whole.foot_deg)
			a.rotation_track_insert_key(rt, t, q.normalized())
			if pt >= 0:
				var v: = hips_rest
				if hips_pos >= 0:
					v.y = y
				a.position_track_insert_key(pt, t, v / whole.motion_scale)
	_close_loop(a, rig)
	return a




static func _measure(a: Animation, rig: FluidTake.Rig, kr_b: Basis) -> Dictionary:
	var tr: = rig.tracks_of(a)
	var rh: int = rig.bones["RightHand"]
	var lh: int = rig.bones["LeftHand"]
	var ch: int = rig.bones.get("UpperChest", rig.bones.get("Chest", -1))
	var hp: int = rig.bones["Hips"]
	var hd: int = rig.bones["Head"]
	var n: = maxi(2, int(ceil(a.length * RATE)) + 1)
	var wrist: = PackedVector3Array()
	var lwrist: = PackedVector3Array()
	var rifle: = PackedVector4Array()
	var chest: = PackedVector4Array()
	var chest_p: = PackedVector3Array()
	var hips_y: = PackedFloat32Array()
	var head_y: = PackedFloat32Array()
	for k in n:
		var t: = a.length * float(k) / float(n - 1)
		var g: = rig.pose(a, tr, t)
		var hand: Transform3D = g[rh]
		wrist.append(hand.origin)
		lwrist.append((g[lh] as Transform3D).origin)
		var q: = (hand.basis.orthonormalized() * kr_b).get_rotation_quaternion()
		rifle.append(Vector4(q.x, q.y, q.z, q.w))
		var cq: = (g[ch] as Transform3D).basis.orthonormalized().get_rotation_quaternion()
		chest.append(Vector4(cq.x, cq.y, cq.z, cq.w))
		chest_p.append((g[ch] as Transform3D).origin)
		hips_y.append((g[hp] as Transform3D).origin.y)
		head_y.append((g[hd] as Transform3D).origin.y)
	return {"wrist": wrist, "lwrist": lwrist, "rifle": rifle, "chest": chest, "chest_p": chest_p, 
		"hips_y": hips_y, "head_y": head_y}





static func _past_chest(m: Dictionary, length: float, up: bool) -> float:
	var wr: PackedVector3Array = m.get("wrist", PackedVector3Array())
	var rq: PackedVector4Array = m.get("rifle", PackedVector4Array())
	var cp: PackedVector3Array = m.get("chest_p", PackedVector3Array())
	var n: = wr.size()
	if n < 2:
		return 0.0 if up else length
	for i in n:
		var b: = Basis(Quaternion(rq[i].x, rq[i].y, rq[i].z, rq[i].w))
		var mz: = wr[i] + b * (Vector3(0.0, 0.03, 0.55) - SoldierPose.GRIP_R)
		if (up and mz.y >= cp[i].y) or ( not up and mz.y <= cp[i].y):
			return length * float(i) / float(n - 1)
	return 0.0 if up else length







static func find_cycle(anim: Animation, rig: FluidTake.Rig, kr_q: Quaternion, wa: = CYCLE_A, wb: = CYCLE_B) -> Vector3:
	var tracks: = rig.tracks_of(anim)
	var hips: int = rig.bones["Hips"]
	var rh: int = rig.bones["RightHand"]
	var fb: = PackedInt32Array()
	for nm in FluidTake.FEATURE_BONES:
		fb.append(int(rig.bones.get(nm, -1)))
	var step: = 1.0 / 60.0
	var lead: = 6
	var feat: = func(t: float) -> PackedVector3Array:
		var g: = rig.pose(anim, tracks, t)
		var hb: Transform3D = g[hips]
		var f: = PackedVector3Array()
		f.resize(fb.size() + 3)
		for j in fb.size():
			var b: int = fb[j]
			f[j] = Vector3.ZERO if b < 0 else (g[b] as Transform3D).origin - hb.origin
		f[fb.size()] = Vector3(0.0, hb.origin.y, 0.0)
		var hand: Transform3D = g[rh]
		var rb: = hand.basis.orthonormalized() * Basis(kr_q)
		f[fb.size() + 1] = rb.z * 0.5
		f[fb.size() + 2] = hand.origin - hb.origin + rb * Vector3(0.0, 0.03, 0.55)
		return f
	var fa: Array[PackedVector3Array] = []
	var ta: = PackedFloat32Array()
	var t: = wa.x
	while t <= wa.y + 0.0001:
		fa.append(feat.call(t))
		ta.append(t)
		t += step
	var fbv: Array[PackedVector3Array] = []
	var tb: = PackedFloat32Array()
	t = wb.x - float(lead) * step
	while t <= wb.y + 0.0001:
		fbv.append(feat.call(t))
		tb.append(t)
		t += step
	var best: = Vector3(0.0, 0.0, INF)
	for i in range(0, fa.size() - lead):
		for j in range(lead, fbv.size()):
			if tb[j] < wb.x:
				continue
			var d: = FluidTake.pose_distance(fa[i], fbv[j])

			var ahead: = PackedVector3Array()
			ahead.resize(fa[i].size())
			for k in fa[i].size():
				ahead[k] = fbv[j][k] + (fbv[j][k] - fbv[j - lead][k])
			d += 0.5 * FluidTake.pose_distance(fa[i + lead], ahead)
			if d < best.z:
				best = Vector3(ta[i], tb[j], d)
	return best





static func find_loop(anim: Animation, rig: FluidTake.Rig, kr_q: Quaternion) -> Vector2:
	var tracks: = rig.tracks_of(anim)
	var hips: int = rig.bones["Hips"]
	var rh: int = rig.bones["RightHand"]
	var fb: = PackedInt32Array()
	for nm in FluidTake.FEATURE_BONES:
		fb.append(int(rig.bones.get(nm, -1)))
	var step: = 1.0 / 30.0
	var feats: Array[PackedVector3Array] = []
	var bores: Array[Vector3] = []
	var times: = PackedFloat32Array()
	var t: = LOOP_IN.x
	while t <= LOOP_IN.y:
		var g: = rig.pose(anim, tracks, t)
		var hb: Transform3D = g[hips]
		var f: = PackedVector3Array()
		f.resize(fb.size() + 1)
		for j in fb.size():
			var b: int = fb[j]
			f[j] = Vector3.ZERO if b < 0 else (g[b] as Transform3D).origin - hb.origin
		f[fb.size()] = Vector3(0.0, hb.origin.y, 0.0)
		feats.append(f)
		bores.append(((g[rh] as Transform3D).basis.orthonormalized() * Basis(kr_q)).z)
		times.append(t)
		t += step
	var best: = Vector2.ZERO
	var best_d: = INF
	var lead: = 3
	for i in feats.size():
		for j in range(i + 1, feats.size() - lead):
			var span: = times[j] - times[i]
			if span < LOOP_LEN.x:
				continue
			if span > LOOP_LEN.y:
				break
			var d: = FluidTake.pose_distance(feats[i], feats[j])\
			+ FluidTake.pose_distance(feats[i + lead], feats[j + lead])\
			+ 0.5 * (bores[i] - bores[j]).length()
			if d < best_d:
				best_d = d
				best = Vector2(times[i], times[j])
	return best




static func _close_loop(a: Animation, rig: FluidTake.Rig) -> void :
	var ease_s: = 0.3
	for tr in a.get_track_count():
		var kc: = a.track_get_key_count(tr)
		if kc < 3:
			continue
		var t_end: = a.track_get_key_time(tr, kc - 1)
		match a.track_get_type(tr):
			Animation.TYPE_ROTATION_3D:
				var q0: Quaternion = a.track_get_key_value(tr, 0)
				var q1: Quaternion = a.track_get_key_value(tr, kc - 1)
				var fix: = q0 * q1.inverse()
				for k in kc:
					var tk: = a.track_get_key_time(tr, k)
					var u: = clampf((tk - (t_end - ease_s)) / ease_s, 0.0, 1.0)
					if u <= 0.0:
						continue
					u = u * u * (3.0 - 2.0 * u)
					var q: Quaternion = a.track_get_key_value(tr, k)
					a.track_set_key_value(tr, k, (Quaternion.IDENTITY.slerp(fix, u) * q).normalized())
			Animation.TYPE_POSITION_3D:
				var p0: Vector3 = a.track_get_key_value(tr, 0)
				var p1: Vector3 = a.track_get_key_value(tr, kc - 1)
				for k in kc:
					var tk: = a.track_get_key_time(tr, k)
					var u: = clampf((tk - (t_end - ease_s)) / ease_s, 0.0, 1.0)
					if u <= 0.0:
						continue
					u = u * u * (3.0 - 2.0 * u)
					var p: Vector3 = a.track_get_key_value(tr, k)
					a.track_set_key_value(tr, k, p + (p0 - p1) * u)



static func describe() -> String:
	rows()
	if _rows.is_empty():
		return _summary
	var parts: = PackedStringArray()
	for r in _rows:
		parts.append("%s %.2fs" % [r.key, r.length])
	return "%s (KR strays %.1f/%.1f deg, turned %+.1f deg, loop %.2f-%.2f): %s" % [_summary, k_stray.x, k_stray.y, 
		rad_to_deg(turn), loop_window.x, loop_window.y, ", ".join(parts)]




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
