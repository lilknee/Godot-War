class_name RiseAnim
extends RefCounted





















































































const TAKE: = "mixamo_com"
const DIR: = "res://Assets/bomb shock/standing/"







const SOURCE: = {
	"hard": DIR + "Stand Up.fbx", 
	"quick": DIR + "Standing Up.fbx", 













	"revive_back": DIR + "Stand Up.fbx", 
	"revive_front": DIR + "Standing Up.fbx", 





	"helped_back": DIR + "Stand Up.fbx", 
	"helped_front": DIR + "Standing Up.fbx", 
}




const MIRROR: = {
	"revive_back_m": "revive_back", 
	"revive_front_m": "revive_front", 
}





const WINDOW: = {




	"hard": Vector2(1.35, 6.3), 


	"quick": Vector2(0.02, 1.62), 







	"revive_back": Vector2(1.0, 6.3), 



	"revive_front": Vector2(0.02, 1.62), 

	"helped_back": Vector2(1.0, 6.3), 
	"helped_front": Vector2(0.02, 1.62), 
}










const PLAY_TIME: = {
	"hard": 3.55, 
	"quick": 1.62, 
	"revive_back": 5.2, 
	"revive_front": 2.1, 


	"helped_back": 2.8, 
	"helped_front": 1.3, 
}





const HOLD: = {
	"revive_back": 0.15, 
	"revive_front": 1.05, 
	"helped_back": 0.1, 
	"helped_front": 0.55, 
}



const FADE: = {
	"revive_back": 0.85, 
	"revive_front": 1.25, 
	"helped_back": 0.55, 
	"helped_front": 0.75, 
}










const CURVE: = {
	"helped_back": [Vector2(0.0, 0.0), Vector2(0.0714, 0.0755), Vector2(0.4107, 0.3208), 
		Vector2(0.5357, 0.6415), Vector2(0.9107, 0.9434), Vector2(1.0, 1.0)], 
}







const GRIP: = {
	"helped_back": Vector3(0.36, 0.47, 0.88), 
	"helped_front": Vector3(0.2, 0.34, 0.68), 
}









const FAVOURS: = {
	"revive_back": 0, 
	"revive_front": 1, 
}








const PACE: = {
	"hard": Vector3(0.323, 0.602, 2.3), 

	"revive_back": Vector3(0.321, 0.623, 1.35), 
}


const SAMPLES: = 41


const YAW_MAX_STEP: = deg_to_rad(22.0)



class Clip extends RefCounted:
	var key: = ""
	var anim: Animation = null
	var from: = 0.0
	var length: = 0.0


	var play_time: = 1.0
	var motion_scale: = 1.0


	var pace: = Vector3.ZERO
	var _pace_slow: = 1.0



	var travel: = PackedFloat32Array()
	var travel_m: = 0.0

	var travel_dir: = Vector3.FORWARD


	var yaw: = PackedFloat32Array()
	var yaw_total: = 0.0




	var first_pose: = PackedVector3Array()


	var start_hips: = 0.0








	var hold: = 0.0
	var fade: = 0.0
	var favours: = -1
	var mirrored: = false
	var entry_hips: = Vector3.ZERO
	var entry_axis: = Vector3.BACK
	var entry_up: = 0.0

	var entry_face: = Vector3.UP


	var helped: = false
	var curve: = PackedVector2Array()
	var grip: = Vector3(-1.0, -1.0, -1.0)

	var _hips_track_pos: = -1
	var _hips_rest: = Vector3.ZERO

	var tracks: = {}








	func phase_time(phase: float) -> float:
		var p: = clampf(phase, 0.0, 1.0)
		if curve.size() >= 2:

			for i in range(1, curve.size()):
				if p <= curve[i].x or i == curve.size() - 1:
					var a: Vector2 = curve[i - 1]
					var b: Vector2 = curve[i]
					var u: = clampf((p - a.x) / maxf(b.x - a.x, 1e-05), 0.0, 1.0)
					return from + lerpf(a.y, b.y, u) * length
		if pace.z > 1.0:
			var a: = pace.x
			var b: = pace.y









			if BodyTempo.joins_on:
				var band: = (b - a) / pace.z
				var u: = p / _pace_slow
				if u <= a:
					p = u
				elif u <= a + band:
					p = a + (u - a) * pace.z
				else:
					p = b + (u - a - band)
				return from + clampf(p, 0.0, 1.0) * length
			var fast: = 1.0 / pace.z
			if p <= a:
				p = p * _pace_slow
			elif p <= b:
				p = a * _pace_slow + (p - a) * _pace_slow * fast
			else:
				p = a * _pace_slow + (b - a) * _pace_slow * fast\
				+ (p - b) * _pace_slow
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


	func yaw_at(phase: float) -> float:
		return _read(yaw, phase)







	func apply(skel: Skeleton3D, phase: float, w: float, bones: Dictionary, 
			unyaw: Quaternion) -> void :
		if anim == null or w <= 0.002:
			return
		var t: = phase_time(phase)
		for name in tracks:
			var bone: int = bones.get(name, -1)
			if bone < 0:
				continue
			var pair: Array = tracks[name]
			if pair[0] >= 0:
				var q: Quaternion = anim.rotation_track_interpolate(pair[0], t)



				if bone == bones.get("Hips", -1):
					q = unyaw * q
				skel.set_bone_pose_rotation(bone, 
					skel.get_bone_pose_rotation(bone).slerp(q.normalized(), w))
			if pair[1] >= 0 and pair[1] == _hips_track_pos:
				var v: Vector3 = anim.position_track_interpolate(pair[1], t) * motion_scale
				v.x = _hips_rest.x
				v.z = _hips_rest.z
				skel.set_bone_pose_position(bone, 
					skel.get_bone_pose_position(bone).lerp(v, w))




static var _summary: = "no rise takes"


static func summary() -> String:
	return _summary







static func build() -> Dictionary:
	var out: = {}
	if not Soldier.rise_takes:
		_summary = "rise takes off (--norisetakes)"
		return out
	var keys: Array = SOURCE.keys() + MIRROR.keys()
	for key in keys:
		var clip: = _prepare(key)
		if clip != null:
			out[key] = clip
	_summary = "%d of %d rise takes" % [out.size(), keys.size()]
	return out





static func revive_key(face_up: bool, leg: int) -> String:
	var base: = "revive_back" if face_up else "revive_front"
	return base if int(FAVOURS[base]) == leg else base + "_m"



static func helped_key(face_up: bool) -> String:
	return "helped_back" if face_up else "helped_front"


static func _prepare(key: String) -> Clip:


	var base: String = MIRROR.get(key, key)
	var lib: = load(SOURCE[base]) as AnimationLibrary
	if lib == null:
		push_warning("rise: cannot load " + SOURCE[base])
		return null
	if not lib.has_animation(TAKE):
		push_warning("rise: '%s' has no take '%s'" % [key, TAKE])
		return null
	var skel: = _rig()
	if skel == null:
		return null

	var c: = Clip.new()
	c.key = key
	c.anim = lib.get_animation(TAKE)
	c.motion_scale = skel.motion_scale
	var win: Vector2 = WINDOW[base]
	c.from = win.x
	c.length = maxf(win.y - win.x, 0.05)
	c.play_time = float(PLAY_TIME.get(base, c.length))
	c.pace = PACE.get(base, Vector3.ZERO)
	c.hold = float(HOLD.get(base, 0.0))
	c.fade = float(FADE.get(base, 0.0))
	c.favours = int(FAVOURS.get(base, -1))
	c.helped = GRIP.has(base)
	c.grip = GRIP.get(base, Vector3(-1.0, -1.0, -1.0))
	c.curve = PackedVector2Array(CURVE.get(base, []))
	if key != base:
		c.mirrored = true
		c.favours = 1 - c.favours
		c.anim = _mirrored(c.anim, skel, c.from, c.from + c.length)
	if c.pace.z > 1.0:


		var band: float = maxf(c.pace.y - c.pace.x, 0.0)
		var rest: float = 1.0 - band
		c._pace_slow = 1.0 / maxf(rest + band / c.pace.z, 0.0001)
	c._hips_rest = skel.get_bone_rest(skel.find_bone("Hips")).origin

	for tr in c.anim.get_track_count():
		var bone_name: = str(c.anim.track_get_path(tr)).get_slice(":", 1)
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

	c.travel.resize(SAMPLES)
	c.yaw.resize(SAMPLES)
	var xz: Array[Vector2] = []
	var turn: = PackedFloat32Array()
	turn.resize(SAMPLES)
	var y0: = 0.0
	for k in SAMPLES:
		var phase: = float(k) / float(SAMPLES - 1)
		var t: = c.phase_time(phase)
		var glob: = _pose_at(c, rot, pos, parent, rest, n, t)
		var hp: Vector3 = (glob[hips] as Transform3D).origin
		xz.append(Vector2(hp.x, hp.z))
		var y: = _twist_y((glob[hips] as Transform3D).basis)
		if k == 0:
			y0 = y
			c.start_hips = hp.y
			c.first_pose = _particles(glob, skel)
			_measure_entry(c, glob, skel, hp)



		var prev: float = 0.0 if k == 0 else turn[k - 1]
		var step: = wrapf(y - y0 - prev, - PI, PI)







		turn[k] = prev + clampf(step, - YAW_MAX_STEP, YAW_MAX_STEP)

	var start: Vector2 = xz[0]
	var total: = start.distance_to(xz[SAMPLES - 1])
	c.travel_m = total
	for k in SAMPLES:
		c.travel[k] = 0.0 if total < 0.01 else clampf(
			start.distance_to(xz[k]) / total, 0.0, 1.0)


	for k in range(1, SAMPLES):
		c.travel[k] = maxf(c.travel[k], c.travel[k - 1])

	if total > 0.01:
		var d: Vector2 = xz[SAMPLES - 1] - start
		c.travel_dir = Vector3(d.x, 0.0, d.y).normalized()
	c.yaw_total = turn[SAMPLES - 1]
	for k in SAMPLES:
		c.yaw[k] = turn[k]






static func _measure_entry(c: Clip, glob: Array, skel: Skeleton3D, hp: Vector3) -> void :
	c.entry_hips = Vector3(c._hips_rest.x, hp.y, c._hips_rest.z)
	var sl: = skel.find_bone("LeftUpperArm")
	var sr: = skel.find_bone("RightUpperArm")
	if sl < 0 or sr < 0:
		return
	var l: Vector3 = (glob[sl] as Transform3D).origin
	var r: Vector3 = (glob[sr] as Transform3D).origin
	var up: = (l + r) * 0.5 - hp
	var flat: = Vector3(up.x, 0.0, up.z)
	if flat.length_squared() > 1e-06:
		c.entry_axis = flat.normalized()
	var front: = (l - r).cross(up)
	if front.length_squared() > 1e-08:
		c.entry_face = front.normalized()
		c.entry_up = c.entry_face.y










static func _mirrored(src: Animation, skel: Skeleton3D, from: float, to: float) -> Animation:
	var n: = skel.get_bone_count()
	var parent: = PackedInt32Array()
	parent.resize(n)
	var rest: Array[Basis] = []
	rest.resize(n)
	var rest_g: Array[Basis] = []
	rest_g.resize(n)
	var partner: = PackedInt32Array()
	partner.resize(n)
	for i in n:
		parent[i] = skel.get_bone_parent(i)
		rest[i] = skel.get_bone_rest(i).basis.orthonormalized()
		var p: = parent[i]
		rest_g[i] = rest[i] if p < 0 else rest_g[p] * rest[i]
		var nm: = skel.get_bone_name(i)
		var other: = nm
		if nm.begins_with("Left"):
			other = "Right" + nm.substr(4)
		elif nm.begins_with("Right"):
			other = "Left" + nm.substr(5)
		var j: = skel.find_bone(other)
		partner[i] = j if j >= 0 else i
	var S: = Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1))
	var fix: Array[Basis] = []
	fix.resize(n)
	for i in n:
		fix[i] = (S * rest_g[partner[i]] * S).inverse() * rest_g[i]

	var out: = Animation.new()
	out.length = src.length
	var rot_src: = {}
	var rot_out: = {}
	var pos_src: = -1
	var pos_out: = -1
	for tr in src.get_track_count():
		var b: = skel.find_bone(str(src.track_get_path(tr)).get_slice(":", 1))
		if b < 0:
			continue
		match src.track_get_type(tr):
			Animation.TYPE_ROTATION_3D:
				rot_src[b] = tr
				var nt: = out.add_track(Animation.TYPE_ROTATION_3D)
				out.track_set_path(nt, src.track_get_path(tr))
				rot_out[b] = nt
			Animation.TYPE_POSITION_3D:
				if parent[b] < 0 or skel.get_bone_name(b) == "Hips":
					pos_src = tr
					pos_out = out.add_track(Animation.TYPE_POSITION_3D)
					out.track_set_path(pos_out, src.track_get_path(tr))
	var lg: Array[Basis] = []
	lg.resize(n)
	var mg: Array[Basis] = []
	mg.resize(n)
	var step: = 1.0 / 30.0
	var t: = maxf(from - step, 0.0)
	var last: = minf(to + step, src.length)
	while true:
		for i in n:
			var lb: Basis = rest[i]
			if rot_src.has(i):
				lb = Basis(src.rotation_track_interpolate(rot_src[i], t).normalized())
			var p: = parent[i]
			lg[i] = lb if p < 0 else lg[p] * lb
		for i in n:
			mg[i] = S * lg[partner[i]] * S * fix[i]
		for i in rot_out:
			var p: = parent[i]
			var ml: Basis = mg[i] if p < 0 else mg[p].inverse() * mg[i]
			out.rotation_track_insert_key(rot_out[i], t, 
				ml.orthonormalized().get_rotation_quaternion())
		if pos_src >= 0:
			var v: Vector3 = src.position_track_interpolate(pos_src, t)
			out.position_track_insert_key(pos_out, t, Vector3( - v.x, v.y, v.z))
		if t >= last:
			break
		t = minf(t + step, last)
	return out












static func _twist_y(b: Basis) -> float:
	var q: = b.get_rotation_quaternion()



	var w: = q.w
	var yy: = q.y
	if absf(yy) < 1e-08 and absf(w) < 1e-08:
		return 0.0
	return 2.0 * atan2(yy, w)






static func _particles(glob: Array, skel: Skeleton3D) -> PackedVector3Array:
	var out: = PackedVector3Array()
	out.resize(Ragdoll.N)
	for p in Ragdoll.N:
		var b: = skel.find_bone(Ragdoll.AT_BONE[p])
		out[p] = Vector3.ZERO if b < 0 else (glob[b] as Transform3D).origin
	return out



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
	for key in SOURCE.keys() + MIRROR.keys():
		if not clips.has(key):
			out.append("%s: MISSING" % key)
			continue
		var c: Clip = clips[key]
		out.append("%s: window %.2f s played in %.2f  travel %.2f m  yaw %+.1f deg  start hips %.2f m  faces %+.2f  spares %+d"
			%[key, c.length, c.play_time, c.travel_m, 
				rad_to_deg(c.yaw_total), c.start_hips, c.entry_up, c.favours])
	return "\n".join(out)
