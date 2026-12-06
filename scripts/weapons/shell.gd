class_name Shell
extends Node3D


























const SPEED: = 165.0



const GRAVITY: = 3.0
const RADIUS: = 0.1
const MAX_LIFE: = 6.0




const STANDOFF: = 0.75


const TRAIL_STEP: = 3.5








const RICOCHET_KEEP: = 0.5













const RICOCHET_TRAIL: = 2.0
const RICOCHET_GIRTH: = 1.25










const RICOCHET_PUFFS: = 90












const RICOCHET_SCALE: = 2.6
const RICOCHET_COLOUR: = Color(5.5, 1.9, 0.35, 1.0)
const RICOCHET_LIGHT: = Color(1.0, 0.52, 0.18)





const RICOCHET_LIGHT_ENERGY: = 2.8
const RICOCHET_LIGHT_RANGE: = 5.5




const RICOCHET_SPIN: = 13.0




const RICOCHET_SPARK_STEP: = 7.0



const RICOCHET_SPARK_SIZE: = 0.3









const RICOCHET_LIFE: = 2.5











const RICOCHET_REACH: = Vector2(35.0, 75.0)
const RICOCHET_SOONEST: = 0.45




const RICOCHET_STANDOFF: = 0.6
const RICOCHET_GRACE: = 0.12




const SPARK_SIZE: = 1.0

signal detonated(where: Vector3, normal: Vector3)


static var heavy_bites_on: = not UserArgs.args.has("--oldlightricochet")
var team: = 0
var shooter: Node = null


var _shooter_rid: = RID()
var live: = true


var net_cosmetic: = false

var _vel: = Vector3.ZERO
var _life: = 0.0
var _since_puff: = 0.0
var _game: Node = null



var _bounced: = false


var _skipped: = RID()
var _skipped_t: = 0.0


var _trail_step: = TRAIL_STEP
var _trail_girth: = 1.0
var _dense_left: = 0
var _mat: StandardMaterial3D
var _mesh: MeshInstance3D
var _light: OmniLight3D
var _spin: = 0.0
var _since_spark: = 0.0


var _drop: = GRAVITY




var fuse_after: = 0.0


var blast_k: = 1.0
var armour_k: = 1.0
var _flown: = 0.0
var _ray_query: = PhysicsRayQueryParameters3D.new()
var _ray_exclude: Array[RID] = []




static var _body_mesh: CapsuleMesh = null
static var _body_material: StandardMaterial3D = null


static func prewarm_resources() -> void :
	_shared_body_mesh()
	_shared_body_material()


static func _shared_body_mesh() -> CapsuleMesh:
	if _body_mesh == null:
		_body_mesh = CapsuleMesh.new()
		_body_mesh.radius = RADIUS
		_body_mesh.height = 1.1
		_body_mesh.radial_segments = 6
		_body_mesh.rings = 2
	return _body_mesh


static func _shared_body_material() -> StandardMaterial3D:
	if _body_material == null:
		_body_material = StandardMaterial3D.new()
		_body_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_body_material.albedo_color = Color(2.2, 1.5, 0.7, 1.0)
	return _body_material


func launch(g: Node, by: Node, in_team: int, from: Vector3, dir: Vector3) -> void :
	NetVehicles.launched(g, NetVehicles.P.SHELL, by, in_team, from, dir, fuse_after)
	_game = g
	shooter = by
	_shooter_rid = (by as CollisionObject3D).get_rid() if by is CollisionObject3D\
	else RID()
	team = in_team
	_vel = dir.normalized() * SPEED
	global_position = from
	_build_mesh()
	look_at(from + dir.normalized(), Vector3.UP)





func _build_mesh() -> void :
	var mi: = MeshInstance3D.new()
	mi.mesh = _shared_body_mesh()
	mi.rotation_degrees = Vector3(-90, 0, 0)
	_mat = _shared_body_material()
	mi.material_override = _mat
	_mesh = mi
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)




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

	_vel.y -= _drop * delta
	var step: = _vel * delta


	var fused: = false
	if fuse_after > 0.0:
		var sl: = step.length()
		var left: = fuse_after - _flown
		if left <= sl and sl > 0.0001:
			step *= maxf(left, 0.0) / sl
			fused = true

	_skipped_t = maxf(_skipped_t - delta, 0.0)

	var space: = get_world_3d().direct_space_state
	_ray_query.from = global_position
	_ray_query.to = global_position + step + step.normalized() * RADIUS

	_ray_query.collision_mask = RoofStrike.mask(Soldier.LAYER_WORLD | Soldier.LAYER_SOLDIER, true)
	_ray_query.collide_with_areas = false
	_ray_query.collide_with_bodies = true


	_ray_exclude.clear()
	if _shooter_rid.is_valid():
		_ray_exclude.append(_shooter_rid)

	if _skipped_t > 0.0 and _skipped.is_valid():
		_ray_exclude.append(_skipped)
	_ray_query.exclude = _ray_exclude





	var berm: = TankPit.cut_ray(_game, _ray_query)
	var _pr: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
	var hit: = space.intersect_ray(_ray_query)
	if _pr > 0:
		_game._prof_end(&"shell_ray", _pr)
	if not hit.is_empty():
		_lay_trail(global_position, hit.position)

		var _pd: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
		var _skipped_off: = _deflect(hit)
		if _pd > 0:
			_game._prof_end(&"shell_deflect", _pd)
		if _skipped_off:
			return
		var _pb: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
		_burst(hit.position, hit.normal, hit.get("collider"))
		if _pb > 0:
			_game._prof_end(&"shell_burst", _pb)
		return
	if berm != Vector3.INF:
		_lay_trail(global_position, berm)
		_burst(berm, - step.normalized(), null)
		return
	if fused:


		var air: = global_position + step
		_lay_trail(global_position, air)
		_burst(air - Vector3.UP * STANDOFF, Vector3.UP, null)
		return

	var _pt: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
	_lay_trail(global_position, global_position + step)
	if _pt > 0:
		_game._prof_end(&"shell_trail", _pt)

	_lay_wake(global_position, global_position + step)
	global_position += step
	_flown += step.length()
	if _vel.length_squared() > 0.01:
		look_at(global_position + _vel.normalized(), Vector3.UP)





	if _spin != 0.0 and _mesh != null:
		_mesh.rotate_object_local(Vector3.RIGHT, _spin * delta)







func _lay_wake(from: Vector3, to: Vector3) -> void :
	if _spin == 0.0 or _game == null\
	or not _game.has_method("spawn_impact_sparks"):
		return
	var seg: = from.distance_to(to)
	_since_spark += seg
	while _since_spark >= RICOCHET_SPARK_STEP and seg > 0.001:
		_since_spark -= RICOCHET_SPARK_STEP
		var t: = 1.0 - _since_spark / seg
		var at: = from.lerp(to, clampf(t, 0.0, 1.0))
		var dir: = (to - from).normalized()




		_game.spawn_impact_sparks(at, dir, - dir, RICOCHET_SPARK_SIZE)


func _lay_trail(from: Vector3, to: Vector3) -> void :
	if _game == null or not _game.has_method("spawn_trail_puff"):
		return
	var seg: = from.distance_to(to)
	_since_puff += seg
	while _since_puff >= _trail_step and seg > 0.001:
		_since_puff -= _trail_step
		var t: = 1.0 - _since_puff / seg
		_game.spawn_trail_puff(from.lerp(to, clampf(t, 0.0, 1.0)), _trail_girth)
		if _dense_left > 0:
			_dense_left -= 1
			if _dense_left == 0:
				_trail_step = TRAIL_STEP
				_trail_girth = 1.0













func _deflect(hit: Dictionary) -> bool:
	if net_cosmetic:
		return false
	if _bounced or _game == null:
		return false
	if not _game.has_method("ricochets_on") or not _game.ricochets_on():
		return false
	var hull: = hit.get("collider") as Vehicle
	if hull == null:
		return false



	if heavy_bites_on and shooter != null and is_instance_valid(shooter) and shooter is Vehicle\
	and (shooter as Vehicle).is_tank() and not hull.is_tank():
		return false




	var chance: float = hull.ricochet_chance(global_position)
	if chance <= 0.0 or randf() > chance:
		return false

	_bounced = true



	hull.note_deflection()
	var at: Vector3 = hit.position
	var n: Vector3 = hit.normal
	var incoming: = _vel.normalized()
	var out: = Vehicle.deflect(incoming, n)




	if Vehicle.RICOCHET_BLEED > 0.0:
		hull.take_blast(Vehicle.SHELL_ARMOUR * Vehicle.RICOCHET_BLEED, 
			global_position, true, Vector3.ZERO, incoming)
	if _game.has_method("spawn_impact_sparks"):
		_game.spawn_impact_sparks(at, incoming, n, SPARK_SIZE * 1.3, out)

	_game.on_sound(null, at, Game.Sfx.DEFLECT, true)

	_vel = out * (_vel.length() * RICOCHET_KEEP)


	_trail_step = TRAIL_STEP / RICOCHET_TRAIL
	_trail_girth = RICOCHET_GIRTH
	_dense_left = RICOCHET_PUFFS


	var away: = n.normalized()
	if away.dot(out) < 0.0:
		away = - away
	global_position = at + away * RICOCHET_STANDOFF
	_skipped = hit.get("rid", RID())
	_skipped_t = RICOCHET_GRACE


	_life = maxf(_life, MAX_LIFE - RICOCHET_LIFE)


	var ar = _game.get("arena")
	_drop = maxf(GRAVITY, Vehicle.skip_drop(get_world_3d().direct_space_state, 
		global_position, _vel, _skipped, 
		randf_range(RICOCHET_REACH.x, RICOCHET_REACH.y), RICOCHET_SOONEST, 
		RICOCHET_LIFE, float(ar.half) if ar != null else INF))


	if _mat != null:



		if _mat == _shared_body_material():
			_mat = _mat.duplicate() as StandardMaterial3D
			_mesh.material_override = _mat
		_mat.albedo_color = RICOCHET_COLOUR
	if _mesh != null:



		_mesh.scale = Vector3(RICOCHET_SCALE, 1.0, RICOCHET_SCALE)\
		* Vector3(1.0, RICOCHET_SCALE * 0.55, 1.0)
	_spin = RICOCHET_SPIN



	_light = OmniLight3D.new()
	_light.light_color = RICOCHET_LIGHT
	_light.light_energy = RICOCHET_LIGHT_ENERGY
	_light.omni_range = RICOCHET_LIGHT_RANGE
	_light.shadow_enabled = false
	add_child(_light)
	look_at(global_position + out, Vector3.UP)
	return true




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



	if _game != null and body is Vehicle and _game.has_method("spawn_impact_sparks"):
		_game.spawn_impact_sparks(at, _vel.normalized(), n, SPARK_SIZE)
	if _game != null:





		var src: Node = shooter if is_instance_valid(shooter) else null





		var roofed: = RoofStrike.is_roof(body, true)
		if roofed:
			_blast(centre, src)
		_game.on_explosion(centre, team, n, blast_k, ExplosionFX.Kind.SHELL)
		if not roofed:
			_blast(centre, src, body)
		else:
			RoofStrike.hit(_game, body, at)
	queue_free()


func _blast(centre: Vector3, src: Node, struck: Object = null) -> void :


	if struck is Vehicle and "blast_plate" in _game and Vehicle.HULL_GUNNERY.brawl_on:
		_game.blast_plate = struck
	_game.apply_blast(centre, team, src, Vehicle.SHELL_LETHAL * blast_k, 
		Vehicle.SHELL_BLAST * blast_k, Vehicle.SHELL_DAMAGE, Vehicle.SHELL_ARMOUR * armour_k, 
		null, Soldier.FLING_SHELL)
