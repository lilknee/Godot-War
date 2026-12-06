class_name TrenchClimbPose
extends RefCounted















const TAKE: = preload("res://scripts/units/trench_climb_take.gd")

const PLANT_MAX: = 0.25


static func body(p: SoldierPose, skel: Skeleton3D, w: float) -> void :
	var a: Animation = TAKE.clip()
	if a == null or w <= 0.002 or not p.trench_crest.is_finite():
		return
	if p._climb_for != a:
		_map(p, skel, a)
	var t: = p.climb_take_t


	var tree_lo: = INF
	for fb in p._climb_feet:
		tree_lo = minf(tree_lo, skel.get_bone_global_pose(fb).origin.y)
	var rot: = p._climb_rot
	var i: = 0
	while i < rot.size():
		var b: = rot[i + 1]
		var q: = a.rotation_track_interpolate(rot[i], t).normalized()
		skel.set_bone_pose_rotation(b, skel.get_bone_pose_rotation(b).slerp(q, w))
		i += 2
	var hb: = p._climb_hips
	if hb >= 0:
		var inv: = skel.global_transform.affine_inverse()
		var s: = Soldier.MODEL_SCALE
		var crest_s: = inv * p.trench_crest
		var h: = TAKE.hips_at(t)
		var g: = TAKE.grip
		var y_world: = h.y * s + TAKE.lift(p.trench_crest.y, p.climb_ground, t)

		var ys: = (inv * Vector3(p.trench_crest.x, y_world, p.trench_crest.z)).y - (TAKE.leg_len - p._climb_leg\
		if TAKE.leg_len > 0.0 and p._climb_leg > 0.0 else 0.0)
		var target: = Vector3(crest_s.x + (h.x - g.x), ys, crest_s.z + TAKE.WRIST_PAST / s + (h.z - g.z))
		var par: = skel.get_bone_parent(hb)
		if par >= 0:
			target = skel.get_bone_global_pose(par).affine_inverse() * target
		skel.set_bone_pose_position(hb, skel.get_bone_pose_position(hb).lerp(target, w))







		var sw: = TAKE.shift_w(t)
		if sw > 0.002 and tree_lo < INF:
			var lo: = INF
			for fb in p._climb_plant:
				lo = minf(lo, skel.get_bone_global_pose(fb).origin.y)
			var hover: = clampf(lo - tree_lo, - PLANT_MAX, PLANT_MAX) if lo < INF else 0.0
			var gp: = skel.get_bone_global_pose(hb)
			gp.origin.y -= hover * sw * w
			skel.set_bone_global_pose(hb, gp)
	p.climb_solves += 1





static func arms(p: SoldierPose, skel: Skeleton3D, w: float) -> void :
	var t: = p.climb_take_t
	var gw: = TAKE.grip_w(t) * w
	if gw <= 0.002 or not p.trench_crest.is_finite():
		return
	var inv: = skel.global_transform.affine_inverse()
	var s: = Soldier.MODEL_SCALE
	var crest_s: = inv * p.trench_crest
	var top_s: = (inv * (p.trench_crest + Vector3.UP * TAKE.WRIST_OVER)).y
	var g: = TAKE.grip
	for side in 2:
		var arm: = SoldierPose.LEFT if side == 0 else SoldierPose.RIGHT
		if arm >= p._arm_up.size() or p._arm_up[arm] < 0 or p._arm_lo[arm] < 0:
			continue
		var wt: = TAKE.wrist_at(side, t)
		var target: = Vector3(crest_s.x + (wt.x - g.x), top_s, crest_s.z + TAKE.WRIST_PAST / s + (wt.z - g.z))
		var shoulder: = skel.get_bone_global_pose(p._arm_up[arm]).origin
		var elbow: = skel.get_bone_global_pose(p._arm_lo[arm]).origin
		p._solve_arm_to(skel, arm, target, elbow - (shoulder + target) * 0.5, gw)



static func _map(p: SoldierPose, skel: Skeleton3D, a: Animation) -> void :
	p._climb_for = a
	var rot: = PackedInt32Array()
	for tr in a.get_track_count():
		if a.track_get_type(tr) != Animation.TYPE_ROTATION_3D:
			continue
		var b: = skel.find_bone(str(a.track_get_path(tr)).get_slice(":", 1))
		if b < 0:
			continue
		rot.append(tr)
		rot.append(b)
	p._climb_rot = rot
	p._climb_hips = skel.find_bone("Hips")

	var feet: = PackedInt32Array()
	var plant: = PackedInt32Array()
	for b in skel.get_bone_count():
		var nm: = String(skel.get_bone_name(b))
		if "Foot" in nm or "Toe" in nm:
			feet.append(b)
			if nm.begins_with("Right"):
				plant.append(b)
	p._climb_feet = feet
	p._climb_plant = plant
	var toe: = skel.find_bone("LeftToes")
	p._climb_leg = skel.get_bone_global_rest(p._climb_hips).origin.y - skel.get_bone_global_rest(toe).origin.y\
	if p._climb_hips >= 0 and toe >= 0 else 0.0
