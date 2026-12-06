class_name FloorLimbs
extends RefCounted



























static var on: bool = not UserArgs.args.has("--oldfloorlimbs")


static var in_turns: bool = UserArgs.args.has("--floorturns")


const ELBOW: = 0.05
const WRIST: = 0.04
const KNUCKLE: = 0.025
const KNEE: = 0.05
const ANKLE: = 0.05
const TOE: = 0.03





const EASE_S: = 0.35
const GAP_S: = 0.25

const END_REACH: = 0.22



static var probe: = false
static var probe_pre: = {}






static func lift(p: SoldierPose, skel: Skeleton3D, first: bool, scale: = 1.0) -> void :
	if not on:
		return
	if first:
		var dt: float = p._t - p.floor_lift_t
		if dt > GAP_S or dt < 0.0:
			p.floor_lift_w = 0.0
		else:
			p.floor_lift_w = minf(1.0, p.floor_lift_w + dt / EASE_S)
		p.floor_lift_t = p._t
	elif p.floor_lift_t != p._t:

		return
	var ww: float = clampf(p.floor_lift_w * scale, 0.0, 1.0)
	var g: Transform3D = skel.global_transform
	if probe and first:
		_probe(p, skel, g, false)
	if ww <= 0.002:
		return
	var inv: Transform3D = g.affine_inverse()
	var floor_y: float = p.ground_y
	for i in 2:
		var up_b: int = p._arm_up[i] if p._arm_up.size() > i else -1
		var lo_b: int = p._arm_lo[i] if p._arm_lo.size() > i else -1
		var hand_b: int = p._hand[i] if p._hand.size() > i else -1
		if up_b < 0 or lo_b < 0 or hand_b < 0:
			continue
		var k: int = _knuckle(p, skel, i, hand_b)
		_chain(p, skel, g, inv, up_b, lo_b, hand_b, k, floor_y + ELBOW, floor_y + WRIST, floor_y + KNUCKLE, ww)
	for j in p._legs.size():
		var leg: Dictionary = p._legs[j]
		var hip_b: int = int(leg.hip)
		var knee_b: int = int(leg.knee)
		var ankle_b: int = int(leg.ankle)
		if hip_b < 0 or knee_b < 0 or ankle_b < 0:
			continue
		var toe_b: int = _toe(skel, leg, ankle_b)
		_chain(p, skel, g, inv, hip_b, knee_b, ankle_b, toe_b, floor_y + KNEE, floor_y + ANKLE, floor_y + TOE, ww)
	if probe and first:
		_probe(p, skel, g, true)



static func _probe(p: SoldierPose, skel: Skeleton3D, g: Transform3D, after: bool) -> void :
	var at: = {}
	for i in 2:
		if p._arm_lo.size() > i and p._arm_lo[i] >= 0 and p._hand[i] >= 0:
			at[p._arm_lo[i]] = g * skel.get_bone_global_pose(p._arm_lo[i]).origin
			at[p._hand[i]] = g * skel.get_bone_global_pose(p._hand[i]).origin
	for j in p._legs.size():
		var leg: Dictionary = p._legs[j]
		at[int(leg.knee)] = g * skel.get_bone_global_pose(int(leg.knee)).origin
		at[int(leg.ankle)] = g * skel.get_bone_global_pose(int(leg.ankle)).origin

	if after:
		var rec: Array = probe_pre.get(skel.get_instance_id(), [])
		if rec.size() == 3:
			rec[2] = at
	else:
		probe_pre[skel.get_instance_id()] = [Engine.get_physics_frames(), at, at]






static func _chain(p: SoldierPose, skel: Skeleton3D, g: Transform3D, inv: Transform3D, a: int, b: int, c: int, d: int, 
		yb: float, yc: float, yd: float, w: float) -> bool:
	var did: = false
	var jb: Vector3 = g * skel.get_bone_global_pose(b).origin
	if jb.y < yb:
		did = _raise(p, skel, g, inv, a, b, yb, w) or did
	var jc: Vector3 = g * skel.get_bone_global_pose(c).origin
	if jc.y < yc:
		did = _raise(p, skel, g, inv, b, c, yc, w) or did
		jc = g * skel.get_bone_global_pose(c).origin
		var owed: float = yc - jc.y
		if owed > 0.002:
			jb = g * skel.get_bone_global_pose(b).origin
			did = _raise(p, skel, g, inv, a, b, jb.y + owed, w) or did
			jc = g * skel.get_bone_global_pose(c).origin


	if d >= 0 and (did or jc.y < yd + END_REACH):
		var jd: Vector3 = g * skel.get_bone_global_pose(d).origin
		if jd.y < yd:
			did = _raise(p, skel, g, inv, c, d, yd, w) or did
			jd = g * skel.get_bone_global_pose(d).origin
			var owed_d: float = yd - jd.y
			if owed_d > 0.002:
				jc = g * skel.get_bone_global_pose(c).origin
				did = _raise(p, skel, g, inv, b, c, jc.y + owed_d, w) or did
	return did









static func _raise(p: SoldierPose, skel: Skeleton3D, g: Transform3D, inv: Transform3D, bone: int, end: int, 
		y: float, w: float) -> bool:
	var did: = false
	for pass_i in 2:
		var from: Vector3 = g * skel.get_bone_global_pose(bone).origin
		var to: Vector3 = g * skel.get_bone_global_pose(end).origin
		if to.y >= y - 0.0005:
			break
		var want: = Vector3(to.x, y, to.z)
		p._aim_segment(skel, bone, inv * from, inv * to, inv * to.lerp(want, w))
		did = true
	return did




static func _knuckle(p: SoldierPose, skel: Skeleton3D, i: int, hand_b: int) -> int:
	var fb: Array = p._fingers[i]
	if fb.is_empty():
		var middle: = -1
		var index: = -1
		var pinky: = -1
		for c in skel.get_bone_children(hand_b):
			var n: String = skel.get_bone_name(c).to_lower()
			if n.contains("middle"):
				middle = c
			elif n.contains("index"):
				index = c
			elif n.contains("pinky") or n.contains("little"):
				pinky = c
		fb = [middle, index, pinky] if middle >= 0 else [-1]
		p._fingers[i] = fb
	return int(fb[0])




static func _toe(skel: Skeleton3D, leg: Dictionary, ankle_b: int) -> int:
	var t: int = int(leg.get("toe", -2))
	if t == -2:
		t = -1
		for c in skel.get_bone_children(ankle_b):
			if skel.get_bone_name(c).to_lower().contains("toe"):
				t = c
				break
		leg["toe"] = t
	return t
