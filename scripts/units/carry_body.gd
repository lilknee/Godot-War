class_name CarryBody
extends RefCounted






























const CT: = preload("res://scripts/units/carry_take.gd")

enum Act{NONE, PICK_A, PICK_B, HOLD, WALK, DROP}


const FADE: = 0.35

const W_RATE: = 3.2

const FALL_T: = 0.24
const ROPE_R: = 0.012

const HANDS_APART: = 0.62

var act: int = Act.NONE
var row: = -1

var t: = 0.0

var from_row: = -1
var from_t: = 0.0
var mix: = 0.0

var walk_m: = 0.0

var on: = false
var w: = 0.0

var held: = PackedByteArray([0, 0])
var rest: Array[Transform3D] = [Transform3D.IDENTITY, Transform3D.IDENTITY]
var crates: Array[Node3D] = [null, null]
var ropes: Array[MeshInstance3D] = [null, null]
var crate_h: = 0.2
var _fall_from: Array[Transform3D] = [Transform3D.IDENTITY, Transform3D.IDENTITY]
var _fall_t: = PackedFloat32Array([0.0, 0.0])

var placed_frame: = -10
var _map: = PackedInt32Array()

var _arm_map: = PackedInt32Array()
var _skel: = 0
var _hand: = PackedInt32Array([-1, -1])

var _leg: = PackedInt32Array([-1, -1, -1, -1, -1, -1, -1, -1])
var _lock_at: Array[Vector3] = [Vector3.INF, Vector3.INF]

const LOCK_REACH: = 0.28

static var _rope_mesh: CylinderMesh = null





static func make_crate(parent: Node, mesh: Mesh) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	mi.name = "CarriedCrate"
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	parent.add_child(mi)
	if _rope_mesh == null:
		var rm: = CylinderMesh.new()
		rm.top_radius = ROPE_R
		rm.bottom_radius = ROPE_R
		rm.height = 1.0
		rm.radial_segments = 5
		rm.rings = 0
		var mat: = StandardMaterial3D.new()
		mat.albedo_color = Color(0.34, 0.29, 0.21)
		mat.roughness = 0.95
		rm.material = mat
		_rope_mesh = rm
	var rope: = MeshInstance3D.new()
	rope.name = "Rope"
	rope.mesh = _rope_mesh
	rope.top_level = true
	rope.visible = false
	rope.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rope.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	mi.add_child(rope)
	return mi




static func spot(row: int, side: int, place: Vector3, ahead: Vector3) -> Transform3D:
	var f: = Vector3(ahead.x, 0.0, ahead.z)
	f = f.normalized() if f.length_squared() > 1e-08 else Vector3.FORWARD
	var left: = Vector3.UP.cross(f)
	var s: = Vector2(HANDS_APART * 0.5 if side == CT.LEFT else - HANDS_APART * 0.5, 0.55)
	if CT.ready():
		s = CT.rest_spot(row, side)
	return Transform3D(Basis(f, Vector3.UP, f.cross(Vector3.UP)), place + left * s.x + f * s.y)



static func pick_spots(place: Vector3, ahead: Vector3) -> Array[Transform3D]:
	var out: Array[Transform3D] = [Transform3D.IDENTITY, Transform3D.IDENTITY]
	CT.ready()
	var ha: = CT.hand_of(CT.Row.PICK_A)
	var hb: = CT.hand_of(CT.Row.PICK_B)
	if ha < 0:
		ha = CT.RIGHT
	if hb < 0 or hb == ha:
		hb = CT.LEFT if ha == CT.RIGHT else CT.RIGHT
	out[ha] = spot(CT.Row.PICK_A, ha, place, ahead)
	out[hb] = spot(CT.Row.PICK_B, hb, place, ahead)
	return out



static func drop_spots(place: Vector3, ahead: Vector3) -> Array[Transform3D]:
	var out: Array[Transform3D] = [Transform3D.IDENTITY, Transform3D.IDENTITY]
	out[CT.LEFT] = spot(CT.Row.DROP, CT.LEFT, place, ahead)
	out[CT.RIGHT] = spot(CT.Row.DROP, CT.RIGHT, place, ahead)
	return out




static func stand_for(left_at: Vector3, right_at: Vector3, ahead: Vector3) -> Vector3:
	var f: = Vector3(ahead.x, 0.0, ahead.z)
	f = f.normalized() if f.length_squared() > 1e-08 else Vector3.FORWARD
	var lf: = Vector3.UP.cross(f)
	var m: = Vector2(0.0, 0.58)
	if CT.ready():
		var ha: = CT.hand_of(CT.Row.PICK_A)
		var hb: = CT.hand_of(CT.Row.PICK_B)
		if ha >= 0 and hb >= 0:
			m = (CT.rest_spot(CT.Row.PICK_A, ha) + CT.rest_spot(CT.Row.PICK_B, hb)) * 0.5
	var mid: = (left_at + right_at) * 0.5
	return mid - lf * m.x - f * m.y



func adopt(left: Node3D, right: Node3D, height: float) -> void :
	crates[CT.LEFT] = left
	crates[CT.RIGHT] = right
	crate_h = height
	for side in 2:
		var c: = crates[side]
		held[side] = 0
		_fall_t[side] = 0.0
		ropes[side] = null
		if c != null and is_instance_valid(c):
			rest[side] = c.global_transform
			ropes[side] = c.get_node_or_null(^"Rope") as MeshInstance3D



func give_up() -> Array:

	var out: Array = [null, null]
	for side in 2:
		var c = crates[side]
		if c != null and is_instance_valid(c):
			out[side] = c
			c.global_transform = rest[side]
		var r: = ropes[side]
		if r != null and is_instance_valid(r):
			r.visible = false
		crates[side] = null
		ropes[side] = null
		held[side] = 0
		_fall_t[side] = 0.0
	return out


func has_crates() -> bool:
	return (crates[0] != null and is_instance_valid(crates[0])) or (crates[1] != null and is_instance_valid(crates[1]))


func carrying() -> bool:
	return held[0] == 1 or held[1] == 1




func _go(a: int, r: int) -> void :
	if row >= 0 and r != row:
		from_row = row
		from_t = t
		mix = 1.0
	if r != row:
		t = 0.0
	act = a
	row = r
	on = true



func pick() -> void :
	_go(Act.PICK_A, CT.Row.PICK_A)



func pick_second() -> void :
	_go(Act.PICK_B, CT.Row.PICK_B)


func walk() -> void :
	if act != Act.WALK:
		walk_m = 0.0
	_go(Act.WALK, CT.Row.CARRY)


func hold() -> void :
	_go(Act.HOLD, CT.Row.HOLD)



func drop(spots: Array[Transform3D]) -> void :
	rest[CT.LEFT] = spots[CT.LEFT]
	rest[CT.RIGHT] = spots[CT.RIGHT]
	_go(Act.DROP, CT.Row.DROP)



func let_go() -> void :
	on = false




func drop_now(place: Vector3, ahead: Vector3) -> void :
	var f: = Vector3(ahead.x, 0.0, ahead.z)
	f = f.normalized() if f.length_squared() > 1e-08 else Vector3.FORWARD
	var lf: = Vector3.UP.cross(f)
	for side in 2:
		if held[side] == 0:
			continue
		held[side] = 0
		var under: = place + lf * (HANDS_APART * 0.5 if side == CT.LEFT else - HANDS_APART * 0.5)
		var from: = Transform3D(Basis(f, Vector3.UP, f.cross(Vector3.UP)), under + Vector3.UP * 0.42)
		var c: = crates[side]
		if c != null and is_instance_valid(c) and c.global_position.distance_to(from.origin) < 1.2:
			from = c.global_transform
		_fall_from[side] = from
		_fall_t[side] = FALL_T
		rest[side] = Transform3D(from.basis.orthonormalized(), Vector3(from.origin.x, place.y, from.origin.z))
	on = false
	act = Act.NONE



func upright() -> bool:
	return row >= 0 and t >= CT.upright(row)


func ended() -> bool:
	return row >= 0 and t >= CT.length(row)



func advance(delta: float, moved: float) -> void :
	w = move_toward(w, 1.0 if on else 0.0, delta * W_RATE)
	if mix > 0.0:
		mix = maxf(mix - delta / FADE, 0.0)

		if from_row >= 0 and not CT.loops(from_row):
			from_t += delta
	for side in 2:
		if _fall_t[side] > 0.0:
			_fall_t[side] = maxf(_fall_t[side] - delta, 0.0)
	if act == Act.NONE or row < 0:
		return
	if act == Act.WALK:
		walk_m += moved
		t = CT.loop_time(CT.Row.CARRY, walk_m)
	else:
		t += delta
	if act == Act.PICK_A or act == Act.PICK_B:
		var side: = CT.hand_of(row)
		if side >= 0 and t >= CT.low_t(row, side):
			held[side] = 1
	elif act == Act.DROP:
		for side in 2:
			if held[side] == 1 and t >= CT.low_t(row, side):
				held[side] = 0

				var c: = crates[side]
				if c != null and is_instance_valid(c) and c.global_position.distance_to(rest[side].origin) < 0.25:
					_fall_from[side] = c.global_transform
					_fall_t[side] = FALL_T * 0.4




func _bind(skel: Skeleton3D) -> void :
	var id: = skel.get_instance_id()
	if id == _skel:
		return
	_skel = id
	_map = CT.bone_map(skel)
	_arm_map = _map.duplicate()
	for i in _arm_map.size():
		var nm: = String(CT._bones[i]) if i < CT._bones.size() else ""
		var arm: = (nm.begins_with("Left") or nm.begins_with("Right")) and (nm.contains("Shoulder") or nm.contains("Arm")
			or nm.contains("Hand") or nm.contains("Thumb") or nm.contains("Index") or nm.contains("Middle")
			or nm.contains("Ring") or nm.contains("Little"))
		if not arm:
			_arm_map[i] = -1
	var side_n: = 0
	for pre: String in ["Left", "Right"]:
		_leg[side_n * 4] = skel.find_bone(pre + "UpperLeg")
		_leg[side_n * 4 + 1] = skel.find_bone(pre + "LowerLeg")
		_leg[side_n * 4 + 2] = skel.find_bone(pre + "Foot")
		_leg[side_n * 4 + 3] = skel.find_bone(pre + "Toes")
		side_n += 1
	_hand[CT.LEFT] = skel.find_bone("LeftHand")
	_hand[CT.RIGHT] = skel.find_bone("RightHand")



func write(skel: Skeleton3D, weight: float) -> void :
	if row < 0 or weight <= 0.002 or not CT.ready():
		return
	_bind(skel)
	if mix > 0.002 and from_row >= 0:
		CT.apply2(skel, from_row, from_t, row, t, 1.0 - mix, weight, _map)
	else:
		CT.apply2(skel, row, t, -1, 0.0, 0.0, weight, _map)
	_lock(skel, weight)





func _lock(skel: Skeleton3D, weight: float) -> void :
	if act != Act.WALK or row != CT.Row.CARRY or mix > 0.35 or weight < 0.9 or _leg[0] < 0 or _leg[3] < 0 or _leg[7] < 0:
		_lock_at[0] = Vector3.INF
		_lock_at[1] = Vector3.INF
		return
	var sx: = skel.global_transform
	var gi: = sx.affine_inverse()
	for side in 2:
		var k: = CT.planted(row, t, side)
		if k <= 0.0:
			_lock_at[side] = Vector3.INF
			continue
		var ankle: = skel.get_bone_global_pose(_leg[side * 4 + 2])
		var ankle_at: = sx * ankle.origin
		var now: = sx * skel.get_bone_global_pose(_leg[side * 4 + 3]).origin
		if _lock_at[side] == Vector3.INF:
			if k < 1.0:
				continue
			_lock_at[side] = now
		var off: = _lock_at[side] - now
		off.y = 0.0
		if off.length() > LOCK_REACH:
			_lock_at[side] = Vector3.INF
			continue
		_leg_to(skel, _leg[side * 4], _leg[side * 4 + 1], _leg[side * 4 + 2], gi * (ankle_at + off * k), ankle.basis)




static func _leg_to(skel: Skeleton3D, hip: int, knee: int, ankle: int, target: Vector3, foot: Basis) -> void :
	var gh: = skel.get_bone_global_pose(hip)
	var a: = gh.origin
	var b: = skel.get_bone_global_pose(knee).origin
	var c: = skel.get_bone_global_pose(ankle).origin
	var l1: = a.distance_to(b)
	var l2: = b.distance_to(c)
	var to: = target - a
	var d: = clampf(to.length(), absf(l1 - l2) + 0.01, l1 + l2 - 0.004)
	if to.length_squared() < 1e-06 or l1 < 0.01 or l2 < 0.01:
		return
	var dir: = to.normalized()
	var pole: = (b - a) - dir * (b - a).dot(dir)
	if pole.length_squared() < 1e-06:
		return
	pole = pole.normalized()
	var x: = (d * d + l1 * l1 - l2 * l2) / (2.0 * d)
	var nb: = a + dir * x + pole * sqrt(maxf(l1 * l1 - x * x, 0.0))
	_turn_to(skel, hip, Basis(Quaternion((b - a).normalized(), (nb - a).normalized())) * gh.basis)
	var gk: = skel.get_bone_global_pose(knee)
	var c2: = skel.get_bone_global_pose(ankle).origin
	var end: = a + dir * d
	_turn_to(skel, knee, Basis(Quaternion((c2 - gk.origin).normalized(), (end - gk.origin).normalized())) * gk.basis)
	_turn_to(skel, ankle, foot)


static func _turn_to(skel: Skeleton3D, bone: int, want: Basis) -> void :
	var pa: = skel.get_bone_parent(bone)
	var pb: = skel.get_bone_global_pose(pa).basis if pa >= 0 else Basis.IDENTITY
	skel.set_bone_pose_rotation(bone, (pb.orthonormalized().inverse() * want.orthonormalized()).get_rotation_quaternion())




func write_arms(skel: Skeleton3D, weight: float) -> void :
	if row < 0 or weight <= 0.002 or not CT.ready():
		return
	_bind(skel)
	if mix > 0.002 and from_row >= 0:
		CT.apply2(skel, from_row, from_t, row, t, 1.0 - mix, weight, _arm_map)
	else:
		CT.apply2(skel, row, t, -1, 0.0, 0.0, weight, _arm_map)




func place(skel: Skeleton3D) -> void :
	_bind(skel)
	placed_frame = Engine.get_frames_drawn()
	var sx: = skel.global_transform
	var f: = Vector3(sx.basis.z.x, 0.0, sx.basis.z.z)
	f = f.normalized() if f.length_squared() > 1e-08 else Vector3.FORWARD
	for side in 2:
		var c: = crates[side]
		if c == null or not is_instance_valid(c):
			continue
		var xf: = rest[side]
		var roped: = false
		var fist: = Vector3.ZERO
		if held[side] == 1 and _hand[side] >= 0:
			var hand: = sx * skel.get_bone_global_pose(_hand[side])
			var hang: = CT.crate_in_hand(hand, f, Vector3.UP, crate_h, 1.0)
			if act == Act.WALK or act == Act.HOLD:

				hang.origin.y = maxf(hang.origin.y, sx.origin.y + 0.05)
				xf = hang
			else:
				xf = CT.settle(hang, rest[side])
			fist = hand.origin + (hand.basis.orthonormalized() * CT.FINGERS) * CT.FIST
			roped = true
		elif _fall_t[side] > 0.0:
			var u: = clampf(1.0 - _fall_t[side] / FALL_T, 0.0, 1.0)
			xf = _fall_from[side].interpolate_with(rest[side], u * u)
		c.global_transform = xf
		var rope: = ropes[side]
		if rope == null or not is_instance_valid(rope):
			continue
		var lid: = xf.origin + xf.basis.y.normalized() * crate_h
		var d: = fist - lid
		var reach: = d.length()
		rope.visible = roped and reach > 0.015
		if rope.visible:
			var y: = d / reach
			var ref: = Vector3.RIGHT if absf(y.dot(Vector3.RIGHT)) < 0.9 else Vector3.FORWARD
			var x: = y.cross(ref).normalized()
			rope.global_transform = Transform3D(Basis(x, y * reach, x.cross(y)), lid + d * 0.5)



func place_blind(at: Vector3, ahead: Vector3) -> void :
	var f: = Vector3(ahead.x, 0.0, ahead.z)
	f = f.normalized() if f.length_squared() > 1e-08 else Vector3.FORWARD
	var lf: = Vector3.UP.cross(f)
	for side in 2:
		var c: = crates[side]
		if c == null or not is_instance_valid(c):
			continue
		var xf: = rest[side]
		if held[side] == 1:
			xf = Transform3D(Basis(f, Vector3.UP, f.cross(Vector3.UP)), 
				at + lf * (HANDS_APART * 0.5 if side == CT.LEFT else - HANDS_APART * 0.5) + Vector3.UP * 0.42)
		c.global_transform = xf
		var rope: = ropes[side]
		if rope != null and is_instance_valid(rope):
			rope.visible = false





static func quiet(p: SoldierPose) -> void :
	var k: = 1.0 - clampf(float(p.get(&"carry2_w")), 0.0, 1.0)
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


	p.crouch_w *= k



static func body(p: SoldierPose, skel: Skeleton3D) -> void :
	var cb = p.get(&"carry2")
	if cb == null:
		return
	cb.write(skel, clampf(float(p.get(&"carry2_w")), 0.0, 1.0))



static func hands(p: SoldierPose, skel: Skeleton3D) -> void :
	var cb = p.get(&"carry2")
	if cb == null:
		return
	cb.write_arms(skel, clampf(float(p.get(&"carry2_w")), 0.0, 1.0))

	var th: = float(p.get(&"plank_bend")) if p.get(&"plank_bend") != null else 0.0
	if th > 0.01 and float(p.get(&"plank_w")) > 0.002:
		for pre: String in ["LeftUpperArm", "RightUpperArm"]:
			var b: = skel.find_bone(pre)
			if b >= 0:
				_turn_to(skel, b, Basis(Vector3.RIGHT, - th) * skel.get_bone_global_pose(b).basis)
	cb.place(skel)



static func push(s: Node, p: SoldierPose) -> void :
	var cb = s.get(&"carry2")
	if cb != null:
		p.set(&"carry2", cb)
		p.set(&"carry2_w", float(cb.w))
	elif p.get(&"carry2") != null:
		p.set(&"carry2", null)
		p.set(&"carry2_w", 0.0)
