class_name SlideAnim
extends RefCounted




































































const SAMPLES: = 33























const WINDOW: = Vector2(0.08, 0.85)

const SOURCE: = "res://Assets/animations jump over/Swat@Running Slide.fbx"




const RIG: = "res://Assets/New soldier/Swat.fbx"





const TAKE: = "mixamo_com"





const DEEP_HIPS: = 0.3



class Clip extends RefCounted:
	var anim: Animation = null


	var from: = 0.0
	var length: = 0.0
	var motion_scale: = 1.0




	var hips: = PackedFloat32Array()
	var hips_low: = 0.0

	var deep_from: = 0.0
	var deep_to: = 1.0



	var foot_peak: = 0.0








	var contact_side: = 1.0



	var travel: = PackedFloat32Array()




	var travel_m: = 0.0

	var _hips_track_rot: = -1
	var _hips_track_pos: = -1
	var _hips_rest: = Vector3.ZERO
	var _yaw0: = 0.0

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

	func hips_at(phase: float) -> float:
		return _read(hips, phase)

	func travel_at(phase: float) -> float:
		return _read(travel, phase)




	func down_at(phase: float) -> bool:
		return phase >= deep_from and phase <= deep_to









	func apply(skel: Skeleton3D, phase: float, w: float, bones: Dictionary) -> void :
		if anim == null or w <= 0.002:
			return
		var t: = phase_time(phase)
		var yaw_fix: = Quaternion.IDENTITY
		if _hips_track_rot >= 0:
			var yaw: = _yaw_of(anim.rotation_track_interpolate(_hips_track_rot, t))
			yaw_fix = Quaternion(Vector3.UP, - wrapf(yaw - _yaw0, - PI, PI))
		for name in tracks:
			var bone: int = bones.get(name, -1)
			if bone < 0:
				continue
			var pair: Array = tracks[name]
			if pair[0] >= 0:
				var q: Quaternion = anim.rotation_track_interpolate(pair[0], t)
				if pair[0] == _hips_track_rot:
					q = yaw_fix * q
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





static func build() -> Clip:
	var lib: = load(SOURCE) as AnimationLibrary
	if lib == null:
		push_error("slide: cannot load " + SOURCE)
		return null
	if not lib.has_animation(TAKE):
		push_error("slide: '%s' has no take '%s'" % [SOURCE.get_file(), TAKE])
		return null
	var skel: = _rig()
	if skel == null:
		return null

	var c: = Clip.new()
	c.anim = lib.get_animation(TAKE)
	c.motion_scale = skel.motion_scale
	c.from = WINDOW.x
	c.length = maxf(WINDOW.y - WINDOW.x, 0.05)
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







static var _rig_cache: Skeleton3D = null




static func release_cache() -> void :
	if _rig_cache != null and is_instance_valid(_rig_cache):
		_rig_cache.free()
	_rig_cache = null

static func _rig() -> Skeleton3D:
	if _rig_cache != null:
		return _rig_cache
	var packed: = load(RIG) as PackedScene
	if packed == null:
		push_error("slide: cannot load the soldier rig " + RIG)
		return null
	var scn: = packed.instantiate()
	for n in scn.find_children("*", "Skeleton3D", true, false):
		_rig_cache = n
		break
	if _rig_cache == null:
		push_error("slide: no Skeleton3D in " + RIG)
		scn.free()
		return null





	scn.remove_child(_rig_cache)
	scn.free()
	for child in _rig_cache.get_children():
		_rig_cache.remove_child(child)
		child.queue_free()
	return _rig_cache





static func crouched_hips(skel: Skeleton3D) -> float:
	var h: = skel.find_bone("Hips")
	if h < 0:
		return 0.0
	return skel.get_bone_rest(h).origin.y * skel.motion_scale - SoldierPose.HIP_DROP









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
	var ankles: = [skel.find_bone("LeftLowerLeg"), skel.find_bone("RightLowerLeg")]

	c.hips.resize(SAMPLES)
	c.travel.resize(SAMPLES)
	c.hips_low = INF
	var hips_xz: Array[Vector2] = []
	var lower_at: Array[Vector3] = []
	var deepest: = 0
	for k in SAMPLES:
		var phase: = float(k) / float(SAMPLES - 1)
		var glob: = _pose_at(c, rot, pos, parent, rest, n, c.phase_time(phase))
		var hp: Vector3 = (glob[hips] as Transform3D).origin
		hips_xz.append(Vector2(hp.x, hp.z))
		c.hips[k] = hp.y
		if hp.y < c.hips_low:
			c.hips_low = hp.y
			deepest = k
		var mid: = Vector3.ZERO
		var got: = 0
		for a in ankles:
			if a >= 0:
				mid += (glob[a] as Transform3D).origin
				got += 1
		lower_at.append(mid / float(maxi(got, 1)) - hp)
		for f in feet:
			if f >= 0:
				c.foot_peak = maxf(c.foot_peak, (glob[f] as Transform3D).origin.y)




	var start: Vector2 = hips_xz[0]
	var total: = start.distance_to(hips_xz[SAMPLES - 1])
	c.travel_m = total
	for k in SAMPLES:
		c.travel[k] = 0.0 if total < 0.01 else clampf(
			start.distance_to(hips_xz[k]) / total, 0.0, 1.0)


	for k in range(1, SAMPLES):
		c.travel[k] = maxf(c.travel[k], c.travel[k - 1])




	var first: = -1
	var last: = -1
	for k in SAMPLES:
		if c.hips[k] <= DEEP_HIPS:
			if first < 0:
				first = k
			last = k
	c.deep_from = 0.0 if first < 0 else float(first) / float(SAMPLES - 1)
	c.deep_to = 1.0 if last < 0 else float(last) / float(SAMPLES - 1)







	var along: = Vector2(hips_xz[SAMPLES - 1] - hips_xz[0])
	if along.length() > 0.01 and deepest < lower_at.size():
		along = along.normalized()
		var side_vec: = Vector3( - along.y, 0.0, along.x)
		var lean: float = (lower_at[deepest] as Vector3).dot(side_vec)


		if absf(lean) > 0.02:
			c.contact_side = signf(lean)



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



static func summary(c: Clip) -> String:
	if c == null:
		return "slide take: not loaded"
	return ("slide take: %.2f s  %.2f m  hips %.3f..%.3f  down %.2f..%.2f  foot %.2f  side %+.0f"
		%[c.length, c.travel_m, c.hips_low, c.hips_at(1.0), 
		c.deep_from, c.deep_to, c.foot_peak, c.contact_side])
