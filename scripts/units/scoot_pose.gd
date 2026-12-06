class_name ScootPose
extends RefCounted

const ST: = preload("res://scripts/units/scoot_take.gd")
const FLOOR_LIMBS: = preload("res://scripts/units/floor_limbs.gd")





















static func draw(p: SoldierPose, skel: Skeleton3D) -> void :
	var b = p.scoot_ref
	var lie = p.lie_clip
	if b == null or b.man == null or p._hips < 0:
		return
	if b.turn_on and lie != null:
		turn(p, skel)
	else:
		place(p, skel)

		if p._lie_nat > 0.002 and p.scoot_w < 0.999:
			lie.apply(skel, p.lie_man.global_transform, p.lie_w * (1.0 - p.scoot_w))


	if FLOOR_LIMBS.in_turns or not (b.turn_on and lie != null):
		FLOOR_LIMBS.lift(p, skel, true)
	if lie != null and (b.rifle_on or b.rifle_laid):
		lie.rifle = b.man.global_transform.affine_inverse() * rifle(p, skel, b)
		lie.has_rifle = true
	if p.scoot_keep:
		keep(p, skel)



static func rifle(p: SoldierPose, skel: Skeleton3D, b) -> Transform3D:
	if b.rifle_laid:
		return b.rifle_at
	var left: bool = b.side == "_m"
	var hand: int = -1
	if p._hand.size() > 1:
		hand = p._hand[SoldierPose.LEFT if left else SoldierPose.RIGHT]
	if hand < 0:
		return b.rifle_start
	var hp: = skel.get_bone_global_pose(hand)
	var basis: = (hp.basis.orthonormalized() * Basis(ST.kr_m if left else ST.kr)).orthonormalized()
	var held: = Transform3D(basis, hp.origin - basis * p.grip_r)
	var world: Transform3D = skel.global_transform * held
	if int(b.act) == 1:

		return (b.rifle_start as Transform3D).interpolate_with(world, clampf(p.scoot_w, 0.0, 1.0))


	var lay_from: float = ST.RIFLE_DOWN - b.LAY_S
	var st: float = b.src_time()
	var u: = 0.0
	if st > lay_from:
		u = clampf((st - lay_from) / b.LAY_S, 0.0, 1.0)
		u = u * u * (3.0 - 2.0 * u)
		var flat: Transform3D = b.lay_flat(b.man.get_world_3d().direct_space_state, world)
		world = world.interpolate_with(flat, u)
		if st >= ST.RIFLE_DOWN:
			b.rifle_laid = true
			b.rifle_at = flat
			return flat
	var grip: = 1.0 - u
	p._close_hands(skel, held, 0.0 if left else grip, grip if left else 0.0)
	return world



static func turn(p: SoldierPose, skel: Skeleton3D) -> void :
	var b = p.scoot_ref
	var lie = p.lie_clip
	var n: = skel.get_bone_count()
	if lie.rel.size() != n:
		return
	var to_skel: Transform3D = skel.global_transform.affine_inverse() * b.man.global_transform
	if not b.turn_ready:


		if not lie._worked or not lie._near(to_skel, lie._for):
			lie._work(to_skel, n)
		var m: Transform3D = b.s0 * skel.get_bone_global_pose(p._hips)
		var placed_man: Transform3D = b.placed(m)
		var placed: Transform3D = to_skel * placed_man
		b.t_from.resize(n)
		b.t_axis.resize(n)
		b.t_ang.resize(n)
		for i in n:
			var qa: Quaternion = (lie._local[i] as Transform3D).basis.get_rotation_quaternion()
			var qb: Quaternion = placed.basis.orthonormalized().get_rotation_quaternion() if i == p._hips\
			else skel.get_bone_pose_rotation(i)
			var rel: = (qa.inverse() * qb).normalized()
			if rel.w < 0.0:
				rel = - rel
			var axis: = Vector3(rel.x, rel.y, rel.z)
			b.t_from[i] = qa
			if axis.length_squared() < 1e-10:
				b.t_axis[i] = Vector3.UP
				b.t_ang[i] = 0.0
			else:
				b.t_axis[i] = axis.normalized()
				b.t_ang[i] = 2.0 * acos(clampf(rel.w, -1.0, 1.0))
		b.t_pos_from = (lie.rel[p._hips] as Transform3D).origin
		b.t_pos_to = placed_man.origin
		b.turn_ready = true
	var w: float = p.scoot_w
	for i in n:
		skel.set_bone_pose_rotation(i, b.t_from[i] * Quaternion(b.t_axis[i], b.t_ang[i] * w))
	skel.set_bone_pose_position(p._hips, to_skel * b.t_pos_from.lerp(b.t_pos_to, w))



static func place(p: SoldierPose, skel: Skeleton3D) -> void :
	var b = p.scoot_ref
	var m: Transform3D = b.s0 * skel.get_bone_global_pose(p._hips)
	var x: Transform3D = skel.global_transform.affine_inverse() * b.man.global_transform * b.placed(m)
	x.basis = x.basis.orthonormalized()
	skel.set_bone_global_pose(p._hips, x)




static func keep(p: SoldierPose, skel: Skeleton3D) -> void :
	p.scoot_keep = false
	var b = p.scoot_ref
	var lie = p.lie_clip
	if b == null:
		return
	if lie != null and b.man != null:
		var n: = skel.get_bone_count()
		if lie.rel.size() == n:
			var to_man: Transform3D = b.man.global_transform.affine_inverse() * skel.global_transform
			for i in n:
				lie.rel[i] = to_man * skel.get_bone_global_pose(i)
			lie.forget()
		if b.rifle_on or b.rifle_laid:
			lie.rifle = b.man.global_transform.affine_inverse() * rifle(p, skel, b)
			lie.has_rifle = true
	b.kept = true
