class_name GunZeroing
extends RefCounted



























enum Phase{RANGING, ZEROED, MOVING, REZERO}

static var enabled: bool = not UserArgs.args.has("--oldgunzero")


const MOVING_SPEED: = 1.2

const STILL_S: = 1.5

const MOVED: = 6.0

const FIRST_NEED: = 3

const REZERO_NEED: = [1, 1, 1, 2, 2, 2, 3]

const MOVING_NEED: = Vector2i(2, 4)

const BRACKET: = [Vector2(24.0, 34.0), Vector2(10.0, 16.0)]

const NEAR_MISS: = Vector2(9.0, 16.0)
const MOVING_MISS: = Vector2(8.0, 20.0)

const HIT_SCATTER: = 1.0

const STEER_MAX: = 45.0

const PACE_TAU: = 0.4

const NEAR: = 6.0
const MAN_NEAR_K: = 0.6

var unit: Node3D = null
var phase: = Phase.RANGING

var need: = FIRST_NEED
var shots: = 0

var rounds: = 0
var hits: = 0
var zero_at: = Vector3.INF
var still_t: = 0.0




var _moved_shots: = -1
var _moved_need: = 0
var _moved_hits: = 0
var _pace: = Vector3.ZERO
var _last: = Vector3.INF
var _over: = 1.0



func begin(u: Node3D) -> void :
	unit = u
	phase = Phase.RANGING
	need = FIRST_NEED
	shots = 0
	rounds = 0
	hits = 0
	zero_at = Vector3.INF
	still_t = 0.0
	_moved_shots = -1
	_pace = Vector3.ZERO
	_last = u.global_position if u != null and is_instance_valid(u) else Vector3.INF
	_over = 1.0 if randf() < 0.5 else -1.0


func clear() -> void :
	unit = null



func active() -> bool:
	return unit != null and fighting(unit)



func lost() -> bool:
	return unit != null and not fighting(unit)



static func fighting(u) -> bool:
	if u == null or not is_instance_valid(u) or not (u is Node3D) or not (u as Node3D).is_inside_tree():
		return false
	if u.get("dead") == true or u.get("downed") == true or u.get("surrendered") == true:
		return false
	if u.has_method("stowed") and u.call("stowed") == true:
		return false
	return true



static func can_target(u, team: int) -> bool:
	if not enabled or not fighting(u) or not (u is Vehicle or u is Soldier):
		return false
	var t = u.get("team")
	if t == null or int(t) == team:
		return false
	return u.get("heli") == null




static func unit_near(game, at: Vector3, team: int) -> Node3D:
	if game == null or at == Vector3.INF:
		return null
	var best: Node3D = null
	var best_d: = INF
	for v in game.vehicles:
		if not can_target(v, team):
			continue
		var box: Vector3 = Vehicle.HULL[(v as Vehicle).kind]
		var d: = _flat(v.global_position, at) - maxf(box.x, box.z) * 0.5
		if d < NEAR and d < best_d:
			best_d = d
			best = v
	if best != null:
		return best
	for s in game.soldiers:
		if not can_target(s, team):
			continue
		var d2: = _flat(s.global_position, at)
		if d2 < NEAR * MAN_NEAR_K and d2 < best_d:
			best_d = d2
			best = s
	return best



func tick(delta: float) -> void :
	if not active() or delta <= 0.0:
		return
	var p: = unit.global_position
	if _last != Vector3.INF:
		var v: = (p - _last) / delta
		v.y = 0.0

		if v.length() < 40.0:
			_pace = _pace.lerp(v, clampf(delta / PACE_TAU, 0.0, 1.0))
	_last = p
	if _pace.length() > MOVING_SPEED:
		still_t = 0.0
		if phase != Phase.MOVING:
			phase = Phase.MOVING
			if _moved_shots >= 0 and _moved_hits == hits:
				need = _moved_need
				shots = _moved_shots
			else:
				need = randi_range(MOVING_NEED.x, MOVING_NEED.y)
				shots = 0
		return
	still_t += delta
	if still_t < STILL_S:
		return
	if phase == Phase.MOVING:
		_moved_shots = shots
		_moved_need = need
		_moved_hits = hits
		_rezero()
	elif phase == Phase.ZEROED and zero_at != Vector3.INF and _flat(p, zero_at) > MOVED:
		_rezero()


func _rezero() -> void :
	phase = Phase.REZERO
	need = int(REZERO_NEED[randi() % REZERO_NEED.size()])
	shots = 0
	_over = 1.0 if randf() < 0.5 else -1.0



func moving() -> bool:
	return _pace.length() > MOVING_SPEED



func pace() -> Vector3:
	return _pace




func lead_point(from: Vector3, elev: float) -> Vector3:
	var p: = unit.global_position
	if not moving():
		return p
	var t: = flight(from, p, elev)
	var q: = p + _pace * t
	t = flight(from, q, elev)
	return p + _pace * t



static func flight(from: Vector3, to: Vector3, elev: float) -> float:
	var vel: = GradRocket.solve(from, to, elev)
	if vel == Vector3.ZERO:
		return 0.0
	return HeavyArtilleryShell.paced_flight(vel, from.y - to.y)




func next_round(from: Vector3, elev: float) -> Dictionary:
	var aim: = lead_point(from, elev)
	shots += 1
	rounds += 1
	var on: = shots >= need
	var at: = aim
	if on:
		hits += 1
		var a: = randf() * TAU
		at = aim + Vector3(cos(a), 0.0, sin(a)) * randf() * HIT_SCATTER
		if phase == Phase.MOVING:
			shots = 0
			need = randi_range(MOVING_NEED.x, MOVING_NEED.y)
		else:
			phase = Phase.ZEROED
			zero_at = unit.global_position
			shots = 0
			need = 1
	else:
		at = aim + _miss(from, aim)
	return {"at": at, "on": on}





func _miss(from: Vector3, aim: Vector3) -> Vector3:
	if phase == Phase.MOVING:
		var a: = randf() * TAU
		return Vector3(cos(a), 0.0, sin(a)) * randf_range(MOVING_MISS.x, MOVING_MISS.y)
	var line: = aim - from
	line.y = 0.0
	var along: = line.normalized() if line.length_squared() > 0.01 else Vector3.FORWARD
	var across: = Vector3( - along.z, 0.0, along.x)
	var r: Vector2 = NEAR_MISS
	if phase == Phase.RANGING:
		r = BRACKET[clampi(shots - 1, 0, BRACKET.size() - 1)]
	var d: = randf_range(r.x, r.y)
	var s: = _over
	_over = - _over
	return along * d * s + across * randf_range(-0.25, 0.25) * d


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
