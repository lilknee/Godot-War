class_name CarrierStop
extends RefCounted











static var on: bool = not UserArgs.args.has("--oldcarrierstop")


const HALT: = 130.0

const NEAR: = 70.0

const AHEAD: = 0.35

static var stopped: = 0



static func halts(sq, v: Vehicle) -> bool:
	if not on or sq == null or not sq.player or v == null or not is_instance_valid(v) or v.dead or v.bay == null\
	or v.bay.aboard() <= 0 or v.heli != null or v.is_jeep():
		return false
	var game = sq.game
	if game == null:
		return false


	var way: = Vector3(v.velocity.x, 0.0, v.velocity.z)
	if way.length_squared() < 0.25:
		return false
	var at: = v.global_position
	way.y = 0.0
	way = way.normalized()
	for e: Vehicle in game.vehicles:
		if not is_instance_valid(e) or e.dead or e.team == v.team or e.heli != null or e.is_soft_skin() or e.is_logistics() or e.is_battery():
			continue
		var to: = Vector3(e.global_position.x - at.x, 0.0, e.global_position.z - at.z)
		var d: = to.length()
		if d > HALT or d < 0.01:
			continue
		if d > NEAR and (to / d).dot(way) < AHEAD:
			continue
		if _clear(v, e):
			return true
	return false



static func stop(v: Vehicle) -> void :
	stopped += 1
	if not v.attacking():
		v.stop()



static func _clear(v: Vehicle, e: Vehicle) -> bool:
	if not v.is_inside_tree():
		return false
	var q: = PhysicsRayQueryParameters3D.create(v.global_position + Vector3.UP * 2.2, e.global_position + Vector3.UP * 2.0, Soldier.LAYER_WORLD)

	q.exclude = [v.get_rid(), e.get_rid()]
	return v.get_world_3d().direct_space_state.intersect_ray(q).is_empty()
