class_name CannonShell
extends Node3D

























const SPEED: = 240.0
const GRAVITY: = 4.2
const RADIUS: = 0.06
const MAX_LIFE: = 3.0
const STANDOFF: = 0.28


const ARMOUR: = 30.0


var armour: = ARMOUR


const LETHAL_F: = 0.3
const BLAST_F: = 0.34
const DAMAGE_F: = 0.42





const IFV_HULL_K: = 0.5
static var ifv_hull_k: float = 1.0 if UserArgs.args.has("--oldifvcannon") else IFV_HULL_K

const CANNON_HIT_FX: = preload("res://scripts/fx/cannon_hit_fx.gd")

var team: = 0
var shooter: Node = null
var live: = true


var calibre: = 1.0





var at_air: = false
static var air_miss_quiet: = not UserArgs.args.has("--oldairmiss")

static var quiet_misses: = 0


var net_cosmetic: = false

var _game: Node = null
var _dir: = Vector3.FORWARD
var _fall: = 0.0
var _life: = 0.0
var _shooter_rid: = RID()

var _ray: = PhysicsRayQueryParameters3D.new()
var _exclude: Array[RID] = []

static var _mesh: CapsuleMesh = null
static var _mat: StandardMaterial3D = null


static func prewarm_resources() -> void :
	_shared_mesh()
	_shared_mat()


static func _shared_mesh() -> CapsuleMesh:
	if _mesh == null:
		_mesh = CapsuleMesh.new()
		_mesh.radius = RADIUS
		_mesh.height = 0.9
		_mesh.radial_segments = 4
		_mesh.rings = 1
	return _mesh





static func _shared_mat() -> StandardMaterial3D:
	if _mat == null:
		_mat = StandardMaterial3D.new()
		_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mat.albedo_color = Color(2.2, 1.35, 0.5, 1.0)
	return _mat


func launch(g: Node, by: Node, in_team: int, from: Vector3, dir: Vector3) -> void :
	NetVehicles.launched(g, NetVehicles.P.CANNON, by, in_team, from, dir)
	_game = g
	shooter = by
	_shooter_rid = (by as CollisionObject3D).get_rid() if by is CollisionObject3D\
	else RID()
	if by is Vehicle and (by as Vehicle).kind == Vehicle.Kind.BRADLEY:
		calibre = 0.85
	team = in_team
	_dir = dir.normalized()
	global_position = from
	var mi: = MeshInstance3D.new()
	mi.mesh = _shared_mesh()
	mi.rotation_degrees = Vector3(-90, 0, 0)
	mi.material_override = _shared_mat()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	look_at(from + _dir, Vector3.UP)




func _physics_process(delta: float) -> void :

	if net_cosmetic:
		delta = NetCopyClock.step(delta)
	if Game.prof_statics:
		var _t0: = Time.get_ticks_usec()
		_tick_projectile(delta)
		var _dt: = Time.get_ticks_usec() - _t0
		Game.proj_usec += _dt
		Game.proj_frame_usec += _dt
		return
	_tick_projectile(delta)


func _tick_projectile(delta: float) -> void :
	if not live:
		return
	_life += delta
	if _life > MAX_LIFE:
		queue_free()
		return
	_fall += GRAVITY * delta
	var vel: = _dir * SPEED + Vector3.DOWN * _fall
	var step: = vel * delta

	var space: = get_world_3d().direct_space_state
	_ray.from = global_position
	_ray.to = global_position + step + step.normalized() * RADIUS
	_ray.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_SOLDIER
	_ray.collide_with_areas = false
	_ray.collide_with_bodies = true
	_exclude.clear()
	if _shooter_rid.is_valid():
		_exclude.append(_shooter_rid)
	_ray.exclude = _exclude
	var _pr: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
	var hit: = space.intersect_ray(_ray)
	if _pr > 0:
		_game._prof_end(&"cannon_ray", _pr)
	if not hit.is_empty():
		var _pb: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
		_burst(hit.position, hit.normal, hit.get("collider"))
		if _pb > 0:
			_game._prof_end(&"cannon_burst", _pb)
		return
	global_position += step
	if vel.length_squared() > 0.01:
		look_at(global_position + vel.normalized(), Vector3.UP)


func _burst(at: Vector3, normal: Vector3, body: Object = null) -> void :
	if not live:
		return
	if net_cosmetic:
		live = false
		queue_free()
		return
	live = false
	if at_air and air_miss_quiet and not (body is Vehicle) and not (body is Soldier):
		quiet_misses += 1
		queue_free()
		return
	var n: = normal
	if n.length_squared() < 0.01:
		n = Vector3.UP
	n = n.normalized()
	var centre: = at + n * STANDOFF
	if _game != null:




		var hit_air: bool = body is Vehicle and (body as Vehicle).heli != null
		if body is Vehicle and CANNON_HIT_FX.on:
			_game.plate_hits += 1
			var deck: float = _game._deck_under(at) if _game.has_method("_deck_under") else at.y - 1.0
			CANNON_HIT_FX.of(_game).hit(at, _dir, n, calibre, deck, hit_air)

			CANNON_HIT_FX.net_send(_game, at, _dir, n, calibre, hit_air)
		elif body is Vehicle and _game.has_method("spawn_impact_sparks"):
			_game.spawn_impact_sparks(at, _dir, n, 0.44)






		if body is Vehicle and CANNON_HIT_FX.on:
			_game.on_explosion(centre, team, n, 0.34, ExplosionFX.Kind.GRENADE, -8.0, false, hit_air, -1, false, 
				CANNON_HIT_FX.GLARE_TINT if CANNON_HIT_FX.warm_glare else Color(1.0, 1.0, 1.0), true)
		else:
			_game.on_explosion(centre, team, n, 0.34, ExplosionFX.Kind.GRENADE, -8.0)
		var src: Node = shooter if is_instance_valid(shooter) else null
		_game.apply_blast(centre, team, src, 
			Grenade.LETHAL * LETHAL_F, Grenade.BLAST * BLAST_F, 
			Grenade.MAX_DAMAGE * DAMAGE_F, armour)
	queue_free()
