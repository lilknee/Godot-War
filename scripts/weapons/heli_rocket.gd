class_name HeliRocket
extends Node3D



























const SPEED: = 82.0


const ACCEL: = 145.0
const MAX_SPEED: = 168.0




const GRAVITY: = 1.9
const RADIUS: = 0.1
const MAX_LIFE: = 6.0
const STANDOFF: = 0.7
















const TRAIL_STEP: = 1.25
const TRAIL_GIRTH: = 0.95




const TRAIL_MAX_PUFFS: = 110




const TRAIL_TINT: = Color(0.62, 0.61, 0.6, 0.0)


const ARMOUR: = 52.0


const LETHAL_F: = 0.92
const BLAST_F: = 0.95
const DAMAGE_F: = 0.98

signal detonated(at: Vector3, normal: Vector3)

var team: = 0
var shooter: Node = null
var live: = true


var net_cosmetic: = false

var _game: Node = null
var _dir: = Vector3.FORWARD
var _speed: = SPEED
var _vel: = Vector3.ZERO
var _fall: = 0.0
var _life: = 0.0
var _since_puff: = 0.0
var _trail_step: = TRAIL_STEP
var _trail_girth: = TRAIL_GIRTH
var _shooter_rid: = RID()
var _mesh: MeshInstance3D = null
var _flame: MeshInstance3D = null
var _light: OmniLight3D = null

var _ray: = PhysicsRayQueryParameters3D.new()
var _exclude: Array[RID] = []

static var _body_mesh: CapsuleMesh = null
static var _body_mat: StandardMaterial3D = null
static var _flame_mesh: SphereMesh = null
static var _flame_mat: StandardMaterial3D = null


static func prewarm_resources() -> void :
	_shared_body()
	_shared_body_mat()
	_shared_flame()
	_shared_flame_mat()


static func _shared_body() -> CapsuleMesh:
	if _body_mesh == null:
		_body_mesh = CapsuleMesh.new()
		_body_mesh.radius = RADIUS
		_body_mesh.height = 0.55
		_body_mesh.radial_segments = 6
		_body_mesh.rings = 2
	return _body_mesh


static func _shared_body_mat() -> StandardMaterial3D:
	if _body_mat == null:
		_body_mat = StandardMaterial3D.new()
		_body_mat.albedo_color = Color(0.17, 0.18, 0.16)
		_body_mat.roughness = 0.65
		_body_mat.metallic = 0.35
	return _body_mat


static func _shared_flame() -> SphereMesh:
	if _flame_mesh == null:
		_flame_mesh = SphereMesh.new()
		_flame_mesh.radius = 0.16
		_flame_mesh.height = 0.32
		_flame_mesh.radial_segments = 6
		_flame_mesh.rings = 3
	return _flame_mesh


static func _shared_flame_mat() -> StandardMaterial3D:
	if _flame_mat == null:
		_flame_mat = StandardMaterial3D.new()
		_flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_flame_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA




		_flame_mat.albedo_color = Color(2.8, 1.6, 0.6, 1.0)
	return _flame_mat




const BLAST_SOUND: = preload("res://scripts/fx/blast_sound.gd")

func launch(g: Node, by: Node, in_team: int, from: Vector3, dir: Vector3, 
		expect: float = 0.0) -> void :
	NetVehicles.launched(g, NetVehicles.P.HELI_ROCKET, by, in_team, from, dir, expect)
	_game = g
	shooter = by




	_shooter_rid = (by as CollisionObject3D).get_rid() if by is CollisionObject3D\
	else RID()
	team = in_team
	_dir = dir.normalized()
	_speed = SPEED
	_vel = _dir * _speed
	global_position = from

	BLAST_SOUND.trail(g, self)
	_trail_step = maxf(TRAIL_STEP, expect / TRAIL_MAX_PUFFS)
	_trail_girth = TRAIL_GIRTH * _trail_step / TRAIL_STEP
	_build()
	look_at(from + _dir, Vector3.UP)


func _build() -> void :
	_mesh = MeshInstance3D.new()
	_mesh.mesh = _shared_body()
	_mesh.rotation_degrees = Vector3(-90, 0, 0)
	_mesh.material_override = _shared_body_mat()
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh)

	_flame = MeshInstance3D.new()
	_flame.mesh = _shared_flame()
	_flame.material_override = _shared_flame_mat()
	_flame.position = Vector3(0.0, 0.0, 0.3)
	_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_flame)





	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.62, 0.26)
	_light.light_energy = 1.5
	_light.omni_range = 3.6
	_light.shadow_enabled = false
	add_child(_light)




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
		_burst(global_position, Vector3.UP)
		return

	_speed = minf(_speed + ACCEL * delta, MAX_SPEED)
	_fall += GRAVITY * delta
	_vel = _dir * _speed + Vector3.DOWN * _fall
	var step: = _vel * delta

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

	var berm: = TankPit.cut_ray(_game, _ray)
	var _pr: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
	var hit: = space.intersect_ray(_ray)
	if _pr > 0:
		_game._prof_end(&"heli_ray", _pr)
	if not hit.is_empty():
		_lay_trail(global_position, hit.position)
		var _pb: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
		_burst(hit.position, hit.normal, hit.get("collider"))
		if _pb > 0:
			_game._prof_end(&"heli_burst", _pb)
		return
	if berm != Vector3.INF:
		_lay_trail(global_position, berm)
		_burst(berm, - step.normalized(), null)
		return

	_lay_trail(global_position, global_position + step)
	global_position += step
	if _vel.length_squared() > 0.01:
		look_at(global_position + _vel.normalized(), Vector3.UP)


func _lay_trail(from: Vector3, to: Vector3) -> void :
	if _game == null or not _game.has_method("spawn_trail_puff"):
		return
	var seg: = from.distance_to(to)
	_since_puff += seg
	while _since_puff >= _trail_step and seg > 0.001:
		_since_puff -= _trail_step
		var t: = 1.0 - _since_puff / seg
		_game.spawn_trail_puff(from.lerp(to, clampf(t, 0.0, 1.0)), 
			_trail_girth, TRAIL_TINT)


func _burst(at: Vector3, normal: Vector3, body: Object = null) -> void :
	if not live:
		return
	if net_cosmetic:
		live = false
		queue_free()
		return
	live = false
	var n: = normal
	if n.length_squared() < 0.01:
		n = Vector3.UP
	n = n.normalized()
	var centre: = at + n * STANDOFF
	detonated.emit(centre, n)
	if _game != null and body is Vehicle\
	and _game.has_method("spawn_impact_sparks"):
		_game.spawn_impact_sparks(at, _vel.normalized(), n, 0.62)
	if _game != null:

		_game.on_explosion(centre, team, n, 0.86, ExplosionFX.Kind.ROCKET, 0.0, false, true)
		var src: Node = shooter if is_instance_valid(shooter) else null
		_game.apply_blast(centre, team, src, 
			Grenade.LETHAL * LETHAL_F, Grenade.BLAST * BLAST_F, 
			Grenade.MAX_DAMAGE * DAMAGE_F, ARMOUR, null, Soldier.FLING_ROCKET)
	queue_free()
