class_name MrapHull
extends RefCounted




































static var enabled: bool = not UserArgs.args.has("--nomrap")


const SEATS: = {Vehicle.Kind.KOZAK: 8, Vehicle.Kind.MAXXPRO: 7}



const DOOR_SLOW: = 1.5
const DOOR_LEAN: = {Vehicle.Kind.MAXXPRO: 0.1884}



const PLATE_FRONT: = 1.0
const PLATE_SIDE: = 1.25
const PLATE_REAR: = 1.6



const GUN: = {

	Vehicle.Kind.KOZAK: {"damage": 36.0, "interval": 0.092, "air": 3.0}, 

	Vehicle.Kind.MAXXPRO: {"damage": 40.0, "interval": 0.109, "air": 3.2}, 
}
const GUN_RANGE: = 84.0
const GUN_SPREAD: = 1.85
const GUN_BURST: = [9, 20]
const GUN_GAP: = [0.42, 1.0]
const GUN_BELT: = 200
const GUN_RELOAD: = 6.6

const GUN_TRAVERSE: = deg_to_rad(130.0)
const GUN_LAY: = deg_to_rad(6.0)
const GUN_HOLD: = 2.9

const GUN_KICK: = 0.075



const RIDE: = {
	Vehicle.Kind.KOZAK: {
		&"axles": [-1.869, 1.638], &"half": 0.969, &"pivot": Vector3(0.0, 1.05, -0.12), 
		&"roll_y": 0.72, &"hz": Vector3(1.55, 1.25, 1.1), &"zeta": Vector3(0.3, 0.3, 0.28), 
		&"full": 3.6, &"road": 0.95, &"squat": 0.0055, &"dive": 0.0105, &"lean": 0.0085, 
		&"max": Vector3(0.13, 0.085, 0.085)}, 

	Vehicle.Kind.MAXXPRO: {
		&"axles": [-1.828, 1.979], &"half": 1.15, &"pivot": Vector3(0.0, 1.32, 0.05), 
		&"roll_y": 0.82, &"hz": Vector3(1.35, 1.1, 0.95), &"zeta": Vector3(0.28, 0.3, 0.26), 
		&"full": 3.6, &"road": 0.95, &"squat": 0.006, &"dive": 0.012, &"lean": 0.0105, 
		&"max": Vector3(0.14, 0.09, 0.095)}, 
}


static func is_kind(k: int) -> bool:
	return k == Vehicle.Kind.KOZAK or k == Vehicle.Kind.MAXXPRO



static func plate(v: Vehicle, from: Vector3) -> float:
	if from == Vector3.INF:
		return PLATE_SIDE
	var to: = from - v.global_position
	to.y = 0.0
	if to.length_squared() < 0.01:
		return PLATE_SIDE
	var nose: = - v.global_transform.basis.z
	nose.y = 0.0
	var ang: = absf(nose.normalized().angle_to(to.normalized()))
	if ang <= Vehicle.FRONT_ARC:
		return PLATE_FRONT
	if ang >= Vehicle.REAR_ARC:
		return PLATE_REAR
	return PLATE_SIDE
