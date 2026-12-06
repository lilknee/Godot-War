class_name RideAnim
extends RefCounted





























































const SAMPLES: = 33

const TAKE: = "mixamo_com"
const RIG: = "res://Assets/New soldier/Swat.fbx"
const DIR: = "res://Assets/vehicles jump animations/"

const SOURCE: = {
	"climb": DIR + "Climbing.fbx", 
	"drop_step": DIR + "Jumping Down.fbx", 
	"drop_land": DIR + "Jumping Down (1).fbx", 
	"drop_roll": DIR + "Jumping Down (2).fbx", 
}






const WINDOW: = {



	"climb": Vector2(0.04, 1.83), 



	"drop_step": Vector2(0.6, 2.45), 


	"drop_land": Vector2(0.62, 2.55), 




	"drop_roll": Vector2(0.45, 4.1), 
}




const DROPS: Array[String] = ["drop_step", "drop_land", "drop_roll"]



class Clip extends RefCounted:
	var key: = ""
	var anim: Animation = null


	var from: = 0.0
	var length: = 0.0
	var motion_scale: = 1.0



	var travel: = PackedFloat32Array()


	var travel_m: = 0.0




	var rise_m: = 0.0


	var lift: = PackedFloat32Array()
	var foot_peak: = 0.0





	var ground_phase: = 1.0




	var _hips_y0: = 0.0
	var _hips_y1: = 0.0

	var _hips_track_rot: = -1
	var _hips_track_pos: = -1
	var _hips_rest: = Vector3.ZERO

	var tracks: = {}

	func phase_time(phase: float) -> float:
		return from + clampf(phase, 0.0, 1.0) * length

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



	func lift_at(phase: float) -> float:
		if foot_peak <= 0.0001:
			return 0.0
		return clampf(_read(lift, phase) / foot_peak, 0.0, 1.0)







	func apply(skel: Skeleton3D, phase: float, w: float, bones: Dictionary) -> void :
		if anim == null or w <= 0.002:
			return
		var t: = phase_time(phase)
		var ph: = clampf(phase, 0.0, 1.0)
		for name in tracks:
			var bone: int = bones.get(name, -1)
			if bone < 0:
				continue
			var pair: Array = tracks[name]
			if pair[0] >= 0:
				var q: Quaternion = anim.rotation_track_interpolate(pair[0], t)
				skel.set_bone_pose_rotation(bone, 
					skel.get_bone_pose_rotation(bone).slerp(q.normalized(), w))





			if pair[1] >= 0 and pair[1] == _hips_track_pos:
				var v: Vector3 = anim.position_track_interpolate(pair[1], t) * motion_scale
				v.x = _hips_rest.x
				v.z = _hips_rest.z
				v.y = _hips_rest.y + (v.y - _hips_y0)\
				- ph * (_hips_y1 - _hips_y0)
				skel.set_bone_pose_position(bone, 
					skel.get_bone_pose_position(bone).lerp(v, w))



static func build() -> Dictionary:
	var out: = {}
	for key in SOURCE:
		var clip: = _prepare(key)
		if clip != null:
			out[key] = clip
	return out


static func _prepare(key: String) -> Clip:
	var lib: = load(SOURCE[key]) as AnimationLibrary
	if lib == null:
		push_error("ride: cannot load " + SOURCE[key])
		return null
	if not lib.has_animation(TAKE):
		push_error("ride: '%s' has no take '%s'" % [key, TAKE])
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
	if c._hips_track_pos >= 0:
		c._hips_y0 = c.anim.position_track_interpolate(
			c._hips_track_pos, c.from).y * c.motion_scale
		c._hips_y1 = c.anim.position_track_interpolate(
			c._hips_track_pos, c.from + c.length).y * c.motion_scale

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
	for name in c.tracks:
		var b: = skel.find_bone(name)
		if b < 0:
			continue
		var pair: Array = c.tracks[name]
		if pair[0] >= 0:
			rot[b] = pair[0]
		if pair[1] >= 0:
			pos[b] = pair[1]
	var hips: = skel.find_bone("Hips")
	var feet: = [skel.find_bone("LeftToes"), skel.find_bone("RightToes")]

	c.travel.resize(SAMPLES)
	c.lift.resize(SAMPLES)
	var hips_xz: Array[Vector2] = []
	var hips_y: = PackedFloat32Array()
	for k in SAMPLES:
		var phase: = float(k) / float(SAMPLES - 1)
		var glob: = _pose_at(c, rot, pos, parent, rest, n, c.phase_time(phase))
		var hp: Vector3 = (glob[hips] as Transform3D).origin
		hips_xz.append(Vector2(hp.x, hp.z))
		hips_y.append(hp.y)
		var low: = INF
		for f in feet:
			if f >= 0:
				low = minf(low, (glob[f] as Transform3D).origin.y)
		c.lift[k] = 0.0 if low == INF else maxf(0.0, low)

	var start: Vector2 = hips_xz[0]
	var total: = start.distance_to(hips_xz[SAMPLES - 1])
	c.travel_m = total
	for k in SAMPLES:
		c.travel[k] = 0.0 if total < 0.01 else clampf(
			start.distance_to(hips_xz[k]) / total, 0.0, 1.0)


	for k in range(1, SAMPLES):
		c.travel[k] = maxf(c.travel[k], c.travel[k - 1])

	c.rise_m = hips_y[SAMPLES - 1] - hips_y[0]
	for k in SAMPLES:
		c.foot_peak = maxf(c.foot_peak, c.lift[k])






	c.ground_phase = 1.0
	var bar: = c.foot_peak * 0.06
	var left: = false
	for k in SAMPLES:
		if c.lift[k] > c.foot_peak * 0.45:
			left = true
		elif left and c.lift[k] <= bar:
			c.ground_phase = float(k) / float(SAMPLES - 1)
			break



static func _pose_at(c: Clip, rot: Dictionary, pos: Dictionary, parent: PackedInt32Array, 
		rest: Array[Transform3D], n: int, t: float) -> Array:
	var loc: Array[Transform3D] = []
	loc.resize(n)
	for i in n:
		var tr: Transform3D = rest[i]
		if rot.has(i):
			tr.basis = Basis(c.anim.rotation_track_interpolate(rot[i], t))
		if pos.has(i):
			tr.origin = c.anim.position_track_interpolate(pos[i], t) * c.motion_scale
		loc[i] = tr
	var glob: Array[Transform3D] = []
	glob.resize(n)
	for i in n:
		var p: = parent[i]
		glob[i] = loc[i] if p < 0 else glob[p] * loc[i]
	return glob



static func summary(clips: Dictionary) -> String:
	var out: = []
	for key in SOURCE:
		if not clips.has(key):
			out.append("%s: MISSING" % key)
			continue
		var c: Clip = clips[key]
		out.append("%s: %.2f s  travel %.2f m  rise %+.2f m  foot peak %.2f m  ground @ %.2f"
			%[key, c.length, c.travel_m, c.rise_m, c.foot_peak, c.ground_phase])
	return "\n".join(out)
