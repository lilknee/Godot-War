class_name HurtTake
extends RefCounted










































const DIR: = "res://Assets/hurt_takes/"
const BAKED: = "res://Assets/hurt_takes/hurt_takes.res"


const TAKES: = {
	"rest": {"file": "Laying.fbx"}, 
	"breath": {"file": "Laying Breathless.fbx", "cycles": Vector2i(3, 6)}, 
	"gesture": {"file": "Laying Hand Gesture.fbx", "cycles": Vector2i(1, 2)}, 
	"cough": {"file": "Laying Mild Cough.fbx", "cycles": Vector2i(1, 2)}, 
	"moan": {"file": "Laying Moaning.fbx", "cycles": Vector2i(1, 3)}, 
	"cough_hard": {"file": "Laying Severe Cough.fbx", "cycles": Vector2i(1, 2)}, 
	"head": {"file": "Laying Shaking Head.fbx", "cycles": Vector2i(1, 3)}, 
	"shrug": {"file": "Laying Shrugging.fbx", "cycles": Vector2i(1, 2)}, 
	"shirt": {"file": "Picking At Shirt.fbx", "cycles": Vector2i(2, 4)}, 
	"weak_hand": {"file": "Stroke Hand Gesture.fbx", "cycles": Vector2i(1, 3)}, 
	"weak_shrug": {"file": "Stroke Shrugging.fbx", "cycles": Vector2i(1, 2)}, 
	"seizure": {"file": "Tonic Seizure.fbx"}, 
	"mouth": {"file": "Using An Inhaler.fbx", "cycles": Vector2i(1, 2)}, 
}


const ORDER: Array[String] = ["rest", "breath", "gesture", "cough", "moan", "cough_hard", "head", "shrug", 
	"shirt", "weak_hand", "weak_shrug", "seizure", "mouth", 
	"rest_m", "breath_m", "gesture_m", "cough_m", "moan_m", "cough_hard_m", "head_m", "shrug_m", 
	"shirt_m", "weak_hand_m", "weak_shrug_m", "seizure_m", "mouth_m"]

const KEEP_REF: = "walking_gun"

const FOOT_R: = 0.055



static var enabled: = not UserArgs.args.has("--nohurttakes")


class Row extends RefCounted:
	var key: = ""
	var index: = 0
	var clip: = &""
	var group: = 0
	var rest: = false

	var loops: = true
	var cycles: = Vector2i(1, 1)
	var length: = 0.0



	var hips0: = Vector3.ZERO
	var chest_rel: = Vector3.ZERO
	var head_rel: = Vector3.ZERO
	var foot_rel: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]


static var _rows: Array[Row] = []
static var _acts: Array[Row] = []
static var _by_key: = {}
static var _lib: AnimationLibrary = null
static var _built: = false
static var _summary: = "no hurt takes"


static func rows() -> Array[Row]:
	if _built:
		return _rows
	_built = true
	if not enabled:
		_summary = "hurt takes off (--nohurttakes)"
		return _rows
	if not ResourceLoader.exists(BAKED):
		_summary = "hurt takes not baked (tools/bake_idle_hurt.gd)"
		return _rows
	_lib = load(BAKED) as AnimationLibrary
	if _lib == null:
		_summary = "hurt takes: %s would not load" % BAKED
		return _rows
	var meta: Dictionary = _lib.get_meta(&"rows", {})
	for i in ORDER.size():
		var key: = ORDER[i]
		var m: Dictionary = meta.get(key, {})
		var clip: = StringName("hurt_" + key)
		if m.is_empty() or not _lib.has_animation(clip):
			continue
		var r: = Row.new()
		r.key = key
		r.index = i
		r.clip = clip
		r.group = int(m.get("group", i))
		r.rest = bool(m.get("rest", false))
		r.loops = bool(m.get("loops", true))
		r.cycles = Vector2i(int(m.get("cycles_min", 1)), int(m.get("cycles_max", 1)))
		r.length = float(m.get("length", _lib.get_animation(clip).length))
		r.hips0 = m.get("hips0", Vector3.ZERO)
		r.chest_rel = m.get("chest_rel", Vector3.ZERO)
		r.head_rel = m.get("head_rel", Vector3.ZERO)
		r.foot_rel = [m.get("foot_l", Vector3.ZERO), m.get("foot_r", Vector3.ZERO)]
		_rows.append(r)
		_by_key[key] = r
		if not r.rest:
			_acts.append(r)
	if not _by_key.has("rest"):

		_rows.clear()
		_acts.clear()
		_by_key.clear()
		_summary = "hurt takes: no rest take"
		return _rows
	_summary = "%d of %d hurt takes" % [_rows.size(), ORDER.size()]

	HurtPose.acts_off = true
	return _rows


static func summary() -> String:
	rows()
	return _summary


static func ready() -> bool:
	return not rows().is_empty()


static func row(key: String) -> Row:
	rows()
	return _by_key.get(key, null)



static func acts() -> Array[Row]:
	rows()
	return _acts


static func act_groups() -> PackedInt32Array:
	var out: = PackedInt32Array()
	for r in acts():
		out.append(r.group)
	return out



static func rest_for(mirror: bool) -> Row:
	var r: Row = row("rest_m") if mirror else null
	return r if r != null else row("rest")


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
			push_error("hurt take: no row '%s'" % base)
			continue
		var c: = FluidTake.prepare(key, DIR + str(spec.file), Vector2.ZERO, 
			{"loop": true, "root": FluidTake.Root.KEEP, "mirror": mirror})
		if c == null:
			continue
		var clip: = StringName("hurt_" + key)
		var a: = c.bake(clip, keep)
		if a == null:
			continue

		var seam: = IdleTake.seam_of(c)
		var loops: = seam <= IdleTake.LOOP_SEAM
		if not loops:
			a.loop_mode = Animation.LOOP_NONE

		var g: = rig.pose(c.anim, rig.tracks_of(c.anim), c.from)
		var hips: Vector3 = (g[rig.bones["Hips"]] as Transform3D).origin
		var fl: Vector3 = (g[rig.bones["LeftFoot"]] as Transform3D).origin
		var fr: Vector3 = (g[rig.bones["RightFoot"]] as Transform3D).origin
		var drop: = minf(fl.y, fr.y) - FOOT_R
		_lower(a, drop / rig.motion_scale)
		var far: = c.travel_m
		out.add_animation(clip, a)
		if not files.has(base):
			files[base] = files.size()
		var cyc: Vector2i = spec.get("cycles", Vector2i(1, 1))
		if not loops:
			cyc = Vector2i(1, 1)
		meta[key] = {
			"seam": seam, 
			"loops": loops, 
			"group": int(files[base]), 
			"rest": base == "rest", 
			"cycles_min": cyc.x, 
			"cycles_max": cyc.y, 
			"length": c.length, 
			"hips0": Vector3(hips_rest.x, hips.y - drop, hips_rest.z), 
			"chest_rel": (g[rig.bones["UpperChest"]] as Transform3D).origin - hips, 
			"head_rel": (g[rig.bones["Head"]] as Transform3D).origin - hips, 
			"foot_l": fl - hips, 
			"foot_r": fr - hips, 
			"drop": drop, 
			"wander": far, 
		}
	out.set_meta(&"rows", meta)
	return out




static func _lower(a: Animation, by: float) -> void :
	var pt: = a.find_track(NodePath("%GeneralSkeleton:Hips"), Animation.TYPE_POSITION_3D)
	if pt < 0 or absf(by) < 1e-06:
		return
	for k in a.track_get_key_count(pt):
		var p: Vector3 = a.track_get_key_value(pt, k)
		a.track_set_key_value(pt, k, Vector3(p.x, p.y - by, p.z))


static func describe() -> String:
	var out: = []
	var meta: Dictionary = _lib.get_meta(&"rows", {}) if _lib != null else {}
	for key in ORDER:
		var r: Row = row(key)
		if r == null:
			out.append("%-13s MISSING" % key)
			continue
		var m: Dictionary = meta.get(key, {})
		out.append("%-13s %5.2f s  group %2d  lowered %.2f m  hips %.2f m  head %+.2f m off them  wandered %.2f m%s"
			%[key, r.length, r.group, float(m.get("drop", 0.0)), r.hips0.y, r.head_rel.y, 
				float(m.get("wander", 0.0)), "  (the rest)" if r.rest else ""])
	return "\n".join(out)
