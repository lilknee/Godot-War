class_name Grenade
extends Node3D







signal exploded(where: Vector3)

const GRAVITY: = 20.0
const RESTITUTION: = 0.36
const TANGENT_KEEP: = 0.62








const RADIUS: = 0.06
const REST_SPEED: = 0.55





const ROOF_REST_NY: = 0.9




const ROOF_SLIDE_INTO: = 3.0

const ROOF_SLIDE_KEEP: = 0.8

const FUSE: = 3.6






const THROWBACK_MIN_FUSE: = 2.1
const THROWBACK_RANGE: = 3.4



const THROW_CAP: = 17.0



const THROWBACK_CAP: = 15.0

const LETHAL: = 3.0
const BLAST: = 7.0
const MAX_DAMAGE: = 140.0
const SUPPRESS_RADIUS: = 11.0

var team: = 0
var thrower: Node = null
var fuse: = FUSE
var live: = true


var net_cosmetic: = false
var thrown_back: = false





var landed: = false









var lethal: = true




var claimed_by: Node = null
var held_by: Node = null














static var net_catch_on: = not UserArgs.args.has("--nonetcatch")

const NET_SIDE_HIT: = 0.25



const NET_SIDE_KEEP: = 0.6


var net_key: = Vector2i(-9999, -9999)
var _net_pit: Node = null
var _net_section: = -1

static var nets_caught: = 0
static var nets_glanced: = 0

static var last_glance: = Vector3.INF





var hatch: Node = null


var _shaft_to: = INF
var _shaft_at: = Vector3.ZERO



var pinpoint: = false
const PIN_KEEP: = 0.12
const PIN_BOUNCE: = 0.1

var _layer: = 1
var _vel: = Vector3.ZERO
var _spin: = Vector3.ZERO
var _resting: = false
var _game: Node = null
var _mesh: MeshInstance3D
var _flight_query: = PhysicsRayQueryParameters3D.new()


var _rest_on: Object = null




var _rest_held: = false



static var _body_mesh: CapsuleMesh = null
static var _body_material: StandardMaterial3D = null



static var _arc_query: = PhysicsRayQueryParameters3D.new()


static func prewarm_resources() -> void :
	_shared_body_mesh()
	_shared_body_material()


static func _shared_body_mesh() -> CapsuleMesh:
	if _body_mesh == null:
		_body_mesh = CapsuleMesh.new()
		_body_mesh.radius = RADIUS
		_body_mesh.height = RADIUS * 3.4
		_body_mesh.radial_segments = 8
		_body_mesh.rings = 4
	return _body_mesh


static func _shared_body_material() -> StandardMaterial3D:
	if _body_material == null:
		_body_material = StandardMaterial3D.new()
		_body_material.albedo_color = Color(0.16, 0.19, 0.15)
		_body_material.roughness = 0.65
		_body_material.metallic = 0.35
	return _body_material


static func make_arc(from: Vector3, to: Vector3, speed_cap: float = THROW_CAP) -> Vector3:



	return make_arc_at(from, to, 42.0, speed_cap)


static func make_arc_at(from: Vector3, to: Vector3, loft_deg: float, 
		speed_cap: float = THROW_CAP) -> Vector3:
	var d: = to - from
	var flat: = Vector3(d.x, 0.0, d.z)
	var dist: = flat.length()
	if dist < 0.4:
		return Vector3(0, 4.0, 0)
	var dir: = flat / dist

	var a: = deg_to_rad(loft_deg)
	var denom: = 2.0 * pow(cos(a), 2.0) * (dist * tan(a) - d.y)
	if denom <= 0.05:
		return (dir * 0.7 + Vector3.UP * 0.7).normalized() * speed_cap
	var v: = sqrt(GRAVITY * dist * dist / denom)
	v = minf(v, speed_cap)
	return dir * (v * cos(a)) + Vector3.UP * (v * sin(a))














static func max_range(dy: float, speed_cap: float = THROW_CAP) -> float:
	var best: = 0.0
	for deg: float in LOFT_ANGLES:
		var a: = deg_to_rad(deg)
		var vx: = speed_cap * cos(a)
		var vy: = speed_cap * sin(a)


		var disc: = vy * vy + 2.0 * GRAVITY * - dy
		if disc <= 0.0:
			continue
		best = maxf(best, vx * (vy + sqrt(disc)) / GRAVITY)
	return best




static func can_reach(from: Vector3, to: Vector3, speed_cap: float = THROW_CAP) -> bool:
	var d: = to - from
	return Vector3(d.x, 0.0, d.z).length() <= max_range(d.y, speed_cap)







const LOFT_ANGLES: = [42.0, 54.0, 66.0, 76.0]





const LOFT_LOW: = [12.0, 18.0, 26.0]



const LOW_LOFT_BELOW_Y: = -1.0


const ARC_CHECK_TIME: = 0.55
const ARC_STEPS: = 6





const THROW_ACCURACY: = LETHAL










static func best_arc(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3, 
		speed_cap: float = THROW_CAP) -> Vector3:
	var lofts: Array = LOFT_ANGLES
	if from.y < LOW_LOFT_BELOW_Y or under_ceiling(space, from):
		lofts = LOFT_LOW + LOFT_ANGLES
	for deg: float in lofts:
		var v: = make_arc_at(from, to, deg, speed_cap)
		if space == null or (_arc_clear(space, from, v)
				and _descent_clear(space, from, v, to.y)):
			return v
	return Vector3.ZERO



static func impact_point(from: Vector3, vel: Vector3, land_y: float) -> Vector3:
	var dy: = from.y - land_y
	var disc: = vel.y * vel.y + 2.0 * GRAVITY * dy
	if disc <= 0.0:
		return from
	var t: = (vel.y + sqrt(disc)) / GRAVITY
	return Vector3(from.x + vel.x * t, land_y, from.z + vel.z * t)












static func predict_throw(space: PhysicsDirectSpaceState3D, from: Vector3, 
		to: Vector3, speed_cap: float = THROW_CAP) -> Vector3:
	var v: = best_arc(space, from, to, speed_cap)
	if v == Vector3.ZERO:
		return Vector3.INF
	return impact_point(from, v, to.y)








static func clear_arc(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3, 
		speed_cap: float = THROW_CAP) -> Vector3:
	var v: = best_arc(space, from, to, speed_cap)
	if v != Vector3.ZERO:
		return v
	return make_arc_at(from, to, LOFT_LOW[0] if from.y < LOW_LOFT_BELOW_Y or under_ceiling(space, from)
		else LOFT_ANGLES[0], speed_cap)








const CEILING_PROBE: = 1.3
static var _up_query: = PhysicsRayQueryParameters3D.new()


static func under_ceiling(space: PhysicsDirectSpaceState3D, from: Vector3) -> bool:
	if space == null:
		return false
	_up_query.from = from
	_up_query.to = from + Vector3.UP * CEILING_PROBE
	_up_query.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_ROOF
	_up_query.collide_with_areas = false
	_up_query.collide_with_bodies = true
	return not space.intersect_ray(_up_query).is_empty()






static func _arc_clear(space: PhysicsDirectSpaceState3D, from: Vector3, 
		vel: Vector3) -> bool:
	var prev: = from
	for i in range(1, ARC_STEPS + 1):
		var t: = ARC_CHECK_TIME * float(i) / float(ARC_STEPS)
		var p: = from + vel * t - Vector3.UP * (0.5 * GRAVITY * t * t)
		_arc_query.from = prev
		_arc_query.to = p
		_arc_query.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_ROOF
		_arc_query.collide_with_areas = false
		_arc_query.collide_with_bodies = true
		if not space.intersect_ray(_arc_query).is_empty():
			return false
		prev = p
	return true




const DESCENT_STEPS: = 4












static func _descent_clear(space: PhysicsDirectSpaceState3D, from: Vector3, 
		vel: Vector3, land_y: float) -> bool:
	var disc: = vel.y * vel.y + 2.0 * GRAVITY * (from.y - land_y)
	if disc <= 0.0:
		return true
	var t_land: = (vel.y + sqrt(disc)) / GRAVITY
	if t_land <= ARC_CHECK_TIME:
		return true
	var t0: = ARC_CHECK_TIME
	var prev: = from + vel * t0 - Vector3.UP * (0.5 * GRAVITY * t0 * t0)
	for i in range(1, DESCENT_STEPS + 1):
		var t: = lerpf(t0, t_land, float(i) / float(DESCENT_STEPS))
		var p: = from + vel * t - Vector3.UP * (0.5 * GRAVITY * t * t)
		_arc_query.from = prev
		_arc_query.to = p
		_arc_query.collision_mask = Soldier.LAYER_ROOF
		_arc_query.collide_with_areas = false
		_arc_query.collide_with_bodies = true
		if not space.intersect_ray(_arc_query).is_empty():
			return false
		prev = p
	return true



static func _is_roof(c: Object) -> bool:
	var co: = c as CollisionObject3D
	return co != null and (co.collision_layer & Soldier.LAYER_ROOF) != 0


func launch(g: Node, by: Node, in_team: int, from: Vector3, vel: Vector3, 
		remaining: float = FUSE) -> void :
	_game = g
	thrower = by
	team = in_team
	fuse = remaining
	_vel = vel
	global_position = from
	_spin = Vector3(randf_range(-9, 9), randf_range(-9, 9), randf_range(-9, 9))
	_build_mesh()


	if _game != null and not _game.grenades.has(self):
		_game.grenades.append(self)


func _build_mesh() -> void :
	_mesh = MeshInstance3D.new()
	_mesh.mesh = _shared_body_mesh()
	_mesh.material_override = _shared_body_material()
	add_child(_mesh)








	_layer = 1
	sync_storey()





func sync_storey() -> void :
	var layer: = TunnelNet.fx_layer(global_position)
	if layer == _layer or _mesh == null:
		return
	_layer = layer
	TunnelNet.relayer(_mesh, layer)






func _through_hatch() -> void :
	if hatch == null or not is_instance_valid(hatch):
		hatch = null
		return
	var hole: Vector3 = hatch.global_position
	if _vel.y >= 0.0 or global_position.y > hole.y + 0.45:
		return
	if Vector2(global_position.x - hole.x, global_position.z - hole.z).length() > TunnelEntrance.HATCH * 0.5 + 0.2:


		if global_position.y < hole.y + 0.2:
			hatch = null
		return






	if HatchHole.on:
		_shaft_to = minf(hole.y - Arena.DECK_T - 0.25, TunnelNet.BELOW_Y - 0.3)
		_shaft_at = Vector3(hole.x, 0.0, hole.z)
		_vel = Vector3(_vel.x * 0.25, minf(_vel.y, -1.2), _vel.z * 0.25)
		_spin *= 0.6
		hatch = null
		return


	global_position = Vector3(hole.x, minf(hole.y - Arena.DECK_T - 0.25, TunnelNet.BELOW_Y - 0.3), hole.z)
	_vel = Vector3(0.0, minf(_vel.y, -2.0), 0.0)
	_spin *= 0.4
	hatch = null
	sync_storey()




func _physics_process(delta: float) -> void :
	if net_cosmetic:
		return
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

	fuse -= delta
	if fuse <= 0.0:
		var _pe: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
		explode()
		if _pe > 0:
			_game._prof_end(&"nade_explode", _pe)
		return



	if held_by != null:
		if not is_instance_valid(held_by) or held_by.dead or held_by.downed:
			held_by = null
			claimed_by = null
			_resting = false
		else:
			global_position = held_by.grenade_hand_position()
			_mesh.rotate_x(3.0 * delta)
			return

	if _resting:






		if on_net():
			if not _net_gone():
				return
			_leave_net()
			_resting = false
		elif _rest_held and not is_instance_valid(_rest_on):
			_resting = false
			_rest_held = false
			_rest_on = null
		else:
			return

	_vel.y -= GRAVITY * delta
	if hatch != null:
		_through_hatch()
	var step: = _vel * delta


	if _shaft_to != INF:
		var p: = global_position + step
		var k: = 1.0 - exp(-9.0 * delta)
		p.x = lerpf(p.x, _shaft_at.x, k)
		p.z = lerpf(p.z, _shaft_at.z, k)
		global_position = p
		_mesh.rotate_x(_spin.x * delta)
		_mesh.rotate_z(_spin.z * delta)
		if p.y <= _shaft_to:
			_shaft_to = INF
			_vel = Vector3(0.0, _vel.y, 0.0)
		sync_storey()
		return


	if net_catch_on and _vel.y < 0.0 and _game != null and _net_catch(step):
		return
	var space: = get_world_3d().direct_space_state
	_flight_query.from = global_position
	_flight_query.to = global_position + step + step.normalized() * RADIUS

	_flight_query.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_ROOF
	_flight_query.collide_with_areas = false
	_flight_query.collide_with_bodies = true
	var _pr: int = _game._prof_begin() if Game.prof_statics and _game is Game else 0
	var hit: = space.intersect_ray(_flight_query)
	if _pr > 0:
		_game._prof_end(&"nade_ray", _pr)

	if hit.is_empty():
		global_position += step
		_mesh.rotate_x(_spin.x * delta)
		_mesh.rotate_z(_spin.z * delta)
		return



	landed = true
	var n: Vector3 = hit.normal
	global_position = hit.position + n * RADIUS
	var into: = n * _vel.dot(n)
	var along: = _vel - into



	var pitch: = n.y < ROOF_REST_NY and _is_roof(hit.get("collider"))
	var sliding: = pitch and into.length() < ROOF_SLIDE_INTO
	if sliding:
		_vel = along * ROOF_SLIDE_KEEP
	elif pinpoint and n.y > 0.6:
		_vel = along * PIN_KEEP - into * PIN_BOUNCE
	else:
		_vel = along * TANGENT_KEEP - into * RESTITUTION
	_spin *= 0.55





	if _game and not sliding and into.length() > 1.2:
		_game.on_sound(null, global_position, Game.Sfx.NADE_LAND)

	if not pitch and _vel.length() < REST_SPEED and n.y > 0.6:
		_vel = Vector3.ZERO
		_resting = true
		_rest_on = hit.get("collider")
		_rest_held = true
		global_position.y = hit.position.y + RADIUS




func _net_catch(step: Vector3) -> bool:
	var a: = global_position
	var b: = a + step
	var tn = _game.get("trench")
	if tn != null and not tn.netting.is_empty():
		var k: Vector2i = tn.net_hit(a, b)
		if k != TrenchNet.NONE:
			var at: Vector3 = tn.net_hit_point
			var cy: float = tn.nets().cloth_y(k, at)
			if not is_nan(cy) and at.y < cy - NET_SIDE_HIT:
				_off_the_side(at)
			else:
				_lie_on_net(at, k, null, -1)
			return true
	if _game.has_method("pit_net_hit"):
		var pit = _game.pit_net_hit(a, b)
		if pit != null:
			_lie_on_net(pit.net_hit_point, TrenchNet.NONE, pit, int(pit.net_hit_section))
			return true
	return false



func _lie_on_net(at: Vector3, key: Vector2i, pit: Node, section: int) -> void :
	landed = true
	global_position = at + Vector3.UP * RADIUS
	_vel = Vector3.ZERO
	_spin = Vector3.ZERO
	_resting = true
	_rest_on = null
	_rest_held = false
	net_key = key
	_net_pit = pit
	_net_section = section
	nets_caught += 1

	_game.on_sound(null, global_position, Game.Sfx.NADE_LAND)




func _off_the_side(at: Vector3) -> void :
	landed = true
	var flat: = Vector3(_vel.x, 0.0, _vel.z)
	if flat.length_squared() > 0.0001:
		global_position = Vector3(at.x, global_position.y, at.z) - flat.normalized() * RADIUS * 2.0
	_vel = Vector3( - _vel.x * NET_SIDE_KEEP, minf(_vel.y, 0.0) * 0.5, - _vel.z * NET_SIDE_KEEP)
	_spin *= 0.55
	nets_glanced += 1
	last_glance = at



func on_net() -> bool:
	return net_key != TrenchNet.NONE or _net_pit != null



func _net_gone() -> bool:
	if _net_pit != null:
		return not is_instance_valid(_net_pit) or not _net_pit.net_covers(global_position)
	var tn = _game.get("trench") if _game != null else null
	return tn == null or not tn.netting.has(net_key)


func _leave_net() -> void :
	net_key = TrenchNet.NONE
	_net_pit = null
	_net_section = -1







func can_throw_back(by: Node = null) -> bool:
	if not live or thrown_back or not lethal or on_net():
		return false



	if claimed_by != null and claimed_by != by:
		if is_instance_valid(claimed_by) and claimed_by.throwing:
			return false
		claimed_by = null
	return fuse > THROWBACK_MIN_FUSE



func claim(by: Node) -> void :
	claimed_by = by



func pick_up(by: Node) -> void :
	held_by = by
	claimed_by = by
	_resting = false
	_rest_on = null
	_rest_held = false
	_vel = Vector3.ZERO


func throw_back(by: Node, in_team: int, to: Vector3) -> void :
	thrown_back = true
	thrower = by
	team = in_team
	landed = false
	held_by = null
	claimed_by = null
	_resting = false
	_rest_on = null
	_rest_held = false



	var from: Vector3 = by.throw_release_point(to) if by != null\
	and by.has_method("throw_release_point") else global_position + Vector3.UP * 0.15
	global_position = from
	_vel = clear_arc(get_world_3d().direct_space_state, from, to, THROWBACK_CAP)


func explode() -> void :
	if net_cosmetic:
		return
	if not live:
		return
	live = false
	held_by = null
	claimed_by = null
	exploded.emit(global_position)
	var at: = global_position

	if _game:
		_game.on_explosion(at, team, Vector3.UP, 1.0, ExplosionFX.Kind.GRENADE)







		var src: Node = thrower if is_instance_valid(thrower) else null
		_game.apply_blast(at, team, src, LETHAL, BLAST, MAX_DAMAGE, 
			Vehicle.GRENADE_ARMOUR)



		if _net_pit != null and is_instance_valid(_net_pit) and _net_section >= 0:
			_net_pit.tear_net(_net_section)

	queue_free()
