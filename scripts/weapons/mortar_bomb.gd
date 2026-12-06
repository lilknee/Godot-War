class_name MortarBomb
extends Node3D



















































const GRAVITY: = 9.8
const RADIUS: = 0.055


const MAX_LIFE: = 18.0


const ELEV_MIN: = deg_to_rad(48.0)
const ELEV_MAX: = deg_to_rad(82.0)




const MIN_RANGE: = 42.0



const ARM_M: = 14.0
static var fuze_arms: bool = not UserArgs.args.has("--oldmortarfuze")

static var duds: = 0
var _flown: = 0.0
const MAX_RANGE: = 210.0






const REACH: = 125.0
static var reach_on: bool = not UserArgs.args.has("--oldmortarreach")
static var reach: float = _reach_arg()


static func _reach_arg() -> float:
	for a in UserArgs.args:
		var s: = str(a)
		if s.begins_with("--mortarreach="):
			return clampf(float(s.get_slice("=", 1)), MIN_RANGE + 10.0, 2000.0)
	return REACH



static func envelope() -> float:
	return reach if reach_on else MAX_RANGE





const TRAIL_STEP: = 3.2
const TRAIL_MAX_PUFFS: = 34
const TRAIL_GIRTH: = 0.42


const TRAIL_TINT: = Color(0.52, 0.5, 0.47, 0.0)





const LETHAL: = Grenade.LETHAL * 1.3
static var blast_k: = 1.0
const BLAST: = Grenade.BLAST * 1.28
const DAMAGE: = Grenade.MAX_DAMAGE * 1.18

const MODEL: = "res://Assets/Mortar team/lowpoly/bomb_60.scn"

signal detonated(where: Vector3, normal: Vector3)

var team: = 0
var shooter: Node = null
var live: = true


var net_cosmetic: = false


var smoke: = false

var take: = -1

var _vel: = Vector3.ZERO
var _game: Node = null


const BLAST_SOUND: = preload("res://scripts/fx/blast_sound.gd")
var _heard: = false
var _life: = 0.0
var _max_life: = MAX_LIFE
var _since_puff: = 0.0
var _trail_step: = TRAIL_STEP
var _shooter_rid: = RID()
var _model: Node3D = null












static func solve(from: Vector3, to: Vector3) -> Vector3:
	var flat: = Vector3(to.x - from.x, 0.0, to.z - from.z)
	var d: = flat.length()
	if d < 0.01:
		return Vector3.ZERO
	var e: = elevation_for(d)
	var h: = to.y - from.y
	var dir: = flat / d
	var c: = cos(e)
	var t: = tan(e)
	var denom: = 2.0 * c * c * (d * t - h)
	if denom <= 0.001:
		return Vector3.ZERO
	var v: = sqrt(GRAVITY * d * d / denom)
	return dir * (v * c) + Vector3.UP * (v * sin(e))





static func elevation_for(dist: float) -> float:
	var f: = clampf(inverse_lerp(envelope(), MIN_RANGE, dist), 0.0, 1.0)
	return lerpf(ELEV_MIN, ELEV_MAX, f)






static func time_of_flight(vel: Vector3, drop: = 0.0) -> float:
	var vy: = vel.y
	var disc: = vy * vy + 2.0 * GRAVITY * drop
	if disc < 0.0:
		return 0.0
	return (vy + sqrt(disc)) / GRAVITY


static func in_range(d: float) -> bool:
	return d >= MIN_RANGE and d <= max_range()






static func max_range() -> float:
	if IndirectReach.mortar > 0.0:
		return IndirectReach.mortar
	return reach if reach_on else MAX_RANGE * IndirectReach.k







static func arc(from: Vector3, to: Vector3, n: = 32) -> PackedVector3Array:
	var out: = PackedVector3Array()
	var v: = solve(from, to)
	if v == Vector3.ZERO:
		return out
	var t_total: = time_of_flight(v, from.y - to.y)
	if t_total <= 0.0:
		return out
	for i in n + 1:
		var t: = t_total * float(i) / float(n)
		out.append(from + v * t + Vector3.DOWN * (0.5 * GRAVITY * t * t))
	return out


func launch(g: Node, by: Node, in_team: int, from: Vector3, vel: Vector3) -> void :
	NetVehicles.launched(g, NetVehicles.P.MORTAR, by, in_team, from, vel, 1.0 if smoke else 0.0)
	_game = g
	shooter = by




	_shooter_rid = (by as CollisionObject3D).get_rid() if by is CollisionObject3D\
	else RID()
	team = in_team
	_vel = vel

	_max_life = GradRocket.life_for(vel, MAX_LIFE)
	global_position = from


	var reach: = vel.length() * time_of_flight(vel)
	_trail_step = maxf(TRAIL_STEP, reach / TRAIL_MAX_PUFFS)
	_build()
	if vel.length_squared() > 0.01:
		look_at(from + vel.normalized(), Vector3.UP)


func _build() -> void :
	var ps: = load(MODEL) as PackedScene
	if ps != null:




		_model = ps.instantiate()
		_model.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		add_child(_model)
		for mi: MeshInstance3D in _all_meshes(_model):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		return



	var mi: = MeshInstance3D.new()
	var body: = CapsuleMesh.new()
	body.radius = RADIUS
	body.height = 0.24
	body.radial_segments = 6
	body.rings = 2
	mi.mesh = body
	mi.rotation_degrees = Vector3(-90, 0, 0)
	var mat: = StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.13, 0.11)
	mat.roughness = 0.7
	mi.material_override = mat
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


	if IndirectReach.edge > 0.0 and IndirectReach.gone(global_position):
		live = false
		queue_free()
		return
	_life += delta
	if _life > _max_life:
		_burst(global_position, Vector3.UP)
		return

	_vel.y -= GRAVITY * delta
	if not _heard:
		_heard = BLAST_SOUND.asked(_game, self, _vel, GRAVITY, BLAST_SOUND.Round.MORTAR)
	var step: = _vel * delta
	var space: = get_world_3d().direct_space_state


	var q: = PhysicsRayQueryParameters3D.create(global_position, 
		global_position + step + step.normalized() * RADIUS, 
		RoofStrike.mask(Soldier.LAYER_WORLD | Soldier.LAYER_SOLDIER))
	q.collide_with_areas = false
	if _shooter_rid.is_valid():
		q.exclude = [_shooter_rid]


	var _pr: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
	var hit: = space.intersect_ray(q)
	if _pr > 0:
		_game._prof_end(&"bomb_ray", _pr)
	if not hit.is_empty():

		if fuze_arms and _flown + global_position.distance_to(hit.position) < ARM_M:
			_lay_trail(global_position, hit.position)
			live = false
			duds += 1
			queue_free()
			return
		_lay_trail(global_position, hit.position)
		var _pb: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
		_burst(hit.position, hit.normal, hit.get("collider"))
		if _pb > 0:
			_game._prof_end(&"bomb_burst", _pb)
		return

	var _pt: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
	_lay_trail(global_position, global_position + step)
	if _pt > 0:
		_game._prof_end(&"bomb_trail", _pt)
	global_position += step
	_flown += step.length()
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
		_game.spawn_trail_puff(from.lerp(to, clampf(t, 0.0, 1.0)), TRAIL_GIRTH, 
			TRAIL_TINT)







func _burst(at: Vector3, normal: Vector3, on: Object = null) -> void :
	if not live:
		return
	if net_cosmetic:
		live = false
		queue_free()
		return
	live = false

	if smoke:
		_smoke_down(at)
		queue_free()
		return
	var n: = normal
	if n.length_squared() < 0.01:
		n = Vector3.UP
	n = n.normalized()
	var centre: = at + n * Rocket.STANDOFF
	detonated.emit(centre, n)
	if _game != null:
		var src: Node = shooter if is_instance_valid(shooter) else null





		var roofed: = RoofStrike.is_roof(on)
		if roofed:
			blast_at(_game, centre, team, src, _vel)
		_game.on_explosion(centre, team, n, 1.0, ExplosionFX.Kind.GRENADE)
		if not roofed:
			blast_at(_game, centre, team, src, _vel)
		else:
			RoofStrike.hit(_game, on, at)
	queue_free()





func _smoke_down(at: Vector3) -> void :
	if _game == null:
		return
	var seat: = at
	if is_inside_tree():
		var q: = PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.4, Vector3(at.x, at.y - 12.0, at.z), 
			RoofStrike.mask(Soldier.LAYER_WORLD))
		q.collide_with_areas = false
		var hit: = get_world_3d().direct_space_state.intersect_ray(q)
		if not hit.is_empty():
			seat = (hit.position as Vector3) + Vector3.UP * 0.05
	if _game.has_method("spawn_trail_puff"):
		for k in 3:
			var a: = float(k) * TAU / 3.0 + randf() * 0.8
			_game.spawn_trail_puff(seat + Vector3(cos(a) * 0.35, 0.15 + 0.12 * float(k), sin(a) * 0.35), 
				0.55, Color(0.56, 0.54, 0.51, 0.0))
	MortarSmoke.burst(_game, seat, team, take)







static func blast_at(game, centre: Vector3, in_team: int, src: Node, 
		vel: = Vector3.ZERO) -> void :

	ShellScatter.note(centre)

	RtsAirTask.note_round(centre, in_team, vel)
	if not ArtilleryArmour.on:
		game.apply_blast(centre, in_team, src, LETHAL * blast_k, BLAST * blast_k, DAMAGE, 
			Vehicle.GRENADE_ARMOUR, null, Soldier.FLING_ROCKET)
		return
	game.apply_blast(centre, in_team, src, LETHAL * blast_k, BLAST * blast_k, DAMAGE, 0.0, null, 
		Soldier.FLING_ROCKET)
	ArtilleryArmour.burst(game, centre, src, ArtilleryArmour.MORTAR_TOUCH, 
		ArtilleryArmour.MORTAR_FULL, ArtilleryArmour.MORTAR_ZERO, LETHAL, 
		Vehicle.GRENADE_ARMOUR, vel.normalized() if vel.length_squared() > 1e-06 else Vector3.ZERO)


static func _all_meshes(n: Node) -> Array:
	var out: Array = []
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		out.append_array(_all_meshes(c))
	return out
