class_name RocketArm
extends RefCounted

















static var on: = not UserArgs.args.has("--oldrocketarm")

const ARM_M: = 5.0

const BLOCKED_S: = 4.0
const BLOCKED_SPOT: = 1.0

static var held: = 0
static var duds: = 0



static func clear_ahead(space: PhysicsDirectSpaceState3D, from: Vector3, dir: Vector3, exclude: Array) -> bool:
	if space == null or dir.length_squared() < 0.0001:
		return true
	var ex: Array[RID] = []
	for r in exclude:
		ex.append(r)
	var q: = PhysicsRayQueryParameters3D.create(from, from + dir.normalized() * (ARM_M + Rocket.RADIUS), Soldier.LAYER_WORLD, 
		ex)
	q.collide_with_areas = false
	return space.intersect_ray(q).is_empty()



static func dud(g: Node, at: Vector3, incoming: Vector3, normal: Vector3) -> void :
	duds += 1
	if g == null:
		return
	if g.has_method("spawn_impact_sparks"):
		g.spawn_impact_sparks(at, incoming, normal, Rocket.SPARK_SIZE)
	if g.has_method("on_sound"):
		g.on_sound(null, at, Game.Sfx.RICOCHET, true)
