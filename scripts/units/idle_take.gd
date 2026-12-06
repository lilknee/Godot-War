class_name IdleTake
extends RefCounted

























































const DIR: = "res://Assets/idle_takes/"

const BAKED: = "res://Assets/idle_takes/idle_takes.res"



const TAKES: = {
	"agree": {"file": "Agreeing.fbx", "cycles": Vector2i(1, 2)}, 
	"bored": {"file": "Bored.fbx", "arms": true}, 
	"tune": {"file": "Listening To Music.fbx", "arms": true, "cycles": Vector2i(1, 2)}, 
	"around": {"file": "Look Around.fbx"}, 
	"behind": {"file": "Looking Behind.fbx"}, 
	"down": {"file": "Looking Down.fbx"}, 
	"nod": {"file": "Sarcastic Head Nod.fbx", "cycles": Vector2i(1, 2)}, 
	"radio": {"file": "Talking On A Cell Phone.fbx", "arms": true, "radio": true}, 
}

const ORDER: Array[String] = ["agree", "bored", "tune", "around", "behind", "down", "nod", "radio", 
	"agree_m", "bored_m", "tune_m", "around_m", "behind_m", "down_m", "nod_m", "radio_m"]


const KEEP_REF: = "walking_gun"


static var enabled: = not UserArgs.args.has("--noidletakes")



class Row extends RefCounted:
	var key: = ""
	var index: = 0

	var clip: = &""

	var group: = 0
	var arms: = false
	var radio: = false

	var hand: = 1
	var cycles: = Vector2i(1, 1)

	var hips0: = Vector3(0.0, 0.95, 0.0)

	var length: = 0.0


static var _rows: Array[Row] = []
static var _by_key: = {}
static var _lib: AnimationLibrary = null
static var _built: = false
static var _summary: = "no idle takes"



static func rows() -> Array[Row]:
	if _built:
		return _rows
	_built = true
	if not enabled:
		_summary = "idle takes off (--noidletakes)"
		return _rows
	if not ResourceLoader.exists(BAKED):
		_summary = "idle takes not baked (tools/bake_idle_hurt.gd)"
		return _rows
	_lib = load(BAKED) as AnimationLibrary
	if _lib == null:
		_summary = "idle takes: %s would not load" % BAKED
		return _rows
	var meta: Dictionary = _lib.get_meta(&"rows", {})
	for i in ORDER.size():
		var key: = ORDER[i]
		var m: Dictionary = meta.get(key, {})
		var clip: = StringName("idle_" + key)
		if m.is_empty() or not _lib.has_animation(clip):
			continue
		var r: = Row.new()
		r.key = key
		r.index = i
		r.clip = clip
		r.group = int(m.get("group", i))
		r.arms = bool(m.get("arms", false))
		r.radio = bool(m.get("radio", false))
		r.hand = int(m.get("hand", 1))
		r.cycles = Vector2i(int(m.get("cycles_min", 1)), int(m.get("cycles_max", 1)))
		var h0 = m.get("hips0", null)
		if h0 is Vector3:
			r.hips0 = h0
		r.length = float(m.get("length", _lib.get_animation(clip).length))
		_rows.append(r)
		_by_key[key] = r
	_summary = "%d of %d idle takes" % [_rows.size(), ORDER.size()]
	return _rows


static func summary() -> String:
	rows()
	return _summary


static func ready() -> bool:
	return not rows().is_empty()


static func row(key: String) -> Row:
	rows()
	return _by_key.get(key, null)



static func groups() -> PackedInt32Array:
	var out: = PackedInt32Array()
	for r in rows():
		out.append(r.group)
	return out




static func extend(lib: AnimationLibrary) -> void :
	if rows().is_empty() or _lib == null:
		return
	for r in _rows:
		if not lib.has_animation(r.clip):
			lib.add_animation(r.clip, _lib.get_animation(r.clip))






static func bake_library(keep: Dictionary) -> AnimationLibrary:
	var out: = AnimationLibrary.new()
	var meta: = {}
	var files: = {}
	var rig: = FluidTake.Rig.shared()
	if rig == null:
		return out
	var hips_rest: Vector3 = rig.rest[rig.bones["Hips"]].origin
	for i in ORDER.size():
		var key: = ORDER[i]
		var mirror: = key.ends_with("_m")
		var base: = key.trim_suffix("_m")
		var spec: Dictionary = TAKES.get(base, {})
		if spec.is_empty():
			push_error("idle take: no row '%s'" % base)
			continue
		var c: = FluidTake.prepare(key, DIR + str(spec.file), Vector2.ZERO, 
			{"loop": true, "root": FluidTake.Root.KEEP, "mirror": mirror})
		if c == null:
			continue
		var clip: = StringName("idle_" + key)
		var a: = c.bake(clip, keep)
		if a == null:
			continue
		var seam: = seam_of(c)


		var g: = rig.pose(c.anim, rig.tracks_of(c.anim), c.from)
		var hips: Vector3 = (g[rig.bones["Hips"]] as Transform3D).origin
		if seam > LOOP_SEAM:
			a.loop_mode = Animation.LOOP_NONE
		out.add_animation(clip, a)
		if not files.has(base):
			files[base] = files.size()
		var cyc: Vector2i = spec.get("cycles", Vector2i(1, 1))
		if seam > LOOP_SEAM:
			cyc = Vector2i(1, 1)
		meta[key] = {
			"seam": seam, 
			"group": int(files[base]), 
			"arms": bool(spec.get("arms", false)), 
			"radio": bool(spec.get("radio", false)), 
			"hand": ear_hand(c), 
			"cycles_min": cyc.x, 
			"cycles_max": cyc.y, 
			"hips0": Vector3(hips_rest.x, hips.y, hips_rest.z), 
			"length": c.length, 
			"wander": c.travel_m, 
		}
	out.set_meta(&"rows", meta)
	return out





const LOOP_SEAM: = 0.04


static func seam_of(c: FluidTake) -> float:
	if c.feat.size() < 2:
		return 0.0
	var a: PackedVector3Array = c.feat[0]
	var b: PackedVector3Array = c.feat[c.feat.size() - 1]
	var far: = 0.0
	for k in mini(a.size(), b.size()):
		far = maxf(far, a[k].distance_to(b[k]))
	return far



static func ear_hand(c: FluidTake) -> int:
	var near: = [0.0, 0.0]
	for k in c.feat.size():
		var f: PackedVector3Array = c.feat[k]

		for i in 2:
			if f[2 + i].distance_to(f[0]) < 0.34:
				near[i] += 1.0
	return 0 if near[0] > near[1] else 1



static func describe() -> String:
	var out: = []
	var meta: Dictionary = _lib.get_meta(&"rows", {}) if _lib != null else {}
	for key in ORDER:
		var r: Row = row(key)
		if r == null:
			out.append("%-9s MISSING" % key)
			continue
		out.append("%-9s %5.2f s  group %d  hips %.2f m  wandered %.2f m  %s%s"
			%[key, r.length, r.group, r.hips0.y, float((meta.get(key, {}) as Dictionary).get("wander", 0.0)), 
				"arms the take's, rifle on its sling" if r.arms else "rifle in both hands", 
				("  radio in his %s hand" % ("left" if r.hand == 0 else "right")) if r.radio else ""])
	return "\n".join(out)
