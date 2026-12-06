class_name Hellfire
extends Rocket




























const ARMOUR: = 330.0
const LAUNCH_SPEED: = 22.0
const BOOST: = 150.0
const TOP: = 118.0

const TURN: = 2.8



const LOFT_K: = 0.17
const LOFT_MAX: = 16.0
const TERMINAL: = 26.0

const FALL: = 4.5
const LIFE: = 9.0

const BURST_SCALE: = 1.45





const SMOKE_STEP: = 0.55
const SMOKE_GIRTH: = 0.8
const SMOKE_MAX: = 300
const SMOKE_TINT: = Color(0.8, 0.8, 0.79, 0.0)
const SMOKE_LINGER: = 0.85


var guide_to: Node3D = null


var round_mesh: Mesh = null
var round_materials: Array = []
var _guided: = true
var _sag: = 0.0


func launch(g: Node, by: Node, in_team: int, from: Vector3, dir: Vector3, 
		expect: float = 0.0) -> void :
	var tid: = 0
	var ngm = g.get("net_game") if g != null else null
	if ngm != null and guide_to != null and is_instance_valid(guide_to):
		tid = int(ngm.id_of(guide_to))
	NetVehicles.launched(g, NetVehicles.P.HELLFIRE, by, in_team, from, dir, float(tid))
	_game = g
	shooter = by
	_shooter_rid = (by as CollisionObject3D).get_rid() if by is CollisionObject3D\
	else RID()
	team = in_team
	armour = ARMOUR
	_dir = dir.normalized()
	_speed = LAUNCH_SPEED
	_vel = _dir * _speed
	global_position = from

	BLAST_SOUND.trail(g, self)
	_trail_step = maxf(SMOKE_STEP, expect * 1.15 / SMOKE_MAX)
	_launch_step = _trail_step
	_launch_girth = maxf(SMOKE_GIRTH, _trail_step / STEP_PER_GIRTH)
	_trail_girth = _launch_girth
	_build_mesh()
	look_at(from + _dir, Vector3.UP)
	live_rockets.append(self)


func _build_mesh() -> void :
	super._build_mesh()
	if round_mesh != null:
		_mesh.mesh = round_mesh
		_mesh.rotation_degrees = Vector3.ZERO
		_mesh.material_override = null
		for i in round_materials.size():
			if round_materials[i] != null and i < round_mesh.get_surface_count():
				_mesh.set_surface_override_material(i, round_materials[i])

	_flame.position = Vector3(0.0, 0.0, 0.85)
	_flame.scale = Vector3.ONE * 1.25
	_light.light_energy = 3.2


func _deflect(_hit: Dictionary) -> bool:
	return false




func _aim_point() -> Vector3:
	if guide_to == null or not is_instance_valid(guide_to):
		return Vector3.INF
	var at: = guide_to.global_position
	if guide_to is Vehicle:
		var v: = guide_to as Vehicle
		if v.dead and v.heli == null:

			pass
		at.y += Vehicle.HULL[v.kind].y * 0.75
	else:
		at.y += 1.0
	var flat: = Vector2(at.x - global_position.x, at.z - global_position.z).length()
	if flat > TERMINAL:
		at.y += minf(flat * LOFT_K, LOFT_MAX) * clampf((flat - TERMINAL) / TERMINAL, 0.0, 1.0)
	return at


func _laser_on() -> bool:
	if not _guided:
		return false

	if shooter == null or not is_instance_valid(shooter):
		_guided = false
	elif shooter is Vehicle and (shooter as Vehicle).dead:
		_guided = false
	return _guided


func _tick_projectile(delta: float) -> void :
	if not live:
		return
	_life += delta
	if _life > LIFE:
		_burst(global_position, Vector3.UP)
		return
	_speed = minf(_speed + BOOST * delta, TOP)
	var aim: = _aim_point() if _laser_on() else Vector3.INF
	if aim != Vector3.INF:
		var want: = aim - global_position
		if want.length_squared() > 0.01:
			want = want.normalized()
			var ang: = _dir.angle_to(want)
			if ang > 0.0001:
				var axis: = _dir.cross(want)
				if axis.length_squared() < 1e-06:
					axis = Vector3.UP
				_dir = _dir.rotated(axis.normalized(), minf(ang, TURN * delta)).normalized()
		_sag = 0.0
	else:
		_sag += FALL * delta
	_vel = _dir * _speed + Vector3.DOWN * _sag
	var step: = _vel * delta

	var space: = get_world_3d().direct_space_state
	_ray_query.from = global_position
	_ray_query.to = global_position + step + step.normalized() * RADIUS
	_ray_query.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_SOLDIER
	_ray_query.collide_with_areas = false
	_ray_query.collide_with_bodies = true
	_ray_exclude.clear()
	if _shooter_rid.is_valid():
		_ray_exclude.append(_shooter_rid)
	_ray_query.exclude = _ray_exclude

	var berm: = TankPit.cut_ray(_game, _ray_query)
	var hit: = space.intersect_ray(_ray_query)
	if not hit.is_empty():
		_lay_trail(global_position, hit.position)
		_burst(hit.position, hit.normal, hit.get("collider"))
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
	if _game == null:
		return
	var seg: = from.distance_to(to)
	_since_puff += seg
	while _since_puff >= _trail_step and seg > 0.001:
		_since_puff -= _trail_step
		var t: = 1.0 - _since_puff / seg
		_game.spawn_trail_puff(from.lerp(to, clampf(t, 0.0, 1.0)), _trail_girth, 
			SMOKE_TINT, SMOKE_LINGER)


func _burst(at: Vector3, normal: Vector3, body: Object = null) -> void :
	if not live:
		return
	live_rockets.erase(self)
	live = false
	if net_cosmetic:
		queue_free()
		return
	var n: = normal
	if n.length_squared() < 0.01:
		n = Vector3.UP
	n = n.normalized()
	var centre: = at + n * STANDOFF
	detonated.emit(centre, n)
	if _game != null and body is Vehicle and _game.has_method("spawn_impact_sparks"):
		_game.spawn_impact_sparks(at, _vel.normalized(), n, SPARK_SIZE * 1.4)
	if _game:
		_game.on_explosion(centre, team, n, BURST_SCALE, ExplosionFX.Kind.ROCKET)
		var src: Node = shooter if is_instance_valid(shooter) else null
		_game.apply_blast(centre, team, src, Grenade.LETHAL * 1.3, 
			Grenade.BLAST * 1.3, Grenade.MAX_DAMAGE * 1.3, 
			armour, null, Soldier.FLING_ROCKET)
	queue_free()
