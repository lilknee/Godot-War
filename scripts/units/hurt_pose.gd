class_name HurtPose
extends RefCounted





























static var acts_off: = false




static func turn(p: SoldierPose, skel: Skeleton3D) -> void :
	var b: HurtBody = p.hurt_ref
	var lie = p.lie_clip
	if b == null or lie == null or b.man == null or p._hips < 0:
		return
	var n: = skel.get_bone_count()
	if lie.rel.size() != n:
		return
	var to_skel: Transform3D = skel.global_transform.affine_inverse() * b.man.global_transform
	if not b.turn_ready:


		if not lie._worked or not lie._near(to_skel, lie._for):
			lie._work(to_skel, n)
		var placed: Transform3D = to_skel * b.place * skel.get_bone_global_pose(p._hips)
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
		b.t_pos_to = (b.place * skel.get_bone_global_pose(p._hips)).origin
		for j in mini(2, p._legs.size()):
			var ankle: int = p._legs[j].ankle
			b.t_foot_from[j] = (lie.rel[ankle] as Transform3D).origin
			b.t_foot_to[j] = (b.place * skel.get_bone_global_pose(ankle)).origin
		b.turn_ready = true
	var w: float = p.hurt_w
	for i in n:
		skel.set_bone_pose_rotation(i, b.t_from[i] * Quaternion(b.t_axis[i], b.t_ang[i] * w))
	skel.set_bone_pose_position(p._hips, to_skel * b.t_pos_from.lerp(b.t_pos_to, w))



const GUARD_END: = 0.04


const TUCK: = Vector3(0.08, -0.05, 0.17)
const STEP_UP: = 0.07



static func place(p: SoldierPose, skel: Skeleton3D) -> void :
	var b: HurtBody = p.hurt_ref
	if b == null or p._hips < 0 or b.man == null:
		return
	var x: Transform3D = skel.global_transform.affine_inverse() * b.man.global_transform * b.place\
	* skel.get_bone_global_pose(p._hips)
	x.basis = x.basis.orthonormalized()
	skel.set_bone_global_pose(p._hips, x)










static func limbs(p: SoldierPose, skel: Skeleton3D) -> void :
	var b: HurtBody = p.hurt_ref
	if b == null or not b.turn_ready or p._spine.is_empty() or b.man == null:
		return
	var w: float = p.hurt_w
	var k: = clampf(4.5 * w * (1.0 - w), 0.0, 1.0)
	if k <= 0.002:
		return
	k = k * k * (3.0 - 2.0 * k)
	var g: = skel.global_transform
	var inv: = g.affine_inverse()
	var deck: float = p.ground_y
	var chest_i: int = p._spine[p._spine.size() - 1]
	var chest: = skel.get_bone_global_pose(chest_i)
	var dev: = (chest.basis * skel.get_bone_global_rest(chest_i).basis.inverse()).orthonormalized()
	for i in 2:
		if p._arm_up[i] < 0 or p._arm_lo[i] < 0 or p._hand[i] < 0:
			continue
		var side: = 1.0 if i == SoldierPose.LEFT else -1.0
		var wrist: = skel.get_bone_global_pose(p._hand[i]).origin
		var tuck: Vector3 = chest.origin + dev * Vector3(TUCK.x * side, TUCK.y, TUCK.z)
		var tw: Vector3 = g * wrist.lerp(tuck, k)
		tw.y = maxf(tw.y, lerpf(tw.y, deck + GUARD_END, k))

		var pole: Vector3 = skel.get_bone_global_pose(p._arm_lo[i]).origin - skel.get_bone_global_pose(p._arm_up[i]).origin
		p._solve_arm_to(skel, i, inv * tw, pole, 1.0)
	var man_g: = b.man.global_transform
	for i in mini(2, p._legs.size()):
		var leg: Dictionary = p._legs[i]
		var ankle: = skel.get_bone_global_pose(leg.ankle).origin
		var aw: Vector3 = g * ankle
		var over: Vector3 = man_g * b.t_foot_from[i].lerp(b.t_foot_to[i], w)
		over.y = deck + SoldierPose.ANKLE_MARGIN + STEP_UP * sin(PI * w)
		var tw: Vector3 = aw.lerp(over, k)
		tw.y = maxf(tw.y, lerpf(tw.y, deck + GUARD_END, k))

		var hip: = skel.get_bone_global_pose(leg.hip).origin
		var knee: = skel.get_bone_global_pose(leg.knee).origin
		var pole: Vector3 = (knee - hip).normalized().lerp((inv.basis * Vector3.UP).normalized(), k * 0.75)
		if pole.length_squared() < 1e-06:
			pole = inv.basis * Vector3.UP
		p._solve_leg(skel, leg, inv * tw, pole.normalized())







static func capture(p: SoldierPose, skel: Skeleton3D) -> void :
	var b: HurtBody = p.hurt_ref
	if b == null or b.man == null or b.made == null:
		return
	if p._snap_w > 0.002 or p._snap_want:
		return
	var n: = skel.get_bone_count()
	b.capture_due = false
	if b.made.rel.size() != n:
		return
	var to_man: Transform3D = b.man.global_transform.affine_inverse() * skel.global_transform
	for i in n:
		b.made.rel[i] = to_man * skel.get_bone_global_pose(i)


	var rifle: = p.rifle_node
	if rifle != null and is_instance_valid(rifle) and rifle.visible:
		b.made.rifle = b.man.global_transform.affine_inverse() * rifle.global_transform
		b.made.has_rifle = true
	b.made_at = b.man.global_position
	b.made_ready = true


static func keep(p: SoldierPose, skel: Skeleton3D) -> void :
	p.hurt_keep = false
	var b: HurtBody = p.hurt_ref
	var lie = p.lie_clip
	if b == null or lie == null or b.man == null:
		return
	var n: = skel.get_bone_count()
	if lie.rel.size() != n:
		b.kept = true
		return
	var to_man: Transform3D = b.man.global_transform.affine_inverse() * skel.global_transform
	for i in n:
		lie.rel[i] = to_man * skel.get_bone_global_pose(i)
	lie.forget()
	b.kept = true
