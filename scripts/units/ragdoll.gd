class_name Ragdoll
extends RefCounted







































enum {
	HIPS, SPINE, CHEST, HEAD, 
	SH_L, ELB_L, HAND_L, 
	SH_R, ELB_R, HAND_R, 
	SOCK_L, KNEE_L, ANKLE_L, 
	SOCK_R, KNEE_R, ANKLE_R, 
}
const N: = 16









const MAX_ACTIVE: = 15
static var _active: = 0

























const SUBSTEPS: = 2
const ITERATIONS: = 4



const GRAVITY: = 26.0


const DRAG_BODY: = 0.28
const DRAG_LIMB: = 1.05






const FOLD_MINS: = [
	[HEAD, HIPS, 0.5], 
	[KNEE_L, CHEST, 0.4], [KNEE_R, CHEST, 0.4], 
	[ANKLE_L, SOCK_L, 0.3], [ANKLE_R, SOCK_R, 0.3], 
	[HAND_L, SH_L, 0.3], [HAND_R, SH_R, 0.3], 
]










const PELVIS_SPRING: = 26.0
const PELVIS_LEASH: = 0.42






const PELVIS_FLOOR: = 0.03
const PELVIS_CEIL: = 1.15




const FRICTION: = 0.44
const BOUNCE: = 0.06


const SKIN: = 0.055











const MIN_SHARE: = 0.55





const STRAIGHT: = 0.985
const BEND_PUSH: = 0.55







const LIMBS: = [
	["Hips", HIPS, SPINE, 1.0], 
	["Spine", SPINE, CHEST, 0.55], 
	["Chest", SPINE, CHEST, 0.85], 
	["UpperChest", CHEST, HEAD, 0.5], 
	["Neck", CHEST, HEAD, 0.7], 
	["Head", CHEST, HEAD, 1.0], 
	["LeftShoulder", CHEST, SH_L, 1.0], 
	["LeftUpperArm", SH_L, ELB_L, 1.0], 
	["LeftLowerArm", ELB_L, HAND_L, 1.0], 
	["RightShoulder", CHEST, SH_R, 1.0], 
	["RightUpperArm", SH_R, ELB_R, 1.0], 
	["RightLowerArm", ELB_R, HAND_R, 1.0], 
	["LeftUpperLeg", SOCK_L, KNEE_L, 1.0], 
	["LeftLowerLeg", KNEE_L, ANKLE_L, 1.0], 
	["RightUpperLeg", SOCK_R, KNEE_R, 1.0], 
	["RightLowerLeg", KNEE_R, ANKLE_R, 1.0], 
]




const AT_BONE: = {
	HIPS: "Hips", SPINE: "Spine", CHEST: "UpperChest", HEAD: "Head", 
	SH_L: "LeftUpperArm", ELB_L: "LeftLowerArm", HAND_L: "LeftHand", 
	SH_R: "RightUpperArm", ELB_R: "RightLowerArm", HAND_R: "RightHand", 
	SOCK_L: "LeftUpperLeg", KNEE_L: "LeftLowerLeg", ANKLE_L: "LeftFoot", 
	SOCK_R: "RightUpperLeg", KNEE_R: "RightLowerLeg", ANKLE_R: "RightFoot", 
}





const LINKS: = [
	[HIPS, SPINE, 1.0], [SPINE, CHEST, 1.0], [CHEST, HEAD, 1.0], 
	[CHEST, SH_L, 1.0], [CHEST, SH_R, 1.0], [SH_L, SH_R, 0.9], 
	[SPINE, SH_L, 0.5], [SPINE, SH_R, 0.5], 
	[SH_L, ELB_L, 1.0], [ELB_L, HAND_L, 1.0], 
	[SH_R, ELB_R, 1.0], [ELB_R, HAND_R, 1.0], 
	[HIPS, SOCK_L, 1.0], [HIPS, SOCK_R, 1.0], [SOCK_L, SOCK_R, 0.9], 
	[SPINE, SOCK_L, 0.5], [SPINE, SOCK_R, 0.5], 
	[SOCK_L, KNEE_L, 1.0], [KNEE_L, ANKLE_L, 1.0], 
	[SOCK_R, KNEE_R, 1.0], [KNEE_R, ANKLE_R, 1.0], 


	[HEAD, SH_L, -1.0], [HEAD, SH_R, -1.0], [KNEE_L, KNEE_R, -1.0], 
]


const HINGES: = [
	[SH_L, ELB_L, HAND_L, false], 
	[SH_R, ELB_R, HAND_R, false], 
	[SOCK_L, KNEE_L, ANKLE_L, true], 
	[SOCK_R, KNEE_R, ANKLE_R, true], 
]








class Rig extends RefCounted:
	var ok: = false

	var bone: = PackedInt32Array()






	var link_a: = PackedInt32Array()
	var link_b: = PackedInt32Array()
	var link_k: = PackedFloat32Array()

	var link_len: = PackedFloat32Array()

	var limbs: Array = []

	var hinge_reach: = PackedFloat32Array()

	var rest: Dictionary = {}



	var stand_h: = 0.0
	var scale: = 1.0


	var rest_across_sh: = Vector3.RIGHT
	var rest_across_hip: = Vector3.RIGHT


static var _rig: Rig = null





static var _rigs: = {}



static func rig_for(skel: Skeleton3D, model_scale: float) -> Rig:
	var key: = _rig_key(skel)
	var have: Rig = _rigs.get(key)
	if have != null and have.ok:
		return have
	var r: = _measure(skel, model_scale)
	if r.ok:
		_rigs[key] = r
		_rig = r
	return r



static func _rig_key(skel: Skeleton3D) -> String:
	var k: = str(skel.get_bone_count())
	for p in N:
		k += ":%d" % skel.find_bone(AT_BONE[p])
	return k


static func _measure(skel: Skeleton3D, model_scale: float) -> Rig:
	var r: = Rig.new()
	r.scale = model_scale
	r.bone.resize(N)
	for p in N:
		r.bone[p] = skel.find_bone(AT_BONE[p])
		if r.bone[p] < 0:
			push_error("ragdoll: rig has no bone '%s'" % AT_BONE[p])
			return r


	var gr: = func(i: int) -> Transform3D:
		var t: = Transform3D.IDENTITY
		var b: = i
		while b >= 0:
			t = skel.get_bone_rest(b) * t
			b = skel.get_bone_parent(b)
		return t

	var rest_pos: = PackedVector3Array()
	rest_pos.resize(N)
	for p in N:
		rest_pos[p] = gr.call(r.bone[p]).origin
	r.stand_h = rest_pos[HIPS].y * model_scale

	r.link_len.resize(LINKS.size())
	r.link_a.resize(LINKS.size())
	r.link_b.resize(LINKS.size())
	r.link_k.resize(LINKS.size())
	for i in LINKS.size():
		var l: Array = LINKS[i]
		r.link_a[i] = l[0]
		r.link_b[i] = l[1]
		r.link_k[i] = l[2]
		var d: = rest_pos[l[0]].distance_to(rest_pos[l[1]]) * model_scale


		r.link_len[i] = d * MIN_SHARE if l[2] < 0.0 else d


	for m in FOLD_MINS:
		r.link_a.append(m[0])
		r.link_b.append(m[1])
		r.link_k.append(-2.0)
		r.link_len.append(rest_pos[m[0]].distance_to(rest_pos[m[1]]) * model_scale * float(m[2]))
	r.rest_across_sh = (rest_pos[SH_R] - rest_pos[SH_L]).normalized()
	r.rest_across_hip = (rest_pos[SOCK_R] - rest_pos[SOCK_L]).normalized()

	for spec in LIMBS:
		var b: = skel.find_bone(spec[0])
		if b < 0:
			continue
		var g: Transform3D = gr.call(b)
		r.rest[spec[0]] = g
		var d: Vector3 = rest_pos[spec[2]] - rest_pos[spec[1]]
		if d.length_squared() < 1e-08:
			continue





		var frame: = 0
		if spec[0] in ["Hips", "Spine"]:
			frame = 1
		elif spec[0] in ["Chest", "UpperChest", "Neck", "Head"]:
			frame = 2
		r.limbs.append([b, spec[1], spec[2], float(spec[3]), d.normalized(), g, frame])






	for h in HINGES:
		var root: Vector3 = rest_pos[h[0]]
		var joint: Vector3 = rest_pos[h[1]]
		var tip: Vector3 = rest_pos[h[2]]
		r.hinge_reach.append((root.distance_to(joint) + joint.distance_to(tip)) * model_scale)

	r.ok = true
	return r














static func reset() -> void :
	_rig = null
	_rigs.clear()
	_active = 0




var active: = false


var weight: = 0.0
var _pos: = PackedVector3Array()
var _prev: = PackedVector3Array()
var _rig_ref: Rig = null


var _deck: = 0.0
var _held: = false

var gravity: = GRAVITY

















var _pin_ix: = PackedInt32Array()
var _pin_to: = PackedVector3Array()
var _pin_from: = PackedVector3Array()
var _pin_now: = PackedVector3Array()
var _pinned: = PackedByteArray()



var pelvis_spring: = PELVIS_SPRING







var write_mask: = PackedByteArray()




const LOWER_BODY: = [1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1]



var _parked: = false




















var pit: TrenchRuns = null
var _pit_d: = PackedFloat32Array()


func _init() -> void :
	_pos.resize(N)
	_prev.resize(N)
	_pit_d.resize(N)
	_pinned.resize(N)







func claim() -> bool:
	if _held:
		return true
	if _active >= MAX_ACTIVE:
		return false
	_active += 1
	_held = true
	_parked = false
	return true






func park() -> void :
	if _held:
		_active -= 1
		_held = false
	_parked = active
	clear_pins()


func parked() -> bool:
	return _parked and active






func set_pins(ix: PackedInt32Array, at: PackedVector3Array) -> void :
	if ix.size() != at.size():
		return
	var fresh: = ix != _pin_ix
	if fresh:
		for p in N:
			_pinned[p] = 0
		_pin_ix = ix.duplicate()
		_pin_from.resize(ix.size())
		_pin_now.resize(ix.size())
		for i in ix.size():
			_pinned[ix[i]] = 1
			_pin_from[i] = _pos[ix[i]]
	else:
		for i in ix.size():
			_pin_from[i] = _pin_to[i]
	_pin_to = at.duplicate()


func clear_pins() -> void :
	if _pin_ix.is_empty():
		return
	for p in N:
		_pinned[p] = 0
	_pin_ix = PackedInt32Array()
	_pin_to = PackedVector3Array()
	_pin_from = PackedVector3Array()
	_pin_now = PackedVector3Array()
	pelvis_spring = PELVIS_SPRING


func pin_count() -> int:
	return _pin_ix.size()





func shift(d: Vector3) -> void :
	for p in N:
		_pos[p] += d
		_prev[p] += d




func at(p: int) -> Vector3:
	return _pos[p]




func place(p: int, w: Vector3) -> void :
	_pos[p] = w
	_prev[p] = w


func release() -> void :
	if _held:
		_active -= 1
		_held = false
	active = false
	weight = 0.0
	_parked = false
	clear_pins()
	write_mask = PackedByteArray()
	pit = null























func _notification(what: int) -> void :
	if what == NOTIFICATION_PREDELETE and _held:
		_held = false
		_active -= 1


static func active_count() -> int:
	return _active







func seed_at(skel: Skeleton3D, model_scale: float, pts: PackedVector3Array, 
		deck: float, grav: = GRAVITY) -> bool:
	_rig_ref = rig_for(skel, model_scale)
	if not _rig_ref.ok or pts.size() < N:
		return false
	gravity = grav
	clear_pins()
	_parked = false
	_deck = deck
	for p in N:
		_pos[p] = pts[p]
		_prev[p] = pts[p]
	active = true
	weight = 0.0
	return true




func rest_span(a: int, b: int) -> float:
	if _rig_ref == null or not _rig_ref.ok:
		return 0.0
	for i in _rig_ref.link_a.size():
		if (_rig_ref.link_a[i] == a and _rig_ref.link_b[i] == b)\
		or (_rig_ref.link_a[i] == b and _rig_ref.link_b[i] == a):
			return _rig_ref.link_len[i]
	return 0.0










func step(delta: float, capsule: Vector3, deck: float) -> void :
	if not active or _rig_ref == null or delta <= 0.0 or _parked:
		return
	_deck = deck
	var h: = delta / float(SUBSTEPS)
	var npin: = _pin_ix.size()
	for s in SUBSTEPS:
		if npin > 0:
			var f: = float(s + 1) / float(SUBSTEPS)
			for i in npin:
				_pin_now[i] = _pin_from[i].lerp(_pin_to[i], f)
		_integrate(h, capsule)
		if pit != null:
			for p in N:
				_pit_d[p] = pit.sdf(_pos[p].x, _pos[p].z) if _pos[p].y < SKIN else INF
		for _i in ITERATIONS:
			_constrain(h)

		_leash(capsule)




func _hold_pins(integrating: bool) -> void :
	for i in _pin_ix.size():
		var p: int = _pin_ix[i]
		if integrating:
			_prev[p] = _pos[p]
		_pos[p] = _pin_now[i]


func _integrate(h: float, capsule: Vector3) -> void :
	var g: = Vector3.DOWN * gravity * h * h



	var pull: = capsule
	var keep_body: = exp( - DRAG_BODY * h)
	var keep_limb: = exp( - DRAG_LIMB * h)
	for p in N:
		var cur: = _pos[p]
		var v: = cur - _prev[p]


		var limb: bool = p >= SH_L
		var nxt: = cur + v * (keep_limb if limb else keep_body) + g
		if p == HIPS:



			var k: = clampf(pelvis_spring * h, 0.0, 1.0)
			nxt.x = lerpf(nxt.x, pull.x, k)
			nxt.z = lerpf(nxt.z, pull.z, k)
		_prev[p] = cur
		_pos[p] = nxt
	if not _pin_ix.is_empty():
		_hold_pins(true)

	_leash(capsule)













func _leash(capsule: Vector3) -> void :



	if not _pin_ix.is_empty():
		return
	var off: = _pos[HIPS] - capsule
	off.y = 0.0
	if off.length() > PELVIS_LEASH:
		var fix: = off.normalized() * PELVIS_LEASH - off
		for p in N:
			_pos[p] += fix
			_prev[p] += fix



	var lo: = capsule.y + _rig_ref.stand_h * PELVIS_FLOOR
	var hi: = capsule.y + _rig_ref.stand_h * PELVIS_CEIL
	var dy: = clampf(_pos[HIPS].y, lo, hi) - _pos[HIPS].y
	if absf(dy) > 0.0001:
		for p in N:
			_pos[p].y += dy
			_prev[p].y += dy


func _constrain(h: float) -> void :
	var r: = _rig_ref







	var la: = r.link_a
	var lb: = r.link_b
	var lk: = r.link_k
	var ll: = r.link_len
	if _pin_ix.is_empty():
		for i in la.size():
			var a: int = la[i]
			var b: int = lb[i]
			var rest: float = ll[i]
			var d: Vector3 = _pos[b] - _pos[a]
			var l: = d.length()
			if l < 0.0001:
				continue
			var k: float = lk[i]
			if k < 0.0:

				if l >= rest:
					continue
				k = 1.0
			var fix: = d * ((l - rest) / l * 0.5 * k)
			_pos[a] += fix
			_pos[b] -= fix
	else:




		for i in la.size():
			var a: int = la[i]
			var b: int = lb[i]
			var wa: float = 0.0 if _pinned[a] == 1 else 1.0
			var wb: float = 0.0 if _pinned[b] == 1 else 1.0
			if wa + wb <= 0.0:
				continue
			var rest: float = ll[i]
			var d: Vector3 = _pos[b] - _pos[a]
			var l: = d.length()
			if l < 0.0001:
				continue
			var k: float = lk[i]
			if k < 0.0:
				if l >= rest:
					continue
				k = 1.0
			var fix: = d * ((l - rest) / l * k / (wa + wb))
			_pos[a] += fix * wa
			_pos[b] -= fix * wb





	var up: = _pos[CHEST] - _pos[HIPS]
	var across: = _pos[SH_R] - _pos[SH_L]
	if up.length_squared() > 1e-06 and across.length_squared() > 1e-06:




		var fwd: = up.normalized().cross(across.normalized()).normalized()
		for i in HINGES.size():
			var hg: Array = HINGES[i]
			_solve_hinge(hg[0], hg[1], hg[2], r.hinge_reach[i], fwd, hg[3])



	if pit != null:
		_pit_ground()
	else:
		var floor_y: = _deck + SKIN
		for p in N:
			if _pos[p].y >= floor_y:
				continue
			var v: = _pos[p] - _prev[p]
			_pos[p].y = floor_y
			_prev[p] = _pos[p] - Vector3(v.x * FRICTION, - v.y * BOUNCE, v.z * FRICTION)



	if not _pin_ix.is_empty():
		_hold_pins(false)




func _pit_ground() -> void :
	var fl: = - TrenchRuns.DEPTH + SKIN
	for p in N:
		var y: = _pos[p].y
		if y >= SKIN:
			continue
		var d: = _pit_d[p]
		if d == INF:
			d = pit.sdf(_pos[p].x, _pos[p].z)
			_pit_d[p] = d


		if d <= - SKIN:
			if y >= fl:
				continue
			var q0: = _pos[p]
			var v0: = q0 - _prev[p]
			q0.y = fl
			_pos[p] = q0
			_prev[p] = q0 - Vector3(v0.x * FRICTION, - v0.y * BOUNCE, v0.z * FRICTION)
			continue
		var q: = _pos[p]
		var v: = q - _prev[p]


		var to_face: = d + SKIN
		if d >= 0.0 and SKIN - y <= to_face:
			q.y = SKIN
			_pos[p] = q
			_prev[p] = q - Vector3(v.x * FRICTION, - v.y * BOUNCE, v.z * FRICTION)
			continue
		if y >= 0.0 and d < 0.0:

			continue
		var g: = pit.normal_at(q.x, q.z)
		if g != Vector2.ZERO:


			var n: = Vector3(g.x, 0.0, g.y)
			q -= n * to_face
			_pit_d[p] = - SKIN
			var vn: = v.dot(n)
			var vt: = v - n * vn
			v = vt * FRICTION - n * (maxf(vn, 0.0) * BOUNCE)
		elif d >= 0.0:
			q.y = SKIN
			v = Vector3(v.x * FRICTION, - v.y * BOUNCE, v.z * FRICTION)
		if q.y < fl:
			q.y = fl
			v = Vector3(v.x * FRICTION, - v.y * BOUNCE, v.z * FRICTION)
		_pos[p] = q
		_prev[p] = q - v









func _solve_hinge(root: int, joint: int, tip: int, reach: float, fwd: Vector3, 
		leg: bool) -> void :
	var chord: = _pos[tip] - _pos[root]
	var l: = chord.length()
	var lim: = reach * STRAIGHT
	if l > lim and l > 0.0001:
		var fix: = chord * ((l - lim) / l * 0.5)
		_pos[root] += fix
		_pos[tip] -= fix
		chord = _pos[tip] - _pos[root]
		l = chord.length()
	if l < 0.0001:
		return






	var want: = fwd if leg else - fwd

	var mid: = (_pos[root] + _pos[tip]) * 0.5
	var off: = _pos[joint] - mid


	var along: = chord / l
	off -= along * off.dot(along)
	if off.dot(want) >= 0.0:
		return


	var push: = want * ( - off.dot(want)) * BEND_PUSH
	_pos[joint] += push














func write(skel: Skeleton3D) -> void :







	if weight <= 0.002 or not active:
		return
	var inv: = skel.global_transform.affine_inverse()
	var w: = clampf(weight, 0.0, 1.0)



	var hips_local: Vector3 = inv * _pos[HIPS]
	var hb: int = _rig_ref.bone[HIPS]
	skel.set_bone_pose_position(hb, 
		skel.get_bone_pose_position(hb).lerp(hips_local, w))

	var masked: = write_mask.size() == _rig_ref.limbs.size()


	var torso: = Quaternion.IDENTITY
	for li in _rig_ref.limbs.size():
		if masked and write_mask[li] == 0:
			continue
		var entry: Array = _rig_ref.limbs[li]
		var bone: int = entry[0]
		var a: int = entry[1]
		var b: int = entry[2]
		var share: float = entry[3]
		var rest_dir: Vector3 = entry[4]
		var rest_glob: Transform3D = entry[5]
		var d: Vector3 = inv.basis * (_pos[b] - _pos[a])
		if d.length_squared() < 1e-08:
			continue
		var q: = Quaternion(rest_dir, d.normalized())
		if share < 1.0:
			q = Quaternion.IDENTITY.slerp(q, share)
		var frame: int = entry[6] if entry.size() > 6 else 0
		if frame > 0:
			if frame == 2 and torso != Quaternion.IDENTITY and b == HEAD:




				var rd: = torso * rest_dir
				var sw: = Quaternion(rd, d.normalized())
				if share < 1.0:
					sw = Quaternion.IDENTITY.slerp(sw, share)
				q = sw * torso
			else:



				var across: Vector3 = (_pos[SOCK_R] - _pos[SOCK_L]) if frame == 1\
				else (_pos[SH_R] - _pos[SH_L])
				var rest_across: Vector3 = _rig_ref.rest_across_hip if frame == 1\
				else _rig_ref.rest_across_sh
				var fq: = _frame_turn(rest_dir, rest_across, q * rest_dir, inv.basis * across)
				if fq != Quaternion.IDENTITY:
					q = fq
					if frame == 2:
						torso = _frame_turn(rest_dir, rest_across, d, inv.basis * across)
		var g: = skel.get_bone_global_pose(bone)
		var want: = Basis(q) * rest_glob.basis



		g.basis = Basis(g.basis.get_rotation_quaternion()
			.slerp(want.get_rotation_quaternion(), w))
		skel.set_bone_global_pose(bone, g)







static func _frame_turn(rest_dir: Vector3, rest_across: Vector3, dir: Vector3, 
		across: Vector3) -> Quaternion:
	var y0: = rest_dir.normalized()
	var x0: = rest_across - y0 * rest_across.dot(y0)
	var y1: = dir.normalized()
	var x1: = across - y1 * across.dot(y1)
	if x0.length_squared() < 1e-06 or x1.length_squared() < 1e-06:
		return Quaternion.IDENTITY
	x0 = x0.normalized()
	x1 = x1.normalized()
	var b0: = Basis(x0, y0, x0.cross(y0))
	var b1: = Basis(x1, y1, x1.cross(y1))
	return (b1 * b0.inverse()).orthonormalized().get_rotation_quaternion()




func sample(skel: Skeleton3D) -> PackedVector3Array:
	var inv: = skel.global_transform.affine_inverse()
	var out: = PackedVector3Array()
	out.resize(N)
	for p in N:
		out[p] = inv * _pos[p]
	return out








func debug_get() -> PackedVector3Array:
	return _pos.duplicate()





func debug_set(pos: PackedVector3Array) -> void :
	_pos = pos.duplicate()
	_prev = pos.duplicate()
	active = true



func debug_links_once() -> void :
	if _rig_ref == null:
		_rig_ref = _rig
	if _rig_ref == null or not _rig_ref.ok:
		return
	var la: = _rig_ref.link_a
	for i in la.size():
		var a: int = la[i]
		var b: int = _rig_ref.link_b[i]
		var rest: float = _rig_ref.link_len[i]
		var d: Vector3 = _pos[b] - _pos[a]
		var l: = d.length()
		if l < 0.0001:
			continue
		var k: float = _rig_ref.link_k[i]
		if k < 0.0:
			if l >= rest:
				continue
			k = 1.0
		var fix: = d * ((l - rest) / l * 0.5 * k)
		_pos[a] += fix
		_pos[b] -= fix





func motion(delta: float) -> float:
	if not active or delta <= 0.0:
		return 0.0
	var acc: = 0.0
	for p in N:
		acc += (_pos[p] - _prev[p]).length()

	return acc / float(N) * float(SUBSTEPS) / delta
