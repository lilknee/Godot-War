class_name GradRocket
extends Node3D













































const GRAVITY: = 9.8
const RADIUS: = 0.13



const MAX_LIFE: = 16.0








static var life_by_arc: = not UserArgs.args.has("--oldroundlife")
const LIFE_DROP: = 80.0
const LIFE_PAD: = 4.0










const PACE: = 1.3
static var pace_on: = not UserArgs.args.has("--oldroundpace")

var _g: = GRAVITY


static func pace() -> float:
	return PACE if pace_on else 1.0




static func life_for(vel: Vector3, floor_s: float, g: = GRAVITY) -> float:
	if not life_by_arc:
		return floor_s
	return maxf(floor_s, flight_time(vel, LIFE_DROP, g) + LIFE_PAD)














const BOOST_LOOK: = 1.55
const BOOST_FADE: = 0.3









const NOZZLE_Z: = 0.48
const FLAME_LEN: = 5.0
const FLAME_RADIUS: = 0.34

const CORE_LEN: = 0.62







const FLICKER: = 0.26
const FLICKER_HZ_A: = 21.0
const FLICKER_HZ_B: = 13.0





const LIGHT_ENERGY: = 4.4
const LIGHT_RANGE: = 9.0

































const TRAIL_STEP: = 0.6
const TRAIL_MAX_PUFFS: = 170




























const TRAIL_LINGER: = 0.92





















































const TRAIL_TINT: = Color(0.99, 0.68, 0.63, 0.0)









































const GIRTH_PER_STEP: = 1.0
const GIRTH_MIN: = 0.95
const GIRTH_MAX: = 1.9






const LETHAL: = Grenade.LETHAL * 1.35
const BLAST: = Grenade.BLAST * 1.45
const DAMAGE: = Grenade.MAX_DAMAGE * 1.3

const AIR_BURST: = 1.6

signal detonated(where: Vector3, normal: Vector3)




static var live_rounds: Array[GradRocket] = []

var team: = 0
var shooter: Node = null
var live: = true


var net_cosmetic: = false




var coast: = false

var _vel: = Vector3.ZERO
var _game: Node = null



const BLAST_SOUND: = preload("res://scripts/fx/blast_sound.gd")
var _heard: = false
var _life: = 0.0
var _max_life: = MAX_LIFE
var _since_puff: = 0.0
var _trail_step: = TRAIL_STEP
var _trail_girth: = GIRTH_MIN
var _shooter_rid: = RID()
var _mesh: MeshInstance3D
var _flame: MeshInstance3D
var _core: MeshInstance3D
var _light: OmniLight3D
var _ray_query: = PhysicsRayQueryParameters3D.new()
var _ray_exclude: Array[RID] = []





static var _body_mesh: CapsuleMesh = null
static var _body_material: StandardMaterial3D = null
static var _flame_mesh: CylinderMesh = null
static var _flame_material: StandardMaterial3D = null
static var _core_mesh: CylinderMesh = null
static var _core_material: StandardMaterial3D = null












static func solve(from: Vector3, to: Vector3, elev: float) -> Vector3:
	var flat: = Vector3(to.x - from.x, 0.0, to.z - from.z)
	var d: = flat.length()
	if d < 0.01:
		return Vector3.ZERO
	var h: = to.y - from.y
	var dir: = flat / d



	var c: = cos(elev)
	var t: = tan(elev)
	var denom: = 2.0 * c * c * (d * t - h)
	if denom <= 0.001:


		return Vector3.ZERO
	var v: = sqrt(GRAVITY * d * d / denom)
	return dir * (v * c) + Vector3.UP * (v * sin(elev))




static func elevation_for(dist: float, min_r: float, max_r: float, 
		lo: float, hi: float) -> float:
	var f: = clampf(inverse_lerp(min_r, max_r, dist), 0.0, 1.0)
	return lerpf(lo, hi, f)






static func flight_time(vel: Vector3, drop: float, g: = GRAVITY) -> float:

	var vy: = vel.y
	var disc: = vy * vy + 2.0 * g * drop
	if disc < 0.0:
		return 0.0
	return (vy + sqrt(disc)) / g



static func paced_flight(vel: Vector3, drop: float) -> float:
	return flight_time(vel, drop) / pace()


func launch(g: Node, by: Node, in_team: int, from: Vector3, 
		vel: Vector3) -> void :
	NetVehicles.launched(g, _net_kind(), by, in_team, from, vel, 1.0 if coast else 0.0)
	_game = g
	shooter = by




	_shooter_rid = (by as CollisionObject3D).get_rid() if by is CollisionObject3D\
	else RID()
	_ray_exclude.clear()
	if _shooter_rid.is_valid():
		_ray_exclude.append(_shooter_rid)
	team = in_team

	var p: = pace()
	_vel = vel * p
	_g = GRAVITY * p * p
	_max_life = life_for(_vel, MAX_LIFE, _g)
	global_position = from







	var reach: = _vel.length() * flight_time(_vel, 0.0, _g)
	_trail_step = maxf(TRAIL_STEP, reach / TRAIL_MAX_PUFFS)









	_trail_girth = clampf(_trail_step * GIRTH_PER_STEP, GIRTH_MIN, GIRTH_MAX)
	_build_mesh()
	if vel.length_squared() > 0.01:
		look_at(from + vel.normalized(), Vector3.UP)
	live_rounds.append(self)


func _exit_tree() -> void :
	live_rounds.erase(self)







func shot_down(at: Vector3, take: = -1) -> void :
	if not live:
		return
	live = false
	live_rounds.erase(self)



	if ShellAirburst.shot_on and _game != null:
		var src: Node = shooter if is_instance_valid(shooter) else null
		ShellAirburst.shot_down(_game, at, _vel, take if take >= 0 else ShellAirburst.next_take(), not net_cosmetic, src, 
			Vehicle.GRENADE_ARMOUR)
		queue_free()
		return
	air_burst(_game, at, _vel)
	if not net_cosmetic and _game != null and is_inside_tree():
		var q: = PhysicsRayQueryParameters3D.create(at, at + Vector3.DOWN * BLAST, Soldier.LAYER_WORLD)
		q.collide_with_areas = false
		if not get_world_3d().direct_space_state.intersect_ray(q).is_empty():
			blast_at(_game, at, team, shooter if is_instance_valid(shooter) else null, _vel)
	queue_free()





static func air_burst(g: Node, at: Vector3, going: Vector3) -> void :
	if g == null:
		return
	AirburstFX.burst(g, at, AIR_BURST, going)
	var a = g.get("audio")
	if a != null:
		a.play("sam_burst", at, 0.8, 3.0)




func _net_kind() -> int:
	return NetVehicles.P.GRAD


func _build_mesh() -> void :
	_mesh = MeshInstance3D.new()
	_mesh.mesh = _shared_body_mesh()

	_mesh.rotation_degrees = Vector3(-90, 0, 0)
	_mesh.material_override = _shared_body_material()
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh)

	if coast:
		return









	_flame = MeshInstance3D.new()
	_flame.mesh = _shared_flame_mesh()
	_flame.material_override = _shared_flame_material()
	_flame.rotation_degrees = Vector3(90, 0, 0)
	_flame.position = Vector3(0, 0, NOZZLE_Z + FLAME_LEN * 0.5)
	_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_flame)

	_core = MeshInstance3D.new()
	_core.mesh = _shared_core_mesh()
	_core.material_override = _shared_core_material()
	_core.rotation_degrees = Vector3(90, 0, 0)
	_core.position = Vector3(0, 0, NOZZLE_Z + FLAME_LEN * CORE_LEN * 0.5)
	_core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_core)

	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.72, 0.36)
	_light.light_energy = LIGHT_ENERGY
	_light.omni_range = LIGHT_RANGE



	_light.position = Vector3(0, 0, NOZZLE_Z + FLAME_LEN * 0.35)
	add_child(_light)


static func _shared_body_mesh() -> CapsuleMesh:
	if _body_mesh == null:
		_body_mesh = CapsuleMesh.new()
		_body_mesh.radius = RADIUS
		_body_mesh.height = 0.95
		_body_mesh.radial_segments = 8
		_body_mesh.rings = 3
	return _body_mesh


static func _shared_body_material() -> StandardMaterial3D:
	if _body_material == null:
		_body_material = StandardMaterial3D.new()



		_body_material.albedo_color = Color(0.11, 0.115, 0.1)
		_body_material.roughness = 0.72
		_body_material.metallic = 0.25
	return _body_material

















static func _shared_flame_mesh() -> CylinderMesh:
	if _flame_mesh == null:
		_flame_mesh = CylinderMesh.new()



		_flame_mesh.bottom_radius = FLAME_RADIUS
		_flame_mesh.top_radius = FLAME_RADIUS * 0.22
		_flame_mesh.height = FLAME_LEN
		_flame_mesh.radial_segments = 8
		_flame_mesh.rings = 1








		_flame_mesh.cap_top = true
		_flame_mesh.cap_bottom = true
	return _flame_mesh












static func _shared_core_mesh() -> CylinderMesh:
	if _core_mesh == null:
		_core_mesh = CylinderMesh.new()
		_core_mesh.bottom_radius = FLAME_RADIUS * 0.52
		_core_mesh.top_radius = FLAME_RADIUS * 0.1
		_core_mesh.height = FLAME_LEN * CORE_LEN
		_core_mesh.radial_segments = 6
		_core_mesh.rings = 1
		_core_mesh.cap_top = true
		_core_mesh.cap_bottom = true
	return _core_mesh


static func _shared_flame_material() -> StandardMaterial3D:
	if _flame_material == null:
		_flame_material = StandardMaterial3D.new()
		_flame_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_flame_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA





		_flame_material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_flame_material.cull_mode = BaseMaterial3D.CULL_DISABLED
		_flame_material.albedo_color = Color(2.9, 1.3, 0.34, 0.9)
	return _flame_material


static func _shared_core_material() -> StandardMaterial3D:
	if _core_material == null:
		_core_material = StandardMaterial3D.new()
		_core_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_core_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_core_material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_core_material.cull_mode = BaseMaterial3D.CULL_DISABLED
		_core_material.albedo_color = Color(3.4, 2.9, 2.1, 0.95)
	return _core_material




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


	if IndirectReach.edge > 0.0 and IndirectReach.gone(global_position):
		live = false
		queue_free()
		return
	_life += delta
	if _life > _max_life:
		_burst(global_position, Vector3.UP)
		return



	if _life <= BOOST_LOOK:
		_burn(_life)
	elif _flame != null and _flame.visible:
		_flame.visible = false
		_core.visible = false
		_light.light_energy = 0.0



		_light.visible = false

	_vel.y -= _g * delta
	if not _heard:
		_heard = BLAST_SOUND.asked(_game, self, _vel, _g, BLAST_SOUND.Round.TOS
			if _net_kind() == NetVehicles.P.TOS else BLAST_SOUND.Round.GRAD)
	var step: = _vel * delta

	var space: = get_world_3d().direct_space_state
	_ray_query.from = global_position
	_ray_query.to = global_position + step + step.normalized() * RADIUS

	_ray_query.collision_mask = RoofStrike.mask(Soldier.LAYER_WORLD | Soldier.LAYER_SOLDIER, true)
	_ray_query.collide_with_areas = false
	_ray_query.collide_with_bodies = true
	_ray_query.exclude = _ray_exclude


	var _pr: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
	var hit: = space.intersect_ray(_ray_query)
	if _pr > 0:
		_game._prof_end(&"grad_ray", _pr)
	if not hit.is_empty():
		_lay_trail(global_position, hit.position)
		var _pb: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
		_burst(hit.position, hit.normal, hit.get("collider"))
		if _pb > 0:
			_game._prof_end(&"grad_burst", _pb)
		return

	var _pt: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
	_lay_trail(global_position, global_position + step)
	if _pt > 0:
		_game._prof_end(&"grad_trail", _pt)
	global_position += step
	if _vel.length_squared() > 0.01:
		look_at(global_position + _vel.normalized(), Vector3.UP)












func _burn(t: float) -> void :
	if _flame == null:
		return




	var jitter: = sin(t * FLICKER_HZ_A + float(get_instance_id() % 97)) * 0.6 + sin(t * FLICKER_HZ_B + float(get_instance_id() % 31)) * 0.4
	var length: = 1.0 + jitter * FLICKER




	var left: = BOOST_LOOK - t
	if left < BOOST_FADE:
		length *= clampf(left / BOOST_FADE, 0.0, 1.0)
	length = maxf(length, 0.02)



	var width: = lerpf(1.0, length, 0.45)

	_flame.scale = Vector3(width, length, width)
	_flame.position.z = NOZZLE_Z + FLAME_LEN * 0.5 * length
	_core.scale = Vector3(width, length, width)
	_core.position.z = NOZZLE_Z + FLAME_LEN * CORE_LEN * 0.5 * length
	if _light != null:
		_light.light_energy = LIGHT_ENERGY * length
		_light.position.z = NOZZLE_Z + FLAME_LEN * 0.35 * length


func _lay_trail(from: Vector3, to: Vector3) -> void :
	if _game == null or coast:
		return
	var seg: = from.distance_to(to)
	_since_puff += seg
	while _since_puff >= _trail_step and seg > 0.001:
		_since_puff -= _trail_step
		var t: = 1.0 - _since_puff / seg
		_game.spawn_trail_puff(from.lerp(to, clampf(t, 0.0, 1.0)), _trail_girth, 
			TRAIL_TINT, TRAIL_LINGER)





func _burst(at: Vector3, normal: Vector3, on: Object = null) -> void :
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
	var centre: = at + n * Rocket.STANDOFF
	detonated.emit(centre, n)
	if _game:






		var src: Node = shooter if is_instance_valid(shooter) else null





		var roofed: = RoofStrike.is_roof(on, true)
		if roofed:
			blast_at(_game, centre, team, src, _vel)
		_game.on_explosion(centre, team, n, 1.0, ExplosionFX.Kind.ROCKET, 0.0, true)
		if not roofed:
			blast_at(_game, centre, team, src, _vel)
		else:
			RoofStrike.hit(_game, on, at)
	queue_free()








static func blast_at(game, centre: Vector3, in_team: int, src: Node, 
		vel: = Vector3.ZERO) -> void :

	ShellScatter.note(centre)

	RtsAirTask.note_round(centre, in_team, vel)
	if not ArtilleryArmour.on:
		game.apply_blast(centre, in_team, src, LETHAL, BLAST, DAMAGE, 
			Vehicle.GRENADE_ARMOUR, null, Soldier.FLING_ARTILLERY)
		return
	game.apply_blast(centre, in_team, src, LETHAL, BLAST, DAMAGE, 0.0, null, 
		Soldier.FLING_ARTILLERY)
	ArtilleryArmour.burst(game, centre, src, ArtilleryArmour.GRAD_TOUCH, 
		ArtilleryArmour.GRAD_FULL, ArtilleryArmour.GRAD_ZERO, LETHAL, 
		Vehicle.GRENADE_ARMOUR, vel.normalized() if vel.length_squared() > 1e-06 else Vector3.ZERO)
