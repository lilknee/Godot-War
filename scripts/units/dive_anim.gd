class_name DiveAnim
extends RefCounted


































const TAKE: = "mixamo_com"




const SAMPLES: = 41








const WINDOW: = {


	"sprint": Vector2(0.0, 1.17), 


	"stand": Vector2(0.15, 2.0), 





	"goalkeeper": Vector2(0.26, 3.18), 
}




const PLAY_TIME: = {
	"sprint": 1.42, 
	"stand": 2.2, 
	"goalkeeper": 2.45, 
}














const CARRY: = {
	"sprint": 0.62, 
	"stand": 0.7, 
	"goalkeeper": 0.84, 
}














const PACE: = {
	"goalkeeper": Vector3(0.4075, 0.6473, 2.6), 
}

const DIR: = "res://Assets/New animations/Grenade near by/"
const SOURCE: = {
	"sprint": DIR + "Sprinting Forward Roll.fbx", 
	"stand": DIR + "Stand To Roll.fbx", 
	"goalkeeper": DIR + "Goalkeeper Diving Save.fbx", 
}











const RUNNING_TAKES: Array[String] = ["sprint"]
const STANDING_TAKES: Array[String] = ["stand", "goalkeeper"]















const DEAL_WEIGHT: = {
	"sprint": 1.0, 
	"stand": 0.15, 
	"goalkeeper": 0.85, 
}



const DEAL_WHEEL: = 20



const RUN_AT: = 1.74



const RIG: = "res://Assets/New soldier/Swat.fbx"



class Clip extends RefCounted:
	var key: = ""
	var anim: Animation = null


	var from: = 0.0
	var length: = 0.0




	var play_time: = 0.0

	var pace: = Vector3.ZERO
	var _pace_total: = 1.0
	var motion_scale: = 1.0




	var travel: = PackedFloat32Array()


	var travel_m: = 0.0


	var carry_m: = 0.0





	var ground_phase: = 1.0





	var end_tip: = Quaternion.IDENTITY



	var end_from_vertical: = 0.0

	var _hips_track_rot: = -1
	var _hips_track_pos: = -1
	var _hips_rest: = Vector3.ZERO
	var _yaw0: = 0.0

	var tracks: = {}













	func phase_time(phase: float) -> float:
		var p: = clampf(phase, 0.0, 1.0)
		if pace.z > 1.0:
			var a: = pace.x
			var b: = pace.y
			var band: = (b - a) / pace.z
			var u: = p * _pace_total
			if u <= a:
				p = u
			elif u <= a + band:
				p = a + (u - a) * pace.z
			else:
				p = b + (u - a - band)
			p = clampf(p, 0.0, 1.0)
		return from + p * length

	static func _read(curve: PackedFloat32Array, phase: float) -> float:
		if curve.is_empty():
			return 0.0
		var x: = clampf(phase, 0.0, 1.0) * float(curve.size() - 1)
		var i: = int(x)
		if i >= curve.size() - 1:
			return curve[curve.size() - 1]
		return lerpf(curve[i], curve[i + 1], x - float(i))

	func travel_at(phase: float) -> float:
		return _read(travel, phase)














	func apply(skel: Skeleton3D, phase: float, w: float, bones: Dictionary) -> void :
		if anim == null or w <= 0.002:
			return
		var t: = phase_time(phase)
		var align: = Quaternion(Vector3.UP, - _yaw0)
		for name in tracks:
			var bone: int = bones.get(name, -1)
			if bone < 0:
				continue
			var pair: Array = tracks[name]
			if pair[0] >= 0:
				var q: Quaternion = anim.rotation_track_interpolate(pair[0], t)
				if pair[0] == _hips_track_rot:






					q = align * q
				skel.set_bone_pose_rotation(bone, 
					skel.get_bone_pose_rotation(bone).slerp(q.normalized(), w))




			if pair[1] >= 0 and pair[1] == _hips_track_pos:
				var v: Vector3 = anim.position_track_interpolate(pair[1], t) * motion_scale
				v.x = _hips_rest.x
				v.z = _hips_rest.z
				skel.set_bone_pose_position(bone, 
					skel.get_bone_pose_position(bone).lerp(v, w))


	static func _yaw_of(q: Quaternion) -> float:
		return Basis(q).get_euler().y





static var _summary: = "no dives"






static var _wheels: = {}


static func summary() -> String:
	return _summary




static func wheel(running: bool) -> PackedStringArray:
	return _wheels.get("run" if running else "stand", PackedStringArray())






const BUCKET_STAND: = 0
const BUCKET_RUN: = 1


static func build() -> Dictionary:
	var out: = {}
	for key in SOURCE:
		var clip: = _prepare(key)
		if clip != null:
			out[key] = clip
	_wheels = {
		"run": _wheel(RUNNING_TAKES, out), 
		"stand": _wheel(STANDING_TAKES, out), 
	}
	_summary = "%d of %d dives" % [out.size(), SOURCE.size()]


	DiveTake.add_clips(out)
	if DiveTake.has_takes():
		_summary += ", " + DiveTake.summary()
	return out












static func _wheel(list: Array[String], ready: Dictionary) -> PackedStringArray:
	var keys: Array[String] = []
	var weight: = PackedFloat32Array()
	var total: = 0.0
	for key in list:
		if not ready.has(key):
			continue
		var w: float = maxf(float(DEAL_WEIGHT.get(key, 1.0)), 0.0001)
		keys.append(key)
		weight.append(w)
		total += w
	var out: = PackedStringArray()
	if keys.is_empty():
		return out
	var credit: = PackedFloat32Array()
	credit.resize(keys.size())
	for _slot in DEAL_WHEEL:
		var best: = 0
		for i in keys.size():
			credit[i] += weight[i]
			if credit[i] > credit[best]:
				best = i
		out.append(keys[best])
		credit[best] -= total
	return out


static func _prepare(key: String) -> Clip:
	var lib: = load(SOURCE[key]) as AnimationLibrary
	if lib == null:
		push_error("dive: cannot load " + SOURCE[key])
		return null
	if not lib.has_animation(TAKE):
		push_error("dive: '%s' has no take '%s'" % [key, TAKE])
		return null
	var skel: = VaultAnim._rig()
	if skel == null:
		return null

	var c: = Clip.new()
	c.key = key
	c.anim = lib.get_animation(TAKE)
	c.motion_scale = skel.motion_scale
	var win: Vector2 = WINDOW[key]
	c.from = win.x
	c.length = maxf(win.y - win.x, 0.05)
	c.pace = PACE.get(key, Vector3.ZERO)
	if c.pace.z > 1.0:


		var band: float = maxf(c.pace.y - c.pace.x, 0.0)
		c._pace_total = 1.0 - band + band / c.pace.z
	c.play_time = float(PLAY_TIME.get(key, c.length))
	c._hips_rest = skel.get_bone_rest(skel.find_bone("Hips")).origin

	for tr in c.anim.get_track_count():
		var bone_name: = str(c.anim.track_get_path(tr)).get_slice(":", 1)
		if not c.tracks.has(bone_name):
			c.tracks[bone_name] = [-1, -1]
		match c.anim.track_get_type(tr):
			Animation.TYPE_ROTATION_3D:
				c.tracks[bone_name][0] = tr
				if bone_name == "Hips":
					c._hips_track_rot = tr
			Animation.TYPE_POSITION_3D:
				c.tracks[bone_name][1] = tr
				if bone_name == "Hips":
					c._hips_track_pos = tr
	if c._hips_track_rot >= 0:
		c._yaw0 = Clip._yaw_of(c.anim.rotation_track_interpolate(c._hips_track_rot, c.from))

	_measure(c, skel)
	return c







static func _measure(c: Clip, skel: Skeleton3D) -> void :
	var n: = skel.get_bone_count()
	var parent: = PackedInt32Array()
	var rest: Array[Transform3D] = []
	var names: = PackedStringArray()
	parent.resize(n)
	rest.resize(n)
	names.resize(n)
	for i in n:
		names[i] = skel.get_bone_name(i)
		parent[i] = skel.get_bone_parent(i)
		rest[i] = skel.get_bone_rest(i)
	var hips: = skel.find_bone("Hips")
	var head: = skel.find_bone("Head")

	var flat: = PackedFloat32Array()
	var hips_y: = PackedFloat32Array()
	var first: = Vector2.ZERO
	var q0: = Quaternion.IDENTITY
	var q1: = Quaternion.IDENTITY
	var axis1: = Vector3.UP
	flat.resize(SAMPLES)
	hips_y.resize(SAMPLES)

	for k in SAMPLES:
		var t: = c.phase_time(float(k) / float(SAMPLES - 1))
		var glob: = _pose(c, names, parent, rest, n, t)
		var hp: Vector3 = glob[hips].origin
		if k == 0:
			first = Vector2(hp.x, hp.z)
			q0 = glob[hips].basis.orthonormalized().get_rotation_quaternion()
		if k == SAMPLES - 1:
			q1 = glob[hips].basis.orthonormalized().get_rotation_quaternion()
			axis1 = (glob[head].origin - hp).normalized()
		flat[k] = (Vector2(hp.x, hp.z) - first).length()
		hips_y[k] = hp.y












	var run: = 0.0
	for k in SAMPLES:
		run = maxf(run, flat[k])
		flat[k] = run
	c.travel_m = flat[SAMPLES - 1]
	c.carry_m = c.travel_m * float(CARRY.get(c.key, 1.0))
	for k in SAMPLES:
		flat[k] = flat[k] / maxf(c.travel_m, 0.001)
	c.travel = flat




	var floor_y: = hips_y[0]
	for k in SAMPLES:
		floor_y = minf(floor_y, hips_y[k])
	c.ground_phase = 1.0
	for k in SAMPLES:
		if hips_y[k] <= floor_y + 0.05:
			c.ground_phase = float(k) / float(SAMPLES - 1)
			break

	c.end_tip = (q1 * q0.inverse()).normalized()
	c.end_from_vertical = acos(clampf(axis1.y, -1.0, 1.0))


static func _pose(c: Clip, names: PackedStringArray, parent: PackedInt32Array, 
		rest: Array[Transform3D], n: int, t: float) -> Array:
	var out: Array[Transform3D] = []
	out.resize(n)
	for i in n:
		var lt: = rest[i]
		var pair: Array = c.tracks.get(names[i], [-1, -1])
		if pair[0] >= 0:
			lt.basis = Basis(c.anim.rotation_track_interpolate(pair[0], t).normalized())
		if pair[1] >= 0:
			lt.origin = c.anim.position_track_interpolate(pair[1], t) * c.motion_scale
		var p: = parent[i]
		out[i] = (out[p] * lt) if p >= 0 else lt
	return out
