class_name MeleeAnim
extends RefCounted

















































const SAMPLES: = 41

const DIR: = "res://Assets/Fighting animations/"




const TAKE: = "mixamo_com"



const RIG: = "res://Assets/New soldier/Swat.fbx"

enum Kind{ATTACK, HIT}










enum Hold{NONE, RIFLE, KNIFE}









const CLIPS: = {

	"punch": {"file": "Quad Punch.fbx", "kind": Kind.ATTACK, "win": Vector2(0.0, 2.17), 
		"hold": Hold.NONE}, 


	"uppercut": {"file": "Uppercut Jab.fbx", "kind": Kind.ATTACK, "win": Vector2(0.0, 3.6), 
		"hold": Hold.RIFLE, "old_hold": Hold.NONE}, 


	"knee": {"file": "Knee Jab.fbx", "kind": Kind.ATTACK, "win": Vector2(2.4, 5.98), 
		"hold": Hold.NONE}, 



	"smash": {"file": "Smash.fbx", "kind": Kind.ATTACK, "win": Vector2(0.0, 3.0), 
		"hold": Hold.RIFLE, "old_hold": Hold.KNIFE}, 



	"stab": {"file": "Stabbing.fbx", "kind": Kind.ATTACK, "win": Vector2(0.0, 2.35), 
		"hold": Hold.KNIFE}, 



	"backhand": {"file": "Standing Melee Attack Backhand.fbx", "kind": Kind.ATTACK, 
		"win": Vector2(0.0, 3.17), "hold": Hold.RIFLE, "old_hold": Hold.KNIFE}, 

	"combo": {"file": "Standing Melee Combo Attack Ver. 1.fbx", "kind": Kind.ATTACK, 
		"win": Vector2(0.0, 4.67), "hold": Hold.NONE}, 











	"hit_a": {"file": "Hit/Hit Reaction.fbx", "kind": Kind.HIT, "win": Vector2(0.4, 1.72)}, 

	"hit_b": {"file": "Hit/Hit Reaction (1).fbx", "kind": Kind.HIT, "win": Vector2(0.28, 1.52)}, 
}






const ATTACK_ORDER: = ["punch", "backhand", "smash", "uppercut", "stab", "knee", "combo"]








static var rifle_melee_on: = not UserArgs.args.has("--noriflemelee")
const HIT_ORDER: = ["hit_a", "hit_b"]







class Clip extends RefCounted:
	var key: = ""
	var kind: = Kind.ATTACK
	var anim: Animation = null


	var from: = 0.0
	var length: = 0.0
	var motion_scale: = 1.0



	var reach: = 0.0


	var strike_limb: = ""

	var hold: = Hold.NONE





	func strike_hand() -> int:
		if strike_limb == "Lhand":
			return 0
		return 1 if strike_limb == "Rhand" else -1


	var contact: = 0.5



	var contact2: = -1.0



	var travel_m: = 0.0

	var travel: = PackedFloat32Array()


	var hips_from: = 0.0
	var hips_to: = 0.0
	var head_to: = 0.0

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







	func handover_at(h: float) -> float:
		var last: = maxf(contact, contact2)
		return clampf(maxf(1.0 - h, last + 0.03), 0.35, 1.0)




	func struck_between(a: float, b: float) -> bool:
		if kind != Kind.ATTACK or b <= a:
			return false
		if a < contact and contact <= b:
			return true
		return contact2 >= 0.0 and a < contact2 and contact2 <= b




























	const PLAN_STRIDE: = 3

	func plan_for(skel: Skeleton3D) -> PackedInt32Array:
		var out: = PackedInt32Array()
		for name in tracks:
			var bone: = skel.find_bone(name)
			if bone < 0:
				continue
			var pair: Array = tracks[name]
			out.append(bone)
			out.append(int(pair[0]))
			out.append(int(pair[1]))
		return out

	func apply(skel: Skeleton3D, phase: float, w: float, plan: PackedInt32Array) -> void :
		if anim == null or w <= 0.002:
			return
		var t: = phase_time(phase)
		var yaw_fix: = Quaternion.IDENTITY
		if _hips_track_rot >= 0:
			var yaw: = _yaw_of(anim.rotation_track_interpolate(_hips_track_rot, t))
			yaw_fix = Quaternion(Vector3.UP, - wrapf(yaw - _yaw0, - PI, PI))












		var full: = w >= 1.0
		var n: = plan.size()
		var i: = 0
		while i < n:
			var bone: = plan[i]
			var rot: = plan[i + 1]
			var pos: = plan[i + 2]
			i += PLAN_STRIDE
			if rot >= 0:
				var q: Quaternion = anim.rotation_track_interpolate(rot, t)
				if rot == _hips_track_rot:
					q = yaw_fix * q
				q = q.normalized()
				skel.set_bone_pose_rotation(bone, q if full\
				else skel.get_bone_pose_rotation(bone).slerp(q, w))



			if pos >= 0 and pos == _hips_track_pos:
				var v: Vector3 = anim.position_track_interpolate(pos, t) * motion_scale
				v.x = _hips_rest.x
				v.z = _hips_rest.z
				skel.set_bone_pose_position(bone, v if full\
				else skel.get_bone_pose_position(bone).lerp(v, w))

	static func _yaw_of(q: Quaternion) -> float:
		return Basis(q).get_euler().y



static func build() -> Dictionary:
	var out: = {}
	for key in CLIPS:
		var clip: = _prepare(key)
		if clip != null:
			out[key] = clip
	return out


static func _prepare(key: String) -> Clip:
	var spec: Dictionary = CLIPS[key]
	var path: String = DIR + str(spec.file)
	var lib: = load(path) as AnimationLibrary
	if lib == null:
		push_error("melee: cannot load " + path)
		return null
	if not lib.has_animation(TAKE):
		push_error("melee: '%s' has no take '%s'" % [key, TAKE])
		return null
	var skel: = _rig()
	if skel == null:
		return null

	var c: = Clip.new()
	c.key = key
	c.kind = int(spec.kind)
	c.hold = int(spec.get("hold", Hold.NONE))


	if not rifle_melee_on and spec.has("old_hold"):
		c.hold = int(spec["old_hold"])
	c.anim = lib.get_animation(TAKE)
	c.motion_scale = skel.motion_scale
	var win: Vector2 = spec.win
	c.from = maxf(0.0, win.x)
	c.length = maxf(minf(win.y, c.anim.length) - c.from, 0.05)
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
		push_error("melee: cannot load the soldier rig " + RIG)
		return null
	var scn: = packed.instantiate()
	for n in scn.find_children("*", "Skeleton3D", true, false):
		_rig_cache = n
		break
	if _rig_cache == null:
		push_error("melee: no Skeleton3D in " + RIG)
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
	var head: = skel.find_bone("Head")

	var limbs: = {
		"Lhand": skel.find_bone("LeftHand"), "Rhand": skel.find_bone("RightHand"), 
		"Lknee": skel.find_bone("LeftLowerLeg"), "Rknee": skel.find_bone("RightLowerLeg"), 
	}
	if limbs["Lknee"] < 0:
		limbs["Lknee"] = skel.find_bone("LeftLeg")
		limbs["Rknee"] = skel.find_bone("RightLeg")

	var hips_xz: Array[Vector2] = []
	var reach: = {}
	for k in limbs:
		reach[k] = PackedFloat32Array()

	for s in SAMPLES:
		var phase: = float(s) / float(SAMPLES - 1)
		var glob: = _pose_at(c, rot, pos, parent, rest, n, c.phase_time(phase))
		var hp: Vector3 = (glob[hips] as Transform3D).origin
		hips_xz.append(Vector2(hp.x, hp.z))
		if s == 0:
			c.hips_from = hp.y
		if s == SAMPLES - 1:
			c.hips_to = hp.y
			c.head_to = (glob[head] as Transform3D).origin.y if head >= 0 else hp.y
		var yaw: = 0.0
		if c._hips_track_rot >= 0:
			yaw = Clip._yaw_of(c.anim.rotation_track_interpolate(
				c._hips_track_rot, c.phase_time(phase)))



		var fwd: = Vector3(sin(yaw), 0.0, cos(yaw))
		for k in limbs:
			var b: int = limbs[k]
			if b < 0:
				reach[k].append(0.0)
				continue
			var d: Vector3 = (glob[b] as Transform3D).origin - hp
			d.y = 0.0
			reach[k].append(d.dot(fwd))



	var start: Vector2 = hips_xz[0]
	c.travel_m = start.distance_to(hips_xz[SAMPLES - 1])
	c.travel.resize(SAMPLES)
	for s in SAMPLES:
		c.travel[s] = 0.0 if c.travel_m < 0.01 else clampf(
			start.distance_to(hips_xz[s]) / c.travel_m, 0.0, 1.0)
	for s in range(1, SAMPLES):
		c.travel[s] = maxf(c.travel[s], c.travel[s - 1])

	if c.kind != Kind.ATTACK:
		return
	_measure_strike(c, reach)







static func _measure_strike(c: Clip, reach: Dictionary) -> void :
	var best_k: = ""
	var best_r: = -1000000000.0
	var best_s: = 0
	for k in reach:
		var arr: PackedFloat32Array = reach[k]
		for s in arr.size():
			if arr[s] > best_r:
				best_r = arr[s]
				best_k = k
				best_s = s
	c.strike_limb = best_k
	c.reach = maxf(best_r, 0.0)
	c.contact = float(best_s) / float(SAMPLES - 1)




	var second: = -1.0
	var second_r: = c.reach * 0.72
	for k in reach:
		var arr: PackedFloat32Array = reach[k]
		for s in range(1, arr.size() - 1):
			var ph: = float(s) / float(arr.size() - 1)
			if absf(ph - c.contact) < 0.18:
				continue
			if arr[s] < second_r:
				continue
			if arr[s] < arr[s - 1] or arr[s] < arr[s + 1]:
				continue
			second_r = arr[s]
			second = ph
	c.contact2 = second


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
	for key in CLIPS:
		if not clips.has(key):
			continue
		var c: Clip = clips[key]
		if c.kind == Kind.ATTACK:
			out.append("%-9s %5.2fs  reach %.2fm (%s) contact %.2f%s  travel %.2fm  hold %s" % [
				c.key, c.length, c.reach, c.strike_limb, c.contact, 
				("/%.2f" % c.contact2) if c.contact2 >= 0.0 else "", c.travel_m, 
				["-", "rifle", "knife"][c.hold]])
		else:
			out.append("%-9s %5.2fs  hips %.2f->%.2f  head->%.2f  travel %.2fm" % [
				c.key, c.length, c.hips_from, c.hips_to, c.head_to, c.travel_m])
	return "\n".join(out)
