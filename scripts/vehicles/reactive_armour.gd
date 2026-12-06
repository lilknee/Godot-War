class_name ReactiveArmour
extends RefCounted

























































































const HULL: = 0
const TURRET: = 1


const ZONE_BASE: = 32

static var on: = not UserArgs.args.has("--noera")


const BLOCKS: = {
	Vehicle.Kind.T90: [
		[HULL, Vector3(-0.75, 0.821, -3.05), Vector3(0.0, 0.922, -0.388)], 
		[HULL, Vector3(-0.25, 0.821, -3.05), Vector3(0.0, 0.922, -0.388)], 
		[HULL, Vector3(0.25, 0.821, -3.05), Vector3(0.0, 0.922, -0.388)], 
		[HULL, Vector3(0.75, 0.821, -3.05), Vector3(0.0, 0.922, -0.388)], 
		[HULL, Vector3(-0.75, 1.082, -2.42), Vector3(0.0, 0.927, -0.376)], 
		[HULL, Vector3(-0.25, 1.082, -2.42), Vector3(0.0, 0.927, -0.376)], 
		[HULL, Vector3(0.25, 1.082, -2.42), Vector3(0.0, 0.927, -0.376)], 
		[HULL, Vector3(0.75, 1.082, -2.42), Vector3(0.0, 0.927, -0.376)], 
		[TURRET, Vector3(-1.05, 0.45, -1.262), Vector3(0.496, 0.0, -0.868)], 
		[TURRET, Vector3(-1.22, 0.35, -1.2), Vector3(-0.845, 0.228, -0.483)], 
		[TURRET, Vector3(-1.5, 0.35, -0.71), Vector3(-0.845, 0.229, -0.483)], 
		[TURRET, Vector3(1.05, 0.45, -1.262), Vector3(-0.496, 0.0, -0.868)], 
		[TURRET, Vector3(1.22, 0.35, -1.2), Vector3(0.845, 0.23, -0.483)], 
		[TURRET, Vector3(1.5, 0.35, -0.71), Vector3(0.845, 0.229, -0.483)], 
		[HULL, Vector3(-1.761, 0.78, -2.65), Vector3(-0.999, -0.036, -0.002)], 
		[HULL, Vector3(-1.748, 0.78, -1.95), Vector3(-0.996, -0.089, 0.002)], 
		[HULL, Vector3(1.761, 0.78, -2.65), Vector3(0.999, -0.036, -0.002)], 
		[HULL, Vector3(1.748, 0.78, -1.95), Vector3(0.996, -0.089, -0.002)], 
	], 



	Vehicle.Kind.T72: [
		[TURRET, Vector3(-0.45, 0.3, -1.157), Vector3(-0.013, 0.303, -0.953)], 
		[TURRET, Vector3(-0.8, 0.3, -1.071), Vector3(-0.374, 0.443, -0.815)], 
		[TURRET, Vector3(-1.1, 0.25, -0.732), Vector3(-0.859, 0.27, -0.435)], 
		[TURRET, Vector3(0.4, 0.25, -1.148), Vector3(0.17, 0.217, -0.961)], 
		[TURRET, Vector3(0.85, 0.25, -0.989), Vector3(0.621, 0.341, -0.706)], 
		[TURRET, Vector3(1.1, 0.25, -0.725), Vector3(0.751, 0.254, -0.609)], 
		[HULL, Vector3(-1.742, 0.89, -2.6), Vector3(-0.997, -0.077, 0.0)], 
		[HULL, Vector3(-1.738, 0.89, -1.85), Vector3(-0.991, -0.133, 0.0)], 
		[HULL, Vector3(-1.742, 0.89, -1.1), Vector3(-0.997, -0.077, 0.0)], 
		[HULL, Vector3(-1.738, 0.89, -0.35), Vector3(-0.994, -0.104, -0.024)], 
		[HULL, Vector3(1.743, 0.89, -2.6), Vector3(0.997, -0.077, 0.0)], 
		[HULL, Vector3(1.738, 0.89, -1.85), Vector3(0.991, -0.133, 0.0)], 
		[HULL, Vector3(1.743, 0.89, -1.1), Vector3(0.997, -0.077, 0.0)], 
		[HULL, Vector3(1.738, 0.89, -0.35), Vector3(0.994, -0.104, -0.024)], 
	], 
}






const REACH_ACROSS: = 0.36
const REACH_UP: = 0.5



const NEAR_WEIGHT: = 1.5



const FACING: = 0.05


const POWER_REF: = 52.5
const POWER_RANGE: = Vector2(0.8, 1.3)

const SCAR_REACH: = 0.62


static var fired: = 0


const GENERIC: = [Vehicle.Kind.TANK, Vehicle.Kind.LEOPARD, Vehicle.Kind.BMP, Vehicle.Kind.BRADLEY, 
	Vehicle.Kind.STRYKER, Vehicle.Kind.BTR, Vehicle.Kind.MTLB, Vehicle.Kind.APC, Vehicle.Kind.TOS, 
	Vehicle.Kind.SAM, Vehicle.Kind.BRIDGE]



const G_FRONT: = 0
const G_LEFT: = 6
const G_RIGHT: = 12
const G_TOP: = 18
const G_COUNT: = 24

const G_SIDE_REACH: = 0.6
const G_TOP_REACH: = 0.5


const G_TILT_FRONT: = 30.0
const G_TILT_SIDE: = 15.0
const G_TILT_TOP: = 20.0


static func has_blocks(kind: int) -> bool:
	return on and (BLOCKS.has(kind) or kind in GENERIC)



static func is_generic(kind: int) -> bool:
	return not BLOCKS.has(kind) and kind in GENERIC




static func generic_cell(kind: int, surf: Vector3) -> int:
	var box: Vector3 = Vehicle.HULL[kind]
	var face: = face_of(kind, surf)
	var across: = clampf((surf.x + box.x * 0.5) / box.x, 0.0, 0.999)
	var up: = clampf(surf.y / box.y, 0.0, 0.999)
	var along: = clampf((surf.z + box.z * 0.5) / box.z, 0.0, 0.999)
	if face.z < -0.5:
		return G_FRONT + int(up * 2.0) * 3 + int(across * 3.0)
	if absf(face.x) > 0.5:
		if along >= G_SIDE_REACH:
			return -1
		return (G_LEFT if face.x < 0.0 else G_RIGHT) + int(up * 2.0) * 3 + int(along / G_SIDE_REACH * 3.0)
	if face.y > 0.5:
		if along >= G_TOP_REACH:
			return -1
		return G_TOP + int(along / G_TOP_REACH * 2.0) * 3 + int(across * 3.0)
	return -1




static func generic_axis(i: int) -> Vector3:
	if i < G_LEFT:
		var a: = deg_to_rad(G_TILT_FRONT)
		return Vector3(0.0, sin(a), - cos(a))
	if i < G_TOP:
		var b: = deg_to_rad(G_TILT_SIDE)
		return Vector3( - cos(b) if i < G_RIGHT else cos(b), sin(b), 0.0)
	var c: = deg_to_rad(G_TILT_TOP)
	return Vector3(0.0, cos(c), - sin(c))





static func face_of(kind: int, surf: Vector3) -> Vector3:
	var box: Vector3 = Vehicle.HULL[kind]
	var half: = box * 0.5
	if absf(surf.y - box.y) < 0.02:
		return Vector3.UP
	if absf(absf(surf.x) - half.x) < 0.02 and absf(surf.x) > 0.01:
		return Vector3(signf(surf.x), 0.0, 0.0)
	if absf(absf(surf.z) - half.z) < 0.02:
		return Vector3(0.0, 0.0, signf(surf.z) if absf(surf.z) > 0.01 else -1.0)
	return Vector3.UP



static func in_hull(v: Vehicle, i: int) -> Array:
	var row: Array = BLOCKS[v.kind][i]
	var c: Vector3 = row[1]
	var n: Vector3 = row[2]
	if int(row[0]) == TURRET:
		var t: = _turret_in_hull(v)
		return [t * c, (t.basis * n).normalized()]
	return [c, n.normalized()]



static func in_world(v: Vehicle, i: int) -> Array:
	var h: = in_hull(v, i)
	return [v.global_transform * (h[0] as Vector3), (v.global_basis * (h[1] as Vector3)).normalized()]




static func _turret_in_hull(v: Vehicle) -> Transform3D:
	var t: Node3D = v._turret
	if t == null or not is_instance_valid(t):
		return Transform3D.IDENTITY
	if t.is_inside_tree() and v.is_inside_tree():
		return v.global_transform.affine_inverse() * t.global_transform
	var xf: = Transform3D.IDENTITY
	var c: Node = t
	while c != null and c != v:
		if c is Node3D:
			xf = (c as Node3D).transform * xf
		c = c.get_parent()
	return xf




static func pick_line(v: Vehicle, o: Vector3, d: Vector3) -> int:
	if not on or not BLOCKS.has(v.kind) or d.length_squared() < 1e-08:
		return -1
	d = d.normalized()
	var rows: Array = BLOCKS[v.kind]
	var best: = -1
	var best_s: = INF
	for i in rows.size():
		if v.era_spent & (1 << i):
			continue
		var h: = in_hull(v, i)
		var c: Vector3 = h[0]
		var n: Vector3 = h[1]
		if n.dot( - d) < FACING:
			continue
		var rel: = c - o
		var t: = rel.dot(d)
		if t < 0.0:
			continue
		var perp: = rel - d * t
		var across: = Vector2(perp.x, perp.z).length()
		var up: = absf(perp.y)
		if across > REACH_ACROSS or up > REACH_UP:
			continue
		var s: = t + (across + up * 0.5) * NEAR_WEIGHT
		if s < best_s:
			best_s = s
			best = i
	return best





static func pick(v: Vehicle, surf: Vector3, face: Vector3) -> int:
	return pick_line(v, surf + face * 0.5, - face)





static func power(through: float) -> float:
	return clampf(sqrt(maxf(through, 1.0) / POWER_REF), POWER_RANGE.x, POWER_RANGE.y)




static func seed_of(i: int, surf: Vector3) -> int:
	var h: = (i + 1) * 2654435761
	h ^= int(roundf(surf.x * 4096.0)) * 73856093
	h ^= int(roundf(surf.y * 4096.0)) * 19349663
	h ^= int(roundf(surf.z * 4096.0)) * 83492791
	return h & 2147483647







static func host_glance(v: Vehicle, from: Vector3, incoming: Vector3, surf: Vector3, 
		through: float) -> int:
	if not on or v == null or v.dead or v.heli != null or not has_blocks(v.kind):
		return Vehicle.Zone.GLANCE
	var i: = -1
	if is_generic(v.kind):

		i = generic_cell(v.kind, surf)
		if i >= 0 and v.era_spent & (1 << i):
			i = -1
	elif incoming.length_squared() > 1e-06 and from.is_finite():
		var o: = v.to_local(from)
		i = pick_line(v, o, v.to_local(from + incoming.normalized()) - o)
	else:
		i = pick(v, surf, face_of(v.kind, surf))
	if i < 0:
		return Vehicle.Zone.GLANCE
	fire_block(v, i, surf, through)
	return ZONE_BASE + i





static func fire_block(v: Vehicle, i: int, surf: Vector3, through: float) -> void :
	if v == null or v.dead or not has_blocks(v.kind) or i < 0:
		return
	var at: Vector3
	var axis: Vector3
	if is_generic(v.kind):

		if i >= G_COUNT:
			return
		at = v.global_transform * surf
		axis = (v.global_basis * generic_axis(i)).normalized()
	else:
		if i >= (BLOCKS[v.kind] as Array).size():
			return
		var w: = in_world(v, i)
		at = w[0]
		axis = w[1]
	v.era_spent |= 1 << i
	fired += 1


	VehicleSkin.scar(v, at, SCAR_REACH)
	var g = v.game
	if g != null and is_instance_valid(g):
		var fx = g.get("era_fx")
		if fx != null:
			(fx as EraFX).fire(at, axis, power(through), seed_of(i, surf), v)
