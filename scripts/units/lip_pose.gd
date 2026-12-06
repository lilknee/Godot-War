class_name LipPose
extends RefCounted























const LT: = preload("res://scripts/units/lip_take.gd")




const AIM_MAX: = deg_to_rad(28.0)


static func quiet(p: SoldierPose) -> void :
	var k: = 1.0 - clampf(p.lip_take_w, 0.0, 1.0)
	p.crouch *= k
	p.kneel *= k
	p.aim_blend *= k
	p.blind *= k
	p.brace *= k
	p.defence *= k
	p.idle_w *= k
	p.motion_pitch *= k
	p.motion_bank *= k
	p.turn_lead *= k



static func body(p: SoldierPose, skel: Skeleton3D) -> void :
	var d: Vector3 = p.lip_draw * clampf(p.lip_take_w, 0.0, 1.0)
	if d.length_squared() < 1e-08 or p._hips < 0:
		return
	var hp: = skel.get_bone_global_pose(p._hips)
	hp.origin += d
	skel.set_bone_global_pose(p._hips, hp)




static func rifle(p: SoldierPose, skel: Skeleton3D) -> Transform3D:
	var hp: = skel.get_bone_global_pose(p._hand[SoldierPose.RIGHT])
	var b: = (hp.basis.orthonormalized() * Basis(LT.kr)).orthonormalized()
	return Transform3D(b, hp.origin - b * p.grip_r)




static func arms(p: SoldierPose, skel: Skeleton3D, rifle: Transform3D, right_w: float, left_w: float) -> void :
	var w: = clampf(p.lip_take_w, 0.0, 1.0)
	for side: int in [SoldierPose.RIGHT, SoldierPose.LEFT]:
		var aw: = (right_w if side == SoldierPose.RIGHT else left_w) * w
		if aw <= 0.002 or p._arm_up.size() <= side or p._arm_up[side] < 0 or p._arm_lo[side] < 0:
			continue
		var target: Vector3 = rifle * (p.grip_r if side == SoldierPose.RIGHT else p.grip_l)
		var sh: = skel.get_bone_global_pose(p._arm_up[side]).origin
		var el: = skel.get_bone_global_pose(p._arm_lo[side]).origin
		p._solve_arm_to(skel, side, target, el - (sh + target) * 0.5, aw)
	p._close_hands(skel, rifle, right_w * w, left_w * w)





static func aim(p: SoldierPose, skel: Skeleton3D) -> void :
	var aw: = clampf(p.lip_take_aim, 0.0, 1.0)
	if aw <= 0.002 or p._spine.is_empty() or p.aim_target == Vector3.ZERO or p._hand.size() <= SoldierPose.RIGHT\
	or p._hand[SoldierPose.RIGHT] < 0:
		return
	var x: = rifle(p, skel)
	var bore: = x.basis.z.normalized()
	var muzzle: Vector3 = x * p.muzzle_local
	var want: Vector3 = p.lip_aim_local - muzzle
	if want.length_squared() < 0.25:
		return
	want = want.normalized()
	var axis: = bore.cross(want)
	var s: = axis.length()
	if s < 1e-05:
		return
	var angle: = minf(atan2(s, bore.dot(want)), AIM_MAX) * aw
	axis /= s
	var n: = p._spine.size()
	var share: = Quaternion(axis, angle / float(n))
	for bone: int in p._spine:
		var gp: = skel.get_bone_global_pose(bone)
		gp.basis = Basis(share) * gp.basis
		skel.set_bone_global_pose(bone, gp)
