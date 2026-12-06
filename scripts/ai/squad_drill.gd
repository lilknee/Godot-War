class_name SquadDrill
extends RefCounted

















const SQUAD_FORMATION: = preload("res://scripts/ai/squad_formation.gd")



const MECH: = preload("res://scripts/ai/mech_assault.gd")


const MECH_SQUAD: = preload("res://scripts/ai/mech_squad.gd")

const ENGINEER_SQUAD: = preload("res://scripts/units/engineer_squad.gd")
const CARRIER_DRIVE: = preload("res://scripts/vehicles/carrier_drive.gd")

const SQUAD_HULLS: = preload("res://scripts/ai/squad_hulls.gd")


const FRONT_SIGHT: = preload("res://scripts/modes/front_line_sight.gd")

const FAR_FIRE: = preload("res://scripts/ai/far_fire.gd")

const CROSSING_FILE: = preload("res://scripts/ai/crossing_file.gd")

const HZ: = 8.0


const TRAIL_STEP: = 1.0
const TRAIL_MAX: = 72

const ARRIVE: = 3.2

const ARRIVE_STALLED: = 11.0
const STALL_FIRM: = 3.0

const NO_PROGRESS: = 8.0

static var way_progress_on: bool = not UserArgs.args.has("--oldnoprogress")
















static var out_on: bool = not UserArgs.args.has("--oldsquadout")

const DESCENT_GAIN: = 0.7

const ROUTE_WAIT: = 1.5



const PACE_PLAYER: = 3.05
const PACE_AI: = 3.9


const LAG_EASE: = 3.0
const LAG_WALK: = 12.0





const PACE_RATE: = 0.9




const LAG_GRACE: = 3.0









const DRIFT: = 1.1
const DRIFT_K: = 1.2
const DRIFT_ACC: = 1.6


const DRIFT_FROM: = 8.0


const LAG_IGNORE: = 28.0


const SLACK: = 6.0
const SLACK_HARD: = 3.5


const FREE_R: = 10.0
const FREE_MIN: = 2.2
const FREE_SLACK: = 5.0

var _free: = {}
var _free_men: = {}


const AI_HAND_BACK: = 30.0

const FIRM_COVER: = 3.6


const TRENCH_REACH: = 7.0
const TRENCH_REACH_MAN: = 1.6
const TRENCH_REACH_MAX: = 20.0


const BAY_STEP: = 6.0


const KEEP_AT: = 2.5




const TRENCH_THERE: = 30.0


const JOIN_REACH: = 14.0


const JOIN_BEHIND: = 3.0
const JOIN_LANE: = 2.4



const MOUNT_FAR: = 140.0

const DISMOUNT_SHORT: = 42.0
const ENEMY_NEAR_DROP: = 110.0


const PICKUP_FAR: = 30.0
const PICKUP_SHORT: = 10.0


const BOARD_FAR: = 60.0

const BOARD_MAX: = 28.0
















static var ride_keep_on: bool = not UserArgs.args.has("--oldridekeep")








static var stay_aboard_on: bool = not UserArgs.args.has("--oldstayaboard")

var _sat_cmd: = Vector3.INF
const STAY_STALL_NEAR: = 45.0


const PARKED_NEAR: = 50.0



const PARKED_FRESH: = 4.0
var _near_buf: Array = []

const PARKED_LOOK: = 0.5
var _parked_t: = - INF


var _mounting: = false

static var stayed_in: = 0
static var parked_out: = 0








static var till_told_on: bool = not UserArgs.args.has("--oldtilltold")


static var parked_fight_on: bool = not UserArgs.args.has("--oldparkedfight")

const FIGHT_S: = 3.0
var _hullfight_t: = INF
var _out_contact: = false
const REST_SPEED: = 0.8
const REST_S: = 1.5
const SHOT_S: = 8.0

var _rest_hull = null
var _rest_hp: = 0.0
var _rest_men: = {}
var _rest_moved_t: = - INF
var _rest_hit_t: = - INF

static var kept_driving: = 0

const BOARD_LONG: = 90.0

const FETCH_MAX: = 400.0

const FETCH_N: = 3

const FETCH_CLEAR: = 60.0

const THROUGH_HOLD: = 25.0



const DRIVE_STALL: = 12.0
const DRIVE_STALL_M: = 3.0

const WALKIN_STUCK: = 10.0

const RIDE_HURT: = 0.62
const RIDE_THREAT: = 70.0

const DROP_NEAR: = 9.0

const HULL_BEHIND: = 13.0
const HULL_SIDE: = 6.5
const HULL_REORDER: = 1.5
const HULL_MOVE: = 5.0


const CHEER_WALK: = 9.0
const CHEER_STAND: = 1.15
const CHEER_QUIET: = 3.5
const CHEER_WINDOW: = 22.0


const TOUCH_NEAR: = 1.25



static var formations_on: = not UserArgs.args.has("--noformations")

static var fx_on: = not UserArgs.args.has("--nosquadfx")





static var team_shapes_on: = not UserArgs.args.has("--noteamshapes")


static var cheer_always: = UserArgs.args.has("--cheertest")














static var fight_on: = not UserArgs.args.has("--oldsquadhalt")




















static var stop_on: = not UserArgs.args.has("--oldattackmove")


const FIGHT_STALL: = 45.0

const FIGHT_PROGRESS: = 10.0




const FIGHT_NEAR: = 40.0






const WARY_S: = 15.0
static var wary_on: = not UserArgs.args.has("--nowary")












static var attack_fights_on: = not UserArgs.args.has("--oldattackpush")























static var level_on: = not UserArgs.args.has("--oldtrenchposts")


const DECK_OFF: = 1.0
const LINE_NEAR: = 3.0


var _left_lines: = {}

enum Ride{NONE, BOARD, DRIVE, OFF}
const RIDE_NAME: = ["--", "MOUNTING", "MOUNTED", "DISMOUNTING"]

var sq: Squad = null

var shape: int = SQUAD_FORMATION.Shape.WEDGE
var spacing: = SQUAD_FORMATION.OPEN

var heading: = Vector3.FORWARD

var end_face: = Vector3.ZERO

var firm: = false

var slots: = {}


var _layout: = PackedInt32Array()
var ride: int = Ride.NONE
var ride_hull: Vehicle = null

var _cache: = {}


var _cache_lp: = Vector3.INF



var _rel: = {}
var _relv: = {}


var _step_frame: = 0

var _marched: = false

var _marching_now: = false




var _end: = {}
var _end_at: = Vector3.INF
var _end_face: = Vector3.ZERO
var _end_leader = null

var _march_t: = -99.0


var _joining: = {}


var _fighting: = {}


var _push: = false


var _fight_t: = 0.0
var _fight_mark: = INF

var _contact_t: = - INF

static var stall_pushes: = 0


var _posted: = {}


var _drill_word: = {}


var _kept_alone: = {}
var _trail: = PackedVector3Array()
var _trail_leader = null
var _t: = 0.0
var _acc: = 0.0
var _shape_t: = -99.0
var _width_t: = 0.0
var _width: = SQUAD_FORMATION.PROBE * 2.0
var _deal_key: = 0
var _pace: = PACE_PLAYER
var _lag: = 0.0
var _stall_t: = 0.0
var _best_d: = INF

var _best_way: = INF

var _best_h: = INF
var _no_progress_t: = 0.0

var whole_way: = -1

var whole_ways: = 0
var gave_ups: = 0
var _hull_t: = 0.0
var _hull_at: = {}


var _to_point: = {}












static var hull_join_on: = not UserArgs.args.has("--oldhulljoin")
const HULL_FAR: = 45.0

var hull_alone: = {}
var _ride_since: = 0.0
var _drive_t: = 0.0
var _ride_to: = Vector3.INF

var _out_t: = - INF



var _mech_drop: = Vector3.INF
var _mech_drop_t: = - INF
var _mech_since: = - INF
var _mech_side: = 0.0
var _mech_post: = {}
var _mech_post_t: = {}



const MECH_REDROP: = 4.0
const MECH_FIGHT: = 120.0
const MECH_POST_KEEP: = 6.0
var _ride_men: Array = []


var through: = false
var _fetches: = 0
var _held_t: = - INF
var _drive_from: = Vector3.INF
var _drive_best_t: = 0.0
var _walkin_n: = 0
var _walkin_t: = 0.0
var _deeds: = -1
var _was_contact: = false
var _fight_downs: = 0
var _quiet_since: = -1.0
var _cheered: = false

var _pair: Array = []
var _said_shape: = -1
var _said_at: = -99.0


var net_marching: = false

var marches: = 0
var firms: = 0
var rides: = 0
var cheers: = 0
var touches: = 0


func _init(owner: Squad) -> void :
	sq = owner


func _now() -> float:
	return SimClock.ms() / 1000.0




func tick(delta: float) -> void :
	_acc += delta
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0 / HZ
	var dt: = _acc
	_acc = 0.0
	if sq == null or not is_instance_valid(sq) or sq.medical:
		return


	if sq.formed and sq.alive().is_empty() and _nobody_down():
		sq.formed = false
		sq.callsign = 0
		sq.hulls.clear()
		_end_ride(false)
		return
	_serve(dt)
	_cohesion_effects()
	if not formations_on:
		_rides(dt)
		return
	var L = sq.leader
	if L == null or not is_instance_valid(L) or L.body == null or L.body.dead:
		_marching_now = false
		return
	if _trail_leader != L:
		_trail_leader = L
		_trail.clear()
		_deal_key = 0


		if not _end.is_empty() and not firm and sq.cmd == Squad.Cmd.MOVE:
			_plan_end(sq.cmd_at, _end_face)



	if stop_on and sq.cmd == Squad.Cmd.MOVE:
		if sq.in_contact():
			_contact_t = _now()
		elif _push:
			_push = false
			_fall_in()
	_marching_now = marching()
	_trail_step(L)
	_heading_step(L, dt)



	if marching():
		_shape_step(L)
		_deal_slots()
		if not _marched:
			_marched = true
			if not _joining.is_empty() or not _fighting.is_empty():
				_fall_in()
			_seed_rel(L)



			if stop_on:
				_push = false
				_best_d = INF
				_best_way = INF
				_best_h = INF
				_no_progress_t = 0.0
		_work_slots(L, dt)
	else:
		_marched = false
		if not _cache.is_empty():
			_cache.clear()
			_cache_lp = Vector3.INF
		_fight_clock(dt)
		_fight_on()
	_arrival(L, dt)
	_rides(dt)
	_hulls(dt)
	_fight_end()
	_door_touch()


	if not Net.puppet():
		ENGINEER_SQUAD.tick(sq, self)

	if not Net.puppet():
		MECH_SQUAD.tick(sq, self)







func marching() -> bool:
	if not formations_on or firm or sq == null or sq.medical:
		return false

	if _in_play():
		return false
	if ride == Ride.BOARD or ride == Ride.DRIVE:
		return false
	if sq.breach != Squad.Breach.NONE or sq.in_contact():
		return false


	if FAR_FIRE.section_fresh(sq):
		return false
	var L = sq.leader
	if L == null or not is_instance_valid(L) or L.body == null or L.body.dead\
	or L.body.downed or L.body.below or L.body.carrier != null or L.suspended\
	or sq.away(L):
		return false
	var c: = sq.cmd

	if c == Squad.Cmd.MOVE and wary():
		return false
	if c == Squad.Cmd.MOVE or c == Squad.Cmd.WITHDRAW:
		if sq.formed:
			return true
		return _approach(L)
	if c == Squad.Cmd.CAPTURE or Squad.storming(c):
		return _approach(L)
	return false






func _approach(L) -> bool:
	return not sq.there() and _flat(L.body.global_position, sq.cmd_at) > AI_HAND_BACK




func walks(m) -> bool:
	if not marching() or m == null or not is_instance_valid(m) or m.body == null:
		return false
	return not m.has_order() and not m.body.downed and m.body.carrier == null\
	and not m.body.below and not m.suspended




func walks_now(m) -> bool:
	return _marching_now and m != null and is_instance_valid(m) and m.body != null\
	and not m.has_order() and not m.body.downed and m.body.carrier == null\
	and not m.body.below and not m.suspended





func begin_move(at: Vector3, face: Vector3) -> void :
	firm = false
	through = false
	_mounting = false
	end_face = Vector3(face.x, 0.0, face.z)
	if end_face.length_squared() > 0.0001:
		end_face = end_face.normalized()
	else:
		end_face = Vector3.ZERO
	_stall_t = 0.0
	_best_d = INF
	_best_way = INF
	_best_h = INF
	_no_progress_t = 0.0
	marches += 1
	_march_t = _now()

	_pace = PACE_PLAYER if sq.player else PACE_AI
	var L = sq.leader
	var from: Vector3 = sq.centre()
	if L != null and is_instance_valid(L) and L.body != null:
		from = L.body.global_position
	var d: = Vector3(at.x - from.x, 0.0, at.z - from.z)
	if d.length() > 2.0:
		heading = d.normalized()
	elif end_face != Vector3.ZERO:
		heading = end_face
	_deal_key = 0




	var own_kept: = {}
	if orders_kept_on and sq._wp_popping:
		own_kept = _own_men()
		for m in sq.sent_alone:
			if is_instance_valid(m):
				own_kept[m] = true
	_kept_alone = own_kept
	_joining.clear()
	_fighting.clear()
	_posted.clear()
	_drill_word.clear()



	_push = sq.in_contact() and not (attack_fights_on and sq.attack_moving()\
	and Squad.fire_teams_on and Squad.team_bounds_on and sq.team_count >= 2)
	_fight_t = 0.0
	_fight_mark = INF


	_contact_t = - INF



	if SoldierBrain.DIRECT.hand > 0:
		SoldierBrain.DIRECT.release_squad(sq)

	var on_job: = OwnJob.keep(sq)
	sq.sent_alone.clear()
	for m in on_job:
		sq.sent_alone[m] = true
	for m in own_kept:
		sq.send_alone(m)
	hull_alone.clear()


	var keep: = _keep_ride(at, d.length())
	for m in sq.alive():
		if keep and m.body != null and ride_hull.bay.claimed.has(m.body):
			continue
		if on_job.has(m):
			continue
		if own_kept.has(m):
			continue
		m.clear_order(true)
	if keep:
		_ride_to = at
		_mech_drop = Vector3.INF
		_mech_drop_t = - INF
		_held_t = - INF
		_drive_from = Vector3.INF
		_drive_best_t = _now()
		if ride == Ride.DRIVE:
			_drive_t = _now()
			CARRIER_DRIVE.drive_to(ride_hull, _drop_point(), sq)
	else:
		_end_ride(false)



	if keep:
		pass
	elif _mech_on_foot(at):
		var hv: = _aboard_hull()
		if hv != null:
			hv.bay.unload(_threat_bearing())
	elif (d.length() > MECH_SQUAD.mount_far(sq, MOUNT_FAR) and (_now() - _out_t > _remount_gap()\
	or _long_order(d.length()))) or (aboard_ride_on and _aboard_hull() != null):
		_begin_ride(at)


	SQUAD_HULLS.ordered(self, at, end_face)


	_note_left_lines(at)

	_plan_end(at, end_face if end_face != Vector3.ZERO else heading)





	if ride == Ride.NONE and L != null and is_instance_valid(L)\
	and L.body != null and L.body.carrier == null and _there(L, at):
		go_firm()
		return

	_fight_on()




	if L != null and is_instance_valid(L) and L.body != null and marching():
		if _trail_leader != L:
			_trail_leader = L
			_trail.clear()
		_shape_step(L)
		_deal_slots()
		_seed_rel(L)
		_marched = true
		_marching_now = true
		_work_slots(L, 0.0)
	for m in sq.alive():
		m.march_now()








func begin_work(at: Vector3) -> void :
	firm = true
	firms += 1
	_stall_t = 0.0
	_best_d = INF
	_best_way = INF
	_best_h = INF
	_no_progress_t = 0.0
	_push = false
	_fight_t = 0.0
	_fight_mark = INF
	_joining.clear()
	_fighting.clear()
	_posted.clear()
	_drill_word.clear()
	_end.clear()
	_end_at = at
	_end_leader = sq.leader
	_end_ride(false)
	hull_alone.clear()
	_marched = false
	_marching_now = false
	if not _cache.is_empty():
		_cache.clear()
		_cache_lp = Vector3.INF







func _seed_rel(L) -> void :
	_rel.clear()
	_relv.clear()
	var lp: Vector3 = L.body.global_position
	for m in _hands():
		if m == L or m.body == null:
			continue
		var at: = _place_for(m)
		var here: Vector3 = m.body.global_position
		if _flat(here, at) < DRIFT_FROM:
			_rel[m] = Vector3(here.x - lp.x, 0.0, here.z - lp.z)
			_relv[m] = Vector3.ZERO






func _hands() -> Array:
	var out: Array = []
	for m in sq.alive():
		if not m.suspended and not sq.away(m):
			out.append(m)
	return out





func slot_world(m) -> Vector3:
	var have = _cache.get(m)
	if have != null:
		return have
	return _place_for(m)











func mark_now(m) -> Vector3:


	if _defile:
		var cp = _carrot.get(m)
		if cp != null:
			return (cp as Vector3) + mark_vel(m) * clampf(float(Engine.get_physics_frames() - _step_frame)\
			* Engine.time_scale / float(Engine.physics_ticks_per_second), 0.0, 0.25)
	var L = sq.leader
	var r = _rel.get(m)
	if r == null or L == null or not is_instance_valid(L) or L.body == null:
		var p = _cache.get(m)
		if p == null:
			return _place_for(m)
		if _cache_lp == Vector3.INF or L == null or not is_instance_valid(L) or L.body == null:
			return p
		var lp0: Vector3 = L.body.global_position
		return Vector3(p.x + lp0.x - _cache_lp.x, p.y, p.z + lp0.z - _cache_lp.z)


	var lp: Vector3 = L.body.global_position
	var age: = clampf(float(Engine.get_physics_frames() - _step_frame) * Engine.time_scale
		/ float(Engine.physics_ticks_per_second), 0.0, 0.25)
	var v: Vector3 = _relv.get(m, Vector3.ZERO)
	return Vector3(lp.x + r.x + v.x * age, lp.y, lp.z + r.z + v.z * age)



func mark_vel(m) -> Vector3:
	var L = sq.leader
	if L == null or not is_instance_valid(L) or L.body == null:
		return Vector3.ZERO

	if _defile:
		var tn = _tan.get(m)
		if tn != null:
			var lv: Vector3 = L.body.velocity
			return (tn as Vector3) * Vector2(lv.x, lv.z).length()
	var v: Vector3 = L.body.velocity
	var d: Vector3 = _relv.get(m, Vector3.ZERO)
	return Vector3(v.x + d.x, 0.0, v.z + d.z)




func end_spot(m) -> Vector3:
	var e = _end.get(m)
	if e == null:
		return Vector3.INF
	var slot: CoverPoint = e[1]
	if slot != null and is_instance_valid(slot) and slot.is_valid():
		return slot.position
	return e[0]



func sector_of(m) -> Vector3:
	var i: int = int(slots.get(m, 0)) if m != sq.leader else 0
	var n: = _hands().size()
	return SQUAD_FORMATION.sector(shape, i, n, end_face if firm and end_face != Vector3.ZERO\
	else heading)



func pace() -> float:
	return _pace



func slack() -> float:
	var s: = lerpf(SLACK, SLACK_HARD, float(sq.cohesion_level()) / 4.0)
	return maxf(s, FREE_SLACK) if sq.formation == SQUAD_FORMATION.Shape.FREEFORM else s




func halted() -> bool:
	var L = sq.leader
	if L == null or not is_instance_valid(L) or L.body == null:
		return true
	return not L.body.is_moving()


func _place_for(m) -> Vector3:
	var L = sq.leader
	if L == null or not is_instance_valid(L) or L.body == null:
		return m.body.global_position
	var lp: Vector3 = L.body.global_position
	if m == L:
		return lp
	var i: int = int(slots.get(m, 1))
	var off: = _off(shape, i, spacing)
	var p: = SQUAD_FORMATION.place(lp, heading, off)
	p.y = lp.y
	var mp: TacticalMap = m.map if m.map != null else null




	var depth: = float(i) * spacing * 0.72
	if mp != null and mp.covers(p) and mp.covers(lp):


		if _defile:
			return _trail_carrot(m, depth, lp.y)
		var back: = _trail_at(depth)

		if mp.is_solid_world(p) or not mp.walk_clear(back, p) or _over_line(p, lp) or _on_bank(p):
			p = back


			if _over_line(p, lp):
				p = lp
				for k in range(_trail.size() - 1, -1, -1):
					if _over_line(_trail[k], lp):
						break
					p = _trail[k]
	return p


func _work_slots(L, dt: = 0.0) -> void :

	_defile_step(L)
	_stepping = true
	_cache.clear()
	_cache_lp = L.body.global_position if L.body != null else Vector3.INF
	_step_frame = Engine.get_physics_frames()
	var lp: Vector3 = _cache_lp
	var mp: TacticalMap = L.map
	var lag: = 0.0
	var marching_now: = marching()
	for m in _hands():
		if m == L:
			continue
		var p: = _place_for(m)
		_cache[m] = p

		var raw: = Vector3(p.x - lp.x, 0.0, p.z - lp.z)
		var r = _rel.get(m)
		var v: Vector3 = _relv.get(m, Vector3.ZERO)
		if r == null:
			r = raw
			v = Vector3.ZERO
		else:
			var want: Vector3 = (raw - r) * DRIFT_K
			if want.length() > DRIFT:
				want = want.normalized() * DRIFT
			v = v.move_toward(want, DRIFT_ACC * dt)
			r += v * dt





			var at: Vector3 = lp + r
			if mp != null and mp.covers(at) and mp.is_solid_world(at):
				r = raw
				v = Vector3.ZERO
			elif _over_line(at, lp):
				r = raw
				v = Vector3.ZERO




			elif _defile or _on_bank(at):
				r = raw
				v = Vector3.ZERO
		_rel[m] = r
		_relv[m] = v
		if marching_now and walks(m):


			var gap: = _flat(m.body.global_position, lp + r)

			if _defile:
				gap = maxf(gap, float(_behind.get(m, 0.0)))
			if gap < LAG_IGNORE:
				lag = maxf(lag, gap - slack())
	_stepping = false
	_lag = lag
	var base: = PACE_PLAYER if sq.player else PACE_AI
	var want: = base


	if lag > LAG_EASE and _now() - _march_t > LAG_GRACE:
		want = lerpf(base, Soldier.WALK_SPEED, 
			clampf((lag - LAG_EASE) / (LAG_WALK - LAG_EASE), 0.0, 1.0))
	_pace = move_toward(_pace, want, PACE_RATE * dt)
	if L.body != null and L.state == SoldierBrain.State.ADVANCE and L.body.is_moving()\
	and marching_now and not L.has_order():
		L.body.move_speed = _pace


func _trail_step(L) -> void :
	var p: Vector3 = L.body.global_position
	if _trail.is_empty() or _flat(_trail[_trail.size() - 1], p) >= TRAIL_STEP:
		_trail.append(p)
		if _trail.size() > TRAIL_MAX:
			_trail.remove_at(0)




func _trail_at(depth: float) -> Vector3:
	var L = sq.leader
	var here: Vector3 = L.body.global_position
	var left: = depth
	var i: = _trail.size() - 1
	var at: = here
	while i >= 0 and left > 0.0:
		var q: Vector3 = _trail[i]
		var seg: = _flat(at, q)
		if seg >= left and seg > 0.0001:
			return at.lerp(q, left / seg)
		left -= seg
		at = q
		i -= 1
	return at - heading * maxf(left, 0.0)











const HEAD_LOOK: = 14.0
const HEAD_K: = 1.4
const HEAD_RATE: = 0.55


func _heading_step(L, dt: float) -> void :
	var want: = _look_dir(L)
	if want == Vector3.ZERO:
		return
	var ang: = heading.signed_angle_to(want, Vector3.UP)
	var turn: = clampf(ang * clampf(dt * HEAD_K, 0.0, 1.0), - HEAD_RATE * dt, HEAD_RATE * dt)


	if dt <= 0.0:
		turn = ang
	var h: = heading.rotated(Vector3.UP, turn)
	h.y = 0.0
	if h.length_squared() > 0.0001:
		heading = h.normalized()




func _look_dir(L) -> Vector3:
	var b = L.body
	var here: Vector3 = b.global_position
	var at: = here
	var left: = HEAD_LOOK
	var route: PackedVector3Array = b.path
	for i in range(b.path_index, route.size()):
		var q: Vector3 = route[i]
		var seg: = _flat(at, q)
		if seg >= left:
			at = at.lerp(q, left / maxf(seg, 0.0001))
			left = 0.0
			break
		left -= seg
		at = q
	if left > 0.0 and not firm and sq.cmd != Squad.Cmd.NONE:
		var on: = Vector3(sq.cmd_at.x - at.x, 0.0, sq.cmd_at.z - at.z)
		var n: = on.length()
		if n > 0.001:
			at += on / n * minf(left, n)
	var d: = Vector3(at.x - here.x, 0.0, at.z - here.z)
	if d.length() > 3.0:
		return d.normalized()
	var v: Vector3 = b.velocity
	v.y = 0.0
	return v.normalized() if v.length() > 0.6 else Vector3.ZERO


func _shape_step(L) -> void :
	var now: = _now()
	if now - _width_t > 1.0:
		_width_t = now
		_width = SQUAD_FORMATION.width(L.map, L.body.global_position, heading)
	var want: int = sq.formation
	if want == SQUAD_FORMATION.Shape.AUTO:
		want = SQUAD_FORMATION.auto_for(_width, shape)
		if want != shape and now - _shape_t < SQUAD_FORMATION.HOLD:
			want = shape
	if want != shape:
		shape = want
		_shape_t = now
		_deal_key = 0
		if marching() and now - _said_at > 9.0 and _said_shape != shape:
			_said_at = now
			_said_shape = shape
			_say(L, &"sq_file" if shape == SQUAD_FORMATION.Shape.FILE\
			or shape == SQUAD_FORMATION.Shape.STAGGERED else &"sq_spread")
	spacing = SQUAD_FORMATION.spacing_for(shape, _width)






func _deal_slots() -> void :
	var live: Array = _hands()
	var key: = live.size() * 7919 + shape
	var teams: = _teams_march()
	for m in live:
		key = hash([key, m.get_instance_id(), sq.team_index(m) if teams else -1])
	var L = sq.leader
	if L != null and is_instance_valid(L):
		key = hash([key, L.get_instance_id()])
	if key == _deal_key:
		return
	_deal_key = key

	_free_men.clear()
	slots = _deal(shape, spacing, heading)



func _deal(shp: int, spc: float, ahead: Vector3) -> Dictionary:
	var out: = {}
	var L = sq.leader
	if L == null or not is_instance_valid(L) or L.body == null:
		return out
	if shp == SQUAD_FORMATION.Shape.FREEFORM:
		if _free_men.is_empty() or not _free_fits(L):
			_take_free(L, ahead)
		return _free_men.duplicate()
	var men: Array = []
	for m in _hands():
		if m != L:
			men.append(m)
	var lp: Vector3 = L.body.global_position

	var pools: = _team_pools(men, L)
	_layout = PackedInt32Array()
	if pools.size() >= 2:
		for k in pools.size():
			_layout.append((pools[k] as Array).size() + (1 if k == 0 else 0))
	else:
		pools = [men]
	var i: = 1
	for pool: Array in pools:
		for _n in pool.size():
			var off: = _off(shp, i, spc)
			var at: = SQUAD_FORMATION.place(lp, ahead, off)
			var best = null
			var best_c: = INF
			for m in pool:
				if out.has(m):
					continue
				var c: float = m.body.global_position.distance_to(at)
				match int(m.body.cls.kind):
					SoldierClass.Kind.LMG:
						c -= absf(off.x) * 0.6
					SoldierClass.Kind.MEDIC:
						c += absf(off.x) * 0.5 - off.y * 0.2
					SoldierClass.Kind.MARKSMAN:
						c += off.y * 0.4
				if c < best_c:
					best_c = c
					best = m
			if best != null:
				out[best] = i
			i += 1
	return out




func _take_free(L, ahead: Vector3) -> void :
	_free.clear()
	_free_men.clear()
	_layout = PackedInt32Array()
	var lp: Vector3 = L.body.global_position
	var f: = Vector3(ahead.x, 0.0, ahead.z)
	f = f.normalized() if f.length_squared() > 1e-06 else Vector3.FORWARD
	var right: = Vector3( - f.z, 0.0, f.x)
	var i: = 1
	for m in _hands():
		if m == L or m.body == null:
			continue
		var d: Vector3 = m.body.global_position - lp
		var off: = Vector2(d.dot(right), d.dot(f))
		var n: = off.length()
		if n > FREE_R:
			off = off / n * FREE_R
		elif n < FREE_MIN:
			off = (off / n if n > 0.01 else Vector2(0.0, -1.0)) * FREE_MIN
		_free[i] = off
		_free_men[m] = i
		i += 1



func _free_fits(L) -> bool:
	var n: = 0
	for m in _hands():
		if m == L:
			continue
		if not _free_men.has(m):
			return false
		n += 1
	return n == _free_men.size()



func _teams_march() -> bool:
	return Squad.fire_teams_on and team_shapes_on and sq.team_count >= 2





func _team_pools(men: Array, L) -> Array:
	if not _teams_march():
		return []
	var lt: int = sq.team_index(L)
	var by: = {}
	for m in men:
		var t: int = sq.team_index(m)
		if t < 0:
			t = sq.team_count - 1
		if not by.has(t):
			by[t] = []
		(by[t] as Array).append(m)
	var keys: Array = by.keys()
	keys.sort()
	var out: Array = []
	out.append(by.get(lt, []))
	for t in keys:
		if t != lt:
			out.append(by[t])
	return out



func _off(shp: int, i: int, spc: float) -> Vector2:
	if shp == SQUAD_FORMATION.Shape.FREEFORM:
		return _free.get(i, SQUAD_FORMATION.offset(shp, i, spc))
	if _layout.size() >= 2 and _teams_march():
		return SQUAD_FORMATION.team_offset(shp, i, spc, _layout)
	return SQUAD_FORMATION.offset(shp, i, spc)







func plan_at(at: Vector3, face: Vector3) -> Dictionary:
	var out: = {}
	var L = sq.leader
	if L == null or not is_instance_valid(L) or L.body == null:
		return out
	var f: = Vector3(face.x, 0.0, face.z)
	f = f.normalized() if f.length_squared() > 0.0001 else heading
	var shp: int = sq.formation
	var w: = SQUAD_FORMATION.width(L.map, at, f)
	if shp == SQUAD_FORMATION.Shape.AUTO:
		shp = SQUAD_FORMATION.auto_for(w, shape)
	var spc: = SQUAD_FORMATION.spacing_for(shp, w)
	var deal: = _deal(shp, spc, f)
	var taken: Array[Vector3] = []
	var men: Array = _hands()









	var dug: = _trench_at(at)
	var pool: Array = _trench_pool(at) if dug else []
	var keep: = {}






	var own: = false
	if dug:
		var by_body: = {}
		var held: = {}
		for m in men:
			if m.body == null:
				continue
			by_body[m.body] = m


			var h = m.cp
			if h != null and is_instance_valid(h) and h.is_valid() and h.reserved_by == m.body\
			and h.position.y < -0.5 and _in_dug(h.position)\
			and _flat(h.position, m.body.global_position) <= KEEP_AT:
				held[m] = h
				if _flat(h.position, at) <= JOIN_REACH:
					own = true
		for m in held:
			var h: CoverPoint = held[m]
			if own or pool.has(h):
				keep[m] = h
				pool.erase(h)
				taken.append(h.position)
		for p: CoverPoint in pool.duplicate():
			var who = by_body.get(p.reserved_by)\
			if p.reserved_by != null and is_instance_valid(p.reserved_by) else null
			if who != null and not keep.has(who)\
			and _flat(p.position, who.body.global_position) <= KEEP_AT:
				keep[who] = p
				pool.erase(p)
				taken.append(p.position)
	var reach: = minf(TRENCH_REACH + TRENCH_REACH_MAN * float(men.size()), TRENCH_REACH_MAX)


	var parl_up = ParlRoute.floor_of(sq.game, at)
	for m in men:
		if m.body == null:
			continue
		var i: int = 0 if m == L else int(deal.get(m, 1))
		var spot: = SQUAD_FORMATION.place(at, f, _off(shp, i, spc))
		spot.y = at.y
		var mp: TacticalMap = m.map
		if parl_up != null:
			spot = ParlRoute.floor_spot(parl_up, at, spot, taken)
		elif mp != null and mp.covers(spot) and mp.is_solid_world(spot):
			var c: Vector2i = mp.nearest_free(spot)
			var free: Vector3 = mp.fine_to_world(c.x, c.y)
			spot = Vector3(free.x, at.y, free.z)
		var slot: CoverPoint = null
		if dug:
			slot = keep.get(m)
			if slot == null:







				var here: Vector3 = m.body.global_position
				var in_line: = _in_dug(here)
				var settled: = in_line and (own or _flat(here, at) <= reach)
				slot = _pick_bay(pool, here if settled else spot, f, taken, m)
				if slot != null and settled and _flat(slot.position, here) > BAY_STEP:
					slot = null
				if slot != null:
					pool.erase(slot)
				elif in_line:





					var mine = m.cp
					if mine != null and is_instance_valid(mine) and mine.is_valid()\
					and mine.reserved_by == m.body and mine.position.y < -0.5\
					and _flat(mine.position, here) <= KEEP_AT:
						slot = mine
					else:
						slot = _bay_near(m, here, f, taken)
						if slot != null:
							pool.erase(slot)
						else:
							spot = Vector3(here.x, at.y, here.z)
			if slot == null and not _in_dug(spot):
				spot = _trench_spot(spot, at)
		elif parl_up != null:
			slot = ParlRoute.floor_slot(parl_up, spot, f, taken, m.body, FIRM_COVER)
		else:


			if level_on and _left_line_at(spot):
				spot = _deck_spot(spot, at)
			slot = _firm_cover(sq.game, spot, f, taken, m)
		if not keep.has(m):
			taken.append(slot.position if slot != null else spot)
		out[m] = [spot, slot]
	return out




func _bay_near(m, here: Vector3, face: Vector3, taken: Array[Vector3]) -> CoverPoint:
	var game = sq.game
	if game == null or game.get("cover") == null or game.cover == null:
		return null
	var near: Array = []
	for p: CoverPoint in game.cover.near(here, BAY_STEP, sq.team):
		if not p.is_valid() or p.upper or p.position.y > -0.5\
		or TunnelNet.under_deck(p.position) or _flat(p.position, here) > BAY_STEP:
			continue
		near.append(p)
	return _pick_bay(near, here, face, taken, m)







func _in_dug(p: Vector3) -> bool:
	if _trench_at(p):
		return true
	return p.y < -0.5 and not TunnelNet.under_deck(p) and sq.game != null\
	and sq.game.get("trench") != null and sq.game.trench != null



func _trench_at(p: Vector3) -> bool:
	var game = sq.game
	if game == null or game.get("trench") == null or game.trench == null:
		return false
	if not game.trench.contains_point(p):
		return false
	return not (game.get("tunnels") != null and game.tunnels != null and game.tunnels.below(p))





func _trench_pool(at: Vector3) -> Array:
	var out: Array = []
	var game = sq.game
	if game == null or game.get("cover") == null or game.cover == null:
		return out
	var reach: = minf(TRENCH_REACH + TRENCH_REACH_MAN * float(_hands().size()), TRENCH_REACH_MAX)
	var ours: = {}
	for m in sq.alive():
		if m.body != null:
			ours[m.body] = true
	var mp: TacticalMap = game.map if game.get("map") != null else null
	for p: CoverPoint in game.cover.near(at, reach, sq.team):
		if not p.is_valid() or p.upper or p.position.y > -0.5:
			continue
		if p.reserved_by != null and is_instance_valid(p.reserved_by)\
		and not ours.has(p.reserved_by):
			continue
		if Vector2(p.position.x - at.x, p.position.z - at.z).length() > reach:
			continue
		if mp != null and mp.covers(p.position) and mp.is_solid_world(p.position):
			continue
		out.append(p)
	return out





func _pick_bay(pool: Array, spot: Vector3, face: Vector3, taken: Array[Vector3], m) -> CoverPoint:
	var best: CoverPoint = null
	var best_s: = - INF
	var here: Vector3 = m.body.global_position if m.body != null else spot
	for p: CoverPoint in pool:
		if p.reserved_by != null and is_instance_valid(p.reserved_by)\
		and p.reserved_by != m.body:
			continue
		var s: = - _flat(p.position, spot) - _flat(p.position, here) * 0.16
		var n: = Vector3( - p.normal.x, 0.0, - p.normal.z)
		if n.length_squared() > 0.01:
			s += n.normalized().dot(face) * 1.4
		var crowded: = false
		for t in taken:
			var dd: = _flat(t, p.position)
			if dd < 1.0:
				crowded = true
				break
			if dd < 2.2:
				s -= (2.2 - dd) * 2.0
		if crowded:
			continue
		if s > best_s:
			best_s = s
			best = p
	return best





func _trench_spot(spot: Vector3, near: Vector3) -> Vector3:
	var game = sq.game
	if game == null or game.get("trench") == null or game.trench == null:
		return near
	var tr = game.trench
	if tr.contains_point(spot):
		return spot
	var d: = _flat(spot, near)
	if d < 0.5:
		return near
	var steps: = int(ceil(d / 0.5))
	for i in range(1, steps + 1):
		var t: = float(i) / float(steps)
		if not tr.contains_point(spot.lerp(near, t)):
			continue
		var q: = spot.lerp(near, minf(1.0, t + 0.7 / d))
		if not tr.contains_point(q):
			q = spot.lerp(near, t)
		return Vector3(q.x, near.y, q.z)
	return near





func _deck_spot(spot: Vector3, at: Vector3) -> Vector3:
	var d: = _flat(spot, at)
	if d < 0.05:
		return Vector3(at.x, at.y, at.z)
	var steps: = int(ceil(d / 0.25))
	for i in range(1, steps + 1):
		var q: = spot.lerp(at, float(i) / float(steps))
		if _trench_at(q):
			continue
		var on: = spot.lerp(at, minf(1.0, float(i) / float(steps) + DECK_OFF / d))
		if not _trench_at(on):
			q = on
		return Vector3(q.x, at.y, q.z)
	return Vector3(at.x, at.y, at.z)





func _note_left_lines(at: Vector3) -> void :
	_left_lines.clear()
	if not level_on:
		return
	var game = sq.game
	if game == null or game.get("trench") == null or game.trench == null\
	or not game.trench.has_channels():
		return
	var runs: TrenchRuns = game.trench.runs
	if runs != null and runs.near(at, LINE_NEAR):
		return
	for m in _hands():
		if m.body == null:
			continue
		var p: Vector3 = m.body.global_position
		if p.y >= -0.5 or not _trench_at(p):
			continue
		if runs != null:
			var s: = runs.system_at(Vector2(p.x, p.z))
			if s >= 0:
				_left_lines[s] = true
		else:
			_left_lines[-2] = true




func _left_line_at(p: Vector3) -> bool:
	if _left_lines.is_empty() or not _in_dug(p):
		return false
	var game = sq.game
	var runs: TrenchRuns = game.trench.runs if game != null and game.get("trench") != null\
	and game.trench != null else null
	if runs == null:
		return _left_lines.has(-2)
	return _left_lines.has(runs.system_at(Vector2(p.x, p.z)))









func _over_line(p: Vector3, lp: Vector3) -> bool:
	return level_on and not (lp.y < -0.5 and _trench_at(lp)) and _trench_at(p)




func _there(L, at: Vector3) -> bool:
	var lp: Vector3 = L.body.global_position
	var d: = _flat(lp, at)
	if d <= ARRIVE:
		return true
	return d <= TRENCH_THERE and _trench_at(at) and _in_dug(lp)



func _plan_end(at: Vector3, face: Vector3) -> void :
	_end = plan_at(at, face)
	_end_at = at
	_end_face = face
	_end_leader = sq.leader




func _plan_fits(at: Vector3) -> bool:
	if _end.is_empty() or _end_leader != sq.leader\
	or Vector2(_end_at.x - at.x, _end_at.z - at.z).length() > 0.5:
		return false
	for m in _hands():
		if not _end.has(m):
			return false
	return true






func _arrival(L, dt: float) -> void :
	if firm or not sq.formed or sq.cmd != Squad.Cmd.MOVE or riding()\
	or sq.in_contact() or L.body.carrier != null or _in_play():
		_stall_t = 0.0
		return
	var d: = _flat(L.body.global_position, sq.cmd_at)
	if d <= ARRIVE:
		go_firm()
		return
	if d <= ARRIVE_STALLED and not L.body.is_moving():
		_stall_t += dt
		if _stall_t >= STALL_FIRM:
			go_firm()
			return
	else:
		_stall_t = 0.0


	if d < _fight_mark - FIGHT_PROGRESS:
		_fight_mark = d
		_fight_t = 0.0


	if wary():
		return









	var gained: = false
	if d < _best_d - 1.0:
		_best_d = d
		gained = true
	if way_progress_on:
		var w: = _way_left_led(L, sq.cmd_at)
		if w < _best_way - 1.0:
			_best_way = w
			gained = true


	if out_on:
		var h: float = absf(L.body.global_position.y - sq.cmd_at.y)
		if h < _best_h - DESCENT_GAIN:
			_best_h = h
			gained = true
	if gained:
		_no_progress_t = 0.0
	elif out_on and _waiting_route(L):
		pass
	else:
		_no_progress_t += dt
		if _no_progress_t > NO_PROGRESS:

			if riders_no_stall and _men_riding():
				_no_progress_t = 0.0
				if not TickCrew.phase or TickCrew.tally(&"SquadDrill.riders_kept"):
					riders_kept += 1
				return


			if out_on and sq.player and whole_way != marches:
				whole_way = marches
				whole_ways += 1
				_no_progress_t = 0.0
				_best_way = INF
				if PlayLog.on:
					PlayLog.note("SQUAD", "squad %d stalled %.0f m short at %.0f,%.0f: its leader sent the whole way" % [
						sq.callsign, d, L.body.global_position.x, L.body.global_position.z])
				return
			gave_ups += 1
			if PlayLog.on and sq.player:
				PlayLog.note("SQUAD", "squad %d held %.0f m short of its move at %.0f,%.0f: no ground won for %.0f s" % [
					sq.callsign, d, L.body.global_position.x, L.body.global_position.z, NO_PROGRESS])
			sq.cmd_at = L.body.global_position
			go_firm()












static var riders_no_stall: bool = not UserArgs.args.has("--oldridestall")

static var riders_kept: = 0


func _men_riding() -> bool:
	for m in sq.alive():
		var b = m.body
		if b == null or not is_instance_valid(b) or b.dead:
			continue
		if b.carrier != null and is_instance_valid(b.carrier):
			return true
		if b.has_meta(&"boarding") and b.get_meta(&"boarding") != null:
			return true
	return false




func _waiting_route(L) -> bool:

	if L.suspended:
		return false
	if L._path_pending_dest != Vector3.INF:
		return true
	return _now() - float(L.route_deferred_t) < ROUTE_WAIT




static func way_left(L, at: Vector3) -> float:
	var b: Soldier = L.body
	var p: PackedVector3Array = b.path
	var i: int = b.path_index
	var here: = b.global_position
	if i >= p.size():
		return Vector2(here.x - at.x, here.z - at.z).length()
	var sum: = Vector2(here.x - p[i].x, here.z - p[i].z).length()
	for k in range(i, p.size() - 1):
		sum += Vector2(p[k].x - p[k + 1].x, p[k].z - p[k + 1].z).length()
	var e: = p[p.size() - 1]
	return sum + Vector2(e.x - at.x, e.z - at.z).length()












static var march_parts_on: bool = not UserArgs.args.has("--oldmarchparts")
var _tail_end: = Vector3.INF
var _tail_at: = Vector3.INF
var _tail_len: = -1.0

static var tails_asked: = 0


func _way_left_led(L, at: Vector3) -> float:
	var w: = way_left(L, at)
	if not march_parts_on or sq.game == null:
		return w
	var game = sq.game
	var arena = game.get("arena")
	var map = game.get("map")
	if arena == null or map == null or arena.get("water") == null:
		return w
	var b: Soldier = L.body
	var p: PackedVector3Array = b.path
	var e: Vector3 = p[p.size() - 1] if b.path_index < p.size() else b.global_position
	var straight: = Vector2(e.x - at.x, e.z - at.z).length()
	if straight < 12.0:
		return w



	if (_tail_end.distance_to(e) > 3.0 or _tail_at.distance_to(at) > 3.0) and not TickCrew.phase:
		_tail_end = e
		_tail_at = at
		_tail_len = -1.0
		if not arena.water.dry_between(Vector2(e.x, e.z), Vector2(at.x, at.z)):
			_tail_len = map.led_length(e, at)
			tails_asked += 1
	if _tail_len < 0.0 or _tail_end.distance_to(e) > 3.0:
		return w
	return w - straight + maxf(_tail_len, straight)




















static var orders_kept_on: bool = not UserArgs.args.has("--oldorderkeep")


static var kept_at_halt: = 0
static var waypoints_dropped: = 0
static var hand_ended: = 0







func his_own(m) -> bool:
	if m == null or not is_instance_valid(m) or m.body == null or not m.has_order():
		return false
	var said = _drill_word.get(m)
	if said == null:
		return true
	return int(said) != int(m.direct_serial) or m.order_house != null or bool(m.build_ordered)




func _own_men() -> Dictionary:
	var out: = {}
	for m in _hands():
		if m.body == null or m.body.carrier != null or TroopBay.boarding(m.body):
			continue
		if his_own(m):
			out[m] = true
	return out



func _nobody_marches(own: Dictionary) -> bool:
	if own.is_empty():
		return false
	for m in _hands():
		if not own.has(m):
			return false
	return true






func end_by_hand() -> void :
	firm = true
	_stall_t = 0.0
	_best_d = INF
	_best_way = INF
	_best_h = INF
	_no_progress_t = 0.0
	_push = false
	_fight_t = 0.0
	_fight_mark = INF
	_joining.clear()
	_fighting.clear()
	_posted.clear()
	_drill_word.clear()
	_marched = false
	_marching_now = false
	if not _cache.is_empty():
		_cache.clear()
		_cache_lp = Vector3.INF
	hand_ended += 1






func go_firm() -> void :


	var own: Dictionary = _own_men() if orders_kept_on else {}
	if orders_kept_on and not sq.waypoints.is_empty() and sq.cmd == Squad.Cmd.MOVE and _nobody_marches(own):
		sq.waypoints.clear()
		if not TickCrew.phase or TickCrew.tally(&"SquadDrill.waypoints_dropped"):
			waypoints_dropped += 1

	if not sq.waypoints.is_empty() and sq.cmd == Squad.Cmd.MOVE:
		var nx: Vector3 = sq.waypoints.pop_front()
		sq._wp_popping = true
		sq.order_move(nx, Vector3.ZERO)
		sq._wp_popping = false
		return
	firm = true
	firms += 1
	_stall_t = 0.0
	_joining.clear()
	_fighting.clear()
	_posted.clear()
	_drill_word.clear()
	var at: Vector3 = sq.cmd_at
	var face: = end_face if end_face != Vector3.ZERO else heading



	if _plan_fits(at):
		face = _end_face
	else:
		_plan_end(at, face)
	var L = sq.leader
	var live: Array = _hands()
	var game = sq.game
	var taken: Array[Vector3] = []
	var radius: = SoldierBrain.ORDER_COVER_RADIUS


	var dug: = _trench_at(at)
	var parl_up = ParlRoute.floor_of(game, at)
	var pool: Array = []
	var pooled: = false

	for m in own:
		taken.append(m.order_at)
	for m in live:
		if m.body == null or m.body.carrier != null:
			continue

		if own.has(m):
			if not TickCrew.phase or TickCrew.tally(&"SquadDrill.kept_at_halt"):
				kept_at_halt += 1
			continue
		var e: Array = _end.get(m, [])
		if e.is_empty():
			continue
		var spot: Vector3 = e[0]
		var slot: CoverPoint = e[1]


		if slot == null or not is_instance_valid(slot) or not slot.is_valid()\
		or (slot.reserved_by != null and is_instance_valid(slot.reserved_by)\
		and slot.reserved_by != m.body) or taken.has(slot.position):
			if dug:




				if e[1] != null:
					if not pooled:
						pool = _trench_pool(at)
						pooled = true
					slot = _pick_bay(pool, spot, face, taken, m)
					if slot != null:
						pool.erase(slot)
				else:
					slot = null
			elif parl_up != null:

				slot = ParlRoute.floor_slot(parl_up, spot, face, taken, m.body, FIRM_COVER)
			else:
				slot = _firm_cover(game, spot, face, taken, m)
		if slot != null:
			taken.append(slot.position)
			m.take_order(slot.position, slot, radius, false)
		else:
			taken.append(spot)
			m.take_order(spot, null, radius, false)
		_posted[m] = m.order_at
		_drill_word[m] = m.direct_serial
	sq.cmd = Squad.Cmd.HOLD
	sq.objective = at
	if L != null and is_instance_valid(L):
		_say(L, &"sq_firm")


func _firm_cover(game, spot: Vector3, face: Vector3, taken: Array[Vector3], m) -> CoverPoint:
	if game == null or game.get("cover") == null or game.cover == null:
		return null
	var best: CoverPoint = null
	var best_s: = - INF
	for p: CoverPoint in game.cover.near(spot, FIRM_COVER, sq.team):
		if not p.is_valid() or p.upper:
			continue


		if p.carrier != null and SoldierBrain.HULL_WALK.under_way(p):
			continue



		if level_on and p.position.y < -0.5 and _left_line_at(p.position):
			continue
		if p.reserved_by != null and is_instance_valid(p.reserved_by)\
		and p.reserved_by != m.body:
			continue
		var s: = - p.position.distance_to(spot)

		var n: = Vector3( - p.normal.x, 0.0, - p.normal.z)
		if n.length_squared() > 0.01:
			s += n.normalized().dot(face) * 1.4


		if p.reserved_by == m.body:
			s += 1.5
		for t in taken:
			var dd: = t.distance_to(p.position)
			if dd < 2.2:
				s -= (2.2 - dd) * 2.0
		if s > best_s:
			best_s = s
			best = p
	return best
















func take_in(men: Array, direct: = true) -> void :

	if sq == null or not sq.formed or Net.puppet():
		return
	_deal_key = 0
	var L = sq.leader
	if L == null or not is_instance_valid(L) or L.body == null or L.body.dead:
		return
	var come: Array = []
	for m in men:
		if m == null or not is_instance_valid(m) or m.body == null or m.body.dead\
		or m.body.downed or m.suspended or m.has_order() or m.body.carrier != null:
			continue
		come.append(m)
	if come.is_empty():
		return
	if fight_on and formations_on and sq.cmd == Squad.Cmd.MOVE and not firm\
	and not riding() and sq.in_contact() and pushing():




		_fight_on()
		return
	if marching():


		if sq.cmd == Squad.Cmd.MOVE and not _end.is_empty():
			_plan_end(sq.cmd_at, _end_face)
		for m in come:
			m.march_now()
		return
	if ride == Ride.BOARD and ride_hull != null and is_instance_valid(ride_hull)\
	and ride_hull.bay != null:
		var left: Array = []
		for m in come:
			if ride_hull.bay.order_aboard(m.body, true):
				_ride_men.append(m)
			else:
				left.append(m)
		come = left
	var taken: Array[Vector3] = []
	for o in sq.alive():
		if come.has(o) or o.body == null:
			continue
		if o.has_order():
			taken.append(o.order_at)
		elif o.cp != null and is_instance_valid(o.cp):
			taken.append(o.cp.position)
		else:
			taken.append(o.body.global_position)
	var radius: = SoldierBrain.ORDER_COVER_RADIUS
	var k: = maxi(_hands().size() - come.size(), 1)
	for m in come:



		var near: Vector3 = L.body.global_position
		if L.body.carrier != null or m == L:
			near = sq.cmd_at if firm or m != L else m.body.global_position
		var post: = _post_near(m, near, taken, k)
		k += 1
		var at: Vector3 = post[0]
		var slot: CoverPoint = post[1]
		taken.append(at)
		m.take_order(at, slot, radius, direct)
		_posted[m] = m.order_at
		_drill_word[m] = m.direct_serial


		if sq.cmd == Squad.Cmd.MOVE and not firm:
			_joining[m] = m.order_at







func _post_near(m, near: Vector3, taken: Array[Vector3], k: int) -> Array:
	var face: = end_face if end_face != Vector3.ZERO else heading
	var game = sq.game
	var dug: = _in_dug(near)
	if game != null and game.get("tunnels") != null and game.tunnels != null\
	and game.tunnels.below(near):
		return [near, null]
	var up: = near.y > 1.6
	if game != null and game.get("cover") != null and game.cover != null:
		var best: CoverPoint = null
		var best_s: = - INF
		var here: Vector3 = m.body.global_position
		for p: CoverPoint in game.cover.near(near, JOIN_REACH, sq.team):
			if not p.is_valid() or p.upper != up:
				continue
			if dug and p.position.y > -0.5:
				continue
			if p.reserved_by != null and is_instance_valid(p.reserved_by)\
			and p.reserved_by != m.body:
				continue
			var d: = _flat(p.position, near)
			if d > JOIN_REACH:
				continue
			var s: = - d - _flat(p.position, here) * 0.05
			var n: = Vector3( - p.normal.x, 0.0, - p.normal.z)
			if n.length_squared() > 0.01:
				s += n.normalized().dot(face) * 1.4
			var crowded: = false
			for t in taken:
				var dd: = _flat(t, p.position)
				if dd < 1.0:
					crowded = true
					break
				if dd < 2.2:
					s -= (2.2 - dd) * 2.0
			if crowded:
				continue
			if s > best_s:
				best_s = s
				best = p
		if best != null:
			return [best.position, best]



	var side: = Vector3( - face.z, 0.0, face.x)
	var spot: = near - face * (JOIN_BEHIND + float((k / 3) % 3) * JOIN_LANE)\
	+ side * float((k % 3) - 1) * JOIN_LANE
	spot.y = near.y
	if dug:
		spot = _trench_spot(spot, near)
	else:
		var mp: TacticalMap = m.map
		if mp != null and mp.covers(spot) and mp.is_solid_world(spot):
			var c: Vector2i = mp.nearest_free(spot)
			var free: Vector3 = mp.fine_to_world(c.x, c.y)
			spot = Vector3(free.x, near.y, free.z)
	return [spot, null]







func with_squad(m, near_leader: float) -> bool:
	var L = sq.leader
	if m == null or not is_instance_valid(m) or m.body == null\
	or L == null or not is_instance_valid(L) or L.body == null or m == L:
		return true
	var here: Vector3 = m.body.global_position
	var lp: Vector3 = L.body.global_position
	if _flat(here, lp) <= near_leader:
		return true
	if m.has_order():



		var p = _posted.get(m)
		return p != null and _flat(p, m.order_at) < 0.6 and _flat(here, m.order_at) <= 3.0
	if marching() and walks(m):
		return _flat(here, mark_now(m)) <= slack()
	return false





func _fall_in() -> void :
	for m in _joining:
		if is_instance_valid(m) and m.squad == sq and m.has_order()\
		and m.order_at.distance_to(_joining[m]) < 0.5:
			m.clear_order(true)
	_joining.clear()
	for m in _fighting:
		if is_instance_valid(m) and m.squad == sq and m.has_order()\
		and m.order_at.distance_to(_fighting[m]) < 0.5:
			m.clear_order(true)
	_fighting.clear()





func pushing() -> bool:
	return not stop_on or _push or not sq.attack_moving()




func _in_play() -> bool:
	return sq != null and sq.assault != null and sq.assault.phase != 0





func wary() -> bool:
	return stop_on and wary_on and sq != null and sq.formed and sq.cmd == Squad.Cmd.MOVE\
	and not firm and _now() - _contact_t < WARY_S and sq.attack_moving()





func _fight_clock(dt: float) -> void :
	if _push or not stop_on or firm or not sq.formed or sq.cmd != Squad.Cmd.MOVE\
	or riding() or not sq.in_contact() or Net.puppet() or _in_play():
		return
	if sq.plan == Squad.Plan.FLANK or sq.plan == Squad.Plan.ASSAULT:
		return



	var near2: = FIGHT_NEAR * FIGHT_NEAR
	var threats: Array = sq.threat_positions()
	for m in _hands():
		if m.body == null:
			continue
		var p: Vector3 = m.body.global_position
		for t: Vector3 in threats:
			if Vector2(t.x - p.x, t.z - p.z).length_squared() < near2:
				return
	_fight_t += dt
	if _fight_t > FIGHT_STALL:
		_push = true
		if not TickCrew.phase or TickCrew.tally(&"SquadDrill.stall_pushes"):
			stall_pushes += 1













func _fight_on() -> void :
	if not fight_on or not formations_on or sq == null or not sq.formed or firm\
	or sq.cmd != Squad.Cmd.MOVE or riding() or sq.breach != Squad.Breach.NONE\
	or not sq.in_contact() or Net.puppet() or not pushing() or _in_play():
		return
	var L = sq.leader
	if L == null or not is_instance_valid(L) or L.body == null or L.body.dead:
		return
	if not _plan_fits(sq.cmd_at):
		_plan_end(sq.cmd_at, end_face if end_face != Vector3.ZERO else heading)
	for m in _hands():
		if m.has_order() or m.net_stub or m.body == null or m.body.dead\
		or m.body.downed or m.body.carrier != null:
			continue
		var e: Array = _end.get(m, [])
		if e.is_empty():
			continue
		var slot: CoverPoint = e[1]
		if slot != null and ( not is_instance_valid(slot) or not slot.is_valid()
				or (slot.reserved_by != null and is_instance_valid(slot.reserved_by)
					and slot.reserved_by != m.body)):
			slot = null


		m.take_order(slot.position if slot != null else e[0], slot, 
			SoldierBrain.ORDER_COVER_RADIUS, true, 
			SoldierBrain.OrderKind.ATTACK if sq.attack_moving() else SoldierBrain.OrderKind.MOVE)
		m.push_order()
		_fighting[m] = m.order_at
		_drill_word[m] = m.direct_serial




func riding() -> bool:
	return ride == Ride.BOARD or ride == Ride.DRIVE








static var aboard_ride_on: bool = not UserArgs.args.has("--oldaboardride")



func _aboard_hull() -> Vehicle:
	for v in sq.hulls:
		if v == null or not is_instance_valid(v) or v.dead or v.tracks_dead or v.bay == null\
		or v.heli != null or v.bay.aboard() == 0:
			continue
		for m in sq.alive():
			if m.body != null and m.body.carrier == v:
				return v
	return null


func _ride_hull() -> Vehicle:
	if aboard_ride_on:
		var have: = _aboard_hull()
		if have != null:
			return have
	var best: Vehicle = null
	var best_d: = INF
	var men: = sq.alive().size()
	var c: Vector3 = sq.centre()
	for v in sq.hulls:
		if v == null or not is_instance_valid(v) or v.dead or v.tracks_dead\
		or v.bay == null or v.heli != null:
			continue
		if v.bay.free_seats() < maxi(2, int(ceil(men * 0.6))):
			continue


		if hurt_ride_on and v.hp < v.max_hp() * RIDE_HURT:
			continue
		var d: float = v.global_position.distance_to(c)
		if d < best_d and d < 120.0:
			best_d = d
			best = v
	return best







static var hurt_ride_on: bool = not UserArgs.args.has("--oldhurtride")


func _begin_ride(at: Vector3) -> void :
	_out_contact = false
	if PlayLog.on and _ride_hull() != null:
		PlayLog.note("RIDE", "%s to get aboard %s for %s" % [String(sq.name), PlayLog.thing(_ride_hull()), str(at.round())])
	var v: = _ride_hull()
	if v == null:
		return
	_mech_drop = Vector3.INF
	_mech_drop_t = - INF
	ride = Ride.BOARD
	ride_hull = v
	_ride_to = at
	_ride_since = _now()
	_ride_men.clear()
	_fetches = 0
	_held_t = - INF
	rides += 1

	if ride_keep_on and v.bay != null:
		var bodies: Array = []
		for m in sq.alive():
			if m.body != null:
				bodies.append(m.body)
		v.bay.keep_aboard(bodies)



	var c: Vector3 = sq.centre()
	var gap: = Vector3(c.x - v.global_position.x, 0.0, c.z - v.global_position.z)
	var pick: = v.global_position
	if gap.length() > PICKUP_FAR:
		pick = c - gap.normalized() * PICKUP_SHORT
		v.order_to(pick)
	for m in sq.alive():
		if m.body == null or m.body.carrier != null:
			continue

		if _kept_alone.has(m) and sq.away(m):
			continue



		if TroopBay.board_stuck and _flat(m.body.global_position, pick) > BOARD_FAR:
			continue
		if v.bay.order_aboard(m.body, true):
			_ride_men.append(m)
	_say(sq.leader, &"sq_mount")


func _end_ride(unload: bool) -> void :

	if ride_hull != null and is_instance_valid(ride_hull):
		CARRIER_DRIVE.release(ride_hull)
	if ride_hull != null and is_instance_valid(ride_hull) and ride_hull.bay != null:
		if unload and ride_hull.bay.aboard() > 0:
			ride_hull.bay.unload(_threat_bearing())
		else:
			ride_hull.bay.release_claims()
	if ride != Ride.NONE and not unload:
		ride_hull = null
		_ride_men.clear()
	ride = Ride.OFF if unload else Ride.NONE


func _rides(_dt: float) -> void :
	if ride == Ride.NONE:
		if stay_aboard_on:
			_parked()
		return
	var v: = ride_hull
	if v == null or not is_instance_valid(v) or v.dead or v.bay == null:
		ride = Ride.NONE
		ride_hull = null
		return
	var now: = _now()

	if his_hull_on and (ride == Ride.BOARD or ride == Ride.DRIVE) and _his_hull(v):
		_end_ride(false)
		if not TickCrew.phase or TickCrew.tally(&"SquadDrill.his_hulls"):
			his_hulls += 1
		return
	match ride:
		Ride.BOARD:
			var waiting: = 0
			for m in _ride_men:

				if is_instance_valid(m) and m.body != null and not m.body.dead\
				and not m.body.downed and m.body.carrier == null\
				and ( not TroopBay.board_stuck or v.bay.claimed.has(m.body)):
					waiting += 1


			if ride_keep_on:

				var wi: int = v.bay.walking_in()
				if wi != _walkin_n:
					_walkin_n = wi
					_walkin_t = now
				if wi > 0 and now - _walkin_t < WALKIN_STUCK:
					waiting += wi
			var close: = false if _fights_aboard(v) else (_fresh_close() if _mounting else _contact_close())

			if ride_keep_on and waiting == 0 and not close and now - _ride_since < BOARD_LONG\
			and _fetch(v):
				return
			if waiting == 0 or now - _ride_since > (BOARD_LONG if ride_keep_on else BOARD_MAX) or close:
				v.bay.release_claims()
				if v.bay.aboard() == 0 or close:
					_end_ride(close)
					return
				ride = Ride.DRIVE
				_ride_since = now
				_drive_from = v.global_position
				_drive_best_t = now

				CARRIER_DRIVE.drive_to(v, _drop_point(), sq)
		Ride.DRIVE:
			var drop: = _drop_point()
			var hurt: = v.hp < v.max_hp() * RIDE_HURT

			var threat: = not _fights_aboard(v)\
			and _enemy_within(v.global_position, MECH_SQUAD.ride_threat(sq, RIDE_THREAT))


			if till_told_on and _plain_player():
				hurt = false
				threat = false

				if CarrierStop.halts(sq, v):
					threat = true
					CarrierStop.stop(v)
					sq.order_move(v.global_position)
			var there: = _flat(v.global_position, drop) < DROP_NEAR\
			or (now - _ride_since > 4.0 and not v.has_orders()\
			and _flat(v.global_position, drop) < DROP_NEAR * 3.0)
			var stalled: = false

			if ride_keep_on and not there:
				if _drive_from == Vector3.INF or _flat(v.global_position, _drive_from) > DRIVE_STALL_M\
				or v.bay.holds_vehicle():
					_drive_from = v.global_position
					_drive_best_t = now
				elif now - _drive_best_t > DRIVE_STALL:
					there = true
					through = false
					stalled = true



			if ride_keep_on and there and not hurt and not threat and v.bay.aboard() > 0:
				if sq.cmd == Squad.Cmd.MOVE and not sq.waypoints.is_empty():
					var nx: Vector3 = sq.waypoints.pop_front()
					sq._wp_popping = true
					sq.order_move(nx, Vector3.ZERO)
					sq._wp_popping = false
					return
				if through:
					if _held_t == - INF:
						_held_t = now
					if now - _held_t < THROUGH_HOLD:
						return


			if stay_aboard_on and there and not hurt and not threat and v.bay.aboard() > 0\
			and (_plain_player() or _mounting or _ai_rear(drop) or _fights_aboard(v))\
			and not (stalled and _flat(v.global_position, drop) > STAY_STALL_NEAR):
				_end_ride(false)
				_mounting = false
				_parked_t = now
				if not TickCrew.phase or TickCrew.tally(&"SquadDrill.stayed_in"):
					stayed_in += 1
				return
			if hurt or threat or there or v.bay.aboard() == 0:
				_say(sq.leader, &"sq_dismount")
				_out_t = now

				if MECH.on and (threat or _mech_drop != Vector3.INF):
					_mech_since = now
					_mech_side = 0.0
					_mech_post.clear()
				_end_ride(true)
				_ride_since = now
			else:


				if _mech_drop != Vector3.INF:
					CARRIER_DRIVE.screen_ahead(sq.game, v, drop, 
						MECH.threats(sq, _ride_to if _ride_to != Vector3.INF else sq.cmd_at))
				if now - _drive_t > HULL_REORDER * 2.0:
					_drive_t = now
					if _flat(v.global_position, drop) > DROP_NEAR:
						CARRIER_DRIVE.drive_to(v, drop, sq)
		Ride.OFF:
			if v.bay.aboard() == 0 or now - _ride_since > 12.0:
				ride = Ride.NONE
				ride_hull = null
				_ride_men.clear()


				_deal_key = 0
				_trail.clear()







func mount_up() -> bool:
	if riding():
		return true
	var v: = _ride_hull()
	if v == null:
		return false
	_mech_since = - INF
	_begin_ride(v.global_position)
	_mounting = ride == Ride.BOARD
	return _mounting






func dismount_now(v: Vehicle, toward: Vector3) -> void :
	if v == null or not is_instance_valid(v) or v.bay == null:
		return
	CARRIER_DRIVE.release(v)
	_mounting = false
	v.bay.release_claims()
	if v.bay.aboard() > 0:
		v.bay.unload(toward)
	ride_hull = v
	ride = Ride.OFF
	_ride_since = _now()
	_out_t = _now()






const ESCAPE_GRACE: = 20.0
static var escape_on: bool = not UserArgs.args.has("--oldrideescape")

var _in_hull = null
var _in_since: = - INF







static var parked_once: bool = not UserArgs.args.has("--oldparkedagain")
const PARKED_AGAIN: = 8.0
var _parked_out_hull = null
var _parked_out_t: = - INF

static var parked_held: = 0


func _parked() -> void :

	if sq.ride_on:
		return
	var now: = _now()
	if now - _parked_t < PARKED_LOOK:
		return
	_parked_t = now
	var v: = _aboard_hull()




	var told: = false
	if v == null:
		v = TroopBay.carrier_of_squad(sq)
		if v != null and sq.player:
			if _sat_cmd == Vector3.INF:
				_sat_cmd = sq.cmd_at
			told = _flat(sq.cmd_at, _sat_cmd) > 3.0
	if v == null or v.bay == null:
		_sat_cmd = Vector3.INF
		_rest_hull = null
		_in_hull = null
		return



	if not v.player and v.game != null and v.game.get("rts_commander") != null and v.game.rts_commander.mounted != null\
	and v.game.rts_commander.mounted.holds_hull(v):
		return
	var hurt: = v.hp < v.max_hp() * RIDE_HURT




	if escape_on and sq.player:
		if _in_hull != v:
			_in_hull = v
			_in_since = now
		if not hurt and not told and now - _in_since < ESCAPE_GRACE:


			if till_told_on:
				_at_rest(v, now)
				_shot_at(v, now)
			return



	var close: = not _fights_aboard(v) and (_fresh_close() or _hull_sees(v) or (parked_fight_on and _hull_fighting(v, now)))


	if till_told_on and sq.player and not told:
		var rest: = _at_rest(v, now)
		var shot: = _shot_at(v, now)

		var armour: = not rest and CarrierStop.halts(sq, v)
		if not close and not shot and not armour:
			return
		if not rest and not armour:
			if not TickCrew.phase or TickCrew.tally(&"SquadDrill.kept_driving"):
				kept_driving += 1
			return
		if armour:
			CarrierStop.stop(v)
	elif not hurt and not close and not told:
		return

	if parked_once and is_instance_valid(_parked_out_hull) and v == _parked_out_hull and now - _parked_out_t < PARKED_AGAIN:
		if not TickCrew.phase or TickCrew.tally(&"SquadDrill.parked_held"):
			parked_held += 1
		return
	_parked_out_hull = v
	_parked_out_t = now
	_sat_cmd = Vector3.INF
	_rest_hull = null
	_in_hull = null
	_say(sq.leader, &"sq_dismount")
	_out_t = now

	_out_contact = close or hurt
	if PlayLog.on:
		PlayLog.note("RIDE", "%s out of %s where it stands: %s" % [String(sq.name), PlayLog.thing(v), 
			"an enemy close" if close else ("its hull hit" if hurt else "sent on")])
	if MECH.on and close:
		_mech_since = now
		_mech_side = 0.0
		_mech_post.clear()
	ride_hull = v
	ride = Ride.DRIVE
	_end_ride(true)

	for other: Vehicle in TroopBay.carriers_of_squad(sq):
		if other != v and other.bay.aboard() > 0:
			other.bay.unload(_threat_bearing())
	_ride_since = now
	if not TickCrew.phase or TickCrew.tally(&"SquadDrill.parked_out"):
		parked_out += 1




func _at_rest(v: Vehicle, now: float) -> bool:
	if not is_instance_valid(_rest_hull) or v != _rest_hull:
		_rest_hull = v
		_rest_hp = v.hp
		_rest_men = _men_hp_on(v)
		_rest_moved_t = now
		_rest_hit_t = - INF
	if absf(v._speed) > REST_SPEED and not v.tracks_dead:
		_rest_moved_t = now
	return now - _rest_moved_t >= REST_S




func _shot_at(v: Vehicle, now: float) -> bool:
	if v.hp < _rest_hp - 0.01:
		_rest_hit_t = now
	_rest_hp = v.hp
	var men: = _men_hp_on(v)
	for id in men:
		if _rest_men.has(id) and float(men[id]) < float(_rest_men[id]) - 0.01:
			_rest_hit_t = now
	_rest_men = men
	return now - _rest_hit_t < SHOT_S




func _men_hp_on(v: Vehicle) -> Dictionary:
	var out: = {}
	for m in sq.members:
		if not is_instance_valid(m) or m.body == null or m.body.carrier != v:
			continue
		out[m.body.get_instance_id()] = 0.0 if m.body.downed or m.body.dead else float(m.body.hp)
	return out





func _fights_aboard(v: Vehicle) -> bool:
	return v != null and is_instance_valid(v) and v.is_jeep()




func _fresh_close() -> bool:
	var r: float = MECH.standoff() if MECH.on else SoldierBrain.SIGHT_RANGE
	var c: Vector3 = sq.centre()
	var r2: = r * r
	var now: float = sq._now()
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		if now - float(k.get("time", - INF)) > PARKED_FRESH:
			continue
		var e = k.get("enemy")
		if e == null or not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		var p: Vector3 = k.pos
		if Vector2(p.x - c.x, p.z - c.z).length_squared() < r2:
			return true
	return false





func _hull_sees(v: Vehicle) -> bool:
	var t = v._target
	if t != null and is_instance_valid(t) and not t.dead and not t.downed and not t.surrendered\
	and _flat(t.global_position, v.global_position) < MECH.standoff():
		return true
	var g = sq.game
	if g == null or not g.has_method("enemies_near_into"):
		return false
	g.enemies_near_into(sq.team, v.global_position, PARKED_NEAR, _near_buf)
	for e in _near_buf:
		if is_instance_valid(e) and e is Soldier and not e.dead and not e.downed and not e.surrendered\
		and not e.retired and e.carrier == null\
		and _flat(e.global_position, v.global_position) < PARKED_NEAR:
			return true
	return false




func _remount_gap() -> float:



	if parked_fight_on and _out_contact:
		return MECH_SQUAD.REMOUNT_AFTER
	return MECH_SQUAD.REMOUNT_AFTER if MECH_SQUAD.is_mech(sq) else 0.0




func _hull_fighting(v: Vehicle, now: float) -> bool:
	var on: = false
	var t = v._target
	if t != null and is_instance_valid(t) and not t.dead and not t.downed and not t.surrendered:
		on = true
	for h in [v._auto_hull, v.attack_hull, v._ifv_hull]:
		if h != null and is_instance_valid(h) and not h.dead and h.team != v.team:
			on = true
	if not on:
		_hullfight_t = INF
		return false
	if _hullfight_t == INF:
		_hullfight_t = now
	return now - _hullfight_t >= FIGHT_S




func _mech_on_foot(at: Vector3) -> bool:

	if _plain_player():
		return false
	return MECH.on and _now() - _mech_since < MECH_FIGHT and _enemy_within(at, ENEMY_NEAR_DROP)






func _long_order(dist: float) -> bool:


	var plain: bool = _plain_player() or (ai_carry_on and not sq.player and sq.cmd == Squad.Cmd.MOVE\
	and not sq.attack_moving())
	return plain and dist > 2.0 * MECH_SQUAD.mount_far(sq, MOUNT_FAR)











static var ai_carry_on: bool = not UserArgs.args.has("--oldaicarry")
const AI_REAR: = 300.0

static var _rear_bands: Array = [null, null]

static var ai_kept: = 0


func _ai_rear(drop: Vector3) -> bool:
	if not ai_carry_on or sq.player or sq.team < 0 or sq.team > 1 or not MECH_SQUAD.is_mech(sq):
		return false
	var g = sq.game
	var c = g.get("campaign") if g != null else null
	if c == null or not is_instance_valid(c) or c.live < 0 or c.front == null:
		return false
	if _enemy_within(drop, MECH.standoff() * 2.0):
		return false
	var b = _rear_bands[sq.team]
	if b == null:
		b = FRONT_SIGHT.new(sq.team)
		_rear_bands[sq.team] = b
	if not b.from_snap(c):
		return false
	var o: Vector2 = c.front.centre_of(c.live)
	if not b.deep(Vector2(drop.x + o.x, drop.z + o.y), AI_REAR):
		return false
	if not TickCrew.phase or TickCrew.tally(&"SquadDrill.ai_kept"):
		ai_kept += 1
	return true




func _plain_player() -> bool:
	return ride_keep_on and sq.player and sq.cmd == Squad.Cmd.MOVE and not sq.attack_moving()










static var his_hull_on: bool = not UserArgs.args.has("--oldhishull")

static var his_hulls: = 0


func _his_hull(v: Vehicle) -> bool:
	return int(v.get_meta(&"his_alone_ms", 0)) > int(_ride_since * 1000.0) + 50





func _keep_ride(at: Vector3, dist: float) -> bool:
	if not ride_keep_on or not riding() or ride_hull == null or not is_instance_valid(ride_hull)\
	or ride_hull.dead or ride_hull.tracks_dead or ride_hull.bay == null:
		return false
	if hurt_ride_on and ride_hull.hp < ride_hull.max_hp() * RIDE_HURT:
		return false
	if _mech_on_foot(at):
		return false
	return ride_hull.bay.aboard() > 0 or dist > MECH_SQUAD.mount_far(sq, MOUNT_FAR)







func _fetch(v: Vehicle) -> bool:
	if _fetches >= FETCH_N or v.bay == null or not v.bay.can_take():
		return false
	var hp: = v.global_position
	var near = null
	var near_d: = INF
	var asked: = 0
	for m in sq.alive():
		var b = m.body
		if b == null or b.dead or b.downed or b.surrendered or b.carrier != null:
			continue

		if _kept_alone.has(m) and sq.away(m):
			continue
		var d: = _flat(b.global_position, hp)
		if d > FETCH_MAX or _enemy_within(b.global_position, FETCH_CLEAR):
			continue
		if not v.bay.order_aboard(b, true):
			continue
		asked += 1
		if not _ride_men.has(m):
			_ride_men.append(m)
		if d < near_d:
			near_d = d
			near = b
	if asked == 0:
		return false
	_fetches += 1
	if near != null and near_d > PICKUP_FAR:
		var gap: = Vector3(near.global_position.x - hp.x, 0.0, near.global_position.z - hp.z)
		v.order_to(near.global_position - gap.normalized() * PICKUP_SHORT)
	return true






func _contact_close() -> bool:
	if not MECH.on:
		return sq.in_contact()
	return _enemy_within(sq.centre(), MECH.standoff())




func _drop_point() -> Vector3:
	var at: = _ride_to if _ride_to != Vector3.INF else sq.cmd_at

	if _plain_player():
		return at
	if _enemy_within(at, ENEMY_NEAR_DROP):


		if MECH.on and ride_hull != null and is_instance_valid(ride_hull) and sq.game != null:
			if _mech_drop == Vector3.INF or _now() - _mech_drop_t > MECH_REDROP:
				_mech_drop_t = _now()
				var found: Vector3 = MECH.drop_point(sq.game, ride_hull.global_position, at, 
					MECH.threats(sq, at))
				if found != Vector3.INF:
					_mech_drop = found
			if _mech_drop != Vector3.INF:
				return _mech_drop
		var from: Vector3 = ride_hull.global_position if ride_hull != null else sq.centre()
		var back: = Vector3(from.x - at.x, 0.0, from.z - at.z)
		if back.length() > DISMOUNT_SHORT:
			return at + back.normalized() * DISMOUNT_SHORT
	return at


func _enemy_within(at: Vector3, r: float) -> bool:
	var r2: = r * r
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		var p: Vector3 = k.pos
		if Vector2(p.x - at.x, p.z - at.z).length_squared() < r2:
			return true
	for p: Vector3 in sq.armour_positions():
		if Vector2(p.x - at.x, p.z - at.z).length_squared() < r2:
			return true
	return false


func _threat_bearing() -> Vector3:
	var c: Vector3 = sq.centre()
	var best: = Vector3.INF
	var best_d: = INF
	for id in sq.known:
		var p: Vector3 = sq.known[id].pos
		var d: = c.distance_squared_to(p)
		if d < best_d:
			best_d = d
			best = p
	return best







func _hulls(_dt: float) -> void :
	if sq.hulls.is_empty():
		return
	var now: = _now()
	if now - _hull_t < HULL_REORDER:
		return
	_hull_t = now
	var L = sq.leader
	for i in range(sq.hulls.size() - 1, -1, -1):
		var v = sq.hulls[i]
		if v == null or not is_instance_valid(v) or v.dead:
			sq.hulls.remove_at(i)
	if L == null or not is_instance_valid(L) or L.body == null:
		return


	if sq.in_contact() or ( not firm and not marching()):
		var held: = {}
		if MECH.on and not Net.puppet():
			held = _mech_hulls(L)
		if hull_join_on and sq.player and not Net.puppet():
			_hulls_come(L, held)
		return
	var lp: Vector3 = L.body.global_position
	var face: = heading
	var base: Vector3 = lp
	if firm:
		base = sq.cmd_at
		if end_face != Vector3.ZERO:
			face = end_face
	var k: = 0
	for v: Vehicle in sq.hulls:
		if v == ride_hull and riding():
			continue
		if v.heli != null or v.bridger != null:
			continue
		if hull_join_on and hull_alone.has(v.get_instance_id()):
			k += 1
			continue

		if SQUAD_HULLS.keeps(self, v, lp):
			k += 1
			continue
		var side: = -1.0 if k % 2 == 0 else 1.0
		var row: = float(k / 2)
		var off: = Vector2(side * HULL_SIDE * (0.6 if v.is_transport() else 1.0), 
			- (HULL_BEHIND + row * 9.0))
		var spot: = SQUAD_FORMATION.place(base, face, off)
		k += 1
		var id: = v.get_instance_id()
		var had: Vector3 = _hull_at.get(id, Vector3.INF)
		if had == Vector3.INF or _flat(had, spot) > HULL_MOVE:
			if _flat(v.global_position, spot) > HULL_MOVE * 0.8:
				_hull_at[id] = spot
				v.order_to(spot)




func _hulls_come(L, held: = {}) -> void :
	var lp: Vector3 = L.body.global_position
	var face: = heading
	var t: = _threat_bearing()
	if t != Vector3.INF and _flat(t, lp) > 1.0:
		face = _flat_dir(lp, t)
	var k: = 0
	for v: Vehicle in sq.hulls:
		if v == ride_hull and riding():
			continue
		if v.heli != null or v.bridger != null:
			continue
		var side: = -1.0 if k % 2 == 0 else 1.0
		var row: = float(k / 2)
		k += 1
		var id: = v.get_instance_id()
		if hull_alone.has(id) or held.has(id) or _flat(v.global_position, lp) <= HULL_FAR:
			continue


		if SQUAD_HULLS.keeps(self, v, lp):
			continue
		var off: = Vector2(side * HULL_SIDE * (0.6 if v.is_transport() else 1.0), 
			- (HULL_BEHIND + row * 9.0))
		var spot: = SQUAD_FORMATION.place(lp, face, off)

		if v.dest != Vector3.INF and _flat(v.dest, spot) < HULL_MOVE\
		and _flat(_hull_at.get(id, Vector3.INF), spot) < HULL_MOVE:
			continue
		_hull_at[id] = spot
		v.order_to(spot)









func _mech_hulls(L) -> Dictionary:
	var out: = {}
	var now: = _now()
	var game = sq.game
	if game == null or L == null or not is_instance_valid(L) or L.body == null:
		return out
	var mid: Vector3 = sq.centre()
	var pts: Array = MECH.threats(sq, mid)
	if pts.is_empty() and sq.cmd_at != Vector3.ZERO:
		pts = MECH.threats(sq, sq.cmd_at)
	if pts.is_empty():
		return out
	var t: Vector3 = MECH.centre_of(pts)
	var fresh: = now - _mech_since < MECH_FIGHT
	for v: Vehicle in sq.hulls:
		if v == null or not is_instance_valid(v) or v.dead or v.tracks_dead or v.heli != null\
		or not v.is_transport() or v.bay == null or v.bay.aboard() > 0:
			continue
		var id: = v.get_instance_id()
		if hull_alone.has(id) or (v == ride_hull and riding()):
			continue
		if v.hull_ammo != null and v.hull_ammo.busy():
			continue

		if not fresh and _flat(v.global_position, mid) > 60.0:
			continue
		var want: = Vector3.INF
		var advancing: bool = sq.attack_moving() or sq.cmd == Squad.Cmd.ASSAULT\
		or sq.cmd == Squad.Cmd.CAPTURE
		if advancing and MECH.open_ground(game, int(L.body.team), mid, t):
			want = MECH.shield_point(sq, v, t)
			if want == Vector3.INF:

				out[id] = true
				continue
		else:
			var had: Vector3 = _mech_post.get(id, Vector3.INF)
			if had == Vector3.INF or now - float(_mech_post_t.get(id, - INF)) > MECH_POST_KEEP:
				if _mech_side == 0.0:

					var back: = Vector3(mid.x - t.x, 0.0, mid.z - t.z)
					var perp: = Vector3( - back.z, 0.0, back.x)
					_mech_side = 1.0 if perp.dot(v.global_position - mid) >= 0.0 else -1.0
				had = MECH.support_post(game, v.global_position if _mech_drop == Vector3.INF else _mech_drop, 
					pts, _mech_side)
				_mech_post[id] = had
				_mech_post_t[id] = now
			want = had
		if want == Vector3.INF:
			continue
		out[id] = true
		var gone: Vector3 = _hull_at.get(id, Vector3.INF)
		if gone == Vector3.INF or _flat(gone, want) > 2.5:
			if _flat(v.global_position, want) > 3.0:
				_hull_at[id] = want
				v.order_to(want)
	return out





func _serve(dt: float) -> void :
	var live: Array = sq.alive()
	if live.is_empty():
		return
	var mean: = 0.0
	var deeds: = 0
	for m in live:
		m.served += dt
		mean += m.served
		var r = m.body.record if m.body != null else null
		if r != null:
			deeds += int(r.downs) + int(r.revives) * 2 + int(r.captures)
	mean /= float(live.size())
	if _deeds >= 0 and deeds > _deeds:
		sq.fight_xp += float(deeds - _deeds) * 18.0
		_fight_downs += deeds - _deeds
	_deeds = deeds
	var contact: = sq.in_contact()
	if _was_contact and not contact:
		sq.fight_xp += 25.0
		_quiet_since = _now()
	elif contact:
		_quiet_since = -1.0
		if not _was_contact:
			_fight_downs = 0
			_cheered = false
	_was_contact = contact
	sq.bond = mean + sq.fight_xp




func _cohesion_effects() -> void :
	var lvl: = float(sq.cohesion_level()) / 4.0
	var L = sq.leader
	var lp: = Vector3.INF
	var grade: = 0
	if L != null and is_instance_valid(L) and L.body != null and not L.body.dead\
	and not L.body.downed:
		lp = L.body.global_position
		if L.body.record != null:
			grade = int(L.body.record.grade)
	for m in sq.alive():
		var near: bool = lp != Vector3.INF and m.body.global_position.distance_to(lp) < 14.0
		m.body.squad_steady = 1.0 + (0.25 * lvl + 0.03 * float(grade) if near else 0.0)








func _fight_end() -> void :
	if not _pair.is_empty():
		_walk_up()
		return
	if not fx_on or _cheered or _fight_downs <= 0 or _quiet_since < 0.0:
		return
	var quiet: = _now() - _quiet_since
	if quiet < CHEER_QUIET:
		return




	var promo = sq.get_meta(&"promoted") if sq.has_meta(&"promoted") else null
	if not is_instance_valid(promo) or promo.dead or promo.downed or promo.brain == null\
	or promo.brain.squad != sq:
		promo = null


	if quiet > CHEER_WINDOW:
		_cheered = true
		sq.remove_meta(&"promoted")
		return
	var chance: = 0.35 + 0.12 * float(sq.cohesion_level())
	if promo == null and _roll() > chance and not cheer_always:
		_cheered = true
		return


	var live: Array = sq.alive()
	var best_a = null
	var best_b = null
	var best_d: = CHEER_WALK
	for a in live:
		if not _idle(a):
			continue
		for b in live:
			if b == a or not _idle(b):
				continue

			if promo != null and b != promo.brain:
				continue
			var d: float = a.body.global_position.distance_to(b.body.global_position)
			if d < best_d:
				best_d = d
				best_a = a
				best_b = b
	if best_a == null:
		return
	_cheered = true
	if promo != null:
		sq.remove_meta(&"promoted")


	var bp: Vector3 = best_b.body.global_position
	var ap: Vector3 = best_a.body.global_position
	var across: = Vector3.RIGHT
	var cam = sq.game.view_camera() if sq.game != null and sq.game.has_method("view_camera")\
	else null
	if cam != null:
		across = cam.global_transform.basis.x
		across.y = 0.0
		across = across.normalized() if across.length_squared() > 0.0001 else Vector3.RIGHT
	var side: = 1.0 if (ap - bp).dot(across) >= 0.0 else -1.0
	var spot: Vector3 = bp + across * side * CHEER_STAND
	var mp: TacticalMap = best_a.map
	if mp != null and mp.covers(spot) and (mp.is_solid_world(spot)\
	or not mp.walk_clear(ap, spot)):
		var ab: Vector3 = bp - ap
		ab.y = 0.0
		spot = bp - ab.normalized() * CHEER_STAND if ab.length() > CHEER_STAND else Vector3.INF
	best_a.meet(best_b.body, spot)
	best_b.meet(best_a.body, Vector3.INF)
	_pair = [best_a, best_b, _now() + 7.0, false]



func _walk_up() -> void :
	var a = _pair[0]
	var b = _pair[1]
	var gone: bool = not is_instance_valid(a) or not is_instance_valid(b)\
	or a.body == null or b.body == null
	if gone or _now() > float(_pair[2]) or ( not bool(_pair[3])\
	and ( not a.meeting() or not b.meeting())):
		if not gone:
			a.end_meet()
			b.end_meet()
		_pair.clear()
		return
	if bool(_pair[3]):

		if not a.body.signalling() and not b.body.signalling():
			a.end_meet()
			b.end_meet()
			_pair.clear()
		return
	var d: float = a.body.global_position.distance_to(b.body.global_position)
	if d <= Soldier.HIGH_FIVE_REACH and not a.body.is_moving():
		if a.body.high_five(b.body):
			cheers += 1
			_pair[3] = true
			_say(a.body, &"sq_cheer")
			var talk = sq.game.get("squad_talk") if sq.game != null else null
			if talk != null:
				talk.drill_line(b.body, &"sq_cheer_ack", 0.9)


func _idle(m) -> bool:
	if m == null or not is_instance_valid(m) or m.body == null:
		return false
	var s: Soldier = m.body
	return not s.dead and not s.downed and not s.is_moving() and not s.throwing\
	and not s.firing_rpg and s.carrier == null and not s.below\
	and not m.has_target() and s.drag_target == null and s.heal_target == null\
	and not s.signalling() and (s.prone == null or not s.prone.active())\
	and not m.meeting() and not s.reloading and m.stack_at == Vector3.INF\
	and (m.state == SoldierBrain.State.ADVANCE or m.state == SoldierBrain.State.IN_COVER)




func _roll() -> float:
	var h: = hash([sq.get_instance_id(), firms, marches, _fight_downs, sq.bond])
	return float(absi(h) % 1000) / 1000.0




func _door_touch() -> void :
	if not fx_on:
		return
	var stacked: = sq.breach == Squad.Breach.STACK or sq.breach == Squad.Breach.PEEK\
	or sq.breach == Squad.Breach.FRAG
	var live: Array = sq.alive()
	if not stacked:
		for m in live:
			if m.body.stack_touch:
				m.body.stack_touch = false
				m.body.escort_touch = null
		return
	var posts: Array = []
	for m in live:
		if m.peek_post != Vector3.INF:
			posts.append(m)
	for m in live:
		if posts.has(m):
			if m.body.stack_touch:
				m.body.stack_touch = false
				m.body.escort_touch = null
			continue
		var best = null
		var best_d: = TOUCH_NEAR
		for p in posts:
			var d: float = m.body.global_position.distance_to(p.body.global_position)
			if d < best_d:
				best_d = d
				best = p
		if best != null:
			if m.body.escort_touch != best.body:
				touches += 1
			m.body.stack_touch = true
			m.body.escort_touch = best.body
		elif m.body.stack_touch:
			m.body.stack_touch = false
			m.body.escort_touch = null




func _say(who, bank: StringName) -> void :
	if who == null or not is_instance_valid(who) or sq.game == null:
		return
	var body = who.body if who is SoldierBrain else who
	var talk = sq.game.get("squad_talk")
	if talk != null and body != null:
		talk.drill_line(body, bank)


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


static func _flat_dir(a: Vector3, b: Vector3) -> Vector3:
	var d: = Vector3(b.x - a.x, 0.0, b.z - a.z)
	return d.normalized() if d.length_squared() > 1e-06 else Vector3.ZERO


func _nobody_down() -> bool:
	for m in sq.members:
		if is_instance_valid(m) and m.body != null and m.body.downed and not m.body.dead:
			return false
	return true




func walk_hull() -> Vehicle:
	var n: = 0
	var all: = 0
	var hull: Vehicle = null
	for m in sq.members:
		if not is_instance_valid(m) or m.body == null or m.body.dead or m.body.downed:
			continue
		all += 1
		var hb = m.body.hull_body
		if hb != null and hb.hull != null and is_instance_valid(hb.hull):
			n += 1
			hull = hb.hull
	return hull if n > 0 and n * 2 >= all else null



func word() -> String:
	if riding():
		return RIDE_NAME[ride]

	var wh: = walk_hull()
	if wh != null:
		return "WITH THE %s" % str(Vehicle.KIND_NAME[wh.kind])
	if firm:
		return "HOLDING"
	if (net_marching if Net.puppet() else marching()):
		return "ON THE MOVE"
	return ""







var _defile: = false

var _water = null

var _carrot: = {}
var _tan: = {}

var _behind: = {}



var _stepping: = false

const CARROT: = 4.0


func _defile_step(L) -> void :
	var was: = _defile
	_defile = false
	_water = null
	if not CROSSING_FILE.on or L == null or not is_instance_valid(L) or L.body == null or L.game == null:
		return
	var arena = L.game.get("arena")
	if arena == null:
		return
	var w = arena.get("water")
	if w != null and is_instance_valid(w) and w.has_water():
		_water = w
	_defile = CROSSING_FILE.at(arena, L.body.global_position, heading, L.body.path, L.body.path_index)
	if _defile and not was:
		CROSSING_FILE.files += 1
	if not _defile and not _carrot.is_empty():
		_carrot.clear()
		_tan.clear()
		_behind.clear()







func _trail_carrot(m, depth: float, y: float) -> Vector3:
	var L = sq.leader
	var here: Vector3 = L.body.global_position
	var me: Vector3 = m.body.global_position

	var at: = here
	var arc: = 0.0
	var best: = (me.x - here.x) * (me.x - here.x) + (me.z - here.z) * (me.z - here.z)
	var best_arc: = 0.0
	for i in range(_trail.size() - 1, -1, -1):
		var q: Vector3 = _trail[i]
		var sx: = q.x - at.x
		var sz: = q.z - at.z
		arc += sqrt(sx * sx + sz * sz)
		var dx: = me.x - q.x
		var dz: = me.z - q.z
		var d: = dx * dx + dz * dz
		if d < best:
			best = d
			best_arc = arc
		at = q



	if best_arc < depth - 0.5:
		if _stepping:
			_carrot[m] = Vector3(me.x, y, me.z)
			_tan[m] = Vector3.ZERO
			_behind[m] = 0.0
		return Vector3(me.x, y, me.z)
	var want: = maxf(depth, best_arc - CARROT)
	var p: = _trail_at(want)

	var ahead: = _trail_at(maxf(want - 1.0, 0.0))
	var t: = Vector3(ahead.x - p.x, 0.0, ahead.z - p.z)
	if t.length_squared() < 0.0004:
		t = Vector3(heading.x, 0.0, heading.z)
	p.y = y
	if _stepping:
		_carrot[m] = p
		_tan[m] = t.normalized() if t.length_squared() > 1e-08 else Vector3.ZERO
		_behind[m] = maxf(best_arc - depth, 0.0)
	return p





func _on_bank(p: Vector3) -> bool:
	return _water != null and float(_water.edge_at(Vector2(p.x, p.z))) < WaterNet.BANK_RUN
