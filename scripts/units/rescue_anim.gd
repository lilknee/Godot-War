class_name RescueAnim
extends RefCounted












































































































































const TAKE: = "mixamo_com"
const DIR: = "res://Assets/healing system new/"

const SOURCE: = {
	"grip": DIR + "Pull Heavy Object Start.fbx", 
	"haul": DIR + "Pull Heavy Object.fbx", 
	"pump": DIR + "Administering Cpr.fbx", 
	"check": DIR + "Administering Cpr.fbx", 
}





const WINDOW: = {


	"grip": Vector2(0.0, 1.35), 

	"haul": Vector2(0.0, 1.1), 


	"pump": Vector2(0.928, 1.524), 


	"check": Vector2(2.05, 2.85), 
}














const PLAY_TIME: = {
	"grip": 1.05, 
	"haul": 0.86, 
	"pump": 1.0 / SoldierPose.CPR_HZ, 
	"check": 1.0, 
}


const LOOPS: = {"grip": false, "haul": true, "pump": true, "check": false}








const UPPER: = [
	"Hips", "Spine", "Chest", "UpperChest", "Neck", "Head", 
	"LeftShoulder", "LeftUpperArm", "LeftLowerArm", "LeftHand", 
	"RightShoulder", "RightUpperArm", "RightLowerArm", "RightHand", 
]
const LEGS: = [
	"LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "LeftToes", 
	"RightUpperLeg", "RightLowerLeg", "RightFoot", "RightToes", 
]



const WHOLE_BODY: = {"grip": false, "haul": false, "pump": true, "check": true}


const SAMPLES: = 41



class Clip extends RefCounted:
	var key: = ""
	var anim: Animation = null
	var from: = 0.0
	var length: = 0.0
	var play_time: = 1.0
	var loops: = false
	var whole_body: = false
	var motion_scale: = 1.0



	var tracks: = {}



	var yaw: = PackedFloat32Array()
	var yaw_total: = 0.0




	var push: = PackedFloat32Array()


	var push_span: = 0.0



	var hips_y: = PackedFloat32Array()
	var head_y: = PackedFloat32Array()



	var lean: = PackedFloat32Array()


	var lean_mean: = 0.0



	var untwist: = PackedFloat32Array()
	var unroll: = PackedFloat32Array()

	var _hips_track_pos: = -1
	var _hips_rest: = Vector3.ZERO

	static func _read(curve: PackedFloat32Array, phase: float) -> float:
		if curve.is_empty():
			return 0.0
		var x: = clampf(phase, 0.0, 1.0) * float(curve.size() - 1)
		var i: = int(x)
		if i >= curve.size() - 1:
			return curve[curve.size() - 1]
		return lerpf(curve[i], curve[i + 1], x - float(i))

	func phase_time(phase: float) -> float:
		return from + clampf(phase, 0.0, 1.0) * length


	func yaw_at(phase: float) -> float:
		return _read(yaw, phase)


	func push_at(phase: float) -> float:
		return _read(push, phase)

	func hips_at(phase: float) -> float:
		return _read(hips_y, phase)

	func head_at(phase: float) -> float:
		return _read(head_y, phase)


	func lean_at(phase: float) -> float:
		return _read(lean, phase)



	func untwist_at(phase: float) -> float:
		return _read(untwist, phase)

	func unroll_at(phase: float) -> float:
		return _read(unroll, phase)







	func apply(skel: Skeleton3D, phase: float, w: float, bones: Dictionary) -> void :
		if anim == null or w <= 0.002:
			return
		var t: = phase_time(phase)
		var unyaw: = Quaternion(Vector3.UP, - yaw_at(phase))
		var hips: int = bones.get("Hips", -1)
		for name in tracks:
			var bone: int = bones.get(name, -1)
			if bone < 0:
				continue
			var pair: Array = tracks[name]
			if pair[0] >= 0:
				var q: Quaternion = anim.rotation_track_interpolate(pair[0], t)
				if bone == hips:
					q = unyaw * q
				skel.set_bone_pose_rotation(bone, 
					skel.get_bone_pose_rotation(bone).slerp(q.normalized(), w))
			if whole_body and pair[1] >= 0 and pair[1] == _hips_track_pos:
				var v: Vector3 = anim.position_track_interpolate(pair[1], t) * motion_scale



				v.x = _hips_rest.x
				v.z = _hips_rest.z
				skel.set_bone_pose_position(bone, 
					skel.get_bone_pose_position(bone).lerp(v, w))




static var _summary: = "no rescue takes"


static func summary() -> String:
	return _summary



static func build() -> Dictionary:
	var out: = {}
	if not Soldier.rescue_takes:
		_summary = "rescue takes off (--norescueanim)"
		return out
	for key in SOURCE:
		var clip: = _prepare(key)
		if clip != null:
			out[key] = clip
	_summary = "%d of %d rescue takes" % [out.size(), SOURCE.size()]
	return out


static func _prepare(key: String) -> Clip:
	var lib: = load(SOURCE[key]) as AnimationLibrary
	if lib == null:
		push_warning("rescue: cannot load " + SOURCE[key])
		return null
	if not lib.has_animation(TAKE):
		push_warning("rescue: '%s' has no take '%s'" % [key, TAKE])
		return null
	var skel: = _rig()
	if skel == null:
		return null

	var c: = Clip.new()
	c.key = key
	c.anim = lib.get_animation(TAKE)
	c.motion_scale = skel.motion_scale
	var win: Vector2 = WINDOW[key]
	c.from = win.x
	c.length = maxf(win.y - win.x, 0.05)
	c.play_time = float(PLAY_TIME.get(key, c.length))
	c.loops = bool(LOOPS.get(key, false))
	c.whole_body = bool(WHOLE_BODY.get(key, false))
	c._hips_rest = skel.get_bone_rest(skel.find_bone("Hips")).origin






	var allowed: = {}
	for n in UPPER:
		allowed[n] = true
	if c.whole_body:
		for n in LEGS:
			allowed[n] = true
	for tr in c.anim.get_track_count():
		var bone_name: = str(c.anim.track_get_path(tr)).get_slice(":", 1)
		if not allowed.has(bone_name):
			continue
		if not c.tracks.has(bone_name):
			c.tracks[bone_name] = [-1, -1]
		match c.anim.track_get_type(tr):
			Animation.TYPE_ROTATION_3D:
				c.tracks[bone_name][0] = tr
			Animation.TYPE_POSITION_3D:
				c.tracks[bone_name][1] = tr
				if bone_name == "Hips":
					c._hips_track_pos = tr

	_measure(c, skel)
	return c





static func _rig() -> Skeleton3D:
	return VaultAnim._rig()








static func _measure(c: Clip, skel: Skeleton3D) -> void :
	var n: = skel.get_bone_count()
	var parent: = PackedInt32Array()
	var rest: Array[Transform3D] = []
	parent.resize(n)
	rest.resize(n)
	for i in n:
		parent[i] = skel.get_bone_parent(i)
		rest[i] = skel.get_bone_rest(i)




	var rot: = {}
	var pos: = {}
	for tr in c.anim.get_track_count():
		var b: = skel.find_bone(str(c.anim.track_get_path(tr)).get_slice(":", 1))
		if b < 0:
			continue
		match c.anim.track_get_type(tr):
			Animation.TYPE_ROTATION_3D:
				rot[b] = tr
			Animation.TYPE_POSITION_3D:
				pos[b] = tr
	var hips: = skel.find_bone("Hips")
	var head: = skel.find_bone("Head")
	var lh: = skel.find_bone("LeftHand")
	var rh: = skel.find_bone("RightHand")
	var chest: = skel.find_bone("UpperChest")
	if chest < 0:
		chest = skel.find_bone("Chest")

	c.yaw.resize(SAMPLES)
	c.hips_y.resize(SAMPLES)
	c.head_y.resize(SAMPLES)
	c.lean.resize(SAMPLES)
	c.untwist.resize(SAMPLES)
	c.unroll.resize(SAMPLES)
	var hand: = PackedFloat32Array()
	hand.resize(SAMPLES)
	for k in SAMPLES:
		var phase: = float(k) / float(SAMPLES - 1)
		var glob: = _pose_at(c, rot, pos, parent, rest, n, c.phase_time(phase))
		c.yaw[k] = _twist_y((glob[hips] as Transform3D).basis)
		c.hips_y[k] = (glob[hips] as Transform3D).origin.y
		c.head_y[k] = (glob[head] as Transform3D).origin.y if head >= 0 else 0.0



		c.lean[k] = 0.0 if chest < 0 else - asin(clampf(
			((glob[chest] as Transform3D).basis * SoldierPose.FWD).y, -1.0, 1.0))




		if chest >= 0:
			var cb: Basis = (glob[chest] as Transform3D).basis
			c.untwist[k] = _twist_y(cb) - c.yaw[k]
			c.unroll[k] = asin(clampf(cb.x.y, -1.0, 1.0))
		hand[k] = 0.0 if lh < 0 or rh < 0 else\
		((glob[lh] as Transform3D).origin.y + (glob[rh] as Transform3D).origin.y) * 0.5


	for k in range(1, SAMPLES):
		c.yaw[k] = c.yaw[k - 1] + wrapf(c.yaw[k] - c.yaw[k - 1], - PI, PI)
	c.yaw_total = c.yaw[SAMPLES - 1] - c.yaw[0]
	for k in SAMPLES:
		c.lean_mean += c.lean[k]
	c.lean_mean /= float(SAMPLES)




























	if c.key == "pump":





















		var drift: float = hand[SAMPLES - 1] - hand[0]
		for k in SAMPLES:
			hand[k] -= drift * float(k) / float(SAMPLES - 1)
		var top: float = hand[0]
		var bottom: = 99.0
		for k in SAMPLES:
			bottom = minf(bottom, hand[k])
		c.push_span = top - bottom
		c.push.resize(SAMPLES)
		for k in SAMPLES:



			c.push[k] = 0.0 if c.push_span < 0.004 else\
			clampf((top - hand[k]) / c.push_span, 0.0, 1.0)








static func _twist_y(b: Basis) -> float:
	var q: = b.get_rotation_quaternion()
	if absf(q.y) < 1e-08 and absf(q.w) < 1e-08:
		return 0.0
	return 2.0 * atan2(q.y, q.w)



static func _pose_at(c: Clip, rot: Dictionary, pos: Dictionary, parent: PackedInt32Array, 
		rest: Array[Transform3D], n: int, t: float) -> Array:
	var loc: Array[Transform3D] = []
	loc.resize(n)
	for i in n:
		var tr: Transform3D = rest[i]
		if rot.has(i):
			tr.basis = Basis(c.anim.rotation_track_interpolate(rot[i], t).normalized())
		if pos.has(i):
			tr.origin = c.anim.position_track_interpolate(pos[i], t) * c.motion_scale
		loc[i] = tr
	var glob: Array[Transform3D] = []
	glob.resize(n)
	for i in n:
		var p: = parent[i]
		glob[i] = loc[i] if p < 0 else glob[p] * loc[i]
	return glob




static func describe(clips: Dictionary) -> String:
	var out: = []
	for key in SOURCE:
		if not clips.has(key):
			out.append("%s: MISSING" % key)
			continue
		var c: Clip = clips[key]
		var extra: = ""
		if key == "pump":
			extra = "  stroke %.3f m" % c.push_span
		out.append("%s: window %.2f--%.2f (%.2f s) played in %.2f  %s  yaw %+.1f deg  hips %.2f--%.2f%s"
			%[key, c.from, c.from + c.length, c.length, c.play_time, 
				"loops" if c.loops else "one-shot", rad_to_deg(c.yaw_total), 
				_lo(c.hips_y), _hi(c.hips_y), extra])
	return "\n".join(out)


static func _lo(v: PackedFloat32Array) -> float:
	var r: = 99.0
	for x in v:
		r = minf(r, x)
	return r


static func _hi(v: PackedFloat32Array) -> float:
	var r: = -99.0
	for x in v:
		r = maxf(r, x)
	return r
