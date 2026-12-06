class_name AirDefence
extends Node3D
















































const LOOK_EVERY: = 0.45
const LAY_TOL: = deg_to_rad(3.5)

const LOFT: = deg_to_rad(4.0)

const TRAVEL_ELEV: = deg_to_rad(8.0)
const STOW_T: = 7.0


const REARM_NEAR: = 26.0
const TRUCK_NEAR: = 16.0


const STATION_EVERY: = 12.0
const STATION_OUT: = 30.0
const STATION_SLACK: = 16.0









static var back_on: bool = not UserArgs.args.has("--oldaastation")
const STATION_BACK: = 34.0
const STATION_SAFE: = 95.0
const STATION_STEP: = 26.0
const STATION_STEPS: = 4
const STATION_CALM: = 60.0



const STATION_PIT_SLACK: = 32.0



const SLIDE_BACK: = 2.4
const SLIDE_T: = 1.3

const CRADLE_ARC: = deg_to_rad(30.0)

enum State{SEARCH, REARM}

static var enabled: = not UserArgs.args.has("--noairdefence")





static var first_on: bool = not UserArgs.args.has("--oldkubfirst")
const REFINE_T: = 2.4


static var stage_hold: = false

var veh: Vehicle = null
var game: Node = null
var spec: Dictionary = {}
var rounds: = 0


var target = null
var state: = State.SEARCH

var fired: = 0
var locks: = 0

var lock_k: = 0.0

var _turret: Node3D = null
var _elev: Node3D = null
var _radar: Node3D = null
var _tracker: Marker3D = null
var _tubes: Array[Marker3D] = []
var _rails: Array[Node3D] = []
var _rail_shown: Array[bool] = []
var _yaw: = 0.0
var _pitch: = TRAVEL_ELEV
var _radar_yaw: = 0.0
var _radar_dir: = 1.0
var _look_t: = 0.0
var _lock_t: = 0.0
var _salvo_left: = 0
var _salvo_t: = 0.0
var _next_ok: = 0.0
var _flying: Array[SamMissile] = []
var _idle_t: = 0.0
var _rearm_t: = 0.0
var _depot: = Vector3.INF
var _back_to: = Vector3.INF
var _station_t: = 2.0

var _back_n: = 0
var _calm_t: = -1000000000.0
var _clock: = 0.0


var _rail_rest: Array[Vector3] = []
var _slide_t: Array[float] = []

var _slewing: = false

var _locked_id: = 0
var _locked_at: = -1.0


func setup(v: Vehicle, g: Node, model: Node3D) -> void :
	veh = v
	game = g
	spec = SamHull.spec_of(Game.faction_of(v.team))
	rounds = int(spec["rounds"])


	_yaw = float(spec.get("stow_yaw", 0.0))
	_pitch = float(spec.get("travel_elev", TRAVEL_ELEV))
	_turret = v._turret
	if _turret == null and model != null:
		_turret = model.find_child("Turret", true, false) as Node3D
	if _turret == null:
		push_warning("%s has no Turret -- re-run %s" % [v.name, spec["bake"]])
		return
	_elev = _turret.get_node_or_null(String(spec["elevator"])) as Node3D
	_radar = _turret.get_node_or_null("Radar") as Node3D
	if _elev != null:
		for n: String in spec["tubes"]:
			var m: = _elev.get_node_or_null(n) as Marker3D
			if m != null:
				_tubes.append(m)
		for n: String in spec["rails"]:
			var r: = _elev.get_node_or_null(n) as Node3D
			if r != null:
				_rails.append(r)
				_rail_shown.append(true)
				_rail_rest.append(r.position)
				_slide_t.append(0.0)


	_tracker = Marker3D.new()
	_tracker.name = "Tracker"
	_tracker.position = Vector3(0.0, 1.4, -0.6)
	_turret.add_child(_tracker)
	_apply()



func _pivot_world() -> Vector3:
	if _elev != null:
		return _elev.global_position
	return _turret.global_position if _turret != null else veh.global_position



func tracker() -> Node3D:
	return _tracker


func tick(delta: float) -> void :
	_clock += delta
	if _turret == null:
		return
	if veh.dead:
		return
	_prune()
	_look_t -= delta
	if _look_t <= 0.0:
		_look_t = LOOK_EVERY
		_pick()
	if state == State.REARM:
		target = null
		_tick_rearm(delta)
	elif target != null:
		_track(delta)
	else:
		_lock_t = 0.0
		_locked_id = 0
		_stow(delta)
	_tick_salvo(delta)
	if state == State.SEARCH and rounds <= 0 and _salvo_left <= 0:
		_begin_rearm()
	if not veh.player and state == State.SEARCH:
		_tick_station(delta)
	_spin_radar(delta)
	_tick_slides(delta)
	lock_k = clampf(_lock_t / maxf(float(spec["lock"]), 0.01), 0.0, 1.0)
	_apply()






func _valid(v) -> bool:
	return AirTarget.hostile(v, veh.team)


func _in_envelope(v) -> bool:
	var d: = veh.global_position.distance_to(v.global_position)
	return d <= float(spec["reach"]) and d >= float(spec["min_range"])


func _pick() -> void :
	if not enabled or (rounds <= 0 and _salvo_left <= 0) or state == State.REARM:
		target = null
		return
	var eye: = _tracker.global_position

	var ordered = veh.attack_hull
	if _valid(ordered) and _in_envelope(ordered) and veh._sees_air(eye, ordered):
		if ordered != target:
			_lock_t = 0.0
		target = ordered
		return

	if _valid(target) and _in_envelope(target) and veh._sees_air(eye, target):
		return
	var best = null
	var best_d: = INF
	for v in AirTarget.all(game, veh.team):
		if not _in_envelope(v):
			continue
		var d: = veh.global_position.distance_squared_to(v.global_position)
		if d < best_d and veh._sees_air(eye, v):
			best = v
			best_d = d
	if best != target:
		_lock_t = 0.0
	target = best


func _prune() -> void :
	var i: = _flying.size() - 1
	while i >= 0:
		if not is_instance_valid(_flying[i]) or not _flying[i].flying:
			_flying.remove_at(i)
		i -= 1
	if target != null and not _valid(target):
		target = null




func _track(delta: float) -> void :
	_idle_t = 0.0
	var pivot: = _pivot_world()
	var aim: Vector3 = target.air_centre()
	var tv: = AirTarget.velocity(target)
	var ms: Dictionary = SamMissile.SPEC[int(spec["missile"])]
	var tof: = pivot.distance_to(aim) / (float(ms["v_max"]) * 0.7)
	var lead: = aim + tv * tof
	var to: = lead - pivot
	var hull_yaw: = _hull_yaw()
	var want_yaw: = wrapf(atan2( - to.x, - to.z) - hull_yaw, - PI, PI)
	var flat: = Vector2(to.x, to.z).length()
	var want_pitch: = clampf(atan2(to.y, flat) + LOFT, float(spec["elev_min"]), 
		float(spec["elev_max"]))
	var off: = wrapf(want_yaw - _yaw, - PI, PI)
	var trav: = float(spec["traverse"]) * delta
	var pitch_to: = want_pitch





	var clear: = float(spec.get("clear_elev", 0.0))
	if clear > 0.0:
		if absf(off) > LAY_TOL * 3.0:
			_slewing = true
		elif absf(off) < LAY_TOL:
			_slewing = false
		if _slewing and _over_cradle():
			pitch_to = maxf(want_pitch, clear)
			if _pitch < clear - 0.001:
				trav = 0.0
	_yaw = wrapf(_yaw + clampf(off, - trav, trav), - PI, PI)
	_pitch = move_toward(_pitch, pitch_to, float(spec["elev_rate"]) * delta)
	var on: = absf(wrapf(want_yaw - _yaw, - PI, PI)) < LAY_TOL\
	and absf(want_pitch - _pitch) < LAY_TOL
	if on and _may_fire():
		var was: = _lock_t
		_lock_t += delta
		if was < float(spec["lock"]) and _lock_t >= float(spec["lock"]):
			locks += 1
			_note_lock()
			if game != null and "audio" in game and game.audio != null:
				game.audio.play("ui_tick", _tracker.global_position, 1.6, -6.0)
	else:
		_lock_t = maxf(0.0, _lock_t - delta * 2.0)
	if _lock_t >= float(spec["lock"]) and _salvo_left <= 0 and _may_fire():
		_salvo_left = mini(int(spec["salvo"]), rounds)
		_salvo_t = 0.0



func _note_lock() -> void :
	var id: int = (target as Object).get_instance_id() if target != null else 0
	if id != _locked_id:
		_locked_id = id
		_locked_at = _clock




func fresh_now() -> float:
	if target == null or _locked_at < 0.0 or (target as Object).get_instance_id() != _locked_id:
		return 1.0
	return clampf(1.0 - (_clock - _locked_at) / REFINE_T, 0.0, 1.0)





func _may_fire() -> bool:
	if rounds <= 0 or state != State.SEARCH or not enabled or target == null\
	or stage_hold:
		return false
	if _clock < _next_ok:
		return false
	for m in _flying:
		if is_instance_valid(m) and m.target == target:
			return false
	return _in_envelope(target)


func _tick_salvo(delta: float) -> void :
	if _salvo_left <= 0:
		return
	_salvo_t -= delta
	if _salvo_t > 0.0:
		return
	if target == null or rounds <= 0:
		_salvo_left = 0
		return
	_launch()
	_salvo_left -= 1
	_salvo_t = float(spec["salvo_gap"])
	if _salvo_left <= 0:
		_lock_t = 0.0
		_next_ok = _clock + float(spec["follow_up"])


func _stow(delta: float) -> void :
	_idle_t += delta
	if _idle_t < STOW_T:
		return
	if not spec.has("stow_yaw"):
		_yaw = move_toward(_yaw, 0.0, float(spec["traverse"]) * 0.5 * delta)
		_pitch = move_toward(_pitch, TRAVEL_ELEV, float(spec["elev_rate"]) * 0.5 * delta)
		return



	var off: = wrapf(float(spec["stow_yaw"]) - _yaw, - PI, PI)
	var trav: = float(spec["traverse"]) * 0.5 * delta
	var rate: = float(spec["elev_rate"]) * 0.5 * delta
	var clear: = float(spec.get("clear_elev", 0.0))
	if absf(off) > deg_to_rad(0.25):
		_pitch = move_toward(_pitch, clear, rate)
		if not (_over_cradle() and _pitch < clear - 0.001):
			_yaw = wrapf(_yaw + clampf(off, - trav, trav), - PI, PI)
		return
	_pitch = move_toward(_pitch, float(spec.get("travel_elev", TRAVEL_ELEV)), rate)




func _over_cradle() -> bool:
	return spec.has("stow_yaw")\
	and absf(wrapf(_yaw - float(spec["stow_yaw"]), - PI, PI)) < CRADLE_ARC


func _spin_radar(delta: float) -> void :
	if _radar == null:
		return
	if not bool(spec["radar_tracks"]):

		_radar_yaw = wrapf(_radar_yaw + float(spec["radar_rate"]) * delta, - PI, PI)
		return
	if target != null and state == State.SEARCH:

		var to: Vector3 = target.air_centre() - _radar.global_position
		var want: = wrapf(atan2( - to.x, - to.z) - _hull_yaw() - _yaw, - PI, PI)
		_radar_yaw = move_toward(_radar_yaw, want, float(spec["radar_rate"]) * 1.6 * delta)
		return

	_radar_yaw += _radar_dir * float(spec["radar_rate"]) * delta
	if absf(_radar_yaw) > deg_to_rad(75.0):
		_radar_dir = - signf(_radar_yaw)
		_radar_yaw = clampf(_radar_yaw, - deg_to_rad(75.0), deg_to_rad(75.0))


func _hull_yaw() -> float:
	var z: = veh.global_basis.z
	return atan2(z.x, z.z)


func _apply() -> void :
	if _turret != null:
		_turret.rotation.y = _yaw
		veh._turret_yaw = _yaw
	if _elev != null:
		_elev.rotation.x = _pitch
	if _radar != null:
		_radar.rotation.y = _radar_yaw
	_net_back()









const NET_BACK_FROM: = deg_to_rad(2.0)
const NET_BACK_ELEV: = deg_to_rad(14.0)
var _net_pit = null


func _net_back() -> void :
	if veh == null or not is_instance_valid(veh):
		return
	var p: TankPit = veh._pose_pit()
	if p != null:
		var up: = _pitch - float(spec.get("travel_elev", TRAVEL_ELEV)) - float(spec.get("net_back_from", NET_BACK_FROM))
		p.roll_net(up / float(spec.get("net_back_elev", NET_BACK_ELEV)))
		_net_pit = p
	elif _net_pit != null:

		if is_instance_valid(_net_pit):
			_net_pit.roll_net(0.0)
		_net_pit = null




func _launch() -> void :
	if _elev == null:
		return
	var dir: = - _elev.global_basis.z.normalized()
	var from: = Vector3.ZERO
	var venturi: = Vector3.ZERO
	if not _tubes.is_empty():
		var mk: = _tubes[fired % _tubes.size()]
		from = mk.global_position + dir * 0.25
		venturi = mk.global_position - dir * float(spec["tube_len"])
	elif not _rails.is_empty():
		var i: = _rail_shown.find(true)
		if i < 0:
			rounds = 0
			return
		_rail_shown[i] = false
		var r: = _rails[i]
		r.visible = false
		_seat(i)



		from = r.global_position + dir * float(spec.get("rail_lead", 0.9))
		venturi = r.global_position - dir * float(spec.get("rail_tail", 1.3))
	else:
		from = _pivot_world() + dir * 1.5
		venturi = _pivot_world() - dir * 1.0
	var m: = SamMissile.new()
	game.add_child(m)
	m.launch(game, veh, veh.team, int(spec["missile"]), from, dir, target, _tracker)

	if first_on:
		m.fresh = fresh_now()
	if UserArgs.args.has("--samdebug"):
		print("[aad] %s launch from %v (hull %v, %.1f m off) dir %v yaw %.0f pitch %.0f -> target %v"
			%[veh.name, from, veh.global_position, from.distance_to(veh.global_position), dir, 
			rad_to_deg(_yaw), rad_to_deg(_pitch), target.global_position])
	_flying.append(m)
	rounds -= 1
	fired += 1
	launch_fx(from, venturi, dir)
	if game.has_method("on_sound"):
		game.on_sound(null, from, Game.Sfx.SAM)






func launch_fx(from: Vector3, venturi: Vector3, dir: Vector3) -> void :
	var deck: = veh.global_position.y



	if bool(spec.get("heavy_launch", false)) and SamLaunchFX.enabled:
		SamLaunchFX.fire(game, veh, from, venturi, dir, deck)
		var heavy: Vector2 = spec["launch_rock"]
		veh.ride_kick(heavy.x, heavy.y * signf(veh.global_basis.x.dot(dir)))
		return
	BackblastFX.fire(game, from, venturi, dir, deck)


	if game.has_method("spawn_gun_smoke"):
		game.spawn_gun_smoke(from, dir, 12, 2.4, 9.0)
		game.spawn_gun_smoke(venturi, - dir, 10, 2.0, 7.0)
	var back: = Vector3( - dir.x, 0.0, - dir.z)
	back = back.normalized() if back.length_squared() > 0.0001 else veh.global_basis.z
	if game.has_method("spawn_dust"):
		var tint: Color = game.ground_dust_tint() if game.has_method("ground_dust_tint")\
		else Color(0.66, 0.58, 0.46, 0.0)
		tint = Color(tint.r * 0.8, tint.g * 0.8, tint.b * 0.8, 0.0)
		var seat: = Vector3(venturi.x, deck + 0.25, venturi.z)
		game.spawn_dust(seat, back, 10, 1.5, 1.8, tint)
		game.spawn_dust(veh.global_position + back * 2.5 + Vector3.UP * 0.2, 
			back, 6, 1.1, 1.4, tint)
	var rock: Vector2 = spec["launch_rock"]
	veh.ride_kick(rock.x, rock.y * signf(veh.global_basis.x.dot(dir)))
	if game.has_method("kick_camera"):
		game.kick_camera(from, 0.22)




func net_launched(from: Vector3, dir: Vector3) -> void :
	if _turret == null:
		return
	var venturi: = from - dir * (float(spec["tube_len"]) + 0.25)
	if not _rails.is_empty():
		var best: = -1
		var best_d: = INF
		for i in _rails.size():
			if not _rail_shown[i]:
				continue
			var d: = _rails[i].global_position.distance_to(from)
			if d < best_d:
				best_d = d
				best = i
		if best >= 0:
			_rail_shown[best] = false
			_rails[best].visible = false
			_seat(best)
			venturi = _rails[best].global_position - dir * float(spec.get("rail_tail", 1.3))
	launch_fx(from, venturi, dir)





func _seat(i: int) -> void :
	if i < 0 or i >= _rails.size():
		return
	_slide_t[i] = 0.0
	_rails[i].position = _rail_rest[i]




func _start_slide(i: int) -> void :
	if i < 0 or i >= _rails.size():
		return
	_slide_t[i] = SLIDE_T
	_rails[i].position = _rail_rest[i] + Vector3(0.0, 0.0, SLIDE_BACK)



func _tick_slides(delta: float) -> void :
	for i in _slide_t.size():
		if _slide_t[i] <= 0.0:
			continue
		_slide_t[i] = maxf(0.0, _slide_t[i] - delta)
		var k: = 1.0 - _slide_t[i] / SLIDE_T
		_rails[i].position = _rail_rest[i] + Vector3(0.0, 0.0, SLIDE_BACK * (1.0 - k) * (1.0 - k))


func _begin_rearm() -> void :
	state = State.REARM
	target = null
	_lock_t = 0.0
	_locked_id = 0
	_rearm_t = float(spec["reload_time"])
	_depot = Vector3.INF
	_back_to = Vector3.INF




func _supply_near() -> Object:
	var cfg = game.get("cfg")
	var net = game.get("supply")
	if net == null or cfg == null or not cfg.has_supply_economy():
		return self
	var best: Object = null
	var best_d: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != veh.team or not f.built:
			continue
		var d: = veh.global_position.distance_to(f.global_position)
		if d <= REARM_NEAR + Fob.PAD * 0.5 and d < best_d:
			best = f
			best_d = d
	if best != null:
		return best
	for v: Vehicle in game.vehicles:
		if v != veh and not v.dead and v.team == veh.team and v.kind == Vehicle.Kind.AMMO\
		and veh.global_position.distance_to(v.global_position) <= TRUCK_NEAR:
			return v
	return null



func sandbox_fill() -> void :
	var full: = int(spec["rounds"])
	if rounds >= full and state != State.REARM:
		return
	rounds = full
	for i in _rails.size():
		_rail_shown[i] = true
		_rails[i].visible = true
	if state == State.REARM:
		var src: = _supply_near()
		if src is Fob:
			(src as Fob).leave_reload_line(self)
		if _depot != Vector3.INF:
			veh.stop()
			_depot = Vector3.INF
		state = State.SEARCH


func _tick_rearm(delta: float) -> void :
	_stow(delta)
	var src: = _supply_near()
	if src == null:

		if _depot == Vector3.INF:
			_depot = _nearest_base()
			if _depot == Vector3.INF:
				return
			_back_to = veh.global_position
			veh.order_to(_depot)
		elif not veh.has_orders():
			veh.order_to(_depot)
		return
	if src is Fob and not (src as Fob).reload_turn(self, float(spec["reload_crates"])):


		return
	if _depot != Vector3.INF:
		veh.stop()
		_depot = Vector3.INF
	var before: = _rearm_t
	_rearm_t -= delta

	if not _rails.is_empty():
		var per: = float(spec["reload_time"]) / float(_rails.size())
		var had: = int(floor((float(spec["reload_time"]) - before) / per))
		var now: = int(floor((float(spec["reload_time"]) - _rearm_t) / per))
		if now > had:
			var i: = _rail_shown.find(false)
			if i >= 0:
				_rail_shown[i] = true
				_rails[i].visible = true
				_start_slide(i)
				if game.has_method("on_sound"):
					game.on_sound(null, _rails[i].global_position, Game.Sfx.RELOAD, false)
	if _rearm_t > 0.0:
		return
	if src is Fob:
		(src as Fob).deliver( - float(spec["reload_crates"]))
		(src as Fob).leave_reload_line(self)
	rounds = int(spec["rounds"])
	for i in _rails.size():
		_rail_shown[i] = true
		_rails[i].visible = true
	state = State.SEARCH
	if game.has_method("on_sound"):
		game.on_sound(null, veh.global_position, Game.Sfx.RESUPPLY)
	if _back_to != Vector3.INF and veh.global_position.distance_to(_back_to) > 8.0:
		veh.order_to(_back_to)
	_back_to = Vector3.INF


func _nearest_base() -> Vector3:
	var net = game.get("supply")
	if net == null:
		return Vector3.INF
	var best: = Vector3.INF
	var best_d: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != veh.team or not f.built:
			continue
		var d: = veh.global_position.distance_to(f.global_position)
		if d < best_d:
			best_d = d
			best = f.global_position
	if best == Vector3.INF:
		return best

	var off: = veh.global_position - best
	off.y = 0.0
	off = off.normalized() if off.length_squared() > 1.0 else Vector3.FORWARD
	return best + off * (Fob.PAD * 0.5 + 6.0)







func _tick_station(delta: float) -> void :
	_station_t -= delta
	if _station_t > 0.0:
		return
	_station_t = STATION_EVERY
	var cfg = game.get("cfg")
	if cfg == null or cfg.mode != MatchConfig.Mode.RTS or veh.has_orders():
		return
	if back_on:
		_step_back()
	var spot: = station_spot()
	if spot == Vector3.INF:
		return
	if veh.global_position.distance_to(spot) > (STATION_PIT_SLACK if veh.pit != null else STATION_SLACK):
		var free: Vector3 = game._free_vehicle_spot(spot, [] as Array[Vector3])\
		if game.has_method("_free_vehicle_spot") else spot
		veh.order_to(free)




func station_spot() -> Vector3:
	var fl: = _front_line()
	if fl.is_empty():
		return Vector3.INF
	var fwd: Vector3 = fl[0]
	var toward: Vector3 = fl[1]
	if not back_on:
		return fwd + toward * STATION_OUT
	return _on_map(fwd - toward * (STATION_BACK + float(_back_n) * STATION_STEP))




func _front_line() -> Array:
	var net = game.get("supply")
	if net == null:
		return []

	var enemy: Vector3 = game.enemy_home(veh.team) if (veh.team <= 1 or Game.three_sides) else Vector3.ZERO
	var fwd: = Vector3.INF
	var fwd_d: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != veh.team or not f.built:
			continue
		var d: = f.global_position.distance_to(enemy)
		if d < fwd_d:
			fwd_d = d
			fwd = f.global_position
	if fwd == Vector3.INF:
		return []
	var toward: = enemy - fwd
	toward.y = 0.0
	toward = toward.normalized() if toward.length_squared() > 1.0 else Vector3.FORWARD
	return [fwd, toward]



func _on_map(p: Vector3) -> Vector3:
	var arena = game.get("arena")
	var half: float = float(arena.half) - 12.0 if arena != null else INF
	return Vector3(clampf(p.x, - half, half), 0.0, clampf(p.z, - half, half))




func _step_back() -> void :
	var fl: = _front_line()
	if fl.is_empty():
		return
	var fwd: Vector3 = fl[0]
	var toward: Vector3 = fl[1]
	var need: = 0
	while need < STATION_STEPS and _spot_hot(_on_map(fwd - toward * (STATION_BACK + float(need) * STATION_STEP))):
		need += 1
	if need > _back_n:
		_back_n = need
		_calm_t = _clock
	elif need < _back_n and _clock - _calm_t > STATION_CALM:
		_back_n -= 1
		_calm_t = _clock




func _spot_hot(at: Vector3) -> bool:
	var cmd = game.get("rts_commander")
	if cmd == null or veh == null:
		return false
	if float(cmd.threat_at(cmd.intel(veh.team), at, STATION_SAFE)) >= 1.0:
		return true
	for h in cmd._pic(veh.team).hull_list():
		var hd: Dictionary = h
		if bool(hd.get("heli", false)) or int(hd.get("team", -1)) == veh.team:
			continue
		var k: = int(hd.get("kind", -1))
		if k >= 0 and k < Vehicle.ROLE.size() and int(Vehicle.ROLE[k]) in [Vehicle.Kind.TRUCK, Vehicle.Kind.AMMO, 
				Vehicle.Kind.RADAR, Vehicle.Kind.EXCAVATOR]:
			continue
		if (hd.at as Vector3).distance_to(at) <= STATION_SAFE:
			return true
	return false






func net_pack(b: StreamPeerBuffer) -> void :
	b.put_half(_pitch)
	b.put_half(_radar_yaw)
	var mask: = 0
	for i in _rail_shown.size():
		if _rail_shown[i]:
			mask |= 1 << i
	b.put_u8(clampi(rounds, 0, 15) | (mask << 4))
	b.put_u8(int(clampf(lock_k, 0.0, 1.0) * 255.0) if state == State.SEARCH else 0)


static func net_unpack(b: StreamPeerBuffer) -> Dictionary:
	var st: = {}
	st[&"aelev"] = b.get_half()
	st[&"aradar"] = b.get_half()
	var rb: = b.get_u8()
	st[&"arounds"] = rb & 15
	st[&"arails"] = rb >> 4
	st[&"alock"] = b.get_u8() / 255.0
	return st


func net_apply(a: Dictionary, bd: Dictionary, tt: float) -> void :
	_pitch = lerpf(float(a[&"aelev"]), float(bd[&"aelev"]), tt)
	_radar_yaw = lerp_angle(float(a[&"aradar"]), float(bd[&"aradar"]), tt)
	rounds = int(bd[&"arounds"])
	lock_k = float(bd[&"alock"])
	var mask: = int(bd[&"arails"])
	for i in _rails.size():
		var shown: = (mask & (1 << i)) != 0
		if shown != _rail_shown[i]:
			_rail_shown[i] = shown
			_rails[i].visible = shown

			if shown:
				_start_slide(i)
			else:
				_seat(i)


func net_tick(delta: float) -> void :
	if _elev != null:
		_elev.rotation.x = _pitch
	if _radar != null:
		_radar.rotation.y = _radar_yaw
	_net_back()
	_tick_slides(delta)
