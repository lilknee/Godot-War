class_name ThrowAnim
extends RefCounted















































const TAKE: = "mixamo_com"
const SAMPLES: = 41

const DIR: = "res://Assets/New animations/Grenade throw/"
const SOURCE: = {
	"step": DIR + "Grenade Throw.fbx", 
	"run": DIR + "Run And Throw Grenade.fbx", 
	"low": DIR + "Throw Grenade.fbx", 








	"door": "res://Assets/cqb_takes/granade_low.res", 
}









const OPEN: = {
	"step": 1.3, 
	"run": 1.05, 
	"low": 1.2, 


	"door": 3.6, 
}



const THROW_HAND: = {"door": "LeftHand"}
const END_SKIP: = {"door": 0.5}




const RELEASE_AT: = 0.72



const UPPER: Array[String] = [
	"Spine", "Chest", "UpperChest", "Neck", "Head", 
	"LeftShoulder", "LeftUpperArm", "LeftLowerArm", "LeftHand", 
	"RightShoulder", "RightUpperArm", "RightLowerArm", "RightHand", 
]


const RIG: = "res://Assets/New soldier/Swat.fbx"



class Clip extends RefCounted:
	var key: = ""
	var anim: Animation = null
	var from: = 0.0
	var length: = 0.0


	var release_t: = 0.0



	var whip_speed: = 0.0


	var whip_reach: = 0.0



	var hips_track: = -1
	var hips_y0: = 0.0



	func crouch_at(phase: float) -> float:
		if hips_track < 0 or anim == null:
			return 0.0
		var y: = anim.position_track_interpolate(hips_track, phase_time(phase)).y
		return clampf((hips_y0 - y) / 0.42, 0.0, 1.0)



	var tracks: = {}

	func phase_time(phase: float) -> float:
		return from + clampf(phase, 0.0, 1.0) * length







	func apply(skel: Skeleton3D, phase: float, w: float, bones: Dictionary) -> void :
		if anim == null or w <= 0.002:
			return
		var t: = phase_time(phase)
		for name in tracks:
			var bone: int = bones.get(name, -1)
			if bone < 0:
				continue
			var q: Quaternion = anim.rotation_track_interpolate(tracks[name], t)
			skel.set_bone_pose_rotation(bone, 
				skel.get_bone_pose_rotation(bone).slerp(q.normalized(), w))




static var _summary: = "no throws"


static func summary() -> String:
	return _summary


static func build() -> Dictionary:
	var out: = {}
	for key in SOURCE:
		var clip: = _prepare(key)
		if clip != null:
			out[key] = clip
	_summary = "%d of %d throws" % [out.size(), SOURCE.size()]
	return out


static func _prepare(key: String) -> Clip:
	var lib: = load(SOURCE[key]) as AnimationLibrary
	if lib == null:
		push_error("throw: cannot load " + SOURCE[key])
		return null

	var take: StringName = TAKE
	if not lib.has_animation(TAKE):
		var names: = lib.get_animation_list()
		if names.is_empty():
			push_error("throw: '%s' has no take" % key)
			return null
		take = names[0]
	var skel: = VaultAnim._rig()
	if skel == null:
		return null

	var c: = Clip.new()
	c.key = key
	c.anim = lib.get_animation(take)
	c.from = float(OPEN[key])

	for tr2 in c.anim.get_track_count():
		if c.anim.track_get_type(tr2) == Animation.TYPE_POSITION_3D\
		and str(c.anim.track_get_path(tr2)).get_slice(":", 1) == "Hips":
			c.hips_track = tr2
			c.hips_y0 = c.anim.position_track_interpolate(tr2, 0.0).y
			break

	var want: = {}
	for n in UPPER:
		want[n] = true
	var hand_tracks: = {}
	for tr in c.anim.get_track_count():
		if c.anim.track_get_type(tr) != Animation.TYPE_ROTATION_3D:
			continue
		var bone: = str(c.anim.track_get_path(tr)).get_slice(":", 1)
		if want.has(bone):
			c.tracks[bone] = tr
		hand_tracks[bone] = tr
	if c.tracks.is_empty():
		push_error("throw: '%s' writes none of the upper body" % key)
		return null

	if not _measure(c, skel, hand_tracks):
		return null

	return c










static func _measure(c: Clip, skel: Skeleton3D, all_tracks: Dictionary) -> bool:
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
	var hand: = skel.find_bone(str(THROW_HAND.get(c.key, "RightHand")))
	if hips < 0 or hand < 0:
		push_error("throw: the rig has no Hips or RightHand")
		return false



	var span: = c.anim.length - c.from - float(END_SKIP.get(c.key, 0.0))
	if span < 0.3:
		push_error("throw: '%s' opens too late to contain one" % c.key)
		return false
	var best: = -1.0
	var best_t: = c.from
	var prev: = Vector3.ZERO
	var lo: = Vector3(1000000000.0, 1000000000.0, 1000000000.0)
	var hi: = - lo
	var step: = span / float(SAMPLES - 1)
	for k in SAMPLES:
		var t: = c.from + step * float(k)
		var glob: = _pose(c, all_tracks, names, parent, rest, n, t)
		var rel: Vector3 = glob[hand].origin - glob[hips].origin
		lo = Vector3(minf(lo.x, rel.x), minf(lo.y, rel.y), minf(lo.z, rel.z))
		hi = Vector3(maxf(hi.x, rel.x), maxf(hi.y, rel.y), maxf(hi.z, rel.z))
		if k > 0:
			var v: = (rel - prev).length() / step
			if v > best:
				best = v
				best_t = t
		prev = rel
	c.whip_speed = best
	c.whip_reach = (hi - lo).length()
	c.release_t = best_t


	c.length = (c.release_t - c.from) / RELEASE_AT
	if c.from + c.length > c.anim.length + 0.001:
		push_error("throw: '%s' has no follow-through left after its whip at %.2f"
			%[c.key, c.release_t])
		return false
	return true


static func _pose(c: Clip, tracks: Dictionary, names: PackedStringArray, 
		parent: PackedInt32Array, rest: Array[Transform3D], n: int, 
		t: float) -> Array:
	var out: Array[Transform3D] = []
	out.resize(n)
	for i in n:
		var lt: = rest[i]
		var tr: int = tracks.get(names[i], -1)
		if tr >= 0:
			lt.basis = Basis(c.anim.rotation_track_interpolate(tr, t).normalized())
		var p: = parent[i]
		out[i] = (out[p] * lt) if p >= 0 else lt
	return out
