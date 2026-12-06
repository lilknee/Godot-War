class_name SurrenderAnim
extends RefCounted

























































const TAKE: = "mixamo_com"
const DIR: = "res://Assets/surrender system animations/surrender system/"

const SOURCE: = {
	"raise": DIR + "Victory.fbx", 
	"bound": DIR + "Praying.fbx", 
}



const RAISE_FROM: = 0.4
const HOLD_FROM: = 1.0
const HOLD_TO: = 2.9


const RAISE_RATE: = 1.25

const HOLD_RATE: = 0.55


const BOUND_AT: = 0.55




const UPPER: = [
	"Spine", "Chest", "UpperChest", "Neck", "Head", 
	"LeftShoulder", "LeftUpperArm", "LeftLowerArm", "LeftHand", 
	"RightShoulder", "RightUpperArm", "RightLowerArm", "RightHand", 
]


class Clip extends RefCounted:
	var key: = ""
	var anim: Animation = null

	var tracks: = {}



	func apply(skel: Skeleton3D, t: float, w: float, bones: Dictionary) -> void :
		if anim == null or w <= 0.002:
			return
		for name in tracks:
			var bone: int = bones.get(name, -1)
			if bone < 0:
				continue
			var q: Quaternion = anim.rotation_track_interpolate(tracks[name], t)
			skel.set_bone_pose_rotation(bone, 
				skel.get_bone_pose_rotation(bone).slerp(q.normalized(), w))








static func raise_time(clock: float) -> float:
	var rise: = (HOLD_FROM - RAISE_FROM) / RAISE_RATE
	if clock <= rise:
		return RAISE_FROM + clock * RAISE_RATE
	var span: = HOLD_TO - HOLD_FROM
	var u: = fmod((clock - rise) * HOLD_RATE, span * 2.0)
	return HOLD_FROM + (u if u < span else span * 2.0 - u)


static var _summary: = "no surrender takes"


static func summary() -> String:
	return _summary



static func build() -> Dictionary:
	var out: = {}
	for key in SOURCE:
		var lib: = load(SOURCE[key]) as AnimationLibrary
		if lib == null:
			push_warning("surrender: cannot load " + str(SOURCE[key]))
			continue
		if not lib.has_animation(TAKE):
			push_warning("surrender: '%s' has no take '%s'" % [key, TAKE])
			continue
		var c: = Clip.new()
		c.key = key
		c.anim = lib.get_animation(TAKE)
		var allowed: = {}
		for n in UPPER:
			allowed[n] = true
		for tr in c.anim.get_track_count():
			if c.anim.track_get_type(tr) != Animation.TYPE_ROTATION_3D:
				continue
			var bone_name: = str(c.anim.track_get_path(tr)).get_slice(":", 1)
			if allowed.has(bone_name):
				c.tracks[bone_name] = tr
		if c.tracks.is_empty():
			push_warning("surrender: '%s' animates none of the upper body" % key)
			continue
		out[key] = c
	_summary = "%d of %d surrender takes" % [out.size(), SOURCE.size()]
	return out
