class_name VaultAnim
extends RefCounted













































































const SAMPLES: = 33











const WINDOW: = {


	"hop": Vector2(0.27, 1.59), 


	"slide": Vector2(1.56, 2.81), 
}

const SOURCE: = {
	"hop": "res://Assets/animations jump over/Swat@Vault Over Box.fbx", 
	"slide": "res://Assets/animations jump over/Swat@Jumping Over Into Combat.fbx", 
}



const RIG: = "res://Assets/New soldier/Swat.fbx"





const TAKE: = "mixamo_com"









const PLANT_STILL: = 0.85


const PLANT_BELOW: = 0.06



class Clip extends RefCounted:
	var key: = ""
	var anim: Animation = null


	var from: = 0.0
	var length: = 0.0
	var motion_scale: = 1.0



	var travel: = PackedFloat32Array()



	var travel_m: = 0.0




	var lift: = PackedFloat32Array()

	var foot_peak: = 0.0



	var hips_peak: = 0.0




	var peak_travel: = 0.0





	var plant_hand: = -1




	var plant_from: = 0.0
	var plant_to: = 0.0
	var plant_y: = 0.0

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

	func travel_at(phase: float) -> float:
		return _read(travel, phase)

	func travel_metres() -> float:
		return travel_m


	func lift_at(phase: float) -> float:
		if foot_peak <= 0.0001:
			return 0.0
		return clampf(_read(lift, phase) / foot_peak, 0.0, 1.0)





	func plant_weight(phase: float) -> float:
		if plant_hand < 0 or plant_to <= plant_from:
			return 0.0
		var span: = plant_to - plant_from
		var ramp: = minf(0.16, span * 0.3)
		if phase < plant_from or phase > plant_to:
			return 0.0
		var up: = clampf((phase - plant_from) / maxf(ramp, 0.001), 0.0, 1.0)
		var down: = clampf((plant_to - phase) / maxf(ramp, 0.001), 0.0, 1.0)
		var w: = minf(up, down)
		return w * w * (3.0 - 2.0 * w)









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
		push_error("vault: cannot load " + SOURCE[key])
		return null
	if not lib.has_animation(TAKE):
		push_error("vault: '%s' has no take '%s'" % [key, TAKE])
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
		push_error("vault: cannot load the soldier rig " + RIG)
		return null
	var scn: = packed.instantiate()
	for n in scn.find_children("*", "Skeleton3D", true, false):
		_rig_cache = n
		break
	if _rig_cache == null:
		push_error("vault: no Skeleton3D in " + RIG)
		scn.free()
		return null






	scn.remove_child(_rig_cache)
	scn.free()
	for child in _rig_cache.get_children():
		_rig_cache.remove_child(child)
		child.queue_free()
	return _rig_cache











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
	var hands: = [skel.find_bone("LeftHand"), skel.find_bone("RightHand")]

	c.travel.resize(SAMPLES)
	c.lift.resize(SAMPLES)
	var hips_xz: Array[Vector2] = []
	var hips_y: = PackedFloat32Array()
	var hand_at: Array = [[], []]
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
		c.lift[k] = maxf(0.0, (0.0 if low == INF else low))
		for h in 2:
			hand_at[h].append((glob[hands[h]] as Transform3D).origin
				if hands[h] >= 0 else Vector3.ZERO)




	var start: Vector2 = hips_xz[0]
	var total: = start.distance_to(hips_xz[SAMPLES - 1])
	c.travel_m = total
	for k in SAMPLES:
		c.travel[k] = 0.0 if total < 0.01 else clampf(
			start.distance_to(hips_xz[k]) / total, 0.0, 1.0)


	for k in range(1, SAMPLES):
		c.travel[k] = maxf(c.travel[k], c.travel[k - 1])

	var peak_k: = 0
	for k in SAMPLES:
		c.foot_peak = maxf(c.foot_peak, c.lift[k])
		if hips_y[k] > c.hips_peak:
			c.hips_peak = hips_y[k]
			peak_k = k
	c.peak_travel = c.travel[peak_k]

	_measure_plant(c, hand_at, hips_y)










static func _measure_plant(c: Clip, hand_at: Array, hips_y: PackedFloat32Array) -> void :
	var dt: = c.length / float(SAMPLES - 1)
	var best_run: = 0
	for h in 2:
		var run: = 0
		var run_from: = 0
		var best_h: = 0
		var from_h: = 0
		var to_h: = 0
		for k in range(1, SAMPLES):
			var a: Vector3 = hand_at[h][k - 1]
			var b: Vector3 = hand_at[h][k]
			var speed: = Vector2(b.x - a.x, b.z - a.z).length() / dt
			var below: bool = b.y < hips_y[k] - PLANT_BELOW
			if speed < PLANT_STILL and below:
				if run == 0:
					run_from = k - 1
				run += 1
				if run > best_h:
					best_h = run
					from_h = run_from
					to_h = k
			else:
				run = 0
		if best_h > best_run:
			best_run = best_h
			c.plant_hand = h
			c.plant_from = float(from_h) / float(SAMPLES - 1)
			c.plant_to = float(to_h) / float(SAMPLES - 1)
			var sum: = 0.0
			for k in range(from_h, to_h + 1):
				sum += (hand_at[h][k] as Vector3).y
			c.plant_y = sum / float(maxi(to_h - from_h + 1, 1))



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
	for key in clips:
		var c: Clip = clips[key]
		out.append(("%s: %.2f s  %.2f m  travel-peak %.2f  hips %.2f m  foot %.2f m  "
			+ "plant %s %.2f..%.2f @ %.2f m") % [
			key, c.length, c.travel_m, c.peak_travel, c.hips_peak, c.foot_peak, 
			"L" if c.plant_hand == 0 else ("R" if c.plant_hand == 1 else "-"), 
			c.plant_from, c.plant_to, c.plant_y])
	return "\n".join(out)
