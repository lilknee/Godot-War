class_name BlindPose
extends RefCounted


















const BT: = preload("res://scripts/units/blind_take.gd")




static func chest(p: SoldierPose, skel: Skeleton3D) -> void :
	var w: = p.blind_take_w * p.blind_take_up
	var b: RefCounted = p.blind_ref
	if w <= 0.002 or b == null or p._spine.size() < 2:
		return
	var n: = p._spine.size()
	var top: int = p._spine[n - 1]
	var cur: = skel.get_bone_global_pose(top).basis.orthonormalized().get_rotation_quaternion()
	var want: Quaternion = b.chest_q
	var fix: = (want * cur.inverse()).normalized()
	if fix.w < 0.0:
		fix = - fix
	if w < 0.998:
		fix = Quaternion.IDENTITY.slerp(fix, w)
	var share: = Quaternion.IDENTITY.slerp(fix, 1.0 / float(n))
	for bone: int in p._spine:
		var gp: = skel.get_bone_global_pose(bone)
		gp.basis = Basis(share) * gp.basis
		skel.set_bone_global_pose(bone, gp)
	var cp: Vector3 = b.chest_p
	p.blind_lift = skel.get_bone_global_pose(top).origin - cp
	p.blind_lift_frame = Engine.get_process_frames()



















static var side_take_on: = not UserArgs.args.has("--oldsidetake")

const SIDE_LEAN: = deg_to_rad(0.0)

const SIDE_HEAD: = 0.75



static func side_w(p: SoldierPose) -> float:
	if not side_take_on:
		return 0.0
	return smoothstep(SoldierPose.SIDE_BLIND_LEAN * 0.33, SoldierPose.SIDE_BLIND_LEAN, absf(p.lean)) * signf(p.lean)


static func side(p: SoldierPose, skel: Skeleton3D) -> void :
	if SIDE_LEAN <= 0.001:
		return
	var w: = side_w(p) * p.blind_take_w
	var n: = p._spine.size()
	if absf(w) <= 0.002 or n < 2:
		return

	var share: = Basis(SoldierPose.FWD, SIDE_LEAN * w / float(n))
	for bone: int in p._spine:
		var gp: = skel.get_bone_global_pose(bone)
		gp.basis = share * gp.basis
		skel.set_bone_global_pose(bone, gp)

	if p._neck >= 0:
		var gn: = skel.get_bone_global_pose(p._neck)
		gn.basis = Basis(SoldierPose.FWD, - SIDE_LEAN * w * SIDE_HEAD) * gn.basis
		skel.set_bone_global_pose(p._neck, gn)



static func mirrored(p: SoldierPose) -> bool:
	var ref: RefCounted = p.blind_ref
	return ref != null and bool(ref.mirror)



static func flip(b: Basis) -> Basis:
	return Basis(Vector3(b.x.x, - b.x.y, - b.x.z), Vector3( - b.y.x, b.y.y, b.y.z), Vector3( - b.z.x, b.z.y, b.z.z))


static func flip_q(q: Quaternion) -> Quaternion:
	return Quaternion(q.x, - q.y, - q.z, q.w)









const RECOIL_MOST: = 0.38











static var level_on: = not UserArgs.args.has("--oldblindtip")
const LEVEL_KNEE: = deg_to_rad(-2.0)
const LEVEL_KEEP: = 0.25


static func level(b: Basis, floor: = 0.0) -> Basis:
	if not level_on:
		return b
	var z: = b.z.normalized()
	var pitch: = asin(clampf(z.y, -1.0, 1.0))
	var knee: = minf(floor, 0.0) + LEVEL_KNEE
	if pitch >= knee:
		return b
	var axis: = Vector3.UP.cross(z)
	if axis.length_squared() < 1e-06:
		return b
	var up_by: = (knee + (pitch - knee) * LEVEL_KEEP) - pitch
	return (Basis(axis.normalized(), - up_by) * b).orthonormalized()




static func rifle(p: SoldierPose, skel: Skeleton3D) -> Transform3D:

	var m: = mirrored(p)
	var hp: = skel.get_bone_global_pose(p._hand[SoldierPose.LEFT if m else SoldierPose.RIGHT])
	var b: = (hp.basis.orthonormalized() * Basis(flip_q(BT.kr) if m else BT.kr)).orthonormalized()
	var ref: RefCounted = p.blind_ref
	b = level(b, float(ref.floor_now) if ref != null else 0.0)
	var g: Vector3 = p.grip_r
	if m:
		g.x = - g.x
	return Transform3D(b, hp.origin - b * g)







static func arms(p: SoldierPose, skel: Skeleton3D, rifle: Transform3D, right_w: float, left_w: float) -> void :
	var w: = p.blind_take_w

	var m: = mirrored(p)
	for side: int in [SoldierPose.RIGHT, SoldierPose.LEFT]:
		var aw: = (right_w if side == SoldierPose.RIGHT else left_w) * w
		if aw <= 0.002 or p._arm_up.size() <= side or p._arm_up[side] < 0 or p._arm_lo[side] < 0:
			continue
		var g: Vector3 = p.grip_r if (side == SoldierPose.RIGHT) != m else p.grip_l
		if m:
			g.x = - g.x
		var target: Vector3 = rifle * g
		var sh: = skel.get_bone_global_pose(p._arm_up[side]).origin
		var el: = skel.get_bone_global_pose(p._arm_lo[side]).origin
		p._solve_arm_to(skel, side, target, el - (sh + target) * 0.5, aw)
	if m:
		_close_mirrored(p, skel, rifle, right_w * w, left_w * w)
	else:
		p._close_hands(skel, rifle, right_w * w, left_w * w)




static func _close_mirrored(p: SoldierPose, skel: Skeleton3D, rifle: Transform3D, right_w: float, left_w: float) -> void :
	if not p.fist_on or p.exact_grips or p._hand.size() <= SoldierPose.RIGHT or p._hand[SoldierPose.RIGHT] < 0\
	or p._hand[SoldierPose.LEFT] < 0:
		return
	for side: int in [SoldierPose.RIGHT, SoldierPose.LEFT]:
		var w: = right_w if side == SoldierPose.RIGHT else left_w
		if w <= 0.002:
			continue
		var turn: Basis = p.grip_l_turn if side == SoldierPose.RIGHT else p.grip_r_turn
		var want: = rifle.basis * (flip(turn) * skel.get_bone_global_rest(p._hand[side]).basis).orthonormalized()
		var hp: = skel.get_bone_global_pose(p._hand[side])
		hp.basis = want if w >= 0.998 else hp.basis.orthonormalized().slerp(want, w)
		skel.set_bone_global_pose(p._hand[side], hp)
