class_name FPVDrone
extends Node3D

































const CRUISE_SPEED: = 16.0
const HUNT_SPEED: = 11.0
const DIVE_SPEED: = 33.0
const LAUNCH_SPEED: = 6.0



const MAX_ACCEL: = 30.0


const RESPONSE: = 0.42



const MAX_TILT: = deg_to_rad(48.0)
const YAW_RATE: = 7.0


const CRUISE_ALT: = 11.0
const HUNT_ALT: = 5.5



const STALK_ALT: = 2.6
const ALT_GAIN: = 2.2





const LOOK: = 5.0
const WHISKER_DEG: = 34.0
const AVOID_PUSH: = 22.0


const COMMIT: = 5.5
























const TRENCH_LIP: = 3.2
const TRENCH_SPEED: = 0.52




const DIVE_RANGE: = 24.0


const LEAD_TIME: = 0.42


const STRIKE: = 1.6









const AIMED_AT: = 3.2















const AIRSPACE: = 70.0



const AIRSPACE_GROW: = 2.5
const AIRSPACE_GROW_MAX: = 60.0
const OUTSIDE_COST: = 0.6


static var airspace_on: = not UserArgs.args.has("--nodroneairspace")


static var crash_on: = not UserArgs.args.has("--nodronecrash")



static var harmless: = false













static var roof_on: = not UserArgs.args.has("--oldroofdive")








const HIT_CHANCE: = 0.49





const SURVIVE_CHANCE: = 0.6



const LETHAL: = 2.4
const BLAST: = 6.2
const MAX_DAMAGE: = 130.0





const ENDURANCE: = 82.0






const NOTICE_RANGE: = 26.0


const BASE_KILL: = 0.07



const RANGE_HALVING: = 10.0
const SPEED_HALVING: = 12.0
































static var shoot_on: = not UserArgs.args.has("--nodroneshoot")

const SIGHT_RANGE: = 45.0


const HEAR_RANGE: = 70.0


const ROUND_KILL: = 0.08

const ROUND_RANGE_HALVING: = 20.0

const CROSS_HALVING: = 10.0


const CLOSE_HALVING: = 45.0

const RADIUS: = 0.24






const VEHICLE_PREF: = 45.0


const VEHICLE_STRIKE: = 1.9






const TERMINAL: = 0.5
const TERMINAL_PITCH: = 0.46





const TERMINAL_DB: = 17.0



const STRIKE_DB: = 5.0







const WRECK_MAX: = 10.0
const WRECK_DRAG: = 0.45
const WRECK_SPIN: = 7.0


const WRECK_SMOKE_STEP: = 0.9








const CRASH_LIFT: = 0.72
const CRASH_FADE: = 2.4
const CRASH_WANDER: = 7.0
const CRASH_SPIN: = 9.0
const CRASH_MAX: = 9.0
































static var tumble_on: = not UserArgs.args.has("--nodronetumble")

enum Cause{SHOT, LINK, JAM}

const JAM_DRAG: = 0.03

enum Fuse{FIRST, SECOND, THIRD, REST, AIR, DUD}




const FUSE_SHOT: = [0.34, 0.18, 0.08, 0.12, 0.12, 0.16]
const FUSE_LINK: = [0.62, 0.12, 0.04, 0.1, 0.02, 0.1]
const TUMBLE_MAX: = 9.0
const TUMBLE_BOUNCES: = 5
const TUMBLE_DRAG: = 0.22


const SKID_SPEED: = 3.2


const TUMBLE_BURST: = 0.8

const DUD_HIT: = Vector2(10.0, 26.0)


const TUMBLE_MAX_DB: = 1.0




const DOPPLER_GAIN: = 3.5

const SKID_FX_EVERY: = 0.11



const TUMBLE_SMOKE_STEP: = 0.55


static var falling: Array = []
static var tumbles_started: = 0


static var jams_started: = 0














static var dodge_on: = not UserArgs.args.has("--nododge")
const DODGE_ETA: = 0.85
const DODGE_TARGET: = 0.6
const DODGE_NEAR: = 3.8
const DODGE_NEIGHBOUR: = 0.35

const DODGE_HIT: = 0.45

const DODGE_SPLASH: = 0.35

enum State{LAUNCH, TRANSIT, HUNT, DIVE, GONE}

signal finished(drone: FPVDrone)

var team: = 0
var operator: Node = null
var live: = true


var ended_by: = ""

var pot_shots: = 0


var net_puppet: = false
var _net_last: = Vector3.INF
var _net_vel: = Vector3.ZERO









static var net_ease_on: bool = not UserArgs.args.has("--oldnetlean")
const NET_EASE_S: = 0.15
var _net_vs: = Vector3.INF
var _net_as: = Vector3.INF
var state: = State.LAUNCH




var area: = Vector3.ZERO
var area_radius: = 26.0


var automatic: = false

var _game: Node = null
var _vel: = Vector3.ZERO
var _target: Node3D = null



var _gap: Array = []
var _gap_down: = false
var _life: = 0.0
var _scan_t: = 0.0

var _jam_t: = 0.0
var _loiter: = 0.0
var _jitter: = 0.0
var _yaw: = 0.0
var _props: Array[Node3D] = []
var _hull: Node3D = null
var _snd: AudioStreamPlayer3D = null
var _light: OmniLight3D = null


var _tight: = false
var _wreck: = false
var _wreck_reported: = false
var _wreck_t: = 0.0
var _wreck_spin: = Vector3.ZERO
var _since_puff: = 0.0




var ordered: Node3D = null




var pilot: Node = null
var _hunt_t: = 0.0
var _crash: = false
var _crash_t: = 0.0
var _crash_armed: = false
var _had_operator: = false



var rounds_at: = 0
var odds_sum: = 0.0


var strike_note: = ""



var crash_seed: = 0
var crash_cause: int = Cause.SHOT
var bounces: = 0
var _crng: = RandomNumberGenerator.new()
var _t_lift: = 0.0
var _t_fade: = 1.0
var _t_surge_hz: = 2.0
var _t_phase: = 0.0
var _t_sputter: = 0.0
var _t_w: = Vector3.ZERO
var _t_veer: = Vector3.ZERO
var _t_recover: = 0.0
var _t_fuse: int = Fuse.FIRST
var _t_cook: = -1.0
var _t_bounce: = 0.4
var _t_grip: = 0.5
var _t_whine_hz: = 8.0
var _t_trail: = false
var _t_thrust: = 0.0
var _t_cut: = 0.0
var _t_cut_roll: = 0.0
var _t_rev: = 0.0
var _t_whine: = 0.0
var _t_skid: = false
var _t_fx_t: = 0.0
var _t_hit_dir: = Vector3.ZERO




var shoot_model: = true
var dodge_model: = true


var _dodge_asked: = false
var _dodge_queue: Array = []








func launch(g: Node, by: Node, in_team: int, from: Vector3, 
		at: Vector3, radius: = 26.0, target: Node3D = null) -> void :
	_game = g
	operator = by
	_had_operator = by != null
	shoot_model = shoot_on
	dodge_model = dodge_on
	team = in_team
	area = Vector3(at.x, 0.0, at.z)
	area_radius = radius
	if target != null and is_instance_valid(target) and not target.dead:
		ordered = target
		_target = target
	global_position = from
	_vel = Vector3.UP * LAUNCH_SPEED
	_yaw = atan2(area.x - from.x, area.z - from.z)
	_loiter = randf() * TAU
	_jitter = randf() * TAU
	_build_mesh()
	_build_sound()




func _build_mesh() -> void :
	_hull = Node3D.new()
	_hull.name = "Airframe"
	add_child(_hull)

	var dark: = StandardMaterial3D.new()
	dark.albedo_color = Color(0.09, 0.1, 0.11)
	dark.roughness = 0.55
	dark.metallic = 0.15


	var core: = MeshInstance3D.new()
	var cm: = BoxMesh.new()
	cm.size = Vector3(0.13, 0.075, 0.2)
	core.mesh = cm
	core.material_override = dark
	_hull.add_child(core)




	var head: = MeshInstance3D.new()
	var hm: = CylinderMesh.new()
	hm.top_radius = 0.0
	hm.bottom_radius = 0.055
	hm.height = 0.14
	hm.radial_segments = 7
	head.mesh = hm
	var hmat: = StandardMaterial3D.new()
	hmat.albedo_color = Color(0.42, 0.34, 0.22)
	hmat.roughness = 0.7
	head.material_override = hmat
	head.rotation_degrees = Vector3(-90, 0, 0)
	head.position = Vector3(0, -0.015, -0.15)
	_hull.add_child(head)

	var arm_mesh: = BoxMesh.new()
	arm_mesh.size = Vector3(0.018, 0.012, 0.2)
	var disc: = CylinderMesh.new()
	disc.top_radius = 0.105
	disc.bottom_radius = 0.105
	disc.height = 0.004
	disc.radial_segments = 10




	var dm: = StandardMaterial3D.new()
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dm.albedo_color = Color(0.62, 0.66, 0.72, 0.16)
	dm.cull_mode = BaseMaterial3D.CULL_DISABLED

	for i in 4:
		var a: = PI * 0.25 + TAU * float(i) / 4.0
		var off: = Vector3(sin(a) * 0.145, 0.0, cos(a) * 0.145)
		var arm: = MeshInstance3D.new()
		arm.mesh = arm_mesh
		arm.material_override = dark
		arm.position = off * 0.5
		arm.rotation.y = a
		_hull.add_child(arm)

		var p: = Node3D.new()
		p.position = off + Vector3(0, 0.03, 0)
		var pd: = MeshInstance3D.new()
		pd.mesh = disc
		pd.material_override = dm
		p.add_child(pd)
		_hull.add_child(p)
		_props.append(p)

	for n in _all_meshes(_hull):
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF




	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.22, 0.18)
	_light.light_energy = 1.1
	_light.omni_range = 2.6
	_light.shadow_enabled = false
	add_child(_light)


func _all_meshes(n: Node) -> Array:
	var out: Array = []
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		out.append_array(_all_meshes(c))
	return out





























const MOTOR_PATH: = "res://Assets/Audio/fpv/motor_loop.wav"




const SND_RATE: = 22050
const MOTOR_HZ: = [188, 197, 205, 214]










const MOTOR_DB: = -22.0



const MAX_DB: = -5.0

static var _motor_stream: AudioStreamWAV = null


static func motor_stream() -> AudioStreamWAV:
	if _motor_stream != null:
		return _motor_stream
	if not UserArgs.args.has("--oldfpvsound"):
		if not ResourceLoader.exists(MOTOR_PATH):
			return null
		var s: = load(MOTOR_PATH) as AudioStreamWAV
		if s != null and s.loop_mode == AudioStreamWAV.LOOP_DISABLED:
			s.loop_mode = AudioStreamWAV.LOOP_FORWARD
			s.loop_begin = 0
			s.loop_end = int(s.get_length() * s.mix_rate)
		_motor_stream = s
		return s
	var n: = SND_RATE
	var buf: = PackedByteArray()
	buf.resize(n * 2)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 19229

	var lp: = 0.0
	for i in n:
		var t: = float(i) / float(SND_RATE)
		var v: = 0.0
		for m in MOTOR_HZ.size():
			var f: float = float(MOTOR_HZ[m])



			for k in range(1, 7):
				v += sin(TAU * f * float(k) * t) / pow(float(k), 1.35)
		v /= float(MOTOR_HZ.size()) * 2.6
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.35)
		v += lp * 0.22
		var s: = int(clampf(v, -1.0, 1.0) * 30000.0)
		buf.encode_s16(i * 2, s)
	var w: = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = SND_RATE
	w.stereo = false
	w.data = buf
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = n
	_motor_stream = w
	return w


func _build_sound() -> void :
	_snd = AudioStreamPlayer3D.new()
	_snd.bus = MenuMusic.sfx_bus()
	_snd.stream = motor_stream()




	_snd.unit_size = 14.0
	_snd.max_db = MAX_DB
	_snd.volume_db = MOTOR_DB
	_snd.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	_snd.attenuation_filter_cutoff_hz = 5200.0
	_snd.attenuation_filter_db = -18.0


	_snd.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_PHYSICS_STEP
	_snd.pitch_scale = 0.82
	add_child(_snd)
	_snd.play()









static var tick_usec: = 0
static var tick_max_usec: = 0


func _physics_process(delta: float) -> void :
	if net_puppet:
		_net_tick(delta)
		return
	var t0: = Time.get_ticks_usec()
	_fly(delta)
	var us: = Time.get_ticks_usec() - t0
	tick_usec += us
	tick_max_usec = maxi(tick_max_usec, us)


func _fly(delta: float) -> void :
	if _crash:
		if tumble_on:
			_tumble(delta)
		else:
			_crash_fall(delta)
		return
	if _wreck:
		_fall(delta)
		return
	if not live:
		return
	_life += delta
	if _life > ENDURANCE:


		_ditch()
		return


	if not crash_on:
		if operator != null and not is_instance_valid(operator):
			operator = null
	elif _had_operator and (operator == null or not is_instance_valid(operator)\
	or operator.dead or operator.downed):
		lose_link()
		return


	_jam_t -= delta
	if _jam_t <= 0.0:
		_jam_t = DroneJammer.EVERY
		if DroneJammer.cuts(_game, global_position, team):
			jam()
			return

	_scan_t -= delta
	if _scan_t <= 0.0:
		_scan_t = 0.33
		if pilot == null:
			_reacquire()
		_alert_ground()




	_tight = _in_the_channel()

	var want: Vector3 = _commanded_velocity(delta) if pilot == null\
	else pilot.steer(delta)
	if pilot == null and (state != State.DIVE or _target_distance() > COMMIT or _tight):
		want += _avoid()
	_consider_dodge(delta)



	var acc: = (want - _vel) / RESPONSE
	acc = acc.limit_length(MAX_ACCEL)
	_vel += acc * delta
	_vel = _vel.limit_length(_speed_cap())

	var step: = _vel * delta
	if _strike_check(step) if pilot == null else pilot.strike(step):
		return
	global_position += step
	_fly_attitude(acc, delta)
	_run_motors(delta)


func _speed_cap() -> float:
	var cap: = HUNT_SPEED
	match state:
		State.LAUNCH: cap = LAUNCH_SPEED * 1.6
		State.TRANSIT: cap = CRUISE_SPEED
		State.DIVE: cap = DIVE_SPEED
	return cap * TRENCH_SPEED if _tight else cap













func _in_the_channel() -> bool:
	if global_position.y > TRENCH_LIP:
		return false
	if _game == null or _game.trench == null:
		return false
	return _game.trench.near_dug(global_position, TrenchNet.CELL)








func _commanded_velocity(delta: float) -> Vector3:
	match state:
		State.LAUNCH:


			var climb: = _ground_here() + CRUISE_ALT * 0.7
			if global_position.y >= climb or _life > 4.0:
				state = State.TRANSIT
			return Vector3.UP * LAUNCH_SPEED

		State.TRANSIT:
			var to: = Vector3(area.x - global_position.x, 0.0, 
				area.z - global_position.z)



			if to.length() < area_radius * 0.55 or (airspace_on\
			and _target != null and _target_valid()\
			and _target_distance() < DIVE_RANGE * 1.8):
				state = State.HUNT
			var v: = to.normalized() * CRUISE_SPEED if to.length_squared() > 0.01\
			else Vector3.ZERO
			return v + Vector3.UP * _hold(CRUISE_ALT)

		State.HUNT:
			if _target != null:
				var d: = _target_distance()
				if d < DIVE_RANGE:
					state = State.DIVE
					return _run_in()
				return _stalk()





			var orbit: = area_radius * 0.7
			if airspace_on:
				_hunt_t += delta
				orbit = clampf(area_radius * 0.7 + _hunt_t * 0.5, 8.0, 42.0)
				_loiter += delta * (HUNT_SPEED / orbit)
			else:
				_loiter += delta * (HUNT_SPEED / maxf(area_radius, 1.0))
			var on: = area + Vector3(cos(_loiter), 0.0, sin(_loiter)) * orbit
			var to: = on - global_position
			to.y = 0.0
			return to.limit_length(HUNT_SPEED) + Vector3.UP * _hold(HUNT_ALT)

		State.DIVE:
			if _target == null or not _target_valid():
				state = State.HUNT
				return Vector3.UP * _hold(HUNT_ALT)
			return _run_in()
	return Vector3.ZERO






func _stalk() -> Vector3:
	var aim: Vector3 = _aim_point() + Vector3.UP * STALK_ALT
	if not _gap.is_empty():
		aim = _gap[0]
	var to: = aim - global_position
	return to.limit_length(HUNT_SPEED)





func _run_in() -> Vector3:
	if not _gap.is_empty() and _target is Soldier:
		var r: Array = RoofGap.steer(global_position, _gap, _aim_point(), _gap_down)
		_gap_down = r[1]
		return r[0]
	var lead: Vector3 = _aim_point()
	var v: Vector3 = _target.velocity
	lead += Vector3(v.x, 0.0, v.z) * LEAD_TIME
	var to: = lead - global_position
	if to.length_squared() < 0.0004:
		return _vel
	return to.normalized() * DIVE_SPEED




func _hold(want: float) -> float:
	var floor_y: = _ground_here()
	return clampf((floor_y + want - global_position.y) * ALT_GAIN, -7.0, 7.0)





func _ground_here() -> float:
	var space: = get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(
		global_position + Vector3.UP * 0.5, 
		global_position + Vector3.DOWN * 60.0, Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	var hit: = space.intersect_ray(q)
	return hit.position.y if not hit.is_empty() else 0.0







func _avoid() -> Vector3:
	var dir: = _vel
	dir.y = 0.0
	if dir.length_squared() < 0.25:
		return Vector3.ZERO
	dir = dir.normalized()
	var space: = get_world_3d().direct_space_state
	var push: = Vector3.ZERO
	var side: = deg_to_rad(WHISKER_DEG)
	for a in [0.0, side, - side]:
		var d: = dir.rotated(Vector3.UP, a)
		var q: = PhysicsRayQueryParameters3D.create(global_position, 
			global_position + d * (LOOK + RADIUS), Soldier.LAYER_WORLD)
		q.collide_with_areas = false
		var hit: = space.intersect_ray(q)
		if hit.is_empty():
			continue
		var near: float = global_position.distance_to(hit.position)
		var urgency: = 1.0 - clampf(near / (LOOK + RADIUS), 0.0, 1.0)



		var n: Vector3 = hit.normal
		n.y = maxf(n.y, 0.25)
		push += n.normalized() * AVOID_PUSH * urgency * urgency


	var qd: = PhysicsRayQueryParameters3D.create(global_position, 
		global_position + Vector3.DOWN * 1.4, Soldier.LAYER_WORLD)
	qd.collide_with_areas = false
	if not space.intersect_ray(qd).is_empty():
		push += Vector3.UP * AVOID_PUSH * 0.6
	return push













func _aim_point() -> Vector3:
	return _aim_point_of(_target)





func _aim_point_of(t: Node3D) -> Vector3:
	if t is Vehicle:
		var v: Vehicle = t
		var box: Vector3 = Vehicle.HULL[v.kind]
		var local: Vector3 = v.global_transform.affine_inverse() * global_position
		var half: = box * 0.5
		return v.global_transform * Vector3(
			clampf(local.x, - half.x, half.x), 
			box.y * 0.85, 
			clampf(local.z, - half.z, half.z))
	return t.chest_position()


func _target_valid() -> bool:
	if _target == null or not is_instance_valid(_target) or _target.dead:
		return false






	if _target is Soldier and (_target as Soldier).below:
		return false

	if _target == ordered:
		return true




	var d: = Vector2(_target.global_position.x - area.x, 
		_target.global_position.z - area.z).length()
	return d < (_reach() * 1.2 if airspace_on else area_radius * 1.35)



func _reach() -> float:
	if not airspace_on:
		return area_radius
	return maxf(area_radius, AIRSPACE) + minf(_hunt_t * AIRSPACE_GROW, 
		AIRSPACE_GROW_MAX)


func _ordered_valid() -> bool:
	if ordered == null or not is_instance_valid(ordered) or ordered.dead:
		ordered = null
		return false




	if ordered is Soldier and (ordered as Soldier).below:
		ordered = null
		return false
	return true






func assign(t: Node3D) -> void :
	if not live or t == null or not is_instance_valid(t) or t.dead:
		return
	if state == State.DIVE and _target != t and _target_valid()\
	and _target_distance() < COMMIT:
		return
	ordered = t
	_reacquire()


func _target_distance() -> float:
	if _target == null or not is_instance_valid(_target):
		return 1000000000.0
	return global_position.distance_to(_aim_point())









func _reacquire() -> void :


	if _ordered_valid():
		area = Vector3(ordered.global_position.x, 0.0, ordered.global_position.z)
		if _target != ordered:
			_target = ordered
			if state == State.DIVE:
				state = State.HUNT


		if state != State.DIVE:
			_set_gap(_target, [])
		return







	if state == State.DIVE and _target_valid():
		return
	if _game == null:
		return




	var reach: = area_radius if state == State.LAUNCH or state == State.TRANSIT\
	else _reach()
	var best: Node3D = null
	var best_d: = 1000000000.0
	var best_gap: Array = []
	for s: Soldier in _game.soldiers:

		if s.dead or s.surrendered or s.team == team or s.stowed():
			continue


		if s.below:
			continue
		if automatic and Surrender.holds_fire(_game, team, s.global_position, BLAST + 1.0):
			continue


		if s.hidden_from(global_position):
			continue
		var d: = Vector2(s.global_position.x - area.x, 
			s.global_position.z - area.z).length()
		if d > reach:
			continue




		if s.hidden_from_above(global_position):
			continue


		if _game.has_method("roofed") and _game.roofed(s.global_position):
			continue


		var score: = global_position.distance_to(s.global_position)
		if d > area_radius:
			score += (d - area_radius) * OUTSIDE_COST
		if s.downed:
			score += 40.0
		if score < best_d:






			var way: Array = []
			if roof_on and RoofGap.on:
				way = RoofGap.find(_game, get_world_3d().direct_space_state, s)
			if roof_on and under_roof(get_world_3d().direct_space_state, s.chest_position()):
				if way.is_empty():
					continue
				score += RoofGap.COST
				if score >= best_d:
					continue
			best_d = score
			best = s
			best_gap = way


	for v in _game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team == team:
			continue
		if automatic and Surrender.holds_fire(_game, team, v.global_position, BLAST + 1.0):
			continue
		var d: = Vector2(v.global_position.x - area.x, 
			v.global_position.z - area.z).length()
		if d > reach:
			continue



		var score: = global_position.distance_to(v.global_position) - VEHICLE_PREF
		if d > area_radius:
			score += (d - area_radius) * OUTSIDE_COST
		if v.tracks_dead:
			score += VEHICLE_PREF * 0.7



		elif v.hull_down() and not v.pit.net_covers(v.global_position):
			score -= VEHICLE_PREF * 0.5
		if score < best_d:
			best_d = score
			best = v
			best_gap = []
	if best != _target:
		_target = best
		_set_gap(best, best_gap)
		if _target == null and state == State.DIVE:
			state = State.HUNT
	elif best is Soldier and state != State.DIVE:

		_set_gap(best, best_gap)



func _set_gap(t: Node3D, way: Array) -> void :
	if not RoofGap.on or not roof_on or t == null or not is_instance_valid(t)\
	or not (t is Soldier):
		_gap = []
		_gap_down = false
		return
	if way.is_empty():
		way = RoofGap.find(_game, get_world_3d().direct_space_state, t as Soldier)
	if way != _gap:
		_gap_down = false
	_gap = way











func _consider_dodge(delta: float) -> void :
	for i in range(_dodge_queue.size() - 1, -1, -1):
		var e: Array = _dodge_queue[i]
		e[1] = float(e[1]) - delta
		if float(e[1]) > 0.0:
			continue
		_dodge_queue.remove_at(i)
		var who = e[0]
		if is_instance_valid(who) and not who.dead and not who.downed:
			who.begin_dodge(global_position, _vel)
	if state != State.DIVE or not (_target is Soldier) or not _target_valid():
		_dodge_asked = false
		return
	if _dodge_asked or not dodge_model or _game == null:
		return
	if _target_distance() / maxf(_vel.length(), HUNT_SPEED) > DODGE_ETA:
		return
	_dodge_asked = true
	var man: Soldier = _target
	var at: = man.global_position
	var pool: Array = _game.near(at, DODGE_NEAR + 1.0)\
	if _game.has_method("near") else _game.soldiers
	for s: Soldier in pool:
		if s.dead or s.downed or s.surrendered or s.team == team or s.stowed()\
		or s.seated:
			continue
		if s != man and Vector2(s.global_position.x - at.x, 
				s.global_position.z - at.z).length() > DODGE_NEAR:
			continue
		if randf() >= (DODGE_TARGET if s == man else DODGE_NEIGHBOUR):
			continue
		_dodge_queue.append([s, randf_range(0.0, 0.14) if s == man
			else randf_range(0.06, 0.28)])











func _alert_ground() -> void :
	if _game == null or state == State.LAUNCH:
		return
	var space: = get_world_3d().direct_space_state
	var sight: = SIGHT_RANGE if shoot_model else NOTICE_RANGE
	var reach: = HEAR_RANGE if shoot_model else NOTICE_RANGE



	var pool: Array = _game.near(global_position, reach)\
	if _game.has_method("near") else _game.soldiers
	for s: Soldier in pool:
		if s.dead or s.downed or s.surrendered or s.team == team or s.brain == null:
			continue

		if s.below and TunnelNet.wall:
			continue
		var eye: = s.eye_position()
		var d: = global_position.distance_to(eye)
		if d > reach:
			continue

		if shoot_model:
			s.brain.hear_aircraft()
		if d > sight:
			continue
		var q: = PhysicsRayQueryParameters3D.create(eye, 
			global_position, Soldier.LAYER_WORLD)
		q.collide_with_areas = false
		if not space.intersect_ray(q).is_empty():
			continue
		s.brain.see_aircraft(self)











func take_pot_shot(from: Soldier) -> void :

	if TickCrew.phase:
		TickCrew.note(take_pot_shot.bind(from))
		return
	if not live:
		return
	pot_shots += 1
	var d: = from.global_position.distance_to(global_position)
	var p: = BASE_KILL
	p *= pow(0.5, d / RANGE_HALVING)
	p *= pow(0.5, _vel.length() / SPEED_HALVING)


	p *= from.cls.suppression_weight
	if pilot != null:
		p *= pilot.shot_odds
	odds_sum += p
	if randf() < p:
		_shot_down(from)









func take_round(from: Soldier) -> void :

	if TickCrew.phase:
		TickCrew.note(take_round.bind(from))
		return
	if not live or from == null:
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
	if pilot != null:
		p *= pilot.shot_odds
	odds_sum += p
	if randf() < p:
		_shot_down(from)



func velocity_now() -> Vector3:
	return _vel




func diving_near(p: Vector3, r: float) -> bool:
	if not live or state != State.DIVE or _target == null\
	or not is_instance_valid(_target):
		return false
	return Vector2(_target.global_position.x - p.x, 
		_target.global_position.z - p.z).length() < r








func _shot_down(by: Soldier, seed_v: = -1) -> void :
	if not live:
		return
	if tumble_on:
		ended_by = "shot"
		_t_hit_dir = (global_position - by.eye_position()).normalized()\
		if by != null and is_instance_valid(by) else Vector3.DOWN
		_begin_tumble(Cause.SHOT, seed_v)
		return
	live = false
	ended_by = "shot"
	if _game != null:
		_game.on_explosion(global_position, team, Vector3.UP, 0.72, 
			ExplosionFX.Kind.GRENADE, 0.0, false, false, -1, true)
		if not harmless:
			_game.apply_blast(global_position, team, 
				by if is_instance_valid(by) else null, 
				LETHAL * 0.7, BLAST * 0.7, MAX_DAMAGE * 0.6)
	_break_up()




func shoot_down(by: Soldier = null, seed_v: = -1) -> void :
	_shot_down(by, seed_v)





func flak_hit(dir: Vector3) -> void :
	if TickCrew.phase:
		TickCrew.note(flak_hit.bind(dir))
		return
	if not live:
		return
	if not tumble_on:
		_shot_down(null)
		return
	ended_by = "flak"
	_t_hit_dir = dir.normalized() if dir.length_squared() > 1e-06 else Vector3.DOWN
	_begin_tumble(Cause.SHOT)






func _strike_check(step: Vector3) -> bool:










	if state == State.DIVE and _game != null:
		var tn: = _game.get("trench") as TrenchNet
		if tn != null:
			var netted: = tn.net_hit(global_position, global_position + step)
			if netted != TrenchNet.NONE:
				_snagged(tn, netted)
				return true





		if _game.has_method("pit_net_hit"):
			var pit: TankPit = _game.pit_net_hit(global_position, 
				global_position + step)
			if pit != null:
				_snagged_on_pit(pit)
				return true



		if _game.has_method("bunker_hit"):
			var bk = _game.bunker_hit(global_position, global_position + step)
			if bk != null:
				_on_bunker_roof(bk)
				return true


		if roof_on and step.length_squared() > 1e-06:
			var on_roof: = roof_hit(get_world_3d().direct_space_state, global_position, 
				global_position + step + step.normalized() * RADIUS)
			if on_roof != Vector3.INF:
				_on_house_roof(on_roof)
				return true
	if _target != null and is_instance_valid(_target) and not _target.dead:
		var aim: = _aim_point()
		var to: Vector3 = aim - global_position
		var along: = step.normalized().dot(to) if step.length_squared() > 1e-06 else 0.0
		var closest: Vector3 = global_position\
		+ step.normalized() * clampf(along, 0.0, step.length())




		var reach: float = STRIKE * (VEHICLE_STRIKE if _target is Vehicle else 1.0)
		if closest.distance_to(aim) < reach:




			if _target is Vehicle and (_target as Vehicle).hull_down():
				var tp: TankPit = (_target as Vehicle).pit
				if tp.net_hit(global_position, aim):
					_snagged_on_pit(tp)
					return true


			if roof_on:
				var over: = roof_hit(get_world_3d().direct_space_state, global_position, aim)
				if over != Vector3.INF:
					_on_house_roof(over)
					return true
			_impact(_target)
			return true


	if state == State.DIVE and step.length_squared() > 1e-06:
		var space: = get_world_3d().direct_space_state
		var q: = PhysicsRayQueryParameters3D.create(global_position, 
			global_position + step + step.normalized() * RADIUS, 
			Soldier.LAYER_WORLD)
		q.collide_with_areas = false
		var hit: = space.intersect_ray(q)
		if not hit.is_empty():
			global_position = hit.position + hit.normal * 0.4


			var on: Node3D = null
			if _target_valid() and _target_distance() < AIMED_AT:
				on = _target



				var tnb: TrenchNet = (_game.get("trench") as TrenchNet) if _game != null else null
				if on is Soldier and tnb != null\
				and tnb.net_between(on.global_position, global_position):
					on = null
			_impact(on)
			return true
	return false














func _impact(on: Node3D) -> void :
	if not live:
		return
	live = false
	var centre: = global_position
	var primary: Soldier = null


	var flat: Soldier = null

	if on is Vehicle and is_instance_valid(on) and not on.dead:
		centre = _aim_point_of(on)
		strike_note = "hull"
	elif on is Soldier and is_instance_valid(on) and not on.dead:
		var dodged: bool = on.dodging()

		if pilot != null or randf() < HIT_CHANCE * (DODGE_HIT if dodged else 1.0):
			primary = on
			centre = on.chest_position()
			strike_note = "dodged, hit" if dodged else "hit"
		elif dodged:



			var from: Vector3 = on.dodge_from()
			centre = Vector3(from.x + randf_range(-0.6, 0.6), from.y + 0.35, 
				from.z + randf_range(-0.6, 0.6))
			flat = on
			strike_note = "dodged, missed"
		else:



			var a: = randf() * TAU
			var r: = randf_range(2.0, 4.6)
			centre = on.chest_position()\
			+ Vector3(cos(a) * r, -0.6, sin(a) * r)
			strike_note = "missed"

	var src: Node = operator if is_instance_valid(operator) else null
	if _game != null:
		_game.on_explosion(centre, team, Vector3.UP, 0.9, 
			ExplosionFX.Kind.GRENADE, STRIKE_DB, false, false, -1, true)




	ended_by = "strike"
	if primary != null and not harmless:


		if randf() < (0.82 if primary.dodging() else SURVIVE_CHANCE):

			primary.take_damage(maxf(primary.hp - Soldier.BLAST_SPARED_HP * 0.4, 
				0.0), src)
			primary.knock_back(centre, Soldier.SPARED_POWER * 0.8, true)
		else:
			primary.take_damage(primary.hp + 40.0, src)
	elif flat != null and not harmless:


		var d: = centre.distance_to(flat.global_position + Vector3.UP * 0.3)
		if d < BLAST:
			var f: = 1.0 - clampf((d - LETHAL) / maxf(BLAST - LETHAL, 0.01), 0.0, 1.0)
			var dmg: = MAX_DAMAGE * f * DODGE_SPLASH
			if dmg > 0.5:
				flat.take_damage(dmg, src)
			flat.add_suppression(clampf(1.0 - d / BLAST, 0.0, 1.0) * 0.9)

	if _game != null and not harmless:





		if _game is Game and _vel.length_squared() > 0.01:
			(_game as Game).blast_in = _vel.normalized()
		_game.apply_blast(centre, team, src, LETHAL, BLAST, MAX_DAMAGE, 
			Vehicle.DRONE_ARMOUR, primary if primary != null else flat)
	_end()





















func _snagged(tn: TrenchNet, cell: Vector2i) -> void :
	if not live:
		return
	live = false


	var at: = tn.net_hit_point
	if at == Vector3.ZERO:
		at = tn.centre_of(cell) + Vector3.UP * TrenchNet.CAMO_NET.RIDGE_TOP
	var src: Node = operator if is_instance_valid(operator) else null
	if _game != null:
		_game.on_explosion(at, team, Vector3.UP, 0.9, 
			ExplosionFX.Kind.GRENADE, STRIKE_DB, false, false, -1, true)
		if not harmless:
			_game.apply_blast(at, team, src, LETHAL, BLAST, MAX_DAMAGE, 
				Vehicle.DRONE_ARMOUR, null)
	ended_by = "net"
	tn.strip_net(cell)
	_end()







func _on_bunker_roof(bk) -> void :
	if not live:
		return
	live = false
	var at: Vector3 = bk.roof_hit_point + Vector3.UP * 0.12
	var src: Node = operator if is_instance_valid(operator) else null
	if _game != null:
		_game.on_explosion(at, team, Vector3.UP, 0.9, 
			ExplosionFX.Kind.GRENADE, STRIKE_DB, false, false, -1, true)
		if not harmless:
			_game.apply_blast(at, team, src, LETHAL, BLAST, MAX_DAMAGE, 
				Vehicle.DRONE_ARMOUR, null)
	ended_by = "bunker"
	_end()







func _on_house_roof(at: Vector3) -> void :
	if not live:
		return
	live = false
	global_position = at
	var src: Node = operator if is_instance_valid(operator) else null
	var body = roof_hit_body
	if _game != null:
		_game.on_explosion(at, team, Vector3.UP, 0.9, 
			ExplosionFX.Kind.GRENADE, STRIKE_DB, false, false, -1, true)
		if not harmless:
			_game.apply_blast(at, team, src, LETHAL, BLAST, MAX_DAMAGE, 
				Vehicle.DRONE_ARMOUR, null)



			if RoofGap.on and is_instance_valid(body):
				RoofStrike.hit(_game, body, at - Vector3.UP * ROOF_STANDOFF)
	ended_by = "roof"
	_end()






static func roof_hit(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3) -> Vector3:
	var q: = PhysicsRayQueryParameters3D.create(a, b, Soldier.LAYER_ROOF)
	q.collide_with_areas = false
	q.hit_from_inside = true
	var hit: = space.intersect_ray(q)
	if hit.is_empty():
		return Vector3.INF
	roof_hit_body = hit.get("collider")
	var at: Vector3 = hit.position
	var n: Vector3 = hit.normal
	if n.length_squared() > 0.01:
		return at + n * ROOF_STANDOFF
	var top: = PhysicsRayQueryParameters3D.create(at + Vector3.UP * ROOF_LOOK_UP, at, 
		Soldier.LAYER_ROOF)
	top.collide_with_areas = false
	var over: = space.intersect_ray(top)
	if not over.is_empty():
		roof_hit_body = over.get("collider")
		return (over.position as Vector3) + Vector3.UP * ROOF_STANDOFF
	return at + Vector3.UP * ROOF_LOOK_UP * 0.1


static var roof_hit_body = null


const ROOF_STANDOFF: = 0.15
const ROOF_LOOK_UP: = 12.0





static func under_roof(space: PhysicsDirectSpaceState3D, at: Vector3) -> bool:
	var q: = PhysicsRayQueryParameters3D.create(at, at + Vector3.UP * ROOF_LOOK_UP, 
		Soldier.LAYER_ROOF)
	q.collide_with_areas = false
	return not space.intersect_ray(q).is_empty()















func _snagged_on_pit(pit: TankPit) -> void :
	if not live:
		return
	live = false
	var at: Vector3 = pit.net_hit_point
	if at == Vector3.ZERO:
		at = pit.bay_centre() + Vector3.UP * pit.net_ridge()
	var src: Node = operator if is_instance_valid(operator) else null
	if _game != null:
		_game.on_explosion(at, team, Vector3.UP, 0.9, 
			ExplosionFX.Kind.GRENADE, STRIKE_DB, false, false, -1, true)
		if not harmless:
			_game.apply_blast(at, team, src, LETHAL, BLAST, MAX_DAMAGE, 
				Vehicle.DRONE_ARMOUR * TankPit.NET_SPENT, null)
	ended_by = "net"
	pit.tear_net(pit.net_hit_section)
	_end()




func _ditch() -> void :
	if not live:
		return
	live = false
	ended_by = "battery"
	if _game != null:
		_game.spawn_dust(global_position, Vector3.UP, 3, 0.6)
	_end()







func lose_link() -> void :
	if not live:
		return
	if tumble_on:
		ended_by = "link"
		_begin_tumble(Cause.LINK)
		return
	live = false
	ended_by = "link"
	_crash = true
	_crash_t = 0.0
	_crash_armed = state != State.LAUNCH
	_wreck_spin = Vector3(randf_range(-1.0, 1.0), randf_range(-0.4, 0.4), 
		randf_range(-1.0, 1.0)).normalized() * CRASH_SPIN
	if _light != null and is_instance_valid(_light):
		_light.visible = false
	_wreck_reported = true
	finished.emit(self)






func jam() -> void :
	if not live:
		return
	if tumble_on:
		ended_by = "jam"
		_begin_tumble(Cause.JAM)
		return
	lose_link()
	ended_by = "jam"






enum Knock{GROUND, HARD, METAL, FLESH, SKID, SMASH}


var tumble_end: = ""





func _begin_tumble(cause: int, seed_v: = -1) -> void :
	live = false
	_crash = true
	_crash_t = 0.0
	bounces = 0
	crash_cause = cause
	crash_seed = seed_v if seed_v >= 0 else (randi() & 2147483647)


	_crash_armed = state != State.LAUNCH
	_personality(crash_seed, cause)
	if not _crash_armed:
		_t_fuse = Fuse.DUD
		_t_cook = -1.0
	if cause == Cause.SHOT:

		_vel = _vel * _crng.randf_range(0.55, 0.95)\
		+ _t_hit_dir * _crng.randf_range(1.0, 4.0)\
		+ Vector3(_crng.randf_range(-2.5, 2.5), _crng.randf_range(0.5, 3.0), 
			_crng.randf_range(-2.5, 2.5))
	_since_puff = 0.0
	falling.append(self)
	tumbles_started += 1
	if cause == Cause.JAM:
		jams_started += 1
	_tumble_hit_fx()
	NetVehicles.drone_tumbled(_game, self)
	_wreck_reported = true
	finished.emit(self)




func _personality(seed_v: int, cause: int) -> void :
	_crng.seed = seed_v
	var shot: = cause == Cause.SHOT



	var jammed: = cause == Cause.JAM
	_t_lift = _crng.randf_range(0.2, 0.95) if shot else _crng.randf_range(0.5, 0.85)
	_t_fade = _crng.randf_range(0.6, 2.6) if shot else _crng.randf_range(1.6, 3.0)
	if jammed:
		_t_lift *= 0.2
		_t_fade = _t_fade * 0.2
	_t_surge_hz = _crng.randf_range(0.7, 4.2)
	_t_phase = _crng.randf() * TAU
	_t_sputter = _crng.randf_range(0.0, 0.6)



	var w: = Vector3(_crng.randf_range(-2.5, 2.5), _crng.randf_range(-2.5, 2.5), 
		_crng.randf_range(-2.5, 2.5))
	var big: = _crng.randf_range(5.0, 17.0) * (1.0 if _crng.randf() < 0.5 else -1.0)
	match _crng.randi() % 4:
		0:
			w.z = big
		1:
			w.x = big
		2:
			w.y = big * 1.4
		_:
			w = w.normalized() * absf(big)
	_t_w = w if shot else w * 0.55
	var a: = _crng.randf() * TAU
	_t_veer = Vector3(cos(a), 0.0, sin(a)) * _crng.randf_range(0.0, 10.0)
	_t_recover = _crng.randf_range(0.4, 1.0) if _crng.randf() < 0.35 else 0.0
	if jammed:
		_t_recover = 0.0
	_t_bounce = _crng.randf_range(0.18, 0.55)
	_t_grip = _crng.randf_range(0.25, 0.85)
	_t_whine_hz = _crng.randf_range(4.0, 13.0)
	var odds: Array = FUSE_SHOT if shot else FUSE_LINK
	var roll: = _crng.randf()
	_t_fuse = Fuse.DUD
	for i in odds.size():
		roll -= float(odds[i])
		if roll <= 0.0:
			_t_fuse = i
			break
	_t_cook = _crng.randf_range(0.3, 1.4) if _t_fuse == Fuse.AIR else -1.0
	_t_trail = shot
	_t_cut = 0.0
	_t_cut_roll = 0.0
	_t_rev = 0.0
	_t_skid = false

	var lose: = (_crng.randi() % 3) if shot else 0
	for i in lose:
		var k: = _crng.randi() % maxi(_props.size(), 1)
		if k < _props.size():
			_props[k].visible = false





func _tumble_motors(delta: float) -> float:
	var k: = clampf(1.0 - _crash_t / maxf(_t_fade, 0.05), 0.0, 1.0)
	_t_cut = maxf(_t_cut - delta, 0.0)
	_t_rev = maxf(_t_rev - delta * 3.2, 0.0)
	_t_cut_roll -= delta
	if _t_cut_roll <= 0.0:
		_t_cut_roll = 0.09
		var r: = _crng.randf()
		if r < _t_sputter * 0.45:
			_t_cut = _crng.randf_range(0.05, 0.22)
		elif r > 0.9:
			_t_rev = 1.0
	var surge: = 0.64 + 0.48 * sin(_crash_t * TAU * _t_surge_hz + _t_phase)
	if _t_recover > 0.0 and _crash_t < 1.8:
		surge += _t_recover * 0.7 * maxf(sin(_crash_t * 3.4 + _t_phase), 0.0)
	_t_thrust = 0.0 if _t_cut > 0.0 else _t_lift * k * surge + _t_rev * 0.35 * k
	return k





func _tumble(delta: float) -> void :
	_crash_t += delta
	var k: = _tumble_motors(delta)
	if _t_cook >= 0.0 and _crash_t >= _t_cook:
		_tumble_detonate(global_position, Vector3.UP)
		return
	if _crash_t > TUMBLE_MAX:
		_tumble_rest()
		return
	if _t_skid:
		_skid(delta, k)
		return
	var up: = global_transform.basis.y
	var acc: = up * (9.81 * _t_thrust) + Vector3.DOWN * 9.81 + _t_veer * k
	acc += Vector3(sin(_crash_t * 2.3 + _t_phase), 0.0, 
		cos(_crash_t * 1.7 + _t_phase * 1.3)) * 3.0 * k
	_vel += acc * delta
	_vel *= 1.0 - clampf(TUMBLE_DRAG * delta, 0.0, 1.0)
	if crash_cause == Cause.JAM:




		_vel -= _vel * clampf(_vel.length() * JAM_DRAG * delta, 0.0, 0.9)
	var step: = _vel * delta
	if _tumble_contact(step):
		return
	global_position += step
	_tumble_spin(delta, k)
	_tumble_trail(step)
	_tumble_sound(delta)




func _tumble_contact(step: Vector3) -> bool:
	var from: = global_position
	var to: = from + step
	var man: = _man_in_way(from, to)
	if man != null:
		return _strike_man(man, step)
	var hit: = {}
	var l: = step.length()
	if l > 1e-05:
		var q: = PhysicsRayQueryParameters3D.create(from, 
			to + step / l * RADIUS * 0.6, Soldier.LAYER_WORLD)
		q.collide_with_areas = false
		hit = get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		var fy: = _ground_here()
		if to.y > fy + 0.1:
			return false
		return _contact(Vector3(to.x, fy + 0.1, to.z), Vector3.UP, null)
	return _contact(hit.position, hit.normal, hit.get("collider"))




func _man_in_way(from: Vector3, to: Vector3) -> Soldier:
	if _game == null or not _game.has_method("near"):
		return null
	var ab: = to - from
	var l2: = maxf(ab.length_squared(), 1e-06)
	for s: Soldier in _game.near(to, 2.0):
		if s.dead or s.stowed():
			continue
		var base: = s.global_position
		var h: = 0.5 if s.downed else 1.8
		var c: = Vector3(base.x, clampf(to.y, base.y, base.y + h), base.z)
		var t: = clampf((c - from).dot(ab) / l2, 0.0, 1.0)
		var p: = from + ab * t
		if Vector2(p.x - base.x, p.z - base.z).length() < 0.42\
		and p.y > base.y - 0.1 and p.y < base.y + h + 0.1:
			return s
	return null




func _strike_man(s: Soldier, step: Vector3) -> bool:
	var at: = global_position + step * 0.5
	var n: = Vector3(global_position.x - s.global_position.x, 0.35, 
		global_position.z - s.global_position.z)
	n = n.normalized() if n.length_squared() > 0.0001 else Vector3.UP
	bounces += 1
	strike_note = "tumbled into a man"
	if _crash_armed and _t_fuse != Fuse.DUD:
		_tumble_detonate(at, n)
		return true
	var speed: = _vel.length()
	if not harmless:
		s.take_damage(_crng.randf_range(DUD_HIT.x, DUD_HIT.y)
			* clampf(speed / 18.0, 0.3, 1.2), operator if is_instance_valid(operator) else null)
	_bounce_fx(at, n, speed, Knock.FLESH)
	NetVehicles.drone_bounced(_game, self, at, n, speed, Knock.FLESH)
	_vel = n * speed * 0.25
	_t_w += _kick(speed)
	global_position = at + n * 0.3
	if bounces >= TUMBLE_BOUNCES:
		_tumble_rest()
		return true
	return false




func _contact(at: Vector3, n: Vector3, collider) -> bool:
	bounces += 1
	var speed: = _vel.length()
	var into: = minf(_vel.dot(n), 0.0)
	var metal: bool = collider is Vehicle
	var ground: = n.y > 0.65 and not metal
	var kind: int = Knock.METAL if metal else (Knock.GROUND if ground else Knock.HARD)
	_bounce_fx(at, n, speed, kind)
	NetVehicles.drone_bounced(_game, self, at, n, speed, kind)
	var goes: = _crash_armed and _t_fuse != Fuse.DUD and (_t_fuse == Fuse.FIRST
		or (_t_fuse == Fuse.SECOND and bounces >= 2)
		or (_t_fuse == Fuse.THIRD and bounces >= 3) or metal)
	if goes:
		_tumble_detonate(at, n)
		return true
	if bounces >= TUMBLE_BOUNCES:
		global_position = at + n * 0.1
		_tumble_rest()
		return true
	_vel -= n * into * (1.0 + _t_bounce)
	var tang: = _vel - n * _vel.dot(n)
	_vel -= tang * _t_grip * 0.45
	_t_w += _kick(speed)
	_t_veer *= 0.5
	global_position = at + n * 0.14
	if ground and absf(into) < SKID_SPEED:
		_t_skid = true
		_t_fx_t = 0.0
	return false


func _kick(speed: float) -> Vector3:
	return Vector3(_crng.randf_range(-1.0, 1.0), _crng.randf_range(-1.0, 1.0), 
		_crng.randf_range(-1.0, 1.0)) * clampf(speed, 2.0, 25.0) * 0.7




func _skid(delta: float, k: float) -> void :
	var flat: = Vector3(_vel.x, 0.0, _vel.z)
	var sp: = flat.length()
	var dir: = flat / sp if sp > 0.0001 else Vector3.ZERO
	sp = maxf(sp - 9.81 * (0.3 + _t_grip) * delta, 0.0)
	_vel = dir * sp
	var step: = _vel * delta
	if step.length_squared() > 1e-06:
		var man: = _man_in_way(global_position, global_position + step)
		if man != null and _strike_man(man, step):
			return
		var q: = PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.05, 
			global_position + Vector3.UP * 0.05 + step + dir * RADIUS * 0.6, 
			Soldier.LAYER_WORLD)
		q.collide_with_areas = false
		var hit: = get_world_3d().direct_space_state.intersect_ray(q)
		if not hit.is_empty() and (hit.normal as Vector3).y < 0.65:
			if _contact(hit.position, hit.normal, hit.get("collider")):
				return
			step = _vel * delta
	global_position += step
	var fy: = _ground_here()
	if fy < global_position.y - 0.5:

		_t_skid = false
		return
	global_position.y = fy + 0.09
	_t_w.x = move_toward(_t_w.x, 0.0, 30.0 * delta)
	_t_w.z = move_toward(_t_w.z, 0.0, 30.0 * delta)
	_t_w.y = move_toward(_t_w.y, 0.0, 6.0 * delta)
	_tumble_spin(delta, k)
	_t_fx_t -= delta
	if _t_fx_t <= 0.0 and sp > 1.0:
		_t_fx_t = SKID_FX_EVERY
		_bounce_fx(global_position, Vector3.UP, sp, Knock.SKID)
		NetVehicles.drone_bounced(_game, self, global_position, Vector3.UP, sp, Knock.SKID)
	_tumble_sound(delta)
	if sp <= 0.6:
		_tumble_rest()



func _tumble_rest() -> void :
	if _crash_armed and _t_fuse != Fuse.DUD:
		_tumble_detonate(global_position, Vector3.UP)
	else:
		_tumble_smash()


func _tumble_detonate(at: Vector3, n: Vector3) -> void :
	tumble_end = "blew"
	var src: Node = operator if is_instance_valid(operator) else null
	var c: = at + n * 0.2
	if _game != null:
		_game.on_explosion(c, team, n, 0.72, ExplosionFX.Kind.GRENADE, 0.0, 
			false, false, -1, true)
		if not harmless:
			_game.apply_blast(c, team, src, LETHAL * TUMBLE_BURST, BLAST * TUMBLE_BURST, 
				MAX_DAMAGE * 0.65, Vehicle.DRONE_ARMOUR)
	_tumble_finish()



func _tumble_smash() -> void :
	tumble_end = "dud"
	_bounce_fx(global_position, Vector3.UP, 9.0, Knock.SMASH)
	NetVehicles.drone_bounced(_game, self, global_position, Vector3.UP, 9.0, Knock.SMASH)
	_tumble_finish()


func _tumble_finish() -> void :
	_crash = false
	falling.erase(self)
	_end()




func _tumble_spin(delta: float, k: float) -> void :
	var w: = _t_w if _t_skid else _t_w * (0.45 + 0.55 * (1.0 - k))
	var b: = global_transform.basis * Basis.from_euler(w * delta)
	if _t_skid:
		var up: = b.y
		var want: = Vector3.UP if up.y >= 0.0 else Vector3.DOWN
		var axis: = up.cross(want)
		var ang: = up.angle_to(want)
		if axis.length_squared() > 1e-06 and ang > 0.001:
			b = Basis(axis.normalized(), minf(ang, 9.0 * delta)) * b
	global_transform.basis = b.orthonormalized()
	for i in _props.size():
		var sgn: = 1.0 if (i % 2) == 0 else -1.0
		_props[i].rotate_y(sgn * delta * (18.0 + 70.0 * clampf(_t_thrust, 0.0, 1.2)))
	if _light != null and is_instance_valid(_light):
		if crash_cause == Cause.SHOT:

			_light.light_energy = 1.4 + 1.2 * absf(sin(_crash_t * 23.0 + _t_phase))\
			* (0.6 + 0.4 * sin(_crash_t * 7.0))
		else:

			_light.visible = _t_cut <= 0.0 and k > 0.02\
			and fmod(_crash_t * (5.0 + _t_whine_hz), 1.0) > 0.3




func _tumble_trail(step: Vector3) -> void :
	if not _t_trail or _game == null or _t_skid:
		return
	var l: = step.length()
	_since_puff += l
	while _since_puff >= TUMBLE_SMOKE_STEP:
		_since_puff -= TUMBLE_SMOKE_STEP


		_game.spawn_trail_puff(global_position - step
			* clampf(_since_puff / maxf(l, 0.001), 0.0, 1.0), 0.85, 
			Color(0.09, 0.085, 0.08, 0.0), 0.5)





func _tumble_sound(delta: float) -> void :
	if _snd == null or not is_instance_valid(_snd):
		return
	_t_whine += delta * _t_whine_hz
	var spin: = clampf(_t_w.length() / 16.0, 0.0, 1.0)
	var pitch: = 0.66 + 0.7 * clampf(_t_thrust, 0.0, 1.3)\
	+ 0.24 * spin * sin(_t_whine * TAU) + 0.55 * _t_rev
	var db: = MOTOR_DB + 14.0 + 5.0 * _t_rev
	if _t_cut > 0.0:
		pitch *= 0.55
		db -= 22.0
	if _t_skid:
		pitch *= 0.8
		db -= 4.0
	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam != null:
		var to: = global_position - cam.global_position
		var dist: = to.length()
		if dist > 0.5:
			var vr: = _vel.dot(to / dist)
			pitch *= clampf(343.0 / (343.0 + vr * DOPPLER_GAIN), 0.55, 1.8)
	_snd.max_db = TUMBLE_MAX_DB
	_snd.pitch_scale = clampf(lerpf(_snd.pitch_scale, pitch, 
		clampf(delta * 22.0, 0.0, 1.0)), 0.25, 2.6)
	_snd.volume_db = lerpf(_snd.volume_db, db, clampf(delta * 16.0, 0.0, 1.0))




func _tumble_hit_fx() -> void :
	if crash_cause != Cause.SHOT or _game == null:
		return


	if _light != null and is_instance_valid(_light):
		_light.light_color = Color(1.0, 0.52, 0.18)
		_light.light_energy = 2.2
		_light.omni_range = 3.4
	var n: = - _t_hit_dir if _t_hit_dir.length_squared() > 0.1 else Vector3.UP
	_sparks(global_position, _t_hit_dir, n, 0.45)
	_game.spawn_trail_puff(global_position, 0.9)
	_clatter("ricochet", global_position, 1.3, -4.0)



func _bounce_fx(at: Vector3, n: Vector3, speed: float, kind: int) -> void :
	if _game == null:
		return
	var hard: = clampf(speed / 20.0, 0.15, 1.0)
	var inc: = _vel.normalized() if _vel.length_squared() > 0.01 else - n
	var pitch: = 0.85 + 0.35 * _crng.randf()
	match kind:
		Knock.GROUND:
			_game.spawn_dust(at, n, 3, 0.35 + 0.45 * hard)
			if speed > 9.0:
				_sparks(at, inc, n, 0.25 * hard)
			_clatter("impact_stone", at, pitch, -8.0 + 8.0 * hard)
		Knock.HARD:
			_sparks(at, inc, n, 0.3 + 0.5 * hard)
			_game.spawn_dust(at, n, 2, 0.3)
			_clatter("ricochet", at, pitch * 1.1, -6.0 + 6.0 * hard)
		Knock.METAL:
			_sparks(at, inc, n, 0.6 + 0.4 * hard)
			_clatter("ricochet", at, pitch * 1.35, -2.0)
		Knock.FLESH:
			_clatter("flesh", at, pitch, -2.0)
			_clatter("impact_stone", at, pitch * 0.8, -10.0)
		Knock.SKID:
			_sparks(at, inc, n, 0.14 + 0.12 * hard)
			_game.spawn_dust(at, inc, 1, 0.3)
			_clatter("bounce", at, 0.7 + 0.3 * _crng.randf(), -12.0)
		Knock.SMASH:
			_sparks(at, Vector3.DOWN, Vector3.UP, 0.5)
			_game.spawn_dust(at, Vector3.UP, 4, 0.7)
			_clatter("impact_stone", at, 0.75, 0.0)
			_clatter("ricochet", at, 0.8, -6.0)





func _sparks(at: Vector3, incoming: Vector3, n: Vector3, strength: float) -> void :
	var r = _game.get("_ricochets")
	if r != null and is_instance_valid(r):
		r.fire(at, incoming, n, strength, at.y - 0.3)


func _clatter(stem: String, at: Vector3, pitch: float, db: float) -> void :
	var a = _game.get("audio")
	if a != null and is_instance_valid(a):
		a.play(stem, at, pitch, db)





func net_tumble(seed_v: int, cause: int, hit_dir: Vector3, armed: bool) -> void :
	if _crash:
		return
	live = false
	_crash = true
	_crash_t = 0.0
	bounces = 0
	crash_seed = seed_v
	crash_cause = cause
	_crash_armed = armed
	_t_hit_dir = hit_dir
	_personality(seed_v, cause)
	_since_puff = 0.0
	falling.append(self)
	tumbles_started += 1
	if cause == Cause.JAM:
		jams_started += 1
	_tumble_hit_fx()




func net_knock(at: Vector3, n: Vector3, speed: float, kind: int) -> void :
	bounces += 1
	_bounce_fx(at, n, speed, kind)
	if kind == Knock.SKID:
		_t_skid = true
	elif kind != Knock.SMASH:
		_t_w += _kick(speed)







func _crash_fall(delta: float) -> void :
	_crash_t += delta
	var k: = clampf(1.0 - _crash_t / CRASH_FADE, 0.0, 1.0)
	var lift: = 9.81 * CRASH_LIFT * k * (0.7 + 0.6 * sin(_crash_t * 9.0 + _jitter))
	_vel += Vector3.DOWN * (9.81 - lift) * delta
	_vel += Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))\
	* CRASH_WANDER * delta
	_vel *= 1.0 - clampf(0.3 * delta, 0.0, 1.0)
	var step: = _vel * delta
	var floor_y: = _ground_here()
	var hit: = {}
	if step.length_squared() > 1e-06:
		var q: = PhysicsRayQueryParameters3D.create(global_position, 
			global_position + step + step.normalized() * RADIUS, 
			Soldier.LAYER_WORLD)
		q.collide_with_areas = false
		hit = get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty() or global_position.y + step.y <= floor_y + 0.1\
	or _crash_t > CRASH_MAX:
		if not hit.is_empty():
			global_position = hit.position + hit.normal * 0.2
		else:
			global_position.y = maxf(global_position.y + step.y, floor_y + 0.1)
		_crash_down()
		return
	global_position += step

	var spin: = _wreck_spin * (0.25 + 0.75 * (1.0 - k))
	rotate_object_local(Vector3.RIGHT, spin.x * delta)
	rotate_object_local(Vector3.UP, spin.y * delta)
	rotate_object_local(Vector3.FORWARD, spin.z * delta)
	for i in _props.size():
		var s: = 1.0 if (i % 2) == 0 else -1.0
		_props[i].rotate_y(s * delta * (30.0 + 50.0 * k))
	if _snd != null:

		_snd.pitch_scale = lerpf(_snd.pitch_scale, 
			0.7 + 0.5 * k + 0.25 * sin(_crash_t * 17.0), clampf(delta * 8.0, 0.0, 1.0))
		_snd.volume_db = lerpf(_snd.volume_db, MOTOR_DB + 6.0 * k, 
			clampf(delta * 4.0, 0.0, 1.0))




func _crash_down() -> void :
	_crash = false
	if _game != null:
		if _crash_armed:
			_game.on_explosion(global_position, team, Vector3.UP, 0.72, 
				ExplosionFX.Kind.GRENADE, 0.0, false, false, -1, true)
			if not harmless:
				_game.apply_blast(global_position, team, null, 
					LETHAL * 0.7, BLAST * 0.7, MAX_DAMAGE * 0.6, Vehicle.DRONE_ARMOUR)
		else:
			_game.spawn_dust(global_position, Vector3.UP, 3, 0.7)
	_end()









func _break_up() -> void :
	_wreck = true
	_wreck_t = 0.0
	_since_puff = 0.0



	_vel = _vel * 0.34 + Vector3(randf_range(-2.0, 2.0), 
		randf_range(0.6, 2.4), randf_range(-2.0, 2.0))
	_wreck_spin = Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), 
		randf_range(-1.0, 1.0)).normalized() * WRECK_SPIN


	if _snd != null and is_instance_valid(_snd):
		_snd.stop()
	if _light != null and is_instance_valid(_light):
		_light.visible = false


	_wreck_reported = true
	finished.emit(self)





func _fall(delta: float) -> void :
	_wreck_t += delta
	_vel += Vector3.DOWN * 9.81 * delta
	_vel *= 1.0 - clampf(WRECK_DRAG * delta, 0.0, 1.0)
	var step: = _vel * delta
	var to: = global_position + step
	if _game != null:
		_since_puff += step.length()
		while _since_puff >= WRECK_SMOKE_STEP:
			_since_puff -= WRECK_SMOKE_STEP
			_game.spawn_trail_puff(global_position.lerp(to, 
				1.0 - _since_puff / maxf(step.length(), 0.001)))
	global_position = to
	rotate_object_local(Vector3.RIGHT, _wreck_spin.x * delta)
	rotate_object_local(Vector3.UP, _wreck_spin.y * delta)
	rotate_object_local(Vector3.FORWARD, _wreck_spin.z * delta)



	if global_position.y <= _ground_here() + 0.12 or _wreck_t > WRECK_MAX:
		if _game != null:
			_game.spawn_dust(global_position, Vector3.UP, 3, 0.7)
		_wreck = false
		_end()


func _end() -> void :
	falling.erase(self)
	if _snd != null and is_instance_valid(_snd):
		_snd.stop()


	if not _wreck_reported:
		finished.emit(self)
	queue_free()





func _net_tick(delta: float) -> void :
	if delta <= 0.0:
		return
	var here: = global_position
	var first: = _net_last == Vector3.INF
	var vel: = Vector3.ZERO if first else (here - _net_last) / delta
	_net_last = here


	if net_ease_on and not first:
		if _net_vs == Vector3.INF:
			_net_vs = vel
			_net_vel = vel
		else:
			_net_vs = _net_vs.lerp(vel, 1.0 - exp( - delta / NET_EASE_S))
		vel = _net_vs
	var acc: = (vel - _net_vel) / delta
	_net_vel = vel

	if net_ease_on and not first:
		_net_as = acc if _net_as == Vector3.INF else _net_as.lerp(acc, 1.0 - exp( - delta / NET_EASE_S))
		acc = _net_as
	_life += delta
	if _crash:


		_vel = vel
		_crash_t += delta
		var k: = _tumble_motors(delta)
		_tumble_spin(delta, k)
		_tumble_trail(vel * delta)
		_tumble_sound(delta)
		return
	_fly_attitude(acc, delta)
	_run_motors(delta)










func _fly_attitude(acc: Vector3, delta: float) -> void :
	var thrust: = acc + Vector3.UP * 9.81
	var up: = thrust.normalized() if thrust.length_squared() > 0.01 else Vector3.UP

	var tilt: = acos(clampf(up.dot(Vector3.UP), -1.0, 1.0))
	if tilt > MAX_TILT:
		var axis: = Vector3.UP.cross(up)
		if axis.length_squared() > 1e-06:
			up = Vector3.UP.rotated(axis.normalized(), MAX_TILT)



	var track: = Vector3(_vel.x, 0.0, _vel.z)
	if track.length_squared() > 0.6:
		_yaw = lerp_angle(_yaw, atan2(track.x, track.z), clampf(YAW_RATE * delta, 0.0, 1.0))


	_jitter += delta * 27.0
	var shake: = (0.5 + _vel.length() / DIVE_SPEED) * 0.028
	var fwd: = Vector3(sin(_yaw), 0.0, cos(_yaw))
	var right: = up.cross(fwd)
	if right.length_squared() < 1e-05:
		right = Vector3.RIGHT
	right = right.normalized()
	var back: = right.cross(up).normalized()
	var b: = Basis(right, up, back)
	b = b.rotated(right, sin(_jitter) * shake)
	b = b.rotated(back, cos(_jitter * 1.37) * shake)
	global_transform.basis = b.orthonormalized()


func _run_motors(delta: float) -> void :
	var throttle: = clampf(_vel.length() / DIVE_SPEED, 0.0, 1.0)
	for i in _props.size():


		var s: = 1.0 if (i % 2) == 0 else -1.0
		_props[i].rotate_y(s * delta * (42.0 + throttle * 46.0))
	if _snd != null:


		var want_pitch: = 0.8 + throttle * 0.62
		var want_db: = MOTOR_DB
		var rate: = clampf(delta * 6.0, 0.0, 1.0)






		if state == State.DIVE:
			var eta: = _target_distance() / maxf(_vel.length(), 1.0)
			if eta < TERMINAL:
				var k: = 1.0 - clampf(eta / TERMINAL, 0.0, 1.0)
				want_pitch += TERMINAL_PITCH * k
				want_db += TERMINAL_DB * k
				rate = clampf(delta * (6.0 + 14.0 * k), 0.0, 1.0)
		_snd.pitch_scale = lerpf(_snd.pitch_scale, want_pitch, rate)
		_snd.volume_db = lerpf(_snd.volume_db, want_db, rate)
	if _light != null:
		_light.light_energy = 0.9 + 0.5 * sin(_life * 9.0)
