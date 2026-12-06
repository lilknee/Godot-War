class_name AidTake
extends RefCounted




































const BAKED: = "res://Assets/aid_takes/aid_takes.res"
const ROWS_JSON: = "res://_source/records/self-aid-take-1118/rows.json"

const ARM_ALONG: = 0.8
const LEG_ALONG: = 0.55

const ORDER: Array[String] = [
	"v1_arm_l_start", "v1_arm_l_loop", "v1_arm_l_end", "v1_arm_r_start", "v1_arm_r_loop", "v1_arm_r_end", 
	"v2_arm_l_start", "v2_arm_l_loop", "v2_arm_l_end", "v2_arm_r_start", "v2_arm_r_loop", "v2_arm_r_end", 
	"v4_leg_l_start", "v4_leg_l_loop", "v4_leg_l_end", "v4_leg_r_start", "v4_leg_r_loop", "v4_leg_r_end", 
]

const SETS: = {"arm": ["v1", "v2"], "leg": ["v4"]}




static var enabled: = not UserArgs.args.has("--noaidtake")



class Row extends RefCounted:
	var key: = ""
	var index: = 0
	var clip: = &""
	var length: = 0.0
	var loop: = false
	var n: = 0
	var fps: = 30.0


	var wrap: = PackedFloat32Array()
	var carrier: = PackedByteArray()

	func _i(t: float) -> float:
		var x: = t * fps
		if loop and n > 1:
			x = fposmod(x, float(n - 1))
		return clampf(x, 0.0, float(maxi(n - 1, 0)))

	func wrap_at(t: float) -> float:
		if wrap.size() < 2:
			return 0.0
		var x: = _i(t)
		var i: = mini(int(x), wrap.size() - 2)
		var w: = lerpf(wrap[i], wrap[i + 1], x - float(i))
		if loop:

			var laps: = floorf(t * fps / float(maxi(n - 1, 1)))
			w += laps * (wrap[n - 1] - wrap[0])
		return w

	func carrier_at(t: float) -> int:
		if carrier.is_empty():
			return 1
		return int(carrier[clampi(int(round(_i(t))), 0, carrier.size() - 1)])



class Plan extends RefCounted:
	var kind: = "arm"
	var side: = -1.0
	var start: Row = null
	var loop: Row = null
	var end: Row = null
	var loops: = 2

	func length() -> float:
		if start == null:
			return 0.0
		return start.length + loop.length * float(loops) + end.length


	func at(t: float) -> Array:
		if start == null:
			return [null, 0.0]
		if t < start.length:
			return [start, maxf(t, 0.0)]
		var u: = t - start.length
		var lt: = loop.length * float(loops)
		if u < lt:
			return [loop, u]
		return [end, minf(u - lt, end.length)]


	func wound(t: float) -> float:
		if start == null or t < start.length:
			return 0.0
		var u: = t - start.length
		var lt: = loop.length * float(loops)
		if u >= lt:
			return 1.0
		var total: = absf(loop.wrap_at(lt) - loop.wrap_at(0.0))
		if total <= 0.01:
			return clampf(u / maxf(lt, 0.01), 0.0, 1.0)
		return clampf(absf(loop.wrap_at(u) - loop.wrap_at(0.0)) / total, 0.0, 1.0)


	func carrier(t: float) -> int:
		var ra: = at(t)
		var r: Row = ra[0]
		return r.carrier_at(float(ra[1])) if r != null else 1


static var _rows: Array[Row] = []
static var _by_key: = {}
static var _lib: AnimationLibrary = null
static var _built: = false
static var _summary: = "no aid takes"


static func rows() -> Array[Row]:
	if _built:
		return _rows
	_built = true
	if not enabled:
		_summary = "aid takes off (--noaidtake)"
		return _rows
	if not ResourceLoader.exists(BAKED):
		_summary = "aid takes not baked (tools/bake_aid_take.gd)"
		return _rows
	_lib = load(BAKED) as AnimationLibrary
	if _lib == null:
		_summary = "aid takes: %s would not load" % BAKED
		return _rows
	var meta: Dictionary = _lib.get_meta(&"rows", {})
	for i in ORDER.size():
		var key: = ORDER[i]
		var clip: = StringName("aid_" + key)
		var m: Dictionary = meta.get(key, {})
		if m.is_empty() or not _lib.has_animation(clip):
			continue
		var r: = Row.new()
		r.key = key
		r.index = i
		r.clip = clip
		r.length = _lib.get_animation(clip).length
		r.loop = bool(m.get("loop", false))
		r.fps = float(m.get("fps", 30.0))
		r.wrap = m.get("wrap", PackedFloat32Array())
		r.carrier = m.get("carrier", PackedByteArray())
		r.n = r.wrap.size()
		_rows.append(r)
		_by_key[key] = r
	_summary = "%d of %d aid takes" % [_rows.size(), ORDER.size()]
	return _rows


static func summary() -> String:
	rows()
	return _summary



static func ready() -> bool:
	rows()
	return _rows.size() == ORDER.size()


static func row(key: String) -> Row:
	rows()
	return _by_key.get(key, null)


static func clip(key: String) -> Animation:
	rows()
	if _lib == null:
		return null
	var nm: = StringName("aid_" + key)
	return _lib.get_animation(nm) if _lib.has_animation(nm) else null




static func half(x: float) -> float:
	var b: = StreamPeerBuffer.new()
	b.put_half(x)
	b.seek(0)
	return b.get_half()





static func plan_for(limb: int, k: int, along: float, ang: float) -> Plan:
	if not ready():
		return null



	if limb < 0 or limb > 7:
		return null
	var p: = Plan.new()
	p.kind = "arm" if limb < 4 else "leg"
	var left: = limb in [0, 1, 4, 5]
	p.side = -1.0 if left else 1.0
	var a: = int(floor(half(along) * 64.0))
	var b: = int(floor(absf(half(ang)) * 64.0))
	var vs: Array = SETS[p.kind]
	var v: String = vs[(a + b + k) % vs.size()]
	var tail: = "%s_%s" % [p.kind, "l" if left else "r"]
	p.start = row("%s_%s_start" % [v, tail])
	p.loop = row("%s_%s_loop" % [v, tail])
	p.end = row("%s_%s_end" % [v, tail])
	if p.start == null or p.loop == null or p.end == null:
		return null

	if p.kind == "arm":
		p.loops = 2 + ((a + k) % 2)
	else:
		p.loops = 4 + ((a + b) % 3)
	return p



static func extend(lib: AnimationLibrary) -> void :
	if not ready() or _lib == null:
		return
	for r in _rows:
		if not lib.has_animation(r.clip):
			lib.add_animation(r.clip, _lib.get_animation(r.clip))






static func bake_library(keep: Dictionary) -> AnimationLibrary:
	var out: = AnimationLibrary.new()
	if not FileAccess.file_exists(ROWS_JSON):
		push_error("aid take: no %s (run the converter)" % ROWS_JSON)
		return out
	var d = JSON.parse_string(FileAccess.get_file_as_string(ROWS_JSON))
	if not (d is Dictionary):
		push_error("aid take: %s is not a table" % ROWS_JSON)
		return out
	var src: Dictionary = (d as Dictionary).get("rows", {})
	var meta: = {}
	var dropped: = {}
	for key in ORDER:
		var r = src.get("aid_" + key)
		if not (r is Dictionary):
			push_error("aid take: %s missing from %s" % [key, ROWS_JSON])
			continue
		var fps: = float(r.get("fps", 30.0))
		var bones: Array = r.get("bones", [])
		var rot: Array = r.get("rot", [])
		var hips: Array = r.get("hips", [])
		var n: = rot.size()
		if n < 2:
			continue
		var a: = Animation.new()
		a.length = float(n - 1) / fps
		a.loop_mode = Animation.LOOP_LINEAR if bool(r.get("loop", false)) else Animation.LOOP_NONE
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
		out.add_animation(StringName("aid_" + key), a)
		var wrap: = PackedFloat32Array()
		for x in r.get("wrap", []):
			wrap.append(float(x))
		var car: = PackedByteArray()
		for x in r.get("carrier", []):
			car.append(int(x))
		meta[key] = {"loop": bool(r.get("loop", false)), "fps": fps, "wrap": wrap, "carrier": car, 
			"length": a.length}
	out.set_meta(&"rows", meta)
	out.set_meta(&"dropped", dropped.keys())
	return out
