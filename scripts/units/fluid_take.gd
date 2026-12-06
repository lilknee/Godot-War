class_name FluidTake
extends RefCounted






































const TAKE: = "mixamo_com"

const SAMPLE_FPS: = 30.0



const SAMPLES: = 61



const FEATURE_BONES: Array[String] = ["Head", "UpperChest", "LeftHand", 
	"RightHand", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot"]

const HIPS_W: = 2.0













enum Root{STRIP, DETREND, KEEP, ALONG}

var key: = ""
var src: = ""


var anim: Animation = null
var from: = 0.0
var length: = 0.0
var loop: = false
var mirrored: = false
var reversed: = false
var motion_scale: = 1.0
var root_mode: = Root.STRIP



var climb_out: = false





var root_at: = Vector3.INF


var unyaw: = false




var face: = false

var twist0: = 0.0



var turn: = 0.0



var along_axis: = Vector3.ZERO
var along_pin: = 0.0


var foot_deg: = 0.0








const FOOT_FIX: = {"res://Assets/models/actorcore_bonemap.tres": -15.9}
const FOOT_BONES: = {"LeftFoot": "LeftLowerLeg", "RightFoot": "RightLowerLeg"}
const FOOT_TOES: = {"LeftFoot": "LeftToes", "RightFoot": "RightToes"}
static var _foot_fix_cache: = {}
static var _foot_axis: = {}




var travel: = PackedVector3Array()

var yaw: = PackedFloat32Array()

var hips_y: = PackedFloat32Array()
var head_y: = PackedFloat32Array()


var feat: Array[PackedVector3Array] = []


var hand_l: = PackedVector3Array()
var hand_r: = PackedVector3Array()

var travel_m: = 0.0

var speed: = 0.0
var yaw_total: = 0.0



var baked: = &""
var baked_len: = 0.0



func time_at(phase: float) -> float:
	if loop:
		return fposmod(phase, 1.0) * baked_len
	return clampf(phase, 0.0, 1.0) * baked_len


static func _read(curve: PackedFloat32Array, phase: float) -> float:
	var n: = curve.size()
	if n == 0:
		return 0.0
	var x: = clampf(phase, 0.0, 1.0) * float(n - 1)
	var i: = int(x)
	if i >= n - 1:
		return curve[n - 1]
	return lerpf(curve[i], curve[i + 1], x - float(i))


static func _read3(curve: PackedVector3Array, phase: float) -> Vector3:
	var n: = curve.size()
	if n == 0:
		return Vector3.ZERO
	var x: = clampf(phase, 0.0, 1.0) * float(n - 1)
	var i: = int(x)
	if i >= n - 1:
		return curve[n - 1]
	return curve[i].lerp(curve[i + 1], x - float(i))



func travel_at(phase: float) -> Vector3:
	return _read3(travel, phase)



func yaw_at(phase: float) -> float:
	return _read(yaw, phase)


func hips_at(phase: float) -> float:
	return _read(hips_y, phase)


func head_at(phase: float) -> float:
	return _read(head_y, phase)


func hand_at(side: int, phase: float) -> Vector3:
	return _read3(hand_l if side == 0 else hand_r, phase)





static func to_body(v: Vector3) -> Vector3:
	return Vector3( - v.x, v.y, - v.z) * Soldier.MODEL_SCALE



func feature_at(phase: float) -> PackedVector3Array:
	var n: = feat.size()
	if n == 0:
		return PackedVector3Array()
	var x: = clampf(phase, 0.0, 1.0) * float(n - 1)
	var i: = int(x)
	if i >= n - 1:
		return feat[n - 1]
	var a: PackedVector3Array = feat[i]
	var b: PackedVector3Array = feat[i + 1]
	var u: = x - float(i)
	var out: = PackedVector3Array()
	out.resize(a.size())
	for k in a.size():
		out[k] = a[k].lerp(b[k], u)
	return out




static func pose_distance(a: PackedVector3Array, b: PackedVector3Array) -> float:
	var n: = mini(a.size(), b.size())
	if n == 0:
		return INF
	var d: = 0.0
	for k in n - 1:
		d += a[k].distance_squared_to(b[k])
	d += a[n - 1].distance_squared_to(b[n - 1]) * HIPS_W
	return d





func best_phase(target: PackedVector3Array, p0: = 0.0, p1: = 1.0) -> float:
	var n: = feat.size()
	if n == 0 or target.is_empty():
		return p0
	var best: = p0
	var best_d: = INF
	var i0: = clampi(int(floor(p0 * float(n - 1))), 0, n - 1)
	var i1: = clampi(int(ceil(p1 * float(n - 1))), 0, n - 1)
	for i in range(i0, i1 + 1):
		var d: = pose_distance(feat[i], target)
		if d < best_d:
			best_d = d
			best = float(i) / float(n - 1)

	var step: = 1.0 / float(n - 1)
	for k in [-0.75, -0.5, -0.25, 0.25, 0.5, 0.75]:
		var p: = clampf(best + step * float(k), p0, p1)
		var d: = pose_distance(feature_at(p), target)
		if d < best_d:
			best_d = d
			best = p
	return best



func distance_at(target: PackedVector3Array, phase: float) -> float:
	return pose_distance(feature_at(phase), target)







static func prepare(p_key: String, path: String, window: = Vector2.ZERO, 
		opts: = {}) -> FluidTake:
	var lib: = load(path) as AnimationLibrary
	if lib == null:
		push_error("fluid: cannot load " + path)
		return null
	var take_name: = StringName(str(opts.get("take", TAKE)))
	if not lib.has_animation(take_name):


		var names: = lib.get_animation_list()
		if opts.has("take") or names.size() != 1:
			push_error("fluid: '%s' has no take '%s'" % [p_key, take_name])
			return null
		take_name = names[0]
	var rig: = Rig.shared()
	if rig == null:
		return null
	var c: = FluidTake.new()
	c.key = p_key
	c.src = path
	c.anim = lib.get_animation(take_name)
	if opts.has("root_bone"):
		c.anim = with_root(c.anim, str(opts["root_bone"]), float(opts.get("pos_scale", 1.0)))
	c.motion_scale = rig.motion_scale
	var w: = window
	if w == Vector2.ZERO or w.y <= w.x:
		w = Vector2(0.0, c.anim.length)
	c.from = clampf(w.x, 0.0, c.anim.length)
	c.length = maxf(minf(w.y, c.anim.length) - c.from, 0.05)
	c.loop = bool(opts.get("loop", false))
	c.root_mode = int(opts.get("root", Root.DETREND if c.loop else Root.STRIP))
	c.climb_out = bool(opts.get("climb_out", false))
	c.root_at = opts.get("root_at", Vector3.INF)
	c.unyaw = bool(opts.get("unyaw", false))
	c.face = bool(opts.get("face", false))
	c.turn = float(opts.get("turn", 0.0))
	c.reversed = bool(opts.get("reverse", false))
	if bool(opts.get("mirror", false)):
		c.mirrored = true
		c.anim = mirrored_anim(c.anim, rig, c.from, c.from + c.length)
	c.foot_deg = float(opts.get("foot_fix", foot_fix_for(path)))
	c._measure(rig)
	return c




static func foot_fix_for(path: String) -> float:
	if _foot_fix_cache.has(path):
		return _foot_fix_cache[path]
	var deg: = 0.0
	var f: = FileAccess.open(path + ".import", FileAccess.READ)
	if f != null:
		var txt: = f.get_as_text()
		for map_path: String in FOOT_FIX:
			if txt.contains(map_path):
				deg = float(FOOT_FIX[map_path])
	_foot_fix_cache[path] = deg
	return deg





static func fix_foot(bone: String, q: Quaternion, deg: float) -> Quaternion:
	if is_zero_approx(deg) or not FOOT_BONES.has(bone):
		return q
	if not _foot_axis.has(bone):
		var rig: = Rig.shared()
		if rig == null or not rig.bones.has(bone) or not rig.bones.has(FOOT_BONES[bone])\
		or not rig.bones.has(FOOT_TOES[bone]):
			return q
		var g_shin: = rig.global_rest(rig.bones[FOOT_BONES[bone]])
		var g_foot: = rig.global_rest(rig.bones[bone])
		var g_toe: = rig.global_rest(rig.bones[FOOT_TOES[bone]])
		var hinge: = (g_foot.origin - g_shin.origin).cross(g_toe.origin - g_foot.origin).normalized()
		_foot_axis[bone] = (g_foot.basis.orthonormalized().inverse() * hinge).normalized()
	return (q * Quaternion(_foot_axis[bone], deg_to_rad(deg))).normalized()









static func with_root(src: Animation, root_name: String, pos_scale: = 1.0) -> Animation:
	var rp: = -1
	var rr: = -1
	var hp: = -1
	var hr: = -1
	for tr in src.get_track_count():
		var nm: = str(src.track_get_path(tr)).get_slice(":", 1)
		var ty: = src.track_get_type(tr)
		if nm == root_name and ty == Animation.TYPE_POSITION_3D:
			rp = tr
		elif nm == root_name and ty == Animation.TYPE_ROTATION_3D:
			rr = tr
		elif nm == "Hips" and ty == Animation.TYPE_POSITION_3D:
			hp = tr
		elif nm == "Hips" and ty == Animation.TYPE_ROTATION_3D:
			hr = tr
	if (rp < 0 and rr < 0) or hp < 0 or hr < 0:
		return src
	var a: = src.duplicate(true) as Animation
	var hpath: = src.track_get_path(hp)
	var rpath: = src.track_get_path(hr)
	var np: = a.find_track(hpath, Animation.TYPE_POSITION_3D)
	var nr: = a.find_track(rpath, Animation.TYPE_ROTATION_3D)
	var times: = {}
	for k in src.track_get_key_count(hp):
		times[src.track_get_key_time(hp, k)] = true
	for k in src.track_get_key_count(hr):
		times[src.track_get_key_time(hr, k)] = true
	var keys: = times.keys()
	keys.sort()
	var pos: = []
	var rot: = []
	for t in keys:
		var q_root: = src.rotation_track_interpolate(rr, t).normalized() if rr >= 0 else Quaternion.IDENTITY
		var p_root: = src.position_track_interpolate(rp, t) if rp >= 0 else Vector3.ZERO
		pos.append((p_root + q_root * src.position_track_interpolate(hp, t)) * pos_scale)
		rot.append((q_root * src.rotation_track_interpolate(hr, t)).normalized())
	while a.track_get_key_count(np) > 0:
		a.track_remove_key(np, 0)
	while a.track_get_key_count(nr) > 0:
		a.track_remove_key(nr, 0)
	for i in keys.size():
		a.position_track_insert_key(np, float(keys[i]), pos[i])
		a.rotation_track_insert_key(nr, float(keys[i]), rot[i])
	return a



func _src_time(phase: float) -> float:
	var p: = clampf(phase, 0.0, 1.0)
	if reversed:
		p = 1.0 - p
	return from + p * length


func _measure(rig: Rig) -> void :
	var tracks: = rig.tracks_of(anim)
	var hips: = rig.bones.get("Hips", -1) as int
	if hips < 0:
		push_error("fluid: the rig has no Hips")
		return
	var fb: = PackedInt32Array()
	for name in FEATURE_BONES:
		fb.append(int(rig.bones.get(name, -1)))
	var lhand: = int(rig.bones.get("LeftHand", -1))
	var rhand: = int(rig.bones.get("RightHand", -1))
	var headb: = int(rig.bones.get("Head", -1))
	travel.resize(SAMPLES)
	yaw.resize(SAMPLES)
	hips_y.resize(SAMPLES)
	head_y.resize(SAMPLES)
	hand_l.resize(SAMPLES)
	hand_r.resize(SAMPLES)
	feat.clear()
	var p0: = Vector3.ZERO
	var y0: = 0.0
	var unturn0: = Basis.IDENTITY
	var prev: = 0.0
	for k in SAMPLES:
		var phase: = float(k) / float(SAMPLES - 1)
		var glob: = rig.pose(anim, tracks, _src_time(phase))
		var hb: Transform3D = glob[hips]
		var tw: = twist_y(hb.basis)
		if k == 0:
			p0 = hb.origin
			y0 = tw
			twist0 = tw
			unturn0 = Basis(Vector3.UP, - y0)


		var step: = wrapf(tw - y0 - prev, - PI, PI)
		var turned: = prev + step if k > 0 else 0.0
		yaw[k] = turned
		prev = turned
		var rel: = hb.origin - p0
		travel[k] = unturn0 * Vector3(rel.x, 0.0, rel.z) + Vector3(0.0, rel.y, 0.0)
		hips_y[k] = hb.origin.y
		head_y[k] = (glob[headb] as Transform3D).origin.y if headb >= 0 else hb.origin.y


		var unturn: = Basis(Vector3.UP, - tw)
		var f: = PackedVector3Array()
		f.resize(fb.size() + 1)
		for j in fb.size():
			var b: int = fb[j]
			f[j] = Vector3.ZERO if b < 0 else unturn * ((glob[b] as Transform3D).origin - hb.origin)
		f[fb.size()] = Vector3(0.0, hb.origin.y, 0.0)
		feat.append(f)
		hand_l[k] = Vector3.ZERO if lhand < 0 else unturn * ((glob[lhand] as Transform3D).origin - hb.origin)
		hand_r[k] = Vector3.ZERO if rhand < 0 else unturn * ((glob[rhand] as Transform3D).origin - hb.origin)
	var end: = travel[SAMPLES - 1]
	travel_m = Vector2(end.x, end.z).length()
	speed = travel_m / maxf(length, 0.01)
	yaw_total = yaw[SAMPLES - 1]





static func twist_y(b: Basis) -> float:
	var q: = b.get_rotation_quaternion()
	if absf(q.y) < 1e-08 and absf(q.w) < 1e-08:
		return 0.0
	return 2.0 * atan2(q.y, q.w)







func bake(clip_name: StringName, keep: Dictionary) -> Animation:
	var rig: = Rig.shared()
	if rig == null or anim == null:
		return null
	var tracks: = rig.tracks_of(anim)
	var a: = Animation.new()
	a.length = length
	a.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	a.step = 1.0 / SAMPLE_FPS
	var steps: = maxi(2, int(ceil(length * SAMPLE_FPS)) + 1)
	var hips_rest: Vector3 = rig.rest[rig.bones["Hips"]].origin
	var hips_rot: int = tracks.rot.get("Hips", -1)
	var hips_pos: int = tracks.pos.get("Hips", -1)


	var start: = Vector3.ZERO
	if hips_pos >= 0:
		start = anim.position_track_interpolate(hips_pos, _src_time(0.0)) * motion_scale
	if root_at.is_finite():
		start = root_at * motion_scale
	var end: = start
	if hips_pos >= 0:
		end = anim.position_track_interpolate(hips_pos, _src_time(1.0)) * motion_scale

	var along_0: = 0.0
	var along_1: = 0.0
	if root_mode == Root.ALONG and hips_pos >= 0:
		var m0: Vector3 = anim.position_track_interpolate(hips_pos, _src_time(0.0)) * motion_scale
		along_0 = (Basis(Vector3.UP, turn) * Vector3(m0.x - start.x, 0.0, m0.z - start.z)).dot(along_axis)
		along_1 = (Basis(Vector3.UP, turn) * Vector3(end.x - start.x, 0.0, end.z - start.z)).dot(along_axis)
	for bone in keep:
		if not rig.bones.has(bone):
			continue
		var src_rot: int = tracks.rot.get(bone, -1)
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
		for k in steps:
			var u: = float(k) / float(steps - 1)
			var t: = length * u
			var st: = _src_time(u)
			var q: Quaternion = anim.rotation_track_interpolate(src_rot, st)\
			if src_rot >= 0 else rest_q
			if is_hips and unyaw:



				q = Quaternion(Vector3.UP, - (yaw_at(u) + (twist0 if face else 0.0))) * q
			if is_hips and turn != 0.0:
				q = Quaternion(Vector3.UP, turn) * q
			if foot_deg != 0.0 and src_rot >= 0:
				q = fix_foot(bone, q, foot_deg)
			a.rotation_track_insert_key(rt, t, q.normalized())
			if pt < 0:
				continue
			var v: = hips_rest
			if hips_pos >= 0:
				var m: Vector3 = anim.position_track_interpolate(hips_pos, st) * motion_scale
				v.y = m.y
				if climb_out:



					var acc: = 0.0
					var nn: = 0
					for j in range(-9, 10):
						var su: = clampf(u + float(j) / (30.0 * maxf(length, 0.1)), 0.0, 1.0)
						acc += (anim.position_track_interpolate(hips_pos, _src_time(su)) * motion_scale).y
						nn += 1
					v.y = m.y - (acc / float(nn) - start.y)
				match root_mode:
					Root.KEEP:
						var kept: = Vector3(m.x - start.x, 0.0, m.z - start.z)
						if turn != 0.0:
							kept = Basis(Vector3.UP, turn) * kept
						v.x = hips_rest.x + kept.x
						v.z = hips_rest.z + kept.z
					Root.DETREND:


						var line: = start.lerp(end, u)
						var off: = m - line
						if unyaw:
							off = Basis(Vector3.UP, 
								- (yaw_at(u) + (twist0 if face else 0.0))) * off
						if turn != 0.0:
							off = Basis(Vector3.UP, turn) * off
						v.x = hips_rest.x + off.x
						v.z = hips_rest.z + off.z
					Root.ALONG:
						var kept: = Basis(Vector3.UP, turn) * Vector3(m.x - start.x, 0.0, m.z - start.z)


						var drop: = kept.dot(along_axis)
						if loop:
							drop = lerpf(along_0, along_1, u)
						kept += along_axis * (along_pin - drop)
						v.x = hips_rest.x + kept.x
						v.z = hips_rest.z + kept.z
					_:
						pass

			a.position_track_insert_key(pt, t, v / motion_scale)
	baked = clip_name
	baked_len = length
	return a








static func mirrored_anim(src_anim: Animation, rig: Rig, t0: float, t1: float) -> Animation:
	var n: = rig.names.size()
	var rest_b: Array[Basis] = []
	rest_b.resize(n)
	var rest_g: Array[Basis] = []
	rest_g.resize(n)
	var partner: = PackedInt32Array()
	partner.resize(n)
	for i in n:
		rest_b[i] = rig.rest[i].basis.orthonormalized()
		var p: = rig.parent[i]
		rest_g[i] = rest_b[i] if p < 0 else rest_g[p] * rest_b[i]
		var nm: = rig.names[i]
		var other: = nm
		if nm.begins_with("Left"):
			other = "Right" + nm.substr(4)
		elif nm.begins_with("Right"):
			other = "Left" + nm.substr(5)
		partner[i] = int(rig.bones.get(other, i))
	var S: = Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1))
	var fix: Array[Basis] = []
	fix.resize(n)
	for i in n:
		fix[i] = (S * rest_g[partner[i]] * S).inverse() * rest_g[i]
	var out: = Animation.new()
	out.length = src_anim.length
	var rot_src: = {}
	var rot_out: = {}
	var pos_src: = -1
	var pos_out: = -1
	for tr in src_anim.get_track_count():
		var nm: = str(src_anim.track_get_path(tr)).get_slice(":", 1)
		var b: = int(rig.bones.get(nm, -1))
		if b < 0:
			continue
		match src_anim.track_get_type(tr):
			Animation.TYPE_ROTATION_3D:
				rot_src[b] = tr
				var nt: = out.add_track(Animation.TYPE_ROTATION_3D)
				out.track_set_path(nt, src_anim.track_get_path(tr))
				rot_out[b] = nt
			Animation.TYPE_POSITION_3D:
				if nm == "Hips":
					pos_src = tr
					pos_out = out.add_track(Animation.TYPE_POSITION_3D)
					out.track_set_path(pos_out, src_anim.track_get_path(tr))
	var lg: Array[Basis] = []
	lg.resize(n)
	var mg: Array[Basis] = []
	mg.resize(n)
	var step: = 1.0 / 30.0
	var t: = maxf(t0 - step, 0.0)
	var last: = minf(t1 + step, src_anim.length)
	while true:
		for i in n:
			var lb: Basis = rest_b[i]
			if rot_src.has(i):
				lb = Basis(src_anim.rotation_track_interpolate(rot_src[i], t).normalized())
			var p: = rig.parent[i]
			lg[i] = lb if p < 0 else lg[p] * lb
		for i in n:
			mg[i] = S * lg[partner[i]] * S * fix[i]
		for i in rot_out:
			var p: = rig.parent[i]
			var ml: Basis = mg[i] if p < 0 else mg[p].inverse() * mg[i]
			out.rotation_track_insert_key(rot_out[i], t, 
				ml.orthonormalized().get_rotation_quaternion())
		if pos_src >= 0:
			var v: Vector3 = src_anim.position_track_interpolate(pos_src, t)
			out.position_track_insert_key(pos_out, t, Vector3( - v.x, v.y, v.z))
		if t >= last:
			break
		t = minf(t + step, last)
	return out








class Rig extends RefCounted:
	var bones: = {}
	var names: = PackedStringArray()
	var parent: = PackedInt32Array()
	var rest: Array[Transform3D] = []
	var motion_scale: = 1.0

	static var _shared: Rig = null

	static func shared() -> Rig:
		if _shared != null:
			return _shared
		var skel: = VaultAnim._rig()
		if skel == null:
			push_error("fluid: no rig to measure against")
			return null
		var r: = Rig.new()
		r.motion_scale = skel.motion_scale
		var n: = skel.get_bone_count()
		r.parent.resize(n)
		r.rest.resize(n)
		r.names.resize(n)
		for i in n:
			r.names[i] = skel.get_bone_name(i)
			r.bones[r.names[i]] = i
			r.parent[i] = skel.get_bone_parent(i)
			r.rest[i] = skel.get_bone_rest(i)
		_shared = r
		return r


	func global_rest(i: int) -> Transform3D:
		var t: = rest[i]
		var p: = parent[i]
		while p >= 0:
			t = rest[p] * t
			p = parent[p]
		return t


	func tracks_of(a: Animation) -> Dictionary:
		var rot: = {}
		var pos: = {}
		for tr in a.get_track_count():
			var nm: = str(a.track_get_path(tr)).get_slice(":", 1)
			if not bones.has(nm):
				continue
			match a.track_get_type(tr):
				Animation.TYPE_ROTATION_3D: rot[nm] = tr
				Animation.TYPE_POSITION_3D: pos[nm] = tr
		return {"rot": rot, "pos": pos}


	func pose(a: Animation, tr: Dictionary, t: float) -> Array[Transform3D]:
		var n: = rest.size()
		var out: Array[Transform3D] = []
		out.resize(n)
		var rot: Dictionary = tr.rot
		var pos: Dictionary = tr.pos
		for i in n:
			var lt: = rest[i]
			var nm: = names[i]
			if rot.has(nm):
				lt.basis = Basis(a.rotation_track_interpolate(rot[nm], t).normalized())
			if pos.has(nm):
				lt.origin = a.position_track_interpolate(pos[nm], t) * motion_scale
			var p: = parent[i]
			out[i] = (out[p] * lt) if p >= 0 else lt
		return out
