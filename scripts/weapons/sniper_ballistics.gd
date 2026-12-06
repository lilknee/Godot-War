class_name SniperBallistics
extends Node






















































const PATH: = "res://scripts/weapons/sniper_ballistics.gd"

const SCOPE_PATH: = "res://scripts/weapons/scope_view.gd"
const ROUND_MEET: = preload("res://scripts/units/round_meet.gd")

const FAR_FIRE: = preload("res://scripts/ai/far_fire.gd")

static var on: = not UserArgs.args.has("--nosniperdrop")


const MV: = 900.0
const DRAG: = 0.00063
const G: = 9.81

const MAX_T: = 2.5

const WIND_MS: = 8.0


const RANGE_ERR: = 0.015
const RANGE_ERR_ALONE: = 0.06
const WIND_ERR: = 0.4
const WIND_ERR_ALONE: = 1.2

const SPOTTER_NEAR: = 20.0


const RIFLE_SPREAD: = 8e-05

const ZERO_STEP: = 25.0
const ZERO_MIN: = 100.0
const ZERO_MAX: = 1400.0


static var _node = null

static var flown: = 0
static var landed: = 0
static var hits: = 0

var game = null
var _flights: Array = []





static func tof(x: float) -> float:
	return (exp(DRAG * x) - 1.0) / (DRAG * MV)



static func travel(t: float) -> float:
	return log(1.0 + DRAG * MV * t) / DRAG



static func speed_at(t: float) -> float:
	return MV / (1.0 + DRAG * MV * t)




static func drop(x: float, cos_a: = 1.0) -> float:
	var t: = tof(x)
	return G * cos_a * (t * t * 0.25 + (t - x / MV) / (2.0 * DRAG * MV))




static func lag(x: float) -> float:
	return tof(x) - x / MV




static func zero_angle(z: float) -> float:
	z = clampf(z, ZERO_STEP, ZERO_MAX)
	return atan(drop(z) / z)




static func hold_mils(x: float, zero: float) -> float:
	x = maxf(x, 1.0)
	return (atan(drop(x) / x) - zero_angle(zero)) * 1000.0



static func wind_now() -> Vector3:
	var s: float = Weather.strength * WIND_MS
	if s <= 0.0:
		return Vector3.ZERO
	var d: Vector2 = Weather.dir()
	return Vector3(d.x, 0.0, d.y) * s * Weather.gust(float(SimClock.ms()) * 0.001)



static func raise(d: Vector3, a: float) -> Vector3:
	var up: = Vector3.UP - d * d.y
	if up.length_squared() < 1e-06:
		return d
	return (d + up.normalized() * tan(a)).normalized()




static func at_time(o: Vector3, d: Vector3, wind: Vector3, t: float) -> Vector3:
	var x: = travel(t)
	var up: = Vector3.UP - d * d.y
	up = up.normalized() if up.length_squared() > 1e-06 else Vector3.UP
	var cos_a: = sqrt(maxf(0.0, 1.0 - d.y * d.y))
	var lag_t: = t - x / MV
	var fall: = G * cos_a * (t * t * 0.25 + lag_t / (2.0 * DRAG * MV))
	return o + d * x - up * fall + (wind - d * wind.dot(d)) * lag_t







static func lay(s: Soldier, origin: Vector3, at: Vector3) -> Vector3:
	var line: = at - origin
	var r: = line.length()
	if r < 1.0:
		return at
	var d: = line / r
	if s.recon_round:

		return origin + raise(d, zero_angle(s.recon_zero)) * r
	var spotted: = _spotted(s)
	var est: = maxf(r * (1.0 + randfn(0.0, RANGE_ERR if spotted else RANGE_ERR_ALONE)), 1.0)
	var t: = tof(est)

	var mark: = at + _mark_velocity(s, at) * t
	d = (mark - origin).normalized()

	var we: = WIND_ERR if spotted else WIND_ERR_ALONE
	var w: = wind_now() + Vector3(randfn(0.0, we), 0.0, randfn(0.0, we))
	mark -= (w - d * w.dot(d)) * (t - est / MV)

	d = (mark - origin).normalized()
	var cos_a: = sqrt(maxf(0.0, 1.0 - d.y * d.y))
	return origin + raise(d, atan(drop(est, cos_a) / est)) * r






const MARK_TURN: = 0.06
const MARK_GAP: = 4000


static func held_on(s: Soldier, at: Vector3) -> float:
	var line: = at - s.global_position
	if line.length_squared() < 0.01:
		return 0.0
	line = line.normalized()
	var now: = SimClock.ms()
	if s.mark_line == Vector3.ZERO or now - s.mark_asked_ms > MARK_GAP\
	or s.mark_line.angle_to(line) > MARK_TURN:
		s.mark_ms = now
	s.mark_line = line
	s.mark_asked_ms = now
	return float(now - s.mark_ms) * 0.001




const HURRY_NEAR: = 30.0
const HURRY_SUPPRESSED: = 0.3


static func hurried(s: Soldier) -> bool:
	if s.suppression > HURRY_SUPPRESSED:
		return true
	var g = s.game
	if g == null or not g.has_method("enemies_near_into"):
		return false
	for e in g.enemies_near_into(s.team, s.global_position, HURRY_NEAR, []):
		if is_instance_valid(e) and not e.dead and not e.downed\
		and e.global_position.distance_squared_to(s.global_position) < HURRY_NEAR * HURRY_NEAR:
			return true
	return false



static func _spotted(s: Soldier) -> bool:
	var t = s.recon_team
	if t == null or not is_instance_valid(t):
		return false
	var o = t.spotter if t.sniper == s else t.sniper
	return o != null and is_instance_valid(o) and not o.dead and not o.downed\
	and o.global_position.distance_squared_to(s.global_position) < SPOTTER_NEAR * SPOTTER_NEAR




static func _mark_velocity(s: Soldier, at: Vector3) -> Vector3:
	var g = s.game
	if g == null or not g.has_method("enemies_near_into"):
		return Vector3.ZERO
	var best = null
	var best_d: = 4.0
	for e in g.enemies_near_into(s.team, at, 2.5, []):
		if not is_instance_valid(e) or e.dead:
			continue
		var dd: = Vector2(e.global_position.x - at.x, e.global_position.z - at.z).length_squared()
		if dd < best_d:
			best_d = dd
			best = e
	if best == null:
		return Vector3.ZERO
	var v: Vector3 = best._planar_velocity
	return Vector3(v.x, 0.0, v.z)






static func launch(s: Soldier, origin: Vector3, dir: Vector3, from: Vector3) -> void :
	var g = s.game
	if g == null:
		return
	var n = _node
	if n == null or not is_instance_valid(n) or n.game != g:
		n = load(PATH).new()
		n.name = "SniperRounds"
		n.game = g
		g.add_child(n)
		_node = n


	var ex: Array[RID] = [s.get_rid()]
	var t = s.recon_team
	if t != null and is_instance_valid(t):
		for m in [t.sniper, t.spotter]:
			if m != null and is_instance_valid(m) and m != s:
				ex.append((m as Soldier).get_rid())
	n._flights.append({"o": origin, "d": dir, "w": wind_now(), "t": 0.0, "at": origin, 
		"s": s, "ex": ex, "team": s.team, "cls": s.cls, "from": from, 
		"scope": s.recon_round})
	n.set_physics_process(true)
	flown += 1



static func in_air() -> int:
	var n = _node
	return n._flights.size() if n != null and is_instance_valid(n) else 0




static func flight_of(s: Soldier) -> Dictionary:
	var n = _node
	if n == null or not is_instance_valid(n):
		return {}
	for i in range(n._flights.size() - 1, -1, -1):
		var f: Dictionary = n._flights[i]
		if f.s == s:
			return f
	return {}


func _ready() -> void :
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _physics_process(delta: float) -> void :
	if _flights.is_empty():
		set_physics_process(false)
		return
	var t0: int = game._prof_begin() if game != null else 0
	var space: = get_viewport().world_3d.direct_space_state
	var i: = 0
	while i < _flights.size():
		if _fly(_flights[i], delta, space):
			_flights.remove_at(i)
		else:
			i += 1
	if game != null:
		game._prof_end(&"sniper_rounds", t0)



func _fly(f: Dictionary, delta: float, space: PhysicsDirectSpaceState3D) -> bool:
	var t: float = float(f.t) + delta
	var p0: Vector3 = f.at
	var p1: = at_time(f.o, f.d, f.w, t)
	f.t = t
	f.at = p1
	var q: = PhysicsRayQueryParameters3D.create(p0, p1, 
		Soldier.LAYER_WORLD | Soldier.LAYER_SOLDIER, f.ex)
	q.collide_with_areas = false
	var res: = space.intersect_ray(q)
	var seg: = p1 - p0
	var along: Vector3 = seg.normalized() if seg.length_squared() > 1e-08 else f.d
	if not res.is_empty():
		res = ROUND_MEET.resolve(space, q, res, along)
	if not res.is_empty():
		_land(f, res, along)
		return true
	if t >= MAX_T or p1.y < -80.0:
		if FAR_FIRE.enabled:
			_spent(f)
		return true
	return false








func _spent(f: Dictionary) -> void :
	var s = f.s
	var shooter: Soldier = s if s != null and is_instance_valid(s) else null
	if game != null:
		game._trace_shot(f.team, f.cls, shooter, f.from, f.at, null, Vector3.UP, false, 
			false, false, 2)
	if shooter != null:
		shooter.fired.emit(shooter, f.from, f.at, null)
	if bool(f.scope) and shooter != null:
		load(SCOPE_PATH).round_landed(shooter, f.at, false)




func _land(f: Dictionary, res: Dictionary, along: Vector3) -> void :
	landed += 1
	var s = f.s
	var shooter: Soldier = s if s != null and is_instance_valid(s) else null
	var team: int = f.team
	var cls: SoldierClass = f.cls
	var end: Vector3 = res.position
	var normal: Vector3 = res.normal
	var victim: Node = null
	var airframe: Vehicle = null
	var did_hit: = true
	var c = res.collider

	if c is Soldier and not c.dead and not c.in_melee and not c.surrendered:
		victim = c
	elif c is Vehicle and c.heli != null and not c.dead:
		var on_it: Vector3 = c.airframe_strike(f.o, end)
		if on_it == Vector3.INF:
			did_hit = false
		else:
			airframe = c
			end = on_it
	var hit_him: = victim != null and (victim as Soldier).team != team
	if hit_him:
		hits += 1
		(victim as Soldier).take_damage(cls.damage, shooter)
	if airframe != null and airframe.team != team:
		airframe.take_fire(cls.air_damage, f.o)
	if game != null:
		game._trace_shot(team, cls, shooter, f.from, end, victim, normal, did_hit, false, 
			airframe != null, 2)
	if shooter != null:
		shooter.fired.emit(shooter, f.from, end, victim)


	if airframe == null and did_hit and game != null:
		var au = game.get("audio")
		if au != null and au.gunfire != null:
			au.gunfire.impact(end)

	if bool(f.scope) and shooter != null:
		load(SCOPE_PATH).round_landed(shooter, end, hit_him)
