class_name CrouchPose
extends RefCounted
















const CT: = preload("res://scripts/units/crouch_take.gd")
const AIM_MAX: = deg_to_rad(28.0)


static func quiet(p: SoldierPose) -> void :
	var k: = 1.0 - clampf(float(p.get(&"crouch_w")), 0.0, 1.0)
	p.crouch *= k
	p.kneel *= k
	p.gait *= k
	p.aim_blend *= k
	p.blind *= k
	p.brace *= k
	p.defence *= k
	p.idle_w *= k
	p.motion_pitch *= k
	p.motion_bank *= k
	p.turn_lead *= k





static func warp(p: SoldierPose, skel: Skeleton3D) -> void :
	var b = p.body
	if b == null or p._hips < 0:
		return
	var cb = b.get(&"crouch_body")
	if cb == null:
		return
	var a: = float(cb.warp) * clampf(float(p.get(&"crouch_w")), 0.0, 1.0)
	if absf(a) < 0.002:
		return
	var gp: = skel.get_bone_global_pose(p._hips)
	skel.set_bone_global_pose(p._hips, Transform3D(Basis(Vector3.UP, a), Vector3.ZERO) * gp)



static func rifle(p: SoldierPose, skel: Skeleton3D) -> Transform3D:
	return CT.off_hand(skel.get_bone_global_pose(p._hand[SoldierPose.RIGHT]), p.grip_r)


static func arms(p: SoldierPose, skel: Skeleton3D, rifle: Transform3D, right_w: float, left_w: float) -> void :
	var w: = clampf(float(p.get(&"crouch_w")), 0.0, 1.0)
	var on: = clampf(float(p.get(&"crouch_lh")), 0.0, 1.0)
	var aw: = w * on * left_w
	var side: = SoldierPose.LEFT
	if aw > 0.002 and p._arm_up.size() > side and p._arm_up[side] >= 0 and p._arm_lo[side] >= 0:
		var target: = CT.left_target(rifle, p.grip_l, skel.get_bone_global_pose(p._hand[side]).origin)
		var sh: = skel.get_bone_global_pose(p._arm_up[side]).origin
		var el: = skel.get_bone_global_pose(p._arm_lo[side]).origin
		p._solve_arm_to(skel, side, target, el - (sh + target) * 0.5, aw)
	p._close_hands(skel, rifle, right_w * w, left_w * w * on)




static func aim(p: SoldierPose, skel: Skeleton3D) -> void :
	var aw: = clampf(float(p.get(&"crouch_aim")), 0.0, 1.0)
	if aw <= 0.002 or p._spine.is_empty() or p.aim_target == Vector3.ZERO or p._hand.size() <= SoldierPose.RIGHT\
	or p._hand[SoldierPose.RIGHT] < 0:
		return
	var x: = rifle(p, skel)
	var bore: = x.basis.z.normalized()
	var muzzle: Vector3 = x * p.muzzle_local
	var mark: = skel.global_transform.affine_inverse() * p.aim_target
	var want: Vector3 = mark - muzzle
	if want.length_squared() < 0.25:
		return
	want = want.normalized()
	var axis: = bore.cross(want)
	var s: = axis.length()
	if s < 1e-05:
		return
	var angle: = minf(atan2(s, bore.dot(want)), AIM_MAX) * aw
	axis /= s
	var share: = Quaternion(axis, angle / float(p._spine.size()))
	for bone: int in p._spine:
		var gp: = skel.get_bone_global_pose(bone)
		gp.basis = Basis(share) * gp.basis
		skel.set_bone_global_pose(bone, gp)
