class_name RunCoverPose
extends RefCounted

















const RT: = preload("res://scripts/units/run_cover_take.gd")




static func body(p: SoldierPose, skel: Skeleton3D) -> void :
	if p._hips < 0 or p.run_cover_target == Vector3.INF:
		return
	var at: = skel.global_transform.affine_inverse() * p.run_cover_target
	var k: = smoothstep(0.0, 0.6, p.run_cover_w)
	var hp: = skel.get_bone_global_pose(p._hips)
	hp.origin.x = lerpf(hp.origin.x, at.x, k)
	hp.origin.z = lerpf(hp.origin.z, at.z, k)
	skel.set_bone_global_pose(p._hips, hp)




static func rifle(p: SoldierPose, skel: Skeleton3D) -> Transform3D:
	var hp: = skel.get_bone_global_pose(p._hand[SoldierPose.RIGHT])
	var b: = (hp.basis.orthonormalized() * Basis(RT.kr)).orthonormalized()
	return Transform3D(b, hp.origin - b * p.grip_r)




static func arms(p: SoldierPose, skel: Skeleton3D, rifle: Transform3D, right_w: float, left_w: float) -> void :
	var w: = p.run_cover_w
	for side: int in [SoldierPose.RIGHT, SoldierPose.LEFT]:
		var aw: = (right_w if side == SoldierPose.RIGHT else left_w) * w
		if aw <= 0.002 or p._arm_up.size() <= side or p._arm_up[side] < 0 or p._arm_lo[side] < 0:
			continue
		var target: Vector3 = rifle * (p.grip_r if side == SoldierPose.RIGHT else p.grip_l)
		var sh: = skel.get_bone_global_pose(p._arm_up[side]).origin
		var el: = skel.get_bone_global_pose(p._arm_lo[side]).origin
		p._solve_arm_to(skel, side, target, el - (sh + target) * 0.5, aw)
	p._close_hands(skel, rifle, right_w * w, left_w * w)
