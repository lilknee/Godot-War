class_name NukeSilo
extends RefCounted































enum State{IDLE, ARMED, SPENT}


const COUNTDOWN: = 180.0


const OPEN_LEAD: = 30.0
const DOOR_TIME: = 16.0

const LIFT_LEAD: = 12.0
const LIFT_TIME: = 8.0

const CLOSE_AFTER: = 30.0
const CLOSE_TIME: = 14.0

const SPENT_TIME: = CLOSE_AFTER + CLOSE_TIME + 1.0

static var enabled: = not UserArgs.args.has("--nosilo") and not UserArgs.args.has("--oldnukedrop")
static var countdown_s: = _arg_float("--silocountdown=", COUNTDOWN)




static var live: Array = []


const LAYOUT_PATH: = "res://Assets/Buildings/Silo/silo_complex_layout.json"

var fac: Node3D = null
var state: = State.IDLE
var left: = 0.0
var since: = 0.0


var target: = Vector3.INF
var target_set: = false

var held: = false

var strike: Node = null


static func _arg_float(prefix: String, fallback: float) -> float:
	for a: String in UserArgs.args:
		if a.begins_with(prefix):
			return maxf(float(a.substr(prefix.length())), 5.0)
	return fallback


func _init(f: Node3D) -> void :
	fac = f
	live.append(self)


func release() -> void :
	live.erase(self)


static func prune() -> void :
	for i in range(live.size() - 1, -1, -1):
		var s = live[i]
		if s == null or not is_instance_valid(s.fac) or not s.fac.is_inside_tree():
			live.remove_at(i)



static func armed_of(team: int) -> RefCounted:
	for s in live:
		if s != null and is_instance_valid(s.fac) and int(s.fac.team) == team\
		and s.state == State.ARMED:
			return s
	return null




static func busy(team: int) -> bool:
	for s in live:
		if s == null or not is_instance_valid(s.fac) or int(s.fac.team) != team:
			continue
		if s.state == State.ARMED or (s.state == State.SPENT and is_instance_valid(s.strike)
				and not bool(s.strike.get("done"))):
			return true
		for u in (s.fac.queue as Array):
			if int(u) == SupplyNet.NUKE_UNIT:
				return true
	return false


func authority() -> bool:
	return not Net.puppet()



func arm() -> void :
	state = State.ARMED
	left = countdown_s
	since = 0.0
	held = false
	if not target_set:
		target = default_target()
	var g = fac.game
	if g != null and g.get("_log"):
		print("[silo] team %d armed at (%.0f, %.0f): %.0f s, target (%.0f, %.0f)%s" % [
			int(fac.team), fac.global_position.x, fac.global_position.z, left, 
			target.x, target.z, "" if target_set else " (the default)"])




static var lost_board: Array = []





func lost(f: Node3D) -> void :
	live.erase(self)
	if state != State.ARMED:
		return
	state = State.IDLE
	lost_board.append([int(f.team), SimClock.ms()])
	while lost_board.size() > 4:
		lost_board.pop_front()
	var g = f.game
	if g != null and g.get("_log"):
		print("[silo] team %d lost with %.0f s on its clock" % [int(f.team), left])
	if g != null and not Net.puppet() and g.has_method("on_explosion"):
		var at: = launch_point() + Vector3.UP * 0.4
		g.call_deferred("on_explosion", at, int(f.team), Vector3.UP, 1.4, ExplosionFX.Kind.AIR_BOMB)



func set_target(at: Vector3) -> void :
	target = Vector3(at.x, 0.0, at.z)
	target_set = true




func default_target() -> Vector3:
	var g = fac.game
	var net = g.supply if g != null else null
	var team: = int(fac.team)
	var best: = Vector3.INF
	var best_n: = -1
	if net != null:
		for b in net.fobs:
			if not is_instance_valid(b) or int(b.team) == team or b.hp <= 0.0:
				continue
			var n: = 0
			for f in net.facilities:
				if is_instance_valid(f) and int(f.team) == int(b.team)\
				and f.global_position.distance_to(b.global_position) < Facility.NEAR_BASE * 1.5:
					n += 1
			if n > best_n:
				best_n = n
				best = b.global_position
		if best == Vector3.INF:
			for f in net.facilities:
				if is_instance_valid(f) and int(f.team) != team:
					best = f.global_position
					break
	if best == Vector3.INF and g != null:
		var sum: = Vector3.ZERO
		var k: = 0
		for s in g.soldiers:
			if is_instance_valid(s) and not s.dead and int(s.team) != team:
				sum += s.global_position
				k += 1
		if k > 0:
			best = sum / float(k)
	if best == Vector3.INF and g != null and g.has_method("inward_of"):
		best = fac.global_position + g.inward_of(team) * 160.0
	return Vector3(best.x, 0.0, best.z) if best != Vector3.INF else Vector3.ZERO



func tick(delta: float) -> void :
	match state:
		State.ARMED:
			left = maxf(left - delta, 0.0)
			if left <= 0.0 and authority():
				_launch()
		State.SPENT:
			since += delta
			if since >= SPENT_TIME and authority():
				state = State.IDLE
				strike = null


func _launch() -> void :
	var g = fac.game
	if g == null or not g.has_method("call_nuke"):
		return
	if not target_set and (target == Vector3.INF or target == Vector3.ZERO):
		target = default_target()
	var ok: bool = g.call_nuke(int(fac.team), target, Vector3.ZERO, launch_point())
	if not ok:
		held = true
		return
	held = false
	state = State.SPENT
	since = 0.0
	strike = NukeStrike.current()
	if g.get("_log"):
		print("[silo] team %d launched at (%.0f, %.0f)" % [int(fac.team), target.x, target.z])





func net_state(s: int, t: float, h: bool) -> void :
	if s == State.ARMED:
		if state != State.ARMED or absf(left - t) > 0.6:
			left = t
		since = 0.0
	elif s == State.SPENT:
		if state != State.SPENT or absf(since - t) > 0.6:
			since = t
	state = s
	held = h



func net_pack() -> Array:
	return [state, snappedf(left if state == State.ARMED else since, 1.0), 1 if held else 0]



func launch_point() -> Vector3:
	var s: Array = KitVisual.layout_of(LAYOUT_PATH).get("silo", [1.5, 1.0, 4.8])
	return fac.global_transform * Vector3(float(s[0]), float(s[1]), float(s[2]))




func doors() -> float:
	match state:
		State.ARMED:
			return clampf((OPEN_LEAD - left) / DOOR_TIME, 0.0, 1.0)
		State.SPENT:
			return 1.0 - clampf((since - CLOSE_AFTER) / CLOSE_TIME, 0.0, 1.0)
	return 0.0



func lift() -> float:
	if state == State.ARMED:
		return clampf((LIFT_LEAD - left) / LIFT_TIME, 0.0, 1.0)
	return 0.0



func launched() -> bool:
	return state == State.SPENT



func counting() -> bool:
	return state == State.ARMED
