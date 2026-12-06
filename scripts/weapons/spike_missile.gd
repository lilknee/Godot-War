class_name SpikeMissile
extends Rocket























const EJECT_SPEED: = 17.0
const IGNITE: = 0.26
const BOOST: = 160.0
const TOP: = 150.0

const TURN: = 2.5


const LOFT_K: = 0.16
const LOFT_MAX: = 30.0
const TERMINAL: = 34.0

const FALL: = 6.0
const LIFE: = 12.0


const HIT_NEAR: = 3.2

const BURST_SCALE: = 1.4

const SMOKE_STEP: = 0.42
const SMOKE_GIRTH: = 1.25
const SMOKE_MAX: = 320
const SMOKE_TINT: = Color(0.84, 0.84, 0.82, 0.0)
const SMOKE_LINGER: = 1.1

const SURVIVE_SHARE: = 0.55


const EJECT_FLAME: = 0.85
const EJECT_SMOKE: = Color(0.88, 0.88, 0.86, 0.0)


static var net_flown: = 0

var guide_to: Node3D = null
var kill_chance: = 0.95


var miss_side: = 0
var _miss_from: = Vector3.ZERO

var crew = null
var _lit: = false
var _sag: = 0.0
var _last_at: = Vector3.INF


func launch(g: Node, by: Node, in_team: int, from: Vector3, dir: Vector3, 
		expect: float = 0.0) -> void :
	var tid: = 0
	var ngm = g.get("net_game") if g != null else null
	if ngm != null and guide_to != null and is_instance_valid(guide_to):
		tid = int(ngm.id_of(guide_to))
	_miss_from = from

	var extra: = float(tid)
	if miss_side != 0 and tid > 0:
		extra = - (float(tid) + (0.25 if miss_side < 0 else 0.75))
	NetVehicles.launched(g, NetVehicles.P.SPIKE, by, in_team, from, dir, extra)
	if net_cosmetic:
		net_flown += 1
	_game = g
	shooter = by
	_shooter_rid = (by as CollisionObject3D).get_rid() if by is CollisionObject3D\
	else RID()
	team = in_team
	armour = 0.0
	guided = true
	_dir = dir.normalized()
	_speed = EJECT_SPEED
	_vel = _dir * _speed
	global_position = from

	BLAST_SOUND.trail(g, self)
	_trail_step = maxf(SMOKE_STEP, expect * 1.2 / SMOKE_MAX)
	_launch_step = _trail_step
	_launch_girth = maxf(SMOKE_GIRTH, _trail_step / STEP_PER_GIRTH)
	_trail_girth = _launch_girth
	_build_mesh()
	look_at(from + _dir, Vector3.UP)
	live_rockets.append(self)


func _build_mesh() -> void :
	super._build_mesh()
	var m: = AtgmLauncher.mesh("Missile")
	if m != null:
		_mesh.mesh = m
		_mesh.rotation_degrees = Vector3.ZERO
		_mesh.material_override = null


	_flame.position = Vector3(0.0, 0.0, 0.48)
	_flame.scale = Vector3.ONE * 1.15
	_flame.visible = false
	_light.light_energy = 3.0
	_light.visible = false


func _deflect(_hit: Dictionary) -> bool:
	return false









static func launch_fx(g: Node, by: Node, muzzle: Vector3, venturi: Vector3, dir: Vector3, 
		ground_y: float, sounds: = true) -> void :
	if g == null:
		return
	var fwd: = dir.normalized() if dir.length_squared() > 1e-06 else Vector3.FORWARD
	var back: = - fwd
	if g.has_method("gun_flash"):
		g.gun_flash(venturi, back, EJECT_FLAME, false)
	if g.has_method("flash_light"):
		g.flash_light(venturi, Color(1.0, 0.82, 0.55), 2.2)
	if g.has_method("spawn_gun_smoke"):
		g.spawn_gun_smoke(venturi, back, 10, 0.9, 5.5, EJECT_SMOKE)
		g.spawn_gun_smoke(muzzle, fwd, 4, 0.45, 3.0, EJECT_SMOKE)
	if g.has_method("spawn_dust"):
		var flat: = Vector3(back.x, 0.0, back.z)
		flat = flat.normalized() if flat.length_squared() > 0.0001 else Vector3.BACK
		var deck: = Vector3(venturi.x, ground_y + 0.05, venturi.z) + flat * 0.9
		var tint: Color = g.ground_dust_tint() if g.has_method("ground_dust_tint")\
		else Color(0.66, 0.58, 0.46, 0.0)
		g.spawn_dust(deck, flat, 6, 0.8, 1.2, tint)
	if not sounds or not g.has_method("on_sound"):
		return
	var man: Soldier = by as Soldier if by is Soldier else null



	g.on_sound(man, muzzle, Game.Sfx.MORTAR, true, -9.0)
	var lit: = muzzle + dir.normalized() * EJECT_SPEED * IGNITE
	var tree: SceneTree = g.get_tree() if g is Node else null
	if tree == null:
		return
	tree.create_timer(IGNITE, false, true).timeout.connect(
		_roar.bind(g, lit))


static func _roar(g_obj: Variant, at: Vector3) -> void :
	if not is_instance_valid(g_obj):
		return
	var g: = g_obj as Node
	if g != null and g.has_method("on_sound"):
		g.on_sound(null, at, Game.Sfx.ROCKET, true, 1.5)


func _ignite() -> void :
	_lit = true
	if _flame != null:
		_flame.visible = true
	if _light != null:
		_light.visible = true
	if _game == null:
		return

	if _game.has_method("gun_flash"):
		_game.gun_flash(global_position - _dir * 0.45, - _dir, 1.3, false)
	if _game.has_method("flash_light"):
		_game.flash_light(global_position, Color(1.0, 0.72, 0.34), 5.0)
	if _game.has_method("spawn_gun_smoke"):
		_game.spawn_gun_smoke(global_position, - _dir, 7, 0.9, 7.0, SMOKE_TINT)




func _aim_point() -> Vector3:
	var at: = _last_at
	if guide_to != null and is_instance_valid(guide_to):
		at = guide_to.global_position
		if miss_side != 0:

			at += miss_offset(guide_to, _miss_from, miss_side)
		elif guide_to is Vehicle:
			var v: = guide_to as Vehicle
			at.y += Vehicle.HULL[v.kind].y * 0.75 if v.kind < Vehicle.HULL.size() else 1.4
		else:
			at.y += 1.0
		_last_at = at
	if at == Vector3.INF:
		return Vector3.INF
	var flat: = Vector2(at.x - global_position.x, at.z - global_position.z).length()
	if flat > TERMINAL:
		at.y += minf(flat * LOFT_K, LOFT_MAX) * clampf((flat - TERMINAL) / TERMINAL, 0.0, 1.0)
	return at






static func miss_offset(hull: Node3D, from: Vector3, side: int) -> Vector3:
	var p: = hull.global_position
	var line: = Vector3(p.x - from.x, 0.0, p.z - from.z)
	if line.length_squared() < 0.01:
		line = Vector3.FORWARD
	line = line.normalized()
	var across: = Vector3( - line.z, 0.0, line.x) * float(signi(side))
	var half: = 2.0
	if hull is Vehicle and (hull as Vehicle).kind >= 0 and (hull as Vehicle).kind < Vehicle.HULL.size():
		var hs: Vector3 = Vehicle.HULL[(hull as Vehicle).kind]
		half = maxf(hs.x, hs.z) * 0.5
	var off: = across * (half + HIT_NEAR + 2.0) - line * 2.0
	if hull is Vehicle and (hull as Vehicle).heli != null:
		off.y = - p.y
	return off


func _tick_projectile(delta: float) -> void :
	if not live:
		return
	_life += delta
	if _life > LIFE:
		_burst(global_position, Vector3.UP)
		return
	if not _lit:

		_sag += 2.5 * delta
		if _life >= IGNITE:
			_ignite()
	else:
		_speed = minf(_speed + BOOST * delta, TOP)
		var aim: = _aim_point()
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
			_sag = maxf(_sag - 6.0 * delta, 0.0)
		else:
			_sag += FALL * delta
	_vel = _dir * _speed + Vector3.DOWN * _sag
	var step: = _vel * delta

	var space: = get_world_3d().direct_space_state
	_ray_query.from = global_position
	_ray_query.to = global_position + step + step.normalized() * RADIUS
	_ray_query.collision_mask = RoofStrike.mask(Soldier.LAYER_WORLD | Soldier.LAYER_SOLDIER, true)
	_ray_query.collide_with_areas = false
	_ray_query.collide_with_bodies = true
	_ray_exclude.clear()
	if _shooter_rid.is_valid():
		_ray_exclude.append(_shooter_rid)
	_ray_query.exclude = _ray_exclude
	var berm: = TankPit.cut_ray(_game, _ray_query)
	var hit: = space.intersect_ray(_ray_query)
	if not hit.is_empty():
		if _lit:
			_lay_trail(global_position, hit.position)
		_burst(hit.position, hit.normal, hit.get("collider"))
		return
	if berm != Vector3.INF:
		_burst(berm, - step.normalized(), null)
		return

	if _lit and is_instance_valid(guide_to) and guide_to is Vehicle\
	and (guide_to as Vehicle).hull_distance(global_position + step) < 0.6:
		_burst(global_position + step, - _dir, guide_to)
		return
	if _lit:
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


	var hull: Vehicle = body as Vehicle if body is Vehicle else null
	if hull == null and is_instance_valid(guide_to) and guide_to is Vehicle\
	and not (guide_to as Vehicle).dead\
	and (guide_to as Vehicle).hull_distance(at) < HIT_NEAR:
		hull = guide_to as Vehicle
	if _game != null and hull != null and _game.has_method("spawn_impact_sparks"):
		_game.spawn_impact_sparks(at, _vel.normalized(), n, SPARK_SIZE * 1.4)
	var killed: = false
	if _game:
		var src: Node = shooter if is_instance_valid(shooter) else null
		var roofed: = RoofStrike.is_roof(body, true)
		if hull != null and not hull.dead:
			killed = _strike(hull, centre, src)
		if roofed:
			_blast(centre, src)
		_game.on_explosion(centre, team, n, BURST_SCALE, ExplosionFX.Kind.ROCKET)
		if not roofed:
			_blast(centre, src)
		else:
			RoofStrike.hit(_game, body, at)
	if crew != null and is_instance_valid(crew) and crew.has_method("missile_ended"):
		crew.missile_ended(killed, hull != null)
	queue_free()





func _strike(v: Vehicle, centre: Vector3, src: Node) -> bool:
	v.hit_by = src
	v.hit_by_ms = SimClock.ms()
	var m: = maxf(v.armour_multiplier(centre), 0.05)
	if randf() < kill_chance:

		v.take_blast(maxf(v.hp, v.max_hp()) * 40.0 / m, centre, false, Vector3.DOWN)
		return v.dead
	var through: = maxf(v.hp, 1.0) * SURVIVE_SHARE
	v.take_blast(through / m, centre, false, Vector3.DOWN)
	return v.dead





func _blast(centre: Vector3, src: Node) -> void :
	_game.apply_blast(centre, team, src, Grenade.LETHAL * 1.2, 
		Grenade.BLAST * 1.25, Grenade.MAX_DAMAGE * 1.25, 
		0.0, null, Soldier.FLING_ROCKET)
