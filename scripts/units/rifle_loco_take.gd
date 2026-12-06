class_name RifleLocoTake
extends RefCounted






















const ROWS_JSON: = "res://_source/records/rifle-loco-1119/rows.json"
const PREFIX: = "A_Manny_Rifle_Stand_"
const CQB_POSE: = preload("res://scripts/units/cqb_pose.gd")






const RIFLE_Q: = Quaternion(-0.404299, -0.543305, -0.587503, 0.442947)


const EYE_R: = Vector3(-0.0301, 0.0876, 0.0627)




static func off_hand(hand: Transform3D, grip_r: Vector3) -> Transform3D:
	return off_hand_q(hand, grip_r, RIFLE_Q)



static func off_hand_q(hand: Transform3D, grip_r: Vector3, q: Quaternion) -> Transform3D:
	var b: = (hand.basis.orthonormalized() * Basis(q.normalized())).orthonormalized()
	return Transform3D(b, hand.origin - b * grip_r)




static func left_target(rifle: Transform3D, grip_l: Vector3, wrist: Vector3) -> Vector3:
	return CQB_POSE.left_target(rifle, grip_l, wrist)




static func full(short: String) -> String:
	return short if short.begins_with("A_Manny_") else PREFIX + short



static func load_rows() -> Dictionary:
	if not FileAccess.file_exists(ROWS_JSON):
		push_error("rifle loco take: no %s (run rows_rlp.py)" % ROWS_JSON)
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(ROWS_JSON))
	if not (d is Dictionary):
		push_error("rifle loco take: %s is not a table" % ROWS_JSON)
		return {}
	return (d as Dictionary).get("rows", {})







const GAME_ROWS_JSON: = "res://_source/records/rifle-loco-1119/game_rows.json"
const BAKED: = "res://Assets/rifle_loco/rifle_loco.res"





static var everyone: = UserArgs.args.has("--rifleloco")

static var enabled: bool = everyone or ( not UserArgs.args.has("--nocqbhome") and not UserArgs.args.has("--oldcqbpack"))

const WAYS: Array[String] = ["f", "l", "b", "r"]

const START_KEYS: Array[String] = ["rl_start_f_l", "rl_start_f_r", "rl_start_b_l", "rl_start_b_r", "rl_start_l_l", "rl_start_r_r"]
const STOP_KEYS: Array[String] = ["rl_stop_f_l", "rl_stop_f_r", "rl_stop_b_l", "rl_stop_b_r", "rl_stop_l_l", "rl_stop_l_r", 
	"rl_stop_r_l", "rl_stop_r_r"]

const TSTART_KEYS: Array[String] = ["rl_tstart_f_l", "rl_tstart_f_r"]
const TSTOP_KEYS: Array[String] = ["rl_tstop_f_l", "rl_tstop_f_r"]


class Row extends RefCounted:
	var key: = ""
	var clip: = &""
	var kind: = ""
	var length: = 0.0
	var fps: = 30.0


	var dir: = Vector2.ZERO
	var stride: = 0.0
	var cycles: = 1
	var speed: = 0.0

	var lh_on: = PackedFloat32Array()





	var dist: = PackedFloat32Array()
	var travel: = 0.0
	var go: = 0.0
	var still: = 0.0
	var join_t: = 0.0
	var join_cyc: = 0.0

	var gait: = "walk"
	var entry: Array = []


	var phase: = PackedFloat32Array()


	var yaw: = PackedFloat32Array()
	var turn: = 0.0


	var plant_l: = PackedByteArray()
	var plant_r: = PackedByteArray()


	func planted_at(i: int, tt: float) -> bool:
		var m: = plant_l if i == 0 else plant_r
		if m.is_empty():
			return false
		var k: = clampi(int(round(tt * fps)), 0, m.size() - 1)
		return m[k] != 0

	func yaw_at(tt: float) -> float:
		if yaw.is_empty():
			return 0.0
		var x: = clampf(tt * fps, 0.0, float(yaw.size() - 1))
		var i: = clampi(int(x), 0, yaw.size() - 1)
		var j: = mini(i + 1, yaw.size() - 1)
		return lerpf(yaw[i], yaw[j], x - float(i))


	func time_at_yaw(a: float) -> float:
		var c: = yaw
		if c.size() < 2:
			return 0.0
		var s: = 1.0 if c[c.size() - 1] >= c[0] else -1.0
		var v: = a * s
		if v <= c[0] * s:
			return 0.0
		if v >= c[c.size() - 1] * s:
			return float(c.size() - 1) / fps
		var lo: = 0
		var hi: = c.size() - 1
		while hi - lo > 1:
			var mid: = (lo + hi) >> 1
			if c[mid] * s < v:
				lo = mid
			else:
				hi = mid
		var span: = (c[hi] - c[lo]) * s
		var f: = 0.0 if span <= 1e-06 else (v - c[lo] * s) / span
		return (float(lo) + f) / fps


	func phase_at(tt: float) -> float:
		if phase.is_empty():
			return -1.0
		var x: = clampf(tt * fps, 0.0, float(phase.size() - 1))
		var i: = clampi(int(x), 0, phase.size() - 1)
		var j: = mini(i + 1, phase.size() - 1)
		var a: = phase[i]
		var b: = phase[j]
		if a < 0.0 or b < 0.0:
			return -1.0
		if b < a - 0.5:
			b += 1.0
		return fposmod(lerpf(a, b, x - float(i)), 1.0)

	func _x(t: float) -> float:
		return clampf(t * fps, 0.0, float(maxi(dist.size() - 1, 0)))

	func dist_at(t: float) -> float:
		if dist.is_empty():
			return 0.0
		var x: = _x(t)
		var i: = clampi(int(x), 0, dist.size() - 1)
		var j: = mini(i + 1, dist.size() - 1)
		return lerpf(dist[i], dist[j], x - float(i))



	func time_at_dist(d: float) -> float:
		var c: = dist
		if c.size() < 2:
			return 0.0
		if d <= c[0]:
			return 0.0
		if d >= c[c.size() - 1]:
			var k: = c.size() - 1
			while k > 0 and c[k - 1] >= c[c.size() - 1]:
				k -= 1
			return float(k) / fps
		var lo: = 0
		var hi: = c.size() - 1
		while hi - lo > 1:
			var mid: = (lo + hi) >> 1
			if c[mid] < d:
				lo = mid
			else:
				hi = mid
		var span: = c[hi] - c[lo]
		var f: = 0.0 if span <= 1e-06 else (d - c[lo]) / span
		return (float(lo) + f) / fps


static var _rows: = {}
static var _lib: AnimationLibrary = null
static var _built: = false
static var _summary: = "no rifle loco set"


static func rows() -> Dictionary:
	if _built:
		return _rows
	_built = true
	if not enabled:
		_summary = "rifle loco set off (opt-in --rifleloco)"
		return _rows
	if not ResourceLoader.exists(BAKED):
		_summary = "rifle loco set not baked (tools/bake_rifle_loco.gd)"
		return _rows
	_lib = load(BAKED) as AnimationLibrary
	if _lib == null:
		_summary = "rifle loco set: %s would not load" % BAKED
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
		r.dir = m.get("dir", Vector2.ZERO)
		r.stride = float(m.get("stride", 0.0))
		r.cycles = int(m.get("cycles", 1))
		r.speed = float(m.get("speed", 0.0))
		r.lh_on = m.get("lh_on", PackedFloat32Array())
		r.dist = m.get("dist", PackedFloat32Array())
		r.travel = float(m.get("travel", 0.0))
		r.go = float(m.get("go", 0.0))
		r.still = float(m.get("still", 0.0))
		r.join_t = float(m.get("join_t", 0.0))
		r.join_cyc = float(m.get("join_cyc", 0.0))
		r.gait = str(m.get("gait", "walk"))
		r.entry = m.get("entry", [])
		r.phase = m.get("phase", PackedFloat32Array())
		r.yaw = m.get("yaw", PackedFloat32Array())
		r.turn = float(m.get("turn", 0.0))
		r.plant_l = m.get("plant_l", PackedByteArray())
		r.plant_r = m.get("plant_r", PackedByteArray())
		_rows[key] = r
	_summary = "%d rifle loco rows" % _rows.size()
	return _rows


static func row(key: String) -> Row:
	return rows().get(key, null)


static func ready() -> bool:
	return rows().size() >= 10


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
		push_error("rifle loco take: no %s (run rlp_game_rows.py)" % GAME_ROWS_JSON)
		return out
	var d = JSON.parse_string(FileAccess.get_file_as_string(GAME_ROWS_JSON))
	if not (d is Dictionary):
		push_error("rifle loco take: %s is not a table" % GAME_ROWS_JSON)
		return out
	var src: Dictionary = (d as Dictionary).get("rows", {})
	var bones: Array = (d as Dictionary).get("bones", [])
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
			"stride": float(r.get("stride", 0.0)), "cycles": int(r.get("cycles", 1)), "speed": float(r.get("speed", 0.0)), 
			"lh_on": PackedFloat32Array(r.get("lh_on", [])), "src": str(r.get("src", "")), 
			"dist": PackedFloat32Array(r.get("dist", [])), "travel": float(r.get("travel", 0.0)), 
			"go": float(r.get("go", 0.0)), "still": float(r.get("still", 0.0)), 
			"join_t": float(r.get("join_t", 0.0)), "join_cyc": float(r.get("join_cyc", 0.0)), "gait": str(r.get("gait", "walk")), 
			"entry": r.get("entry", []), "phase": PackedFloat32Array(r.get("phase", [])), 
			"yaw": PackedFloat32Array(r.get("yaw", [])), "turn": float(r.get("turn", 0.0)), 
			"plant_l": PackedByteArray(r.get("plant_l", [])), "plant_r": PackedByteArray(r.get("plant_r", []))}
	out.set_meta(&"rows", meta)
	out.set_meta(&"dropped", dropped.keys())
	return out
