class_name SnapTurn
extends RefCounted




















static var enabled: = not UserArgs.args.has("--nosnapturn")




const RATE: = 2.356


const TIE: = 2.618

const MIN_LAT: = 0.03










static var whip_on: = not UserArgs.args.has("--oldgunwhip")
const WHIP_FROM: = 0.61
const WHIP_TO: = 1.31




static func _heading(a: Vector3, b: Vector3) -> float:
	return atan2(a.x - b.x, a.z - b.z)


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()





static func begin(p: SoldierPose, skel: Skeleton3D, root_inv: Transform3D, g: Transform3D) -> void :
	p._snap_turn_ok = false
	p._snap_turn_d = 0.0
	var n: = skel.get_bone_count()
	var hips: = p._hips
	if hips < 0 or hips >= n or p._snap_world.size() != n:
		return

	var up: = (g.basis.inverse() * Vector3.UP).normalized()
	if up.y < 0.98:
		return
	if p._snap_turn_a < 0:
		p._snap_turn_a = skel.find_bone("LeftUpperLeg")
		p._snap_turn_b = skel.find_bone("RightUpperLeg")
	var a: = p._snap_turn_a
	var b: = p._snap_turn_b
	if a < 0 or b < 0:
		return
	var ca: Vector3 = root_inv * p._snap_world[a].origin
	var cb: Vector3 = root_inv * p._snap_world[b].origin
	var la: = skel.get_bone_global_pose(a).origin
	var lb: = skel.get_bone_global_pose(b).origin
	if _flat(ca, cb) < MIN_LAT or _flat(la, lb) < MIN_LAT:
		return
	p._snap_turn_hc = _heading(ca, cb)
	var d: = wrapf(_heading(la, lb) - p._snap_turn_hc, - PI, PI)

	var sh: = 0.0
	if p._arm_up.size() > 1 and p._arm_up[0] >= 0 and p._arm_up[1] >= 0:
		var sa: Vector3 = root_inv * p._snap_world[p._arm_up[0]].origin
		var sb: Vector3 = root_inv * p._snap_world[p._arm_up[1]].origin
		var ta: = skel.get_bone_global_pose(p._arm_up[0]).origin
		var tb: = skel.get_bone_global_pose(p._arm_up[1]).origin
		if _flat(sa, sb) >= MIN_LAT and _flat(ta, tb) >= MIN_LAT:
			sh = wrapf(_heading(ta, tb) - _heading(sa, sb), - PI, PI)
	var way: = signf(float(p._snap_turn))
	if absf(d) > TIE and signf(d) != way:
		d += TAU * way
	p._snap_turn_d = d

	p._snap_turn_ch = root_inv * p._snap_world[hips]
	var hp: = skel.get_bone_parent(hips)
	p._snap_turn_cp_inv = (root_inv * p._snap_world[hp]).affine_inverse() if hp >= 0 else Transform3D.IDENTITY
	p._snap_turn_ok = true
	p._snap_len = maxf(p._snap_len, maxf(absf(d), absf(sh)) / RATE)





static func blend(p: SoldierPose, skel: Skeleton3D, w: float, g: Transform3D) -> void :
	var n: = skel.get_bone_count()
	var hips: = p._hips
	var d: = p._snap_turn_d
	if p._snap_turn_ok:
		var la: = skel.get_bone_global_pose(p._snap_turn_a).origin
		var lb: = skel.get_bone_global_pose(p._snap_turn_b).origin
		if _flat(la, lb) >= MIN_LAT:
			var raw: = wrapf(_heading(la, lb) - p._snap_turn_hc, - PI, PI)
			d += wrapf(raw - d, - PI, PI)
			p._snap_turn_d = d

	var hand: = p._hand[SoldierPose.RIGHT] if p._hand.size() > SoldierPose.RIGHT else -1
	var carry: = p._snap_rifle and p.rifle_node != null and hand >= 0 and hand < p._snap_world.size()
	var rel_live: = Transform3D.IDENTITY
	var rel_copy: = Transform3D.IDENTITY

	var chest: int = p._spine[p._spine.size() - 1] if not p._spine.is_empty() else -1
	var by_chest: = 0.0
	var relc_live: = Transform3D.IDENTITY
	var relc_copy: = Transform3D.IDENTITY
	if carry:
		rel_live = (g * skel.get_bone_global_pose(hand)).affine_inverse() * p.rifle_node.global_transform
		rel_copy = p._snap_world[hand].affine_inverse() * p._snap_rifle_w
		if whip_on and chest >= 0 and chest < p._snap_world.size():
			var off: = rel_live.basis.orthonormalized().get_rotation_quaternion().angle_to(
				rel_copy.basis.orthonormalized().get_rotation_quaternion())
			by_chest = smoothstep(WHIP_FROM, WHIP_TO, off)
			if by_chest > 0.001:
				relc_live = (g * skel.get_bone_global_pose(chest)).affine_inverse() * p.rifle_node.global_transform
				relc_copy = p._snap_world[chest].affine_inverse() * p._snap_rifle_w

	for b in n:
		var c: Transform3D = p._snap_loc[b]
		if b == hips and p._snap_turn_ok:
			var ch: = p._snap_turn_ch
			c = p._snap_turn_cp_inv * Transform3D(Basis(Vector3.UP, d) * ch.basis, ch.origin)
		skel.set_bone_pose(b, skel.get_bone_pose(b).interpolate_with(c, w))

	if p._snap_turn_ok and hips >= 0:
		var hp: = skel.get_bone_global_pose(hips)
		skel.set_bone_global_pose(hips, Transform3D(Basis(Vector3.UP, - d * w) * hp.basis, hp.origin))
	if carry:
		var out: = g * skel.get_bone_global_pose(hand) * rel_live.interpolate_with(rel_copy, w)
		if by_chest > 0.001:
			out = out.interpolate_with(g * skel.get_bone_global_pose(chest) * relc_live.interpolate_with(relc_copy, w), 
				by_chest)
		p.rifle_node.global_transform = out
