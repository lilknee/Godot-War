class_name SmokeGrenade
extends Grenade



























const SMOKE_FUSE: = 2.2








const ARM_K: = 1.1
static var far_on: bool = not UserArgs.args.has("--oldsmokearm")


static func cap() -> float:
	return Grenade.THROW_CAP * (ARM_K if far_on else 1.0)












const TRAIL_RATE: = 9.0

const TRAIL_IN_GIRTH: = 0.4
const TRAIL_IN_LINGER: = 0.4

var _trail_acc: = 0.0
var _popped: = false



var take: = -1


func _init() -> void :
	lethal = false
	fuse = SMOKE_FUSE


func launch(g: Node, by: Node, in_team: int, from: Vector3, vel: Vector3, 
		remaining: float = SMOKE_FUSE) -> void :
	super.launch(g, by, in_team, from, vel, remaining)


func _build_mesh() -> void :
	_mesh = MeshInstance3D.new()
	var m: = CylinderMesh.new()
	m.top_radius = RADIUS * 0.82
	m.bottom_radius = RADIUS * 0.82
	m.height = RADIUS * 4.2
	m.radial_segments = 8
	m.rings = 1
	_mesh.mesh = m
	var mat: = StandardMaterial3D.new()



	mat.albedo_color = Color(0.6, 0.62, 0.55)
	mat.roughness = 0.72
	mat.metallic = 0.2
	_mesh.material_override = mat
	add_child(_mesh)





func _physics_process(delta: float) -> void :
	if net_cosmetic:
		return
	if not live:
		return
	super._physics_process(delta)
	if not live:
		return


	_trail_acc += delta * TRAIL_RATE
	while _trail_acc >= 1.0:
		_trail_acc -= 1.0
		if _game != null and _game.has_method("spawn_trail_puff"):
			var puff_at: = global_position + Vector3(randf_range(-0.12, 0.12), randf_range(0.0, 0.2), 
				randf_range(-0.12, 0.12))


			if SmokeCloud.ROOM_SMOKE.on and CqbHome.building_of(_game, global_position, 0.0) != null:
				_game.spawn_trail_puff(puff_at, TRAIL_IN_GIRTH, SmokeCloud.ROOM_SMOKE.TRAIL_TINT, TRAIL_IN_LINGER)
			else:
				_game.spawn_trail_puff(puff_at)




func explode() -> void :
	if net_cosmetic:
		return
	if not live or _popped:
		return
	_popped = true
	live = false
	held_by = null
	claimed_by = null
	exploded.emit(global_position)

	if _game != null:
		var at: = _floor_under(global_position)
		var c: = SmokeCloud.new()
		_game.add_child(c)
		c.ignite(at, team, take)
		_game.register_smoke(c)
		NetVehicles.smoked(_game, at, team, take)




		_game.on_sound(null, at, Game.Sfx.NADE_LAND)
	queue_free()






func _floor_under(from: Vector3) -> Vector3:
	var space: = get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(from + Vector3.UP * 0.4, 
		from - Vector3.UP * 1.6, Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	var hit: = space.intersect_ray(q)
	if hit.is_empty():
		return from
	return hit.position + Vector3.UP * 0.05
