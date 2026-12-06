class_name LipTake
extends RefCounted















































const BT: = preload("res://scripts/units/blind_take.gd")

const FILE: = "res://Assets/trench_takes/cc01_stand_shoot.fbx"

const RAW: = "res://_source/anims/actorcore_standshoot/Motion/cc01-stand-shoot.fbx"

const GUN: = "res://_source/anims/actorcore_blindfire/Combination/cover-kneel-shoot-and-surrender/cover-kneel-shoot-and-surrender.fbx"
const BAKED: = "res://Assets/trench_takes/lip_takes.res"
const ROOT_BONE: = "Root"

const FIRST: = 1.0 / 60.0

const RATE: = 30.0

const ROOT_AT_T: = 5.65

const RISE: = Vector2(0.3, 1.05)
const LOWER: = Vector2(4.08, 5.4)

const LOOP_IN: = Vector2(1.1, 4.05)
const LOOP_LEN: = Vector2(1.4, 2.8)



const KNEEL_SEGS: = [[5.4, 6.0, 0.0], [FIRST + 0.02, 0.2, 0.0]]
const ORDER: Array[String] = ["kneel", "rise", "aim", "lower"]

const REAXE: = Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))

const KEEP_REF: = "walking_gun"

static var enabled: = not UserArgs.args.has("--noliptake")


class Row extends RefCounted:
	var key: = ""
	var index: = 0
	var clip: = &""
	var length: = 0.0
	var loop: = false
	var n: = 0


	var wrist: = PackedVector3Array()
	var rifle: = PackedVector4Array()
	var lwrist: = PackedVector3Array()
	var hips: = PackedVector3Array()
	var head: = PackedVector3Array()

	var from: = 0.0

	func _x(t: float) -> float:
		var u: = fposmod(t, length) / length if loop else clampf(t / maxf(length, 0.0001), 0.0, 1.0)
		return u * float(n - 1)

	func _v(c: PackedVector3Array, t: float) -> Vector3:
		if n < 2 or c.size() != n:
			return Vector3.ZERO
		var x: = _x(t)
		var i: = mini(int(x), n - 2)
		return c[i].lerp(c[i + 1], x - float(i))

	func wrist_at(t: float) -> Vector3:
		return _v(wrist, t)

	func lwrist_at(t: float) -> Vector3:
		return _v(lwrist, t)

	func hips_at(t: float) -> Vector3:
		return _v(hips, t)

	func head_at(t: float) -> Vector3:
		return _v(head, t)

	func rifle_at(t: float) -> Quaternion:
		if n < 2 or rifle.size() != n:
			return Quaternion.IDENTITY
		var x: = _x(t)
		var i: = mini(int(x), n - 2)
		var a: = Quaternion(rifle[i].x, rifle[i].y, rifle[i].z, rifle[i].w)
		var b: = Quaternion(rifle[i + 1].x, rifle[i + 1].y, rifle[i + 1].z, rifle[i + 1].w)
		return a.slerp(b, x - float(i))


static var _rows: Array[Row] = []
static var _by_key: = {}
static var _lib: AnimationLibrary = null
static var _built: = false
static var _summary: = "no trench stand-and-shoot takes"


static var kr: = Quaternion.IDENTITY
static var k_stray: = Vector2.ZERO
static var turn: = 0.0
static var loop_window: = Vector2.ZERO
static var pitch: = 0.0


static var muzzle_lo: = 1.15
static var head_lo: = 1.3
static var knelt_head_hi: = 0.95

static var rise_clear_t: = 0.55



static func rows() -> Array[Row]:
	if _built:
		return _rows
	_built = true
	if not enabled:
		_summary = "trench stand-and-shoot takes off (asked for with --liptake while being built)"
		return _rows
	if not ResourceLoader.exists(BAKED):
		_summary = "trench stand-and-shoot takes not baked (tools/bake_lip_take.gd)"
		return _rows
	_lib = load(BAKED) as AnimationLibrary
	if _lib == null:
		_summary = "trench stand-and-shoot takes: %s would not load" % BAKED
		return _rows
	var meta: Dictionary = _lib.get_meta(&"rows", {})
	kr = _lib.get_meta(&"kr", Quaternion.IDENTITY)
	k_stray = _lib.get_meta(&"k_stray", Vector2.ZERO)
	turn = float(_lib.get_meta(&"turn", 0.0))
	loop_window = _lib.get_meta(&"loop", Vector2.ZERO)
	pitch = float(_lib.get_meta(&"pitch", 0.0))
	muzzle_lo = float(_lib.get_meta(&"muzzle_lo", muzzle_lo))
	head_lo = float(_lib.get_meta(&"head_lo", head_lo))
	knelt_head_hi = float(_lib.get_meta(&"knelt_head_hi", knelt_head_hi))
	rise_clear_t = float(_lib.get_meta(&"rise_clear_t", rise_clear_t))
	for i in ORDER.size():
		var key: = ORDER[i]
		var m: Dictionary = meta.get(key, {})
		var clip: = StringName("lip_" + key)
		if m.is_empty() or not _lib.has_animation(clip):
			continue
		var r: = Row.new()
		r.key = key
		r.index = i
		r.clip = clip
		r.length = float(m.get("length", _lib.get_animation(clip).length))
		r.loop = bool(m.get("loop", false))
		r.wrist = m.get("wrist", PackedVector3Array())
		r.rifle = m.get("rifle", PackedVector4Array())
		r.lwrist = m.get("lwrist", PackedVector3Array())
		r.hips = m.get("hips", PackedVector3Array())
		r.head = m.get("head", PackedVector3Array())
		r.n = r.wrist.size()
		r.from = float(m.get("from", 0.0))
		_rows.append(r)
		_by_key[key] = r
	_summary = "%d of %d trench stand-and-shoot takes" % [_rows.size(), ORDER.size()]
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
	return _lib.get_animation(StringName("lip_" + key)) if _lib != null else null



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






static func socket() -> Transform3D:
	var doc: = FBXDocument.new()
	var st: = FBXState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(GUN), st) != OK:
		push_error("lip take: cannot read the prop-paired file for the M4's socket (%s)" % GUN)
		return Transform3D.IDENTITY
	var scene: Node = doc.generate_scene(st)
	if scene == null:
		return Transform3D.IDENTITY
	var x: = Transform3D.IDENTITY
	var sk: = scene.find_children("*", "Skeleton3D", true, false)
	if not sk.is_empty():
		var s: Skeleton3D = sk[0]
		var smg: = s.find_bone("SMG")
		var m4: = s.find_bone("m4_018_0_")
		if smg >= 0 and m4 >= 0:
			x = s.get_bone_rest(smg) * s.get_bone_rest(m4)
		else:
			push_error("lip take: %s has no M4 socket" % GUN)
	scene.free()
	return x




static func bake_library(keep: Dictionary) -> AnimationLibrary:
	var out: = AnimationLibrary.new()
	var lib: = load(FILE) as AnimationLibrary
	var rig: = FluidTake.Rig.shared()
	if lib == null or rig == null:
		push_error("lip take: cannot load " + FILE)
		return out
	var take_name: = String(BT.source_take(lib))
	var src_len: = lib.get_animation(take_name).length
	var whole: = FluidTake.prepare("lip_whole", FILE, Vector2(FIRST, src_len), {
		"take": take_name, "root_bone": ROOT_BONE, "root": FluidTake.Root.KEEP})
	if whole == null:
		return out
	var tracks: = rig.tracks_of(whole.anim)
	var hips_pos: int = tracks.pos.get("Hips", -1)
	if hips_pos < 0:
		push_error("lip take: no pelvis track")
		return out
	var root_at: Vector3 = whole.anim.position_track_interpolate(hips_pos, ROOT_AT_T)
	var rh: int = rig.bones["RightHand"]


	var sock: = socket()
	var raw: = RawHand.open(RAW)
	if raw == null:
		push_error("lip take: cannot read the raw file for the hand (%s)" % RAW)
		return out
	var ks: Array[Quaternion] = []
	var t: = LOOP_IN.x
	while t <= LOOP_IN.y:
		var ours: Basis = (rig.pose(whole.anim, tracks, t)[rh] as Transform3D).basis.orthonormalized()
		var m4: = (raw.hand_at(t) * sock).basis.orthonormalized()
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


	var yaw_sum: = 0.0
	var pitch_sum: = 0.0
	var yaw_n: = 0
	t = LOOP_IN.x
	while t <= LOOP_IN.y:
		var hb: Basis = (rig.pose(whole.anim, tracks, t)[rh] as Transform3D).basis.orthonormalized()
		var bore: = (hb * Basis(kr_q)).z
		yaw_sum += atan2(bore.x, bore.z)
		pitch_sum += asin(clampf(bore.y, -1.0, 1.0))
		yaw_n += 1
		t += 1.0 / 30.0
	var turn_r: = - yaw_sum / float(maxi(yaw_n, 1))
	var pitch_r: = pitch_sum / float(maxi(yaw_n, 1))


	var loop_w: = find_loop(whole.anim, rig, kr_q)

	var windows: = {"rise": RISE, "aim": loop_w, "lower": LOWER}
	var meta: = {}
	for key: String in ORDER:
		var clip: = StringName("lip_" + key)
		var a: Animation = null
		var from: = 0.0
		if key == "kneel":
			a = BT.bake_composite(whole, KNEEL_SEGS, keep, turn_r, RATE, clip)
			from = float(KNEEL_SEGS[0][0])
		else:
			var w: Vector2 = windows[key]
			var is_loop: = key == "aim"
			var c: = FluidTake.prepare(key, FILE, w, {"take": take_name, "root_bone": ROOT_BONE, 
				"root": FluidTake.Root.KEEP, "root_at": root_at, "loop": is_loop, "turn": turn_r})
			if c == null:
				continue
			a = BT.bake_at(c, clip, keep, RATE)
			if a != null and is_loop:
				a.loop_mode = Animation.LOOP_LINEAR
				BT._close_loop(a, rig)
			from = c.from
		if a == null:
			continue
		out.add_animation(clip, a)
		var m: = _measure(a, rig, Basis(kr_q))
		m["length"] = a.length
		m["loop"] = key == "aim" or key == "kneel"
		m["from"] = from
		meta[key] = m


	var mlo: = INF
	var hlo: = INF
	var khi: = 0.0
	var am: Dictionary = meta.get("aim", {})
	var aw: PackedVector3Array = am.get("wrist", PackedVector3Array())
	var ar: PackedVector4Array = am.get("rifle", PackedVector4Array())
	var ah: PackedVector3Array = am.get("head", PackedVector3Array())
	for i in aw.size():
		mlo = minf(mlo, muzzle_of(aw[i], ar[i]).y)
		hlo = minf(hlo, ah[i].y)
	var km: Dictionary = meta.get("kneel", {})
	for p: Vector3 in km.get("head", PackedVector3Array()):
		khi = maxf(khi, p.y)

	var clear_t: = 0.0
	var rm: Dictionary = meta.get("rise", {})
	var rw: PackedVector3Array = rm.get("wrist", PackedVector3Array())
	var rr: PackedVector4Array = rm.get("rifle", PackedVector4Array())
	var rlen: = float(rm.get("length", 0.0))
	for i in rw.size():
		if muzzle_of(rw[i], rr[i]).y >= mlo - 0.08:
			clear_t = rlen * float(i) / float(maxi(rw.size() - 1, 1))
			break
	out.set_meta(&"rows", meta)
	out.set_meta(&"kr", kr_q)
	out.set_meta(&"k_stray", Vector2(sum / float(maxi(ks.size(), 1)), worst))
	out.set_meta(&"turn", turn_r)
	out.set_meta(&"pitch", pitch_r)
	out.set_meta(&"loop", loop_w)
	out.set_meta(&"muzzle_lo", mlo)
	out.set_meta(&"head_lo", hlo)
	out.set_meta(&"knelt_head_hi", khi)
	out.set_meta(&"rise_clear_t", clear_t)
	out.set_meta(&"root_at", root_at)
	out.set_meta(&"source", FILE)
	return out



static func muzzle_of(w: Vector3, q4: Vector4) -> Vector3:
	var b: = Basis(Quaternion(q4.x, q4.y, q4.z, q4.w))
	return w + b * (Vector3(0.0, 0.03, 0.55) - SoldierPose.GRIP_R)



static func _measure(a: Animation, rig: FluidTake.Rig, kr_b: Basis) -> Dictionary:
	var tr: = rig.tracks_of(a)
	var rh: int = rig.bones["RightHand"]
	var lh: int = rig.bones["LeftHand"]
	var hp: int = rig.bones["Hips"]
	var hd: int = rig.bones["Head"]
	var n: = maxi(2, int(ceil(a.length * RATE)) + 1)
	var wrist: = PackedVector3Array()
	var lwrist: = PackedVector3Array()
	var rifle: = PackedVector4Array()
	var hips: = PackedVector3Array()
	var head: = PackedVector3Array()
	for k in n:
		var t: = a.length * float(k) / float(n - 1)
		var g: = rig.pose(a, tr, t)
		var hand: Transform3D = g[rh]
		wrist.append(hand.origin)
		lwrist.append((g[lh] as Transform3D).origin)
		var q: = (hand.basis.orthonormalized() * kr_b).get_rotation_quaternion()
		rifle.append(Vector4(q.x, q.y, q.z, q.w))
		hips.append((g[hp] as Transform3D).origin)
		head.append((g[hd] as Transform3D).origin)
	return {"wrist": wrist, "lwrist": lwrist, "rifle": rifle, "hips": hips, "head": head}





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
	var best: = Vector2(LOOP_IN.x, minf(LOOP_IN.x + LOOP_LEN.y, LOOP_IN.y))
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



static func describe() -> String:
	rows()
	if _rows.is_empty():
		return _summary
	var parts: = PackedStringArray()
	for r in _rows:
		parts.append("%s %.2fs" % [r.key, r.length])
	return "%s (KR strays %.1f/%.1f deg, turned %+.1f deg, aim loop %.2f-%.2f): %s" % [_summary, k_stray.x, k_stray.y, 
		rad_to_deg(turn), loop_window.x, loop_window.y, ", ".join(parts)]




class RawHand extends RefCounted:
	var scene: Node = null
	var skel: Skeleton3D = null
	var anim: Animation = null
	var tracks: = []
	var hand: = -1

	func close() -> void :
		if scene != null and is_instance_valid(scene):
			scene.free()
		scene = null
		skel = null

	static func open(path: String) -> RawHand:
		var doc: = FBXDocument.new()
		var st: = FBXState.new()
		if doc.append_from_file(ProjectSettings.globalize_path(path), st) != OK:
			return null
		var scene: Node = doc.generate_scene(st)
		if scene == null:
			return null
		var r: = RawHand.new()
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
			var a: = player.get_animation(nm)
			var k: = 0
			for ti in a.get_track_count():
				k += a.track_get_key_count(ti)
			if k > most:
				most = k
				r.anim = a
		r.hand = r.skel.find_bone("CC_Base_R_Hand")
		if r.anim == null or r.hand < 0:
			scene.free()
			return null
		for ti in r.anim.get_track_count():
			var b: = r.skel.find_bone(str(r.anim.track_get_path(ti)).get_slice(":", 1))
			if b >= 0:
				r.tracks.append([ti, b, r.anim.track_get_type(ti)])
		return r


	func hand_at(t: float) -> Transform3D:
		for tr in tracks:
			match int(tr[2]):
				Animation.TYPE_POSITION_3D:
					skel.set_bone_pose_position(tr[1], anim.position_track_interpolate(tr[0], t))
				Animation.TYPE_ROTATION_3D:
					skel.set_bone_pose_rotation(tr[1], anim.rotation_track_interpolate(tr[0], t))
				Animation.TYPE_SCALE_3D:
					skel.set_bone_pose_scale(tr[1], anim.scale_track_interpolate(tr[0], t))
		var x: = Transform3D.IDENTITY
		var b: = hand
		while b >= 0:
			x = skel.get_bone_pose(b) * x
			b = skel.get_bone_parent(b)
		return x
