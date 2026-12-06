class_name CoverPoint
extends RefCounted



















enum Kind{HIGH, LOW, TRENCH}



const STAND_EYE: = 1.48
const CROUCH_EYE: = 0.84
const LEAN_HEAD: = 0.2
const STEP_OUT: = 0.82


var position: Vector3
var normal: Vector3
var kind: int = Kind.HIGH
var lean_axis: = Vector3.ZERO
var half_width: = 0.0



var step: = STEP_OUT




var low: = false
const KNEEL_EYE: = 0.9











var anchor: = Vector3.INF
var trunk_r: = 0.0
var trunk_top: = 0.0















var brace_at: = Vector3.INF







var mount_at: = Vector3.INF



const MOUNT_BORE_ABOVE_SUPPORT: = 0.23








var mount_height: = MOUNT_BORE_ABOVE_SUPPORT + 0.02































var mass_lip: = Vector3.INF
var mass_crown: = Vector3.INF
var mass_edge: = Vector3.INF










var mass_depth: = INF




func set_mass_slab(lip: Vector3, depth: = INF) -> void :
	mass_lip = lip
	mass_crown = lip
	mass_depth = depth








var source_box: = -1


















var hall: = false
var upper: = false
var access: = Vector3.ZERO



var climb: = 0.0













var window: = false





var roofed: = false















var carrier: Node = null




var hull_end: = false















var velocity: = Vector3.ZERO










var owner_team: = -1




var reserved_by: Node = null:
	set(v):
		var id: int = v.get_instance_id() if v != null and is_instance_valid(v) else 0
		if id != _held_id:
			if _held_id != 0:
				var was = held_by.get(_held_id)
				if was != null:
					(was as Array).erase(self)
					if (was as Array).is_empty():
						held_by.erase(_held_id)
			_held_id = id
			if id != 0:
				var now_held = held_by.get(id)
				if now_held == null:
					held_by[id] = [self]
				else:
					(now_held as Array).append(self)
		reserved_by = v
var _held_id: = 0

var list_at: = -1

static var held_by: = {}
var last_released_at: = -999.0





func is_valid() -> bool:
	return carrier == null or is_instance_valid(carrier)


func hidden_eye() -> Vector3:

	if kind == Kind.HIGH and not low:
		return position + Vector3.UP * STAND_EYE
	return position + Vector3.UP * CROUCH_EYE


func exposed_eye() -> Vector3:

	if kind == Kind.HIGH:
		return position + Vector3.UP * (KNEEL_EYE if low else STAND_EYE)\
		+ lean_axis * (step + LEAN_HEAD)

	if upper and climb > 0.0 and brace_at.x < INF:
		return lean_over(position + Vector3.UP * STAND_EYE, brace_at)
	return position + Vector3.UP * STAND_EYE




static func lift(cp: CoverPoint, dy: float) -> void :
	if cp == null:
		return
	var up: = Vector3(0.0, dy, 0.0)
	cp.position += up
	cp.access += up
	if cp.anchor != Vector3.INF:
		cp.anchor += up
	if cp.brace_at != Vector3.INF:
		cp.brace_at += up
	if cp.mount_at != Vector3.INF:
		cp.mount_at += up
	if cp.mass_lip != Vector3.INF:
		cp.mass_lip += up
	if cp.mass_crown != Vector3.INF:
		cp.mass_crown += up
	if cp.mass_edge != Vector3.INF:
		cp.mass_edge += up







static func lean_over(eye: Vector3, lip: Vector3) -> Vector3:
	if BLOCK_TAKE.old or lip.x == INF:
		return eye
	var d: = Vector3(lip.x - eye.x, 0.0, lip.z - eye.z)
	var l: = d.length()
	if l <= LEAN_OVER_SHORT:
		return eye
	return eye + d / l * (l - LEAN_OVER_SHORT)



const LEAN_OVER_SHORT: = 0.12

const BLOCK_TAKE: = preload("res://scripts/ai/block_take.gd")




func peek_position() -> Vector3:
	if kind == Kind.HIGH:
		return position + lean_axis * step
	return position



func is_tree() -> bool:
	return anchor.x < INF





const TREE_STANDOFF: = 0.66

const TREE_PEEK_CLEAR: = 0.16









func orient(threat: Vector3) -> void :
	if anchor.x == INF or reserved_by != null:
		return
	var away: = Vector3(anchor.x - threat.x, 0.0, anchor.z - threat.z)
	if away.length_squared() < 0.04:
		return
	away = away.normalized()
	normal = away
	lean_axis = Vector3.UP.cross(away)
	position = Vector3(anchor.x, 0.0, anchor.z) + away * (trunk_r + TREE_STANDOFF)




	step = clampf(trunk_r + TREE_PEEK_CLEAR, 0.12, STEP_OUT)
	var face: = Vector3(anchor.x, trunk_top, anchor.z) + away * trunk_r
	set_mass_slab(face, trunk_r * 2.0)
	mass_edge = Vector3(anchor.x, trunk_top, anchor.z) + lean_axis * trunk_r







const BLIND_HEAD: = 0.3
func blind_step() -> float:
	return clampf(trunk_r - 0.05 - BLIND_HEAD, -0.14, 0.05)




func protection_from(threat_pos: Vector3) -> float:
	var to_threat: = threat_pos - position
	to_threat.y = 0.0
	if to_threat.length_squared() < 0.01:
		return 0.0

	return clampf( - normal.dot(to_threat.normalized()), 0.0, 1.0)


















func exposure_from(threat_pos: Vector3) -> float:
	var to_threat: = threat_pos - position
	to_threat.y = 0.0
	if to_threat.length_squared() < 0.01:
		return 0.0

	return clampf(normal.dot(to_threat.normalized()), 0.0, 1.0)


func is_free(by: Node) -> bool:
	return reserved_by == null or reserved_by == by


func distance_to(p: Vector3) -> float:
	return position.distance_to(p)
