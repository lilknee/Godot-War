class_name CqbPose
extends RefCounted
























const CT: = preload("res://scripts/units/cqb_take.gd")
const SLIDE_BACK: = 0.16
const SLIDE_FWD: = 0.05

const M4_TO_OURS: = Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))




class Span extends RefCounted:
	var on: = false
	var rel: = Basis.IDENTITY
	var grip: = Vector3.ZERO

	var yaw: = 0.0





static func off_hand(hand: Transform3D, kq: Quaternion, grip_r: Vector3) -> Transform3D:
	var b: = (hand.basis.orthonormalized() * Basis(kq) * M4_TO_OURS).orthonormalized()
	return Transform3D(b, hand.origin - b * grip_r)




static func handed(by_right: Transform3D, chest: Basis, lh: Vector3, lw: float, sp: Span) -> Transform3D:
	if lw <= 0.002:
		sp.on = false
		return by_right
	if not sp.on:
		sp.on = true
		sp.rel = chest.inverse() * by_right.basis
		sp.grip = by_right.affine_inverse() * lh
	var lb: = (chest * sp.rel).orthonormalized()
	var by_left: = Transform3D(lb, lh - lb * sp.grip)
	var q: = by_right.basis.get_rotation_quaternion().slerp(by_left.basis.get_rotation_quaternion(), lw)
	return Transform3D(Basis(q), by_right.origin.lerp(by_left.origin, lw))




static func left_target(rifle: Transform3D, grip_l: Vector3, wrist: Vector3) -> Vector3:
	var target: Vector3 = rifle * grip_l
	var bore: = rifle.basis.z.normalized()
	return target + bore * clampf((wrist - target).dot(bore), - SLIDE_BACK, SLIDE_FWD)






static func quiet(p: SoldierPose) -> void :
	var k: = 1.0 - clampf(p.cqb_w, 0.0, 1.0)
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



	p.drag *= k
	p.rescue_take *= k


static func body(p: SoldierPose, skel: Skeleton3D) -> void :
	if p._hips < 0 or p.cqb_target == Vector3.INF:
		return
	var at: = skel.global_transform.affine_inverse() * p.cqb_target

	var k: = clampf(p.cqb_w, 0.0, 1.0)
	var hp: = skel.get_bone_global_pose(p._hips)
	hp.origin.x = lerpf(hp.origin.x, at.x, k)
	hp.origin.z = lerpf(hp.origin.z, at.z, k)


	var sp = p.cqb_span
	if sp != null and absf(float(sp.yaw)) > 0.0001:
		hp.basis = Basis(Vector3.UP, - float(sp.yaw)) * hp.basis
	skel.set_bone_global_pose(p._hips, hp)



static func rifle(p: SoldierPose, skel: Skeleton3D) -> Transform3D:
	var r: = p.cqb_row as CT.Row
	var kq: Quaternion = r.kq if r != null else Quaternion.IDENTITY
	var by_right: = off_hand(skel.get_bone_global_pose(p._hand[SoldierPose.RIGHT]), kq, p.grip_r)
	if p.cqb_span == null:
		p.cqb_span = Span.new()
	var sp: = p.cqb_span as Span
	var lw: float = r.left_hand(p.cqb_t) if r != null else 0.0
	if lw <= 0.002:
		sp.on = false
		return by_right
	if p.cqb_chest == -2:
		p.cqb_chest = skel.find_bone("UpperChest")
	if p.cqb_chest < 0 or p._hand.size() <= SoldierPose.LEFT or p._hand[SoldierPose.LEFT] < 0:
		return by_right
	var chest: = skel.get_bone_global_pose(p.cqb_chest).basis.orthonormalized()
	var lh: = skel.get_bone_global_pose(p._hand[SoldierPose.LEFT]).origin
	return handed(by_right, chest, lh, lw, sp)



static func arms(p: SoldierPose, skel: Skeleton3D, rifle: Transform3D, right_w: float, left_w: float) -> void :
	var r: = p.cqb_row as CT.Row
	var w: = p.cqb_w
	var on: float = r.hand_on(p.cqb_t) if r != null else 1.0
	var lw: float = r.left_hand(p.cqb_t) if r != null else 0.0
	var aw: = w * on * (1.0 - lw) * left_w
	var side: = SoldierPose.LEFT
	if aw > 0.002 and p._arm_up.size() > side and p._arm_up[side] >= 0 and p._arm_lo[side] >= 0:
		var target: = left_target(rifle, p.grip_l, skel.get_bone_global_pose(p._hand[side]).origin)
		var sh: = skel.get_bone_global_pose(p._arm_up[side]).origin
		var el: = skel.get_bone_global_pose(p._arm_lo[side]).origin
		p._solve_arm_to(skel, side, target, el - (sh + target) * 0.5, aw)
	p._close_hands(skel, rifle, right_w * w * (1.0 - lw), left_w * w * maxf(on * (1.0 - lw), lw))
