extends RefCounted




















































const AIR_UP: = 0.6


const BASE_UP: = 0.35


const STANDOFF: = 25.0



const FRIEND_PAD: = 1.5



const CARRY: = 18.0

static var trench_on: = not UserArgs.args.has("--notrenchshell")
static var aim_on: = not UserArgs.args.has("--oldmanaim")
static var friend_on: = not UserArgs.args.has("--nofriendcheck")

static var _q: PhysicsRayQueryParameters3D = null




static func dug_in(v: Vehicle, who: Soldier) -> bool:
	if not trench_on or not v.is_tank() or who == null or who.below:
		return false
	var g = v.game
	if g == null:
		return false
	var t = g.get("trench")
	return t != null and (t as TrenchNet).sheltered(who.global_position)




static func sees(v: Vehicle, from: Vector3, who: Soldier) -> bool:
	if v._can_see(from, who):
		return true
	if not dug_in(v, who):
		return false
	if NightSight.k < 1.0 and not NightSight.hull_sees(v, from, who):
		return false
	return _clear(v, from, who.eye_position())



static func air_point(who: Soldier) -> Vector3:
	var f: = who.global_position
	return Vector3(f.x, f.y + TrenchNet.DEPTH + AIR_UP, f.z)





static func aim(v: Vehicle, from: Vector3, who: Soldier) -> Vector3:
	var at: = strike(v, from, who)
	if not aim_on and not dug_in(v, who):
		return at


	if not dug_in(v, who) and not _clear(v, from, at):
		at = strike(v, from, who, false)
	var t: = from.distance_to(at) / Shell.SPEED
	return at + Vector3.UP * (0.5 * Shell.GRAVITY * t * t)




static func strike(v: Vehicle, from: Vector3, who: Soldier, low: = true) -> Vector3:
	if dug_in(v, who):
		return air_point(who)
	if not aim_on:
		return who.chest_position()
	var at: = who.global_position + Vector3.UP * BASE_UP if low else who.chest_position()
	var walk: = Vector3(who._planar_velocity.x, 0.0, who._planar_velocity.z)
	if walk.length_squared() < 0.01:
		return at
	var t: = from.distance_to(at) / Shell.SPEED
	var led: = at + walk * t
	t = from.distance_to(led) / Shell.SPEED
	return at + walk * t



static func fuse(v: Vehicle, from: Vector3, who: Soldier) -> float:
	return from.distance_to(air_point(who)) if dug_in(v, who) else 0.0






static func shot(v: Vehicle, from: Vector3, who: Soldier) -> bool:
	if dug_in(v, who):
		return _clear(v, from, air_point(who))
	if not v._can_see(from, who):
		return false


	if not aim_on:
		return true
	return _clear(v, from, strike(v, from, who)) or _clear(v, from, strike(v, from, who, false))






static func endangers(v: Vehicle, from: Vector3, at: Vector3, carry: = 0.0) -> bool:
	if not friend_on or v.game == null:
		return false
	if near_friend(v, from, at, carry):
		return true
	var q: = _query(v, from, at)
	var hit: Dictionary = v.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return false
	var c = hit.get("collider")
	return c is Vehicle and c != v and (c as Vehicle).team == v.team and not (c as Vehicle).dead







static var brawl_on: bool = not UserArgs.args.has("--oldarmourbrawl")


const HULL_FLOOR: = 6.0





static func point_blank(shell, h: Vehicle, from: Vector3) -> void :
	if brawl_on and is_instance_valid(h) and h.hull_distance(from) <= 0.05:
		shell._burst(from, - (shell._vel as Vector3).normalized(), h)



static func friend_in_line(v: Vehicle, from: Vector3, at: Vector3) -> bool:
	if not friend_on or v.game == null:
		return false
	var hit: Dictionary = v.get_world_3d().direct_space_state.intersect_ray(_query(v, from, at))
	if hit.is_empty():
		return false
	var c = hit.get("collider")
	return c is Vehicle and c != v and (c as Vehicle).team == v.team and not (c as Vehicle).dead



static func hull_floor(v: Vehicle) -> float:
	return minf(v._min_range(), HULL_FLOOR) if brawl_on and v.is_tank() else v._min_range()




static func near_friend(v: Vehicle, from: Vector3, at: Vector3, carry: = 0.0) -> bool:
	if not friend_on or v.game == null:
		return false
	var reach: float = Vehicle.SHELL_LETHAL * 1.6 + FRIEND_PAD
	var dir: = at - from
	dir.y = 0.0
	dir = dir.normalized() if dir.length_squared() > 0.0001 else Vector3.ZERO
	var far: = at + dir * carry
	for h: Vehicle in v.game.vehicles:
		if h == v or not is_instance_valid(h) or h.dead or h.team != v.team:
			continue
		if h.heli != null and h.heli.airborne():
			continue
		var near: = at
		if carry > 0.0:
			near = Geometry3D.get_closest_point_to_segment(h.global_position, at, far)
		if h.hull_distance(near) < reach:
			return true
	return false



static func near_friend_of(v: Vehicle, from: Vector3, who: Soldier) -> bool:
	if not friend_on:
		return false
	return near_friend(v, from, strike(v, from, who), carry_for(v, who))




static func carry_for(v: Vehicle, who: Soldier) -> float:
	return 0.0 if dug_in(v, who) else CARRY





static func standoff(v: Vehicle, at: Vector3, who: Soldier) -> Vector3:
	if not dug_in(v, who):
		return Vector3.INF
	var back: = v.global_position - at
	back.y = 0.0
	if back.length() <= STANDOFF:
		return v.global_position
	return at + back.normalized() * STANDOFF


static func _clear(v: Vehicle, from: Vector3, to: Vector3) -> bool:
	var q: = _query(v, from, to)
	return v.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


static func _query(v: Vehicle, from: Vector3, to: Vector3) -> PhysicsRayQueryParameters3D:
	if _q == null:
		_q = PhysicsRayQueryParameters3D.new()
		_q.collide_with_areas = false
		_q.collide_with_bodies = true
	_q.from = from
	_q.to = to
	_q.collision_mask = Soldier.LAYER_WORLD
	var ex: Array[RID] = [v.get_rid()]
	_q.exclude = ex
	return _q
