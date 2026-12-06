class_name ScudLauncher
extends GradLauncher















































const LOAD: = 1

const JACK_TIME: = 5.5
const ERECT_TIME: = 26.0
const HOLD_TIME: = 8.0
const LAUNCH_TIME: = 4.5
const AFTER_TIME: = 7.0
const LOWER_TIME: = 19.0
const JACKS_UP_TIME: = 4.5





static var REARM_TIME_SCUD: float = GradLauncher.REARM_TIME * (2.0 if UserArgs.args.has("--oldscudrearm") else 4.0)
static var REARM_CRATES_SCUD: float = 10.0 if UserArgs.args.has("--oldscudrearm") else 20.0

const AUTO_REST_SCUD: = 45.0
const AUTO_LOOK_SCUD: = 6.0



const SCUD_LEAST: = ScudMissile.BLAST + 12.0

const SCUD_SHEAF: = 20.0

const SCUD_ERROR: = 6.0
const SCUD_ERROR_K: = 0.018


const JACK_PRESS: = 0.02
const JACK_MAX: = 0.75

const JACK_LAG: = [0.3, 0.3, 0.0, 0.0]

enum Stance{TRAVEL, JACKS, ERECT, HOLD, LAUNCH, LOWER, STOW}
const STANCE_NAME: = ["TRAVEL", "JACKS", "ERECT", "HOLD", "LAUNCH", "LOWER", "STOW"]

static var fx_on: = not UserArgs.args.has("--noscudfx")

static var pace: = 6.0 if UserArgs.args.has("--scudfast") else 1.0

var stance: int = Stance.TRAVEL

var stance_t: = 0.0

var jack_p: = 0.0
var erect_p: = 0.0

var cap_on: = true

var launches: = 0

var launch_rec: = {}
var missile: ScudMissile = null

var _model: Node3D = null
var _body: Node3D = null
var _can: Node3D = null
var _cap: MeshInstance3D = null
var _mouth: Marker3D = null
var _nozzle: Marker3D = null
var _base_m: Marker3D = null
var _ram_top: Marker3D = null
var _ram: Node3D = null
var _stages: Array[Node3D] = []
var _ram_dir0: = Vector3.FORWARD
var _ram_len0: = 1.0
var _ram_phi0: = 0.0
var _jacks: Array[Node3D] = []
var _pads: Array[Node3D] = []
var _pad_rest: Array[float] = []
var _col_len: Array[float] = []
var _jack_ext: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _jack_sole: = 0.28
var _jacks_planned: = false
var _erect_angle: = deg_to_rad(86.7)
var _aim: = Vector3.INF
var _auto_t: = 3.0

var _fx_stance: = -1
var _fx_t: = 0.0
var _fx: ScudLaunchFX = null
var _hyd: = -1
var _alarm: = -1
var _lit_fx: = false

var _posed: = Vector3(-1.0, -1.0, -1.0)


func setup(v: Vehicle, g: Node, model: Node3D) -> void :
	veh = v
	game = g
	_model = model
	rounds = LOAD
	state = State.IDLE
	_body = model.get_node_or_null("Body") as Node3D
	if _body == null:
		push_warning("Scud has no Body -- re-run %s" % ScudHull.BAKE)
		return
	_can = _body.get_node_or_null("Canister") as Node3D
	_ram = _body.get_node_or_null("Ram") as Node3D
	if _can != null:
		_cap = _can.get_node_or_null("Cap") as MeshInstance3D
		_mouth = _can.get_node_or_null("Mouth") as Marker3D
		_nozzle = _can.get_node_or_null("Nozzle") as Marker3D
		_base_m = _can.get_node_or_null("Base") as Marker3D
		_ram_top = _can.get_node_or_null("RamTop") as Marker3D
		_erect_angle = deg_to_rad(90.0 - float(_can.get_meta(&"tilt_deg", 3.3)))
	if _ram != null:
		for k in 5:
			var st: = _ram.get_node_or_null("Ram%d" % k) as Node3D
			if st != null:
				_stages.append(st)
		var top: Vector3 = _ram.get_meta(&"top", Vector3(0.0, 0.63, -1.57))
		_ram_len0 = maxf(top.length(), 0.1)
		_ram_dir0 = top / _ram_len0
		_ram_phi0 = atan2(top.y, top.z)
	_jack_sole = float(_body.get_meta(&"jack_sole", _jack_sole))
	for k in 4:
		var j: = _body.get_node_or_null("Jack%d" % k) as Node3D
		if j == null:
			continue
		var pad: = j.get_node_or_null("Pad") as Node3D
		_jacks.append(j)
		_pads.append(pad)
		_pad_rest.append(pad.position.y if pad != null else -0.63)

		_col_len.append(absf(pad.position.y) if pad != null else 0.63)
	_apply_pose()




func _rack_rounds() -> int:
	return LOAD


func _rack_rearm_time() -> float:
	return REARM_TIME_SCUD / float(_rearm_loads())


func _rack_rearm_crates() -> float:
	return REARM_CRATES_SCUD / float(_rearm_loads())






const REARM_LOADS: = 2
static var old_rearm_one: bool = UserArgs.args.has("--oldscudrearm")
var _loads_in: = 0


func _rearm_loads() -> int:
	return 1 if old_rearm_one else REARM_LOADS


func _load_more() -> bool:
	_loads_in += 1
	if _loads_in < _rearm_loads():
		return true
	_loads_in = 0
	return false


func _rack_auto_rest() -> float:
	return AUTO_REST_SCUD


func _rack_min_range() -> float:
	return scud_min_range()


func _rack_max_range() -> float:
	return scud_max_range()


func _rack_lay_max() -> float:
	return scud_max_range()






static func scud_min_range() -> float:
	return maxf(HeavyArtilleryLauncher.heavy_min_range(), SCUD_LEAST)




const SCUD_REACH_K: = 0.7
static var old_scud_reach: bool = UserArgs.args.has("--oldscudreach")


static func scud_max_range() -> float:
	return maxf(HeavyArtilleryLauncher.heavy_max_range() * (1.0 if old_scud_reach else SCUD_REACH_K), 
		scud_min_range() + 1.0)


func reach_min() -> float:
	return scud_min_range()


func reach_max() -> float:
	return scud_max_range()


func min_sheaf() -> float:
	return SCUD_SHEAF


func max_sheaf() -> float:
	return SCUD_SHEAF




func _mask_applies() -> bool:
	return false


func full_rounds() -> int:
	return LOAD



func round_gap() -> float:
	return deploy_time() + LAUNCH_TIME + AFTER_TIME + LOWER_TIME + JACKS_UP_TIME + REARM_TIME_SCUD



static func deploy_time() -> float:
	return (JACK_TIME + ERECT_TIME + HOLD_TIME) / pace + ScudMissile.IGNITE_S



func holds_vehicle() -> bool:
	return stance != Stance.TRAVEL or jack_p > 0.0 or erect_p > 0.0


func busy() -> bool:
	return state != State.IDLE or stance != Stance.TRAVEL



func ready() -> bool:
	return rounds > 0 and state == State.IDLE and stance != Stance.LOWER and stance != Stance.STOW\
	and stance != Stance.LAUNCH




func can_aim() -> bool:
	return rounds > 0 and state != State.REARM_DRIVE and state != State.REARM_LOAD\
	and stance != Stance.LAUNCH and stance != Stance.LOWER and stance != Stance.STOW


func refusal(at: Vector3) -> String:
	if veh == null or veh.dead:
		return "GONE"
	if state == State.REARM_DRIVE or state == State.REARM_LOAD:
		return "RE-ARMING"
	if stance == Stance.LAUNCH:
		return "LAUNCHING"
	if stance == Stance.LOWER or stance == Stance.STOW:
		return "PACKING UP"
	if rounds <= 0:
		return "NO MISSILE"
	var d: = _flat_range(at)
	if d < scud_min_range():
		return "TOO CLOSE"
	if d > scud_max_range():
		return "OUT OF RANGE"
	return ""



func fire_mission(at: Vector3, radius: float, count: = 0, standing: = false) -> bool:
	if veh == null or veh.dead or rounds <= 0:
		return false
	if state == State.REARM_DRIVE or state == State.REARM_LOAD:
		return false
	if stance == Stance.LAUNCH or stance == Stance.LOWER or stance == Stance.STOW:
		return false
	var d: = _flat_range(at)
	if d < scud_min_range() or d > scud_max_range():
		return false
	target = Vector3(at.x, at.y, at.z)
	sheaf = SCUD_SHEAF
	owed = 1
	missions += 1
	_take_standing(standing)
	_return_to = veh.global_position
	veh.stop()
	veh.face_dir = Vector3.INF
	state = State.LAYING
	if stance == Stance.TRAVEL:
		_set_stance(Stance.JACKS)
	elif stance == Stance.HOLD:

		stance_t = 0.0
	salvo_started.emit(target, sheaf)
	return true




func ceasable() -> bool:
	return standing() or (owed > 0 and stance != Stance.LAUNCH) or _return_to != Vector3.INF


func cease() -> bool:
	var had: = ceasable()
	if _own_drive():
		veh.stop()
	clear_mission()
	_return_to = Vector3.INF
	if stance != Stance.LAUNCH and (state == State.LAYING or state == State.FIRING):
		_abort()
	owed = 0
	return had


func label() -> String:
	var s: = "%d/%d" % [rounds, LOAD]
	match stance:
		Stance.JACKS, Stance.ERECT, Stance.HOLD:
			var left: = _time_to_launch()
			s += " · SETTING UP %ds" % int(ceil(left)) if stance != Stance.HOLD else " · LAUNCH IN %ds" % int(ceil(left))
		Stance.LAUNCH:
			s += " · LAUNCH"
		Stance.LOWER, Stance.STOW:
			s += " · PACKING UP"
	if state == State.REARM_LOAD:
		s += " · LOADING %ds" % int(ceil(maxf(_rearm_t, 0.0)))
	elif state == State.REARM_DRIVE:
		s += " · TO BASE"
	return s



func _time_to_launch() -> float:
	var t: = 0.0
	match stance:
		Stance.JACKS:
			t = (1.0 - jack_p) * JACK_TIME + ERECT_TIME + HOLD_TIME
		Stance.ERECT:
			t = (1.0 - erect_p) * ERECT_TIME + HOLD_TIME
		Stance.HOLD:
			t = maxf(HOLD_TIME - stance_t * pace, 0.0)
	return t / pace + ScudMissile.IGNITE_S




func _physics_process(delta: float) -> void :
	if veh == null or game == null or veh.dead:
		return
	if veh.net_puppet:
		return
	var d: = delta * pace
	stance_t += delta
	match state:
		State.REARM_DRIVE:
			_tick_rearm_drive(delta)
			return
		State.REARM_LOAD:
			_tick_rearm_load(delta)
			if state == State.IDLE and rounds > 0:
				cap_on = true
			return


	if veh.has_orders() and stance != Stance.TRAVEL and stance != Stance.LAUNCH\
	and stance != Stance.LOWER and stance != Stance.STOW and not _own_drive():
		clear_mission()
		_abort()
	match stance:
		Stance.TRAVEL:
			_tick_travel(delta)
		Stance.JACKS:
			jack_p = minf(jack_p + d / JACK_TIME, 1.0)
			if jack_p >= 1.0:
				_set_stance(Stance.ERECT)
		Stance.ERECT:
			erect_p = minf(erect_p + d / ERECT_TIME, 1.0)
			if erect_p >= 1.0:
				_set_stance(Stance.HOLD)
		Stance.HOLD:
			if state != State.LAYING and state != State.FIRING:

				_set_stance(Stance.LOWER)
			elif stance_t * pace >= HOLD_TIME and rounds > 0:
				_launch()
		Stance.LAUNCH:
			if stance_t >= LAUNCH_TIME + AFTER_TIME / pace:
				_end_mission()
				_set_stance(Stance.LOWER)
		Stance.LOWER:
			erect_p = maxf(erect_p - d / LOWER_TIME, 0.0)
			if erect_p <= 0.0:
				_set_stance(Stance.STOW)
		Stance.STOW:
			jack_p = maxf(jack_p - d / JACKS_UP_TIME, 0.0)
			if jack_p <= 0.0:
				_set_stance(Stance.TRAVEL)
				if rounds <= 0:
					_begin_rearm()


func _tick_travel(delta: float) -> void :
	_rest_t = maxf(0.0, _rest_t - delta)
	if rounds <= 0:
		_begin_rearm()
		return

	if veh.pit != null and is_instance_valid(veh.pit) and veh.pit_state != Vehicle.PitState.IN and not veh.has_orders():
		return


	if standing():
		if veh.has_orders():
			if not _own_drive():
				clear_mission()
				_return_to = Vector3.INF
			return
		var sd: = _flat_range(standing_at)
		if sd >= scud_min_range() and sd <= scud_max_range():
			fire_mission(standing_at, standing_r, 0, true)
		else:
			clear_mission()
		return
	if veh.has_orders() or _rest_t > 0.0:
		return

	if IndirectReach.waits(veh.team, veh.force, veh.player):
		return
	_auto_t -= delta
	if _auto_t > 0.0:
		return
	_auto_t = AUTO_LOOK_SCUD
	var spot: = _auto_target_scud()
	if spot != Vector3.INF:
		fire_mission(spot, SCUD_SHEAF)



func _abort() -> void :
	if state == State.LAYING or state == State.FIRING:
		salvo_finished.emit()
	owed = 0
	state = State.IDLE
	if stance == Stance.JACKS:
		_set_stance(Stance.STOW)
	elif stance == Stance.ERECT or stance == Stance.HOLD:
		_set_stance(Stance.LOWER)


func _end_mission() -> void :
	owed = 0
	state = State.IDLE
	salvo_finished.emit()


func _set_stance(s: int) -> void :
	stance = s
	stance_t = 0.0
	if s == Stance.JACKS:
		_plan_jacks()



func _plan_jacks() -> void :
	_jacks_planned = true
	if _body == null or veh == null:
		return
	for k in _jacks.size():
		var j: = _jacks[k]
		var sole: Vector3 = _body.global_transform * Vector3(j.position.x, _jack_sole, j.position.z)
		_jack_ext[k] = clampf(sole.y - _ground_under(sole) + JACK_PRESS, 0.0, JACK_MAX)




func _ground_under(p: Vector3) -> float:
	if not is_inside_tree():
		return veh.global_position.y
	var space: = get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.5, p - Vector3.UP * 4.0, Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	q.exclude = [veh.get_rid()]
	var hit: = space.intersect_ray(q)
	return (hit.position as Vector3).y if not hit.is_empty() else veh.global_position.y







static var old_loud: bool = UserArgs.args.has("--oldscudloud")
const ROAR_DB: = -6.0
const BOOM_DB: = 0.0




func _launch() -> void :
	var from: = _nozzle.global_position if _nozzle != null else veh.global_position + Vector3.UP * 3.0
	var axis: = _axis_world()
	var to: = _aim_point_scud()
	var fly: = ScudMissile.flight_time(Vector2(to.x - from.x, to.z - from.z).length())
	rounds -= 1
	owed = 0
	fired += 1
	launches += 1
	cap_on = false
	state = State.FIRING
	launch_rec = {"from": from, "axis": axis, "to": to, "fly": fly, "ms": SimClock.ms(), "n": launches}
	last_shot = {"from": from, "to": to, "vel": axis * ScudMissile.EJECT_V, "ms": SimClock.ms(), "tof": fly}
	missile = ScudMissile.new()
	missile.setup(game, veh, veh.team, from, axis, to, fly)
	game.add_child(missile)
	_set_stance(Stance.LAUNCH)


	if game.has_method("on_sound"):
		game.on_sound(null, from, Game.Sfx.HOWITZER, true, 4.0 if old_loud else BOOM_DB)



func _aim_point_scud() -> Vector3:
	var d: = _flat_range(target)
	var e: = SCUD_ERROR + d * SCUD_ERROR_K
	var a: = randf() * TAU
	var spot: = target + Vector3(cos(a), 0.0, sin(a)) * sqrt(randf()) * e
	spot.y = _ground_y(spot)
	return spot



func _axis_world() -> Vector3:
	if _can == null:
		return Vector3.UP
	var ax: Vector3 = _can.get_meta(&"axis", Vector3(0.0, 0.058, -0.998))
	return (_can.global_transform.basis * ax).normalized()




func _auto_target_scud() -> Vector3:
	var fixed: = _auto_fixed_target()
	if fixed != Vector3.INF and _clear_of_ours(fixed):
		return fixed
	var best: = Vector3.INF
	var best_n: = 6
	for s: Soldier in game.soldiers:
		if s.team == veh.team or s.dead or s.surrendered or s.stowed() or s.below or s.concealed:
			continue
		var d: = _flat_range(s.global_position)
		if d < scud_min_range() or d > scud_max_range():
			continue
		if not _known(s.global_position, 0.0):
			continue
		if Surrender.holds_fire(game, veh.team, s.global_position, ScudMissile.BLAST + 10.0):
			continue
		var n: = 0
		for o: Soldier in game.soldiers:
			if o.team == veh.team or o.dead or o.surrendered or o.stowed() or o.below or o.concealed:
				continue
			if o.global_position.distance_to(s.global_position) < ScudMissile.LETHAL * 1.4:
				n += 1
		if n > best_n and _clear_of_ours(s.global_position):
			best_n = n
			best = s.global_position
	return best






func _clear_of_ours(at: Vector3) -> bool:
	var r2: = ScudMissile.SAFE * ScudMissile.SAFE
	for o: Soldier in game.soldiers:
		if o.team != veh.team or o.dead or o.downed or o.stowed():
			continue
		if o.global_position.distance_squared_to(at) < r2:
			return false
	return true



func _depot_point() -> Vector3:
	_truck = null
	return _base_point()


func _truck_topup(_delta: float, _full_rounds: int, _full_time: float) -> bool:
	return false




func _process(delta: float) -> void :
	if veh == null or veh.dead or _body == null:
		return
	_apply_pose()
	if fx_on:
		_tick_fx(delta)



func _apply_pose() -> void :
	if _can == null:
		return
	var key: = Vector3(jack_p, erect_p, 1.0 if cap_on else 0.0)
	if key == _posed:
		return
	_posed = key
	var a: = _erect_angle * _ease(erect_p)
	_can.rotation = Vector3(a, 0.0, 0.0)
	if _cap != null:
		_cap.visible = cap_on
	_pose_ram()
	for k in _jacks.size():
		var lag: float = JACK_LAG[k] if k < JACK_LAG.size() else 0.0
		var f: = smoothstep(0.0, 1.0, clampf(jack_p * (1.0 + lag) - lag, 0.0, 1.0))
		var ext: = _jack_ext[k] * f
		var col: = _jacks[k]
		var L: = _col_len[k]
		var sc: = (L + ext) / L
		col.scale = Vector3(1.0, sc, 1.0)
		var pad: = _pads[k]
		if pad != null:

			pad.position.y = (_pad_rest[k] - ext) / sc
			pad.scale = Vector3(1.0, 1.0 / sc, 1.0)



static func _ease(p: float) -> float:
	p = clampf(p, 0.0, 1.0)
	return p * p * p * (p * (p * 6.0 - 15.0) + 10.0)




func _pose_ram() -> void :
	if _ram == null or _ram_top == null or _stages.is_empty():
		return
	var top: Vector3 = _can.transform * _ram_top.position - _ram.position
	var L: = top.length()
	if L < 0.01:
		return
	var phi: = atan2(top.y, top.z)
	_ram.rotation = Vector3(_ram_phi0 - phi, 0.0, 0.0)
	var run: = maxf(L - _ram_len0, 0.0)
	var n: = _stages.size()
	for k in n:
		_stages[k].position = _ram_dir0 * run * float(k) / float(maxi(n - 1, 1))






func _tick_fx(delta: float) -> void :
	if stance != _fx_stance:
		_enter_fx(stance, _fx_stance)
		_fx_stance = stance
		_fx_t = 0.0
		_lit_fx = false
	_fx_t += delta
	var audio = game.get("audio") if game != null else null
	if _hyd >= 0 and audio != null:
		var load_k: = 1.0
		if stance == Stance.ERECT:

			load_k = 1.0 + 0.18 * sin(clampf(erect_p, 0.0, 1.0) * PI)
		audio.bed_set(_hyd, veh.global_position, -2.0 if stance == Stance.ERECT or stance == Stance.LOWER else -6.0, 
			load_k)
	if _alarm >= 0 and audio != null:
		audio.bed_set(_alarm, veh.global_position, _alarm_db())

	if stance == Stance.LAUNCH and not _lit_fx and _fx_t >= ScudMissile.IGNITE_S:
		_lit_fx = true
		if _fx != null and is_instance_valid(_fx) and _mouth != null:
			_fx.ignite(_mouth.global_position, _ground_under(_foot_point()))


func _enter_fx(now: int, was: int) -> void :
	var audio = game.get("audio") if game != null else null
	var moving: = now == Stance.JACKS or now == Stance.ERECT or now == Stance.LOWER or now == Stance.STOW
	if moving and _hyd < 0 and audio != null:
		_hyd = audio.bed_start("digger_hyd")
	elif not moving and _hyd >= 0 and audio != null:
		audio.bed_stop(_hyd)
		_hyd = -1

	if audio != null and (was == Stance.JACKS and now == Stance.ERECT or was == Stance.ERECT and now == Stance.HOLD
			or was == Stance.LOWER and now == Stance.STOW):
		audio.play("digger_clank", veh.global_position, 0.7 if now == Stance.HOLD else 0.85)
	if now == Stance.HOLD and _alarm < 0 and audio != null:
		_alarm = audio.bed_start("silo_alarm")
	elif now != Stance.HOLD and _alarm >= 0 and audio != null:
		audio.bed_stop(_alarm)
		_alarm = -1
	if now == Stance.LAUNCH and _mouth != null:
		_fx = ScudLaunchFX.make(game)
		var foot: = _foot_point()
		_fx.pop(_cap, _mouth.global_position, _axis_world(), foot, _ground_under(foot))
		_fx.breathe(_mouth.global_position, _axis_world(), LAUNCH_TIME + AFTER_TIME / pace)
		if game.has_method("flash_light"):
			game.flash_light(_mouth.global_position, Color(0.95, 0.95, 1.0), 3.0)



func _foot_point() -> Vector3:
	return _base_m.global_position if _base_m != null else veh.global_position



func _alarm_db() -> float:
	var focus: Vector3 = game.camera_focus() if game.has_method("camera_focus") else veh.global_position
	var d: = Vector2(focus.x - veh.global_position.x, focus.z - veh.global_position.z).length()
	return lerpf(-4.0, -30.0, clampf(d / 70.0, 0.0, 1.0))


func _exit_tree() -> void :
	var audio = game.get("audio") if game != null else null
	if audio != null:
		if _hyd >= 0:
			audio.bed_stop(_hyd)
		if _alarm >= 0:
			audio.bed_stop(_alarm)
	_hyd = -1
	_alarm = -1





func net_state() -> Array:
	return [stance, stance_t, jack_p, erect_p, cap_on, rounds, state]




func net_apply(st: int, st_t: float, jp: float, ep: float, cap: bool, n: int, s: int) -> void :
	if st != stance:
		stance = st
		if st == Stance.JACKS or ( not _jacks_planned and st != Stance.TRAVEL):
			_plan_jacks()
	stance_t = st_t
	jack_p = jp
	erect_p = ep
	cap_on = cap
	rounds = n
	state = s



func net_advance(dt: float) -> void :
	var d: = dt * pace
	stance_t += dt
	match stance:
		Stance.JACKS:
			jack_p = minf(jack_p + d / JACK_TIME, 1.0)
		Stance.ERECT:
			erect_p = minf(erect_p + d / ERECT_TIME, 1.0)
		Stance.LOWER:
			erect_p = maxf(erect_p - d / LOWER_TIME, 0.0)
		Stance.STOW:
			jack_p = maxf(jack_p - d / JACKS_UP_TIME, 0.0)
