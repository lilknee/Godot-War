class_name HeavyArtilleryShell
extends Node3D





const GRAVITY: = 9.8
const RADIUS: = 0.16
const MAX_LIFE: = 36.0
const TRAIL_STEP: = 10.0




const PACE: = 2.0

const LETHAL: = Grenade.LETHAL * 3.35
const BLAST: = Grenade.BLAST * 4.2
const DAMAGE: = Grenade.MAX_DAMAGE * 4.6
const ARMOUR: = 330.0



signal detonated(where: Vector3, normal: Vector3)

var team: = 0


var calibre: = 1.0


var howitzer: = false
var shooter: Node = null
var live: = true


var net_cosmetic: = false
var _game: Node = null
var _vel: = Vector3.ZERO


const BLAST_SOUND: = preload("res://scripts/fx/blast_sound.gd")
var _heard: = false
var _life: = 0.0
var _max_life: = MAX_LIFE
var _since_puff: = 0.0
var _shooter_rid: = RID()

var _g: = GRAVITY




var steer_to: Node3D = null
var steer_max: = 0.0
var _steered: = 0.0


const STEER_T: = 3.0
const STEER_RATE: = 25.0




var air: = false
var air_h: = ShellAirburst.HEIGHT


var air_take: = 0

var _spray: = 0

const AIR_LOOK: = 4.0

const AIR_HALVINGS: = 7


static func pace() -> float:
	return PACE if GradRocket.pace_on else 1.0



static func paced_flight(vel: Vector3, drop: float) -> float:
	return GradRocket.flight_time(vel, drop) / pace()


func launch(g: Node, by: Node, in_team: int, from: Vector3, 
		velocity: Vector3) -> void :

	NetVehicles.launched(g, NetVehicles.P.HEAVY, by, in_team, from, velocity, 
		HowitzerFuze.net_code(_steer_net_id(g), air, air_take))
	_game = g
	if air:
		_spray = (hash(from) * 31 + hash(velocity)) & 2147483647
		air_h = ShellAirburst.height(air_take)
		ShellAirburst.warm(g)
	shooter = by
	team = in_team

	var p: = pace()
	_vel = velocity * p
	_g = GRAVITY * p * p


	_max_life = GradRocket.life_for(_vel, MAX_LIFE, _g)
	_shooter_rid = (by as CollisionObject3D).get_rid()\
	if by is CollisionObject3D else RID()
	global_position = from
	_build_mesh()
	if velocity.length_squared() > 0.01:
		look_at(from + velocity.normalized(), Vector3.UP)


func _build_mesh() -> void :
	var streak: = MeshInstance3D.new()
	var body: = CapsuleMesh.new()
	body.radius = RADIUS
	body.height = 1.45
	body.radial_segments = 8
	body.rings = 3
	streak.mesh = body
	streak.rotation_degrees = Vector3(-90, 0, 0)
	var mat: = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(2.7, 1.75, 0.62, 1.0)
	streak.material_override = mat
	streak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(streak)


func _physics_process(delta: float) -> void :

	if net_cosmetic:
		delta = NetCopyClock.step(delta)
	if not live:
		return


	if IndirectReach.edge > 0.0 and IndirectReach.gone(global_position):
		live = false
		queue_free()
		return
	_life += delta
	if _life >= _max_life:
		_burst(global_position, Vector3.UP)
		return
	_vel.y -= _g * delta


	if steer_to != null:
		_steer(delta)
	if not _heard:
		_heard = BLAST_SOUND.asked(_game, self, _vel, _g, BLAST_SOUND.Round.SHELL)
	var step: = _vel * delta

	if air and _vel.y < 0.0 and _air_due(step):
		return

	var q: = PhysicsRayQueryParameters3D.create(global_position, 
		global_position + step + step.normalized() * RADIUS, 
		RoofStrike.mask(Soldier.LAYER_WORLD | Soldier.LAYER_SOLDIER, true))
	q.collide_with_areas = false
	if _shooter_rid.is_valid():
		q.exclude = [_shooter_rid]
	var hit: = get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty():
		_burst(hit.position, hit.normal, hit.get("collider"))
		return
	_lay_wake(global_position, global_position + step)
	global_position += step
	if _vel.length_squared() > 0.01:
		look_at(global_position + _vel.normalized(), Vector3.UP)





func _steer_net_id(g: Node) -> float:
	if net_cosmetic or steer_to == null or not is_instance_valid(steer_to) or g == null:
		return 0.0
	var ngm = g.get("net_game")
	if ngm == null or not ngm.is_live():
		return 0.0
	return float(ngm.id_of(steer_to))




func _steer(delta: float) -> void :
	if not is_instance_valid(steer_to) or _vel.y >= 0.0 or _steered >= steer_max:
		return
	var tp: = steer_to.global_position
	var h: = global_position.y - tp.y
	if h <= 0.0:
		return
	var vd: = - _vel.y
	var t: = ( - vd + sqrt(vd * vd + 2.0 * _g * h)) / _g
	if t <= 0.05 or t > STEER_T:
		return
	var land: = global_position + Vector3(_vel.x, 0.0, _vel.z) * t

	var uv = steer_to.get("velocity")
	if uv is Vector3 and Vector2(uv.x, uv.z).length() < 25.0:
		tp += Vector3(uv.x, 0.0, uv.z) * t
	var err: = Vector3(tp.x - land.x, 0.0, tp.z - land.z)
	var e: = err.length()
	if e < 0.05:
		return
	var take: = minf(e, minf(steer_max - _steered, STEER_RATE * delta))
	_steered += take
	var dv: = err / e * (take / t)
	_vel.x += dv.x
	_vel.z += dv.z


func _lay_wake(from: Vector3, to: Vector3) -> void :
	if _game == null or not _game.has_method("spawn_trail_puff"):
		return
	var span: = from.distance_to(to)
	_since_puff += span
	if _since_puff < TRAIL_STEP:
		return
	_since_puff = fmod(_since_puff, TRAIL_STEP)
	_game.spawn_trail_puff(to)


func _burst(at: Vector3, normal: Vector3, on: Object = null) -> void :
	if not live:
		return
	if net_cosmetic:
		live = false
		queue_free()
		return
	live = false
	var n: = normal.normalized() if normal.length_squared() > 0.01 else Vector3.UP
	var centre: = at + n * 0.9
	detonated.emit(centre, n)
	if _game != null:



		var src: Node = shooter if is_instance_valid(shooter) else null






		RtsAirTask.note_round(centre, team, _vel)
		var roofed: = RoofStrike.is_roof(on, true)


		var k: = calibre

		var reach_k: = SkirmishBalance.gun_blast_k() if howitzer else 1.0
		var harm_k: = SkirmishBalance.gun_damage_k() if howitzer else 1.0
		var lethal: = LETHAL * k * reach_k
		var blast: = BLAST * k * reach_k
		var damage: = DAMAGE * lerpf(1.0, k, 0.7) * harm_k
		var armour: = ARMOUR * k * k * harm_k
		if roofed:
			_game.apply_blast(centre, team, src, lethal, blast, damage, armour, 
				null, Soldier.FLING_ARTILLERY)
		_game.on_explosion(centre, team, n, lerpf(1.0, k, 0.75) * reach_k, 
			ExplosionFX.Kind.HEAVY_ARTILLERY, 8.0)
		if not roofed:
			_game.apply_blast(centre, team, src, lethal, blast, damage, armour, 
				null, Soldier.FLING_ARTILLERY)
		else:
			RoofStrike.hit(_game, on, at)
	queue_free()








func _air_due(step: Vector3) -> bool:
	var end: = global_position + step
	var g_end: = _ground_under(end, step.length())
	if g_end == INF or end.y - g_end > air_h:
		return false
	var a: = 0.0
	var b: = 1.0
	var p: = end
	var g_at: = g_end
	for _i in AIR_HALVINGS:
		var m: = (a + b) * 0.5
		var pm: = global_position + step * m
		var gm: = _ground_under(pm, step.length())
		if gm == INF or pm.y - gm > air_h:
			a = m
		else:
			b = m
			p = pm
			g_at = gm
	_air_burst(p, Vector3(p.x, g_at, p.z))
	return true




func _ground_under(p: Vector3, step_len: float) -> float:
	var q: = PhysicsRayQueryParameters3D.create(p, p + Vector3.DOWN * (air_h + AIR_LOOK + step_len), 
		Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	if _shooter_rid.is_valid():
		q.exclude = [_shooter_rid]
	var hit: = get_world_3d().direct_space_state.intersect_ray(q)
	return INF if hit.is_empty() else float((hit.position as Vector3).y)






func _air_burst(at: Vector3, ground: Vector3) -> void :
	if not live:
		return
	live = false
	global_position = at
	if net_cosmetic:
		ShellAirburst.burst(_game, at, ground, _spray, _vel, false, air_take)
		queue_free()
		return
	detonated.emit(at, Vector3.UP)
	if _game != null and is_instance_valid(_game):
		var src: Node = shooter if is_instance_valid(shooter) else null

		RtsAirTask.note_round(ground, team, _vel)
		var harm_k: = SkirmishBalance.gun_damage_k() if howitzer else 1.0
		ShellAirburst.burst(_game, at, ground, _spray, _vel, true, air_take)
		AirburstHarm.apply(_game as Game, at, ground, src, ARMOUR * calibre * calibre * harm_k)
	queue_free()
