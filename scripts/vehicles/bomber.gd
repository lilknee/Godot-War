class_name Bomber
extends Node3D







































































































const SCENE: = "res://Assets/Vehicles/Bomber/b52.scn"
const BAKE: = "tools/blender/bake_b52.py then tools/bake_b52.gd"




const ALT: = 80.0

const SPAN: = 56.4





const SKY_TOP: = 17.0





const SPEED: = 56.0
const PAYLOAD: = 10
const GAP_MIN: = 14.0
const GAP_MAX: = 36.0


const LANE_WIDTH: = 44.0

const SCATTER: = Vector2(6.0, 4.0)


const ENTRY: = 240.0
const EDGE: = 140.0

const EXIT: = 260.0


const BAY_LEAD: = 4.0
const BAY_TIME: = 1.8




const LEAVE_DELAY: = 1.0

const LEAVE_GIVE_UP: = 40.0
const BANK_DEG: = 35.0
const TURN_DEG: = 45.0
const ROLL_RATE_DEG: = 14.0
const ROLL_ACCEL_DEG: = 12.0
const G: = 9.81



const CLIMB_RATE: = 3.5
const CLIMB_MAX: = 22.0
const CLIMB_EASE: = 0.7
const CLIMB_LEVEL: = 0.25

const NOSE_UP_DEG: = 2.5



const BED_NEAR_DB: = 4.0
const BED_FAR_DB: = -16.0
const NEAR_IN: = 60.0
const NEAR_OUT: = 420.0
const SOUND_SPEED: = 340.0
const DOPPLER_MAX: = 0.16



enum State{APPROACH, DROPPING, LEAVING, GONE, FALLING, DOWN}


































const HP: = 100.0
const WARHEAD_ROLL: = Vector2(0.65, 1.35)
const ROUND_K: = 0.6










const GUN_K: = 1.0
const WARHEAD_K: = 1.0
static var gun_k: float = GUN_K
static var warhead_k: float = WARHEAD_K
const BURN_AT: = 0.75
const BURN2_AT: = 0.4






const AIR_PARTS: = [
	[Vector3(0.0, 0.0, -23.0), Vector3(0.0, 0.0, 22.5), 2.0, Vector3(1.0, 1.0, 1.0)], 
	[Vector3(-3.0, 0.0, -8.2), Vector3(-18.0, 0.3, 2.9), 5.0, Vector3(1.0, 4.0, 1.0)], 
	[Vector3(-18.0, 0.3, 2.9), Vector3(-27.5, 0.4, 11.4), 2.8, Vector3(1.0, 4.0, 1.0)], 
	[Vector3(3.0, 0.0, -8.2), Vector3(18.0, 0.3, 2.9), 5.0, Vector3(1.0, 4.0, 1.0)], 
	[Vector3(18.0, 0.3, 2.9), Vector3(27.5, 0.4, 11.4), 2.8, Vector3(1.0, 4.0, 1.0)], 
	[Vector3(0.0, 3.0, 17.5), Vector3(0.0, 8.6, 22.5), 3.0, Vector3(4.0, 1.0, 1.0)], 
	[Vector3(-7.5, 0.8, 21.5), Vector3(7.5, 0.8, 21.5), 2.2, Vector3(1.0, 4.0, 1.0)], 
]

const IR_LOCAL: = Vector3(0.0, -0.47, -2.7)



const FALL_LIFT_MIN: = 0.3
const FALL_LIFT_FADE: = 4.5
const FALL_DRAG: = 0.05
const FALL_ROLL_RATE_DEG: = 24.0
const FALL_ROLL_ACCEL_DEG: = 12.0
const FALL_ROLL_MAX_DEG: = 55.0


const WING_OFF_CHANCE: = 0.35
const FALL_BURSTS: = 2

const FALL_GIVE_UP: = 30.0



const FIRE_PLUME: = Vector2(3.6, 5.5)
const FIRE_LIGHT: = 3.2
const FIRE_SMOKE: = [4.2, 3.4, 13.0, 22.0]

const FIRE_POWER: = 0.55



signal shot_down(b: Bomber)
signal crashed(b: Bomber, at: Vector3)

static var enabled: = not UserArgs.args.has("--noairstrike")
static var _rollout: = -1.0

var game: Node = null
var team: = 0
var state: = State.APPROACH
var hp: = HP
var hp_max: = HP





var nuke: Node = null

var lane_from: = Vector3.ZERO
var lane_to: = Vector3.ZERO


var held: = PackedByteArray()
var seed: = 0

var net_puppet: = false
var live: = true

var bank_side: = 1

var _dir: = Vector3.FORWARD
var _heading: = 0.0
var _vel: = Vector3.ZERO
var _aims: Array[Vector3] = []
var _releases: Array[float] = []
var _along: = 0.0
var _next_bomb: = 0
var _leave_t: = 0.0

var _turned: = 0.0

var _roll: = 0.0
var _roll_rate: = 0.0
var _bank_want: = 0.0
var _rolled_out: = false

var _climb: = 0.0
var _gained: = 0.0
var _bay: = 0.0
var _bay_want: = false
var _bay_open: = deg_to_rad(84.0)
var _model: Node3D = null
var _bay_l: Node3D = null
var _bay_r: Node3D = null
var _drop: Node3D = null
var _rng: = RandomNumberGenerator.new()
var _bed: = -1
var _doppler: = 0.0
var _last_pos: = Vector3.ZERO



var dead: = false
var hit_by: Node = null
var _hit_rng: = RandomNumberGenerator.new()
var _fall_t: = 0.0

var _fall_side: = 1
var _fall_seed: = 0
var _fall_rng: = RandomNumberGenerator.new()
var _fall_bombs: = 0
var _bursts_left: = 0
var _burst_t: = 0.0

var _wing_off: = 0


var fire_mask: = 0
var _fires: = {}
var _engines: Array[Node3D] = []


var _puppet_vel: = Vector3.ZERO
var _ground_q: = PhysicsRayQueryParameters3D.new()
static var _fire_mat: ShaderMaterial = null
static var _fire_quad: QuadMesh = null











static func lane_points(from: Vector3, to: Vector3, up: = Vector3.FORWARD) -> Array[Vector3]:
	var d: = Vector3(to.x - from.x, 0.0, to.z - from.z)
	var len: = d.length()
	var dir: = d / len if len > 0.5 else Vector3(up.x, 0.0, up.z).normalized()
	if dir.length_squared() < 0.5:
		dir = Vector3.FORWARD
	var gap: = clampf(len / float(PAYLOAD - 1), GAP_MIN, GAP_MAX) if len > 0.5 else GAP_MIN
	var start: = Vector3(from.x, 0.0, from.z)
	if len <= 0.5:
		start -= dir * gap * float(PAYLOAD - 1) * 0.5
	var out: Array[Vector3] = []
	for i in PAYLOAD:
		out.append(start + dir * gap * float(i))
	return out



static func stick_length(from: Vector3, to: Vector3) -> float:
	var len: = Vector3(to.x - from.x, 0.0, to.z - from.z).length()
	return clampf(len / float(PAYLOAD - 1), GAP_MIN, GAP_MAX) * float(PAYLOAD - 1)







static func release_lead(height: = ALT) -> float:
	var k: = AirBomb.DRAG
	var fall: = sqrt(2.0 * height / AirBomb.GRAVITY)
	fall *= 1.0 + k * fall / 3.0
	return SPEED * (1.0 - exp( - k * fall)) / k




func bombs_left() -> int:
	return maxi(_releases.size() - _next_bomb, 0)




func time_to_target() -> float:
	if _releases.is_empty():
		return INF
	return maxf(_releases[0] - _along, 0.0) / SPEED + sqrt(2.0 * ALT / AirBomb.GRAVITY)




func launch(g: Node, in_team: int, from: Vector3, to: Vector3, in_seed: int) -> void :
	game = g
	team = in_team
	lane_from = Vector3(from.x, 0.0, from.z)
	lane_to = Vector3(to.x, 0.0, to.z)
	seed = in_seed
	_rng.seed = in_seed
	bank_side = -1 if _rng.randi() % 2 == 0 else 1
	if nuke != null:

		_aims = [lane_from]
		var hd: = lane_to - lane_from
		var up: = _up_hint()
		_dir = hd.normalized() if hd.length() > 0.5 else Vector3(up.x, 0.0, up.z).normalized()
		if _dir.length_squared() < 0.5:
			_dir = Vector3.FORWARD
	else:
		_aims = lane_points(lane_from, lane_to, _up_hint())
		_dir = (_aims[1] - _aims[0]).normalized()
	_heading = atan2( - _dir.x, - _dir.z)
	_build_model()





	var drop_back: = 0.0
	var drop_h: = ALT
	if _drop != null:
		drop_back = _drop.position.z
		drop_h = ALT + _drop.position.y
	var lead: = release_lead(drop_h) - drop_back
	if nuke != null and nuke.has_method("release_lead"):
		lead = float(nuke.release_lead(drop_h)) - drop_back
	var first_release: = _aims[0] - _dir * lead



	var half: float = float(game.arena.half) if game != null and game.get("arena") != null else 300.0
	var back: = _back_of(first_release, _dir, half)
	var start: = first_release - _dir * back


	_along = 0.0
	var gap: = (_aims[1] - _aims[0]).length() if _aims.size() > 1 else 0.0
	for i in _aims.size():
		_releases.append(back + gap * float(i))
	global_position = Vector3(start.x, ALT, start.z)
	_vel = _dir * SPEED
	_pose()
	_last_pos = global_position
	if not net_puppet:
		set_physics_process(true)





static func _back_of(first_release: Vector3, dir: Vector3, half: float) -> float:
	return maxf(ENTRY, _edge_distance(first_release, - dir, half + EDGE))







static func start_of(from: Vector3, to: Vector3, half: float) -> Vector3:
	var aims: = lane_points(from, to)
	var dir: = (aims[1] - aims[0]).normalized()
	var first_release: = aims[0] - dir * release_lead()
	return first_release - dir * _back_of(first_release, dir, half)





static func _edge_distance(from: Vector3, dir: Vector3, half: float) -> float:
	var best: = INF
	for axis in [Vector3.RIGHT, Vector3.BACK]:
		var p: = from.dot(axis)
		if absf(p) >= half:
			return 0.0
		var d: = dir.dot(axis)
		if absf(d) < 0.0001:
			continue
		var t: = ((half if d > 0.0 else - half) - p) / d
		best = minf(best, t)
	return best if best < INF else 0.0




func _up_hint() -> Vector3:
	if game != null and game.has_method("inward_of"):
		return game.inward_of(team)
	return Vector3.FORWARD


func _build_model() -> void :
	if ResourceLoader.exists(SCENE):
		_model = (load(SCENE) as PackedScene).instantiate() as Node3D
	else:
		push_warning("%s missing -- run %s" % [SCENE, BAKE])
		_model = Node3D.new()
		var mi: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(50.0, 6.0, 47.0)
		mi.mesh = bm
		_model.add_child(mi)
	_model.name = "Model"
	add_child(_model)
	_bay_l = _model.get_node_or_null("BayL") as Node3D
	_bay_r = _model.get_node_or_null("BayR") as Node3D
	_bay_open = deg_to_rad(float(_model.get_meta(&"bay_open_deg", 84.0)))
	_drop = _model.get_node_or_null("Drop") as Node3D
	_engines.clear()
	for i in 8:
		var e: = _model.get_node_or_null("Engine%d" % i) as Node3D
		if e != null:
			_engines.append(e)
	_hit_rng.seed = hash(seed * 7919 + 17)


func _physics_process(delta: float) -> void :
	if not live or net_puppet:
		return
	if state == State.FALLING:
		_tick_fall(delta)
		return
	if state == State.DOWN:
		return
	_along += SPEED * delta
	match state:
		State.APPROACH:
			if not _releases.is_empty() and _along >= _releases[0] - BAY_LEAD * SPEED:
				_bay_want = true
			if not _releases.is_empty() and _along >= _releases[0]:
				state = State.DROPPING
		State.DROPPING:
			while _next_bomb < _releases.size() and _along >= _releases[_next_bomb]:
				_release(_next_bomb)
				_next_bomb += 1
			if _next_bomb >= _releases.size():
				state = State.LEAVING
				_leave_t = 0.0
				_bay_want = false
		State.LEAVING:
			_leave_t += delta
			if _leave_t > LEAVE_DELAY:
				_steer()



			var half: float = float(game.arena.half) if game != null and game.get("arena") != null else 300.0
			var level: = (_rolled_out and absf(_roll) < deg_to_rad(0.5))\
			or _leave_t > LEAVE_GIVE_UP
			if maxf(absf(global_position.x), absf(global_position.z)) > half + EXIT and level:
				_gone()
				return
	_fly(delta)
	_tick_bay(delta)




func _steer() -> void :
	if _rolled_out:
		return
	var left: = deg_to_rad(TURN_DEG) - _turned
	if left > rollout_turn():
		_bank_want = deg_to_rad(BANK_DEG) * float(bank_side)
	else:
		_bank_want = 0.0
		_rolled_out = true






func _fly(delta: float) -> void :
	var r: = _roll_step(_roll, _roll_rate, _bank_want, delta)
	_roll = r.x
	_roll_rate = r.y
	var turn_rate: = G * tan(_roll) / SPEED
	_heading -= turn_rate * delta
	_turned += turn_rate * delta * float(bank_side)
	_dir = Vector3( - sin(_heading), 0.0, - cos(_heading))
	var want_climb: = 0.0
	if state == State.LEAVING:
		want_climb = minf(CLIMB_RATE, maxf(CLIMB_MAX - _gained, 0.0) * CLIMB_LEVEL)
	_climb = lerpf(_climb, want_climb, minf(1.0, CLIMB_EASE * delta))
	_gained += _climb * delta
	_vel = _dir * SPEED + Vector3.UP * _climb
	global_position += _vel * delta
	_pose()




func _pose() -> void :
	var pitch: = deg_to_rad(NOSE_UP_DEG) / maxf(cos(_roll), 0.3) + atan2(_climb, SPEED)
	global_basis = Basis(Vector3.UP, _heading) * Basis(Vector3.RIGHT, pitch)\
	* Basis(Vector3.FORWARD, _roll)





static func _roll_step(roll: float, rate: float, want: float, delta: float) -> Vector2:
	var accel: = deg_to_rad(ROLL_ACCEL_DEG)
	var err: = want - roll
	var want_rate: = signf(err) * minf(deg_to_rad(ROLL_RATE_DEG), sqrt(2.0 * accel * absf(err)))
	rate = move_toward(rate, want_rate, accel * delta)
	return Vector2(roll + rate * delta, rate)





static func rollout_turn() -> float:
	if _rollout >= 0.0:
		return _rollout
	var roll: = deg_to_rad(BANK_DEG)
	var rate: = 0.0
	var dt: = 1.0 / 240.0
	var turned: = 0.0
	for i in 4800:
		var r: = _roll_step(roll, rate, 0.0, dt)
		roll = r.x
		rate = r.y
		turned += G * tan(roll) / SPEED * dt
		if absf(roll) < 0.0002 and absf(rate) < 0.0005:
			break
	_rollout = turned
	return _rollout


func _tick_bay(delta: float) -> void :
	var want: = 1.0 if _bay_want else 0.0
	if absf(_bay - want) < 0.001:
		return
	_bay = move_toward(_bay, want, delta / BAY_TIME)
	_pose_bay()




func _pose_bay() -> void :
	var a: = _bay_open * smoothstep(0.0, 1.0, _bay)
	if _bay_l != null:
		_bay_l.rotation.z = - a
	if _bay_r != null:
		_bay_r.rotation.z = a




func _release(i: int) -> void :
	if game == null:
		return
	var from: = global_position
	if _drop != null:
		from = _drop.global_position
	if nuke != null:

		if is_instance_valid(nuke) and nuke.has_method("released"):
			nuke.released(self, from, _dir * SPEED)
		if game.has_method("on_bomb_released"):
			game.on_bomb_released(self, i)
		return
	if i < held.size() and held[i] == 1:
		return
	var side: = Vector3( - _dir.z, 0.0, _dir.x)
	var fall: = sqrt(2.0 * ALT / AirBomb.GRAVITY)


	var v: = _dir * SPEED\
	+ side * (_rng.randf_range( - SCATTER.x, SCATTER.x) / fall)\
	+ _dir * (_rng.randf_range( - SCATTER.y, SCATTER.y) / fall)
	var b: = AirBomb.new()
	game.add_child(b)
	b.launch(game, self, team, from, v)
	if game.has_method("on_bomb_released"):
		game.on_bomb_released(self, i)


func _gone() -> void :
	live = false
	state = State.GONE
	if game != null and game.has_method("retire_bomber"):
		game.retire_bomber(self)
	else:
		queue_free()





func air_alive() -> bool:
	return live and not dead and (state == State.APPROACH or state == State.DROPPING
		or state == State.LEAVING)



func air_centre() -> Vector3:
	return global_position



func air_velocity() -> Vector3:
	return _puppet_vel if net_puppet else _vel



func ir_point() -> Vector3:
	return global_transform * IR_LOCAL


func max_hp() -> float:
	return hp_max




func airframe_distance(p: Vector3) -> float:
	var l: Vector3 = global_transform.affine_inverse() * p
	var best: = INF
	for part: Array in AIR_PARTS:
		var k: Vector3 = part[3]
		var a: Vector3 = (part[0] as Vector3) * k
		var b: Vector3 = (part[1] as Vector3) * k
		var q: = l * k
		var ab: = b - a
		var t: = clampf((q - a).dot(ab) / maxf(ab.length_squared(), 1e-06), 0.0, 1.0)
		best = minf(best, maxf((a + ab * t).distance_to(q) - float(part[2]), 0.0))
	return best





func airframe_strike(from_w: Vector3, to_w: Vector3) -> Vector3:
	var inv: = global_transform.affine_inverse()
	var o: Vector3 = inv * from_w
	var e: Vector3 = inv * to_w


	var d: = e - o
	var dl: = d.length()
	if dl < 0.0001:
		return Vector3.INF
	var t0: = clampf( - o.dot(d) / (dl * dl), 0.0, 1.0)
	if (o + d * t0).length() > SPAN * 0.55:
		return Vector3.INF
	var best_t: = INF
	for part: Array in AIR_PARTS:
		var k: Vector3 = part[3]
		var r: float = part[2]
		var got: = _segments(o * k, e * k, (part[0] as Vector3) * k, (part[1] as Vector3) * k)
		if got.x < r and got.y < best_t:
			best_t = got.y
	if best_t == INF:
		return Vector3.INF
	return global_transform * (o + d * best_t)




static func _segments(p0: Vector3, p1: Vector3, q0: Vector3, q1: Vector3) -> Vector2:
	var u: = p1 - p0
	var v: = q1 - q0
	var w: = p0 - q0
	var a: = u.dot(u)
	var b: = u.dot(v)
	var c: = v.dot(v)
	var dd: = w.dot(u)
	var ee: = w.dot(v)
	var den: = a * c - b * b
	var s: = 0.0
	var t: = 0.0
	if den > 1e-08:
		s = clampf((b * ee - c * dd) / den, 0.0, 1.0)
	t = clampf((b * s + ee) / c, 0.0, 1.0) if c > 1e-08 else 0.0
	s = clampf((b * t - dd) / a, 0.0, 1.0) if a > 1e-08 else 0.0
	return Vector2((p0 + u * s).distance_to(q0 + v * t), s)





func take_warhead(through: float, from: Vector3, by: Node = null) -> void :
	if dead or net_puppet or through <= 0.0:
		return
	if by != null and is_instance_valid(by):
		hit_by = by
	_hurt(through * warhead_roll(_hit_rng) * warhead_k, from, true)





static func warhead_roll(rng: RandomNumberGenerator) -> float:
	return rng.randf_range(WARHEAD_ROLL.x, WARHEAD_ROLL.y)




func take_fire(amount: float, from: = Vector3.INF) -> void :
	if dead or net_puppet or amount <= 0.0:
		return
	_hurt(amount * ROUND_K * gun_k, from if from != Vector3.INF else global_position, false)


func _hurt(amount: float, from: Vector3, warhead: bool) -> void :
	hp -= amount
	var share: = hp / maxf(hp_max, 0.01)
	var want: = 0
	if share <= BURN2_AT:
		want = 2
	elif share <= BURN_AT:
		want = 1
	while _burning() < want:
		if not _ignite(_engine_near(from)):
			break
	if hp <= 0.0:
		_shot_down(from, warhead)


func _burning() -> int:
	var n: = 0
	for i in 8:
		if fire_mask & (1 << i):
			n += 1
	return n



func _engine_near(p: Vector3) -> int:
	var best: = -1
	var best_d: = INF
	for i in _engines.size():
		if fire_mask & (1 << i):
			continue
		var d: = _engines[i].global_position.distance_squared_to(p)
		if d < best_d:
			best_d = d
			best = i
	return best




func _ignite(i: int) -> bool:
	if i < 0 or i >= _engines.size() or fire_mask & (1 << i):
		return false
	fire_mask |= 1 << i
	_draw_fire(i)
	return true




static func fire_material() -> ShaderMaterial:
	if _fire_mat == null:
		_fire_mat = ShaderMaterial.new()
		_fire_mat.shader = preload("res://shaders/missile_flame.gdshader")
		_fire_quad = QuadMesh.new()
		_fire_quad.size = Vector2.ONE
	return _fire_mat


static func fire_quad() -> QuadMesh:
	fire_material()
	return _fire_quad


func _draw_fire(i: int) -> void :
	if _fires.has(i) or i < 0 or i >= _engines.size():
		return
	fire_material()
	var at: = _engines[i]
	var flames: Array[MeshInstance3D] = []
	for k in 2:
		var f: = MeshInstance3D.new()
		f.mesh = _fire_quad
		f.material_override = _fire_mat
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		f.rotation = Vector3(PI * 0.5, 0.0, 0.0)
		var len: = FIRE_PLUME.y * (1.0 if k == 0 else 0.45)
		f.scale = Vector3(FIRE_PLUME.x * (1.0 if k == 0 else 0.8), len, 1.0)
		f.position = Vector3(0.0, 0.0, len * 0.5 - 1.5)
		f.set_instance_shader_parameter("seed", _hit_rng.randf())
		f.set_instance_shader_parameter("power", FIRE_POWER)
		at.add_child(f)
		flames.append(f)
	var light: = OmniLight3D.new()
	light.light_color = Color(1.0, 0.55, 0.22)
	light.light_energy = FIRE_LIGHT
	light.omni_range = 16.0
	light.shadow_enabled = false
	light.position = Vector3(0.0, 0.0, 2.0)
	at.add_child(light)
	var smoke: SmokeRibbon = null
	if game != null:
		smoke = SmokeRibbon.make(game, SmokeRibbon.Kind.BURN, FIRE_SMOKE[0], FIRE_SMOKE[1], 
			FIRE_SMOKE[2], FIRE_SMOKE[3])
	_fires[i] = {"flames": flames, "light": light, "smoke": smoke}




func _tick_fires() -> void :
	if _fires.is_empty():
		return
	var t: = float(SimClock.ms()) * 0.001
	for i: int in _fires:
		var f: Dictionary = _fires[i]
		var at: = _engines[i].global_position if i < _engines.size() else global_position
		var smoke: SmokeRibbon = f.smoke
		if smoke != null and is_instance_valid(smoke):
			smoke.add(at + Vector3(0.0, 0.0, 0.0), 1.0)
		var k: = 0
		for fl: MeshInstance3D in f.flames:
			if is_instance_valid(fl):
				fl.set_instance_shader_parameter("power", FIRE_POWER
					* (0.7 + 0.3 * sin(t * (11.0 + 3.0 * k) + float(i) * 1.7)))
			k += 1
		var light: OmniLight3D = f.light
		if is_instance_valid(light):
			light.light_energy = FIRE_LIGHT * (0.8 + 0.2 * sin(t * 13.0 + float(i)))



func _close_fires() -> void :
	for i: int in _fires:
		var smoke: SmokeRibbon = (_fires[i] as Dictionary).smoke
		if smoke != null and is_instance_valid(smoke):
			smoke.close()







func _shot_down(from: Vector3, warhead: bool) -> void :
	if dead:
		return
	dead = true
	hp = 0.0
	_fall_seed = _hit_rng.randi() & 2147483647
	var l: = to_local(from) if from != Vector3.INF else Vector3.RIGHT
	_fall_side = 1 if l.x >= 0.0 else -1
	var wing: = warhead and (_hit_rng.randf() < WING_OFF_CHANCE or has_meta(&"wing_off"))
	_fall_bombs = 0 if nuke != null else bombs_left()
	_next_bomb = _releases.size()
	_begin_fall(_fall_seed, _fall_side, _fall_side if wing else 0)
	if game != null:
		var who: = String(hit_by.name) if hit_by != null and is_instance_valid(hit_by) else "?"
		if game.get("_log") == true:
			print("[bomber] %s shot down at %v (%d bombs aboard, the %s wing %s) by %s" % [
				name, global_position, _fall_bombs, "right" if _fall_side > 0 else "left", 
				"off" if wing else "hit", who])
		if game.has_method("on_bomber_down"):
			game.on_bomber_down(self)
	NetVehicles.bomber_down(game, self)
	shot_down.emit(self)





func _begin_fall(fall_seed: int, side: int, wing: int) -> void :
	state = State.FALLING
	dead = true
	_fall_t = 0.0
	_fall_seed = fall_seed
	_fall_rng.seed = fall_seed
	_fall_side = side
	_wing_off = wing
	_bay_want = false
	_bursts_left = FALL_BURSTS
	_burst_t = _fall_rng.randf_range(0.7, 1.4)

	for i in _engines.size():
		var x: = _engines[i].position.x
		if (x > 0.0) == (side > 0):
			_ignite(i)
	_ignite(_engine_near(global_transform * Vector3(-12.0 * float(side), 0.0, -5.0)))
	if game != null:
		var at: = global_transform * Vector3(6.0 * float(side), 0.0, -3.0)
		AirburstFX.burst(game, at, 2.4, _vel if not net_puppet else _puppet_vel)
		if "audio" in game and game.audio != null:
			game.audio.play("sam_burst", at, 0.62, 8.0)
		if game.has_method("kick_camera"):
			game.kick_camera(at, 0.5)
	if wing != 0:
		BomberWreck.wing_off(game, self, wing, fall_seed)




func _tick_fall(delta: float) -> void :
	_fall_t += delta
	var lift: = lerpf(1.0, FALL_LIFT_MIN, smoothstep(0.0, FALL_LIFT_FADE, _fall_t))
	if _wing_off != 0:
		lift *= 0.65
	var roll_max: = deg_to_rad(FALL_ROLL_MAX_DEG * (1.25 if _wing_off != 0 else 1.0))
	var r: = _fall_roll_step(_roll, _roll_rate, roll_max * float(_fall_side), delta)
	_roll = r.x
	_roll_rate = r.y
	var vh: = Vector3(_vel.x, 0.0, _vel.z)
	var sp: = vh.length() * exp( - FALL_DRAG * delta)
	var turn: = G * tan(clampf(_roll, -1.3, 1.3)) * lift / maxf(sp, 12.0)
	_heading -= turn * delta
	_dir = Vector3( - sin(_heading), 0.0, - cos(_heading))
	var vy: = _vel.y - G * (1.0 - lift) * delta
	_vel = _dir * sp + Vector3.UP * vy
	global_position += _vel * delta
	_climb = 0.0
	var path: = atan2(_vel.y, maxf(sp, 1.0))
	global_basis = Basis(Vector3.UP, _heading) * Basis(Vector3.RIGHT, path * 1.1)\
	* Basis(Vector3.FORWARD, _roll)
	_tick_bursts(delta)


	var reach: = maxf(2.2, maxf(SPAN * 0.5 * sin(absf(_roll)) * 0.85, 
		24.4 * sin(maxf( - path, 0.0))))
	var ground: = _ground_y(global_position)
	if global_position.y - reach <= ground or _fall_t > FALL_GIVE_UP:
		_impact(ground)



static func _fall_roll_step(roll: float, rate: float, want: float, delta: float) -> Vector2:
	var accel: = deg_to_rad(FALL_ROLL_ACCEL_DEG)
	var err: = want - roll
	var want_rate: = signf(err) * minf(deg_to_rad(FALL_ROLL_RATE_DEG), sqrt(2.0 * accel * absf(err)))
	rate = move_toward(rate, want_rate, accel * delta)
	return Vector2(roll + rate * delta, rate)




func _tick_bursts(delta: float) -> void :
	if _bursts_left <= 0 or game == null:
		return
	_burst_t -= delta
	if _burst_t > 0.0:
		return
	_bursts_left -= 1
	_burst_t = _fall_rng.randf_range(0.9, 1.8)
	var at: = global_transform * Vector3(_fall_rng.randf_range(-14.0, 14.0), 
		_fall_rng.randf_range(-1.0, 1.5), _fall_rng.randf_range(-12.0, 10.0))
	AirburstFX.burst(game, at, _fall_rng.randf_range(1.4, 2.2), air_velocity())
	if "audio" in game and game.audio != null:
		game.audio.play("sam_burst", at, _fall_rng.randf_range(0.55, 0.75), 4.0)
	_ignite(_engine_near(at))




func _ground_y(p: Vector3) -> float:
	var space: = get_world_3d().direct_space_state if is_inside_tree() else null
	if space == null:
		return 0.0
	_ground_q.from = Vector3(p.x, p.y, p.z)
	_ground_q.to = Vector3(p.x, -8.0, p.z)
	_ground_q.collision_mask = Soldier.LAYER_WORLD
	_ground_q.collide_with_areas = false
	var hit: = space.intersect_ray(_ground_q)
	return maxf((hit.position as Vector3).y, -3.0) if not hit.is_empty() else 0.0




func _impact(ground: float) -> void :
	state = State.DOWN
	_close_fires()
	var at: = Vector3(global_position.x, ground, global_position.z)
	var travel: = Vector3(_vel.x, 0.0, _vel.z)
	if game != null:
		if game.get("_log") == true:
			print("[bomber] %s down at %v after %.1f s, %.0f m/s, %d bombs aboard" % [
				name, at, _fall_t, _vel.length(), _fall_bombs])
		BomberWreck.crash(game, self, at, travel, _fall_bombs, _fall_seed)
	crashed.emit(self, at)
	_gone()






func puppet_apply(pos: Vector3, q: Quaternion, in_state: int, bay: float, 
		fires: = -1) -> void :
	global_transform = Transform3D(Basis(q), pos)
	state = in_state as State
	_bay = bay
	_pose_bay()
	if fires >= 0 and fires != fire_mask:
		for i in 8:
			if fires & (1 << i) and not (fire_mask & (1 << i)):
				fire_mask |= 1 << i
				_draw_fire(i)




func net_shot_down(fall_seed: int, side: int, wing: int) -> void :
	if dead:
		return
	_begin_fall(fall_seed, side, wing)




func _process(delta: float) -> void :
	if not live or game == null:
		return

	var moved: = global_position - _last_pos
	_last_pos = global_position
	if net_puppet and delta > 0.0:
		_puppet_vel = _puppet_vel.lerp(moved / delta, minf(1.0, 8.0 * delta))
	_tick_fires()

	if net_puppet and state == State.FALLING:
		_tick_bursts(delta)
	var audio: Audio = game.get("audio") as Audio
	if audio == null:
		return
	var vel: = _puppet_vel if net_puppet else _vel
	var listener: Vector3 = audio.listener_at
	var rel: = global_position - listener
	var d: = rel.length()
	var near: = 1.0 - clampf((d - NEAR_IN) / (NEAR_OUT - NEAR_IN), 0.0, 1.0)
	var closing: = 0.0
	if d > 1.0:
		closing = - vel.dot(rel / d)
	var want: = clampf(closing / SOUND_SPEED, - DOPPLER_MAX, DOPPLER_MAX)
	_doppler = lerpf(_doppler, want, minf(1.0, 3.0 * delta))
	if game.get("no_jet_bed") == true:
		return
	if _bed < 0:
		_bed = audio.bed_start("jet_bed")
	if _bed >= 0:
		audio.bed_set(_bed, global_position, lerpf(BED_FAR_DB, BED_NEAR_DB, near), 
			1.0 + _doppler)


func _exit_tree() -> void :
	_close_fires()
	if _bed < 0:
		return
	if game != null and is_instance_valid(game):
		var audio: Audio = game.get("audio") as Audio
		if audio != null and is_instance_valid(audio):
			audio.bed_stop(_bed)
	_bed = -1
