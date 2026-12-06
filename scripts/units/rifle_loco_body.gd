class_name RifleLocoBody
extends RefCounted










































const RLT: = preload("res://scripts/units/rifle_loco_take.gd")
const ACT_SPLICE: = preload("res://scripts/units/act_splice.gd")

enum Act{NONE, ON}


const HAND_IN: = 0.4
const HAND_OUT: = 0.4
const OUT_WAIT_MS: = 250

const MV_XF: = 0.3

const GO_V: = 0.3
const HALT_V: = 0.15
const HALT_T: = 0.25


const LOW_OFF: = 0.3
const LOW_ON: = 0.12

const RUN_FROM: = 1.1
const RUN_TO: = 0.9
const RUN_RATE: = 3.0





const RUN_UP: = 3.4
const RUN_DOWN: = 2.9
static var run_switch: = not UserArgs.args.has("--oldrlrun")
var _run_on: = false





static var lock_on: = UserArgs.args.has("--rllock")
var lock_at: Array = [Vector3.INF, Vector3.INF]
var lock_w: Array = [0.0, 0.0]

var step_t: Array = [-1.0, -1.0]
var step_from: Array = [Vector3.INF, Vector3.INF]

var stats_steps: = 0
var stats_steps_frames: = 0
const AIM_RATE: = 3.0
const V_SMOOTH: = 8.0

const DIR_RATE: = 4.0

const CYC_WRAP: = 12.0


static var starts_on: = not UserArgs.args.has("--norlstarts")
enum Ph{LOCO, START, STOP, TURN, TURNSTART}



static var tense_on: = not UserArgs.args.has("--norltense")
const TENSE_RATE: = 3.0








static var turnstarts_on: = UserArgs.args.has("--rlturnstarts")
const TURNSTART_MIN: = deg_to_rad(60.0)
const TURNSTART_180: = deg_to_rad(135.0)






const TS_PACE: = 2.3
const TS_SLACK: = 0.3




static var turnstarts_in_drill: = UserArgs.args.has("--rlturnstartsdrill")


static var turns_on: = not UserArgs.args.has("--norlturns")
const TURN_MIN: = deg_to_rad(25.0)
const TURN_90: = deg_to_rad(67.5)
const TURN_180: = deg_to_rad(135.0)

const TURN_STILL_RATE: = deg_to_rad(8.0)
const TURN_STOPPED: = 0.25



const START_ARC: = deg_to_rad(10.0)




const TURNFIRST_MAX: = deg_to_rad(100.0)
const FACE_ROUTE: = deg_to_rad(20.0)
const TURNFIRST_HOLD: = 1.5






static var pace_hold: = UserArgs.args.has("--rlpacehold")
static var turn_first_on: = UserArgs.args.has("--rlturnfirst")



static var face_hold: = UserArgs.args.has("--rlfacehold")
const ROUTE_GO: = 0.3

const START_SLACK: = 0.9

const STEP_CLOCK_MIN: = 0.35

const SL_XF: = 0.22
const SETTLE_XF: = 0.4

const XF: = 0.22


const PHASE_TOL: = 0.06
const LEFT_TOL: = 0.12



const FALLBACK_LEFT: = 1.0
const FALLBACK_XF: = 0.3



const JOIN_SKIP_LEFT: = 2.0

const STOP_LOOK: = 5.0
const STOP_ARC: = deg_to_rad(15.0)



const SHORT_STOPS: = false
const STOP_RUN_MAX: = 0.25

const WARP_MAX: = 0.18
const WARP_RATE: = 3.0

const OFF_TAKE: = deg_to_rad(20.0)

const HOLD_STALE: = 4

static var debug_on: = UserArgs.args.has("--rldebug")


func _dbg(what: String) -> void :
	if debug_on:
		print("[rlact] %.2f %s %s: %s" % [Time.get_ticks_msec() / 1000.0, man.name, ["LOCO", "START", "STOP", "TURN", "TURNSTART"][int(ph)], what])

var man: Soldier = null
var act: = Act.NONE
var _spliced: = false
var _w: = 0.0
var _mv: = 0.0
var _mv_want: = 0.0
var _cyc: = 0.0
var _run_w: = 0.0
var _aim_w: = 0.0
var _idle_t: = 0.0
var _dir: = Vector2(0.0, 1.0)
var _v_s: = Vector2.ZERO
var _real_s: = 0.0
var _halt_t: = 0.0
var _d_last: = Vector3.ZERO
var _hand_in_due: = false
var _hand_out_due: = false
var _out_msec: = 0
var _low: = false
var _set: = {}




var ph: = Ph.LOCO
var row: RLT.Row = null
var t: = 0.0
var _slot: = 0
var _node: Array = [null, null]
var _clip: Array = [&"", &""]
var _from_row: RLT.Row = null
var _from_t: = 0.0
var _xf: = 1.0
var _sl: = 0.0
var _sl_want: = 0.0
var _sl_len: = SL_XF
var _pace: = INF
var _push_frame: = -100
var _d_done: = 0.0
var _warp: = 1.0
var _warp_want: = 1.0
var _pick: Array = []
var _settling: = false

var _stops_now: Array = []
var _xf_len: = XF


var _yaw0: = 0.0
var _turned: = 0.0
var _yaw_total: = 0.0
var _turn_still: = 0.0

var _tf_t: = -1.0

var _tense_w: = 0.0
var _ts_done: = 0.0

var _ts_anchor: = -1.0
var _spliced_tense: = false

const AIM_EVERY: = 3
var _aim_n: = 0

static var stats: = {"acts": 0, "spliced": 0, "ended": 0, "no_copy": 0, "refused": 0, "starts": 0, "joins": 0, 
	"stops": 0, "stops_warped": 0, "stops_short": 0, "stops_from_start": 0, "stops_late": 0, "off_take": 0, "sent_on": 0, 
	"halted": 0, "turns": 0, "turns_short": 0, "turnstarts": 0, "ts_aborted": 0}


static var suspended: = false


func _init(p_man: Soldier) -> void :
	man = p_man


func active() -> bool:
	return act != Act.NONE




static func rifle_kind(k: int) -> bool:
	return k == SoldierClass.Kind.RIFLEMAN or k == SoldierClass.Kind.MARKSMAN or k == SoldierClass.Kind.ENGINEER\
	or k == SoldierClass.Kind.MEDIC or k == SoldierClass.Kind.SUPPORT or k == SoldierClass.Kind.SNIPER\
	or k == SoldierClass.Kind.SPOTTER











const CQB_R: = 12.0
static var cqb_on: = not UserArgs.args.has("--norlcqb")


static func in_drill(s: Soldier) -> bool:
	if not cqb_on or not RLT.enabled or s == null or s.brain == null:
		return false
	var sq = s.brain.squad
	if sq == null:
		return false
	var bc = sq.block_clear
	if bc != null and bc.b != null and bc.b.contains(s.global_position, 0.3):
		return true
	if int(sq.breach) >= Squad.Breach.STACK and sq.breach_at != Vector3.INF:
		return Vector2(s.global_position.x - sq.breach_at.x, s.global_position.z - sq.breach_at.z).length() < CQB_R
	return false






const INSIDE_PAD: = 2.0
const CQB_HOME: = preload("res://scripts/ai/cqb_home.gd")


static func may_draw(s: Soldier) -> bool:
	if RLT.everyone:
		return true
	if s == null or s.below:
		return false
	return CQB_HOME.building_of(s.game, s.global_position, INSIDE_PAD) != null



static func wants_main(s: Soldier) -> bool:
	if not RLT.enabled or s == null:
		return false

	var rb: RefCounted = s.rifle_loco_body
	if rb != null and rb.active():
		return true
	return may_draw(s)






var why: = ""


func _free() -> bool:
	why = _why_not()
	return why == ""


func _why_not() -> String:
	var s: = man
	if suspended:
		return "suspended"
	if s.dead or s.downed:
		return "down"
	if s.below:
		return "below"

	if not may_draw(s):
		return "outside"


	if s.limp_w > 0.002 and Soldier.LIMP_TAKE.on():
		return "limping"
	if s.dive_clip != null:
		return "dive take"
	if s._pose != null and s._pose.door_kick > 0.002:
		return "door kick"
	if s.game == null or s._pose == null:
		return "no pose"
	var k: int = s.cls.kind if s.cls != null else SoldierClass.Kind.RIFLEMAN
	if not rifle_kind(k):
		return "not a rifle"

	if s.global_position.y < - TrenchNet.DEPTH * 0.45:
		return "trench floor"

	var drill: = in_drill(s)

	var low: = maxf(s.crouch_amount, s.crouch_target)
	if drill:
		_low = false
	elif _low:
		if low < LOW_ON and s._kneel_lin < 0.02:
			_low = false
	elif low > LOW_OFF or s._kneel_lin > 0.05:
		_low = true
	if _low:
		return "kneel" if s._kneel_lin > 0.05 else "crouched"
	if s.reloading:
		return "reloading"
	if not drill and s.brain != null and s.brain.state == SoldierBrain.State.IN_COVER:
		return "in cover"
	if not drill and s.brain != null and s.brain.state == SoldierBrain.State.PEEK:
		return "peeking"
	if s.prone != null and s.prone.active():
		return "prone"
	if s.traversing_trench() or s.traversing_ladder() or s.carrier != null or s.ride_pose != Soldier.Ride.NONE:
		return "trench/ladder/carried/riding"



	if s.stairs != null:
		return "on a stair"
	if s.throwing:
		return "throwing"
	if s.blind_fire or s.firing_rpg or s.in_melee or s.mounting_weapon or s.on_gun != null\
	or s.digging or s.seated or s.crawling or s.surrendered or s.aiding:
		return "busy (blind fire/rpg/melee/gun/dig/seat/crawl/aid)"
	if s.drag_body != null or s.drag_target != null or s.heal_target != null:
		return "drag/heal"
	if s.vault_state != Soldier.Vault.NONE or s.blast_state != Soldier.Blast.NONE or s.dive_weight > 0.002:
		return "vault/blast/dive"
	if s.aid_body != null and s.aid_body.active():
		return "aid take"
	if s.cqb_body != null and s.cqb_body.owns():
		return "cqb take"
	if s.crouch_body != null and s.crouch_body.active():
		return "crouch set"
	if s.cover_body != null and s.cover_body.active():
		return "cover take"
	if s.cover_entry_active():
		return "cover entry"
	var rc = s.get(&"run_cover")
	if rc != null and rc.active():
		return "run to cover"

	var p: SoldierPose = s._pose
	for key in [&"lip_take_w", &"blind_take_w", &"cqb_w", &"run_cover_w", &"wall_take_w", &"cover_take_w", 
			&"drag_take_w", &"hurt_w", &"scoot_w", &"crouch_w"]:
		var v = p.get(key)
		if v != null and float(v) > 0.002:
			return String(key)
	return ""






func push(delta: float) -> void :
	var p: SoldierPose = man._pose
	if p == null:
		return
	if man.dead or man.downed:

		if act != Act.NONE and p.downed >= 0.998:
			_end(true)
		_publish(p)
		return
	var free: = _free()
	if act == Act.NONE:
		if not (free and RLT.ready() and _start()):
			_publish(p)
			return
	elif not free and not _hand_out_due:
		_end()
	_push_frame = Engine.get_physics_frames()
	_step(delta)
	if act != Act.NONE:
		_write()
	_publish(p)


func _start() -> bool:
	if not _spliced and not _splice():
		stats.refused += 1
		return false
	act = Act.ON
	_idle_t = randf() * 14.0
	_aim_w = 1.0 if man.aiming else 0.0
	var lv0: = _local_v()
	_v_s = lv0
	_real_s = lv0.length()
	if lv0.length() > GO_V:
		_dir = lv0.normalized()
		_mv = 1.0
		_mv_want = 1.0
	else:
		_mv = 0.0
		_mv_want = 0.0
	_run_w = _want_run(lv0.length())
	_halt_t = 0.0
	man._pose.request_snapshot()
	_hand_in_due = true
	_w = 0.0
	_d_last = man.global_position
	stats.acts += 1
	return true




func _local_v() -> Vector2:
	var v: = man._planar_velocity
	var fwd: = - man.global_transform.basis.z
	var left: = - man.global_transform.basis.x
	return Vector2(v.dot(left), v.dot(fwd))


func _step(delta: float) -> void :
	var p: SoldierPose = man._pose
	if _hand_in_due and p.snap_fresh():
		p.start_snapshot_fade(HAND_IN, true, true, true, SoldierPose.SNAP_SMOOTH, false, 1)
		_hand_in_due = false
		_w = 1.0
	if _hand_out_due:
		if p.snap_fresh():
			p.start_snapshot_fade(HAND_OUT, true, true, true, SoldierPose.SNAP_SMOOTH, false, -1)
			_off_now()
		elif SimClock.ms() - _out_msec > OUT_WAIT_MS:
			stats.no_copy += 1
			_end(true)
		else:
			p.keep_snapshot_fresh()
		return
	_v_s = _v_s.lerp(_local_v(), 1.0 - exp( - V_SMOOTH * delta))
	var speed: = _v_s.length()

	var at: = man.global_position
	var real_moved: = minf(Vector2(at.x - _d_last.x, at.z - _d_last.z).length(), maxf(speed, 0.3) * delta * 2.0)
	_d_last = at
	_real_s = lerpf(_real_s, real_moved / maxf(delta, 0.0001), 1.0 - exp( - V_SMOOTH * delta))
	_aim_w = move_toward(_aim_w, 1.0 if man.aiming else 0.0, delta * AIM_RATE)
	_idle_t += delta

	if _xf < 1.0:
		_xf = minf(1.0, _xf + delta / _xf_len)
		if _xf >= 1.0:
			_from_row = null
	if _from_row != null:
		_from_t = minf(_from_t + delta, _from_row.length)
	_sl = move_toward(_sl, _sl_want, delta / _sl_len)
	if ph == Ph.LOCO:
		if speed > GO_V:
			_halt_t = 0.0
			_mv_want = 1.0
		elif speed < HALT_V:
			_halt_t += delta
			if _halt_t >= HALT_T:
				if debug_on and _mv_want > 0.5:
					_dbg("halted on the loops (no stop): run %.2f, way %.0f deg, last pick %s" % [_run_w, 
						rad_to_deg(_dir.angle_to(Vector2(0.0, 1.0))), str(_pick.slice(1)) if not _pick.is_empty() else "none"])
				_mv_want = 0.0
		_mv = move_toward(_mv, _mv_want, delta / MV_XF)

		if row != null and _sl > 0.0:
			t = minf(t + delta, row.length)
	elif _sl >= 0.999:

		_mv = _mv_want
	if speed > 0.15:

		var want: = _v_s / speed
		var a: = _dir.angle_to(want)
		_dir = _dir.rotated(clampf(a, - DIR_RATE * delta, DIR_RATE * delta)).normalized()
	_run_w = move_toward(_run_w, _want_run(speed), delta * RUN_RATE)

	var want_tense: = 0.0
	if tense_on and not man.aiming and RLT.row("rl_tense_f") != null:
		want_tense = smoothstep(0.55, 0.85, _dir.y) * (1.0 - _run_w)
	if ph == Ph.LOCO or _sl < 0.999:
		_tense_w = move_toward(_tense_w, want_tense, delta * TENSE_RATE)
	_warp = move_toward(_warp, _warp_want, delta * WARP_RATE)
	var stride: = _stride()
	if stride > 0.01:
		_cyc = fposmod(_cyc + _real_s * delta / stride * _warp, CYC_WRAP)
	if not starts_on or man.net_puppet:
		return
	match ph:
		Ph.LOCO:
			_loco_turns(delta, speed)
		Ph.START:
			_start_step(delta, speed, real_moved)
		Ph.STOP:
			_stop_step(delta, speed)
		Ph.TURN:
			_turn_step(delta, speed)
		Ph.TURNSTART:
			_turnstart_step(delta, speed, real_moved)







func holds_facing() -> bool:
	return face_hold and act != Act.NONE and not man.net_puppet and (ph == Ph.START or ph == Ph.STOP) and _pushed_lately()




func pace_limit() -> float:
	if not pace_hold or act == Act.NONE or not _pushed_lately():
		return INF
	if ph == Ph.START or ph == Ph.STOP:
		return _pace
	if (ph == Ph.LOCO or ph == Ph.TURN) and (_start_due() or _turn_first_due()):
		return 0.0
	return INF


func _pushed_lately() -> bool:
	return Engine.get_physics_frames() - _push_frame <= HOLD_STALE


func _hold_pace(v: float) -> void :
	_pace = v




	if pace_hold and man._pace_frame < 0:
		man.cap_pace(INF)


func _route_left() -> float:
	var s: = man
	if s.path.is_empty() or s.path_index >= s.path.size():
		return 0.0
	var at: = s.global_position
	var d: = Vector2(s.path[s.path_index].x - at.x, s.path[s.path_index].z - at.z).length()
	for i in range(s.path_index + 1, s.path.size()):
		d += Vector2(s.path[i].x - s.path[i - 1].x, s.path[i].z - s.path[i - 1].z).length()
	return d



func _route_local() -> Vector2:
	var s: = man
	if s.path.is_empty() or s.path_index >= s.path.size():
		return Vector2.ZERO
	var to: Vector3 = s.path[s.path_index] - s.global_position
	if Vector2(to.x, to.z).length() < 0.25 and s.path_index + 1 < s.path.size():
		to = s.path[s.path_index + 1] - s.global_position
	to.y = 0.0
	if to.length() < 0.01:
		return Vector2.ZERO
	var fwd: = - man.global_transform.basis.z
	var left: = - man.global_transform.basis.x
	return Vector2(to.dot(left), to.dot(fwd)).normalized()




func _start_due() -> bool:
	if not starts_on or man.net_puppet or _mv > 0.05 or man.station_at.x < INF:
		return false

	if _sl > 0.05 and ph != Ph.TURN:
		return false
	var left: = _route_left()
	if left < ROUTE_GO:
		return false
	var d: = _route_local()
	if d == Vector2.ZERO:
		return false


	if _faces_route(d) and absf(d.angle_to(Vector2(0.0, 1.0))) > START_ARC:
		return false
	return _start_row(left) != null



func _faces_route(d: Vector2) -> bool:
	var f: = man.desired_facing
	f.y = 0.0
	if f.length_squared() < 0.0001:
		return false
	var fwd: = - man.global_transform.basis.z
	var lft: = - man.global_transform.basis.x
	var fl: = Vector2(f.dot(lft), f.dot(fwd)).normalized()
	return absf(fl.angle_to(d)) <= FACE_ROUTE



func _rows_for(kind: String, d: Vector2, arc: float) -> Array:
	var out: = []
	if d == Vector2.ZERO:
		return out

	var low: = tense_on and ( not man.aiming if kind == "start" else _tense_w > 0.5)
	if low:
		for key in (RLT.TSTART_KEYS if kind == "start" else RLT.TSTOP_KEYS):
			var rt: = RLT.row(key)
			if rt != null and rt.dir != Vector2.ZERO and absf(rt.dir.angle_to(d)) <= arc:
				out.append(rt)
		if not out.is_empty():
			return out
	for key in (RLT.START_KEYS if kind == "start" else RLT.STOP_KEYS):
		var r: = RLT.row(key)
		if r != null and r.dir != Vector2.ZERO and absf(r.dir.angle_to(d)) <= arc:
			out.append(r)
	return out




func _turn_first_due() -> bool:
	if not turn_first_on or not starts_on or man.net_puppet or _mv > 0.05 or man.station_at.x < INF or _tf_t >= TURNFIRST_HOLD:
		return false
	if _sl > 0.05 and ph != Ph.TURN:
		return false
	var left: = _route_left()
	if left < ROUTE_GO:
		return false
	var d: = _route_local()
	if d == Vector2.ZERO:
		return false
	var off: = absf(d.angle_to(Vector2(0.0, 1.0)))
	if off <= START_ARC or off > TURNFIRST_MAX:
		return false

	if not _faces_route(d):
		return false

	return _start_row(left, Vector2(0.0, 1.0)) != null




func _start_row(left: float, way: = Vector2.ZERO) -> RLT.Row:
	var ms: = Soldier.MODEL_SCALE
	var fits: Array = []
	var d: = way if way != Vector2.ZERO else _route_local()
	for r in _rows_for("start", d, START_ARC):
		if r.dist.size() > 1 and left >= r.dist_at(r.join_t) * ms + START_SLACK:
			fits.append(r)
	if fits.is_empty():
		return null
	return fits[0] if fits.size() == 1 else fits[(man.get_instance_id() + Engine.get_physics_frames()) % 2]



func _cross_slot(to: RLT.Row, at: float, fade: = XF) -> void :
	_pace = INF
	_xf_len = fade
	if row != null and _sl > 0.001:
		_from_row = row
		_from_t = t
		_xf = 0.0
		_slot = 1 - _slot
	else:
		_from_row = null
		_xf = 1.0
	row = to
	t = clampf(at, 0.0, to.length)
	_set_clip(_slot, to.clip)


func _set_clip(i: int, clip: StringName) -> void :
	if _node[i] == null or _clip[i] == clip:
		return
	(_node[i] as AnimationNodeAnimation).animation = StringName("robot/" + String(clip))
	_clip[i] = clip



func _loco_turns(_delta: float, speed: float) -> void :
	if _turnstart_due():
		var rts: = _turnstart_row()
		if rts != null:
			_begin_turnstart(rts)
			return
	if _start_due():
		var r: = _start_row(_route_left())
		if r != null:
			_tf_t = -1.0
			_begin_start(r)
			return
	if _turn_first_due():

		_tf_t = maxf(_tf_t, 0.0) + _delta
		if turns_on and absf(_turn_left()) >= TURN_MIN:
			_maybe_turn()
		return
	_tf_t = -1.0
	if turns_on and _mv < 0.05 and _sl < 0.05 and speed < HALT_V and _route_left() < ROUTE_GO:
		_maybe_turn()
		if ph == Ph.TURN:
			return
	_warp_want = 1.0
	if _mv < 0.9 or _sl > 0.05 or speed < GO_V or _run_w > STOP_RUN_MAX or man.station_at.x < INF:
		_pick = []
		return
	if man.path_index < man.path.size() - 2:
		_pick = []
		return


	_stops_now = _rows_for("stop", _dir, STOP_ARC)
	var rd: = _route_local()
	if _stops_now.is_empty() or rd == Vector2.ZERO or absf(rd.angle_to((_stops_now[0] as RLT.Row).dir)) > STOP_ARC:
		_pick = []
		return
	var left: = _route_left()
	if left <= 0.0 or left > STOP_LOOK:
		_pick = []
		return
	_aim_n += 1
	if _pick.is_empty() or (_aim_n + man.get_instance_id()) % AIM_EVERY == 0 or left <= FALLBACK_LEFT:
		_aim_stop(left, fposmod(_cyc, 1.0), true)
	elif left <= float(_pick[2]) + 0.02:
		_go_stop(_pick[0], float(_pick[1]), SL_XF)
		stats.stops_warped += 1




func _turnstart_due() -> bool:
	if not turnstarts_on or not starts_on or man.net_puppet or _mv > 0.05 or man.station_at.x < INF:
		return false
	if not turnstarts_in_drill and in_drill(man):
		return false


	if _sl > 0.05 and ph != Ph.TURN:
		return false
	var left: = _route_left()
	if left < ROUTE_GO:
		return false
	var d: = _route_local()
	if d == Vector2.ZERO or absf(d.angle_to(Vector2(0.0, 1.0))) < TURNSTART_MIN or not _faces_route(d):
		return false

	if Engine.get_physics_frames() - int(man._travel_face_frame) > 2:
		return false
	var r: = _turnstart_row()
	return r != null and left >= r.dist_at(r.join_t) * Soldier.MODEL_SCALE + START_SLACK




func _turnstart_row() -> RLT.Row:
	var d: = _route_local()
	if d == Vector2.ZERO:
		return null
	var a: = Vector2(0.0, 1.0).angle_to(d)

	var side: = "l" if d.x > 0.0 else "r"
	var deg: = 180 if absf(a) >= TURNSTART_180 else 90
	var r: RLT.Row = null
	if tense_on and not man.aiming:
		r = RLT.row("rl_turnstart_tense_%s%d" % [side, deg])
	if r == null:
		r = RLT.row("rl_turnstart_aim_%s%d" % [side, deg])
	return r if r != null and r.yaw.size() > 1 and r.dist.size() > 1 else null


func _begin_turnstart(r: RLT.Row) -> void :
	_cross_slot(r, 0.0)
	ph = Ph.TURNSTART
	_sl_want = 1.0
	_sl_len = SL_XF
	_yaw0 = man.global_rotation.y
	_turned = 0.0
	_yaw_total = _turn_left()
	if absf(_yaw_total) < 0.1:
		_yaw_total = r.turn
	_turn_still = 0.0
	_ts_done = 0.0
	_ts_anchor = -1.0
	_halt_t = 0.0
	_settling = false

	_tense_w = 1.0 if r.gait == "tense" else 0.0
	stats.turnstarts += 1
	_dbg("turn-start %s for %.0f deg, route %.2f m" % [r.key, rad_to_deg(_yaw_total), _route_left()])







func _turnstart_step(delta: float, speed: float, real_moved: float) -> void :
	var ms: = Soldier.MODEL_SCALE
	var yaw_now: = man.global_rotation.y
	var dy: = wrapf(yaw_now - _yaw0, - PI, PI)
	_turned += dy
	_yaw0 = yaw_now
	if absf(dy) < TURN_STILL_RATE * delta and speed < HALT_V:
		_turn_still += delta
	else:
		_turn_still = 0.0
	var share: = clampf(_turned / _yaw_total, 0.0, 1.0) if absf(_yaw_total) > 0.001 else 1.0
	if share < 0.9 and _ts_anchor < 0.0:

		var rd: = _route_local()
		var push: = lerpf(0.12, 1.0, smoothstep(0.17, 0.87, rd.y if rd != Vector2.ZERO else 1.0))
		if speed > push * TS_PACE + TS_SLACK:
			_dbg("turn-start let go: %.2f m/s against the push's %.2f, %.0f%% round" % [speed, push * TS_PACE, 
				100.0 * share])
			stats.ts_aborted += 1
			_to_move()
			return
	var want: = t
	if share < 0.9 and _ts_anchor < 0.0:

		want = row.time_at_yaw(row.turn * share)
		if _turn_still >= TURN_STOPPED:

			want = t + delta
	else:

		if _ts_anchor < 0.0:
			_ts_anchor = row.dist_at(t)
			_ts_done = 0.0
		_ts_done += real_moved
		want = maxf(row.time_at_dist(_ts_anchor + _ts_done / ms), t + delta * STEP_CLOCK_MIN)
	t = clampf(want, t, minf(t + delta * 2.0, row.length))
	_mv_want = 1.0
	if t >= row.join_t and _joins_now():
		_cyc = row.join_cyc
		_mv = 1.0
		_mv_want = 1.0
		_dir = Vector2(0.0, 1.0)
		_tense_w = 1.0 if row.gait == "tense" else 0.0
		ph = Ph.LOCO
		_sl_want = 0.0
		_sl_len = SL_XF
		_halt_t = 0.0
		stats.joins += 1
		_dbg("turn-start joined the %s at %.2f s, turned %.0f deg" % [row.gait, t, rad_to_deg(_turned)])
		return
	if _route_left() < 0.05 and speed < HALT_V:
		_halt_t += delta
		if _halt_t >= HALT_T:
			_to_still(SETTLE_XF)
			stats.halted += 1
			return
	else:
		_halt_t = 0.0

	var sph: = row.phase_at(t)
	if sph >= 0.0 and share >= 0.9 and man.path_index >= man.path.size() - 2:
		var left: = _route_left()
		if left > 0.0 and left <= STOP_LOOK:
			_stops_now = _rows_for("stop", row.dir, STOP_ARC)
			_aim_stop(left, sph, false)




func _joins_now() -> bool:
	return _route_left() > JOIN_SKIP_LEFT or man.path_index < man.path.size() - 2 or t >= row.length - 0.4


func _begin_start(r: RLT.Row) -> void :
	_cross_slot(r, 0.0)
	ph = Ph.START
	_sl_want = 1.0
	_sl_len = SL_XF
	_d_done = 0.0
	_halt_t = 0.0
	_settling = false
	_dir = r.dir
	_tense_w = 1.0 if r.gait == "tense" else 0.0
	stats.starts += 1
	_dbg("start %s, route %.2f m, its way %.0f deg off his facing" % [r.key, _route_left(), 
		rad_to_deg(_route_local().angle_to(Vector2(0.0, 1.0)))])



func _turn_left() -> float:
	var f: = man.desired_facing
	f.y = 0.0
	if f.length_squared() < 0.0001:
		return 0.0
	var cur: = - man.global_transform.basis.z
	cur.y = 0.0
	if cur.length_squared() < 0.0001:
		return 0.0
	return cur.normalized().signed_angle_to(f.normalized(), Vector3.UP)




func _maybe_turn() -> void :
	var a: = _turn_left()
	if absf(a) < TURN_MIN:
		return
	var deg: = 45 if absf(a) < TURN_90 else (90 if absf(a) < TURN_180 else 180)
	var side: = "l" if a > 0.0 else "r"
	var r: RLT.Row = null
	if _aim_w < 0.5:
		r = RLT.row("rl_turn_tense_%s%d" % [side, deg])
	if r == null:
		r = RLT.row("rl_turn_aim_%s%d" % [side, deg])
	if r == null or r.yaw.size() < 2:
		return
	_cross_slot(r, 0.0, SL_XF)
	ph = Ph.TURN
	_sl_want = 1.0
	_sl_len = SL_XF
	_yaw0 = man.global_rotation.y
	_turned = 0.0
	_yaw_total = a
	_turn_still = 0.0
	_halt_t = 0.0
	stats.turns += 1
	_dbg("turn %s for %.0f deg" % [r.key, rad_to_deg(a)])


func _turn_step(delta: float, speed: float) -> void :
	var yaw_now: = man.global_rotation.y
	var dy: = wrapf(yaw_now - _yaw0, - PI, PI)
	_turned += dy
	_yaw0 = yaw_now
	if absf(dy) < TURN_STILL_RATE * delta:
		_turn_still += delta
	else:
		_turn_still = 0.0
	var share: = clampf(_turned / _yaw_total, 0.0, 1.0) if absf(_yaw_total) > 0.001 else 1.0
	var tt: = row.time_at_yaw(row.turn * share)
	if share >= 0.97 or (_turn_still >= TURN_STOPPED and share >= 0.5):

		t = minf(maxf(t, tt) + delta, row.length)
	else:
		t = maxf(t, tt)
	var rem: = _turn_left()
	if _tf_t >= 0.0:
		_tf_t += delta
	if _turnstart_due():
		var rts: = _turnstart_row()
		if rts != null:
			_begin_turnstart(rts)
			return
	if _start_due():
		var r: = _start_row(_route_left())
		if r != null:
			_tf_t = -1.0
			_begin_start(r)
			return
	if t >= row.length - 0.02:
		_to_still(SETTLE_XF)
	elif _turn_still >= TURN_STOPPED and share < 0.5:

		_to_still(SETTLE_XF)
		stats.turns_short += 1
	elif speed > GO_V * 2.0:
		_to_move()
	elif absf(rem) >= TURN_MIN and (signf(rem) != signf(_yaw_total) or absf(rem) > absf(_yaw_total - _turned) + deg_to_rad(30.0)):

		_maybe_turn()






func _aim_stop(left: float, phi: float, can_warp: bool) -> void :
	var ms: = Soldier.MODEL_SCALE
	var stride: = _stride()
	if stride < 0.1:
		return
	if not can_warp:

		for rs: RLT.Row in _stops_now:
			if rs.entry.is_empty():
				continue
			var nes: = rs.entry.size()
			for i in nes:
				var dph: = absf(wrapf(float(i) / float(nes) - phi, -0.5, 0.5))
				if dph > PHASE_TOL:
					continue
				for c in rs.entry[i]:
					var over: float = float(c[1]) * ms - left
					if over >= -0.03 and over <= LEFT_TOL:
						_go_stop(rs, rs.time_at_dist(rs.travel - left / ms), XF)
						stats.stops_from_start += 1
						return
		if left <= FALLBACK_LEFT:
			_late_stop(left, phi)
		return
	var best: = INF
	var pick: Array = []
	var shortest: = INF
	var shortest_row: RLT.Row = null
	for r: RLT.Row in _stops_now:
		if r.entry.is_empty():
			continue
		var ne: = r.entry.size()
		for i in ne:
			for c in r.entry[i]:
				var left_e: float = float(c[1]) * ms
				if left_e < shortest:
					shortest = left_e
					shortest_row = r
				var d: = left - left_e
				if d < -0.03:
					continue
				var natural: = maxf(d, 0.0) / stride
				var dphi: = fposmod(float(i) / float(ne) - phi, 1.0)
				if dphi > 0.97:
					dphi -= 1.0
				var n: = maxi(0, roundi(natural - dphi))
				var need: = dphi + float(n)
				var w: = INF
				if natural < 0.04:
					w = 1.0 if absf(need) < 0.04 else INF
				else:
					w = need / natural
				var score: = absf(w - 1.0)
				if score < best:
					best = score
					pick = [r, float(c[0]), left_e, float(i) / float(ne), w]
	if not pick.is_empty() and best <= WARP_MAX:
		_pick = pick
		_warp_want = clampf(float(pick[4]), 1.0 - WARP_MAX, 1.0 + WARP_MAX)
		if left <= float(pick[2]) + 0.02:
			_go_stop(pick[0], float(pick[1]), SL_XF)
			stats.stops_warped += 1
		return
	if debug_on and _aim_n % 15 == 0:
		_dbg("no way into a stop in reach: route left %.2f m, the loop's phase %.2f, stride %.2f m, best warp %.2f" % [left, 
			phi, stride, 1.0 + best if best < INF else -1.0])
	_pick = []
	_warp_want = 1.0
	if left <= FALLBACK_LEFT:
		_late_stop(left, phi)
		return
	if SHORT_STOPS and shortest_row != null and left <= shortest + 0.05:
		var r2: RLT.Row = shortest_row
		_go_stop(r2, r2.time_at_dist(r2.travel - left / ms), SETTLE_XF)
		stats.stops_short += 1




func _late_stop(left: float, phi: float) -> void :
	var ms: = Soldier.MODEL_SCALE
	var best: = INF
	var pick: RLT.Row = null
	var at: = 0.0
	for rs: RLT.Row in _stops_now:
		if rs.dist.size() < 2:
			continue
		var tt: = rs.time_at_dist(rs.travel - left / ms)
		if tt >= rs.still:
			continue
		var p2: = rs.phase_at(tt)
		var miss: = absf(wrapf(p2 - phi, -0.5, 0.5)) if p2 >= 0.0 else 0.5
		if miss < best:
			best = miss
			pick = rs
			at = tt
	if pick == null:
		return
	_dbg("the late stop %s, its footfall %.2f of a stride off his" % [pick.key, best])
	_go_stop(pick, at, FALLBACK_XF)
	stats.stops_late += 1


func _go_stop(r: RLT.Row, at: float, fade: float) -> void :
	_dbg("stop %s in at %.2f s, route left %.2f m, the loop's phase %.2f, warp %.2f" % [r.key, at, _route_left(), 
		fposmod(_cyc, 1.0), _warp])
	_cross_slot(r, at, fade)
	ph = Ph.STOP
	_sl_want = 1.0
	_sl_len = fade
	_mv_want = 0.0
	_halt_t = 0.0
	_warp_want = 1.0
	_pick = []
	_settling = false
	stats.stops += 1


func _start_step(delta: float, speed: float, real_moved: float) -> void :
	var ms: = Soldier.MODEL_SCALE
	if t < row.go:
		t = minf(t + delta, row.go)
		_hold_pace(0.0)
		_d_done = 0.0
	else:
		_d_done += real_moved
		var dt: = row.time_at_dist(row.dist_at(row.go) + _d_done / ms)
		t = clampf(dt, minf(t + delta * STEP_CLOCK_MIN, row.length), t + delta * 2.0)

		var t2: = minf(t + 0.1, row.length)
		var v_take: = (row.dist_at(t2) - row.dist_at(t)) / maxf(t2 - t, 0.001) * ms
		_hold_pace(maxf(v_take * 1.05, 0.05))
	_mv_want = 1.0
	if t >= row.join_t and _joins_now():

		_cyc = row.join_cyc
		_mv = 1.0
		_mv_want = 1.0
		_dir = row.dir
		_tense_w = 1.0 if row.gait == "tense" else 0.0
		ph = Ph.LOCO
		_sl_want = 0.0
		_sl_len = SL_XF
		_pace = INF
		_halt_t = 0.0
		stats.joins += 1
		_dbg("joined the loop at %.2f s, stride phase %.2f, route left %.2f m" % [t, row.join_cyc, _route_left()])
		return
	if t > row.go + 0.2 and speed < HALT_V:
		_halt_t += delta
		if _halt_t >= HALT_T:

			_to_still(SETTLE_XF)
			stats.halted += 1
			return
	else:
		_halt_t = 0.0

	var sph: = row.phase_at(t)
	if sph >= 0.0 and man.path_index >= man.path.size() - 2:
		var left: = _route_left()
		if left > 0.0 and left <= STOP_LOOK:
			_stops_now = _rows_for("stop", row.dir, STOP_ARC)
			_aim_stop(left, sph, false)
			if ph != Ph.START:
				return
	if t > row.go + 0.1 and _off_take(speed):
		_dbg("off its way at %.2f s: speed %.2f, his way %.0f deg off, route left %.2f m" % [t, speed, 
			rad_to_deg(_v_s.normalized().angle_to(Vector2(0.0, 1.0))), _route_left()])
		_to_move()
		stats.off_take += 1


func _stop_step(delta: float, speed: float) -> void :
	var ms: = Soldier.MODEL_SCALE
	var left: = _route_left()
	if not _settling and speed > 0.05 and left > 0.01 and t < row.still:
		var dt: = row.time_at_dist(row.travel - left / ms)
		t = clampf(maxf(t, dt), t, minf(t + delta * 2.0, row.still))

		var t2: = minf(t + 0.1, row.still)
		var v_take: = (row.dist_at(t2) - row.dist_at(t)) / maxf(t2 - t, 0.001) * ms
		_hold_pace(maxf(v_take * 1.1, 0.05))
	elif not _settling and t < row.still - 0.1 and _from_row == null:


		_settling = true
		_cross_slot(row, row.still)
		_hold_pace(0.0)
	else:
		t = minf(t + delta, row.length)
		_hold_pace(0.0 if speed < 0.05 else INF)
	if t >= row.length - 0.02:
		_dbg("stop played out")
		_to_still(SETTLE_XF)
	elif speed > 0.3 and left > (row.travel - row.dist_at(t)) * ms + 0.3:

		_to_move()
		stats.sent_on += 1
	elif t < row.still - 0.1 and _off_take(speed):
		_dbg("stop off its way at %.2f s: speed %.2f, his way %.0f deg off, route left %.2f m" % [t, speed, 
			rad_to_deg(_v_s.normalized().angle_to(Vector2(0.0, 1.0))), left])
		_to_move()
		stats.off_take += 1




func _off_take(speed: float) -> bool:
	if speed < 0.25:
		return false
	var way: Vector2 = row.dir if row != null and row.dir != Vector2.ZERO else Vector2(0.0, 1.0)
	return absf(_v_s.normalized().angle_to(way)) > OFF_TAKE



func _to_move() -> void :
	ph = Ph.LOCO
	_mv = 1.0
	_mv_want = 1.0
	if _v_s.length() > 0.05:
		_dir = _v_s.normalized()
	_sl_want = 0.0
	_sl_len = SL_XF
	_pace = INF
	_halt_t = 0.0



func _to_still(fade: float) -> void :
	ph = Ph.LOCO
	_mv = 0.0
	_mv_want = 0.0
	_sl_want = 0.0
	_sl_len = fade
	_pace = INF
	_halt_t = 0.0
	_settling = false




func _ring(gait: String, d: Vector2) -> Vector2:
	var best_a: = -2.0
	var best_b: = -2.0
	var ra: RLT.Row = null
	var rb: RLT.Row = null
	for k in RLT.WAYS:
		var r: = RLT.row("rl_%s_%s" % [gait, k])
		if r == null or r.dir == Vector2.ZERO:
			continue
		var c: = d.dot(r.dir)
		if c > best_a:
			best_b = best_a
			rb = ra
			best_a = c
			ra = r
		elif c > best_b:
			best_b = c
			rb = r
	if ra == null:
		return Vector2.ZERO
	if rb == null:
		return Vector2(ra.speed, ra.stride / float(maxi(ra.cycles, 1)))
	var aa: = acos(clampf(best_a, -1.0, 1.0))
	var ab: = acos(clampf(best_b, -1.0, 1.0))
	var w: = aa / maxf(aa + ab, 0.0001)
	return Vector2(lerpf(ra.speed, rb.speed, w), 
		lerpf(ra.stride / float(maxi(ra.cycles, 1)), rb.stride / float(maxi(rb.cycles, 1)), w))



func _stride() -> float:
	var w: = _ring("walk", _dir)
	var r: = _ring("run", _dir)
	var walk_y: = w.y
	var tr: = RLT.row("rl_tense_f")
	if tr != null and _tense_w > 0.0:
		walk_y = lerpf(w.y, tr.stride / float(maxi(tr.cycles, 1)), _tense_w)
	return lerpf(walk_y, r.y, _run_w) * Soldier.MODEL_SCALE



func _want_run(speed: float) -> float:
	if run_switch:
		if _run_on and speed < RUN_DOWN:
			_run_on = false
		elif not _run_on and speed > RUN_UP:
			_run_on = true
		return 1.0 if _run_on else 0.0
	return _want_run_blend(speed)


func _want_run_blend(speed: float) -> float:
	var ms: = Soldier.MODEL_SCALE
	var w: = _ring("walk", _dir)
	var r: = _ring("run", _dir)
	if w.x <= 0.0 or r.x <= 0.0:
		return 0.0
	return smoothstep(w.x * RUN_FROM * ms, r.x * RUN_TO * ms, speed)





func planted(i: int) -> bool:
	return lock_on and planted_raw(i)



func planted_raw(i: int) -> bool:
	if act == Act.NONE:
		return false
	if _sl > 0.5 and row != null:
		return row.planted_at(i, t)
	if _mv < 0.5:
		return true
	if _tense_w > 0.5 and _run_w < 0.5:
		var tr: = RLT.row("rl_tense_f")
		if tr != null:
			return tr.planted_at(i, fposmod(_cyc, float(tr.cycles)) / float(tr.cycles) * tr.length)
	var gait: = "run" if _run_w > 0.5 else "walk"
	var best: = -2.0
	var r: RLT.Row = null
	for k in RLT.WAYS:
		var rr: = RLT.row("rl_%s_%s" % [gait, k])
		if rr == null or rr.dir == Vector2.ZERO:
			continue
		var c: = _dir.dot(rr.dir)
		if c > best:
			best = c
			r = rr
	if r == null:
		return false
	return r.planted_at(i, fposmod(_cyc, float(r.cycles)) / float(r.cycles) * r.length)




func _end(now: = false) -> void :
	var p: SoldierPose = man._pose
	if _hand_out_due and not now:
		return
	if p != null and not now:
		p.request_snapshot()
		_hand_out_due = true
		_out_msec = SimClock.ms()
		return
	_off_now()


func _off_now() -> void :
	act = Act.NONE
	_w = 0.0
	lock_at = [Vector3.INF, Vector3.INF]
	lock_w = [0.0, 0.0]
	step_t = [-1.0, -1.0]
	ph = Ph.LOCO
	row = null
	_from_row = null
	_xf = 1.0
	_sl = 0.0
	_sl_want = 0.0
	_pace = INF
	_warp = 1.0
	_warp_want = 1.0
	_pick = []
	_settling = false

	if _spliced and man._tree != null:
		_put(&"parameters/rlmix/blend_amount", 0.0)
	_hand_in_due = false
	_hand_out_due = false
	stats.ended += 1




func _publish(p: SoldierPose) -> void :
	var on: = act != Act.NONE

	p.set(&"rl_w", _w if on else 0.0)
	p.set(&"rl_aim", _aim_w * _w if on else 0.0)
	p.set(&"rl_lh", 1.0)
	p.set(&"rl_body", self if on else null)


func _write() -> void :
	var tree: = man._tree
	if tree == null or not _spliced:
		return
	var lw: = RLT.row("rl_walk_f")
	var lr: = RLT.row("rl_run_f")
	if lw != null:
		_put(&"parameters/rlws/seek_request", fposmod(_cyc, float(lw.cycles)) / float(lw.cycles) * lw.length, true)
	if lr != null:
		_put(&"parameters/rlrs/seek_request", fposmod(_cyc, float(lr.cycles)) / float(lr.cycles) * lr.length, true)
	_put(&"parameters/rlwl/blend_position", _dir)
	_put(&"parameters/rlrl/blend_position", _dir)
	_put(&"parameters/rlwr/blend_amount", _run_w)
	var ltn: = RLT.row("rl_tense_f")
	if ltn != null and _spliced_tense:
		_put(&"parameters/rltn_s/seek_request", fposmod(_cyc, float(ltn.cycles)) / float(ltn.cycles) * ltn.length, true)
		_put(&"parameters/rlwt/blend_amount", _tense_w)
	var ia: = RLT.row("rl_idle_aim")
	var it: = RLT.row("rl_idle_tense")
	if ia != null:
		_put(&"parameters/rlia_s/seek_request", fposmod(_idle_t, ia.length), true)
	if it != null:
		_put(&"parameters/rlit_s/seek_request", fposmod(_idle_t, it.length), true)
	_put(&"parameters/rlai/blend_amount", _aim_w)
	_put(&"parameters/rlim/blend_amount", smoothstep(0.0, 1.0, _mv))

	if row != null and _sl > 0.001:
		_put(StringName("parameters/rls%d/seek_request" % _slot), t, true)
		if _from_row != null and _xf < 1.0:
			_put(StringName("parameters/rls%d/seek_request" % (1 - _slot)), _from_t, true)
	var x: = float(_slot) if _xf >= 1.0 else lerpf(float(1 - _slot), float(_slot), _xf)
	_put(&"parameters/rlab/blend_amount", x)
	_put(&"parameters/rlsl/blend_amount", smoothstep(0.0, 1.0, _sl))
	_put(&"parameters/rlmix/blend_amount", _w)



func _put(key: StringName, v: Variant, always: = false) -> void :
	if not always and _set.get(key) == v:
		return
	_set[key] = v
	man._tree.set(key, v)





func _splice() -> bool:
	var tree: = man._tree
	if tree == null:
		return false
	var root: = tree.tree_root as AnimationNodeBlendTree
	if root == null:
		return false
	if root.has_node(&"rlmix"):
		_spliced_tense = root.has_node(&"rlwt")
		for i in 2:
			_node[i] = root.get_node(StringName("rla%d" % i)) if root.has_node(StringName("rla%d" % i)) else null
			_clip[i] = &""
		_spliced = true
		return true
	if not root.has_node(&"dmix") or RLT.row("rl_idle_aim") == null or RLT.row("rl_walk_f") == null:
		return false
	var nodes: Array[StringName] = [&"rlmix", &"rlim", &"rlai", &"rlwr", &"rlwl", &"rlwh", &"rlws", &"rlrl", &"rlrh", 
		&"rlrs", &"rlab", &"rlsl"]

	var first: = RLT.row("rl_idle_aim")
	for i in 2:
		var sa: = AnimationNodeAnimation.new()
		sa.animation = StringName("robot/" + String(first.clip))
		var sh: = AnimationNodeTimeScale.new()
		var ss: = AnimationNodeTimeSeek.new()
		ss.explicit_elapse = false
		root.add_node(StringName("rla%d" % i), sa)
		root.add_node(StringName("rlh%d" % i), sh)
		root.add_node(StringName("rls%d" % i), ss)
		root.connect_node(StringName("rlh%d" % i), 0, StringName("rla%d" % i))
		root.connect_node(StringName("rls%d" % i), 0, StringName("rlh%d" % i))
		_node[i] = sa
		_clip[i] = first.clip
		nodes.append_array([StringName("rla%d" % i), StringName("rlh%d" % i), StringName("rls%d" % i)])
	root.add_node(&"rlab", AnimationNodeBlend2.new())
	root.connect_node(&"rlab", 0, &"rls0")
	root.connect_node(&"rlab", 1, &"rls1")
	for pair in [["rlia", "rl_idle_aim"], ["rlit", "rl_idle_tense"]]:
		var a: = AnimationNodeAnimation.new()
		a.animation = StringName("robot/" + String(pair[1]))
		var hold: = AnimationNodeTimeScale.new()
		var seek: = AnimationNodeTimeSeek.new()
		seek.explicit_elapse = false
		var na: = StringName(pair[0] + "_a")
		var nh: = StringName(pair[0] + "_h")
		var ns: = StringName(pair[0] + "_s")
		root.add_node(na, a)
		root.add_node(nh, hold)
		root.add_node(ns, seek)
		root.connect_node(nh, 0, na)
		root.connect_node(ns, 0, nh)
		nodes.append_array([na, nh, ns])
	root.add_node(&"rlai", AnimationNodeBlend2.new())
	root.connect_node(&"rlai", 0, &"rlit_s")
	root.connect_node(&"rlai", 1, &"rlia_s")
	for g in [["rlwl", "rlwh", "rlws", "walk"], ["rlrl", "rlrh", "rlrs", "run"]]:
		var bs: = AnimationNodeBlendSpace2D.new()
		bs.min_space = Vector2(-1.1, -1.1)
		bs.max_space = Vector2(1.1, 1.1)
		bs.blend_mode = AnimationNodeBlendSpace2D.BLEND_MODE_INTERPOLATED
		bs.sync = true
		for k in RLT.WAYS:
			var r: = RLT.row("rl_%s_%s" % [g[3], k])
			if r == null:
				continue
			var a: = AnimationNodeAnimation.new()
			a.animation = StringName("robot/" + String(r.clip))
			bs.add_blend_point(a, r.dir, -1, StringName(k))
		var hold: = AnimationNodeTimeScale.new()
		var seek: = AnimationNodeTimeSeek.new()
		seek.explicit_elapse = false
		root.add_node(StringName(g[0]), bs)
		root.add_node(StringName(g[1]), hold)
		root.add_node(StringName(g[2]), seek)
		root.connect_node(StringName(g[1]), 0, StringName(g[0]))
		root.connect_node(StringName(g[2]), 0, StringName(g[1]))

	var tn: = RLT.row("rl_tense_f")
	var walk_in: = &"rlws"
	if tn != null:
		var ta: = AnimationNodeAnimation.new()
		ta.animation = StringName("robot/" + String(tn.clip))
		var th: = AnimationNodeTimeScale.new()
		var tsk: = AnimationNodeTimeSeek.new()
		tsk.explicit_elapse = false
		root.add_node(&"rltn_a", ta)
		root.add_node(&"rltn_h", th)
		root.add_node(&"rltn_s", tsk)
		root.connect_node(&"rltn_h", 0, &"rltn_a")
		root.connect_node(&"rltn_s", 0, &"rltn_h")
		root.add_node(&"rlwt", AnimationNodeBlend2.new())
		root.connect_node(&"rlwt", 0, &"rlws")
		root.connect_node(&"rlwt", 1, &"rltn_s")
		nodes.append_array([&"rltn_a", &"rltn_h", &"rltn_s", &"rlwt"])
		walk_in = &"rlwt"
		_spliced_tense = true
	root.add_node(&"rlwr", AnimationNodeBlend2.new())
	root.connect_node(&"rlwr", 0, walk_in)
	root.connect_node(&"rlwr", 1, &"rlrs")
	root.add_node(&"rlim", AnimationNodeBlend2.new())
	root.connect_node(&"rlim", 0, &"rlai")
	root.connect_node(&"rlim", 1, &"rlwr")

	root.add_node(&"rlsl", AnimationNodeBlend2.new())
	root.connect_node(&"rlsl", 0, &"rlim")
	root.connect_node(&"rlsl", 1, &"rlab")
	root.add_node(&"rlmix", AnimationNodeBlend2.new())
	root.connect_node(&"rlmix", 1, &"rlsl")
	if not ACT_SPLICE.insert(root, &"rlmix", nodes):
		return false
	for nm in [&"rlia_h", &"rlit_h", &"rlwh", &"rlrh", &"rlh0", &"rlh1"]:
		tree.set(StringName("parameters/%s/scale" % nm), 0.0)
	if _spliced_tense:
		tree.set(&"parameters/rltn_h/scale", 0.0)
		tree.set(&"parameters/rlwt/blend_amount", 0.0)
	for nm in [&"rlai", &"rlwr", &"rlim", &"rlab", &"rlsl", &"rlmix"]:
		tree.set(StringName("parameters/%s/blend_amount" % nm), 0.0)
	_set.clear()
	_spliced = true
	stats.spliced += 1
	return true
