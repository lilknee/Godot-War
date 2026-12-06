class_name CrouchTake
extends RefCounted


























const ROWS_JSON: = "res://_source/records/trench-crouch-1118/rows.json"
const PREFIX: = "AS_M_Cr_"
const CQB_POSE: = preload("res://scripts/units/cqb_pose.gd")


const WEAPON_TO_OURS: = Basis(Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(1, 0, 0))


const WR_Q: = Quaternion(-0.357385, -0.36723, -0.590544, -0.623438)




static func off_hand(hand: Transform3D, grip_r: Vector3) -> Transform3D:
	var b: = (hand.basis.orthonormalized() * Basis(WR_Q) * WEAPON_TO_OURS).orthonormalized()
	return Transform3D(b, hand.origin - b * grip_r)




static func left_target(rifle: Transform3D, grip_l: Vector3, wrist: Vector3) -> Vector3:
	return CQB_POSE.left_target(rifle, grip_l, wrist)



static func full(short: String) -> String:
	return short if short.begins_with(PREFIX) else PREFIX + short



static func load_rows() -> Dictionary:
	if not FileAccess.file_exists(ROWS_JSON):
		push_error("crouch take: no %s (run the converter)" % ROWS_JSON)
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(ROWS_JSON))
	if not (d is Dictionary):
		push_error("crouch take: %s is not a table" % ROWS_JSON)
		return {}
	return (d as Dictionary).get("rows", {})






const GAME_ROWS_JSON: = "res://_source/records/trench-crouch-1118/game_rows.json"
const BAKED: = "res://Assets/crouch_takes/crouch_takes.res"


static var enabled: = not UserArgs.args.has("--nocrouchset")


const DIRS: Array[String] = ["f", "fl", "fr", "l", "r", "b", "bl", "br"]


class Row extends RefCounted:
	var key: = ""
	var clip: = &""
	var kind: = ""
	var length: = 0.0
	var fps: = 30.0
	var n: = 0

	var dir: = Vector2.ZERO


	var stride: = 0.0
	var phase0: = 0.0
	var speed: = 0.0


	var dist: = PackedFloat32Array()
	var travel: = 0.0
	var go: = 0.0
	var still: = 0.0

	var yaw: = PackedFloat32Array()
	var turn: = 0.0

	var lh_on: = PackedFloat32Array()

	func _x(t: float) -> float:
		return clampf(t * fps, 0.0, float(maxi(n - 1, 0)))

	static func _lerp_curve(c: PackedFloat32Array, x: float) -> float:
		if c.is_empty():
			return 0.0
		var i: = clampi(int(x), 0, c.size() - 1)
		var j: = mini(i + 1, c.size() - 1)
		return lerpf(c[i], c[j], x - float(i))

	func dist_at(t: float) -> float:
		return _lerp_curve(dist, _x(t))

	func yaw_at(t: float) -> float:
		return _lerp_curve(yaw, _x(t))

	func lh_at(t: float) -> float:
		return 1.0 if lh_on.is_empty() else _lerp_curve(lh_on, _x(t))


	func time_at_dist(d: float) -> float:
		return _time_at(dist, d)


	func time_at_yaw(a: float) -> float:
		return _time_at(yaw, a)

	func _time_at(c: PackedFloat32Array, v: float) -> float:
		if c.size() < 2:
			return 0.0
		var up: = c[c.size() - 1] >= c[0]
		var lo: = 0
		var hi: = c.size() - 1
		if (v <= c[lo]) == up:
			return 0.0
		if (v >= c[hi]) == up:
			return length
		while hi - lo > 1:
			var mid: = (lo + hi) >> 1
			if (c[mid] < v) == up:
				lo = mid
			else:
				hi = mid
		var span: = c[hi] - c[lo]
		var w: = 0.0 if absf(span) < 1e-06 else (v - c[lo]) / span
		return (float(lo) + clampf(w, 0.0, 1.0)) / fps


static var _rows: = {}
static var _lib: AnimationLibrary = null
static var _built: = false
static var _summary: = "no crouch set"


static func rows() -> Dictionary:
	if _built:
		return _rows
	_built = true
	if not enabled:
		_summary = "crouch set off (--nocrouchset)"
		return _rows
	if not ResourceLoader.exists(BAKED):
		_summary = "crouch set not baked (tools/bake_crouch_takes.gd)"
		return _rows
	_lib = load(BAKED) as AnimationLibrary
	if _lib == null:
		_summary = "crouch set: %s would not load" % BAKED
		return _rows
	var meta: Dictionary = _lib.get_meta(&"rows", {})
	for key: String in meta:
		var clip: = StringName(key)
		if not _lib.has_animation(clip):
			continue
		var m: Dictionary = meta[key]
		var r: = Row.new()
		r.key = key
		r.clip = clip
		r.kind = str(m.get("kind", ""))
		r.length = _lib.get_animation(clip).length
		r.fps = float(m.get("fps", 30.0))
		r.n = int(round(r.length * r.fps)) + 1
		r.dir = m.get("dir", Vector2.ZERO)
		r.stride = float(m.get("stride", 0.0))
		r.phase0 = float(m.get("phase0", 0.0))
		r.speed = float(m.get("speed", 0.0))
		r.dist = m.get("dist", PackedFloat32Array())
		r.travel = float(m.get("travel", 0.0))
		r.go = float(m.get("go", 0.0))
		r.still = float(m.get("still", 0.0))
		r.yaw = m.get("yaw", PackedFloat32Array())
		r.turn = float(m.get("turn", 0.0))
		r.lh_on = m.get("lh_on", PackedFloat32Array())
		_rows[key] = r
	_summary = "%d crouch rows" % _rows.size()
	return _rows


static func row(key: String) -> Row:
	return rows().get(key, null)


static func ready() -> bool:
	return rows().size() >= 60


static func summary() -> String:
	rows()
	return _summary



static func extend(lib: AnimationLibrary) -> void :
	if not ready() or _lib == null:
		return
	for key: String in _rows:
		var clip: = StringName(key)
		if not lib.has_animation(clip):
			lib.add_animation(clip, _lib.get_animation(clip))




static func bake_library(keep: Dictionary) -> AnimationLibrary:
	var out: = AnimationLibrary.new()
	if not FileAccess.file_exists(GAME_ROWS_JSON):
		push_error("crouch take: no %s (run game_rows.py)" % GAME_ROWS_JSON)
		return out
	var d = JSON.parse_string(FileAccess.get_file_as_string(GAME_ROWS_JSON))
	if not (d is Dictionary):
		push_error("crouch take: %s is not a table" % GAME_ROWS_JSON)
		return out
	var src: Dictionary = (d as Dictionary).get("rows", {})
	var meta: = {}
	var dropped: = {}
	for key: String in src:
		var r: Dictionary = src[key]
		var fps: = float(r.get("fps", 30.0))
		var rot: Array = r.get("rot", [])
		var hips: Array = r.get("hips", [])
		var n: = rot.size()
		if n < 2:
			continue
		var bones: Array = r.get("bones", [])
		if bones.is_empty():
			bones = (d as Dictionary).get("bones", [])
		var a: = Animation.new()
		a.length = float(n - 1) / fps
		var kind: = str(r.get("kind", ""))
		a.loop_mode = Animation.LOOP_LINEAR if kind.begins_with("loop") else Animation.LOOP_NONE
		var hp: = a.add_track(Animation.TYPE_POSITION_3D)
		a.track_set_path(hp, NodePath("%GeneralSkeleton:Hips"))
		for f in n:
			var h: Array = hips[f]
			a.position_track_insert_key(hp, float(f) / fps, Vector3(h[0], h[1], h[2]))
		for bi in bones.size():
			var bn: = String(bones[bi])
			if not keep.is_empty() and not keep.has(bn):
				dropped[bn] = true
				continue
			var tr: = a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(tr, NodePath("%GeneralSkeleton:" + bn))
			for f in n:
				var q: Array = (rot[f] as Array)[bi]
				a.rotation_track_insert_key(tr, float(f) / fps, Quaternion(q[0], q[1], q[2], q[3]).normalized())
		out.add_animation(StringName(key), a)
		var dir_a: Array = r.get("dir", [0.0, 0.0])
		meta[key] = {"kind": kind, "fps": fps, "dir": Vector2(float(dir_a[0]), float(dir_a[1])), 
			"stride": float(r.get("stride", 0.0)), "phase0": float(r.get("phase0", 0.0)), "speed": float(r.get("speed", 0.0)), 
			"dist": PackedFloat32Array(r.get("dist", [])), "travel": float(r.get("travel", 0.0)), 
			"go": float(r.get("go", 0.0)), "still": float(r.get("still", 0.0)), 
			"yaw": PackedFloat32Array(r.get("yaw", [])), "turn": float(r.get("turn", 0.0)), 
			"lh_on": PackedFloat32Array(r.get("lh_on", [])), "src": str(r.get("src", ""))}
	out.set_meta(&"rows", meta)
	out.set_meta(&"dropped", dropped.keys())
	return out
