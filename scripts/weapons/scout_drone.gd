class_name ScoutDrone
extends Node3D



































static var enabled: bool = not UserArgs.args.has("--noscoutdrone")


static var live_all: Array = []



static var seen_by_team: = {}
const NONE: = {}

enum State{STOWED, LAUNCH, GO, ORBIT, HOME, LAND, DOWN}
const STATE_NAME: = ["STOWED", "LAUNCH", "GO", "ORBIT", "HOME", "LAND", "DOWN"]


const ALT: = 35.0


const SPEED: = 14.0
const ORBIT_SPEED: = 7.0
const ORBIT_R: = 24.0
const ACCEL: = 7.0
const CLIMB: = 4.5

const SIGHT: = 100.0

const HIDDEN_R: = 25.0


const BATTERY: = 180.0
const LOW: = 0.22
const SWAP: = 40.0
const SPARE: = 90.0

const LOOK_EVERY: = 0.25

const HEAR_R: = 90.0
const SHOT_R: = 75.0

const RIFLE_REACH: = 196.0



const ROUND_KILL: = 0.09
const ROUND_RANGE_HALVING: = 22.0
const CROSS_HALVING: = 10.0
const CLOSE_HALVING: = 45.0

const LEAN_K: = 0.045
const MAX_LEAN: = 0.42

const LAND_R: = 4.0

var game: Node = null

var pair = null
var operator: Soldier = null
var team: = 0
var state: = State.STOWED

var sight_r: = SIGHT

var airborne: = false

var live: = false

var shoot_model: = true

var net_puppet: = false

var battery: = BATTERY

var ready_in: = 0.0

var target: = Vector3.INF
var launch_at: = Vector3.INF

var jammed: = false

var seen: = {}

var flights: = 0
var looks: = 0
var rounds_at: = 0
var lost: = 0
var ended_by: = ""
var odds_sum: = 0.0
var shot_by: Node = null

var _vel: = Vector3.ZERO
var _yaw: = 0.0
var _orbit_a: = 0.0
var _ground: = 0.0
var _look_t: = 0.0
var _tumble: = Vector3.ZERO
var _hull: Node3D = null
var _props: Array[Node3D] = []
var _light: OmniLight3D = null
var _q: = PhysicsRayQueryParameters3D.new()
var _near_buf: Array = []

var net_pos: = Vector3.INF
var net_yaw: = 0.0



static func make(g: Node, p, puppet: = false) -> ScoutDrone:
	var d: = ScoutDrone.new()
	d.name = "ScoutDrone"
	d.game = g
	d.pair = p
	d.team = int(p.team)
	d.operator = p.spotter
	d.net_puppet = puppet
	d.visible = false
	g.add_child(d)
	d._build()
	return d


func _enter_tree() -> void :
	if not live_all.has(self):
		live_all.append(self)


func _exit_tree() -> void :
	live_all.erase(self)
	_refresh_up()
	if seen.size() > 0:
		seen.clear()
		_publish()



static func eyes_of(for_team: int) -> Array:
	var out: Array = []
	for d in live_all:
		if is_instance_valid(d) and d.team == for_team and d.airborne and d.is_inside_tree():
			out.append(d)
	return out




static var up_by_team: = {}



static func any_up(for_team: int) -> bool:
	var v: bool = up_by_team.get(for_team, false)
	return v



static func _refresh_up() -> void :
	var u: = {}
	for d in live_all:
		if is_instance_valid(d) and d.airborne:
			u[int(d.team)] = true
	up_by_team = u





static func far_seen(body: Soldier) -> Dictionary:
	if not enabled or body == null or body.cls == null or body.cls.kind != SoldierClass.Kind.SNIPER\
	or body.recon_team == null:
		return NONE
	var d: Dictionary = seen_by_team.get(body.team, NONE)
	return d




static func add_far(body: Soldier, reach: float, far: Dictionary, out: Array) -> void :
	var here: Vector3 = body.global_position
	var r2: = reach * reach
	for id: int in far:
		var ev: Variant = far[id]
		if not is_instance_valid(ev):
			continue
		var e: Soldier = ev as Soldier
		if e == null or e.dead or e.downed or e.surrendered:
			continue
		if e.global_position.distance_squared_to(here) > r2 or out.has(e):
			continue
		out.append(e)





func can_go() -> bool:
	return enabled and not net_puppet and state == State.STOWED and ready_in <= 0.0 and _operator_ok()



func flying() -> bool:
	return state == State.LAUNCH or state == State.GO or state == State.ORBIT or state == State.HOME\
	or state == State.LAND




func go(at: Vector3) -> bool:
	if net_puppet or not enabled or game == null:
		return false
	var flat: = Vector3(at.x, 0.0, at.z)
	if state == State.STOWED:
		if not can_go():
			return false
		var o: = operator.global_position
		launch_at = Vector3(o.x, 0.0, o.z)
		global_position = o + Vector3(0.0, 1.0, 0.0) + operator.global_transform.basis.x * 0.8
		_vel = Vector3.ZERO
		_yaw = atan2(flat.x - o.x, flat.z - o.z)
		battery = BATTERY
		jammed = false
		_ground = o.y
		visible = true
		airborne = true
		live = true
		flights += 1
		_refresh_up()
		_seat(true)
		target = flat
		_go_state(State.LAUNCH)
		return true
	if state == State.DOWN or jammed:
		return false
	target = flat
	if state != State.LAUNCH:
		_go_state(State.GO)
	return true



func recall() -> bool:
	if net_puppet or not flying() or state == State.HOME or state == State.LAND:
		return false
	_home()
	return true



func _home() -> void :
	_seat(false)
	_go_state(State.HOME)



func word() -> String:
	if not enabled:
		return ""
	match state:
		State.STOWED:
			if ready_in > 0.0:
				return "DRONE %d:%02d" % [int(ready_in) / 60, int(ready_in) % 60]
			return "DRONE READY"
		State.HOME, State.LAND:
			return "DRONE COMING HOME"
		State.DOWN:
			return "DRONE LOST"
	return "DRONE UP %d:%02d" % [int(battery) / 60, int(battery) % 60]


func _operator_ok() -> bool:
	return operator != null and is_instance_valid(operator) and not operator.dead and not operator.downed\
	and not operator.surrendered and not operator.below and operator.carrier == null and not operator.stowed()


func _go_state(s: int) -> void :
	state = s



func _seat(on: bool) -> void :
	if operator == null or not is_instance_valid(operator):
		return
	var b = operator.brain
	if on:

		if b != null and is_instance_valid(b):
			b.suspended = true
		operator.sit_down()
	else:
		operator.stand_up()
		if b != null and is_instance_valid(b):
			b.suspended = false





static var tick_usec: = 0


func _physics_process(delta: float) -> void :
	if net_puppet:
		_puppet_tick(delta)
		return
	var t0: = Time.get_ticks_usec()
	_fly(delta)
	tick_usec += Time.get_ticks_usec() - t0


func _fly(delta: float) -> void :
	if state == State.STOWED:
		if ready_in > 0.0:
			ready_in = maxf(ready_in - delta, 0.0)
		return
	if state == State.DOWN:
		_fall(delta)
		return



	if state == State.LAUNCH or state == State.GO or state == State.ORBIT:
		if _operator_ok():
			operator.halt()
			operator.stop_aiming()
		else:
			_home()
	battery -= delta
	if battery <= 0.0:
		_shot_down(null, Vector3.DOWN, "battery")
		return
	if battery < BATTERY * LOW and (state == State.GO or state == State.ORBIT or state == State.LAUNCH):
		_home()
	_look_t -= delta
	if _look_t <= 0.0:
		_look_t = LOOK_EVERY
		_ground = _ground_here()
		if not jammed and DroneJammer.cuts(game, global_position, team):
			jammed = true
			ended_by = "jam"
			_home()
		_look()
		_alert_ground()
	var p: = global_position
	var want: = Vector3.ZERO
	var want_y: = _ground + ALT
	match state:
		State.LAUNCH:
			if p.y >= _ground + ALT * 0.7:
				_go_state(State.GO)
		State.GO:
			var to: = Vector3(target.x - p.x, 0.0, target.z - p.z)
			var d: = to.length()
			if d <= ORBIT_R + 3.0:
				_orbit_a = atan2(p.x - target.x, p.z - target.z)
				_go_state(State.ORBIT)
			else:
				want = to / d * minf(SPEED, d * 0.6)
		State.ORBIT:
			_orbit_a += ORBIT_SPEED / ORBIT_R * delta
			var on: = target + Vector3(sin(_orbit_a), 0.0, cos(_orbit_a)) * ORBIT_R
			var tangent: = Vector3(cos(_orbit_a), 0.0, - sin(_orbit_a)) * ORBIT_SPEED
			want = tangent + Vector3(on.x - p.x, 0.0, on.z - p.z) * 0.8
		State.HOME:
			var home: = _home_point()
			var to: = Vector3(home.x - p.x, 0.0, home.z - p.z)
			var d: = to.length()
			if d <= LAND_R:
				_go_state(State.LAND)
			else:
				want = to / d * minf(SPEED, d * 0.6)
		State.LAND:
			var home: = _home_point()
			want = Vector3(home.x - p.x, 0.0, home.z - p.z) * 0.8
			want_y = _ground + 0.4
			if p.y <= _ground + 0.8:
				_pack()
				return
	var before: = _vel
	var flat_v: = Vector3(_vel.x, 0.0, _vel.z).move_toward(Vector3(want.x, 0.0, want.z), ACCEL * delta)
	var vy: = clampf((want_y - p.y) * 0.9, - CLIMB, CLIMB)
	if state == State.LAUNCH:
		flat_v = flat_v.move_toward(Vector3.ZERO, ACCEL * delta)
	_vel = Vector3(flat_v.x, vy, flat_v.z)
	global_position = p + _vel * delta
	_pose((_vel - before) / maxf(delta, 0.001), delta)



func _home_point() -> Vector3:
	if _operator_ok():
		var o: = operator.global_position
		return Vector3(o.x, 0.0, o.z)
	return launch_at if launch_at != Vector3.INF else Vector3(global_position.x, 0.0, global_position.z)



func _pack() -> void :
	_go_state(State.STOWED)
	airborne = false
	live = false
	visible = false
	_vel = Vector3.ZERO
	ready_in = SWAP
	target = Vector3.INF
	_refresh_up()
	_seat(false)
	if seen.size() > 0:
		seen.clear()
		_publish()




func _pose(acc: Vector3, delta: float) -> void :
	var face: = _yaw
	if state == State.ORBIT and target != Vector3.INF:
		face = atan2(target.x - global_position.x, target.z - global_position.z)
	elif Vector2(_vel.x, _vel.z).length() > 1.0:
		face = atan2(_vel.x, _vel.z)
	_yaw = lerp_angle(_yaw, face, clampf(delta * 2.2, 0.0, 1.0))
	var lean: = Vector3(acc.x, 0.0, acc.z) * LEAN_K + Vector3(_vel.x, 0.0, _vel.z) * 0.012
	if lean.length() > MAX_LEAN:
		lean = lean.normalized() * MAX_LEAN
	var b: = Basis(Vector3.UP, _yaw + PI)
	var fwd: = - b.z
	var right: = b.x
	b = Basis(right, - lean.dot(fwd)) * Basis(fwd, lean.dot(right)) * b
	if _hull != null:
		_hull.basis = b.orthonormalized()


func _ground_here() -> float:
	if not is_inside_tree():
		return _ground
	var space: = get_world_3d().direct_space_state
	_q.from = global_position + Vector3.UP * 0.5
	_q.to = global_position + Vector3.DOWN * 120.0
	_q.collision_mask = Soldier.LAYER_WORLD
	_q.collide_with_areas = false
	_q.exclude = []
	var hit: = space.intersect_ray(_q)
	return float(hit.position.y) if not hit.is_empty() else 0.0






func _look() -> void :
	looks += 1
	var here: = Vector3(global_position.x, 0.0, global_position.z)
	var space: = get_world_3d().direct_space_state
	var now: = {}
	var pool: Array = game.enemies_near_into(team, here, sight_r, _near_buf) if game.has_method("enemies_near_into")\
	else game.soldiers
	var r2: = sight_r * sight_r
	var squad = null
	var b = operator.brain if operator != null and is_instance_valid(operator) else null
	if b != null and is_instance_valid(b):
		squad = b.squad
	var t: = float(SimClock.ms()) * 0.001
	for e in pool:
		if not is_instance_valid(e) or not (e is Soldier) or e.team == team or e.dead or e.downed or e.surrendered:
			continue
		var s: = e as Soldier
		if s.below or s.stowed():
			continue
		var p: = s.global_position
		var flat2: = (p.x - here.x) * (p.x - here.x) + (p.z - here.z) * (p.z - here.z)
		if flat2 > r2:
			continue
		if s.concealed and flat2 > HIDDEN_R * HIDDEN_R:
			continue
		_q.from = global_position
		_q.to = s.chest_pt if s.chest_pt != Vector3.ZERO else p + Vector3.UP * 1.2
		_q.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_ROOF
		_q.collide_with_areas = false
		_q.exclude = []
		if not space.intersect_ray(_q).is_empty():
			continue
		now[s.get_instance_id()] = s
		if squad != null and is_instance_valid(squad) and not TickCrew.phase:
			squad.report_contact(s, p, b._now() if b.has_method("_now") else t, b)
	seen = now
	_publish()



func _publish() -> void :
	var merged: = {}
	for d in live_all:
		if is_instance_valid(d) and d.team == team and not d.net_puppet:
			merged.merge(d.seen)
	var all: = seen_by_team.duplicate()
	all[team] = merged
	seen_by_team = all




func _alert_ground() -> void :
	if not live or game == null:
		return
	var space: = get_world_3d().direct_space_state
	var pool: Array = game.near(global_position, HEAR_R) if game.has_method("near") else game.soldiers
	for e in pool:
		if not is_instance_valid(e) or not (e is Soldier):
			continue
		var s: = e as Soldier
		if s.dead or s.downed or s.surrendered or s.team == team or s.brain == null or s.below:
			continue
		var eye: = s.eye_position()
		var d: = global_position.distance_to(eye)
		if d > HEAR_R:
			continue
		s.brain.hear_aircraft()
		if d > SHOT_R:
			continue
		_q.from = eye
		_q.to = global_position
		_q.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_ROOF
		_q.collide_with_areas = false
		_q.exclude = []
		if not space.intersect_ray(_q).is_empty():
			continue
		s.brain.see_aircraft(self)





func velocity_now() -> Vector3:
	return _vel



func diving_near(_p: Vector3, _r: float) -> bool:
	return false




func take_round(from: Soldier) -> void :
	if TickCrew.phase:
		TickCrew.note(take_round.bind(from))
		return
	if not live or from == null or not is_instance_valid(from):
		return
	rounds_at += 1
	var to: = global_position - from.eye_position()
	var d: = to.length()
	var los: = to / maxf(d, 0.01)
	var along: = _vel.dot(los)
	var cross: = (_vel - los * along).length()
	var p: = ROUND_KILL
	p *= pow(0.5, d / ROUND_RANGE_HALVING)
	p *= pow(0.5, cross / CROSS_HALVING)
	p *= pow(0.5, absf(along) / CLOSE_HALVING)
	p *= clampf(sqrt(1.0 / maxf(from.cls.spread, 0.2)), 0.6, 1.8)
	odds_sum += p
	if randf() < p:
		_shot_down(from, los, "shot")



func flak_hit(vel: Vector3) -> void :
	if not live:
		return
	_shot_down(null, vel.normalized() if vel.length_squared() > 0.01 else Vector3.DOWN, "flak")



func _shot_down(by: Node, dir: Vector3, why: String) -> void :
	if state == State.DOWN or state == State.STOWED:
		return
	ended_by = why
	shot_by = by
	lost += 1
	live = false
	airborne = false
	_go_state(State.DOWN)
	_refresh_up()
	_vel = _vel * 0.5 + dir * 5.0 + Vector3.UP * 1.5
	_tumble = Vector3(randf_range(-9.0, 9.0), randf_range(-6.0, 6.0), randf_range(-9.0, 9.0))
	_seat(false)
	if seen.size() > 0:
		seen.clear()
		_publish()
	if game != null and game.get("_log") == true:
		print("[recon] %s's drone %s at %v" % [Game.TEAM_NAME[team % Game.TEAM_NAME.size()], 
			"shot down" if why == "shot" else ("brought down by flak" if why == "flak" else "down: " + why), 
			global_position.round()])


func _fall(delta: float) -> void :
	_vel += Vector3.DOWN * 9.81 * delta
	_vel.x *= 1.0 - 0.4 * delta
	_vel.z *= 1.0 - 0.4 * delta
	global_position += _vel * delta
	if _hull != null:
		_hull.rotate_x(_tumble.x * delta)
		_hull.rotate_y(_tumble.y * delta)
		_hull.rotate_z(_tumble.z * delta)
	_look_t -= delta
	if _look_t <= 0.0:
		_look_t = 0.1
		_ground = _ground_here()
	if global_position.y <= _ground + 0.15:

		_go_state(State.STOWED)
		visible = false
		ready_in = SPARE
		target = Vector3.INF



func _puppet_tick(delta: float) -> void :
	if state == State.DOWN:
		_fall(delta)
		return
	if net_pos == Vector3.INF:
		return
	var before: = _vel
	var p: = global_position
	var k: = clampf(delta * 8.0, 0.0, 1.0)
	var np: = p.lerp(net_pos, k)
	_vel = (np - p) / maxf(delta, 0.001)
	global_position = np
	_yaw = lerp_angle(_yaw, net_yaw, k)
	_pose((_vel - before) / maxf(delta, 0.001), delta)



func net_apply(at: Vector3, yaw: float, s: int, batt: float) -> void :
	var was: = state
	net_pos = at
	net_yaw = yaw
	battery = batt
	if s == State.DOWN:
		if was != State.DOWN:
			_go_state(State.DOWN)
			live = false
			airborne = false
			visible = true
			_tumble = Vector3(randf_range(-9.0, 9.0), randf_range(-6.0, 6.0), randf_range(-9.0, 9.0))
			_refresh_up()
		return
	if s == State.STOWED:
		if was != State.STOWED:
			_go_state(State.STOWED)
			visible = false
			live = false
			airborne = false
			_refresh_up()
		return
	if was == State.STOWED or was == State.DOWN or not visible:
		global_position = at
		_vel = Vector3.ZERO
	_go_state(s)
	visible = true
	live = true
	if not airborne:
		airborne = true
		_refresh_up()







func _build() -> void :
	_hull = Node3D.new()
	_hull.name = "Airframe"
	add_child(_hull)
	var grey: = StandardMaterial3D.new()
	grey.albedo_color = Color(0.36, 0.37, 0.38)
	grey.roughness = 0.6
	grey.metallic = 0.1
	var dark: = StandardMaterial3D.new()
	dark.albedo_color = Color(0.08, 0.08, 0.09)
	dark.roughness = 0.4
	var body: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(0.12, 0.08, 0.26)
	body.mesh = bm
	body.material_override = grey
	_hull.add_child(body)
	var cam: = MeshInstance3D.new()
	var sm: = SphereMesh.new()
	sm.radius = 0.035
	sm.height = 0.07
	sm.radial_segments = 8
	sm.rings = 4
	cam.mesh = sm
	cam.material_override = dark
	cam.position = Vector3(0.0, -0.05, -0.12)
	_hull.add_child(cam)
	var arm_mesh: = BoxMesh.new()
	arm_mesh.size = Vector3(0.02, 0.015, 0.19)
	var disc: = CylinderMesh.new()
	disc.top_radius = 0.11
	disc.bottom_radius = 0.11
	disc.height = 0.004
	disc.radial_segments = 10
	var dm: = StandardMaterial3D.new()
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dm.albedo_color = Color(0.62, 0.64, 0.66, 0.16)
	dm.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in 4:
		var a: = PI * 0.25 + TAU * float(i) / 4.0
		var off: = Vector3(sin(a) * 0.17, 0.0, cos(a) * 0.17)
		var arm: = MeshInstance3D.new()
		arm.mesh = arm_mesh
		arm.material_override = grey
		arm.position = off * 0.5
		arm.rotation.y = a
		_hull.add_child(arm)
		var pr: = Node3D.new()
		pr.position = off + Vector3(0.0, 0.035, 0.0)
		var pd: = MeshInstance3D.new()
		pd.mesh = disc
		pd.material_override = dm
		pr.add_child(pd)
		_hull.add_child(pr)
		_props.append(pr)
	for n in _hull.get_children():
		if n is GeometryInstance3D:
			(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for c in n.get_children():
			if c is GeometryInstance3D:
				(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_light = OmniLight3D.new()
	_light.light_color = Color(0.55, 1.0, 0.6)
	_light.light_energy = 0.7
	_light.omni_range = 2.2
	_light.shadow_enabled = false
	add_child(_light)



static func report() -> String:
	var by: = {}
	for d in live_all:
		if not is_instance_valid(d) or d.net_puppet:
			continue
		var row: Array = by.get(d.team, [0, 0, 0, 0, 0])
		row[0] += 1 if d.airborne else 0
		row[1] += d.flights
		row[2] += d.looks
		row[3] += d.rounds_at
		row[4] += d.lost
		by[d.team] = row
	var out: = ""
	for k in by:
		var r: Array = by[k]
		out += " t%d[drones up=%d flights=%d looks=%d rounds_at=%d lost=%d]" % [int(k), r[0], r[1], r[2], r[3], r[4]]
	return out
