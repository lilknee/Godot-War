class_name IdlePose
extends RefCounted





















const RADIO_IN_HAND: = [
	Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-90.0)) * Basis(Vector3(1, 0, 0), deg_to_rad(8.0)), 
		Vector3(0.028, 0.085, 0.012)), 
	Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(90.0)) * Basis(Vector3(1, 0, 0), deg_to_rad(8.0)), 
		Vector3(-0.028, 0.085, 0.012)), 
]

const RADIO_MESH: = "res://Assets/radio_handset/radio_handset.res"

const RADIO_UP: = Vector2(-0.2, -0.06)

static var _radio_mesh: Mesh = null
static var _radio_tried: = false


static var glue_on: bool = not UserArgs.args.has("--noradioglue")





static func at_ease(p: SoldierPose) -> bool:
	return p.downed <= 0.002 and p.prone <= 0.002 and p.crouch < 0.04 and p.kneel < 0.02\
	and p.aim_blend < 0.02 and p.blind <= 0.002 and p.brace <= 0.002 and p.mount <= 0.002\
	and p.defence <= 0.002 and p.gait < 0.02 and absf(p.lean) < 0.02 and p.flinch <= 0.002\
	and p.duck <= 0.002 and p.stagger <= 0.002 and p.sign_blend <= 0.002 and p._press <= 0.002\
	and p._guard <= 0.002 and p._hunch <= 0.002 and p.limp_w <= 0.002 and p.wall_brush <= 0.002\
	and p.wall_back <= 0.002 and p.jam_w <= 0.0 and p.hit_j == Vector3.ZERO and p.hit_b == Vector3.ZERO\
	and p.crew_plain()





const STEP_UP: = 0.075
const STEP_FULL: = 0.14
const STEP_HAND: = 0.1










static func body(p: SoldierPose, skel: Skeleton3D) -> void :
	var b: IdleBody = p.idle_ref
	if b == null or b.row == null or b.man == null or p._hips < 0 or p._legs.size() < 2:
		return
	if not b.pinned:
		_pin(p, skel, b)
	if b.shift:
		var hs: = skel.get_bone_global_pose(p._hips)
		hs.origin += b.stand * p.idle_w
		skel.set_bone_global_pose(p._hips, hs)
	if b.stepping == 0 and not b.step_out_due:
		return

	var to_skel: Transform3D = skel.global_transform.affine_inverse() * b.man.global_transform
	var to_man: = to_skel.affine_inverse()
	if b.step_out_due:


		b.step_out_due = false
		var mid_step: bool = b.stepping != 0 and b.drawn
		b.stepping = -1
		for i in 2:
			if mid_step:
				b.there[i] = b.last[i]
				b.there_basis[i] = b.last_basis[i]
			else:
				var leg1: Dictionary = p._legs[i]
				var g: = skel.get_bone_global_pose(int(leg1.ankle))
				b.there[i] = to_man * g.origin
				b.there_basis[i] = (to_man.basis * g.basis).orthonormalized()
	if b.stepping == 0:
		return

	var prog: = 0.0
	if b.hop:
		prog = 1.0 - b.w / b.cut_w
	elif b.stepping > 0:
		prog = b.w
	else:
		prog = 1.0 - b.w
	prog = clampf(prog, 0.0, 1.0)
	var hand: = smoothstep(1.0 - STEP_HAND, 1.0, prog)
	var targets: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
	var bases: Array[Basis] = [Basis.IDENTITY, Basis.IDENTITY]
	for k in 2:
		var i: int = k if b.hop else (b.first + k) % 2
		var leg2: Dictionary = p._legs[i]
		var ankle: = skel.get_bone_global_pose(int(leg2.ankle))
		var st: float = prog
		if not b.hop:
			st = clampf((prog - (IdleBody.STEP_AT.x if k == 0 else IdleBody.STEP_AT.y)) / IdleBody.STEP, 0.0, 1.0)
		var es: = st * st * (3.0 - 2.0 * st)
		var from: = b.home[i]
		var to: = b.home[i]
		var fb: = b.home_basis[i]
		var tb: = b.home_basis[i]
		if b.stepping > 0:
			to = to_man * (b.tk_at[i] + b.stand)
			tb = (to_man.basis * b.tk_basis[i]).orthonormalized()
		else:
			from = b.there[i]
			fb = b.there_basis[i]
		var lift: float = STEP_UP * (0.5 if b.hop else 1.0) * clampf(from.distance_to(to) / STEP_FULL, 0.0, 1.0)
		var at: Vector3 = from.lerp(to, es) + Vector3.UP * lift * sin(PI * st)
		targets[i] = (to_skel * at).lerp(ankle.origin, hand)
		bases[i] = (to_skel.basis * fb.slerp(tb, es)).orthonormalized().slerp(ankle.basis.orthonormalized(), hand).orthonormalized()
		b.last[i] = to_man * targets[i]
		b.last_basis[i] = (to_man.basis * bases[i]).orthonormalized()
	b.drawn = true


	var hp: = skel.get_bone_global_pose(p._hips)
	var sink: = 0.0
	for i in 2:
		var leg: Dictionary = p._legs[i]
		var v: Vector3 = skel.get_bone_global_pose(int(leg.hip)).origin - targets[i]
		var reach: float = float(leg.l1) + float(leg.l2) - 0.015
		var flat: = v.x * v.x + v.z * v.z
		if v.length_squared() > reach * reach and reach * reach > flat:
			sink = maxf(sink, v.y - sqrt(reach * reach - flat))
	if sink > 0.0005:
		hp.origin.y -= sink * (1.0 - hand)
		skel.set_bone_global_pose(p._hips, hp)
	for i in 2:
		var leg: Dictionary = p._legs[i]
		var hip: = skel.get_bone_global_pose(int(leg.hip)).origin
		var knee: = skel.get_bone_global_pose(int(leg.knee)).origin

		var line: Vector3 = targets[i] - hip
		var fwd: = knee - hip
		if line.length_squared() > 1e-06:
			fwd -= line * (fwd.dot(line) / line.length_squared())
		if fwd.length_squared() < 1e-06:
			fwd = SoldierPose.FWD
		p._solve_leg(skel, leg, targets[i], fwd.normalized())
		var fp: = skel.get_bone_global_pose(int(leg.ankle))
		fp.basis = bases[i]
		skel.set_bone_global_pose(int(leg.ankle), fp)




static func _pin(p: SoldierPose, skel: Skeleton3D, b: IdleBody) -> void :
	b.pinned = true
	var to_man: Transform3D = b.man.global_transform.affine_inverse() * skel.global_transform
	for i in 2:
		var leg: Dictionary = p._legs[i]
		var g: = skel.get_bone_global_pose(int(leg.ankle))
		b.home[i] = to_man * g.origin
		b.home_basis[i] = (to_man.basis * g.basis).orthonormalized()
	if b.tk_ok:
		var h0: Vector3 = skel.get_bone_global_pose(p._hips).origin
		b.stand = Vector3(h0.x - b.tk_hips0.x, 0.0, h0.z - b.tk_hips0.z)
		b.shift = b.stand.length_squared() > 0.02 * 0.02
		if not b.shift:
			b.stand = Vector3.ZERO






static func read_legs(b: IdleBody, r: IdleTake.Row) -> void :
	b.tk_ok = false
	var s: = b.man
	var skel: = s.skeleton()
	var p: = s._pose
	if skel == null or p == null or s._anims == null or p._hips < 0 or p._legs.size() < 2\
	or not s._anims.has_animation(r.clip):
		return
	var a: Animation = s._anims.get_animation(r.clip)
	var pre: = "%GeneralSkeleton:"
	var hips_path: = NodePath(pre + skel.get_bone_name(p._hips))
	var tp: = a.find_track(hips_path, Animation.TYPE_POSITION_3D)
	var tq: = a.find_track(hips_path, Animation.TYPE_ROTATION_3D)
	if tp < 0 or tq < 0 or a.length <= 0.0:
		return
	var hp: Vector3 = a.position_track_interpolate(tp, 0.0) * skel.motion_scale
	var hq: Quaternion = a.rotation_track_interpolate(tq, 0.0)
	b.tk_hips0 = hp
	for i in 2:
		var leg: Dictionary = p._legs[i]
		var at: = hp
		var q: = hq
		for bone: int in [int(leg.hip), int(leg.knee), int(leg.ankle)]:
			var rest: = skel.get_bone_rest(bone)
			at += q * rest.origin
			var tr: = a.find_track(NodePath(pre + skel.get_bone_name(bone)), Animation.TYPE_ROTATION_3D)
			q = q * (a.rotation_track_interpolate(tr, 0.0) if tr >= 0 else rest.basis.get_rotation_quaternion())
		b.tk_at[i] = at
		b.tk_basis[i] = Basis(q.normalized())
	b.tk_ok = true




static func take_ankle(b: IdleBody, i: int) -> Vector3:
	if not b.tk_ok:
		return Vector3.ZERO
	return b.tk_at[i] + b.stand



static func prop(p: SoldierPose, skel: Skeleton3D) -> void :
	var b: IdleBody = p.idle_ref
	if b == null or not b.radio_on or b.radio_node == null or b.row == null or p._spine.is_empty():
		return
	var hand: int = p._hand[b.row.hand]
	if hand < 0:
		return
	var hx: = skel.get_bone_global_pose(hand)
	var chest_y: float = skel.get_bone_global_pose(p._spine[p._spine.size() - 1]).origin.y
	var up: = smoothstep(chest_y + RADIO_UP.x, chest_y + RADIO_UP.y, hx.origin.y) * clampf(p.idle_w * 3.0, 0.0, 1.0)
	var x: Transform3D = hx * RADIO_IN_HAND[b.row.hand]


	x.basis = x.basis.orthonormalized().scaled(Vector3.ONE * maxf(up, 0.001) / Soldier.MODEL_SCALE)
	p._place(b.radio_node, x)




static func make_radio(s: Soldier) -> Node3D:
	var mesh: = radio_mesh()
	var p: = s._pose
	if mesh == null or p == null or p.rifle_node == null or not is_instance_valid(p.rifle_node):
		return null
	var host: = p.rifle_node.get_parent()
	if host == null:
		return null
	var mi: = MeshInstance3D.new()
	mi.name = "RadioHandset"
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = false



	if glue_on:
		mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


	mi.transform = Transform3D(Basis().scaled(Vector3.ONE * 0.0001), Vector3.ZERO)
	host.add_child(mi)
	return mi


static func radio_mesh() -> Mesh:
	if not _radio_tried:
		_radio_tried = true
		if ResourceLoader.exists(RADIO_MESH):
			_radio_mesh = load(RADIO_MESH) as Mesh
	return _radio_mesh
