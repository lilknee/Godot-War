class_name BodyRig
extends RefCounted



































enum {
	PELVIS, BELLY, CHEST, HEAD, 
	UARM_L, FARM_L, UARM_R, FARM_R, 
	THIGH_L, SHIN_L, FOOT_L, THIGH_R, SHIN_R, FOOT_R, 
}
const N: = 14


const BONE: Array[StringName] = [
	&"Hips", &"Spine", &"Chest", &"Neck", 
	&"LeftUpperArm", &"LeftLowerArm", &"RightUpperArm", &"RightLowerArm", 
	&"LeftUpperLeg", &"LeftLowerLeg", &"LeftFoot", 
	&"RightUpperLeg", &"RightLowerLeg", &"RightFoot", 
]

const PARENT: Array[int] = [
	-1, PELVIS, BELLY, CHEST, 
	CHEST, UARM_L, CHEST, UARM_R, 
	PELVIS, THIGH_L, SHIN_L, PELVIS, THIGH_R, SHIN_R, 
]



const SHARE: Array[float] = [
	0.142, 0.139, 0.216, 0.081, 
	0.028, 0.022, 0.028, 0.022, 
	0.1, 0.0465, 0.0145, 0.1, 0.0465, 0.0145, 
]
const MASS: = 80.0



const LAYER_BODY: = 16
const MASK: = Soldier.LAYER_WORLD | Soldier.LAYER_ROOF




const CONE: = 0
const HINGE: = 1



const MAX_RIGS: = 24
const MAX_MUSCLED: = 6






static var trunk_ccd: = not UserArgs.args.has("--oldrigsink")






static var limb_ccd: = not UserArgs.args.has("--oldlimbsink")
const LIMBS: Array[int] = [UARM_L, UARM_R, THIGH_L, SHIN_L, THIGH_R, SHIN_R]






class Def extends RefCounted:
	var ok: = false
	var key: = ""

	var scale: = 1.0

	var bone: = PackedInt32Array()


	var shape: Array[RID] = []
	var shape_xf: Array[Transform3D] = []


	var probe: Array[RID] = []

	var mass: = PackedFloat32Array()


	var joint_a: Array[Transform3D] = []
	var joint_b: Array[Transform3D] = []
	var kind: = PackedInt32Array()
	var lim: = PackedVector2Array()


	var rest: Array[Transform3D] = []

	var radius: = PackedFloat32Array()




	var across: Array[Vector3] = []
	var fwd: Array[Vector3] = []
	var axis: Array[Vector3] = []
	var seg: = PackedFloat32Array()

	func free_rids() -> void :
		for r in shape + probe:
			if r.is_valid():
				PhysicsServer3D.free_rid(r)
		shape.clear()
		probe.clear()
		ok = false


static var _defs: = {}





static func def_for(skel: Skeleton3D, scale: float) -> Def:
	var key: = _key(skel, scale)
	var d: Def = _defs.get(key)
	if d != null and d.ok:
		return d
	d = _measure(skel, scale)
	d.key = key
	if d.ok:
		_defs[key] = d
	return d


static func _key(skel: Skeleton3D, scale: float) -> String:
	var k: = "%d@%.3f" % [skel.get_bone_count(), scale]
	for b in BONE:
		var i: = skel.find_bone(b)
		k += ":%d" % i




		if i >= 0:
			var o: = skel.get_bone_global_rest(i).origin
			k += "/%d,%d,%d" % [roundi(o.x * 1000.0), roundi(o.y * 1000.0), roundi(o.z * 1000.0)]
	return k


static func _measure(skel: Skeleton3D, s: float) -> Def:
	var d: = Def.new()
	d.scale = s
	d.bone.resize(N)
	for i in N:
		d.bone[i] = skel.find_bone(BONE[i])
		if d.bone[i] < 0:
			push_error("body rig: the skeleton has no bone '%s'" % BONE[i])
			return d
	var at: = func(name: StringName) -> Vector3:
		var b: = skel.find_bone(name)
		return skel.get_bone_global_rest(b).origin if b >= 0 else Vector3.INF
	var hips: Vector3 = at.call(&"Hips")
	var spine: Vector3 = at.call(&"Spine")
	var chest: Vector3 = at.call(&"Chest")
	var neck: Vector3 = at.call(&"Neck")
	var head: Vector3 = at.call(&"Head")
	var ua: = [at.call(&"LeftUpperArm"), at.call(&"RightUpperArm")]
	var la: = [at.call(&"LeftLowerArm"), at.call(&"RightLowerArm")]
	var hand: = [at.call(&"LeftHand"), at.call(&"RightHand")]
	var ul: = [at.call(&"LeftUpperLeg"), at.call(&"RightUpperLeg")]
	var ll: = [at.call(&"LeftLowerLeg"), at.call(&"RightLowerLeg")]
	var ft: = [at.call(&"LeftFoot"), at.call(&"RightFoot")]
	var toe: = [at.call(&"LeftToes"), at.call(&"RightToes")]
	for p in [hips, spine, chest, neck, head] + ua + la + hand + ul + ll + ft:
		if p == Vector3.INF:
			push_error("body rig: a joint is missing from the skeleton")
			return d

	var up: = Vector3.UP
	var across: Vector3 = (ul[0] - ul[1])
	across.y = 0.0
	across = across.normalized() if across.length_squared() > 1e-06 else Vector3.RIGHT
	var fwd: = across.cross(up).normalized()

	d.rest.resize(N)
	for i in N:
		var g: = skel.get_bone_global_rest(d.bone[i])
		d.rest[i] = Transform3D(g.basis.orthonormalized(), g.origin * s)


	var ends: Array[Vector3] = [spine, chest, neck, head + up * 0.2, 
		la[0], hand[0], la[1], hand[1], ll[0], ft[0], toe[0] if toe[0] != Vector3.INF else ft[0] + fwd * 0.15, 
		ll[1], ft[1], toe[1] if toe[1] != Vector3.INF else ft[1] + fwd * 0.15]
	d.across.resize(N)
	d.fwd.resize(N)
	d.axis.resize(N)
	d.seg.resize(N)
	for i in N:
		var inv_b: = d.rest[i].basis.inverse()
		d.across[i] = (inv_b * across).normalized()
		d.fwd[i] = (inv_b * fwd).normalized()
		var to_tip: Vector3 = ends[i] * s - d.rest[i].origin
		d.axis[i] = (inv_b * to_tip).normalized() if to_tip.length_squared() > 1e-08 else Vector3.UP
		d.seg[i] = to_tip.length()



	var spec: Array = []
	spec.resize(N)
	var hip_w: float = (ul[0] - ul[1]).length()
	var sh_w: float = (ua[0] - ua[1]).length()
	spec[PELVIS] = [hips.lerp((ul[0] + ul[1]) * 0.5, 0.5), across, 0.105, hip_w + 0.21]
	spec[BELLY] = [(spine + chest) * 0.5 + fwd * 0.01, across, 0.105, hip_w + 0.2]
	spec[CHEST] = [chest.lerp(neck, 0.5) + fwd * 0.015, across, 0.12, sh_w + 0.1]
	var top: = head + up * 0.2
	spec[HEAD] = [(neck + top) * 0.5 + fwd * 0.02, up, 0.1, (top - neck).length() + 0.02]
	for side in 2:
		var u: Vector3 = ua[side]
		var l: Vector3 = la[side]
		var h: Vector3 = hand[side]
		var arm_dir: = (h - l).normalized()
		spec[UARM_L + 2 * side] = [(u + l) * 0.5, (l - u).normalized(), 0.055, 
			(l - u).length() + 0.09]
		var tip: = h + arm_dir * 0.1
		spec[FARM_L + 2 * side] = [(l + tip) * 0.5, (tip - l).normalized(), 0.045, 
			(tip - l).length() + 0.07]
		var a: Vector3 = ul[side]
		var k: Vector3 = ll[side]
		var f: Vector3 = ft[side]
		spec[THIGH_L + 3 * side] = [(a + k) * 0.5, (k - a).normalized(), 0.075, 
			(k - a).length() + 0.12]
		spec[SHIN_L + 3 * side] = [(k + f) * 0.5, (f - k).normalized(), 0.055, 
			(f - k).length() + 0.08]

		var t: Vector3 = toe[side] if toe[side] != Vector3.INF else f + fwd * 0.15
		var heel: = Vector3(f.x, 0.05, f.z) - fwd * 0.05
		var tip_f: = Vector3(t.x, 0.05, t.z) + fwd * 0.07
		spec[FOOT_L + 3 * side] = [(heel + tip_f) * 0.5, (tip_f - heel).normalized(), 
			0.045, (tip_f - heel).length()]

	d.shape.resize(N)
	d.probe.resize(N)
	d.shape_xf.resize(N)
	d.mass.resize(N)
	d.radius.resize(N)
	for i in N:
		var c: Vector3 = spec[i][0]
		var axis: Vector3 = spec[i][1]
		var r: float = spec[i][2]
		var len: float = maxf(spec[i][3], 2.0 * r + 0.01)
		var sh: = PhysicsServer3D.capsule_shape_create()
		PhysicsServer3D.shape_set_data(sh, {"radius": r * s, "height": len * s})
		d.shape[i] = sh
		var pr: = PhysicsServer3D.capsule_shape_create()
		var pr_r: = maxf(r * s - PROBE_IN, 0.015)
		PhysicsServer3D.shape_set_data(pr, {"radius": pr_r, 
			"height": maxf(len * s - 2.0 * PROBE_IN, 2.0 * pr_r + 0.005)})
		d.probe[i] = pr
		var world: = Transform3D(Basis(_arc(Vector3.UP, axis)), c * s)
		d.shape_xf[i] = d.rest[i].affine_inverse() * world
		d.mass[i] = SHARE[i] * MASS
		d.radius[i] = r * s


	d.joint_a.resize(N)
	d.joint_b.resize(N)
	d.kind.resize(N)
	d.lim.resize(N)
	for c in N:
		var p: = PARENT[c]
		if p < 0:
			continue
		var pos: = d.rest[c].origin
		var frame: = Basis.IDENTITY
		match c:
			BELLY:
				frame = _cone_frame(up, fwd)
				d.kind[c] = CONE
				d.lim[c] = Vector2(deg_to_rad(30.0), deg_to_rad(22.0))
			CHEST:
				frame = _cone_frame(up, fwd)
				d.kind[c] = CONE
				d.lim[c] = Vector2(deg_to_rad(30.0), deg_to_rad(25.0))
			HEAD:
				frame = _cone_frame(up, fwd)
				d.kind[c] = CONE
				d.lim[c] = Vector2(deg_to_rad(38.0), deg_to_rad(50.0))
			UARM_L, UARM_R:
				var side: = 1.0 if c == UARM_L else -1.0
				frame = _cone_frame((across * side - up + fwd * 0.45).normalized(), up)
				d.kind[c] = CONE
				d.lim[c] = Vector2(deg_to_rad(82.0), deg_to_rad(55.0))
			THIGH_L, THIGH_R:


				var side: = 1.0 if c == THIGH_L else -1.0
				frame = _cone_frame(( - up + fwd * 0.75 + across * side * 0.12).normalized(), fwd)
				d.kind[c] = CONE
				d.lim[c] = Vector2(deg_to_rad(75.0), deg_to_rad(30.0))
			FARM_L, FARM_R:
				var side: = 0 if c == FARM_L else 1
				var seg: Vector3 = (hand[side] - la[side]).normalized()
				frame = _hinge_frame(elbow_axis(side, across, up, fwd), seg)
				d.kind[c] = HINGE
				d.lim[c] = Vector2(deg_to_rad(-3.0), deg_to_rad(150.0))
			SHIN_L, SHIN_R:
				var side: = 0 if c == SHIN_L else 1
				var seg: Vector3 = (ft[side] - ll[side]).normalized()
				frame = _hinge_frame(across, seg)
				d.kind[c] = HINGE
				d.lim[c] = Vector2(deg_to_rad(-3.0), deg_to_rad(155.0))
			FOOT_L, FOOT_R:


				frame = _hinge_frame(across, fwd)
				d.kind[c] = HINGE
				d.lim[c] = Vector2(deg_to_rad(-20.0), deg_to_rad(80.0))
		var jw: = Transform3D(frame, pos)
		d.joint_a[c] = d.rest[p].affine_inverse() * jw
		d.joint_b[c] = d.rest[c].affine_inverse() * jw
	d.ok = true
	return d








static func elbow_axis(side: int, _across: Vector3, up: Vector3, fwd: Vector3) -> Vector3:
	var s: = -1.0 if side == 0 else 1.0
	return (up * 0.9 * s + fwd * 0.42 * s).normalized()



static func _cone_frame(twist: Vector3, hint: Vector3) -> Basis:
	var x: = twist.normalized()
	var z: = x.cross(hint)
	if z.length_squared() < 1e-06:
		z = x.cross(Vector3.FORWARD if absf(x.dot(Vector3.UP)) > 0.9 else Vector3.UP)
	z = z.normalized()
	var y: = z.cross(x).normalized()
	return Basis(x, y, z)







static func _hinge_frame(axis: Vector3, seg: Vector3) -> Basis:
	var z: = - axis.normalized()
	var x: = (seg - z * seg.dot(z))
	x = x.normalized() if x.length_squared() > 1e-06 else z.cross(Vector3.UP).normalized()
	var y: = z.cross(x).normalized()
	return Basis(x, y, z)



static func _arc(a: Vector3, b: Vector3) -> Quaternion:
	a = a.normalized()
	b = b.normalized()
	var d: = a.dot(b)
	if d > 0.99999:
		return Quaternion.IDENTITY
	if d < -0.99999:
		var ax: = a.cross(Vector3.RIGHT)
		if ax.length_squared() < 1e-06:
			ax = a.cross(Vector3.FORWARD)
		return Quaternion(ax.normalized(), PI)
	return Quaternion(a.cross(b).normalized(), acos(clampf(d, -1.0, 1.0)))





static var _parked: = {}
static var _live: = 0
static var _all: Array[BodyRig] = []

static var refused: = 0
static var made: = 0





static func take(d: Def, cap: = MAX_RIGS) -> BodyRig:
	if d == null or not d.ok:
		return null
	if _live >= cap:
		if not TickCrew.phase or TickCrew.tally(&"BodyRig.refused"):
			refused += 1
		return null
	var list: Array = _parked.get(d.key, [])
	var r: BodyRig = null
	if not list.is_empty():
		r = list.pop_back()
	else:
		r = BodyRig.new(d)
	_live += 1
	r._taken = true
	return r




static func warm(d: Def, n: int) -> void :
	if d == null or not d.ok:
		return
	var list: Array = _parked.get(d.key, [])
	while list.size() < n:
		list.append(BodyRig.new(d))
	_parked[d.key] = list


static func live_count() -> int:
	return _live



static func reset() -> void :
	for r in _all:
		r._free_rids()
	_all.clear()
	_parked.clear()
	_live = 0
	for k in _defs:
		(_defs[k] as Def).free_rids()
	_defs.clear()
	if _prop_shape.is_valid():
		PhysicsServer3D.free_rid(_prop_shape)
		_prop_shape = RID()




var def: Def = null
var body: Array[RID] = []
var joint: Array[RID] = []


var ja: Array[Transform3D] = []
var jb: Array[Transform3D] = []
var _state: Array = []
var _taken: = false
var in_space: = false

var _trunk_ccd: = false

var _limb_ccd: = false

var freed: = false





var prop: = RID()


var prop_pin: = RID()
var pinned: = false
var prop_in: = false
var prop_xf: = Transform3D.IDENTITY
var prop_prev: = Transform3D.IDENTITY
var _prop_state: PhysicsDirectBodyState3D = null
static var _prop_shape: = RID()
const PROP_HALF: = Vector3(0.04, 0.09, 0.47)
const PROP_AT: = Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 0.18))
const PROP_MASS: = 3.6


var xf: Array[Transform3D] = []
var xf_prev: Array[Transform3D] = []


func _init(d: Def) -> void :
	def = d
	if not TickCrew.phase or TickCrew.tally(&"BodyRig.made"):
		made += 1
	body.resize(N)
	joint.resize(N)
	ja = d.joint_a.duplicate()
	jb = d.joint_b.duplicate()
	_state.resize(N)
	xf.resize(N)
	xf_prev.resize(N)
	var ps: = PhysicsServer3D
	for i in N:
		var b: = ps.body_create()
		ps.body_set_mode(b, PhysicsServer3D.BODY_MODE_RIGID)
		ps.body_add_shape(b, d.shape[i], d.shape_xf[i])
		ps.body_set_collision_layer(b, LAYER_BODY)
		ps.body_set_collision_mask(b, MASK)
		ps.body_set_param(b, PhysicsServer3D.BODY_PARAM_MASS, d.mass[i])
		ps.body_set_param(b, PhysicsServer3D.BODY_PARAM_FRICTION, 0.85)
		ps.body_set_param(b, PhysicsServer3D.BODY_PARAM_BOUNCE, 0.0)
		ps.body_set_param(b, PhysicsServer3D.BODY_PARAM_ANGULAR_DAMP, 1.2)
		ps.body_set_param(b, PhysicsServer3D.BODY_PARAM_LINEAR_DAMP, 0.05)
		ps.body_set_ray_pickable(b, false)
		if i == HEAD or i == FARM_L or i == FARM_R or i == FOOT_L or i == FOOT_R\
		or (trunk_ccd and (i == PELVIS or i == BELLY or i == CHEST))\
		or (limb_ccd and LIMBS.has(i)):
			ps.body_set_enable_continuous_collision_detection(b, true)
		ps.body_set_state(b, PhysicsServer3D.BODY_STATE_TRANSFORM, d.rest[i])
		body[i] = b
	_trunk_ccd = trunk_ccd
	_limb_ccd = limb_ccd


	for c in N:
		joint[c] = ps.joint_create() if PARENT[c] >= 0 else RID()
	if not _prop_shape.is_valid():
		_prop_shape = ps.box_shape_create()
		ps.shape_set_data(_prop_shape, PROP_HALF)
	prop = ps.body_create()
	ps.body_set_mode(prop, PhysicsServer3D.BODY_MODE_RIGID)
	ps.body_add_shape(prop, _prop_shape)
	ps.body_set_collision_layer(prop, LAYER_BODY)
	ps.body_set_collision_mask(prop, MASK)
	ps.body_set_param(prop, PhysicsServer3D.BODY_PARAM_MASS, PROP_MASS)
	ps.body_set_param(prop, PhysicsServer3D.BODY_PARAM_FRICTION, 0.7)
	ps.body_set_param(prop, PhysicsServer3D.BODY_PARAM_BOUNCE, 0.05)
	ps.body_set_param(prop, PhysicsServer3D.BODY_PARAM_ANGULAR_DAMP, 0.8)
	ps.body_set_ray_pickable(prop, false)
	ps.body_set_enable_continuous_collision_detection(prop, true)
	_all.append(self)


func _make_joint(j: RID, c: int) -> void :
	var ps: = PhysicsServer3D
	var p: = PARENT[c]
	if def.kind[c] == CONE:
		ps.joint_make_cone_twist(j, body[p], ja[c], body[c], jb[c])
		ps.cone_twist_joint_set_param(j, PhysicsServer3D.CONE_TWIST_JOINT_SWING_SPAN, def.lim[c].x)
		ps.cone_twist_joint_set_param(j, PhysicsServer3D.CONE_TWIST_JOINT_TWIST_SPAN, def.lim[c].y)
	else:
		ps.joint_make_hinge(j, body[p], ja[c], body[c], jb[c])
		ps.hinge_joint_set_flag(j, PhysicsServer3D.HINGE_JOINT_FLAG_USE_LIMIT, true)
		ps.hinge_joint_set_param(j, PhysicsServer3D.HINGE_JOINT_LIMIT_LOWER, def.lim[c].x)
		ps.hinge_joint_set_param(j, PhysicsServer3D.HINGE_JOINT_LIMIT_UPPER, def.lim[c].y)
	ps.joint_disable_collisions_between_bodies(j, true)

















func _fit(frames: Array[Transform3D]) -> void :
	for c in N:
		var p: = PARENT[c]
		if p < 0:
			continue
		var pp: = frames[p]
		var cc: = frames[c]
		var a: = def.joint_a[c]
		a.origin = pp.affine_inverse() * cc.origin
		ja[c] = a
		var wa: = pp.basis * a.basis
		var wb: = cc.basis * def.joint_b[c].basis

		var q: = (wa.inverse() * wb).orthonormalized().get_rotation_quaternion()
		var lim: = def.lim[c]
		if def.kind[c] == HINGE:


			var tw: = Quaternion(0.0, 0.0, q.z, q.w).normalized()
			var phi: = 2.0 * atan2(tw.z, tw.w)
			phi = wrapf(phi, - PI, PI)
			var ang: = clampf( - phi, lim.x, lim.y)
			q = Quaternion(Vector3(0, 0, 1), - ang)
		else:

			var tw: = Quaternion(q.x, 0.0, 0.0, q.w)
			if tw.length_squared() < 1e-10:
				tw = Quaternion.IDENTITY
			tw = tw.normalized()
			var sw: = q * tw.inverse()
			var twist: = wrapf(2.0 * atan2(tw.x, tw.w), - PI, PI)
			if absf(twist) > lim.y:
				tw = Quaternion(Vector3(1, 0, 0), clampf(twist, - lim.y, lim.y))
			if sw.w < 0.0:
				sw = - sw
			var swing: = 2.0 * acos(clampf(sw.w, -1.0, 1.0))
			if swing > lim.x and swing > 1e-05:
				sw = Quaternion.IDENTITY.slerp(sw, lim.x / swing)
			q = sw * tw
		var b: = def.joint_b[c]
		b.basis = (cc.basis.inverse() * (wa * Basis(q))).orthonormalized()
		jb[c] = b




func claim(space: RID, frames: Array[Transform3D], lin: PackedVector3Array, 
		ang: PackedVector3Array) -> void :
	var ps: = PhysicsServer3D

	for i in N:
		ps.body_set_param(body[i], PhysicsServer3D.BODY_PARAM_ANGULAR_DAMP, 1.2)
		ps.body_set_param(body[i], PhysicsServer3D.BODY_PARAM_LINEAR_DAMP, 0.05)

	if _trunk_ccd != trunk_ccd:
		_trunk_ccd = trunk_ccd
		for i in [PELVIS, BELLY, CHEST]:
			ps.body_set_enable_continuous_collision_detection(body[i], trunk_ccd)
	if _limb_ccd != limb_ccd:
		_limb_ccd = limb_ccd
		for i in LIMBS:
			ps.body_set_enable_continuous_collision_detection(body[i], limb_ccd)
	for i in N:
		ps.body_set_state(body[i], PhysicsServer3D.BODY_STATE_TRANSFORM, frames[i])
	if not in_space:
		for i in N:
			ps.body_set_space(body[i], space)
		in_space = true
	_fit(frames)
	for c in N:
		if PARENT[c] >= 0:
			ps.joint_clear(joint[c])
			_make_joint(joint[c], c)
	for i in N:
		ps.body_set_state(body[i], PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, lin[i])
		ps.body_set_state(body[i], PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, ang[i])
		ps.body_set_state(body[i], PhysicsServer3D.BODY_STATE_SLEEPING, false)
		xf[i] = frames[i]
		xf_prev[i] = frames[i]
		_state[i] = ps.body_get_direct_state(body[i])
	_ghost_in_walls(space, frames)












const GHOST_EVERY: = 3




const PROBE_IN: = 0.04
const FLOOR_UP: = 0.6
var ghost: = PackedByteArray()
var _ghost_n: = 0
var _ghost_t: = 0
var _query: PhysicsShapeQueryParameters3D = null


func _overlaps(dss: PhysicsDirectSpaceState3D, i: int, at: Transform3D) -> bool:
	if _query == null:
		_query = PhysicsShapeQueryParameters3D.new()
		_query.collision_mask = MASK
	_query.shape_rid = def.probe[i]
	_query.transform = at * def.shape_xf[i]
	if dss.intersect_shape(_query, 1).is_empty():
		return false
	var rest: = dss.get_rest_info(_query)
	return rest.is_empty() or (rest.get("normal", Vector3.UP) as Vector3).y < FLOOR_UP


func _ghost_in_walls(space: RID, frames: Array[Transform3D]) -> void :
	ghost.resize(N)
	ghost.fill(0)
	_ghost_n = 0
	_ghost_t = 0
	var dss: = PhysicsServer3D.space_get_direct_state(space)
	if dss == null:
		return
	for i in N:
		if _overlaps(dss, i, frames[i]):
			ghost[i] = 1
			_ghost_n += 1
			PhysicsServer3D.body_set_collision_mask(body[i], 0)



func tick(space: RID) -> void :
	sample()
	if _ghost_n <= 0:
		return
	_ghost_t += 1
	if _ghost_t % GHOST_EVERY != 0:
		return
	var dss: = PhysicsServer3D.space_get_direct_state(space)
	if dss == null:
		return
	for i in N:
		if ghost[i] == 1 and not _overlaps(dss, i, xf[i]):
			ghost[i] = 0
			_ghost_n -= 1
			PhysicsServer3D.body_set_collision_mask(body[i], MASK)




func drop_prop(space: RID, rifle_w: Transform3D, lin: Vector3, ang: Vector3) -> void :
	var ps: = PhysicsServer3D
	var xf: = Transform3D(rifle_w.basis.orthonormalized(), rifle_w.origin) * PROP_AT
	ps.body_set_state(prop, PhysicsServer3D.BODY_STATE_TRANSFORM, xf)
	if not prop_in:
		ps.body_set_space(prop, space)
		prop_in = true
	ps.body_set_state(prop, PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, lin)
	ps.body_set_state(prop, PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, ang)
	ps.body_set_state(prop, PhysicsServer3D.BODY_STATE_SLEEPING, false)
	prop_xf = xf
	prop_prev = xf
	_prop_state = ps.body_get_direct_state(prop)




func prop_rifle(frac: float) -> Transform3D:
	var w: = prop_xf if frac >= 0.999 else prop_prev.interpolate_with(prop_xf, frac)
	return w * PROP_AT.affine_inverse()




func pin_prop(at_w: Vector3) -> void :
	if not prop_in or body.size() <= FARM_R or not body[FARM_R].is_valid():
		return
	var ps: = PhysicsServer3D
	if not prop_pin.is_valid():
		prop_pin = ps.joint_create()
	var fa: Transform3D = ps.body_get_state(body[FARM_R], PhysicsServer3D.BODY_STATE_TRANSFORM)
	var pb: Transform3D = ps.body_get_state(prop, PhysicsServer3D.BODY_STATE_TRANSFORM)
	ps.joint_make_pin(prop_pin, body[FARM_R], fa.affine_inverse() * at_w, prop, pb.affine_inverse() * at_w)
	ps.joint_disable_collisions_between_bodies(prop_pin, true)
	pinned = true


func unpin_prop() -> void :
	if pinned and prop_pin.is_valid():
		PhysicsServer3D.joint_clear(prop_pin)
	pinned = false



func release() -> void :
	if not _taken:
		return
	_taken = false
	var ps: = PhysicsServer3D
	if in_space:
		for i in N:
			ps.body_set_space(body[i], RID())
		in_space = false
	unpin_prop()
	if prop_in:
		ps.body_set_space(prop, RID())
		prop_in = false
	_prop_state = null
	for i in N:
		_state[i] = null
		if ghost.size() == N and ghost[i] == 1:
			PhysicsServer3D.body_set_collision_mask(body[i], MASK)
	ghost.fill(0)
	_ghost_n = 0
	_live -= 1
	var list: Array = _parked.get(def.key, [])
	list.append(self)
	_parked[def.key] = list


func _free_rids() -> void :
	var ps: = PhysicsServer3D
	for j in joint:
		if j.is_valid():
			ps.free_rid(j)
	for b in body:
		if b.is_valid():
			ps.free_rid(b)
	if prop_pin.is_valid():
		ps.free_rid(prop_pin)
	if prop.is_valid():
		ps.free_rid(prop)
	prop = RID()
	prop_in = false
	joint.clear()
	body.clear()
	in_space = false
	_taken = false



	_state.fill(null)
	_prop_state = null
	freed = true




static func frames_of(skel: Skeleton3D, d: Def, out: Array[Transform3D]) -> void :
	out.resize(N)
	var g: = skel.global_transform
	for i in N:
		var w: = g * skel.get_bone_global_pose(d.bone[i])
		out[i] = Transform3D(w.basis.orthonormalized(), w.origin)



func sample() -> void :
	for i in N:
		xf_prev[i] = xf[i]
		var st: PhysicsDirectBodyState3D = _state[i]
		if st != null:
			xf[i] = st.transform
	if _prop_state != null:
		prop_prev = prop_xf
		prop_xf = _prop_state.transform



func motion() -> Vector2:
	var v: = 0.0
	var w: = 0.0
	for i in N:
		var st: PhysicsDirectBodyState3D = _state[i]
		if st == null:
			continue
		v = maxf(v, st.linear_velocity.length())
		w = maxf(w, st.angular_velocity.length())
	return Vector2(v, w)



func joint_gaps() -> PackedFloat32Array:
	var out: = PackedFloat32Array()
	out.resize(N)
	for c in N:
		var p: = PARENT[c]
		if p < 0 or _state[p] == null or _state[c] == null:
			continue
		var a: Transform3D = (_state[p] as PhysicsDirectBodyState3D).transform * ja[c]
		var b: Transform3D = (_state[c] as PhysicsDirectBodyState3D).transform * jb[c]
		out[c] = a.origin.distance_to(b.origin)
	return out




func joint_gap() -> float:
	var worst: = 0.0
	for c in N:
		var p: = PARENT[c]
		if p < 0:
			continue
		var a: Transform3D = (_state[p] as PhysicsDirectBodyState3D).transform * ja[c]\
		if _state[p] != null else Transform3D.IDENTITY
		var b: Transform3D = (_state[c] as PhysicsDirectBodyState3D).transform * jb[c]\
		if _state[c] != null else Transform3D.IDENTITY
		worst = maxf(worst, a.origin.distance_to(b.origin))
	return worst






var muscle: = PackedFloat32Array()
var pin: = PackedFloat32Array()


var pin_flat: = PackedByteArray()


const KP: = 900.0
const KD: = 60.0
const PIN_KP: = 400.0
const PIN_KD: = 40.0







func drive_rel(h: float, want: Array[Quaternion], pin_to: Array[Transform3D]) -> void :
	if muscle.size() != N or pin.size() != N:
		return
	var q: = _q_tmp
	var w: = _w_tmp
	var ii: = _ii_tmp
	q.resize(N)
	w.resize(N)
	ii.resize(N)
	for i in N:
		var st: PhysicsDirectBodyState3D = _state[i]
		if st == null:
			return
		q[i] = st.transform.basis.get_rotation_quaternion()
		w[i] = st.angular_velocity
		ii[i] = st.inverse_inertia_tensor
	for c in N:
		var p: = PARENT[c]
		var k: = muscle[c]
		if p >= 0 and k > 0.001:
			var qp: Quaternion = q[p]
			var rel: Quaternion = qp.inverse() * q[c]
			var d: Quaternion = (want[c] * rel.inverse()).normalized()
			if d.w < 0.0:
				d = - d
			var e: = Vector3.ZERO
			if d.w < 0.999999:
				var s: = sqrt(maxf(1.0 - d.w * d.w, 1e-12))
				e = Vector3(d.x, d.y, d.z) / s * (2.0 * acos(clampf(d.w, -1.0, 1.0)))
			e = qp * e
			var w_rel: Vector3 = w[c] - w[p]
			var kp: = KP * k
			var kd: = KD * sqrt(k)
			var dw: = (w_rel + h * kp * e) / (1.0 + h * kd) - w_rel
			var ic: Basis = ii[c]
			var ip: Basis = ii[p]
			var m: = Basis(ic.x + ip.x, ic.y + ip.y, ic.z + ip.z)
			if absf(m.determinant()) > 1e-12:
				var j: Vector3 = m.inverse() * dw
				(_state[c] as PhysicsDirectBodyState3D).apply_torque_impulse(j)
				(_state[p] as PhysicsDirectBodyState3D).apply_torque_impulse( - j)



				w[c] += ic * j
				w[p] -= ip * j
		var pk: = pin[c]
		if pk > 0.001:
			var sc: PhysicsDirectBodyState3D = _state[c]
			var x: = sc.transform.origin
			var v: = sc.linear_velocity
			var err: = pin_to[c].origin - x
			var flat: = pin_flat.size() == N and pin_flat[c] == 1
			if flat:
				err.y = 0.0
			var v_new: = (v + h * PIN_KP * pk * err) / (1.0 + h * PIN_KD * sqrt(pk))
			var dv: = v_new - v
			if flat:
				dv.y = 0.0
			sc.apply_central_impulse(dv / maxf(sc.inverse_mass, 1e-06))


var _q_tmp: Array[Quaternion] = []
var _w_tmp: = PackedVector3Array()
var _ii_tmp: Array[Basis] = []






func drive(h: float, target: Array[Transform3D]) -> void :
	if muscle.size() != N:
		muscle.resize(N)
		muscle.fill(1.0)
	if pin.size() != N:
		pin.resize(N)
		pin.fill(0.0)
	for c in N:
		var p: = PARENT[c]
		var sc: PhysicsDirectBodyState3D = _state[c]
		if sc == null:
			continue
		var k: = muscle[c]
		if p >= 0 and k > 0.001:
			var sp: PhysicsDirectBodyState3D = _state[p]
			var qp: = sp.transform.basis.get_rotation_quaternion()
			var qc: = sc.transform.basis.get_rotation_quaternion()
			var tp: = target[p].basis.get_rotation_quaternion()
			var tc: = target[c].basis.get_rotation_quaternion()


			var rel: = qp.inverse() * qc
			var want: = tp.inverse() * tc
			var err: = qp * (want * rel.inverse()) * qp.inverse()
			if err.w < 0.0:
				err = - err
			var e: = err.get_axis() * err.get_angle() if absf(err.w) < 0.99999 else Vector3.ZERO
			var w_rel: = sc.angular_velocity - sp.angular_velocity
			var kp: = KP * k
			var kd: = KD * k
			var w_new: = (w_rel + h * kp * e) / (1.0 + h * kd)
			var dw: = w_new - w_rel

			var ic: = sc.inverse_inertia_tensor
			var ip: = sp.inverse_inertia_tensor
			var m: = Basis(ic.x + ip.x, ic.y + ip.y, ic.z + ip.z)
			if absf(m.determinant()) > 1e-12:
				var j: Vector3 = m.inverse() * dw
				sc.apply_torque_impulse(j)
				sp.apply_torque_impulse( - j)
		var pk: = pin[c]
		if pk > 0.001:
			var x: = sc.transform.origin
			var v: = sc.linear_velocity
			var kp_l: = PIN_KP * pk
			var kd_l: = PIN_KD * pk
			var v_new: = (v + h * kp_l * (target[c].origin - x)) / (1.0 + h * kd_l)
			sc.apply_central_impulse((v_new - v) / maxf(sc.inverse_mass, 1e-06))
