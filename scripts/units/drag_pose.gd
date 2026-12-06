class_name DragPose
extends RefCounted























static var strap_on: = not UserArgs.args.has("--nodragstrap")


const STRAP_LEN: = 0.36
const STRAP_W: = 0.044
const STRAP_T: = 0.01
const STRAP_PALM: = Vector3(0.0, 0.085, 0.015)
static var _strap_mesh: BoxMesh = null
static var _strap_mat: StandardMaterial3D = null



static func turn(p: SoldierPose, skel: Skeleton3D) -> void :
	if p._hips < 0:
		return
	var r: = Basis(Vector3.UP, p.drag_take_turn)
	var hp: = skel.get_bone_global_pose(p._hips)
	hp.basis = r * hp.basis
	hp.origin = r * hp.origin
	skel.set_bone_global_pose(p._hips, hp)





static func may_make_nodes() -> bool:
	return OS.get_thread_caller_id() == OS.get_main_thread_id() and not PoseCrew.passing and not TickCrew.phase





static func make_strap(skel: Skeleton3D) -> Array:
	if not may_make_nodes():
		return []
	if _strap_mesh == null:
		_strap_mesh = BoxMesh.new()
		_strap_mesh.size = Vector3(STRAP_W, STRAP_T, 1.0)
		_strap_mat = StandardMaterial3D.new()
		_strap_mat.albedo_color = Color(0.105, 0.115, 0.085)
		_strap_mat.roughness = 0.95
	var out: = []
	for i in 2:
		var mi: = MeshInstance3D.new()
		mi.mesh = _strap_mesh
		mi.material_override = _strap_mat
		mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		mi.visible = false
		skel.add_child(mi)
		out.append(mi)
	return out




static func strap(p: SoldierPose, skel: Skeleton3D) -> void :
	if p.drag_strap.size() < 2 or p._hand.size() < 2 or p._hand[0] < 0 or p._hand[1] < 0:
		return
	var k: = smoothstep(0.35, 0.85, p.drag_take_w * clampf(p.drag, 0.0, 1.0) * clampf(p.drag_reach, 0.0, 1.0))
	var inv: = skel.global_transform.affine_inverse()
	var hands: Array[Vector3] = []
	var ends: Array[Vector3] = []
	for i in 2:
		hands.append(skel.get_bone_global_pose(p._hand[i]) * STRAP_PALM)
		ends.append(inv * (p.drag_grip[i] as Vector3))


	if hands[0].distance_to(ends[0]) + hands[1].distance_to(ends[1])\
	> hands[0].distance_to(ends[1]) + hands[1].distance_to(ends[0]):
		ends = [ends[1], ends[0]]
	for i in 2:
		var mi: = p.drag_strap[i] as MeshInstance3D
		if mi == null or not is_instance_valid(mi):
			continue
		var d: = ends[i] - hands[i]
		var length: = d.length()
		if k <= 0.0 or length < 0.03:
			mi.visible = false
			continue
		var z: = d / length
		var x: = z.cross(Vector3.UP)
		x = x.normalized() if x.length_squared() > 0.0001 else Vector3.RIGHT
		var y: = z.cross(x)
		mi.transform = Transform3D(Basis(x * k, y * k, z * length), (hands[i] + ends[i]) * 0.5)
		mi.visible = true











const LAP_ALONG: = 0.25
const LAP_LIFT: = 0.13
const LAP_YAW: = 0.42
const LAP_ROLL: = 1.3



const LAP_CLEAR: = 0.05



static func lap(p: SoldierPose, skel: Skeleton3D) -> Transform3D:
	if p._hips < 0 or p._legs.size() < 2:
		return Transform3D(Basis.IDENTITY, Vector3.ZERO)
	var g: = skel.global_transform
	var hl: Vector3 = g * skel.get_bone_global_pose(int(p._legs[0]["hip"])).origin
	var hr: Vector3 = g * skel.get_bone_global_pose(int(p._legs[1]["hip"])).origin
	var kl: Vector3 = g * skel.get_bone_global_pose(int(p._legs[0]["knee"])).origin
	var kr: Vector3 = g * skel.get_bone_global_pose(int(p._legs[1]["knee"])).origin
	var top: = (hl + hr) * 0.5
	var knees: = (kl + kr) * 0.5
	var down: = knees - top
	if down.length_squared() < 0.0001:
		return Transform3D(Basis.IDENTITY, Vector3.ZERO)
	down = down.normalized()


	var up: = Vector3.UP - down * down.y
	if up.length_squared() < 0.0001:
		up = (hr - hl).cross(down)
	up = up.normalized()
	if up.y < 0.0:
		up = - up
	var across: = down.cross(up).normalized()


	var at: = top.lerp(knees, LAP_ALONG) + up * LAP_LIFT
	var z: = down.rotated(up, LAP_YAW)
	var reach: = maxf(p.muzzle_local.z * g.basis.get_scale().x, 0.1)
	var lo: = (p.ground_y + LAP_CLEAR - at.y) / reach
	if z.y < lo:
		var flat: = Vector3(z.x, 0.0, z.z)
		flat = flat.normalized() if flat.length_squared() > 1e-06 else across
		var s: = clampf(lo, -0.9, 0.9)
		z = flat * sqrt(1.0 - s * s) + Vector3.UP * s
	var u2: = up - z * up.dot(z)
	u2 = u2.normalized() if u2.length_squared() > 1e-06 else Vector3.UP
	var y: = u2.rotated(z, LAP_ROLL)
	var x: = y.cross(z)
	var want: = g.affine_inverse() * Transform3D(Basis(x, y, z).orthonormalized(), at)
	return Transform3D(want.basis.orthonormalized(), want.origin)





static func strap_hide(p: SoldierPose) -> void :
	for i in p.drag_strap.size():
		var o = p.drag_strap[i]
		if not is_instance_valid(o):
			continue
		var mi: = o as MeshInstance3D
		if mi != null and mi.visible:
			mi.visible = false
