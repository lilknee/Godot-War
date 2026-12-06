class_name HeavyArtilleryLauncher
extends GradLauncher











const HEAVY_ROUNDS: = 6
const HEAVY_MIN_RANGE: = 72.0

const HEAVY_MAX_RANGE: = 260.0


static func heavy_min_range() -> float:
	return RtsSettings.i().arty_min_range




static func heavy_max_range() -> float:
	if IndirectReach.gun > 0.0:
		return IndirectReach.gun
	return heavy_lay_max() * IndirectReach.k




static func heavy_lay_max() -> float:
	return maxf(RtsSettings.i().arty_max_range, heavy_min_range() + 1.0)
const HEAVY_SHEAF_MIN: = 48.0
const HEAVY_SHEAF_MAX: = 125.0
const HEAVY_AIM_ERROR: = 0.105
const HEAVY_SPREAD_ERROR: = 0.075
const ELEV_LOW: = deg_to_rad(72.0)
const ELEV_HIGH: = deg_to_rad(82.0)
const REST_ELEVATION: = deg_to_rad(2.0)

const DEPLOY_TIME: = 7.4
const RECOVER_TIME: = 13.0
const RELOAD_TIME: = 34.0
const REARM_TIME_HEAVY: = 58.0
const REARM_CRATES_HEAVY: = 10.0
const AUTO_CLUSTER: = 5
const AUTO_LOOK_HEAVY: = 7.0
const MUZZLE_PRESSURE_FX: = preload("res://scripts/fx/heavy_muzzle_pressure_fx.gd")





















enum Stance{PACKED, DEPLOYING, DEPLOYED, PACKING}




const HEAVY_TRAVERSE: = deg_to_rad(24.0)
const HEAVY_LAID: = deg_to_rad(1.5)


const REDEPLOY_NEAR: = 8.0

var _model: Node3D = null
var _model_rest: = Vector3.ZERO
var _yaw_node: Node3D = null
var _pitch_node: Node3D = null
var _heavy_muzzle: Marker3D = null
var _arms: Array[Node3D] = []
var _jacks: Array[MeshInstance3D] = []
var _feet: Array[MeshInstance3D] = []
var _fold_angles: PackedFloat32Array = PackedFloat32Array()

var _stance: int = Stance.PACKED

var _deploy_f: = 0.0

var _cur_heavy_yaw: = 0.0

var _redeploy_at: = Vector3.INF
var _recover_t: = 0.0
var _reload_left: = 0.0
var _want_heavy_yaw: = 0.0
var _want_heavy_elev: = ELEV_LOW
var _mission_bias: = Vector3.ZERO
var _auto_t: = 1.5
var _heavy_load_started: = false
var _recoil_t: = 0.0



var zero: = GunZeroing.new()
var _unit_keep: = false
var _round_on: = false





func fire_unit(u: Node3D) -> bool:
	if veh == null or not GunZeroing.can_target(u, veh.team):
		return false
	_unit_keep = true
	var ok: = fire_mission(u.global_position, min_sheaf())
	_unit_keep = false
	if ok:
		zero.begin(u)
		_mission_bias = Vector3.ZERO
	return ok




func _track_unit(delta: float) -> void :
	if zero.unit == null:
		return
	if zero.lost():
		zero.clear()
		if state == State.LAYING or state == State.FIRING:
			_end_heavy_mission()
		return
	zero.tick(delta)
	if _unit_lay_free():
		target = zero.lead_point(_muzzle_point_heavy(), _want_heavy_elev)
		_mission_bias = Vector3.ZERO




func _unit_lay_free() -> bool:
	return true




func _unit_round() -> Vector3:
	_round_on = false
	if not zero.active():
		return Vector3.INF
	var r: = zero.next_round(_muzzle_point_heavy(), _want_heavy_elev)
	_round_on = bool(r.on)
	var at: Vector3 = r.at
	at.y = _ground_y(at)
	return at



func _steer_round(shell: HeavyArtilleryShell) -> void :
	if _round_on and zero.active():
		shell.steer_to = zero.unit
		shell.steer_max = GunZeroing.STEER_MAX
	_round_on = false


func setup(v: Vehicle, g: Node, model: Node3D) -> void :
	veh = v
	game = g
	_model = model
	_model_rest = model.position
	rounds = HEAVY_ROUNDS
	state = State.IDLE
	_build_turret_rig()
	_build_stabilisers()
	_set_deployment(0.0)


func min_sheaf() -> float:
	return HEAVY_SHEAF_MIN


func max_sheaf() -> float:
	return HEAVY_SHEAF_MAX


func reach_min() -> float:
	return heavy_min_range()


func reach_max() -> float:
	return heavy_max_range()




func fire_mission(at: Vector3, radius: float, count: = 0, standing: = false) -> bool:
	if veh == null or veh.dead or rounds <= 0:
		return false
	if _topping:
		_end_topup()



	if state == State.STOWING or state == State.REARM_DRIVE\
	or state == State.REARM_LOAD or _stance == Stance.PACKING:
		return false


	var d: = _flat_range(at)
	if d < heavy_min_range() or d > heavy_max_range():
		return false
	target = Vector3(at.x, at.y, at.z)
	sheaf = clampf(radius, HEAVY_SHEAF_MIN, HEAVY_SHEAF_MAX)

	if not _unit_keep:
		zero.clear()



	owed = rounds if count <= 0 else mini(count, rounds)
	missions += 1
	_take_standing(standing)
	var err: = GradLauncher.error_range(d, heavy_lay_max()) * HEAVY_AIM_ERROR
	var a: = randf() * TAU
	_mission_bias = Vector3(cos(a), 0.0, sin(a)) * randf() * err
	_solve_heavy_lay()
	_return_to = veh.global_position
	_redeploy_at = Vector3.INF
	if _stance == Stance.PACKED:
		_begin_deploy()
	if state == State.IDLE:
		state = State.LAYING
	salvo_started.emit(target, sheaf)
	return true


func refusal(at: Vector3) -> String:
	if veh == null or veh.dead:
		return "GONE"
	if (state == State.REARM_DRIVE or state == State.REARM_LOAD) and not _topping:
		return "RE-ARMING"
	if state == State.STOWING or _stance == Stance.PACKING:
		return "PACKING UP"
	if rounds <= 0:
		return "NO ROUNDS"
	var d: = _flat_range(at)
	if d < heavy_min_range():
		return "TOO CLOSE"
	if d > heavy_max_range():
		return "OUT OF RANGE"
	return ""


func busy() -> bool:
	return state != State.IDLE or _reload_left > 0.0\
	or _stance == Stance.DEPLOYING or _stance == Stance.PACKING




func ready() -> bool:
	return rounds > 0 and (state == State.IDLE or _topping) and _reload_left <= 0.0\
	and _stance != Stance.PACKING





func can_aim() -> bool:
	return rounds > 0 and state != State.STOWING and _stance != Stance.PACKING\
	and state != State.REARM_DRIVE and (state != State.REARM_LOAD or _topping)


func deployed_or_deploying() -> bool:
	return _stance == Stance.DEPLOYING or _stance == Stance.DEPLOYED




func _mask_applies() -> bool:
	return false


func full_rounds() -> int:
	return HEAVY_ROUNDS


func round_gap() -> float:
	return RELOAD_TIME




func holds_vehicle() -> bool:
	return _stance != Stance.PACKED







func deploy() -> bool:
	if veh == null or veh.dead or rounds <= 0:
		return false
	if deployed_or_deploying():
		return false
	if state == State.REARM_DRIVE or state == State.REARM_LOAD:
		return false
	_begin_deploy()
	return true


func label() -> String:
	var s: = "%d/%d" % [rounds, HEAVY_ROUNDS]
	match _stance:
		Stance.DEPLOYING:
			s += " · DEPLOYING"
		Stance.DEPLOYED:
			s += " · DEPLOYED"
		Stance.PACKING:
			s += " · PACKING"


	if _reload_left > 0.0 and rounds > 0:
		s += " · LOAD %ds" % int(ceil(_reload_left))
	return s


func _physics_process(delta: float) -> void :
	if veh == null or game == null or veh.dead:
		return
	if veh.net_puppet:
		return
	_reload_left = maxf(0.0, _reload_left - delta)
	_recoil_t = maxf(0.0, _recoil_t - delta)
	_apply_recoil()
	match state:
		State.REARM_DRIVE:
			var before: = state
			super._tick_rearm_drive(delta)
			if before != state or state == State.REARM_LOAD:
				if not _heavy_load_started:
					_rearm_t = REARM_TIME_HEAVY
					_heavy_load_started = true
			return
		State.REARM_LOAD:
			_tick_heavy_rearm(delta)
			return




	if veh.has_orders() and _stance != Stance.PACKED and state != State.STOWING:
		clear_mission()
		_begin_pack()
	match _stance:
		Stance.DEPLOYING:
			_tick_deployment(delta)
		Stance.DEPLOYED:
			if state == State.LAYING or state == State.FIRING:
				_track_unit(delta)
				_solve_heavy_lay()
			_slew(delta)
			_set_deployment(1.0)
		Stance.PACKING:
			_tick_recovery(delta)
	match state:
		State.IDLE:
			_tick_heavy_idle(delta)
		State.LAYING:
			if _stance == Stance.DEPLOYED:
				state = State.FIRING
		State.FIRING:
			_tick_heavy_firing()


func _tick_heavy_idle(delta: float) -> void :
	if rounds <= 0:


		if _stance == Stance.PACKED:
			_begin_heavy_rearm()
		elif _stance != Stance.PACKING:
			_begin_pack()
		return


	if _stance != Stance.DEPLOYING and _stance != Stance.PACKING\
	and _truck_topup(delta, HEAVY_ROUNDS, REARM_TIME_HEAVY):
		_heavy_load_started = true
		return
	_tick_redeploy()




	if standing():
		if veh.has_orders():
			if not _own_drive():
				clear_mission()
				_return_to = Vector3.INF
			return
		if _stance == Stance.PACKED and _redeploy_at == Vector3.INF:
			var sd: = _flat_range(standing_at)
			if sd >= heavy_min_range() and sd <= heavy_max_range():
				_begin_deploy()
			else:
				clear_mission()
			return
		if _stance == Stance.DEPLOYED and _reload_left <= 0.0 and rounds > 0:
			if not fire_mission(standing_at, standing_r, 0, true):
				clear_mission()
		return

	if IndirectReach.waits(veh.team, veh.force, veh.player) or _reload_left > 0.0:
		return
	_auto_t -= delta
	if _auto_t > 0.0:
		return
	_auto_t = AUTO_LOOK_HEAVY
	var spot: = _auto_target_heavy()
	if spot != Vector3.INF:
		fire_mission(spot, HEAVY_SHEAF_MIN * 1.25)


func _begin_deploy() -> void :
	veh.stop()
	veh.face_dir = Vector3.INF
	_stance = Stance.DEPLOYING
	_redeploy_at = Vector3.INF


func _tick_deployment(delta: float) -> void :
	_deploy_f = minf(_deploy_f + delta / DEPLOY_TIME, 1.0)
	if state == State.LAYING or state == State.FIRING:
		_solve_heavy_lay()
	_slew(delta)
	_set_deployment(_deploy_f)
	if _deploy_f >= 1.0:
		_stance = Stance.DEPLOYED
		if state == State.LAYING:
			state = State.FIRING





func _begin_pack() -> void :
	if state == State.LAYING or state == State.FIRING:
		salvo_finished.emit()
	owed = 0
	veh.face_dir = Vector3.INF
	if _stance == Stance.PACKED:
		state = State.IDLE
		return
	if _stance == Stance.DEPLOYED:
		_recover_t = RECOVER_TIME
	else:
		_recover_t = RECOVER_TIME * 0.58 * _deploy_f
	_stance = Stance.PACKING
	state = State.STOWING


func _tick_recovery(delta: float) -> void :
	_recover_t -= delta

	var fold: = clampf(_recover_t / (RECOVER_TIME * 0.58), 0.0, 1.0)
	_deploy_f = fold
	_set_deployment(fold)
	if _recover_t > 0.0:
		return
	_deploy_f = 0.0
	_set_deployment(0.0)
	_stance = Stance.PACKED
	if rounds <= 0:
		_begin_heavy_rearm()
	else:
		state = State.IDLE


func _slew(delta: float) -> void :
	var e: = wrapf(_want_heavy_yaw - _cur_heavy_yaw, - PI, PI)
	var step: = HEAVY_TRAVERSE * delta
	_cur_heavy_yaw = wrapf(_cur_heavy_yaw + clampf(e, - step, step), - PI, PI)


func _heavy_laid() -> bool:
	return _stance == Stance.DEPLOYED\
	and absf(wrapf(_want_heavy_yaw - _cur_heavy_yaw, - PI, PI)) <= HEAVY_LAID





func _tick_redeploy() -> void :
	if _redeploy_at == Vector3.INF or _stance != Stance.PACKED:
		return
	if veh.has_orders():
		var to: = veh.order_point()
		if to == Vector3.INF or Vector2(to.x - _redeploy_at.x, 
				to.z - _redeploy_at.z).length() > 4.0:
			_redeploy_at = Vector3.INF
		return
	if _flat_range(_redeploy_at) <= REDEPLOY_NEAR:
		_begin_deploy()
	else:
		_redeploy_at = Vector3.INF


func _tick_heavy_firing() -> void :


	if veh.has_orders():
		_begin_pack()
		return
	if _reload_left > 0.0 or not _heavy_laid():
		return
	if not _fire_heavy():
		_end_heavy_mission()
		return
	owed -= 1


	if owed <= 0 or rounds <= 0:
		_end_heavy_mission()



func cease() -> bool:
	var had: = ceasable()
	if _own_drive():
		veh.stop()
	clear_mission()
	zero.clear()
	_return_to = Vector3.INF
	if state == State.LAYING or state == State.FIRING:
		_end_heavy_mission()
	owed = 0
	return had





func _end_heavy_mission() -> void :
	owed = 0
	state = State.IDLE
	salvo_finished.emit()
	if rounds <= 0:
		_begin_pack()


func _fire_heavy() -> bool:
	var from: = _muzzle_point_heavy()
	var to: = _aim_point_heavy()
	var d: = Vector2(to.x - from.x, to.z - from.z).length()
	var f: = clampf(inverse_lerp(heavy_min_range(), heavy_lay_max(), d), 0.0, 1.0)
	var elev: = lerpf(ELEV_LOW, ELEV_HIGH, f)
	var vel: = GradRocket.solve(from, to, elev)
	if vel == Vector3.ZERO:
		return false
	var shell: = HeavyArtilleryShell.new()
	_steer_round(shell)
	game.add_child(shell)
	shell.launch(game, veh, veh.team, from, vel)
	fired += 1
	last_shot = {"from": from, "to": to, "vel": vel, "ms": SimClock.ms(), 
		"tof": HeavyArtilleryShell.paced_flight(vel, from.y - to.y)}
	rounds -= 1
	_reload_left = RELOAD_TIME
	_recoil_t = 1.35
	var bore: = _bore()
	game.gun_flash(from, bore, 5.4)
	game.flash_light(from, Color(1.0, 0.78, 0.43), 18.0)
	game.on_sound(null, veh.global_position, Game.Sfx.HOWITZER, true, 11.0)
	_muzzle_event(from, bore)
	return true


func _aim_point_heavy() -> Vector3:

	var on_unit: = _unit_round()
	if on_unit != Vector3.INF:
		return on_unit
	var a: = randf() * TAU
	var r: = sqrt(randf()) * sheaf
	var spot: = target + _mission_bias + Vector3(cos(a) * r, 0.0, sin(a) * r)
	var d: = _flat_range(spot)
	var e: = GradLauncher.error_range(d, heavy_lay_max()) * HEAVY_SPREAD_ERROR
	var a2: = randf() * TAU
	spot += Vector3(cos(a2), 0.0, sin(a2)) * randf() * e
	spot.y = _ground_y(spot)
	return spot


func _solve_heavy_lay() -> void :
	var flat: = target + _mission_bias - veh.global_position
	flat.y = 0.0
	if flat.length_squared() < 0.01:
		return
	var world: = atan2( - flat.x, - flat.z)
	_want_heavy_yaw = wrapf(world - veh.global_rotation.y, - PI, PI)


	if _stance == Stance.PACKED:
		_cur_heavy_yaw = _want_heavy_yaw
	var d: = flat.length()
	_want_heavy_elev = lerpf(ELEV_LOW, ELEV_HIGH, 
		clampf(inverse_lerp(heavy_min_range(), heavy_lay_max(), d), 0.0, 1.0))


func _muzzle_point_heavy() -> Vector3:
	if _heavy_muzzle != null:
		return _heavy_muzzle.global_position
	return veh.global_position + Vector3.UP * 4.0 - veh.global_transform.basis.z * 4.0


func _bore() -> Vector3:
	if _heavy_muzzle != null and _pitch_node != null:
		var d: = _heavy_muzzle.global_position - _pitch_node.global_position
		if d.length_squared() > 0.01:
			return d.normalized()
	return (Vector3.UP * 0.92 - veh.global_transform.basis.z * 0.38).normalized()


func _muzzle_event(from: Vector3, bore: Vector3) -> void :


	game.spawn_gun_smoke(from, bore, 42, 8.2, 22.0, 
		Color(0.34, 0.33, 0.31, 0.0))
	for i in 4:
		var side: = -1.0 if i % 2 == 0 else 1.0
		var aft: = -1.0 if i < 2 else 1.0
		var seat: = veh.global_position + Vector3(side * 1.15, 2.75, aft * 0.8)
		var push: = (Vector3(side * 0.25, 0.75, aft * 0.2) + bore * 0.22).normalized()
		game.spawn_gun_smoke(seat, push, 18, 5.4, 6.5, 
			Color(0.42, 0.4, 0.37, 0.0))
	_spawn_muzzle_shockwave(from, bore)


func _spawn_muzzle_shockwave(from: Vector3, bore: Vector3) -> void :



	var pressure: = MUZZLE_PRESSURE_FX.new()
	pressure.name = "HeavyMuzzlePressure"
	game.add_child(pressure)
	pressure.fire(from, bore, fmod(float(fired) * 37.17 + 11.0, 997.0))


func _build_turret_rig() -> void :
	if _model == null:
		return



	_yaw_node = _model.find_child("ArtilleryTraverse", true, false) as Node3D
	_pitch_node = _model.find_child("ArtilleryElevation", true, false) as Node3D
	_heavy_muzzle = _model.find_child("Muzzle", true, false) as Marker3D
	if _yaw_node == null or _pitch_node == null or _heavy_muzzle == null:
		push_warning("2S35 has no baked traverse/elevation rig -- run tools/bake_artillery.gd")
		_yaw_node = null
		_pitch_node = null
		_heavy_muzzle = null


func _build_stabilisers() -> void :
	var steel: = StandardMaterial3D.new()
	steel.albedo_color = Color(0.2, 0.24, 0.17)
	steel.roughness = 0.78
	var dark: = StandardMaterial3D.new()
	dark.albedo_color = Color(0.075, 0.085, 0.068)
	dark.metallic = 0.55
	dark.roughness = 0.55
	var corners: = [Vector3(-1.55, 0.78, -2.85), Vector3(1.55, 0.78, -2.85), 
		Vector3(-1.55, 0.78, 2.85), Vector3(1.55, 0.78, 2.85)]
	for i in corners.size():
		var side: = -1.0 if corners[i].x < 0.0 else 1.0
		var fold: = side * (-1.2 if i < 2 else 1.2)
		var root: = Node3D.new()
		root.name = "Outrigger%d" % i
		root.position = corners[i]
		veh.add_child(root)
		var arm: = _box(Vector3(2.55, 0.18, 0.24), steel)
		arm.position.x = side * 1.2
		root.add_child(arm)
		var jack: = _box(Vector3(0.22, 1.55, 0.22), dark)
		jack.position = Vector3(side * 2.34, -0.76, 0.0)
		root.add_child(jack)
		var foot: = _box(Vector3(0.72, 0.1, 0.6), steel)
		foot.position = Vector3(side * 2.34, -1.53, 0.0)
		root.add_child(foot)
		_arms.append(root)
		_jacks.append(jack)
		_feet.append(foot)
		_fold_angles.append(fold)


func _box(size: Vector3, mat: Material) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	var box: = BoxMesh.new()
	box.size = size
	mi.mesh = box
	mi.material_override = mat
	return mi


func _set_deployment(value: float) -> void :
	var f: = clampf(value, 0.0, 1.0)
	for i in _arms.size():


		var unfold: = smoothstep(0.0, 1.0, clampf(f * 1.75 - float(i) * 0.12, 0.0, 1.0))
		_arms[i].rotation.y = lerpf(_fold_angles[i], 0.0, unfold)
		var jack_f: = smoothstep(0.0, 1.0, clampf((f - 0.42) / 0.38, 0.0, 1.0))
		_jacks[i].scale.y = lerpf(0.12, 1.0, jack_f)
		_jacks[i].position.y = lerpf(-0.1, -0.76, jack_f)
		_feet[i].position.y = lerpf(-0.2, -1.53, jack_f)
		_feet[i].scale = Vector3.ONE * lerpf(0.35, 1.0, jack_f)
	if _yaw_node != null:
		_yaw_node.rotation.y = lerp_angle(0.0, _cur_heavy_yaw, 
			smoothstep(0.22, 0.82, f))
	if _pitch_node != null:
		_pitch_node.rotation.x = lerpf(REST_ELEVATION, _want_heavy_elev, 
			smoothstep(0.34, 0.96, f))
	if _model != null:
		_model.position.y = _model_rest.y - smoothstep(0.48, 0.82, f) * 0.11


func _apply_recoil() -> void :
	if _model == null:
		return
	var kick: = sin(clampf(_recoil_t / 1.35, 0.0, 1.0) * PI) * 0.3
	_model.position.z = _model_rest.z + kick


func _auto_target_heavy() -> Vector3:
	var best: = Vector3.INF
	var best_n: = AUTO_CLUSTER - 1
	for s: Soldier in game.soldiers:




		if s.dead or s.surrendered or s.stowed() or s.team == veh.team or s.below or s.concealed:
			continue
		var d: = _flat_range(s.global_position)
		if d < heavy_min_range() or d > heavy_max_range():
			continue
		if Surrender.holds_fire(game, veh.team, s.global_position, 
				HEAVY_SHEAF_MIN * 1.25 + HeavyArtilleryShell.BLAST + 10.0):
			continue
		var n: = 0
		for other: Soldier in game.soldiers:
			if not other.dead and not other.surrendered and not other.stowed() and other.team != veh.team\
			and not other.below and not other.concealed\
			and other.global_position.distance_to(s.global_position) < 24.0:
				n += 1
		if n > best_n:
			best_n = n
			best = s.global_position
	return best


func _begin_heavy_rearm() -> void :
	state = State.REARM_DRIVE
	veh.face_dir = Vector3.INF
	_set_deployment(0.0)
	_replan_t = 0.0
	_depot = Vector3.INF
	_heavy_load_started = false


func _tick_heavy_rearm(delta: float) -> void :

	if _truck != null or _topping:
		var was: = _topping
		_load_off_truck(delta, REARM_CRATES_HEAVY, HEAVY_ROUNDS)
		if state == State.IDLE:
			_heavy_load_started = false
			_reload_left = 0.0
			_auto_t = AUTO_LOOK_HEAVY
			if not was:
				_redeploy_at = _return_to
		return
	if not _heavy_load_started:
		_rearm_t = REARM_TIME_HEAVY
		_heavy_load_started = true



	var f: = _nearest_fob()
	if f != null and not f.reload_turn(self, REARM_CRATES_HEAVY):
		_rearm_t = REARM_TIME_HEAVY
		return
	_rearm_t -= delta
	if _rearm_t > 0.0:
		return
	if f != null:
		f.deliver( - REARM_CRATES_HEAVY)
		f.leave_reload_line(self)
	rounds = HEAVY_ROUNDS
	rearms += 1
	_reload_left = 0.0
	_auto_t = AUTO_LOOK_HEAVY
	state = State.IDLE
	if game.has_method("on_sound"):
		game.on_sound(null, veh.global_position, Game.Sfx.RESUPPLY)

	_head_back()
	_redeploy_at = _return_to
