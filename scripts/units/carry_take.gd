class_name CarryTake
extends RefCounted














































const GAME_ROWS_JSON: = "res://_source/records/outpost-mech-1125/game_rows.json"
const BAKED: = "res://Assets/carry_takes/carry_takes.res"

enum Row{PICK_A, PICK_B, CARRY, DROP, HOLD}
const KEYS: Array[StringName] = [&"pick_a", &"pick_b", &"carry", &"drop", &"hold"]
const LEFT: = 0
const RIGHT: = 1



const FINGERS: = Vector3(0.0, 1.0, 0.0)
const FIST: = 0.095



const STRAP: = 0.28

const SETTLE: = 0.15

const RATE: = 30.0


const SCALE: = Soldier.MODEL_SCALE

static var _tried: = false
static var _anims: Array[Animation] = []
static var _len: = PackedFloat32Array()
static var _up: = PackedFloat32Array()
static var _stride: = PackedFloat32Array()
static var _loop: = PackedByteArray()


static var _dist: Array[PackedFloat32Array] = []

static var _plant: Array[PackedByteArray] = []
static var _hand: = PackedInt32Array()


static var _low: = PackedVector3Array()

static var _low_t: = PackedFloat32Array()

static var _bones: = PackedStringArray()
static var _hips_i: = -1
static var _hips_track: = -1





static func ready() -> bool:
	if _tried:
		return _anims.size() == KEYS.size()
	_tried = true
	if not ResourceLoader.exists(BAKED):
		push_warning("carry take: no %s (tools/bake_carry_takes.gd)" % BAKED)
		return false
	var lib: = load(BAKED) as AnimationLibrary
	if lib == null:
		push_warning("carry take: cannot load %s" % BAKED)
		return false
	var meta: Dictionary = lib.get_meta(&"rows", {})
	var anims: Array[Animation] = []
	for key: StringName in KEYS:
		if not lib.has_animation(key):
			push_warning("carry take: %s has no row %s" % [BAKED, key])
			return false
		var a: Animation = lib.get_animation(key)
		var m: Dictionary = meta.get(String(key), {})
		anims.append(a)
		_len.append(a.length)
		_up.append(float(m.get("up", a.length)))
		_stride.append(float(m.get("stride", 0.0)) * SCALE)
		var kind: = str(m.get("kind", ""))
		_loop.append(1 if kind == "loop" or kind == "tail" else 0)
		var dd: = PackedFloat32Array()
		for v in m.get("dist", []):
			dd.append(float(v) * SCALE)
		_dist.append(dd)
		var pl: = PackedByteArray()
		for side2: Array in m.get("plant", []):
			for v2 in side2:
				pl.append(int(v2))
		_plant.append(pl)
		_hand.append(int(m.get("hand", -1)))
		var low: Array = m.get("low", [])
		var low_t: Array = m.get("low_t", [])
		for side in 2:
			_low.append((low[side] as Vector3) * SCALE if side < low.size() else Vector3.ZERO)
			_low_t.append(float(low_t[side]) if side < low_t.size() else 0.0)
	var first: Animation = anims[0]
	for tr in first.get_track_count():
		var path: = str(first.track_get_path(tr))
		if first.track_get_type(tr) == Animation.TYPE_POSITION_3D:
			_hips_track = tr
		else:
			if path.get_slice(":", 1) == "Hips":
				_hips_i = _bones.size()
			_bones.append(path.get_slice(":", 1))
	_anims = anims
	return true


static func length(row: int) -> float:
	return _len[row] if row >= 0 and row < _len.size() else 0.0



static func upright(row: int) -> float:
	return _up[row] if row >= 0 and row < _up.size() else 0.0



static func stride(row: int) -> float:
	return _stride[row] if row >= 0 and row < _stride.size() else 0.0



static func loop_time(row: int, metres: float) -> float:
	var d: PackedFloat32Array = _dist[row] if row >= 0 and row < _dist.size() else PackedFloat32Array()
	var whole: float = _stride[row] if row >= 0 and row < _stride.size() else 0.0
	if d.size() < 2 or whole <= 0.001:
		return metres / maxf(whole, 0.01) * length(row)
	var turns: = floorf(metres / whole)
	var at: = metres - turns * whole

	var i: = clampi(int(at / whole * float(d.size() - 1)), 0, d.size() - 2)
	while i > 0 and d[i] > at:
		i -= 1
	while i < d.size() - 2 and d[i + 1] <= at:
		i += 1
	var step: = d[i + 1] - d[i]
	var u: = clampf((at - d[i]) / step, 0.0, 1.0) if step > 1e-05 else 0.0
	return (turns * float(d.size() - 1) + float(i) + u) / RATE




const LET_GO: = 0.1
static func planted(row: int, t: float, side: int) -> float:
	var p: PackedByteArray = _plant[row] if row >= 0 and row < _plant.size() else PackedByteArray()
	if p.is_empty():
		return 0.0
	var n: = p.size() / 2
	var f: = fposmod(t, _len[row]) * RATE
	var k: = mini(int(f), n - 1)
	if p[side * n + k] == 1:
		return 1.0

	for back in 4:
		var j: = posmod(k - 1 - back, n - 1)
		if p[side * n + j] == 1:
			return clampf(1.0 - (f - float(k) + float(back)) / (LET_GO * RATE), 0.0, 1.0)
	return 0.0


static func loops(row: int) -> bool:
	return row >= 0 and row < _loop.size() and _loop[row] == 1



static func hand_of(row: int) -> int:
	return _hand[row] if row >= 0 and row < _hand.size() else -1




static func low(row: int, side: int) -> Vector3:
	var i: = row * 2 + side
	return _low[i] if i >= 0 and i < _low.size() else Vector3.ZERO


static func low_t(row: int, side: int) -> float:
	var i: = row * 2 + side
	return _low_t[i] if i >= 0 and i < _low_t.size() else 0.0


static func summary() -> String:
	if not ready():
		return "carry take: not baked"
	return "carry take: %d rows, %d bones; the walk %.3f m a turn of %.2f s (%.2f m/s)" % [_anims.size(), _bones.size(), 
		stride(Row.CARRY), length(Row.CARRY), stride(Row.CARRY) / maxf(length(Row.CARRY), 0.01)]





static func bone_map(skel: Skeleton3D) -> PackedInt32Array:
	var m: = PackedInt32Array()
	m.resize(_bones.size())
	for i in _bones.size():
		m[i] = skel.find_bone(_bones[i])
	return m





static func apply2(skel: Skeleton3D, a: int, ta: float, b: int, tb: float, k: float, w: float, 
		map: PackedInt32Array) -> void :
	if w <= 0.002 or a < 0 or a >= _anims.size():
		return
	var aa: Animation = _anims[a]
	var two: bool = k > 0.002 and b >= 0 and b < _anims.size()
	var ab: Animation = _anims[b] if two else aa
	var t_a: float = fposmod(ta, _len[a]) if _loop[a] == 1 else clampf(ta, 0.0, _len[a])
	var t_b: float = 0.0
	if two:
		t_b = fposmod(tb, _len[b]) if _loop[b] == 1 else clampf(tb, 0.0, _len[b])
	var n: = mini(map.size(), _bones.size())
	for i in n:
		var bone: int = map[i]
		if bone < 0:
			continue
		var q: Quaternion = aa.rotation_track_interpolate(i, t_a).normalized()
		if two:
			q = q.slerp(ab.rotation_track_interpolate(i, t_b).normalized(), k)
		if w >= 0.998:
			skel.set_bone_pose_rotation(bone, q)
		else:
			skel.set_bone_pose_rotation(bone, skel.get_bone_pose_rotation(bone).slerp(q, w))
	if _hips_track >= 0 and _hips_i >= 0 and _hips_i < n:
		var hb: int = map[_hips_i]
		if hb >= 0:
			var v: Vector3 = aa.position_track_interpolate(_hips_track, t_a)
			if two:
				v = v.lerp(ab.position_track_interpolate(_hips_track, t_b), k)
			skel.set_bone_pose_position(hb, skel.get_bone_pose_position(hb).lerp(v, w))








static func crate_in_hand(hand: Transform3D, ahead: Vector3, up: Vector3, height: float, k: = 1.0) -> Transform3D:
	var y: = up.normalized()
	var x: = ahead - y * ahead.dot(y)
	x = x.normalized() if x.length_squared() > 1e-08 else Vector3.FORWARD
	var z: = x.cross(y).normalized()
	var fist: = hand.origin + (hand.basis.orthonormalized() * FINGERS) * (FIST * k)
	return Transform3D(Basis(x, y, z), fist - y * ((height + STRAP) * k))





static func settle(hang: Transform3D, rest: Transform3D) -> Transform3D:
	var h: = hang.origin.y - rest.origin.y
	if h <= 0.0:
		return rest
	if h >= SETTLE:
		return hang
	var k: = smoothstep(0.0, SETTLE, h)
	var at: = Vector3(lerpf(rest.origin.x, hang.origin.x, k), hang.origin.y, lerpf(rest.origin.z, hang.origin.z, k))

	var rb: = rest.basis.orthonormalized()
	if rb.x.dot(hang.basis.x) < 0.0:
		rb = Basis( - rb.x, rb.y, - rb.z)
	return Transform3D(rb.slerp(hang.basis.orthonormalized(), k), at)



static func resting(hang: Transform3D, rest: Transform3D) -> bool:
	return hang.origin.y - rest.origin.y <= 0.0





const CLEAR: = 0.24
static func rest_spot(row: int, side: int) -> Vector2:
	var l: = low(row, side)
	var x: = l.x
	if absf(x) < CLEAR:
		x = CLEAR if side == LEFT else - CLEAR
	return Vector2(x, l.z)






static func bake_library(keep: Dictionary) -> AnimationLibrary:
	var out: = AnimationLibrary.new()
	if not FileAccess.file_exists(GAME_ROWS_JSON):
		push_error("carry take: no %s (run rows_carry.py)" % GAME_ROWS_JSON)
		return out
	var d = JSON.parse_string(FileAccess.get_file_as_string(GAME_ROWS_JSON))
	if not (d is Dictionary):
		push_error("carry take: %s is not a table" % GAME_ROWS_JSON)
		return out
	var src: Dictionary = (d as Dictionary).get("rows", {})
	var meta: = {}
	var dropped: = {}
	for key: StringName in KEYS:
		if not src.has(String(key)):
			push_error("carry take: %s has no row %s" % [GAME_ROWS_JSON, key])
			continue
		var r: Dictionary = src[String(key)]
		var fps: = float(r.get("fps", RATE))
		var rot: Array = r.get("rot", [])
		var hips: Array = r.get("hips", [])
		var n: = rot.size()
		if n < 2:
			continue
		var bones: Array = r.get("bones", [])
		var kind: = str(r.get("kind", ""))
		var a: = Animation.new()
		a.length = float(n - 1) / fps
		a.loop_mode = Animation.LOOP_LINEAR if kind == "loop" or kind == "tail" else Animation.LOOP_NONE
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
		var hp: = a.add_track(Animation.TYPE_POSITION_3D)
		a.track_set_path(hp, NodePath("%GeneralSkeleton:Hips"))
		for f in n:
			var h: Array = hips[f]
			a.position_track_insert_key(hp, float(f) / fps, Vector3(h[0], h[1], h[2]))
		out.add_animation(key, a)

		var low: Array = [Vector3.ZERO, Vector3.ZERO]
		var low_t: Array = [0.0, 0.0]
		var at: Array = r.get("at", [])
		var hand: = int(r.get("hand", -1))
		for i in at.size():
			var e: Dictionary = at[i]
			var side: int = hand if at.size() == 1 and hand >= 0 else i
			low[side] = Vector3(float(e.get("left", 0.0)), float(e.get("up", 0.0)), float(e.get("ahead", 0.0)))
			low_t[side] = float(e.get("t", 0.0))
		meta[String(key)] = {"kind": kind, "fps": fps, "src": str(r.get("src", "")), "hand": hand, 
			"up": float(r.get("up", a.length)), "stride": float(r.get("stride", 0.0)), "low": low, "low_t": low_t, 
			"dist": r.get("dist", []), "plant": r.get("plant", [])}
	out.set_meta(&"rows", meta)
	out.set_meta(&"dropped", dropped.keys())
	return out
