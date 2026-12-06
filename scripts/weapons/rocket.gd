class_name Rocket
extends Node3D























const SPEED: = 16.0
const MAX_SPEED: = 96.0
const ACCEL: = 110.0













const GRAVITY: = 0.45
const RADIUS: = 0.11
const MAX_LIFE: = 12.0












const BURN: = 1.1
const COAST_FALL: = 9.8
const FUSE: = 6.0

const COAST_TRAIL: = Vector2(1.6, 0.55)





const SPREAD: = 0.015
const SPREAD_FEAR: = 0.012
static var old_flight: = UserArgs.args.has("--oldrpgflight")
static var old_aim: = UserArgs.args.has("--oldrpgaim")




const STANDOFF: = 0.85




const TRAIL_STEP: = 0.55





const TRAIL_MAX_PUFFS: = 240




const STEP_PER_GIRTH: = 1.35











const RICOCHET_KEEP: = 0.6












const RICOCHET_TRAIL: = 2.2
const RICOCHET_GIRTH: = 1.5






const RICOCHET_PUFFS: = 110








const RICOCHET_SCALE: = 2.2
const RICOCHET_COLOUR: = Color(2.4, 0.85, 0.22, 1.0)
const RICOCHET_LIGHT: = Color(1.0, 0.46, 0.16)



const RICOCHET_LIGHT_ENERGY: = 2.4
const RICOCHET_LIGHT_RANGE: = 5.0
const RICOCHET_SPIN: = 16.0



const RICOCHET_SPARK_STEP: = 3.6
const RICOCHET_SPARK_SIZE: = 0.26










const RICOCHET_LIFE: = 2.2
const RICOCHET_FALL: = 9.0






const RICOCHET_REACH: = Vector2(25.0, 60.0)
const RICOCHET_SOONEST: = 0.55
const RICOCHET_STANDOFF: = 0.55
const RICOCHET_GRACE: = 0.12


const SPARK_SIZE: = 0.78

signal detonated(where: Vector3, normal: Vector3)

var team: = 0
var shooter: Node = null


var _shooter_rid: = RID()

var _ride_rids: Array[RID] = []
var live: = true


var net_cosmetic: = false

var _from: = Vector3.INF




static var live_rockets: Array[Rocket] = []

var _vel: = Vector3.ZERO
var _speed: = SPEED
var _dir: = Vector3.FORWARD
var _game: Node = null
var _life: = 0.0


var guided: = false



var tow: = false
var _burnt: = false

var _fall: = 0.0
var _since_puff: = 0.0
var _trail_step: = TRAIL_STEP


var _launch_step: = TRAIL_STEP
var _mesh: MeshInstance3D
var _flame: MeshInstance3D
var _light: OmniLight3D


var _bounced: = false



var _tumbling: = false
var _skipped: = RID()
var _skipped_t: = 0.0


var _trail_girth: = 1.0


var _launch_girth: = 1.0
var _dense_left: = 0
var _spin: = 0.0


var _drop: = RICOCHET_FALL
var _since_spark: = 0.0
var _ray_query: = PhysicsRayQueryParameters3D.new()
var _ray_exclude: Array[RID] = []




static var _body_mesh: CapsuleMesh = null
static var _body_material: StandardMaterial3D = null
static var _flame_mesh: SphereMesh = null
static var _flame_material: StandardMaterial3D = null


static func prewarm_resources() -> void :
	_shared_body_mesh()
	_shared_body_material()
	_shared_flame_mesh()
	_shared_flame_material()


static func _shared_body_mesh() -> CapsuleMesh:
	if _body_mesh == null:
		_body_mesh = CapsuleMesh.new()
		_body_mesh.radius = RADIUS
		_body_mesh.height = 0.62
		_body_mesh.radial_segments = 8
		_body_mesh.rings = 3
	return _body_mesh


static func _shared_body_material() -> StandardMaterial3D:
	if _body_material == null:
		_body_material = StandardMaterial3D.new()
		_body_material.albedo_color = Color(0.22, 0.24, 0.2)
		_body_material.roughness = 0.6
		_body_material.metallic = 0.4
	return _body_material


static func _shared_flame_mesh() -> SphereMesh:
	if _flame_mesh == null:
		_flame_mesh = SphereMesh.new()
		_flame_mesh.radius = 0.14
		_flame_mesh.height = 0.28
		_flame_mesh.radial_segments = 6
		_flame_mesh.rings = 3
	return _flame_mesh


static func _shared_flame_material() -> StandardMaterial3D:
	if _flame_material == null:
		_flame_material = StandardMaterial3D.new()
		_flame_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_flame_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_flame_material.albedo_color = Color(2.6, 1.5, 0.55, 1.0)
	return _flame_material




static func flight_time(dist: float) -> float:
	var t_burn: = (MAX_SPEED - SPEED) / ACCEL
	var d_burn: = SPEED * t_burn + 0.5 * ACCEL * t_burn * t_burn
	if dist <= d_burn:

		return ( - SPEED + sqrt(SPEED * SPEED + 2.0 * ACCEL * dist)) / ACCEL
	return t_burn + (dist - d_burn) / MAX_SPEED












static func aim_dir(from: Vector3, to: Vector3, missile: = false) -> Vector3:
	var d: = to - from
	var dist: = d.length()
	if dist < 0.01:
		return Vector3.FORWARD
	var lead: = d
	for _i in 3:
		lead = d + Vector3.UP * drop_at(flight_time(lead.length()), missile)
	return lead.normalized()





static func drop_at(t: float, missile: = false) -> float:
	if missile or old_flight or t <= BURN:
		return 0.5 * GRAVITY * t * t
	var c: = t - BURN
	return 0.5 * GRAVITY * BURN * BURN + GRAVITY * BURN * c + 0.5 * COAST_FALL * c * c





var armour: = Vehicle.ROCKET_ARMOUR




const BLAST_SOUND: = preload("res://scripts/fx/blast_sound.gd")



func launch(g: Node, by: Node, in_team: int, from: Vector3, dir: Vector3, 
		expect: float = 0.0) -> void :
	NetVehicles.launched(g, NetVehicles.P.ROCKET, by, in_team, from, dir, expect)
	_game = g
	shooter = by













	_shooter_rid = (by as CollisionObject3D).get_rid() if by is CollisionObject3D\
	else RID()



	_ride_rids.clear()
	if by is Soldier and is_instance_valid(by) and by.carrier != null\
	and is_instance_valid(by.carrier):
		var hull = by.carrier
		if hull is CollisionObject3D:
			_ride_rids.append((hull as CollisionObject3D).get_rid())
		if hull.get("bay") != null:
			for o in hull.bay.on_top:
				if is_instance_valid(o) and o != by:
					_ride_rids.append(o.get_rid())
	team = in_team

	_from = from


	guided = by is Vehicle or old_flight
	tow = by is Vehicle
	_dir = dir.normalized()
	_speed = SPEED
	_vel = _dir * _speed
	global_position = from

	BLAST_SOUND.trail(g, self)
	_trail_step = maxf(TRAIL_STEP, expect / TRAIL_MAX_PUFFS)
	_launch_step = _trail_step
	_launch_girth = maxf(1.0, _trail_step / STEP_PER_GIRTH)
	_trail_girth = _launch_girth
	_build_mesh()
	look_at(from + _dir, Vector3.UP)
	live_rockets.append(self)


func _exit_tree() -> void :
	live_rockets.erase(self)






func intercepted(at: Vector3) -> void :
	if not live:
		return
	live = false
	live_rockets.erase(self)
	intercept_burst(_game, at, team)
	queue_free()



static func intercept_burst(g: Node, at: Vector3, for_team: int) -> void :
	if g == null:
		return
	if g.has_method("spawn_impact_sparks"):
		g.spawn_impact_sparks(at, Vector3.DOWN, Vector3.UP, SPARK_SIZE * 1.4)
	if g.has_method("on_explosion") and Net.role != Net.Role.CLIENT:


		g.on_explosion(at, for_team, Vector3.UP, 0.45, ExplosionFX.Kind.GRENADE, -6.0)
	if g.has_method("on_sound"):
		g.on_sound(null, at, Game.Sfx.RICOCHET, true)








static var _round_mesh: Mesh = null
static var _round_looked: = false


static func _shared_round_mesh() -> Mesh:
	if _round_looked:
		return _round_mesh
	_round_looked = true
	if not Soldier.weapon_models or not ResourceLoader.exists(Soldier.RPG_MODEL):
		return null
	var packed: = load(Soldier.RPG_MODEL) as PackedScene
	if packed == null:
		return null
	var tube: = packed.instantiate()
	var r: = tube.get_node_or_null("Rocket") as MeshInstance3D
	if r != null:
		_round_mesh = r.mesh
	tube.free()
	return _round_mesh


func _build_mesh() -> void :
	_mesh = MeshInstance3D.new()
	var round_mesh: = _shared_round_mesh()
	if round_mesh != null:
		_mesh.mesh = round_mesh

		_mesh.rotation_degrees = Vector3(0, 180, 0)
	else:
		_mesh.mesh = _shared_body_mesh()

		_mesh.rotation_degrees = Vector3(-90, 0, 0)
		_mesh.material_override = _shared_body_material()
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh)





	_flame = MeshInstance3D.new()
	_flame.mesh = _shared_flame_mesh()
	_flame.material_override = _shared_flame_material()
	_flame.position = Vector3(0, 0, 0.34)
	_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_flame)

	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.62, 0.26)
	_light.light_energy = 2.4
	_light.omni_range = 4.5
	add_child(_light)


	var layer: = TunnelNet.fx_layer(global_position)
	if layer != 1:
		TunnelNet.relayer(_mesh, layer)
		TunnelNet.relayer(_flame, layer)
		TunnelNet.relight(_light, layer)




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
	if _life > _fuse():
		_burst(global_position, Vector3.UP)
		return










	_skipped_t = maxf(_skipped_t - delta, 0.0)



	var fall0: = _fall
	if _tumbling:



		_fall += _drop * delta
		_vel = _dir * _speed + Vector3.DOWN * _fall
	else:
		_speed = minf(_speed + ACCEL * delta, MAX_SPEED)


		var powered: = delta if guided else clampf(BURN - (_life - delta), 0.0, delta)
		_fall += GRAVITY * powered + COAST_FALL * (delta - powered)
		if not guided and not _burnt and _life >= BURN:
			_burn_out()
		_vel = _dir * _speed + Vector3.DOWN * _fall
	var step: = _vel * delta
	if not guided and not _tumbling:
		step += Vector3.UP * (_fall - fall0) * 0.5 * delta

	var space: = get_world_3d().direct_space_state
	_ray_query.from = global_position
	_ray_query.to = global_position + step + step.normalized() * RADIUS

	_ray_query.collision_mask = RoofStrike.mask(Soldier.LAYER_WORLD | Soldier.LAYER_SOLDIER, true)
	_ray_query.collide_with_areas = false
	_ray_query.collide_with_bodies = true



	_ray_exclude.clear()
	if _shooter_rid.is_valid():
		_ray_exclude.append(_shooter_rid)
	if not _ride_rids.is_empty():
		_ray_exclude.append_array(_ride_rids)

	if _skipped_t > 0.0 and _skipped.is_valid():
		_ray_exclude.append(_skipped)
	_ray_query.exclude = _ray_exclude





	var berm: = TankPit.cut_ray(_game, _ray_query)
	var _pr: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
	var hit: = space.intersect_ray(_ray_query)
	if _pr > 0:
		_game._prof_end(&"rocket_ray", _pr)
	if not hit.is_empty():
		_lay_trail(global_position, hit.position)

		if _unarmed(hit.position):
			_dud(hit.position, hit.normal)
			return

		var _pd: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
		var _skipped_off: = _deflect(hit)
		if _pd > 0:
			_game._prof_end(&"rocket_deflect", _pd)
		if _skipped_off:
			return
		var _pb: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
		_burst(hit.position, hit.normal, hit.get("collider"))
		if _pb > 0:
			_game._prof_end(&"rocket_burst", _pb)
		return
	if berm != Vector3.INF:
		_lay_trail(global_position, berm)
		if _unarmed(berm):
			_dud(berm, - step.normalized())
			return
		_burst(berm, - step.normalized(), null)
		return

	var _pt: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
	_lay_trail(global_position, global_position + step)
	if _pt > 0:
		_game._prof_end(&"rocket_trail", _pt)

	_lay_wake(global_position, global_position + step)
	global_position += step




	if _vel.length_squared() > 0.01:
		look_at(global_position + _vel.normalized(), Vector3.UP)



	if _spin != 0.0 and _mesh != null:
		_mesh.rotate_object_local(Vector3.RIGHT, _spin * delta)



func _unarmed(at: Vector3) -> bool:
	return RocketArm.on and not guided and _from != Vector3.INF and at.distance_to(_from) < RocketArm.ARM_M



func _dud(at: Vector3, normal: Vector3) -> void :
	if not live:
		return
	live = false
	live_rockets.erase(self)
	RocketArm.dud(_game, at, _vel.normalized() if _vel.length_squared() > 0.0001 else _dir, normal)
	queue_free()




func _fuse() -> float:
	return MAX_LIFE if guided else FUSE





func _burn_out() -> void :
	_burnt = true
	if _flame != null:
		_flame.visible = false
	if _light != null:
		_light.visible = false
	_launch_step *= COAST_TRAIL.x
	_launch_girth *= COAST_TRAIL.y
	if _dense_left <= 0:
		_trail_step = _launch_step
		_trail_girth = _launch_girth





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
	if _game == null:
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


				_trail_step = _launch_step
				_trail_girth = _launch_girth
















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
	var chance: float = hull.ricochet_chance(global_position)
	if chance <= 0.0 or randf() > chance:
		return false

	_bounced = true



	hull.note_deflection()
	_tumbling = true
	var at: Vector3 = hit.position
	var n: Vector3 = hit.normal
	var incoming: = _vel.normalized()
	var out: = Vehicle.deflect(incoming, n)


	if Vehicle.RICOCHET_BLEED > 0.0:
		hull.take_blast(armour * Vehicle.RICOCHET_BLEED, 
			global_position, true, Vector3.ZERO, incoming)
	if _game.has_method("spawn_impact_sparks"):
		_game.spawn_impact_sparks(at, incoming, n, SPARK_SIZE * 1.2, out)

	_game.on_sound(null, at, Game.Sfx.DEFLECT, true)




	_speed = _vel.length() * RICOCHET_KEEP
	_dir = out
	_fall = 0.0
	_vel = _dir * _speed



	_trail_step = TRAIL_STEP / RICOCHET_TRAIL
	_trail_girth = RICOCHET_GIRTH
	_dense_left = RICOCHET_PUFFS
	var away: = n.normalized()
	if away.dot(out) < 0.0:
		away = - away
	global_position = at + away * RICOCHET_STANDOFF
	_skipped = hit.get("rid", RID())
	_skipped_t = RICOCHET_GRACE
	_life = maxf(_life, _fuse() - RICOCHET_LIFE)


	var ar = _game.get("arena")
	_drop = maxf(RICOCHET_FALL, Vehicle.skip_drop(get_world_3d().direct_space_state, 
		global_position, _vel, _skipped, 
		randf_range(RICOCHET_REACH.x, RICOCHET_REACH.y), RICOCHET_SOONEST, 
		RICOCHET_LIFE, float(ar.half) if ar != null else INF))



	if _flame != null:
		_flame.visible = false





	if _light != null:

		_light.visible = true
		_light.light_color = RICOCHET_LIGHT
		_light.light_energy = RICOCHET_LIGHT_ENERGY
		_light.omni_range = RICOCHET_LIGHT_RANGE
	if _mesh != null:






		if _mesh.mesh != _shared_body_mesh():
			_mesh.mesh = _shared_body_mesh()

			_mesh.rotation_degrees = Vector3(-90, 0, 0)
			_mesh.material_override = _shared_body_material()
		_mesh.scale = Vector3(RICOCHET_SCALE, RICOCHET_SCALE * 0.7, 
			RICOCHET_SCALE)
		var bm: = _mesh.material_override as StandardMaterial3D
		if bm != null:


			if bm == _shared_body_material():
				bm = bm.duplicate() as StandardMaterial3D
				_mesh.material_override = bm


			bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			bm.albedo_color = RICOCHET_COLOUR
	_spin = RICOCHET_SPIN
	look_at(global_position + out, Vector3.UP)
	return true




func _burst(at: Vector3, normal: Vector3, body: Object = null) -> void :
	if not live:
		return
	live_rockets.erase(self)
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
	if _game:

		var src: Node = shooter if is_instance_valid(shooter) else null





		var roofed: = RoofStrike.is_roof(body, true)
		if roofed:
			_blast(centre, src)
		_game.on_explosion(centre, team, n, 1.0, ExplosionFX.Kind.ROCKET)
		if not roofed:
			_blast(centre, src)
		else:
			RoofStrike.hit(_game, body, at)
	queue_free()





func _blast(centre: Vector3, src: Node) -> void :
	_game.apply_blast(centre, team, src, MEN_LETHAL, MEN_BLAST, MEN_DAMAGE, 
		armour, null, Soldier.FLING_ROCKET)





const MEN_LETHAL: = Grenade.LETHAL * 1.15
const MEN_BLAST: = Grenade.BLAST * 1.15
const MEN_DAMAGE: = Grenade.MAX_DAMAGE * 1.2
