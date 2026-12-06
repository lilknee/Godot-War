class_name GaitAnim
extends RefCounted




































































const TAKE: = "mixamo_com"



const SAMPLE_FPS: = 30.0









const JOG_SPEED: = 2.5























const ESCORT_SPEED: = Soldier.DRAG_SPEED












const GUARD_SPEED: = 1.25





const LIMP_SPEED: = 1.7





const LIMP_WALK_SPEED: = 1.22
const LIMP_BACK_SPEED: = 0.84
const LIMP_RUN_BACK_SPEED: = 1.69


const LIMP_KEYS: = ["limp_walk", "limp_back", "limp_run_back", "limp_idle", "jog_hurt"]
static var limp_ready: = false









const CROUCH_WALK_SPEED: = 1.1
const CROUCH_RUN_SPEED: = Soldier.RUN_SPEED * (1.0 - 0.55)



const CROUCH_LIFT: = 0.25





const CLIPS: = [



	{"key": "run_rifle", "tier": "run", 
		"src": "res://Assets/New animations/Run animations/Rifle Run.fbx"}, 
	{"key": "run_firing", "tier": "run", 
		"src": "res://Assets/New animations/Run animations/Firing Rifle.fbx"}, 


	{"key": "run_fast", "tier": "run", 
		"src": "res://Assets/New animations/Run animations/Fast Run.fbx"}, 
	{"key": "run_open", "tier": "run", 
		"src": "res://Assets/New animations/Run animations/Standard Run.fbx"}, 


	{"key": "jog_easy", "tier": "jog", 
		"src": "res://Assets/New animations/Run animations/Running.fbx"}, 
	{"key": "jog_low", "tier": "jog", 
		"src": "res://Assets/New animations/Run animations/Crouched Run.fbx"}, 


	{"key": "jog_hurt", "tier": "jog", "mirror": true, 
		"src": "res://Assets/New animations/When shot run like this/Injured Run.fbx"}, 























	{"key": "idle_easy", "tier": "idle", 
		"src": "res://Assets/New animations/Idle/Idle.fbx"}, 
























































	{"key": "escort_crouch", "tier": "escort", "reverse": true, "lift": 0.2, 
		"retime": 1.45, "src": "res://Assets/crouch/Firing Rifle.fbx"}, 














	{"key": "walk_guard", "tier": "guard", 
		"src": "res://Assets/surrender system animations/surrender system/Firing Rifle (1).fbx"}, 




	{"key": "idle_guard", "tier": "idle", 
		"src": "res://Assets/surrender system animations/surrender system/Rifle Aiming Idle.fbx"}, 









	{"key": "cw_fwd", "tier": "crouch_run", "lift": CROUCH_LIFT, 
		"src": "res://Assets/fluid/crouch_fwd.res"}, 
	{"key": "cw_fl", "tier": "crouch_run", "lift": CROUCH_LIFT, 
		"src": "res://Assets/crouch/Walk Crouching Forward Left.fbx"}, 
	{"key": "cw_fr", "tier": "crouch_run", "lift": CROUCH_LIFT, 
		"src": "res://Assets/crouch/Walk Crouching Forward Right.fbx"}, 
	{"key": "cw_right", "tier": "crouch_run", "lift": CROUCH_LIFT, 
		"src": "res://Assets/crouch/Walk Crouching Right.fbx"}, 
	{"key": "cw_left", "tier": "crouch_run", "lift": CROUCH_LIFT, 
		"src": "res://Assets/fluid/crouch_left.res"}, 
	{"key": "cw_back", "tier": "crouch_run", "lift": CROUCH_LIFT, 
		"src": "res://Assets/crouch/Walk Crouching Backward.fbx"}, 



	{"key": "cw_slow_fwd", "tier": "crouch_walk", "lift": CROUCH_LIFT, 
		"src": "res://Assets/crouch/Firing Rifle.fbx"}, 
	{"key": "cw_slow_back", "tier": "crouch_walk", "reverse": true, "lift": CROUCH_LIFT, 
		"src": "res://Assets/crouch/Firing Rifle.fbx"}, 
	{"key": "cw_slow_right", "tier": "crouch_walk", "lift": CROUCH_LIFT, 
		"src": "res://Assets/crouch/Crouch Walk Strafe Right.fbx"}, 
	{"key": "cw_slow_left", "tier": "crouch_walk", "lift": CROUCH_LIFT, 
		"src": "res://Assets/fluid/crouch_strafe_left.res"}, 






	{"key": "limp_walk", "tier": "limp_walk", "mirror": true, "lift": 0.2, 
		"src": "res://Assets/New animations/When shot run like this/Injured Walk.fbx"}, 
	{"key": "limp_back", "tier": "limp_back", "mirror": true, "lift": 0.2, 
		"src": "res://Assets/New animations/When shot run like this/Injured Walk Backwards.fbx"}, 
	{"key": "limp_run_back", "tier": "limp_run_back", "mirror": true, "lift": 0.2, 
		"src": "res://Assets/New animations/When shot run like this/Injured Run Backwards.fbx"}, 
	{"key": "limp_idle", "tier": "idle", "mirror": true, "lift": 0.2, 
		"src": "res://Assets/New animations/When shot run like this/Injured Idle.fbx"}, 
]





const RETIME_MAX: = 1.35

















const LIFT_SPREAD: = 0.1



const LIFT_REF: = "walking_gun"



static var _summary: = "no downloaded gaits"





static var enabled: = true











static func extend(lib: AnimationLibrary) -> void :
	if not enabled:
		_summary = "downloaded gaits off (--nogaits)"
		return
	var skel: = VaultAnim._rig()
	if skel == null:
		push_error("gait: no rig to measure against")
		return
	if not lib.has_animation(LIFT_REF):
		push_error("gait: the library has no '%s' to measure against" % LIFT_REF)
		return
	var rig: = _Rig.new(skel)







	var keep: = {}
	var ref_anim: Animation = lib.get_animation(LIFT_REF)
	for tr in ref_anim.get_track_count():
		keep[str(ref_anim.track_get_path(tr)).get_slice(":", 1)] = true
	var ref_lift: = rig.mean_lift(ref_anim)
	var added: = 0
	var speeds: = tier_speeds()

	for spec in CLIPS:
		var baked: = _bake(spec, rig, keep, speeds[spec["tier"]], ref_lift)
		if baked == null:
			continue
		lib.add_animation(spec["key"], baked)
		added += 1

		if bool(spec.get("mirror", false)):
			var m: Animation = RiseAnim._mirrored(baked, skel, 0.0, baked.length)
			m.loop_mode = Animation.LOOP_LINEAR
			m.step = 1.0 / SAMPLE_FPS
			lib.add_animation(String(spec["key"]) + "_m", m)

	limp_ready = true
	for k: String in LIMP_KEYS:
		if not lib.has_animation(StringName(k)) or not lib.has_animation(StringName(k + "_m")):
			limp_ready = false
	_summary = "%d of %d downloaded gaits%s" % [added, CLIPS.size(), "" if limp_ready else ", NO wounded walk"]


static func summary() -> String:
	return _summary










static func tier_speeds() -> Dictionary:
	return {"run": Soldier.RUN_SPEED, "jog": JOG_SPEED, 
		"walk": Soldier.WALK_SPEED, "idle": 0.0, "escort": ESCORT_SPEED, 
		"guard": GUARD_SPEED, 
		"crouch_walk": CROUCH_WALK_SPEED, "crouch_run": CROUCH_RUN_SPEED, 
		"limp_walk": LIMP_WALK_SPEED, "limp_back": LIMP_BACK_SPEED, "limp_run_back": LIMP_RUN_BACK_SPEED}



static func _bake(spec: Dictionary, rig: _Rig, keep: Dictionary, speed: float, 
		ref_lift: float) -> Animation:
	var key: String = spec["key"]
	var lib: = load(spec["src"]) as AnimationLibrary
	if lib == null:
		push_error("gait: cannot load " + str(spec["src"]))
		return null
	if not lib.has_animation(TAKE):
		push_error("gait: '%s' has no take '%s'" % [key, TAKE])
		return null
	var s: Animation = lib.get_animation(TAKE)
	if s.length <= 0.01:
		push_error("gait: '%s' is empty" % key)
		return null



	var rot: = {}
	var hips_pos: = -1
	for tr in s.get_track_count():
		var bone: = str(s.track_get_path(tr)).get_slice(":", 1)
		if not keep.has(bone) or not rig.bones.has(bone):
			continue
		match s.track_get_type(tr):
			Animation.TYPE_ROTATION_3D:
				rot[bone] = tr
			Animation.TYPE_POSITION_3D:
				if bone == "Hips":
					hips_pos = tr





	var length: = s.length
	var authored: = 0.0
	if speed > 0.01:
		var travel: = rig.travel(s, hips_pos)
		if travel < 0.4:
			push_error("gait: '%s' carries no travel to pace it by" % key)
			return null
		authored = travel / s.length
		length = travel / speed
		var retime: float = maxf(length / s.length, s.length / length)
		if retime > float(spec.get("retime", RETIME_MAX)):
			push_error("gait: '%s' is authored at %.2f m/s and would have to be retimed %.2fx to sit at %.2f -- dropped"
				%[key, authored, retime, speed])
			return null



	var lift: = rig.mean_lift(s)
	if absf(lift - ref_lift) > float(spec.get("lift", LIFT_SPREAD)):
		push_error("gait: '%s' draws a man %.3f m at the hip against '%s's %.3f, which is %.0f cm out of the %.0f the set already spans -- dropped"
			%[key, lift, LIFT_REF, ref_lift, absf(lift - ref_lift) * 100.0, 
				LIFT_SPREAD * 100.0])
		return null

	var a: = Animation.new()
	a.length = length
	a.loop_mode = Animation.LOOP_LINEAR
	a.step = 1.0 / SAMPLE_FPS
	var steps: = maxi(2, int(ceil(length * SAMPLE_FPS)) + 1)

	var hips_rest: = rig.rest[rig.bones["Hips"]].origin
	for bone in keep:
		if not rig.bones.has(bone):
			continue
		var src_rot: int = rot.get(bone, -1)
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
		var back: bool = spec.get("reverse", false)
		for k in steps:
			var u: = float(k) / float(steps - 1)
			var t: = length * u




			var st: float = s.length * (1.0 - u) if back else s.length * u
			var q: Quaternion = s.rotation_track_interpolate(src_rot, st)\
			if src_rot >= 0 else rest_q
			a.rotation_track_insert_key(rt, t, q.normalized())
			if pt < 0:
				continue






			var v: = hips_rest
			if hips_pos >= 0:
				v.y = s.position_track_interpolate(hips_pos, st).y * rig.motion_scale
			a.position_track_insert_key(pt, t, v / rig.motion_scale)
	return a










class _Rig extends RefCounted:
	var bones: = {}
	var names: PackedStringArray = []
	var parent: = PackedInt32Array()
	var rest: Array[Transform3D] = []
	var motion_scale: = 1.0
	var _feet: Array[int] = []
	var _hips: = -1

	func _init(skel: Skeleton3D) -> void :
		motion_scale = skel.motion_scale
		var n: = skel.get_bone_count()
		parent.resize(n)
		rest.resize(n)
		names.resize(n)
		for i in n:
			names[i] = skel.get_bone_name(i)
			bones[names[i]] = i
			parent[i] = skel.get_bone_parent(i)
			rest[i] = skel.get_bone_rest(i)
		_hips = skel.find_bone("Hips")




		for b in ["LeftToes", "RightToes", "LeftFoot", "RightFoot"]:
			var i: = skel.find_bone(b)
			if i >= 0:
				_feet.append(i)


	func travel(a: Animation, hips_pos: int) -> float:
		if hips_pos < 0:
			return 0.0
		var lo: = Vector2(1000000000.0, 1000000000.0)
		var hi: = - lo
		for k in 32:
			var v: = a.position_track_interpolate(hips_pos, 
				a.length * float(k) / 31.0) * motion_scale
			lo = Vector2(minf(lo.x, v.x), minf(lo.y, v.z))
			hi = Vector2(maxf(hi.x, v.x), maxf(hi.y, v.z))
		return (hi - lo).length()










	func mean_lift(a: Animation) -> float:
		var rot: = {}
		var pos: = {}
		for tr in a.get_track_count():
			var bone: = str(a.track_get_path(tr)).get_slice(":", 1)
			if not bones.has(bone):
				continue
			match a.track_get_type(tr):
				Animation.TYPE_ROTATION_3D: rot[bone] = tr
				Animation.TYPE_POSITION_3D: pos[bone] = tr
		var acc: = 0.0
		var n: = 24
		for k in n:
			var glob: = pose(a, rot, pos, a.length * float(k) / float(n - 1))
			var foot: = 1000000000.0
			for f in _feet:
				foot = minf(foot, glob[f].origin.y)
			acc += glob[_hips].origin.y - foot
		return acc / float(n)


	func pose(a: Animation, rot: Dictionary, pos: Dictionary, t: float) -> Array:
		var n: = rest.size()
		var out: Array[Transform3D] = []
		out.resize(n)
		for i in n:
			var lt: = rest[i]
			var bone: = names[i]
			if rot.has(bone):
				lt.basis = Basis(a.rotation_track_interpolate(rot[bone], t).normalized())
			if pos.has(bone):
				lt.origin = a.position_track_interpolate(pos[bone], t) * motion_scale
			var p: = parent[i]
			out[i] = (out[p] * lt) if p >= 0 else lt
		return out
