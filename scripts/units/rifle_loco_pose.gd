class_name RifleLocoPose
extends RefCounted















const RLT: = preload("res://scripts/units/rifle_loco_take.gd")
const AIM_MAX: = deg_to_rad(25.0)

const LOCK_OUT: = 0.12




const LOCK_REACH: = 0.3
const STEP_IDLE: = 0.1
const STEP_T: = 0.25
const STEP_LIFT: = 0.06



const LOCK_SETTLE: = 0.1







static func lock_feet(p: SoldierPose, skel: Skeleton3D, delta: float) -> void :
	if p._legs.size() < 2:
		return

	var rl = p.get(&"rl_body")
	if rl == null:
		return
	var w: = clampf(float(p.get(&"rl_w")), 0.0, 1.0)
	var g: = skel.global_transform
	var gi: = g.affine_inverse()

	if float(p.get(&"_snap_w")) > 0.01:
		rl.lock_at = [Vector3.INF, Vector3.INF]
		rl.lock_w = [0.0, 0.0]
		rl.step_t = [-1.0, -1.0]
		return
	var idle: bool = int(rl.ph) == 0 and float(rl.get(&"_mv")) < 0.05

	var settle: bool = idle and rl.man._planar_velocity.length() < 0.05
	var limit: = STEP_IDLE if idle else LOCK_REACH
	for i in 2:
		var leg: Dictionary = p._legs[i]
		var ankle: = skel.get_bone_global_pose(leg.ankle)
		var rot: = ankle.basis

		if float(rl.step_t[i]) >= 0.0:
			rl.step_t[i] = float(rl.step_t[i]) + delta
			var s: = clampf(float(rl.step_t[i]) / STEP_T, 0.0, 1.0)
			var e: = s * s * (3.0 - 2.0 * s)
			var from: Vector3 = gi * (rl.step_from[i] as Vector3)
			var pt: = from.lerp(ankle.origin, e) + Vector3.UP * (STEP_LIFT * sin(PI * s))
			if s >= 1.0:
				rl.step_t[i] = -1.0
				rl.lock_at[i] = Vector3.INF
				rl.lock_w[i] = 0.0
			_leg_to(p, skel, leg, ankle.origin.lerp(pt, w), rot)
			rl.stats_steps_frames += 1
			continue
		var down: bool = w > 0.5 and rl.planted(i)
		if down:
			if rl.lock_at[i] == Vector3.INF:
				rl.lock_at[i] = g * ankle.origin
				rl.lock_w[i] = 1.0
		else:
			rl.lock_w[i] = maxf(0.0, float(rl.lock_w[i]) - delta / LOCK_OUT)
			if float(rl.lock_w[i]) <= 0.0:
				rl.lock_at[i] = Vector3.INF
		if rl.lock_at[i] == Vector3.INF or float(rl.lock_w[i]) <= 0.0:
			continue
		var held: Vector3 = gi * (rl.lock_at[i] as Vector3)
		var off: = held.distance_to(ankle.origin)
		if settle and off <= STEP_IDLE:
			var to_anim: = ankle.origin - held
			var ease: = LOCK_SETTLE * delta
			held = ankle.origin if off <= ease else held + to_anim.normalized() * ease
			rl.lock_at[i] = g * held
		elif off > limit and float(rl.step_t[1 - i]) < 0.0:

			rl.step_from[i] = rl.lock_at[i]
			rl.step_t[i] = 0.0
			rl.stats_steps += 1
		if preload("res://scripts/units/rifle_loco_body.gd").debug_on and Engine.get_process_frames() % 15 == 0:
			print("[rllock] %s boot %d down %s w %.2f held-ankle %.3f (skel)" % [rl.man.name, i, str(down), 
				float(rl.lock_w[i]), off])
		var k: float = float(rl.lock_w[i]) * w
		_leg_to(p, skel, leg, ankle.origin.lerp(held, k * k * (3.0 - 2.0 * k)), rot)




static func _leg_to(p: SoldierPose, skel: Skeleton3D, leg: Dictionary, at: Vector3, rot: Basis) -> void :
	if at.distance_squared_to(skel.get_bone_global_pose(leg.ankle).origin) < 1e-08:
		return
	p._solve_leg(skel, leg, at)
	var now: = skel.get_bone_global_pose(leg.ankle)
	now.basis = rot
	skel.set_bone_global_pose(leg.ankle, now)


static func quiet(p: SoldierPose) -> void :
	var k: = 1.0 - clampf(float(p.get(&"rl_w")), 0.0, 1.0)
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



static func rifle(p: SoldierPose, skel: Skeleton3D) -> Transform3D:
	return RLT.off_hand(skel.get_bone_global_pose(p._hand[SoldierPose.RIGHT]), p.grip_r)


static func arms(p: SoldierPose, skel: Skeleton3D, rifle_x: Transform3D, right_w: float, left_w: float) -> void :
	var w: = clampf(float(p.get(&"rl_w")), 0.0, 1.0)
	var on: = clampf(float(p.get(&"rl_lh")), 0.0, 1.0)
	var aw: = w * on * left_w
	var side: = SoldierPose.LEFT
	if aw > 0.002 and p._arm_up.size() > side and p._arm_up[side] >= 0 and p._arm_lo[side] >= 0:
		var target: = RLT.left_target(rifle_x, p.grip_l, skel.get_bone_global_pose(p._hand[side]).origin)
		var sh: = skel.get_bone_global_pose(p._arm_up[side]).origin
		var el: = skel.get_bone_global_pose(p._arm_lo[side]).origin
		p._solve_arm_to(skel, side, target, el - (sh + target) * 0.5, aw)
	p._close_hands(skel, rifle_x, right_w * w, left_w * w * on)




static func aim(p: SoldierPose, skel: Skeleton3D) -> void :
	var aw: = clampf(float(p.get(&"rl_aim")), 0.0, 1.0)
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
