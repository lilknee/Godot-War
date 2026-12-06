class_name GradLauncher
extends Node3D









































































const ROUNDS: = 30
const CADENCE: = 0.5





const TRAVERSE_RATE: = deg_to_rad(38.0)
const ELEV_RATE: = deg_to_rad(26.0)



const LAY_TOLERANCE: = deg_to_rad(1.6)


















const TRAVERSE_LIMIT: = deg_to_rad(102.0)






const ELEV_MIN: = deg_to_rad(28.0)
const ELEV_MAX: = deg_to_rad(48.0)




















const REST_YAW: = PI

const NET_BACK_ELEV: = deg_to_rad(9.0)
const REST_ELEV: = deg_to_rad(2.0)


const STOW_DELAY: = 3.0











const MIN_RANGE: = 45.0

const MAX_RANGE: = 170.0


static func min_range() -> float:
	return RtsSettings.i().grad_min_range




static func max_range() -> float:
	if IndirectReach.grad > 0.0:
		return IndirectReach.grad
	return lay_max() * IndirectReach.k





static func lay_max() -> float:
	return maxf(RtsSettings.i().grad_max_range, min_range() + 1.0)









const SHEAF_MIN: = 22.0
const SHEAF_MAX: = 90.0





const GRAD_SHEAF_MIN: = 33.0
static var wide_sheaf: bool = not UserArgs.args.has("--oldgradsheaf")





const AIM_ERROR: = 0.055



const SPREAD_ERROR: = 0.045






const LONG_ERROR_K: = 0.1
static var long_aim_on: = not UserArgs.args.has("--oldlongaim")



static func error_range(d: float, lay: float) -> float:
	if not long_aim_on or d <= lay:
		return d
	return lay + (d - lay) * LONG_ERROR_K











































const BLAST_PUFFS: = 22
const BLAST_SIZE: = 2.1
const BLAST_SPEED: = 11.0


















const BLAST_GROUND_PUFFS: = 17
const BLAST_GROUND_SIZE: = 3.1
const BLAST_GROUND_SPEED: = 3.6
const BLAST_GROUND_SEATS: = 5


const BLAST_TUBE_PUFFS: = 14
const BLAST_TUBE_SIZE: = 1.6
const BLAST_TUBE_SPEED: = 18.0




const BLAST_TINT: = Color(0.36, 0.34, 0.31, 0.0)














const BLAST_GROUND_TINT: = Color(0.48, 0.42, 0.33, 0.0)







const REARM_CRATES: = 6.0

static var fob_ammo_on: = not UserArgs.args.has("--oldfiremission")













const REARM_NEAR: = 16.0
const REARM_TIME: = 30.0



const REARM_REPLAN: = 6.0




const AUTO_MIN_CLUSTER: = 3

const AUTO_LOOK: = 4.0



const AUTO_REST: = 20.0

enum State{IDLE, LAYING, FIRING, STOWING, REARM_DRIVE, REARM_LOAD}







func _rack_rounds() -> int:
	return ROUNDS


func _rack_cadence() -> float:
	return CADENCE


func _rack_aim_error() -> float:
	return AIM_ERROR


func _rack_spread_error() -> float:
	return SPREAD_ERROR


func _rack_rearm_time() -> float:
	return REARM_TIME * (SkirmishBalance.grad_rearm_k() if _skirmish_grad() else 1.0)


func _rack_rearm_crates() -> float:
	return REARM_CRATES




func _load_more() -> bool:
	return false


func _rack_traverse_limit() -> float:
	return TRAVERSE_LIMIT


func _rack_traverse_rate() -> float:
	return TRAVERSE_RATE


func _rack_elev_rate() -> float:
	return ELEV_RATE


func _rack_elev_min() -> float:
	return ELEV_MIN


func _rack_elev_max() -> float:
	return ELEV_MAX


func _rack_rest_elev() -> float:
	return REST_ELEV


func _rack_auto_rest() -> float:
	return AUTO_REST



func _rack_min_range() -> float:
	return min_range()


func _rack_max_range() -> float:
	return max_range() * (SkirmishBalance.grad_reach_k() if _skirmish_grad() else 1.0)






func _skirmish_grad() -> bool:
	return veh != null and veh.kind == Vehicle.Kind.GRAD and SkirmishBalance.list3_on()




func spread_k() -> float:
	return SkirmishBalance.grad_spread_k() if _skirmish_grad() else 1.0


func _rack_lay_max() -> float:
	return lay_max()

signal salvo_started(at: Vector3, radius: float)
signal salvo_finished()

var veh: Vehicle = null
var game: Node = null


var rounds: = ROUNDS
var state: int = State.IDLE


var target: = Vector3.INF
var sheaf: = SHEAF_MIN
var owed: = 0

var _rack: Node3D = null
var _cradle: Node3D = null
var _muzzle: Marker3D = null


var _cols: = 10
var _rows: = 4
var _pitch: = Vector2(0.183, 0.19)
var _tube_len: = 3.25

var _yaw: = REST_YAW
var _elev: = REST_ELEV
var _want_yaw: = REST_YAW
var _want_elev: = REST_ELEV

var _shot_t: = 0.0
var _stow_t: = 0.0
var _rearm_t: = 0.0
var _replan_t: = 0.0
var _look_t: = 0.0
var _rest_t: = 0.0
var _tube: = 0

var _bias: = Vector3.ZERO
var _depot: = Vector3.INF


var _return_to: = Vector3.INF



var _truck: AmmoTruck = null
var _topping: = false


var called_only: = false
var _topup_look: = 0.0
const TOPUP_LOOK: = 1.5















var reserve_rounds: = 0


var fired: = 0
var missions: = 0



var last_shot: = {}
var rearms: = 0




static var standing_on: = not UserArgs.args.has("--nostandingfire")
var standing_at: = Vector3.INF
var standing_r: = 0.0
var standing_n: = 0


func setup(v: Vehicle, g: Node, rack: Node3D) -> void :
	veh = v
	game = g
	_rack = rack
	_cradle = rack.get_node_or_null("Cradle") as Node3D
	if _cradle != null:
		_muzzle = _cradle.get_node_or_null("Muzzle") as Marker3D
	if _cradle == null:
		push_warning("Grad rack has no Cradle -- re-run tools/bake_tornado_g.gd")
	if _muzzle != null:
		_cols = maxi(int(_muzzle.get_meta(&"tube_cols", _cols)), 1)
		_rows = maxi(int(_muzzle.get_meta(&"tube_rows", _rows)), 1)
		_pitch = Vector2(float(_muzzle.get_meta(&"col_pitch", _pitch.x)), 
			float(_muzzle.get_meta(&"row_pitch", _pitch.y)))
		_tube_len = float(_muzzle.get_meta(&"tube_len", _tube_len))
	_apply_lay()















func fire_mission(at: Vector3, radius: float, count: = 0, standing: = false) -> bool:
	if veh == null or veh.dead or rounds <= 0:
		return false
	if _topping:
		_end_topup()
	if state == State.REARM_DRIVE or state == State.REARM_LOAD:
		return false
	var d: = _flat_range(at)
	if d < _rack_min_range() or d > _rack_max_range():
		return false
	target = Vector3(at.x, at.y, at.z)
	sheaf = clampf(radius, min_sheaf(), SHEAF_MAX)
	owed = mini(rounds, _rack_rounds() if count <= 0 else count)
	missions += 1
	_take_standing(standing)
	_return_to = veh.global_position


	var e: = error_range(d, _rack_lay_max()) * _rack_aim_error()
	var a: = randf() * TAU
	_bias = Vector3(cos(a), 0.0, sin(a)) * randf() * e



	veh.stop()
	state = State.LAYING
	_solve_lay()
	salvo_started.emit(target, sheaf)
	return true






func refusal(at: Vector3) -> String:
	if veh == null or veh.dead:
		return "GONE"
	if (state == State.REARM_DRIVE or state == State.REARM_LOAD) and not _topping:
		return "RE-ARMING"
	if rounds <= 0:
		return "NO ROUNDS"
	var d: = _flat_range(at)
	if d < _rack_min_range():
		return "TOO CLOSE"
	if d > _rack_max_range():
		return "OUT OF RANGE"
	return ""


func busy() -> bool:
	return state != State.IDLE


func ready() -> bool:
	return rounds > 0 and (state == State.IDLE or state == State.STOWING or _topping)




func _take_standing(standing: bool) -> void :
	if not standing or not standing_on:
		standing_at = Vector3.INF
		return
	if not standing_on_at(target) or absf(standing_r - sheaf) > 0.5:
		standing_n = 0
	standing_at = target
	standing_r = sheaf
	standing_n += 1



func standing() -> bool:
	return standing_at != Vector3.INF



func standing_on_at(at: Vector3) -> bool:
	return standing() and Vector2(standing_at.x - at.x, standing_at.z - at.z).length() < 1.0



func clear_mission() -> void :
	standing_at = Vector3.INF
	standing_r = 0.0








func ceasable() -> bool:
	return standing() or owed > 0 or state == State.LAYING or state == State.FIRING or _return_to != Vector3.INF


func cease() -> bool:
	var had: = ceasable()
	if _own_drive():
		veh.stop()
	clear_mission()
	_return_to = Vector3.INF
	if state == State.LAYING or state == State.FIRING:
		_end_salvo()
	owed = 0
	return had





func restand(at: Vector3, r: float) -> void :
	if not standing_on:
		return
	standing_at = Vector3(at.x, at.y, at.z)
	standing_r = clampf(r, min_sheaf(), max_sheaf())
	standing_n = 0




func _own_drive() -> bool:
	if _return_to != Vector3.INF and veh != null and _back_in_hole():
		return true
	return _return_to != Vector3.INF and veh != null and veh.has_orders()\
	and veh.order_point().distance_to(_return_to) < 1.0




func _back_in_hole() -> bool:
	return veh.pit != null and is_instance_valid(veh.pit) and veh.pit_state == Vehicle.PitState.ENTERING\
	and veh.pit.in_hole(_return_to)




func can_aim() -> bool:
	return ready()









static var stuck_word_on: = not UserArgs.args.has("--oldfiringword")


const NET_STUCK: = 6
const NET_MASKED: = 7

var net_stuck: = 0








static var mask_on: = not UserArgs.args.has("--oldmaskfire")
const MASK_REACH: = 70.0
const MASK_GIVE_UP: = 6.0

static var masked_held: = 0
var masked_now: = false
var _mask_t: = 0.0



func masked(from: Vector3, vel: Vector3) -> bool:
	return mask_on and line_blocked(from, vel)



func line_blocked(from: Vector3, vel: Vector3) -> bool:
	if veh == null or vel.length_squared() < 1.0 or not is_inside_tree():
		return false
	var space: = get_world_3d().direct_space_state
	var p: = from
	var v: = vel
	var dt: = (MASK_REACH / 4.0) / vel.length()
	var m: int = RoofStrike.mask(Soldier.LAYER_WORLD, true)
	for i in 4:
		var np: = p + v * dt + Vector3(0.0, -0.5 * GradRocket.GRAVITY * dt * dt, 0.0)
		var q: = PhysicsRayQueryParameters3D.create(p, np, m)
		q.collide_with_areas = false
		q.exclude = [veh.get_rid()]
		if not space.intersect_ray(q).is_empty():
			return true
		v.y -= GradRocket.GRAVITY * dt
		p = np
	return false



func _centre_vel() -> Vector3:
	var from: = _tube_point()
	var elev: = GradRocket.elevation_for(_flat_range(target), _rack_min_range(), _rack_lay_max(), 
		_rack_elev_min(), _rack_elev_max())
	return GradRocket.solve(from, target, elev)




func _mask_holds(step: float) -> bool:
	if not mask_on or not _mask_applies() or not masked(_tube_point(), _centre_vel()):
		_mask_t = 0.0
		masked_now = false
		return false
	if not masked_now:
		masked_held += 1
	masked_now = true
	_mask_t += step
	return true




func _mask_applies() -> bool:
	return true


func _mask_gave_up() -> bool:
	return masked_now and _mask_t >= MASK_GIVE_UP and not veh.player



func stuck_why() -> String:
	if not stuck_word_on or veh == null:
		return ""
	if veh.net_puppet:
		if net_stuck == 2:
			return "MASKED"
		if net_stuck != 1 or state != State.LAYING:
			return ""
	else:
		if masked_now and (state == State.FIRING or state == State.LAYING):
			return "MASKED"
		if state != State.LAYING or veh.face_dir == Vector3.INF:
			return ""
	if veh.crew != null and not veh.crew.can_drive():
		return "NO DRIVER"
	if veh.tracks_dead:
		return "CANNOT TURN"
	return ""



func stuck_note() -> String:
	match stuck_why():
		"NO DRIVER":
			return "NO DRIVER TO TURN IT"
		"CANNOT TURN":
			return "CANNOT TURN TO IT"
		"MASKED":
			return "A WALL IN THE WAY"
	return ""



func full_rounds() -> int:
	return ROUNDS






func sandbox_fill() -> void :
	if state == State.FIRING:
		return
	var full: = full_rounds()
	var rearming: = state == State.REARM_DRIVE or state == State.REARM_LOAD
	if rounds >= full and not rearming:
		return
	rounds = full
	if rearming:
		var f: = _nearest_fob()
		if f != null:
			f.leave_reload_line(self)
		_truck = null
		_topping = false
		_depot = Vector3.INF
		state = State.IDLE
		if veh != null and veh.has_orders():
			veh.stop()



func round_gap() -> float:
	return CADENCE







func on_errand() -> bool:
	if busy():
		return true
	return _own_drive()



var _net_pit = null




func _net_back(up: float) -> void :
	if veh == null or not is_instance_valid(veh):
		return
	var p: TankPit = veh._pose_pit()
	if p != null:
		p.roll_net(up / NET_BACK_ELEV)
		_net_pit = p
	elif _net_pit != null:

		if is_instance_valid(_net_pit):
			_net_pit.roll_net(0.0)
		_net_pit = null




func holds_vehicle() -> bool:
	return false





func min_sheaf() -> float:
	return GRAD_SHEAF_MIN if wide_sheaf else SHEAF_MIN


func max_sheaf() -> float:
	return SHEAF_MAX





func reach_min() -> float:
	return _rack_min_range()


func reach_max() -> float:
	return _rack_max_range()




func _physics_process(delta: float) -> void :
	if veh == null or game == null:
		return
	if veh.dead:
		return


	if veh.net_puppet:
		return
	_lay_toward(delta)
	match state:
		State.IDLE:
			_tick_idle(delta)
		State.LAYING:
			_tick_laying(delta)
		State.FIRING:
			_tick_firing(delta)
		State.STOWING:
			_stow_t -= delta
			if _stow_t <= 0.0:
				_want_yaw = REST_YAW
				_want_elev = _rack_rest_elev()
				state = State.IDLE
		State.REARM_DRIVE:
			_tick_rearm_drive(delta)
		State.REARM_LOAD:
			_tick_rearm_load(delta)


func _tick_idle(delta: float) -> void :
	_rest_t = maxf(0.0, _rest_t - delta)
	if rounds <= 0:
		_begin_rearm()
		return

	if _truck_topup(delta, _rack_rounds(), _rack_rearm_time()):
		return

	if veh.pit != null and is_instance_valid(veh.pit) and veh.pit_state != Vehicle.PitState.IN and not veh.has_orders():
		return


	if standing():
		if veh.has_orders():
			if not _own_drive():
				clear_mission()
				_return_to = Vector3.INF
			return
		if not fire_mission(standing_at, standing_r, 0, true):
			clear_mission()
		return

	if called_only:
		return


	if IndirectReach.waits(veh.team, veh.force, veh.player):
		return
	_look_t -= delta
	if _look_t > 0.0 or _rest_t > 0.0:
		return
	_look_t = AUTO_LOOK
	var spot: = _auto_target()
	if spot != Vector3.INF:
		fire_mission(spot, _auto_sheaf(spot))


func _tick_laying(_delta: float) -> void :
	if _laid():
		state = State.FIRING
		_shot_t = 0.0


func _tick_firing(delta: float) -> void :





	if veh.has_orders():

		clear_mission()
		_end_salvo()
		return
	_shot_t -= delta
	if _shot_t > 0.0:
		return
	_shot_t = _rack_cadence()

	if _mask_holds(_rack_cadence()):
		if _mask_gave_up():
			clear_mission()
			_end_salvo()
		return
	if not _fire_one():




		_end_salvo()
		return
	owed -= 1
	rounds -= 1
	if owed <= 0 or rounds <= 0:
		_end_salvo()


func _end_salvo() -> void :
	owed = 0
	masked_now = false
	_mask_t = 0.0
	veh.face_dir = Vector3.INF
	_rest_t = _rack_auto_rest()
	salvo_finished.emit()
	if rounds <= 0:
		_begin_rearm()
		return
	state = State.STOWING
	_stow_t = STOW_DELAY









func _solve_lay() -> void :
	var from: = _tube_point()
	var d: = _flat_range(target)
	var elev: = GradRocket.elevation_for(d, _rack_min_range(), _rack_lay_max(), 
		_rack_elev_min(), _rack_elev_max())
	var to: = target + _bias
	var flat: = Vector3(to.x - from.x, 0.0, to.z - from.z)
	if flat.length_squared() < 0.01:
		return




















	var world: = atan2(flat.x, flat.z)
	var raw: = wrapf(world - veh.global_rotation.y, - PI, PI)


	var off: = wrapf(raw - REST_YAW, - PI, PI)
	if absf(off) > _rack_traverse_limit():





		if veh.pit != null and is_instance_valid(veh.pit) and veh.pit_state != Vehicle.PitState.LEAVING:
			veh.leave_pit(Vector3.INF)
		veh.face_dir = flat.normalized()
		off = clampf(off, - _rack_traverse_limit(), _rack_traverse_limit())
	else:
		veh.face_dir = Vector3.INF
	_want_yaw = wrapf(REST_YAW + off, - PI, PI)
	_want_elev = clampf(elev, _rack_elev_min(), _rack_elev_max())


func _lay_toward(delta: float) -> void :



	if state == State.LAYING or state == State.FIRING:
		_solve_lay()
	var ye: = wrapf(_want_yaw - _yaw, - PI, PI)
	var tr: = _rack_traverse_rate() * delta
	_yaw = wrapf(_yaw + clampf(ye, - tr, tr), - PI, PI)
	_elev = move_toward(_elev, _want_elev, _rack_elev_rate() * delta)
	_apply_lay()








func _laid() -> bool:
	if veh.face_dir != Vector3.INF:
		return false
	return absf(wrapf(_want_yaw - _yaw, - PI, PI)) <= LAY_TOLERANCE\
	and absf(_want_elev - _elev) <= LAY_TOLERANCE















func _apply_lay() -> void :
	if _rack != null:
		_rack.rotation.y = PI + _yaw
	if _cradle != null:
		_cradle.rotation.x = _elev
	_net_back(_elev - _rack_rest_elev())











func _aim_point() -> Vector3:
	var a: = randf() * TAU

	var sk: = spread_k()
	var r: = sqrt(randf()) * sheaf * sk
	var spot: = target + _bias + Vector3(cos(a) * r, 0.0, sin(a) * r)

	var d: = _flat_range(spot)
	var e: = error_range(d, _rack_lay_max()) * _rack_spread_error() * sk
	var a2: = randf() * TAU
	spot += Vector3(cos(a2), 0.0, sin(a2)) * randf() * e
	spot.y = _ground_y(spot)
	return spot


func _fire_one() -> bool:
	var from: = _tube_point()
	var to: = _aim_point()
	var d: = _flat_range(to)
	var elev: = GradRocket.elevation_for(d, _rack_min_range(), _rack_lay_max(), 
		_rack_elev_min(), _rack_elev_max())
	var vel: = GradRocket.solve(from, to, elev)
	if vel == Vector3.ZERO:
		return false

	var r: = GradRocket.new()
	game.add_child(r)
	r.launch(game, veh, veh.team, from, vel)
	fired += 1
	last_shot = {"from": from, "to": to, "vel": vel, "ms": SimClock.ms(), 
		"tof": GradRocket.paced_flight(vel, from.y - to.y)}
	if "rockets_fired" in game:
		game.rockets_fired += 1

	var bore: = vel.normalized()
	game.gun_flash(from, bore, 2.0)
	game.flash_light(from, Color(1.0, 0.74, 0.38), 7.0)
	game.on_sound(null, veh.global_position, Game.Sfx.SALVO)
	_back_blast(bore)
	_tube += 1
	return true










func _tube_point() -> Vector3:
	if _muzzle == null:
		return veh.global_position + Vector3.UP * 2.2
	var col: = float(_tube % _cols) - float(_cols - 1) * 0.5
	var row: = float((_tube / _cols) % _rows) - float(_rows - 1) * 0.5
	var off: = Vector3(col * _pitch.x, row * _pitch.y, 0.0)
	return _muzzle.global_position\
	+ _cradle.global_transform.basis * off









func _back_blast(bore: Vector3) -> void :
	if not game.has_method("spawn_gun_smoke"):
		return
	var back: = - bore
	var breech: = _tube_point() - bore * (_tube_len * float(
		Vehicle.MODEL_SCALE[Vehicle.Kind.GRAD]))
	game.spawn_gun_smoke(breech, back, BLAST_PUFFS, BLAST_SIZE, BLAST_SPEED, 
		BLAST_TINT)
	game.spawn_gun_smoke(_tube_point(), bore, BLAST_TUBE_PUFFS, 
		BLAST_TUBE_SIZE, BLAST_TUBE_SPEED, BLAST_TINT)







	var flat: = Vector3(back.x, 0.0, back.z)
	flat = flat.normalized() if flat.length_squared() > 0.001 else Vector3.FORWARD
	var seat: = Vector3(veh.global_position.x, 0.3, veh.global_position.z)
	for k in BLAST_GROUND_SEATS:
		var f: = float(k)




		var fade: = f / float(maxi(BLAST_GROUND_SEATS - 1, 1))
		game.spawn_gun_smoke(seat + flat * (0.8 + f * 2.6), 
			(flat + Vector3.UP * 0.22).normalized(), 
			BLAST_GROUND_PUFFS, 
			BLAST_GROUND_SIZE * (1.0 - fade * 0.42), 
			BLAST_GROUND_SPEED * (1.0 - fade * 0.4), 
			BLAST_GROUND_TINT)












func _begin_rearm() -> void :
	state = State.REARM_DRIVE
	veh.face_dir = Vector3.INF
	_want_yaw = REST_YAW
	_want_elev = _rack_rest_elev()
	_replan_t = 0.0
	_depot = Vector3.INF










func _depot_point() -> Vector3:
	var base: = _base_point()
	var far: = veh.global_position.distance_to(base) if base != Vector3.INF else INF




	_truck = TruckRearm.nearest(game, veh.team, veh.global_position, 
		far if fob_ammo_on else minf(far, TruckRearm.REACH))
	if _truck != null:
		return TruckRearm.stand_for(_truck, veh.global_position)
	return base


func _base_point() -> Vector3:
	var net = game.get("supply")
	if net != null:
		var best: Fob = null
		var best_d: = INF
		for f: Fob in net.fobs:
			if not is_instance_valid(f) or f.team != veh.team or not f.built:
				continue
			if f.hp <= 0.0 or not net.is_live(f):
				continue
			var d: float = veh.global_position.distance_to(f.global_position)



			if fob_ammo_on and f.ammo < _rack_rearm_crates():
				d += 20000.0
			if d < best_d:
				best_d = d
				best = f
		if best != null:
			var out: = veh.global_position - best.global_position
			out.y = 0.0
			out = out.normalized() if out.length_squared() > 0.01 else Vector3.BACK
			var at: = best.global_position + out * (best.pad() * 0.5 + 6.0)
			var map = game.get("map")
			if map != null and map.has_method("nearest_free_vehicle"):
				at = map.nearest_free_vehicle(at)
			return Vector3(at.x, 0.0, at.z)
	if game.arena != null and not game.arena.spawns.is_empty():
		var sp: Array = game.arena.spawns
		return sp[veh.team % sp.size()]
	return Vector3.INF


func _nearest_fob() -> Fob:
	var net = game.get("supply")
	if net == null:
		return null
	var best: Fob = null
	var reach: = Fob.PAD * 0.5 + REARM_NEAR * 1.5
	var best_d: = reach * reach
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != veh.team or not f.built:
			continue
		var d: float = veh.global_position.distance_squared_to(f.global_position)
		if d < best_d:
			best_d = d
			best = f
	return best


func _tick_rearm_drive(delta: float) -> void :


	if standing() and _depot != Vector3.INF and veh.has_orders()\
	and veh.order_point().distance_to(_depot) > 4.0:
		clear_mission()
		_return_to = Vector3.INF
	_replan_t -= delta
	if _depot == Vector3.INF or _replan_t <= 0.0:
		_replan_t = REARM_REPLAN
		var want: = _depot_point()
		if want == Vector3.INF:



			return
		if _depot == Vector3.INF or want.distance_to(_depot) > 4.0\
		or not veh.has_orders():
			_depot = want
			veh.order_to(_depot)
	if _depot != Vector3.INF\
	and veh.global_position.distance_to(_depot) <= REARM_NEAR:
		veh.stop()
		state = State.REARM_LOAD
		_rearm_t = _rack_rearm_time()


func _tick_rearm_load(delta: float) -> void :

	if standing() and veh.has_orders():
		clear_mission()
		_return_to = Vector3.INF

	if _truck != null or _topping:
		_load_off_truck(delta, _rack_rearm_crates(), _rack_rounds())
		return






	var f: = _nearest_fob()
	if f != null and not f.reload_turn(self, _rack_rearm_crates()):
		_rearm_t = _rack_rearm_time()
		return
	_rearm_t -= delta
	if _rearm_t > 0.0:
		return
	if f != null:




		f.deliver( - _rack_rearm_crates())
		f.leave_reload_line(self)

	if _load_more():
		_rearm_t = _rack_rearm_time()
		return
	rounds = _rack_rounds()
	rearms += 1
	_rest_t = _rack_auto_rest()
	state = State.IDLE
	if game.has_method("on_sound"):
		game.on_sound(null, veh.global_position, Game.Sfx.RESUPPLY)
	_head_back()






func _truck_topup(delta: float, full_rounds: int, full_time: float) -> bool:
	if rounds >= full_rounds or not TruckRearm.on:
		return false
	_topup_look -= delta
	if _topup_look > 0.0:
		return false
	_topup_look = TOPUP_LOOK
	var t: = TruckRearm.nearest(game, veh.team, veh.global_position, TruckRearm.BESIDE)
	if t == null:
		return false
	_truck = t
	_topping = true
	state = State.REARM_LOAD
	_rearm_t = full_time * float(full_rounds - rounds) / float(full_rounds)
	return true



func _end_topup() -> void :
	_topping = false
	_truck = null
	if state == State.REARM_LOAD:
		state = State.IDLE






func _load_off_truck(delta: float, full_crates: float, full_rounds: int) -> void :
	if not TruckRearm.usable(_truck):
		_truck = null
		if _topping:
			_topping = false
			state = State.IDLE
		else:
			_replan_t = 0.0
			_depot = Vector3.INF
			state = State.REARM_DRIVE
		return
	_rearm_t -= delta
	if _rearm_t > 0.0:
		return
	var short: = full_rounds - rounds
	var got: = TruckRearm.take(_truck, full_crates * float(short) / float(full_rounds))
	var was: = _topping
	rounds = mini(full_rounds, rounds + roundi(float(full_rounds) * got / full_crates))
	_truck = null
	_topping = false
	state = State.IDLE
	if got <= 0.0:
		return
	rearms += 1
	if game.has_method("on_sound"):
		game.on_sound(null, veh.global_position, Game.Sfx.RESUPPLY)
	if not was:
		_rest_t = _rack_auto_rest()
		_head_back()








func _head_back() -> bool:
	if _return_to == Vector3.INF or veh == null or veh.dead:
		return false
	if _flat_range(_return_to) <= REARM_NEAR:
		return false

	var hole: = TankPit.hole_at(game, _return_to, veh.team)
	if hole != null and hole.vacant() and hole.fits(veh.kind):
		veh.enter_pit(hole)
		return true
	veh.order_to(_return_to)
	return true













func _auto_target() -> Vector3:
	var best: = Vector3.INF
	var best_n: = AUTO_MIN_CLUSTER - 1




	if rounds <= reserve_rounds:
		return _auto_fixed_target()
	for s: Soldier in game.soldiers:




		if s.team == veh.team or s.dead or s.surrendered or s.stowed() or s.below\
		or s.concealed:
			continue
		var d: = _flat_range(s.global_position)
		if d < _rack_min_range() or d > _rack_max_range():
			continue





		if not _known(s.global_position, 0.0):
			continue


		if Surrender.holds_fire(game, veh.team, s.global_position, SHEAF_MIN * 1.8 + 12.0):
			continue
		var n: = 0
		for o: Soldier in game.soldiers:
			if o.team == veh.team or o.dead or o.surrendered or o.stowed() or o.below or o.concealed:
				continue
			if o.global_position.distance_to(s.global_position) < SHEAF_MIN:
				n += 1
		if n > best_n:
			best_n = n
			best = s.global_position
	if best != Vector3.INF:
		return best
	return _auto_fixed_target()






func _known(at: Vector3, pad: float) -> bool:
	if game == null or game.get("soldiers") == null:
		return false
	for o: Soldier in game.soldiers:

		if o.team != veh.team or o.dead or o.downed or o.surrendered or o.stowed() or o.below:
			continue
		var r: float = float(o.cls.sight_range) + pad
		if o.global_position.distance_squared_to(at) <= r * r:
			return true
	return false





func _auto_fixed_target() -> Vector3:
	var net = game.get("supply")
	if net == null:
		return Vector3.INF


	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team == veh.team or not f.built:
			continue



		if f.being_taken_by(veh.team):
			continue

		if Surrender.holds_fire(game, veh.team, f.global_position, min_sheaf() * spread_k() + GradRocket.BLAST + 10.0):
			continue
		var d: float = _flat_range(f.global_position)
		if d >= _rack_min_range() and d <= _rack_max_range()\
		and _known(f.global_position, STRUCT_PAD):
			return f.global_position



	for fac: Facility in net.facilities:
		if not is_instance_valid(fac) or fac.team == veh.team or not fac.built:
			continue
		if Surrender.holds_fire(game, veh.team, fac.global_position, SHEAF_MIN * 1.8 + 12.0):
			continue
		var d: float = _flat_range(fac.global_position)
		if d >= _rack_min_range() and d <= _rack_max_range()\
		and _known(fac.global_position, STRUCT_PAD):
			return fac.global_position

	for op in Outpost.live:
		if not OutpostFight.gun_target(game, op, veh.team):
			continue
		if Surrender.holds_fire(game, veh.team, op.centre, min_sheaf() * spread_k() + GradRocket.BLAST + 10.0):
			continue
		var dp: float = _flat_range(op.centre)
		if dp >= _rack_min_range() and dp <= _rack_max_range() and _known(op.centre, STRUCT_PAD):
			return op.centre
	return Vector3.INF




const STRUCT_PAD: = 14.0




func _auto_sheaf(at: Vector3) -> float:
	var net = game.get("supply")
	if net != null:
		for f: Fob in net.fobs:
			if is_instance_valid(f) and f.team != veh.team\
			and f.global_position.distance_to(at) < 6.0:
				return SHEAF_MIN
	return clampf(SHEAF_MIN * 1.8, SHEAF_MIN, SHEAF_MAX)




func _flat_range(to: Vector3) -> float:

	return HighGround.effective(veh.global_position, to)




func _ground_y(at: Vector3) -> float:
	var space: = get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(
		Vector3(at.x, 60.0, at.z), Vector3(at.x, -6.0, at.z), 
		Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	var hit: = space.intersect_ray(q)
	return (hit.position as Vector3).y if not hit.is_empty() else 0.0


func label() -> String:
	return "%d/%d" % [rounds, _rack_rounds()]








func gun_position() -> Vector3:
	return veh.global_position if veh != null and is_instance_valid(veh)\
	else Vector3.INF
