class_name HowitzerLauncher
extends HeavyArtilleryLauncher





static var gun_switch_on: bool = not UserArgs.args.has("--oldgunswitch")
var auto_rearm: = true



var fuze_ask: = -1
var fuze_air: = false
var standing_air: = false
var air_fired: = 0



































const M119_ROUNDS: = 12




const M119_CALIBRE: = 0.72

const M119_ELEV_NEAR: = deg_to_rad(58.0)
const M119_ELEV_FAR: = deg_to_rad(68.0)

const M119_RELOAD: = 11.0

const CASES_KEPT: = 8

var rig: HowitzerRig = null
var crew: HowitzerCrew = null

var _want_bearing: = 0.0
var _abandoned: = false


var _crew_drive: = false
var _crew_drive_t: = 0.0

var _cases: Array = []











static var orders_on: = not UserArgs.args.has("--oldgunorders")

static var dry_topup_on: = not UserArgs.args.has("--olddrytopup")


const FROM_MARGIN: = 20.0

const FROM_TRIES: = 3



const FROM_STALL: = 15.0


var _from_at: = Vector3.INF
var _from_sent: = false
var _from_tries: = 0
var _from_circle: = Vector3.INF
var _from_r: = 0.0
var _from_standing: = false
var _from_start: = Vector3.ZERO
var _from_best: = INF
var _from_still: = 0.0
var _from_stalled: = false

var _deploy_owed: = false


var _from_unit: Node3D = null


func setup(v: Vehicle, g: Node, model: Node3D) -> void :
	veh = v
	game = g
	rounds = full_rounds()
	state = State.IDLE
	rig = HowitzerRig.new()
	if rig.setup(v, model):
		crew = HowitzerCrew.new(self, rig)
	else:
		rig = null




func _flat_range(to: Vector3) -> float:

	var down: = rig != null and rig.valid() and _stance != Stance.PACKED
	var from: Vector3 = rig.axle if down else veh.global_position

	return HighGround.effective(from, to)


func min_sheaf() -> float:
	return HEAVY_SHEAF_MIN


func max_sheaf() -> float:
	return HEAVY_SHEAF_MAX


func reach_min() -> float:
	return heavy_min_range()


func reach_max() -> float:
	return heavy_max_range()




func fire_mission(at: Vector3, radius: float, count: = 0, standing: = false) -> bool:
	if veh == null or veh.dead or rounds <= 0 or crew == null or crew.lost():
		return false
	if _topping:
		_end_topup()


	if state == State.STOWING or state == State.REARM_DRIVE\
	or state == State.REARM_LOAD or _stance == Stance.PACKING:
		return false
	var d: = _flat_range(at)
	if d < heavy_min_range() or d > heavy_max_range():
		return false

	if PitTow.off_arc(veh, at):
		return false
	target = Vector3(at.x, at.y, at.z)
	sheaf = clampf(radius, HEAVY_SHEAF_MIN, HEAVY_SHEAF_MAX)

	if not _unit_keep:
		zero.clear()



	owed = rounds if count <= 0 else mini(count, rounds)
	missions += 1
	_take_standing(standing)

	fuze_air = HowitzerFuze.take(self, standing)
	var err: = GradLauncher.error_range(d, heavy_lay_max()) * HEAVY_AIM_ERROR
	var a: = randf() * TAU
	_mission_bias = Vector3(cos(a), 0.0, sin(a)) * randf() * err
	_solve_heavy_lay()
	_return_to = veh.global_position
	_redeploy_at = Vector3.INF
	if _stance == Stance.PACKED:
		_begin_deploy()
	elif _stance == Stance.DEPLOYED:
		crew.relay(_want_bearing)
	if state == State.IDLE:
		state = State.LAYING
	salvo_started.emit(target, sheaf)
	return true


func refusal(at: Vector3) -> String:
	if veh == null or veh.dead:
		return "GONE"
	if crew == null or crew.lost():
		return "NO CREW"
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
	if PitTow.off_arc(veh, at):
		return "OFF ITS ARC"
	return ""







func order_mission(at: Vector3, radius: float, standing: = false) -> bool:
	if not orders_on:
		return fire_mission(at, radius, 0, standing)
	if not can_order():
		return false

	if not _unit_keep:
		zero.clear()
		_from_unit = null
	var r: = clampf(radius, HEAVY_SHEAF_MIN, HEAVY_SHEAF_MAX)
	_from_at = Vector3.INF

	if rounds <= 0 or ((state == State.REARM_DRIVE or state == State.REARM_LOAD) and not _topping):
		return _keep_for_rearm(at, r, standing)
	var d: = _flat_range(at)

	var off_arc: = PitTow.off_arc(veh, at)
	var reach: = d >= heavy_min_range() and d <= heavy_max_range() and not off_arc


	if state == State.STOWING or _stance == Stance.PACKING:
		veh.stop()
		if reach:
			_begin_deploy()
	if reach:
		return fire_mission(at, r, 0, standing)
	var p: = Vector3.INF
	if off_arc:
		p = PitTow.out_point(veh, at, heavy_min_range() + FROM_MARGIN, heavy_max_range() - FROM_MARGIN)
	if p == Vector3.INF:
		p = _firing_point(at, veh.global_position)
	if p == Vector3.INF:
		return false


	clear_mission()
	target = Vector3(at.x, at.y, at.z)
	sheaf = r
	_take_standing(standing)
	owed = 0
	_redeploy_at = Vector3.INF
	_from_at = p
	_from_sent = false
	_from_tries = 0
	_from_circle = target
	_from_r = r
	_from_standing = standing
	if _stance == Stance.DEPLOYED or _stance == Stance.DEPLOYING:
		_begin_pack()
	return true







func _unit_lay_free() -> bool:
	return crew == null or not crew.loaded or crew.gn == HowitzerCrew.Gn.SIGHT






const UNIT_ARC: = deg_to_rad(14.0)







const SHIFT_WAIT: = 5.0


const UNIT_LEAD: = deg_to_rad(10.0)
var _past_t: = 0.0







func _relay_crew(delta: float) -> void :
	var want: = _want_bearing
	if zero.active() and rig != null and rig.valid():
		if _shifting():
			_past_t = 0.0
			want = _shift_bearing()
		else:
			var off: = wrapf(want - rig.yaw, - PI, PI)
			var past: = absf(off) > HowitzerRig.TRAVERSE + UNIT_ARC
			_past_t = _past_t + delta if past else 0.0
			var hold: = not past or (zero.moving() and _past_t < SHIFT_WAIT) or crew.holding
			if absf(off) > HowitzerRig.TRAVERSE and hold:
				want = wrapf(rig.yaw + signf(off) * HowitzerRig.TRAVERSE * 0.98, - PI, PI)
			elif past:
				want = _shift_bearing()
	if absf(wrapf(want - crew.lay_yaw, - PI, PI)) > deg_to_rad(0.5):
		crew.relay(want)


func _shifting() -> bool:
	return crew.ph == HowitzerCrew.Ph.SHIFT_LIFT or crew.ph == HowitzerCrew.Ph.SHIFT_SWING\
	or crew.ph == HowitzerCrew.Ph.SHIFT_LOWER



func _shift_bearing() -> float:
	if not zero.moving():
		return _want_bearing
	var from: = rig.axle
	var p: = zero.unit.global_position
	var q: = p + zero.pace()
	var turn: = wrapf(atan2( - (q.x - from.x), - (q.z - from.z)) - atan2( - (p.x - from.x), - (p.z - from.z)), - PI, PI)
	return PitTow.clamp_bearing(veh, wrapf(_want_bearing + signf(turn) * UNIT_LEAD, - PI, PI))



func _unit_laid() -> bool:
	return zero.active() and _stance == Stance.DEPLOYED and crew != null and crew.deployed() and rig != null\
	and rig.laid() and absf(wrapf(_want_bearing - rig.bearing(), - PI, PI)) <= UNIT_ARC + deg_to_rad(1.0)





func order_unit(u: Node3D) -> bool:
	if veh == null or not GunZeroing.can_target(u, veh.team) or not can_order():
		return false
	if fire_unit(u):
		return true
	if not order_mission(u.global_position, HEAVY_SHEAF_MIN, false):
		return false
	_from_unit = u
	return true




func can_order() -> bool:
	if not orders_on:
		return can_aim()
	return veh != null and not veh.dead and crew != null and not crew.lost()



func order_refusal(at: Vector3) -> String:
	if not orders_on:
		return refusal(at)
	if veh == null or veh.dead:
		return "GONE"
	if crew == null or crew.lost():
		return "NO CREW"
	return ""




func order_note(at: Vector3) -> String:
	if not orders_on or order_refusal(at) != "":
		return ""
	if rounds <= 0 or ((state == State.REARM_DRIVE or state == State.REARM_LOAD) and not _topping):
		return "FIRES WHEN RE-ARMED"
	if PitTow.off_arc(veh, at):
		return "COMES OUT OF THE PIT"
	var d: = _flat_range(at)
	if d > heavy_max_range():
		return "MOVES UP %d M" % maxi(int(ceil(d - heavy_max_range() + FROM_MARGIN)), 1)
	if d < heavy_min_range():
		return "MOVES BACK %d M" % maxi(int(ceil(heavy_min_range() + FROM_MARGIN - d)), 1)
	return ""






func moving_into_range() -> bool:
	if not orders_on or veh == null or not standing() or not veh.has_orders():
		return false
	var here: = veh.global_position
	var d: = Vector2(standing_at.x - here.x, standing_at.z - here.z).length()
	if d >= heavy_min_range() and d <= heavy_max_range():
		return false
	var to: = veh.order_point()
	if to == Vector3.INF:
		return false
	var dt: = Vector2(standing_at.x - to.x, standing_at.z - to.z).length()
	return dt >= heavy_min_range() and dt <= heavy_max_range()





func _keep_for_rearm(at: Vector3, r: float, standing: bool) -> bool:
	if not standing or not standing_on:
		return false
	standing_at = Vector3(at.x, at.y, at.z)
	standing_r = r
	standing_n = 0
	target = standing_at
	sheaf = r
	var back: = _return_to if _return_to != Vector3.INF else veh.global_position
	var d: = Vector2(at.x - back.x, at.z - back.z).length()
	if d < heavy_min_range() or d > heavy_max_range():
		var p: = _firing_point(at, back)
		if p != Vector3.INF:
			_return_to = p
	return true





func _firing_point(at: Vector3, here: Vector3, skip: = 0) -> Vector3:
	var flat: = Vector3(here.x - at.x, 0.0, here.z - at.z)
	var d: = flat.length()

	var dir: = Vector3.BACK
	if d > 0.5:
		dir = flat / d
	elif rig != null and rig.valid():
		dir = - rig.ahead()
	dir.y = 0.0
	dir = dir.normalized() if dir.length_squared() > 0.0001 else Vector3.BACK
	var far: = d > heavy_max_range()
	var want: = heavy_max_range() - FROM_MARGIN if far else heavy_min_range() + FROM_MARGIN
	var step: = -10.0 if far else 10.0
	var map = game.get("map") if game != null else null
	var centre: = Vector3(at.x, 0.0, at.z)

	var left: = skip
	for k: int in [0, 1, -1, 2, -2, 3, -3, 4, -4, 6, -6, 8, -8]:
		var a: = float(k) * deg_to_rad(9.0)
		for j in 3:
			var p: = centre + dir.rotated(Vector3.UP, a) * (want + step * float(j))
			if map == null:
				return p
			if map.covers(p) and not map.is_vehicle_blocked(p):
				if left <= 0:
					return p
				left -= 1
	return Vector3.INF





func _tick_from(delta: float) -> void :
	if _stance != Stance.PACKED or state == State.STOWING:
		if _stance == Stance.DEPLOYED or _stance == Stance.DEPLOYING:
			_begin_pack()
		return
	if _crew_drive:
		return

	if veh.pit_state == Vehicle.PitState.LEAVING:
		return
	if not _from_sent:
		_tow_to(_from_at)
		return
	if veh.has_orders():
		var to: = veh.order_point()
		if to == Vector3.INF or Vector2(to.x - _from_at.x, to.z - _from_at.z).length() > 1.0:
			_from_at = Vector3.INF
			return

		var left: = Vector2(_from_at.x - veh.global_position.x, _from_at.z - veh.global_position.z).length()
		if left < _from_best - 2.0:
			_from_best = left
			_from_still = 0.0
		else:
			_from_still += delta
			if _from_still > FROM_STALL:
				_from_stalled = true
				veh.stop()
		return
	var d: = _flat_range(_from_circle)
	if d >= heavy_min_range() and d <= heavy_max_range():
		var at: = _from_circle
		_from_at = Vector3.INF

		var u: = _from_unit
		_from_unit = null
		if u != null and GunZeroing.can_target(u, veh.team) and fire_unit(u):
			return
		fire_mission(at, _from_r, 0, _from_standing)
		return
	_from_tries += 1


	var stuck: = _from_stalled\
	or Vector2(veh.global_position.x - _from_start.x, veh.global_position.z - _from_start.z).length() < 5.0
	var p: = _firing_point(_from_circle, veh.global_position, _from_tries * 3 if stuck else 0)\
	if _from_tries < FROM_TRIES else Vector3.INF
	if p == Vector3.INF:

		_from_at = Vector3.INF
		clear_mission()
		return
	_tow_to(p)





func _tow_to(p: Vector3) -> void :
	veh.order_to(p)
	_from_sent = true
	_from_start = veh.global_position
	_from_best = INF
	_from_still = 0.0
	_from_stalled = false

	if veh.pit_state == Vehicle.PitState.LEAVING:
		_from_at = p
		_return_to = p
		return
	if not veh.has_orders():
		_from_at = Vector3.INF
		return
	_from_at = veh.order_point()
	_return_to = _from_at


func busy() -> bool:
	return state != State.IDLE or _reload_left > 0.0\
	or _stance == Stance.DEPLOYING or _stance == Stance.PACKING




func ready() -> bool:
	return rounds > 0 and (state == State.IDLE or _topping) and _reload_left <= 0.0\
	and _stance != Stance.PACKING and crew != null and not crew.lost()





func can_aim() -> bool:
	return rounds > 0 and state != State.STOWING and _stance != Stance.PACKING\
	and state != State.REARM_DRIVE and (state != State.REARM_LOAD or _topping)\
	and crew != null and not crew.lost()


func deployed_or_deploying() -> bool:
	return _stance == Stance.DEPLOYING or _stance == Stance.DEPLOYED


func full_rounds() -> int:
	return SkirmishBalance.gun_rounds(M119_ROUNDS)


func round_gap() -> float:
	return M119_RELOAD





func holds_vehicle() -> bool:
	return _stance != Stance.PACKED and not _abandoned and not _crew_drive




func gun_ground() -> Vector3:
	if _stance != Stance.PACKED and rig != null and rig.valid():
		return rig.axle

	if gun_ground_on and _room_drive and _room_site != Vector3.INF:
		return _room_site
	var at: = _room_to if _room_drive and _room_to != Vector3.INF else veh.global_position
	var back: = veh.global_transform.basis.z
	back.y = 0.0
	back = back.normalized() if back.length_squared() > 0.01 else Vector3.BACK
	return at + back * 5.0



func crew_drive(to: Vector3) -> void :
	_crew_drive = true
	_crew_drive_t = 14.0
	veh.order_to(to)






func deploy() -> bool:
	if veh == null or veh.dead or rounds <= 0 or crew == null or crew.lost():
		return false
	if deployed_or_deploying():
		return false
	if state == State.REARM_DRIVE or state == State.REARM_LOAD:
		return false

	_from_at = Vector3.INF
	_begin_deploy()
	return true


func label() -> String:
	var s: = "%d/%d" % [rounds, full_rounds()]
	if crew != null and crew.lost():
		return s + " · NO CREW"
	if moving_into_range():
		return s + " · MOVING INTO RANGE"
	match _stance:
		Stance.DEPLOYING:
			s += " · DEPLOYING"
		Stance.DEPLOYED:
			s += " · DEPLOYED"
		Stance.PACKING:
			s += " · PACKING"
	if _reload_left > 0.0 and rounds > 0 and _stance == Stance.DEPLOYED:
		s += " · LOAD %ds" % int(ceil(_reload_left))
	return s


func _physics_process(delta: float) -> void :
	if veh == null or game == null:
		return
	if veh.dead:

		if crew != null and not _abandoned:
			crew.abandon()
			_abandoned = true
		return
	_tick_cases(delta)
	if veh.net_puppet:
		return
	if crew == null:
		return
	if crew.lost() and not _abandoned:
		_abandoned = true
		_from_at = Vector3.INF
		owed = 0
		state = State.IDLE
		_stance = Stance.PACKED
		salvo_finished.emit()
	if _abandoned:
		return
	_reload_left = 0.0 if crew.loaded or _stance != Stance.DEPLOYED\
	else maxf(_reload_left - delta, 0.5)
	if _crew_drive:
		_crew_drive_t -= delta
		if not veh.has_orders() or _crew_drive_t <= 0.0:
			_crew_drive = false
			veh.stop()

	if _from_at != Vector3.INF:
		_tick_from(delta)
	match state:
		State.REARM_DRIVE:
			if _stance == Stance.PACKED:
				rig.tow(delta)
			var before: = state
			super._tick_rearm_drive(delta)
			if before != state or state == State.REARM_LOAD:
				if not _heavy_load_started:
					_rearm_t = REARM_TIME_HEAVY
					_heavy_load_started = true
			return
		State.REARM_LOAD:
			if _stance == Stance.PACKED:
				rig.tow(delta)
			_tick_heavy_rearm(delta)
			return

	if _room_drive:
		_room_t += delta
		var there: = _room_to == Vector3.INF or Vector2(veh.global_position.x - _room_to.x, 
			veh.global_position.z - _room_to.z).length() < 2.5
		if _stance != Stance.PACKED:
			_room_drive = false
			_room_done = false

		elif there or _room_t > (_room_limit if gun_ground_on else ROOM_GIVE_UP) or (_room_t > 1.0 and not veh.has_orders()):
			_room_drive = false
			veh.stop()
			_begin_deploy()

	if _deploy_at_door and not veh.factory_departing():
		_deploy_at_door = false
		if _stance == Stance.PACKED and not _room_drive:
			veh.stop()
			_begin_deploy()


	if _deploy_owed and not PitTow.busy(veh):
		_deploy_owed = false
		if _stance == Stance.PACKED and not veh.has_orders():
			_begin_deploy()




	if (veh.has_orders() or veh.pit_state == Vehicle.PitState.LEAVING) and not _crew_drive\
	and _stance != Stance.PACKED and state != State.STOWING:
		clear_mission()
		_begin_pack()
	match _stance:
		Stance.PACKED:
			rig.tow(delta)
		Stance.DEPLOYING:
			_tick_deployment(delta)
		Stance.DEPLOYED:
			if state == State.LAYING or state == State.FIRING:
				_track_unit(delta)
				_solve_heavy_lay()
				_relay_crew(delta)
				crew.lay_elev = _want_heavy_elev
			crew.want_fire = state == State.FIRING and owed > 0 and (_heavy_laid() or _unit_laid())
			crew.tick(delta)
			_deploy_f = 1.0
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


	if _from_at != Vector3.INF:
		return
	if rounds <= 0:





		if dry_topup_on and _stance != Stance.DEPLOYING and _stance != Stance.PACKING\
		and TruckRearm.nearest(game, veh.team, veh.global_position, TruckRearm.BESIDE) != null:
			_topup_look = 0.0
			if _truck_topup(delta, full_rounds(), REARM_TIME_HEAVY):
				_heavy_load_started = true
			return

		if gun_switch_on and not auto_rearm:
			return

		if _stance == Stance.PACKED:
			_begin_heavy_rearm()
		elif _stance != Stance.PACKING:
			_begin_pack()
		return

	if _stance != Stance.DEPLOYING and _stance != Stance.PACKING\
	and _truck_topup(delta, full_rounds(), REARM_TIME_HEAVY):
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
			elif not (orders_on and order_mission(standing_at, standing_r, true)):

				clear_mission()
			return
		if _stance == Stance.DEPLOYED and crew.loaded and rounds > 0:
			var ok: = order_mission(standing_at, standing_r, true) if orders_on\
			else fire_mission(standing_at, standing_r, 0, true)
			if not ok:
				clear_mission()
		return

	if IndirectReach.waits(veh.team, veh.force, veh.player) or _reload_left > 0.0:
		return

	if veh.pit != null and veh.pit_state != Vehicle.PitState.IN:
		return
	_auto_t -= delta
	if _auto_t > 0.0:
		return
	_auto_t = AUTO_LOOK_HEAVY
	var spot: = _auto_target_heavy()
	if spot != Vector3.INF:


		if not (game.has_method("human_team") and game.human_team(veh.team)):
			HowitzerFuze.general(self, spot)
			if not fire_mission(spot, HEAVY_SHEAF_MIN * 1.25):
				fuze_ask = HowitzerFuze.NONE
		else:
			fire_mission(spot, HEAVY_SHEAF_MIN * 1.25)


func _begin_deploy() -> void :


	if PitTow.busy(veh):
		_deploy_owed = true
		return






	if gun_ground_on and gun_room_on and _stance == Stance.PACKED and veh.pit == null:
		if veh.factory_departing():
			_deploy_at_door = true
			return
		if _room_done and _room_tries < GROUND_TRIES and not _ground_clear(veh.global_position, _back()):
			_room_done = false
			_room_tries += 1
	if gun_room_on and _stance == Stance.PACKED and not _room_done and (veh.pit == null):
		var to: = _room_spot()
		if to != Vector3.INF:
			_room_drive = true
			_room_done = true
			_room_to = to
			_room_t = 0.0
			veh.order_to(to)
			return
	_room_done = false
	_room_tries = 0
	_room_site = Vector3.INF
	if veh.pit != null and veh.pit_state == Vehicle.PitState.ENTERING:
		veh.leave_pit(Vector3.INF)
	veh.stop()
	veh.face_dir = Vector3.INF



	if _stance == Stance.PACKED and rig != null and rig.valid():
		rig.tow(0.0)




	if state == State.STOWING:
		state = State.IDLE
	_stance = Stance.DEPLOYING
	_redeploy_at = Vector3.INF
	if state == State.LAYING or state == State.FIRING or target != Vector3.INF:
		_solve_heavy_lay()
	else:
		_want_bearing = _fallback_bearing()
	crew.lay_elev = _want_heavy_elev
	crew.deploy(_want_bearing)



static var gun_room_on: bool = not UserArgs.args.has("--oldgunroom")

var _room_drive: = false
var _room_done: = false
var _room_to: = Vector3.INF
var _room_t: = 0.0

const ROOM_GIVE_UP: = 12.0

const ROOM_BACK: = 7.0
const ROOM_R: = 4.6




func _room_spot() -> Vector3:
	var here: = veh.global_position
	if gun_ground_on:
		return _ground_spot()
	if _room_clear(here):
		return Vector3.INF
	var fwd: = - veh.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 0.01 else Vector3.FORWARD
	var side: = Vector3( - fwd.z, 0.0, fwd.x)
	var map = game.get("map") if game != null else null
	for d: float in [9.0, 14.0, 20.0, 27.0]:
		for s: float in [0.0, 1.0, -1.0]:
			var p: Vector3 = here + fwd * d + side * s * 9.0
			if map != null and ( not map.covers(p) or map.is_vehicle_blocked(p)):
				continue
			if _room_clear(p):
				return p
	return Vector3.INF




func _room_clear(at: Vector3) -> bool:
	var back: = veh.global_transform.basis.z
	back.y = 0.0
	back = back.normalized() if back.length_squared() > 0.01 else Vector3.BACK
	var site: = at + back * ROOM_BACK
	for v in game.vehicles:
		if not is_instance_valid(v) or v == veh or (v is Helicopter and (v as Helicopter).airborne()):
			continue
		var hv: Vector3 = Vehicle.HULL[v.kind] if v.kind < Vehicle.HULL.size() else Vector3(3.0, 2.0, 6.0)
		var half: = maxf(hv.x, hv.z) * 0.5
		var q: Vector3 = v.global_position
		if Vector2(q.x - site.x, q.z - site.z).length() < ROOM_R + half:
			return false
		if Vector2(q.x - at.x, q.z - at.z).length() < 3.0 + half:
			return false
	return true











static var gun_ground_on: bool = not UserArgs.args.has("--oldgunground")
const GROUND_RINGS: = [9.0, 14.0, 20.0, 27.0, 35.0, 44.0, 54.0]
const GROUND_BEARINGS: = 12

const GROUND_APART: = 9.5
const GROUND_TRUCK_OFF: = 6.5

const LANE_HALF: = 2.6
const LANE_PAST: = 8.0

const GROUND_TRIES: = 2
var _room_tries: = 0

var _room_site: = Vector3.INF
var _room_limit: = ROOM_GIVE_UP

var _deploy_at_door: = false


func _back() -> Vector3:
	var back: = veh.global_transform.basis.z
	back.y = 0.0
	return back.normalized() if back.length_squared() > 0.01 else Vector3.BACK


static func _gap(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()




func _ground_spot() -> Vector3:
	var here: = veh.global_position
	var back: = _back()
	if _ground_clear(here, back):
		return Vector3.INF
	var fwd: = - back
	var map = game.get("map") if game != null else null
	var best: = Vector3.INF
	var best_cost: = INF
	var best_dir: = fwd
	for d: float in GROUND_RINGS:

		if best_cost <= d:
			break
		for i in GROUND_BEARINGS:
			var a: = TAU * float(i) / float(GROUND_BEARINGS)
			var dir: = fwd.rotated(Vector3.UP, a)
			var p: Vector3 = here + dir * d
			if map != null and ( not map.covers(p) or map.is_vehicle_blocked(p)):
				continue

			if not _ground_clear(p, - dir):
				continue


			var cost: = d + absf(wrapf(a, - PI, PI)) * 3.0 + (0.0 if map == null or map.drive_clear(here, p) else 8.0)
			if cost < best_cost:
				best_cost = cost
				best = p
				best_dir = dir
	if best != Vector3.INF:
		_room_site = best - best_dir * ROOM_BACK
		_room_limit = ROOM_GIVE_UP + _gap(here, best) / 3.0
	return best



func _ground_clear(at: Vector3, back: Vector3) -> bool:
	var site: = at + back * ROOM_BACK
	var map = game.get("map") if game != null else null


	if map != null:
		if not map.covers(site) or map.is_solid_world(site):
			return false
		for r: float in [1.6, 3.2, ROOM_R]:
			for i in 12:
				var a: = TAU * float(i) / 12.0
				var s: = site + Vector3(cos(a) * r, 0.0, sin(a) * r)
				if _gap(s, at) < 4.2:
					continue
				if not map.covers(s) or map.is_solid_world(s):
					return false
	for v in game.vehicles:
		if not is_instance_valid(v) or v == veh or (v is Helicopter and (v as Helicopter).airborne()):
			continue
		var hv: Vector3 = Vehicle.HULL[v.kind] if v.kind < Vehicle.HULL.size() else Vector3(3.0, 2.0, 6.0)
		var half: = maxf(hv.x, hv.z) * 0.5
		var q: Vector3 = v.global_position

		if _gap(q, site) < ROOM_R + half or _gap(q, at) < 3.0 + half:
			return false
		if v.dead or not (v.launcher is HowitzerLauncher):
			continue

		var o: HowitzerLauncher = v.launcher
		var og: = o.gun_ground()
		if _gap(og, site) < GROUND_APART or _gap(og, at) < GROUND_TRUCK_OFF:
			return false
		if o._room_drive and o._room_to != Vector3.INF\
		and (_gap(o._room_to, site) < ROOM_R + half or _gap(o._room_to, at) < 3.0 + half * 2.0):
			return false

	if on_door_lane(game, site, ROOM_R) or on_door_lane(game, at, 3.0):
		return false

	return crew == null or crew.pull_off_from(at, - back) != Vector3.INF




static func on_door_lane(g: Node, p: Vector3, r: float) -> bool:
	var net = g.get("supply") if g != null else null
	if net == null:
		return false
	for f in net.facilities:
		if not is_instance_valid(f) or f.kind != Facility.Kind.FACTORY or f.hp <= 0.0:
			continue
		var a: Vector3 = f.global_position + Vector3(Facility.DOOR_X, 0.0, Facility.FAC_D * 0.5 - 1.0)
		var b: Vector3 = f.vehicle_exit_point() + Vector3(0.0, 0.0, LANE_PAST)
		var ab: = Vector2(b.x - a.x, b.z - a.z)
		var ap: = Vector2(p.x - a.x, p.z - a.z)
		var u: = clampf(ap.dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
		if (ap - ab * u).length() < LANE_HALF + r:
			return true
	return false




func _fallback_bearing() -> float:
	var from: = rig.axle
	var best: = Vector3.INF
	var best_d: = 600.0
	for s: Soldier in game.soldiers:
		if s.dead or s.team == veh.team or s.stowed() or s.concealed:
			continue
		var d: = Vector2(s.global_position.x - from.x, s.global_position.z - from.z).length()
		if d < best_d:
			best_d = d
			best = s.global_position
	if best == Vector3.INF:
		return rig.yaw
	return PitTow.clamp_bearing(veh, atan2( - (best.x - from.x), - (best.z - from.z)))


func _tick_deployment(delta: float) -> void :
	if state == State.LAYING or state == State.FIRING:
		_solve_heavy_lay()
		crew.lay_yaw = _want_bearing
		crew.lay_elev = _want_heavy_elev
	crew.tick(delta)
	_deploy_f = crew.progress()
	if crew.deployed():
		_stance = Stance.DEPLOYED
		_deploy_f = 1.0
		if state == State.LAYING:
			state = State.FIRING




func _begin_pack() -> void :
	if state == State.LAYING or state == State.FIRING:
		salvo_finished.emit()
	owed = 0
	veh.face_dir = Vector3.INF
	if crew != null:
		crew.want_fire = false
	if _stance == Stance.PACKED:
		state = State.IDLE
		return
	_stance = Stance.PACKING
	state = State.STOWING
	if crew != null:
		crew.pack()


func _tick_recovery(delta: float) -> void :
	crew.tick(delta)
	_deploy_f = crew.progress()
	if not crew.packed():
		return
	_deploy_f = 0.0
	_stance = Stance.PACKED
	if rounds <= 0:
		_begin_heavy_rearm()
	else:
		state = State.IDLE


func _heavy_laid() -> bool:
	return _stance == Stance.DEPLOYED and crew != null and crew.deployed() and rig.laid()\
	and absf(wrapf(_want_bearing - rig.bearing(), - PI, PI)) <= HEAVY_LAID





func _tick_redeploy() -> void :
	if _redeploy_at == Vector3.INF or _stance != Stance.PACKED:
		return

	if veh.pit != null and is_instance_valid(veh.pit) and veh.pit_state == Vehicle.PitState.ENTERING\
	and veh.pit.in_hole(_redeploy_at):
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


	if veh.has_orders() and not _crew_drive:
		_begin_pack()
		return
	if not crew.take_pull():
		return
	if not _fire_heavy():
		_end_heavy_mission()
		return
	owed -= 1
	if owed <= 0 or rounds <= 0:
		_end_heavy_mission()




func ceasable() -> bool:
	return super.ceasable() or _from_at != Vector3.INF


func cease() -> bool:
	var towing: = _from_at != Vector3.INF
	if towing:
		_from_at = Vector3.INF
		if veh.has_orders():
			veh.stop()
	var had: = super.cease() or towing
	if crew != null:
		crew.want_fire = false
	return had




func _end_heavy_mission() -> void :
	owed = 0
	state = State.IDLE
	crew.want_fire = false
	salvo_finished.emit()
	if rounds <= 0:
		_begin_pack()


func _fire_heavy() -> bool:
	var from: = _muzzle_point_heavy()
	var to: = _aim_point_heavy()
	var vel: = GradRocket.solve(from, to, _want_heavy_elev)
	if vel == Vector3.ZERO:
		return false
	var shell: = HeavyArtilleryShell.new()
	shell.calibre = M119_CALIBRE
	shell.howitzer = true

	if fuze_air and HowitzerFuze.on():
		shell.air = true

		shell.air_take = ShellAirburst.next_take()
		air_fired += 1
	_steer_round(shell)
	game.add_child(shell)
	shell.launch(game, veh, veh.team, from, vel)
	fired += 1
	last_shot = {"from": from, "to": to, "vel": vel, "ms": SimClock.ms(), 
		"tof": HeavyArtilleryShell.paced_flight(vel, from.y - to.y)}
	rounds -= 1
	_reload_left = M119_RELOAD
	_shot_fx(from, _bore())
	return true





func _shot_fx(from: Vector3, bore: Vector3) -> void :
	if rig != null:
		rig.kick()
	game.gun_flash(from, bore, 3.4)
	game.flash_light(from, Color(1.0, 0.78, 0.43), 16.0)


	if not Net.puppet():
		game.on_sound(null, rig.axle if rig != null else veh.global_position, Game.Sfx.LIGHT_HOWITZER, true, 11.0)
	_muzzle_event(from, bore)
	_eject_case()



var net_shots: = 0




func net_fired(from: Vector3, vel: Vector3) -> void :
	net_shots += 1
	var bore: = vel.normalized() if vel.length_squared() > 0.01 else _bore()
	_shot_fx(from, bore)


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
	var from: = rig.axle if rig != null else veh.global_position
	var flat: = target + _mission_bias - from
	flat.y = 0.0
	if flat.length_squared() < 0.01:
		return
	_want_bearing = PitTow.clamp_bearing(veh, atan2( - flat.x, - flat.z))
	var d: = flat.length()
	_want_heavy_elev = lerpf(M119_ELEV_NEAR, M119_ELEV_FAR, 
		clampf(inverse_lerp(heavy_min_range(), heavy_lay_max(), d), 0.0, 1.0))


func _muzzle_point_heavy() -> Vector3:
	if rig != null and rig.valid():
		return rig.muzzle_w()
	return veh.global_position + Vector3.UP * 2.0 + veh.global_transform.basis.z * 6.0


func _bore() -> Vector3:
	if rig != null and rig.valid():
		return rig.bore_w()
	return (Vector3.UP * 0.85 + veh.global_transform.basis.z * 0.5).normalized()





func _muzzle_event(from: Vector3, bore: Vector3) -> void :
	var blast: bool = game.has_method("spawn_muzzle_blast") and game.spawn_muzzle_blast(from, bore, 1.3)
	if blast:
		game.skip_gun_smoke(Vehicle.GUN_SMOKE_PUFFS + 6)
	else:
		game.spawn_gun_smoke(from, bore, Vehicle.GUN_SMOKE_PUFFS + 6, Vehicle.GUN_SMOKE_SIZE * 1.35, 
			Vehicle.GUN_SMOKE_SPEED * 1.1)
	if game.has_method("spawn_turret_plume"):
		game.spawn_turret_plume(from, bore, Vehicle.PLUME_SCALE * 1.35, not blast)
	if rig == null or not rig.valid():
		return


	var g: = rig.axle
	var flat: = Vector3(bore.x, 0.0, bore.z)
	flat = flat.normalized() if flat.length_squared() > 0.001 else rig.ahead()
	game.spawn_dust(g + flat * 3.2 + Vector3.UP * 0.1, flat, 6, 1.9, 2.6)
	for i in 6:
		var a: = float(i) / 6.0 * TAU + float(fired) * 0.7
		var out: = Vector3(cos(a), 0.0, sin(a))
		game.spawn_dust(g + out * 1.6 + Vector3.UP * 0.05, out, 2, 1.1, 1.8)

	game.spawn_gun_smoke(rig.breech_w() + Vector3.UP * 0.3, Vector3.UP, 5, 1.6, 2.2, 
		Color(0.5, 0.48, 0.45, 0.0))
	_spawn_muzzle_shockwave(from, bore)


func _spawn_muzzle_shockwave(from: Vector3, bore: Vector3) -> void :
	var pressure: = MUZZLE_PRESSURE_FX.new()
	pressure.name = "HeavyMuzzlePressure"
	game.add_child(pressure)
	pressure.fire(from, bore, fmod(float(fired) * 37.17 + 11.0, 997.0))






func _eject_case() -> void :
	if rig == null or not rig.valid():
		return
	var c: = HowitzerDrill.make_round(true)
	c.top_level = true
	rig.root.add_child(c)
	var back: = - rig.bore_w()
	var at: = rig.breech_w() + back * 0.25
	c.global_transform = HowitzerDrill.round_xf(at, - back, Vector3.UP)
	var v: = back * 2.6 + Vector3.UP * 1.7 + rig.left() * randf_range(-0.6, 0.6)
	_cases.append([c, v, randf_range(5.0, 9.0), false, RECOIL_DELAY])
	while _cases.size() > CASES_KEPT:
		var old: Array = _cases.pop_front()
		if is_instance_valid(old[0]):
			(old[0] as Node).queue_free()
	c.visible = false



const RECOIL_DELAY: = 0.16


func _tick_cases(delta: float) -> void :
	for e in _cases:
		var n = e[0]
		if not is_instance_valid(n) or bool(e[3]):
			continue
		if float(e[4]) > 0.0:
			e[4] = float(e[4]) - delta
			continue
		var node: = n as Node3D
		node.visible = true
		var v: Vector3 = e[1]
		v += Vector3.DOWN * 9.8 * delta
		e[1] = v
		var xf: = node.global_transform
		xf.origin += v * delta
		xf.basis = xf.basis.rotated(rig.left() if rig != null else Vector3.RIGHT, float(e[2]) * delta)
		var floor_y: = rig.axle.y + 0.055 if rig != null else 0.05
		if xf.origin.y <= floor_y:

			xf.origin.y = floor_y
			var along: = Vector3(v.x, 0.0, v.z)
			along = along.normalized() if along.length_squared() > 0.001 else Vector3.RIGHT
			xf.basis = HowitzerDrill.round_xf(Vector3.ZERO, along, Vector3.UP).basis
			e[3] = true
		node.global_transform = xf






func _set_deployment(value: float) -> void :
	_deploy_f = clampf(value, 0.0, 1.0)



func _apply_recoil() -> void :
	pass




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
				HEAVY_SHEAF_MIN * 1.25 + HeavyArtilleryShell.BLAST * M119_CALIBRE * SkirmishBalance.gun_blast_k() + 10.0):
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
	_replan_t = 0.0
	_depot = Vector3.INF
	_heavy_load_started = false


func _tick_heavy_rearm(delta: float) -> void :

	if _truck != null or _topping:
		var was: = _topping
		_load_off_truck(delta, REARM_CRATES_HEAVY, full_rounds())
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
	rounds = full_rounds()
	rearms += 1
	_reload_left = 0.0
	_auto_t = AUTO_LOOK_HEAVY
	state = State.IDLE
	if game.has_method("on_sound"):
		game.on_sound(null, veh.global_position, Game.Sfx.RESUPPLY)

	_head_back()
	_redeploy_at = _return_to
