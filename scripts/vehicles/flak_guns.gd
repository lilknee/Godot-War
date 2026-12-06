class_name FlakGuns
extends AirDefence
















































const LAY_TOL_GUN: = deg_to_rad(2.2)

const RECOIL_M: = 0.085
const RECOIL_HOLD: = 0.01
const RECOIL_T: = 0.072

const BUCK: = deg_to_rad(0.45)
const SHIVER: = deg_to_rad(0.18)

const KICK: = Vector2(0.0075, 0.0045)

const RPM_SPREAD: = 0.022

const JOLT: = 0.045

const WALK_IN: = 0.7

const SMOKE_EVERY: = 3
const HEAT_PER: = 0.045
const HEAT_COOL: = 0.11
const HEAT_SMOKE: = 0.55

const CASE_LIFE: = 0.85

const NEAR: = 90.0
const FAR: = 190.0


static var debug: = UserArgs.args.has("--flakdebug")


















static var air_fix: bool = not UserArgs.args.has("--oldflakair")

var _burst_air: = false

var _air_v: = Vector3.INF
var _air_id: = 0
var _air_t: = -1000000000.0









static var ground_on: bool = not UserArgs.args.has("--noflakground")
const GROUND_REACH: = 120.0
const GROUND_LOOK: = 0.5
const GROUND_LOCK: = 0.35
const GROUND_KEEP: = 0.25
const GROUND_BURST: = Vector2i(4, 7)


var ground_t = null
var _glock: = 0.0
var _ground_look: = 0.0
var _burst_ground: = false
var ground_bursts: = 0


const AIR_LOOK: = 0.3
var _air_seen_t: = -1000000000.0
var _air_seen = null










const FLAK_INTERCEPT: = preload("res://scripts/weapons/flak_intercept.gd")

var _prey_v: = Vector3.INF
var _prey_a: = Vector3.ZERO
var _prey_t: = 0.0

var prey_takes: = 0
var prey_bursts: = 0
var prey_kills: = 0


var prey_best_off: = INF
var prey_max_lock: = 0.0
var prey_window: = 0.0

var prey_seen: = 0.0


var prey_took: = 0



const GROUND_SEED: = 2



const LINK_SEED: = 4


const STRIKE_SEED: = 8


var _burst_strike: = false

var max_rounds: = 640

var last_rate: = 0.0
var bursts: = 0
var rounds_fired: = 0

var lead: = Vector3.INF

var _guns: Array[Node3D] = []
var _barrels: Array[Node3D] = []
var _barrel_rest: Array[Vector3] = []
var _muzzles: Array[Node3D] = []
var _cases: Array[GPUParticles3D] = []
var _ball: Node3D = null
var _trk: = 0.0
var _gun_cd: = PackedFloat32Array([0.0, 0.0])
var _gun_left: = PackedInt32Array([0, 0])
var _rpm: = PackedFloat32Array([550.0, 550.0])
var _since: = PackedFloat32Array([9.0, 9.0])
var _heat: = PackedFloat32Array([0.0, 0.0])
var _shiver: = 0.0
var _burst_err: = Vector3.ZERO
var _brng: = RandomNumberGenerator.new()
var _rng: = RandomNumberGenerator.new()
var _shells: FlakShells = null
var _case_off: = 0.0
var _smoke_n: = 0
var _cosmetic_rounds: = 0
var _was_on: = false
var _burst_t0: = 0.0
var _burst_n0: = 0
var _burst_size: = 1


func setup(v: Vehicle, g: Node, model: Node3D) -> void :
	veh = v
	game = g


	if ShellAirburst.shot_on:
		ShellAirburst.warm(g)
	spec = SamHull.spec_of(Game.faction_of(v.team))
	rounds = int(spec.get("rounds", 640))
	max_rounds = maxi(rounds, 1)
	_turret = v._turret
	if _turret == null and model != null:
		_turret = model.find_child("Turret", true, false) as Node3D
	if _turret == null:
		push_warning("%s has no Turret -- re-run %s" % [v.name, spec.get("bake", "")])
		return
	for side in ["L", "R"]:
		var gun: = _turret.get_node_or_null("Gun" + side) as Node3D
		var barrel: = gun.get_node_or_null("Barrel" + side) as Node3D if gun != null else null
		var mz: = barrel.get_node_or_null("Muzzle" + side) as Node3D if barrel != null else null
		if gun == null or barrel == null or mz == null:
			push_warning("%s: no Gun%s/Barrel%s/Muzzle%s -- re-run %s" % [v.name, side, side, side, 
				spec.get("bake", "")])
			continue
		_guns.append(gun)
		_barrels.append(barrel)
		_barrel_rest.append(barrel.position)
		_muzzles.append(mz)
		_cases.append(_make_cases(_turret.get_node_or_null("Eject" + side) as Node3D, 
			1.0 if side == "L" else -1.0))
	_elev = _guns[0] if not _guns.is_empty() else null
	_radar = _turret.get_node_or_null("Radar") as Node3D
	_ball = _turret.get_node_or_null("Tracker") as Node3D


	_tracker = Marker3D.new()
	_tracker.name = "TrackerEye"
	_tracker.position = Vector3(0.0, 1.45, -0.6)
	_turret.add_child(_tracker)
	var r0: = float(spec.get("rpm", 550.0))
	_rpm[0] = r0 * (1.0 + RPM_SPREAD * 0.5)
	_rpm[1] = r0 * (1.0 - RPM_SPREAD * 0.5)
	_rng.randomize()
	_shells = FlakShells.of(g)
	_apply()




func _make_cases(at: Node3D, side: float) -> GPUParticles3D:
	var p: = GPUParticles3D.new()
	p.name = "Cases"
	p.amount = 14
	p.lifetime = CASE_LIFE
	p.randomness = 0.35
	p.explosiveness = 0.0
	p.local_coords = false
	p.emitting = false
	p.visibility_aabb = AABB(Vector3(-4.0, -4.0, -4.0), Vector3(8.0, 8.0, 8.0))
	var pm: = ParticleProcessMaterial.new()

	pm.direction = Vector3(0.82 * side, -0.35, 0.25)
	pm.spread = 22.0
	pm.initial_velocity_min = 1.6
	pm.initial_velocity_max = 3.2
	pm.gravity = Vector3(0.0, -9.8, 0.0)
	pm.angular_velocity_min = -720.0
	pm.angular_velocity_max = 720.0
	pm.scale_min = 0.85
	pm.scale_max = 1.1
	p.process_material = pm
	var brass: = StandardMaterial3D.new()
	brass.albedo_color = Color(0.7, 0.5, 0.2)
	brass.roughness = 0.4
	brass.metallic = 0.7
	var case: = CylinderMesh.new()
	case.top_radius = 0.018
	case.bottom_radius = 0.021
	case.height = 0.22
	case.radial_segments = 6
	case.rings = 1
	case.material = brass
	p.draw_pass_1 = case
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if at != null:
		at.add_child(p)
	else:
		_turret.add_child(p)
	return p



func _pivot_world() -> Vector3:
	if _guns.size() >= 2:
		return (_guns[0].global_position + _guns[1].global_position) * 0.5
	return super._pivot_world()





func tick(delta: float) -> void :
	_prey_t -= delta
	if _prey_t <= 0.0:
		_prey_t = FLAK_INTERCEPT.LOOK
		_look_prey()
	super.tick(delta)
	if FLAK_INTERCEPT.is_prey(target):
		lock_k = clampf(_lock_t / FLAK_INTERCEPT.lock_for(target), 0.0, 1.0)

	if target != null and ground_t != null:
		ground_t = null
		_glock = 0.0
		if _burst_ground and _salvo_left > 0:
			_cease()






func _look_prey() -> void :
	if not FLAK_INTERCEPT.on or not enabled or _turret == null or veh == null or veh.dead\
	or state == State.REARM or (rounds <= 0 and _salvo_left <= 0):
		return
	if target != null and target == veh.attack_hull:
		return
	var cur: = FLAK_INTERCEPT.is_prey(target)
	if cur and not (FLAK_INTERCEPT.alive(target) and FLAK_INTERCEPT.still(self, target)):
		_drop_prey("gone, past, or too quick to follow")
		cur = false



	if cur and FLAK_INTERCEPT.strike_on and FLAK_INTERCEPT.what(target) == FLAK_INTERCEPT.What.GRAD\
	and _salvo_left <= 0 and FLAK_INTERCEPT.strike_slack(self, target) < 0.0:
		var alt = FLAK_INTERCEPT.pick(self, true, target)
		if alt != null and int(FLAK_INTERCEPT.RANK[FLAK_INTERCEPT.what(alt)]) >= int(FLAK_INTERCEPT.RANK[FLAK_INTERCEPT.What.GRAD]):
			if debug:
				print("[flak] %s leaves its grad, gone before the guns can reach it, for one they can" % veh.name)
			_take(alt)
			return


	if cur and FLAK_INTERCEPT.air_first_on and not FLAK_INTERCEPT.urgent(target, veh.global_position)\
	and _air_in_sight() != null:
		_drop_prey("an aircraft in reach comes first")
		super._pick()
		return
	var p = FLAK_INTERCEPT.pick(self)
	if p == null or p == target:
		return
	if cur:



		if FLAK_INTERCEPT.share_on and FLAK_INTERCEPT.held_by_other(self, target)\
		and not FLAK_INTERCEPT.held_by_other(self, p)\
		and int(FLAK_INTERCEPT.RANK[FLAK_INTERCEPT.what(p)]) >= int(FLAK_INTERCEPT.RANK[FLAK_INTERCEPT.what(target)]):
			if debug:
				print("[flak] %s gives its %s to the Gepard on it first" % [veh.name, 
					FLAK_INTERCEPT.WHAT_NAME[FLAK_INTERCEPT.what(target)]])
			_take(p)
			return
		if int(FLAK_INTERCEPT.RANK[FLAK_INTERCEPT.what(p)]) <= int(FLAK_INTERCEPT.RANK[FLAK_INTERCEPT.what(target)]):
			return
	elif target != null and AirTarget.alive(target) and not FLAK_INTERCEPT.urgent(p, veh.global_position):
		return
	elif target == null and FLAK_INTERCEPT.air_first_on and not FLAK_INTERCEPT.urgent(p, veh.global_position)\
	and _air_in_sight() != null:

		return
	_take(p)



func _drop_prey(why: String) -> void :
	if debug:
		print("[flak] %s drops its %s (%s): nearest laid %.1f deg, lock %.2f s, %.2f s tracked" % [veh.name, 
			FLAK_INTERCEPT.WHAT_NAME[FLAK_INTERCEPT.what(target)] if FLAK_INTERCEPT.is_prey(target) else "?", why, 
			rad_to_deg(prey_best_off) if prey_best_off < 100.0 else -1.0, prey_max_lock, prey_window])
	if _salvo_left > 0:
		_cease()
	target = null
	_lock_t = 0.0



func clock() -> float:
	return _clock



func _take(t) -> void :
	if _salvo_left > 0:
		_cease()
	if debug and FLAK_INTERCEPT.is_prey(target):
		print("[flak] %s leaves its %s for another: nearest laid %.1f deg, lock %.2f s, %.2f s tracked" % [veh.name, 
			FLAK_INTERCEPT.WHAT_NAME[FLAK_INTERCEPT.what(target)], rad_to_deg(prey_best_off) if prey_best_off < 100.0
			else -1.0, prey_max_lock, prey_window])
	target = t
	_lock_t = 0.0
	_prey_v = Vector3.INF
	_prey_a = Vector3.ZERO
	prey_takes += 1
	prey_took = Engine.get_physics_frames()
	prey_best_off = INF
	prey_max_lock = 0.0
	prey_window = 0.0
	prey_seen = _clock
	if debug:
		print("[flak] %s takes a %s %.0f m off" % [veh.name, FLAK_INTERCEPT.WHAT_NAME[FLAK_INTERCEPT.what(t)], 
			veh.global_position.distance_to(FLAK_INTERCEPT.centre(t))])




func _pick() -> void :
	if FLAK_INTERCEPT.is_prey(target):
		if enabled and state == State.SEARCH and (rounds > 0 or _salvo_left > 0) and _valid(target)\
		and FLAK_INTERCEPT.still(self, target):

			if not (FLAK_INTERCEPT.air_first_on and not FLAK_INTERCEPT.urgent(target, veh.global_position)
					and _air_in_sight() != null):
				return
			_drop_prey("an aircraft in reach comes first")
		else:
			_drop_prey("gone" if not _valid(target) else "past, unseen, or too quick to follow")
	super._pick()




func _air_in_sight():
	if _clock - _air_seen_t < AIR_LOOK:
		return _air_seen if AirTarget.alive(_air_seen) else null
	_air_seen_t = _clock
	_air_seen = null
	if _tracker == null or veh == null or not enabled:
		return null
	var eye: = _tracker.global_position
	var near: Array = []
	for v in AirTarget.all(game, veh.team):
		if _in_envelope(v):
			near.append([veh.global_position.distance_squared_to(v.global_position), v])
	near.sort_custom( func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	for k in mini(near.size(), 3):
		if veh._sees_air(eye, near[k][1]):
			_air_seen = near[k][1]
			break
	return _air_seen



func _valid(v) -> bool:
	return AirTarget.hostile(v, veh.team) or FLAK_INTERCEPT.hostile(v, veh.team)



func _aim_of(t) -> Vector3:
	return FLAK_INTERCEPT.centre(t) if FLAK_INTERCEPT.is_prey(t) else t.air_centre()





func _measure_prey(tv: Vector3, delta: float) -> Vector3:
	if _prey_v != Vector3.INF and delta > 0.0:
		_prey_a = _prey_a.lerp((tv - _prey_v) / delta, FLAK_INTERCEPT.TRACK_K)
	_prey_v = tv
	return _prey_a




func _track(delta: float) -> void :
	_idle_t = 0.0
	var pivot: = _pivot_world()
	var prey: = FLAK_INTERCEPT.is_prey(target)
	var aim: Vector3 = FLAK_INTERCEPT.centre(target) if prey else target.air_centre()
	var tv: Vector3 = FLAK_INTERCEPT.velocity(target) if prey else AirTarget.velocity(target)

	if not prey and air_fix:
		tv = _radar_velocity(tv, delta)


	var ta: = _measure_prey(tv, delta) if prey else Vector3.ZERO
	var need: float = FLAK_INTERCEPT.lock_for(target) if prey else float(spec["lock"])

	if prey and FLAK_INTERCEPT.linked(self):
		need *= FLAK_INTERCEPT.LINK_LOCK_K
	var v0: = float(spec.get("v0", 340.0))
	var k: = float(spec.get("drag", 0.2))

	var tof: = FlakShells.flight_time(pivot.distance_to(aim), v0, k)
	var at: = aim
	for _i in 3:
		if tof == INF:
			break
		at = aim + tv * tof + ta * (0.5 * tof * tof)
		tof = FlakShells.flight_time(pivot.distance_to(at), v0, k)
	if tof == INF:
		tof = pivot.distance_to(aim) / v0
	lead = at + Vector3.UP * FlakShells.drop_in(tof, k)
	var to: = lead - pivot
	var hull_yaw: = _hull_yaw()
	var want_yaw: = wrapf(atan2( - to.x, - to.z) - hull_yaw, - PI, PI)
	var flat: = Vector2(to.x, to.z).length()
	var want_pitch: = clampf(atan2(to.y, flat), float(spec["elev_min"]), float(spec["elev_max"]))
	_yaw = wrapf(_yaw + clampf(wrapf(want_yaw - _yaw, - PI, PI), 
		- float(spec["traverse"]) * delta, float(spec["traverse"]) * delta), - PI, PI)
	_pitch = move_toward(_pitch, want_pitch, float(spec["elev_rate"]) * delta)

	var bt: Vector3 = aim - (_ball.global_position if _ball != null else pivot)
	var want_trk: = clampf(atan2(bt.y, Vector2(bt.x, bt.z).length()), deg_to_rad(-8.0), deg_to_rad(85.0))
	_trk = move_toward(_trk, want_trk, float(spec.get("tracker_rate", 2.4)) * delta)
	var on: = absf(wrapf(want_yaw - _yaw, - PI, PI)) < LAY_TOL_GUN\
	and absf(want_pitch - _pitch) < LAY_TOL_GUN
	if prey:
		prey_best_off = minf(prey_best_off, maxf(absf(wrapf(want_yaw - _yaw, - PI, PI)), absf(want_pitch - _pitch)))
		prey_max_lock = maxf(prey_max_lock, _lock_t)
		prey_window += delta
	if on and _may_fire():
		var was: = _lock_t
		_lock_t += delta
		if was < need and _lock_t >= need:
			locks += 1
			if game != null and "audio" in game and game.audio != null:
				game.audio.play("ui_tick", _tracker.global_position, 1.6, -6.0)
	elif not on:

		_lock_t = maxf(0.0, _lock_t - delta * 1.5)
	if _lock_t >= need and _salvo_left <= 0 and _may_fire() and on:
		if prey:
			prey_bursts += 1
		_open_burst(pivot.distance_to(aim), tv.length())





func _radar_velocity(tv: Vector3, delta: float) -> Vector3:
	var id: int = (target as Object).get_instance_id()
	var lag: = float(spec.get("track_lag", 0.0))
	if id != _air_id or _air_v == Vector3.INF or lag <= 0.0 or _clock - _air_t > 0.3:
		_air_id = id
		_air_v = tv
	else:
		_air_v = _air_v.lerp(tv, clampf(delta / lag, 0.0, 1.0))
	_air_t = _clock
	return _air_v




func _open_burst(range_m: float, speed: float) -> void :
	var b: Vector2i = spec.get("burst", Vector2i(10, 15))
	var near_k: = clampf((FAR - range_m) / (FAR - NEAR), 0.0, 1.0)
	var slow_k: = clampf(1.0 - speed / 40.0, 0.0, 1.0)
	var n: = roundi(lerpf(float(b.x), float(b.y), clampf(0.55 * near_k + 0.45 * slow_k, 0.0, 1.0)))
	n += _rng.randi_range(-1, 1)
	var per: = mini(n, int(ceil(float(rounds) * 0.5)))
	if per <= 0:
		return
	var seed: = _rng.randi()


	var at_heli: bool = target is Vehicle and (target as Vehicle).heli != null
	seed = (seed & ~ 7) | (1 if at_heli and air_fix else 0)\
	| (LINK_SEED if FLAK_INTERCEPT.is_prey(target) and FLAK_INTERCEPT.linked(self) else 0)

	if FLAK_INTERCEPT.strike_on:
		seed = (seed & ~ STRIKE_SEED) | (STRIKE_SEED if FLAK_INTERCEPT.what(target) == FLAK_INTERCEPT.What.GRAD else 0)
	_start_burst(per, mini(per, rounds - per), seed, _rng.randf_range(0.004, 0.035))
	if at_heli:
		AirTarget.warn_guns(target, veh)
	if debug:
		var what: String = FLAK_INTERCEPT.WHAT_NAME[FLAK_INTERCEPT.what(target)] if FLAK_INTERCEPT.is_prey(target)\
		else "aircraft"
		print("[flak] %s at %v burst %d: %d+%d rounds at %.0f m, %s %.0f m/s, lead %.1f m ahead, guns %.1f deg up, %d left"
			%[veh.name, veh.global_position.round(), bursts, _gun_left[0], _gun_left[1], range_m, what, speed, 
			lead.distance_to(_aim_of(target)), rad_to_deg(_pitch), rounds])
	if Net.tells():
		NetFlak.burst(game, veh, _gun_left[0], _gun_left[1], seed, _gun_cd[1])




func _start_burst(n0: int, n1: int, seed: int, cd1: float) -> void :
	_brng.seed = seed


	_burst_ground = (seed & GROUND_SEED) != 0
	_gun_left[0] = maxi(n0, 0)
	_gun_left[1] = maxi(n1, 0)
	if _guns.size() < 2:
		_gun_left[0] += _gun_left[1]
		_gun_left[1] = 0
	_salvo_left = _gun_left[0] + _gun_left[1]
	_gun_cd[0] = 0.0
	_gun_cd[1] = cd1
	_burst_t0 = _clock
	_burst_n0 = rounds_fired
	_burst_size = _salvo_left




	_burst_air = air_fix and (seed & 1) == 1
	var e: = float(spec.get("air_err" if _burst_air else "aim_err", 0.0045))
	if target != null and not _burst_air:
		e *= 1.0 + 2.2 * AirTarget.evading(target)

	var link_k: float = FLAK_INTERCEPT.LINK_ERR_K if (seed & LINK_SEED) != 0 else 1.0



	_burst_strike = FLAK_INTERCEPT.strike_on and (seed & STRIKE_SEED) != 0
	e *= minf(FLAK_INTERCEPT.STRIKE_ERR_K, link_k) if _burst_strike else link_k
	_burst_err = Vector3(_brng.randfn(0.0, e), _brng.randfn(0.0, e), _brng.randfn(0.0, e))
	bursts += 1




func _tick_salvo(delta: float) -> void :
	_fire_tick(delta, false)


func _fire_tick(delta: float, cosmetic: bool) -> void :
	for g in _since.size():
		_since[g] += delta
		_heat[g] = maxf(0.0, _heat[g] - HEAT_COOL * delta)
	_shiver = maxf(0.0, _shiver - delta * 6.0)
	var firing: = false
	if _salvo_left > 0:

		var on_ground: bool = _burst_ground and target == null and _ground_ok(ground_t)
		if not cosmetic and (( not on_ground and (target == null or not _valid(target))) or rounds <= 0\
		or state != State.SEARCH or not enabled):
			_cease()
		else:
			for g in _guns.size():
				if _gun_left[g] <= 0:
					continue
				_gun_cd[g] -= delta
				while _gun_cd[g] <= 0.0 and _gun_left[g] > 0:
					var late: = - _gun_cd[g]
					_round(g, late, cosmetic)
					_gun_left[g] -= 1
					_gun_cd[g] += 60.0 / _rpm[g]
				firing = firing or _gun_left[g] > 0
			_salvo_left = _gun_left[0] + (_gun_left[1] if _gun_left.size() > 1 else 0)
			if _salvo_left <= 0:

				_next_ok = _clock + (FLAK_INTERCEPT.STRIKE_FOLLOW if _burst_strike else float(spec.get("follow_up", 0.7)))
				last_rate = float(rounds_fired - _burst_n0 - 2) / maxf(_clock - _burst_t0, 0.001) * 60.0
				if debug:
					print("[flak] %s burst %d done: %d rounds in %.3f s (%.0f a minute between the first and last)"
						%[veh.name, bursts, rounds_fired - _burst_n0, _clock - _burst_t0, last_rate])

	if firing:
		_case_off = 0.12
	else:
		_case_off -= delta
	var pour: = _case_off > 0.0 and FlakShells.drawn
	if pour != _was_on:
		_was_on = pour
		for c in _cases:
			if is_instance_valid(c):
				c.emitting = pour

	if game != null and game.has_method("spawn_barrel_smoke"):
		for g in _muzzles.size():
			if _heat[g] > HEAT_SMOKE and _rng.randf() < delta * 2.2:
				game.spawn_barrel_smoke(_muzzles[g].global_position, Vector3.UP, 0.9)



func _cease() -> void :
	_gun_left[0] = 0
	if _gun_left.size() > 1:
		_gun_left[1] = 0
	_salvo_left = 0
	_next_ok = _clock + (FLAK_INTERCEPT.STRIKE_CEASE if _burst_strike else float(spec.get("follow_up", 0.7)) * 0.5)
	if Net.tells():
		NetFlak.burst(game, veh, 0, 0, 0, 0.0)



func _round(g: int, late: float, cosmetic: bool) -> void :
	var mz: = _muzzles[g]
	var from: = mz.global_position
	var dir: = - _barrels[g].global_basis.z.normalized()
	var sp: = float(spec.get("air_spread" if _burst_air else "spread", 0.0032))


	var done: = float(rounds_fired - _burst_n0) / float(maxi(_burst_size, 1))
	var walk: = 1.0 - WALK_IN * clampf(done, 0.0, 1.0)
	dir = (dir + _burst_err * walk + Vector3(_brng.randfn(0.0, sp), _brng.randfn(0.0, sp), 
		_brng.randfn(0.0, sp))).normalized()
	var v0: = float(spec.get("v0", 340.0))
	var vel: = dir * v0
	if veh != null:
		vel += - veh.global_basis.z * veh._speed
	var sd_r: Vector2 = spec.get("sd", Vector2(1.0, 1.3))
	var sd: = _brng.randf_range(sd_r.x, sd_r.y)
	var harm: = float(spec.get("heli_hit" if _burst_air else "hit", 0.13))
	if _brng.randf() < float(spec.get("crit", 0.0)):
		harm *= SamMissile.CRIT_K
	if _shells != null:
		_shells.fire(from + vel * late, vel, veh.team, veh, harm, sd, float(spec.get("drag", 0.2)), 
			cosmetic, _burst_ground and not cosmetic, not _burst_ground)
	_since[g] = late
	_heat[g] = minf(1.0, _heat[g] + HEAT_PER)
	_shiver = 1.0
	rounds_fired += 1
	if cosmetic:
		_cosmetic_rounds += 1
	else:
		rounds = maxi(0, rounds - 1)
		fired += 1
		if NetFlak.stage:
			NetFlak.count_round(game)
	if game == null:
		return

	if game.has_method("gun_flash"):
		game.gun_flash(from, dir, 3.4, true, FlakShells.drawn)
	_smoke_n += 1
	if _smoke_n % SMOKE_EVERY == 0 and game.has_method("spawn_gun_smoke"):
		game.spawn_gun_smoke(from + dir * 0.3, dir, 2, 1.25, 11.0)

	veh.ride_kick(KICK.x, KICK.y * (1.0 if g == 0 else -1.0) * 0.5)
	if game.has_method("kick_camera"):
		game.kick_camera(from, JOLT)

	if game.has_method("on_sound"):
		var ng = game.get("net_game") if Net.tells() else null
		if ng != null:
			ng.mute += 1
		game.on_sound(null, from, Game.Sfx.CANNON)
		if ng != null:
			ng.mute -= 1



func _stow(delta: float) -> void :

	if ground_on and _ground_step(delta):
		return
	super._stow(delta)
	if _idle_t >= STOW_T:
		_trk = move_toward(_trk, 0.0, float(spec.get("tracker_rate", 2.4)) * 0.4 * delta)






func _ground_step(delta: float) -> bool:
	if state != State.SEARCH or not enabled or veh == null or veh.dead or stage_hold or _tracker == null:
		ground_t = null
		return false
	_ground_look -= delta
	if _ground_look <= 0.0:
		_ground_look = GROUND_LOOK
		if not _ground_ok(ground_t) or not veh._can_see(_tracker.global_position, ground_t):
			ground_t = _ground_pick()
			_glock = 0.0
	if not _ground_ok(ground_t):
		ground_t = null
		_glock = 0.0
		return false
	_track_ground(delta)
	return true




func _ground_ok(s) -> bool:
	if s == null or not is_instance_valid(s) or not (s is Soldier) or veh == null:
		return false
	var m: Soldier = s
	if m.dead or m.downed or m.surrendered or m.team == veh.team or m.below:
		return false
	if rounds <= int(float(max_rounds) * GROUND_KEEP):
		return false
	var d: = veh.global_position.distance_to(m.global_position)
	return d <= GROUND_REACH * 1.1 and d >= float(spec.get("min_range", 9.0)) * 0.5




func _ground_pick():
	if game == null or not game.has_method("enemies_near") or rounds <= int(float(max_rounds) * GROUND_KEEP):
		return null
	var here: = veh.global_position
	var near: Array = []
	for s in game.enemies_near(veh.team, here, GROUND_REACH):
		if s == null or not is_instance_valid(s) or not (s is Soldier):
			continue
		var m: Soldier = s
		if m.dead or m.downed or m.surrendered or m.team == veh.team or m.below or m.hidden_from(here):
			continue
		var d: = here.distance_to(m.global_position)
		if d > GROUND_REACH or d < float(spec.get("min_range", 9.0)):
			continue
		near.append([d, m])
	near.sort_custom( func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var eye: = _tracker.global_position
	for k in mini(near.size(), 3):
		if veh._can_see(eye, near[k][1]):
			return near[k][1]
	return null




func _track_ground(delta: float) -> void :
	_idle_t = 0.0
	var m: Soldier = ground_t
	var pivot: = _pivot_world()

	var aim: Vector3 = m.global_position + Vector3.UP * 0.25
	var tv: Vector3 = m.velocity
	tv.y = 0.0
	var v0: = float(spec.get("v0", 340.0))
	var k: = float(spec.get("drag", 0.2))
	var tof: = FlakShells.flight_time(pivot.distance_to(aim), v0, k)
	if tof == INF:
		tof = pivot.distance_to(aim) / v0
	var at: = aim + tv * tof
	lead = at + Vector3.UP * FlakShells.drop_in(tof, k)
	var to: = lead - pivot
	var want_yaw: = wrapf(atan2( - to.x, - to.z) - _hull_yaw(), - PI, PI)
	var want_pitch: = clampf(atan2(to.y, Vector2(to.x, to.z).length()), float(spec["elev_min"]), 
		float(spec["elev_max"]))
	_yaw = wrapf(_yaw + clampf(wrapf(want_yaw - _yaw, - PI, PI), - float(spec["traverse"]) * delta, 
		float(spec["traverse"]) * delta), - PI, PI)
	_pitch = move_toward(_pitch, want_pitch, float(spec["elev_rate"]) * delta)
	var bt: Vector3 = aim - (_ball.global_position if _ball != null else pivot)
	var want_trk: = clampf(atan2(bt.y, Vector2(bt.x, bt.z).length()), deg_to_rad(-8.0), deg_to_rad(85.0))
	_trk = move_toward(_trk, want_trk, float(spec.get("tracker_rate", 2.4)) * delta)
	var tol: = LAY_TOL_GUN * 1.6
	var on: = absf(wrapf(want_yaw - _yaw, - PI, PI)) < tol and absf(want_pitch - _pitch) < tol
	if on:
		_glock += delta
	else:
		_glock = maxf(0.0, _glock - delta * 1.5)
	if on and _glock >= GROUND_LOCK and _salvo_left <= 0 and _clock >= _next_ok and rounds > 0:
		_open_ground_burst()



func _open_ground_burst() -> void :
	var n: = _rng.randi_range(GROUND_BURST.x, GROUND_BURST.y)
	var per: = mini(n, int(ceil(float(rounds) * 0.5)))
	if per <= 0:
		return
	var seed: = (_rng.randi() & ~ 7) | GROUND_SEED
	_start_burst(per, mini(per, rounds - per), seed, _rng.randf_range(0.004, 0.035))
	_burst_ground = true
	ground_bursts += 1
	if debug:
		print("[flak] %s at %v ground burst %d: %d+%d rounds at a man %.0f m off, %d left" % [veh.name, 
			veh.global_position.round(), ground_bursts, _gun_left[0], _gun_left[1], 
			veh.global_position.distance_to((ground_t as Node3D).global_position), rounds])
	if Net.tells():
		NetFlak.burst(game, veh, _gun_left[0], _gun_left[1], seed, _gun_cd[1])


func _apply() -> void :
	if _turret != null and veh != null and not veh.net_puppet:
		_turret.rotation.y = _yaw
		veh._turret_yaw = _yaw
	_pose_guns()
	if _radar != null:
		_radar.rotation.y = _radar_yaw




func _pose_guns() -> void :
	for g in _guns.size():
		var s: = _since[g]
		var r: = 1.0 - smoothstep(0.0, RECOIL_T, s - RECOIL_HOLD) if s < RECOIL_HOLD + RECOIL_T else 0.0
		var jit: = 0.0
		if _shiver > 0.0:
			jit = sin(_clock * 97.0 + float(g) * 1.7) * SHIVER * _shiver
		_guns[g].rotation.x = _pitch + BUCK * r * r + jit
		_barrels[g].position = _barrel_rest[g] + Vector3(0.0, 0.0, RECOIL_M * r)
	if _ball != null:
		_ball.rotation.x = _trk
	_net_back()






func net_pack(b: StreamPeerBuffer) -> void :
	b.put_half(_pitch)
	b.put_half(_radar_yaw)
	b.put_u8(clampi(int(ceil(float(rounds) * 15.0 / float(max_rounds))), 0, 15))
	b.put_u8(int(clampf(lock_k, 0.0, 1.0) * 255.0) if state == State.SEARCH else 0)


func net_apply(a: Dictionary, bd: Dictionary, tt: float) -> void :
	_pitch = lerpf(float(a[&"aelev"]), float(bd[&"aelev"]), tt)
	_radar_yaw = lerp_angle(float(a[&"aradar"]), float(bd[&"aradar"]), tt)
	rounds = int(round(float(int(bd[&"arounds"])) / 15.0 * float(max_rounds)))
	lock_k = float(bd[&"alock"])




func net_tick(delta: float) -> void :
	_clock += delta
	_spin_radar(delta)
	_trk = move_toward(_trk, _pitch, float(spec.get("tracker_rate", 2.4)) * delta)
	_fire_tick(delta, true)
	_pose_guns()
	if _radar != null:
		_radar.rotation.y = _radar_yaw




func net_burst(n0: int, n1: int, seed: int, cd1: float) -> void :
	if n0 <= 0 and n1 <= 0:
		_gun_left[0] = 0
		_gun_left[1] = 0
		_salvo_left = 0
		return
	_start_burst(n0, n1, seed, cd1)



func net_launched(_from: Vector3, _dir: Vector3) -> void :
	pass



func cosmetic_rounds() -> int:
	return _cosmetic_rounds
