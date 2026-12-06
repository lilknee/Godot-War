class_name CrouchBody
extends RefCounted


































const CT: = preload("res://scripts/units/crouch_take.gd")
const ACT_SPLICE: = preload("res://scripts/units/act_splice.gd")
const LIP_BODY: = preload("res://scripts/units/lip_body.gd")

enum Act{NONE, STILL, START, MOVE, STOP, TURN, RISE, HIGH, LOWER, RELOAD, TURNSTART}


const XF: = 0.22


const XF_SETTLE: = 0.4
var _xf_len: = XF


const MV_XF_TURN: = 0.4
var _mv_len: = MV_XF
const MV_XF: = 0.22

const HAND_IN: = 0.4
const HAND_OUT: = 0.45
const OUT_WAIT_MS: = 250

const GO_V: = 0.12
const HALT_V: = 0.22
const HALT_T: = 0.2

const TURN_MIN: = deg_to_rad(50.0)
const TURN_180: = deg_to_rad(135.0)




const TURNSTART_MIN: = deg_to_rad(65.0)


static var turn_starts: = not UserArgs.args.has("--nocrouchturnstart")
const TURNSTART_AHEAD: = 0.8
const TURNSTART_ROUTE: = 1.0
const TURNSTART_HOLD: = 1.5


const STEP_CLOCK_MIN: = 0.35

const JOG_FROM: = 1.12
const JOG_TO: = 0.88
const JOG_RATE: = 4.0

const RISE_RATE: = 1.25
const LOWER_RATE: = 1.15


const RISE_CLEAR: = 0.45

const AIM_RATE: = 4.0

const GRACE: = 0.4

var man: Soldier = null
var act: = Act.NONE
var row: CT.Row = null
var t: = 0.0
var _from_row: CT.Row = null
var _from_t: = 0.0
var _xf: = 1.0
var _slot: = 0
var _mv: = 0.0
var _mv_want: = 0.0


var _phase2: = 0.0
var _jog_w: = 0.0

var _ads_w: = 0.0
const ADS_RATE: = 3.0




var _v_s: = Vector2.ZERO


var _real_s: = 0.0

const ROUTE_GO: = 0.3
const V_SMOOTH: = 8.0
const DIR_RATE: = 2.5



static var dir_rate: = _arg_f("--crouchdirrate=", DIR_RATE)


static func _arg_f(prefix: String, fallback: float) -> float:
	for a in UserArgs.args:
		var s: = str(a)
		if s.begins_with(prefix):
			return float(s.get_slice("=", 1))
	return fallback
var _dir: = Vector2(0.0, 1.0)
var _spliced: = false
var _node: Array = [null, null]
var _clip: Array = [&"", &""]
var _w: = 0.0
var _set: = {}
var _hand_in_due: = false
var _hand_out_due: = false
var _tree_due: = false
var _out_msec: = 0
var _halt_t: = 0.0
var _off_t: = 0.0
var _reload_k: = 0

var _d_from: = Vector3.ZERO
var _d_done: = 0.0
var _d_last: = Vector3.ZERO

var _yaw0: = 0.0
var _yaw_total: = 0.0
var _turned: = 0.0


var _turn_still: = 0.0
const TURN_STOPPED: = 0.3
const TURN_STILL_RATE: = deg_to_rad(10.0)





var _settled_yaw: = 0.0
var _yaw_last: = 0.0
const COPY_TURN_FROM: = deg_to_rad(25.0)
const COPY_TURN_RATE: = deg_to_rad(30.0)



var net_word: = 0
const TURNSTART_ROWS: Array[String] = ["cr_walk_turn_90l", "cr_walk_turn_90r", "cr_walk_turn_180l", "cr_walk_turn_180r"]

const HALT_T_COPY: = 0.6

var _dt: = 1.0 / 60.0

var _act_t: = 0.0

var _push_frame: = -1000
const HOLD_STALE: = 20

const WAKE_STALE: = 30



var _pace: = INF
var _pace_at: = -10

var aim_w: = 0.0





var warp: = 0.0
static var warp_on: = UserArgs.args.has("--crouchwarp")
const WARP_MAX: = deg_to_rad(30.0)
const WARP_RATE: = 3.0

static var stats: = {"acts": 0, "starts": 0, "stops": 0, "turns": 0, "rises": 0, "lowers": 0, "reloads": 0, 
	"spliced": 0, "ended": 0, "no_copy": 0, "rounds_held": 0, "halts": 0, "turn_starts": 0, "mv_real": 0.0, 
	"mv_phase": 0.0, "wakes": 0}


func _init(p_man: Soldier) -> void :
	man = p_man


func active() -> bool:
	return act != Act.NONE







static var holds_facing_on: = not UserArgs.args.has("--nocrouchholdface")


func holds_facing() -> bool:
	return holds_facing_on and not man.net_puppet and (act == Act.START or act == Act.STOP) and _pushed_lately()






func pace_limit() -> float:
	if (act == Act.START or act == Act.TURNSTART or act == Act.STOP) and _pushed_lately():
		return _pace


	if act == Act.STILL and _pushed_lately() and not man.net_puppet and man.station_at.x == INF\
	and man.path_index < man.path.size() and _route_left() > ROUTE_GO:
		return 0.0
	return INF






func _pushed_lately() -> bool:
	return Engine.get_physics_frames() - _push_frame <= HOLD_STALE


func _hold_pace(v: float) -> void :
	_pace = v
	_pace_at = Engine.get_physics_frames()



	if man._pace_frame < 0:
		man.cap_pace(INF)



func can_fire() -> bool:
	if act == Act.NONE or _hand_in_due:
		return true
	match act:
		Act.RISE:
			if row != null and t >= row.length * RISE_CLEAR:
				return true
		Act.LOWER, Act.RELOAD:
			pass
		Act.TURNSTART:

			if row != null and t >= row.go:
				return true
		_:
			return true
	TickCrew.stat(stats, "rounds_held")
	return false






static func wants_lip(brain) -> bool:
	if not CT.enabled or not CT.ready():
		return false
	var st: int = brain.state
	if st != SoldierBrain.State.IN_COVER and st != SoldierBrain.State.PEEK:
		return false
	return LIP_BODY.fits(brain, brain.cp)



static func takes_slot(brain, cp) -> bool:
	if not CT.enabled or not CT.ready() or cp == null:
		return false
	return brain.body.global_position.y < - TrenchNet.DEPTH * 0.45 or LIP_BODY.fits(brain, cp)





func _free() -> bool:
	var s: = man
	if s.dead or s.downed or s.below or s.global_position.y >= - TrenchNet.DEPTH * 0.45 or s.game == null:
		return false

	var tr = s.game.get("trench")
	if tr == null or not tr.contains_point(s.global_position):
		return false
	if s.prone != null and s.prone.active():
		return false


	if run_on and _runs_upright():
		return false
	if s.traversing_trench() or s.traversing_ladder() or s.carrier != null or s.ride_pose != Soldier.Ride.NONE:
		return false
	if s.throwing or s.blind_fire or s.firing_rpg or s.in_melee or s.mounting_weapon or s.on_gun != null\
	or s.digging or s.seated or s.crawling or s.surrendered or s.aiding:
		return false
	if s.drag_body != null or s.drag_target != null or s.heal_target != null:
		return false

	if s.carry2 != null:
		return false
	if s.vault_state != Soldier.Vault.NONE or s.blast_state != Soldier.Blast.NONE or s.dive_weight > 0.002:
		return false
	if s.aid_body != null and s.aid_body.active():
		return false
	if s.cqb_body != null and s.cqb_body.owns():
		return false
	var rc = s.get(&"run_cover")
	if rc != null and rc.active():
		return false
	return true





static var run_on: bool = not UserArgs.args.has("--oldtrenchgears")


const COPY_RUN_IN: = 2.75
const COPY_RUN_OUT: = 2.25

const RUN_STOPPED: = 0.35
var _copy_run: = false



func _runs_upright() -> bool:
	var s: = man
	var v: = Vector2(s._planar_velocity.x, s._planar_velocity.z).length()
	if s.net_puppet:
		if _copy_run:
			_copy_run = v > COPY_RUN_OUT
		else:
			_copy_run = v > COPY_RUN_IN
		return _copy_run
	if SimClock.ms() >= s.trench_run_until:
		return false
	return s.station_at.x < INF or _route_left() > ROUTE_GO or v > RUN_STOPPED






func push(delta: float) -> void :
	var p: SoldierPose = man._pose
	if p == null:
		return
	var now_f: = Engine.get_physics_frames()
	if act != Act.NONE and now_f - _push_frame > WAKE_STALE:
		_wake()
	_push_frame = now_f
	if man.dead or man.downed:

		if act != Act.NONE and p.downed >= 0.998:
			_end(true)
		_publish(p)
		return



	if act != Act.NONE and CoverBody.aid_hides_set_on:
		var ab = man.get(&"aid_body")
		if ab != null and bool(ab.owns) and float(ab.w) > 0.0:
			_end(true)
			_publish(p)
			return



	var free: = _free()
	if bool(man.get(&"crouch_lip")):
		_off_t = 0.0
	else:
		_off_t += delta
	if act == Act.NONE:
		if not (free and CT.ready() and _start()):
			_publish(p)
			return
	elif not free and not _hand_out_due:
		_end()
	_step(delta)
	if act != Act.NONE and not _tree_due:
		_write()
	_publish(p)


func _start() -> bool:
	if not _spliced and not _splice():
		return false
	var idle: = _idle_row()
	if idle == null:
		return false
	row = idle
	t = randf() * idle.length
	act = Act.STILL
	_from_row = null
	_xf = 1.0
	_mv = 0.0
	_mv_want = 0.0
	_phase2 = 0.0
	_jog_w = 0.0
	_ads_w = 0.0


	var lv0: = _local_v()
	_v_s = lv0
	if lv0.length() > HALT_V:
		_dir = lv0.normalized()
		act = Act.MOVE
		_mv = 1.0
		_mv_want = 1.0
	_tree_due = true
	man._pose.request_snapshot()
	_hand_in_due = true
	_w = 0.0
	_d_last = man.global_position
	_settled_yaw = man.global_rotation.y
	_yaw_last = _settled_yaw
	TickCrew.stat(stats, "acts")
	return true






func _idle_row() -> CT.Row:
	return CT.row("cr_aim_low" if man.aiming and not bool(man.get(&"crouch_lip")) else "cr_idle")




func _local_v() -> Vector2:
	var v: = man._planar_velocity
	var fwd: = - man.global_transform.basis.z
	var left: = - man.global_transform.basis.x
	return Vector2(v.dot(left), v.dot(fwd))


static func _dir_key(d: Vector2) -> String:
	var a: = atan2(d.x, d.y)
	var k: = wrapi(int(round(a / (PI / 4.0))), 0, 8)
	return ["f", "fl", "l", "bl", "b", "br", "r", "fr"][k]



func _route_left() -> float:
	var s: = man
	if s.path.is_empty() or s.path_index >= s.path.size():
		return 0.0
	var at: = s.global_position
	var d: = Vector2(s.path[s.path_index].x - at.x, s.path[s.path_index].z - at.z).length()
	for i in range(s.path_index + 1, s.path.size()):
		d += Vector2(s.path[i].x - s.path[i - 1].x, s.path[i].z - s.path[i - 1].z).length()
	return d


func _step(delta: float) -> void :
	var p: SoldierPose = man._pose
	_dt = maxf(delta, 0.0001)
	if _tree_due and ( not _hand_in_due or p.snap_fresh()):
		_set_clip(_slot, row.clip)
		_tree_due = false
	if _hand_in_due and p.snap_fresh():
		p.start_snapshot_fade(HAND_IN, true, true, true, SoldierPose.SNAP_SMOOTH, false, 1)
		_hand_in_due = false
		_w = 1.0
		var cb: CoverBody = man.cover_body
		if cb != null and cb.mine and cb.active():
			cb.cut()
	if _hand_out_due:
		if p.snap_fresh():
			p.start_snapshot_fade(HAND_OUT, true, true, true, SoldierPose.SNAP_SMOOTH, false, -1)
			_off_now()
		elif SimClock.ms() - _out_msec > OUT_WAIT_MS:
			TickCrew.stat(stats, "no_copy")
			_end(true)
		else:
			p.keep_snapshot_fresh()
		return
	if _xf < 1.0:
		_xf = minf(1.0, _xf + delta / _xf_len)
		if _xf >= 1.0:
			_from_row = null
	if _from_row != null:
		_from_t = fposmod(_from_t + delta, _from_row.length) if _from_row.kind.begins_with("loop")\
		else minf(_from_t + delta, _from_row.length)
	_mv = move_toward(_mv, _mv_want, delta / _mv_len)

	_v_s = _v_s.lerp(_local_v(), 1.0 - exp( - V_SMOOTH * delta))
	var lv: = _v_s
	var speed: = lv.length()

	var moved: = speed * delta


	var at: = man.global_position
	var real_moved: = minf(Vector2(at.x - _d_last.x, at.z - _d_last.z).length(), maxf(speed, 0.3) * delta * 2.0)
	_d_last = at
	_real_s = lerpf(_real_s, real_moved / maxf(delta, 0.0001), 1.0 - exp( - V_SMOOTH * delta))
	var ms: = Soldier.MODEL_SCALE
	var up: = bool(man.get(&"crouch_up")) and bool(man.get(&"crouch_lip"))

	match act:
		Act.STILL:
			t = fposmod(t + delta, row.length)
			var want_idle: = _idle_row()
			if want_idle != null and want_idle != row and _from_row == null:
				_cross(want_idle, fposmod(t, want_idle.length))
			if up:
				_go_rise(0.0)
			elif man.reloading:
				_go_reload()
			elif man.net_puppet and (net_word & 12) != 0 and _copy_word():
				pass
			elif _go_turn_start():
				pass
			elif not man.net_puppet and man.station_at.x == INF and _route_left() > ROUTE_GO:



				_go_start(_route_local())
			elif speed > GO_V:
				_go_start(lv)
			else:
				_maybe_turn()
		Act.START:
			if speed >= HALT_V:
				_halt_t = 0.0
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
				_hold_pace(v_take * 1.05)
			if t >= row.length - 0.04 or (t > row.go and speed < HALT_V and _halt(delta, man.net_puppet)):
				if speed < HALT_V:
					_go_settle()
				else:
					_go_move(row)
			elif up:
				_go_rise(0.0)
			elif t >= row.go and _off_take(lv, speed):

				_go_move(null)
		Act.MOVE:
			if speed >= HALT_V:
				_halt_t = 0.0
			var walked: = _real_s * delta
			_loco(lv, speed, walked, delta)

			TickCrew.stat(stats, "mv_real", real_moved)
			TickCrew.stat(stats, "mv_phase", walked)
			var left: = _route_left()
			var stop: = _stop_row()
			if up:
				_go_rise(0.0)
			elif stop != null and left > 0.0 and left <= stop.travel * ms and man.path_index >= man.path.size() - 2:
				_go_stop(stop, left)
			elif speed < HALT_V and _halt(delta):
				TickCrew.stat(stats, "halts")
				_go_settle()
		Act.STOP:
			var left: = _route_left()
			if t < row.still and _off_take(lv, speed):

				_go_move(null)
			elif speed > 0.05 and left > 0.01:
				var dt: = row.time_at_dist(row.travel - left / ms)
				t = clampf(maxf(t, dt), t, minf(t + delta * 2.0, row.still))


				var t2: = minf(t + 0.1, row.still)
				var v_take: = (row.dist_at(t2) - row.dist_at(t)) / maxf(t2 - t, 0.001) * ms
				_hold_pace(maxf(v_take * 1.1, 0.05))
			elif t < row.still - 0.1 and _from_row == null:


				_cross(row, row.still)
			else:
				t = minf(t + delta, row.length)
			if t >= row.length - 0.02:
				_go_still()
			elif speed > 0.3 and (man.net_puppet or left > (row.travel - row.dist_at(t)) * Soldier.MODEL_SCALE + 0.3):


				_go_move(null)
		Act.TURN:

			var yaw_now: = man.global_rotation.y
			var dy: = wrapf(yaw_now - _yaw0, - PI, PI)
			_turned += dy
			_yaw0 = yaw_now
			_yaw_last = yaw_now
			if absf(dy) < TURN_STILL_RATE * delta:
				_turn_still += delta
			else:
				_turn_still = 0.0
			if man.net_puppet and _turn_still == 0.0 and absf(_yaw_total) < deg_to_rad(100.0)\
			and absf(_turned) > deg_to_rad(80.0):
				_turn_grow()
			var share: = clampf(_turned / _yaw_total, 0.0, 1.0) if absf(_yaw_total) > 0.001 else 1.0
			var tt: = row.time_at_yaw(row.turn * share)


			if share >= 0.97 or (_turn_still >= TURN_STOPPED and share >= 0.5):
				t = minf(maxf(t, tt) + delta, row.length)
			else:
				t = maxf(t, tt)
			if up:
				_go_rise(0.0)
			elif man.reloading:
				_go_reload()
			elif t >= row.length - 0.02:
				_go_still()
			elif _turn_still >= TURN_STOPPED and share < 0.5:


				_go_still()
			elif not man.net_puppet and man.station_at.x == INF and _route_left() > ROUTE_GO:

				_go_start(_route_local())
			elif speed > GO_V * 2.0:
				_go_start(lv)
		Act.RISE:
			t = minf(t + delta * RISE_RATE, row.length)
			if not up and _sent(speed):
				_go_walk_off(lv)
			elif not up:
				_go_lower()
			elif t >= row.length - 0.02:
				_cross(CT.row("cr_aim_high"), 0.0)
				act = Act.HIGH
		Act.HIGH:
			t = fposmod(t + delta, row.length)
			if not up and _sent(speed):
				_go_walk_off(lv)
			elif not up or man.reloading:
				_go_lower()
		Act.LOWER:
			t = minf(t + delta * LOWER_RATE, row.length)
			if up and not man.reloading:
				_go_rise(_match_rise(row, t))
			elif _sent(speed):
				_go_walk_off(lv)
			elif t >= row.length - 0.02:
				if man.reloading:
					_go_reload()
				else:
					_go_still()
		Act.RELOAD:
			t = minf(t + delta, row.length)
			if _sent(speed):
				_go_walk_off(lv)
			elif t >= row.length - 0.02:
				_go_still()
		Act.TURNSTART:
			_act_t += delta
			var yaw_now: = man.global_rotation.y
			var dy: = wrapf(yaw_now - _yaw0, - PI, PI)
			_turned += dy
			_yaw0 = yaw_now
			_yaw_last = yaw_now
			if absf(dy) < TURN_STILL_RATE * delta:
				_turn_still += delta
			else:
				_turn_still = 0.0
			var share: = clampf(_turned / _yaw_total, 0.0, 1.0) if absf(_yaw_total) > 0.001 else 1.0
			if t < row.go:



				var tt: = minf(row.time_at_yaw(row.turn * share), row.go)
				if _turn_still >= TURN_STOPPED or _act_t >= TURNSTART_HOLD:
					t = minf(maxf(t, tt) + delta, row.go)
				elif man.net_puppet and ((net_word & 8) == 0 or speed > GO_V * 2.0):




					t = minf(maxf(t, tt) + delta * 3.0, row.go)
				else:
					t = maxf(t, tt)
				_hold_pace(0.0)
				_d_done = 0.0
				_halt_t = 0.0
			else:

				_d_done += real_moved
				var dt: = row.time_at_dist(row.dist_at(row.go) + _d_done / ms)
				t = clampf(dt, minf(t + delta * STEP_CLOCK_MIN, row.length), t + delta * 2.0)
				var t2: = minf(t + 0.1, row.length)
				var v_take: = (row.dist_at(t2) - row.dist_at(t)) / maxf(t2 - t, 0.001) * ms
				_hold_pace(v_take * 1.05)
				if speed >= HALT_V:
					_halt_t = 0.0
			if up:
				_go_rise(0.0)
			elif t >= row.length - 0.04:
				if speed < HALT_V:
					_go_settle()
				else:
					_go_move(row)
			elif t >= row.go and man.aiming:

				_go_move(row)
			elif t >= row.go and speed < HALT_V and _halt(delta, man.net_puppet):
				_go_settle()
			elif t < row.go and not man.net_puppet and _route_left() < 0.05:

				_go_still()
			elif t < row.go and man.net_puppet and (net_word & 8) == 0 and _turn_still >= TURN_STOPPED and speed < GO_V:

				_go_still()


	var want_warp: = 0.0
	if warp_on and row != null and (act == Act.START or act == Act.STOP) and row.dir.length() > 0.01:
		var real_dir: = Vector2.ZERO
		if speed > 0.2:
			real_dir = lv
		elif act == Act.START and not man.net_puppet:
			real_dir = _route_local()
		if real_dir.length() > 0.01:
			var res: = wrapf(atan2(real_dir.x, real_dir.y) - atan2(row.dir.x, row.dir.y), - PI, PI)
			want_warp = clampf(res, - WARP_MAX, WARP_MAX)
		else:
			want_warp = warp
	warp = move_toward(warp, want_warp, delta * WARP_RATE)

	var want_aim: = 0.0
	if act == Act.HIGH:
		want_aim = 1.0
	elif act == Act.MOVE:

		want_aim = _ads_w * _mv
	elif act == Act.RISE and row != null:
		want_aim = clampf((t / row.length - RISE_CLEAR) / (1.0 - RISE_CLEAR), 0.0, 1.0)
	aim_w = move_toward(aim_w, want_aim, delta * AIM_RATE)



func _loco(lv: Vector2, speed: float, moved: float, delta: float) -> void :
	var ms: = Soldier.MODEL_SCALE
	if speed > 0.15:

		var want: = lv / speed
		var a: = _dir.angle_to(want)
		_dir = _dir.rotated(clampf(a, - dir_rate * delta, dir_rate * delta)).normalized()
	var walk: = _ring("walk", _dir)
	var jog: = _ring("jog", _dir)
	var ads: = _ring("ads", _dir)

	var want_ads: = 1.0 if man.aiming and not bool(man.get(&"crouch_lip")) and ads.y > 0.0 else 0.0
	_ads_w = move_toward(_ads_w, want_ads, delta * ADS_RATE)
	var want_jog: = 0.0
	if walk.x > 0.0 and jog.x > 0.0:
		want_jog = smoothstep(walk.x * JOG_FROM * ms, jog.x * JOG_TO * ms, speed) * (1.0 - _ads_w)
	_jog_w = move_toward(_jog_w, want_jog, delta * JOG_RATE)

	var stride: = lerpf(lerpf(walk.y, jog.y, _jog_w), ads.y * 0.5, _ads_w) * ms
	if stride > 0.01:
		_phase2 = fposmod(_phase2 + moved / stride, 2.0)




func _ring(gait: String, d: Vector2) -> Vector2:
	var best_a: = -1.0
	var best_b: = -1.0
	var ra: CT.Row = null
	var rb: CT.Row = null
	for k in CT.DIRS:
		var r: = CT.row("cr_%s_%s" % [gait, k])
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
		return Vector2(ra.speed, ra.stride)
	var aa: = acos(clampf(best_a, -1.0, 1.0))
	var ab: = acos(clampf(best_b, -1.0, 1.0))
	var w: = aa / maxf(aa + ab, 0.0001)
	return Vector2(lerpf(ra.speed, rb.speed, w), lerpf(ra.stride, rb.stride, w))


func _stop_row() -> CT.Row:
	return CT.row("cr_%s_%s_stop" % ["jog" if _jog_w > 0.5 else "walk", _dir_key(_dir)])


func _halt(delta: float, long: = false) -> bool:
	_halt_t += delta
	return _halt_t >= (HALT_T_COPY if long else HALT_T)




func _go_start(lv: Vector2) -> void :
	var r: = CT.row("cr_walk_%s_start" % _dir_key(lv))


	if r == null or man.station_at.x < INF:
		_go_move(null)
		return

	_cross(r, r.go if man.net_puppet else 0.0)
	act = Act.START
	_mv_want = 0.0
	_d_done = 0.0
	_halt_t = 0.0
	_dir = lv.normalized() if lv.length() > 0.01 else _dir
	TickCrew.stat(stats, "starts")




func _off_take(lv: Vector2, speed: float) -> bool:
	if speed < 0.25 or row == null or row.dir.length() < 0.01:
		return false
	var res: = wrapf(atan2(lv.x, lv.y) - atan2(row.dir.x, row.dir.y), - PI, PI)
	return absf(res) > WARP_MAX + deg_to_rad(5.0)





func _sent(speed: float) -> bool:
	if man.net_puppet:
		return speed > GO_V * 2.0
	return man.station_at.x < INF or _route_left() > ROUTE_GO




func _go_walk_off(lv: Vector2) -> void :
	var d: = lv
	if not man.net_puppet and man.station_at.x == INF and _route_left() > ROUTE_GO:
		d = _route_local()
	var r: = CT.row("cr_walk_%s_start" % _dir_key(d))
	if r == null or man.station_at.x < INF:
		_go_move(null)
		return
	_cross(r, r.go)
	act = Act.START
	_mv_want = 0.0
	_d_done = 0.0
	_halt_t = 0.0
	if d.length() > 0.01:
		_dir = d.normalized()
	TickCrew.stat(stats, "starts")




func _go_move(from: CT.Row) -> void :
	if from != null:
		var loop: = CT.row("cr_walk_%s" % _dir_key(from.dir))
		if loop != null:
			_phase2 = loop.phase0
	elif _mv < 0.05 and _v_s.length() > 0.05:



		_dir = _v_s.normalized()
	_mv_len = MV_XF
	if _mv < 0.05 and row != null and row.dir.length() > 0.01 and _dir.length() > 0.01\
	and absf(row.dir.normalized().angle_to(_dir)) > deg_to_rad(45.0):
		_mv_len = MV_XF_TURN
	act = Act.MOVE
	_mv_want = 1.0
	_halt_t = 0.0


func _go_stop(stop: CT.Row, left: float) -> void :
	_cross(stop, stop.time_at_dist(stop.travel - left / Soldier.MODEL_SCALE))
	act = Act.STOP
	_mv_want = 0.0
	_halt_t = 0.0
	TickCrew.stat(stats, "stops")



func _go_settle() -> void :
	var r: = CT.row("cr_walk_%s_stop" % _dir_key(_dir))
	if r == null:
		_go_still()
		return
	_cross(r, maxf(r.still - 0.35, 0.0), XF_SETTLE)
	act = Act.STOP
	_mv_want = 0.0
	_halt_t = 0.0


func _go_still() -> void :
	var r: = _idle_row()
	if r == null:
		return
	_cross(r, randf() * r.length * 0.5)
	act = Act.STILL
	_mv_want = 0.0
	_halt_t = 0.0
	_settled_yaw = man.global_rotation.y
	_yaw_last = _settled_yaw


func _maybe_turn() -> void :
	if man.net_puppet:
		_maybe_turn_copy()
		return
	var f: = man.desired_facing
	f.y = 0.0
	if f.length_squared() < 0.0001:
		return
	var cur: = - man.global_transform.basis.z
	cur.y = 0.0
	if cur.length_squared() < 0.0001:
		return
	var ang: = cur.normalized().signed_angle_to(f.normalized(), Vector3.UP)
	if absf(ang) < TURN_MIN:
		return
	var key: = "cr_turn_%s%s" % ["180" if absf(ang) > TURN_180 else "90", "l" if ang > 0.0 else "r"]
	var r: = CT.row(key)
	if r == null:
		return
	_cross(r, 0.0)
	act = Act.TURN
	_yaw0 = man.global_rotation.y
	_yaw_total = ang
	_turned = 0.0
	_turn_still = 0.0
	TickCrew.stat(stats, "turns")



func _maybe_turn_copy() -> void :
	var yaw_now: = man.global_rotation.y
	var rate: = absf(wrapf(yaw_now - _yaw_last, - PI, PI)) / _dt
	_yaw_last = yaw_now
	if rate < TURN_STILL_RATE:
		_settled_yaw = yaw_now
		return
	var off: = wrapf(yaw_now - _settled_yaw, - PI, PI)
	if absf(off) < COPY_TURN_FROM or rate < COPY_TURN_RATE:
		return
	var r: = CT.row("cr_turn_90%s" % ("l" if off > 0.0 else "r"))
	if r == null:
		return
	_cross(r, 0.0)
	act = Act.TURN
	_yaw0 = yaw_now
	_yaw_total = deg_to_rad(90.0) * signf(off)
	_turned = off
	_turn_still = 0.0
	TickCrew.stat(stats, "turns")






func _go_turn_start() -> bool:
	var s: = man
	if not turn_starts or s.net_puppet or s.aiming or s.station_at.x < INF:
		return false
	if _route_left() < TURNSTART_ROUTE:
		return false
	var to: = _route_point(TURNSTART_AHEAD) - s.global_position
	to.y = 0.0
	if to.length_squared() < 0.01:
		return false
	var cur: = - s.global_transform.basis.z
	cur.y = 0.0
	if cur.length_squared() < 0.0001:
		return false
	var ang: = cur.normalized().signed_angle_to(to.normalized(), Vector3.UP)
	if absf(ang) < TURNSTART_MIN:
		return false
	var r: = CT.row("cr_walk_turn_%s%s" % ["180" if absf(ang) > TURN_180 else "90", "l" if ang > 0.0 else "r"])
	if r == null:
		return false
	_cross(r, 0.0)
	act = Act.TURNSTART
	_yaw0 = s.global_rotation.y
	_yaw_total = ang
	_turned = 0.0
	_turn_still = 0.0
	_act_t = 0.0
	_d_done = 0.0
	_halt_t = 0.0
	_mv_want = 0.0
	_dir = Vector2(0.0, 1.0)
	TickCrew.stat(stats, "turn_starts")
	return true



func _route_local() -> Vector2:
	var to: = _route_point(TURNSTART_AHEAD) - man.global_position
	to.y = 0.0
	var fwd: = - man.global_transform.basis.z
	var left: = - man.global_transform.basis.x
	var v: = Vector2(to.dot(left), to.dot(fwd))
	return v.normalized() if v.length() > 0.001 else Vector2(0.0, 1.0)



func _route_point(ahead: float) -> Vector3:
	var s: = man
	var prev: = s.global_position
	var left: = ahead
	for i in range(s.path_index, s.path.size()):
		var p: Vector3 = s.path[i]
		var seg: = Vector2(p.x - prev.x, p.z - prev.z).length()
		if seg >= left:
			return prev.lerp(p, left / maxf(seg, 0.0001))
		left -= seg
		prev = p
	return prev




func net_flags() -> int:
	if row == null:
		return 0
	if act == Act.START and t < row.go:
		var k: = row.key.trim_prefix("cr_walk_").trim_suffix("_start")
		return 4 | (maxi(CT.DIRS.find(k), 0) << 4)
	if act == Act.TURNSTART and t < row.go:
		return 8 | (maxi(TURNSTART_ROWS.find(row.key), 0) << 4)
	return 0




func _copy_word() -> bool:
	var idx: = (net_word >> 4) & 7
	if (net_word & 8) != 0:
		if idx >= TURNSTART_ROWS.size():
			return false
		var r: = CT.row(TURNSTART_ROWS[idx])
		if r == null:
			return false
		_cross(r, 0.0)
		act = Act.TURNSTART
		_yaw0 = man.global_rotation.y
		_yaw_total = r.turn
		_turned = 0.0
		_turn_still = 0.0
		_act_t = 0.0
		_d_done = 0.0
		_halt_t = 0.0
		_mv_want = 0.0
		_dir = Vector2(0.0, 1.0)
		TickCrew.stat(stats, "turn_starts")
		return true
	if idx >= CT.DIRS.size():
		return false
	var r2: = CT.row("cr_walk_%s_start" % CT.DIRS[idx])
	if r2 == null:
		return false
	_cross(r2, 0.0)
	act = Act.START
	_mv_want = 0.0
	_d_done = 0.0
	_halt_t = 0.0
	if r2.dir.length() > 0.01:
		_dir = r2.dir.normalized()
	TickCrew.stat(stats, "starts")
	return true




func walks_now() -> bool:
	match act:
		Act.MOVE:
			return true
		Act.START, Act.TURNSTART:
			return row != null and t >= row.go - 0.15
		Act.STOP:
			return row != null and t <= row.still + 0.15
	return false





func _wake() -> void :
	_from_row = null
	_xf = 1.0
	_pace = INF
	_v_s = _local_v()
	_real_s = _v_s.length()
	_d_last = man.global_position
	_settled_yaw = man.global_rotation.y
	_yaw_last = _settled_yaw
	if _v_s.length() > HALT_V:
		_dir = _v_s.normalized()
		act = Act.MOVE
		_mv = 1.0
		_mv_want = 1.0
	elif act != Act.RISE and act != Act.HIGH and act != Act.LOWER:
		var r: = _idle_row()
		if r != null:
			row = r
			t = randf() * r.length * 0.5
			_slot = 1 - _slot
			_set_clip(_slot, row.clip)
		act = Act.STILL
		_mv = 0.0
		_mv_want = 0.0
	TickCrew.stat(stats, "wakes")



func _turn_grow() -> void :
	var r: = CT.row("cr_turn_180%s" % ("l" if _yaw_total > 0.0 else "r"))
	if r == null:
		return
	_yaw_total = deg_to_rad(180.0) * signf(_yaw_total)
	_cross(r, r.time_at_yaw(r.turn * clampf(_turned / _yaw_total, 0.0, 1.0)))


func _go_rise(at: float) -> void :
	var r: = CT.row("cr_rise")
	if r == null:
		return
	_cross(r, at)
	act = Act.RISE
	_mv_want = 0.0
	TickCrew.stat(stats, "rises")


func _go_lower() -> void :
	var r: = CT.row("cr_lower")
	if r == null:
		_go_still()
		return
	var at: = 0.0
	if act == Act.RISE and row != null:
		at = _match_lower(r, t / maxf(row.length, 0.001))
	_cross(r, at)
	act = Act.LOWER
	TickCrew.stat(stats, "lowers")


func _go_reload() -> void :
	_reload_k = 1 - _reload_k
	var r: = CT.row("cr_reload%d" % (_reload_k + 1))
	if r == null:
		return
	_cross(r, 0.0)
	act = Act.RELOAD
	TickCrew.stat(stats, "reloads")




static func _match_lower(lower: CT.Row, rise_share: float) -> float:
	return lower.length * clampf(1.0 - rise_share, 0.0, 1.0)


static func _match_rise(lower: CT.Row, lower_t: float) -> float:
	var rise: = CT.row("cr_rise")
	if rise == null:
		return 0.0
	return rise.length * clampf(1.0 - lower_t / maxf(lower.length, 0.001), 0.0, 1.0)


func _cross(to: CT.Row, at: float, length: = XF) -> void :
	if to == null:
		return
	_xf_len = length

	_pace = INF
	if _from_row != null and _xf < 1.0 and _mv < 0.999:




		row = to
		t = clampf(at, 0.0, to.length)
		_set_clip(_slot, row.clip)
		return
	if row != null and _mv < 0.999:
		_from_row = row
		_from_t = t
		_xf = 0.0
	else:

		_from_row = null
		_xf = 1.0
	row = to
	t = clampf(at, 0.0, to.length)
	_slot = 1 - _slot
	_set_clip(_slot, row.clip)




func _end(now: = false) -> void :
	var p: SoldierPose = man._pose
	if _hand_out_due and not now:
		return
	if p != null and not now and row != null:
		p.request_snapshot()
		_hand_out_due = true
		_out_msec = SimClock.ms()
		return
	_off_now()
	_write()


func _off_now() -> void :
	act = Act.NONE
	_w = 0.0


	if _spliced and man._tree != null:
		_put(&"parameters/tsmix/blend_amount", 0.0)
	_from_row = null
	_xf = 1.0
	_mv = 0.0
	_mv_want = 0.0
	_hand_in_due = false
	_hand_out_due = false
	_tree_due = false
	aim_w = 0.0
	TickCrew.stat(stats, "ended")




func _publish(p: SoldierPose) -> void :
	var on: = act != Act.NONE

	var w: = _w if on else 0.0
	p.set(&"crouch_w", w)
	p.set(&"crouch_aim", aim_w * w if on else 0.0)
	var lh: = 1.0
	if on and row != null:
		lh = row.lh_at(t)
		if _from_row != null and _xf < 1.0:
			lh = lerpf(_from_row.lh_at(_from_t), lh, _xf)
	p.set(&"crouch_lh", lh)


func _write() -> void :
	var tree: = man._tree
	if tree == null or not _spliced:
		return
	if act != Act.NONE and row != null:
		_put(StringName("parameters/tss%d/seek_request" % _slot), t, true)
		if _from_row != null and _xf < 1.0:
			_put(StringName("parameters/tss%d/seek_request" % (1 - _slot)), _from_t, true)
	var x: = float(_slot) if _xf >= 1.0 else lerpf(float(1 - _slot), float(_slot), _xf)
	_put(&"parameters/tsab/blend_amount", x)
	_put(&"parameters/tslm/blend_amount", smoothstep(0.0, 1.0, _mv))
	if _mv > 0.001:
		var lw: = CT.row("cr_walk_f")
		var lj: = CT.row("cr_jog_f")
		var la: = CT.row("cr_ads_f")
		var ph: = fposmod(_phase2, 1.0)
		if lw != null:
			_put(&"parameters/tsws/seek_request", ph * lw.length, true)
		if lj != null:
			_put(&"parameters/tsjs/seek_request", ph * lj.length, true)
		if la != null:
			_put(&"parameters/tsas/seek_request", _phase2 * 0.5 * la.length, true)
		_put(&"parameters/tswl/blend_position", _dir)
		_put(&"parameters/tsjl/blend_position", _dir)
		_put(&"parameters/tsal/blend_position", _dir)
		_put(&"parameters/tswj/blend_amount", _jog_w)
		_put(&"parameters/tsaw/blend_amount", _ads_w)
	_put(&"parameters/tsmix/blend_amount", _w)



func _put(key: StringName, v: Variant, always: = false) -> void :
	if not always and _set.get(key) == v:
		return
	_set[key] = v
	man._tree.set(key, v)


func _set_clip(i: int, clip: StringName) -> void :
	if _node[i] == null or _clip[i] == clip:
		return
	(_node[i] as AnimationNodeAnimation).animation = StringName("robot/" + String(clip))
	_clip[i] = clip





func _splice() -> bool:
	var tree: = man._tree
	if tree == null:
		return false
	var root: = tree.tree_root as AnimationNodeBlendTree
	if root == null:
		return false
	if root.has_node(&"tsmix"):
		for i in 2:
			_node[i] = root.get_node(StringName("tsa%d" % i))
			_clip[i] = &""
		_spliced = _node[0] != null and _node[1] != null
		return _spliced
	if not root.has_node(&"dmix"):
		return false
	var first: = CT.row("cr_idle")
	if first == null:
		return false
	var nodes: Array[StringName] = [&"tsmix", &"tsab", &"tslm", &"tswj", &"tswl", &"tsjl", &"tswh", &"tsjh", &"tsws", 
		&"tsjs", &"tsal", &"tsah", &"tsas", &"tsaw"]
	for i in 2:
		var a: = AnimationNodeAnimation.new()
		a.animation = StringName("robot/" + String(first.clip))
		var hold: = AnimationNodeTimeScale.new()
		var seek: = AnimationNodeTimeSeek.new()
		seek.explicit_elapse = false
		root.add_node(StringName("tsa%d" % i), a)
		root.add_node(StringName("tsh%d" % i), hold)
		root.add_node(StringName("tss%d" % i), seek)
		root.connect_node(StringName("tsh%d" % i), 0, StringName("tsa%d" % i))
		root.connect_node(StringName("tss%d" % i), 0, StringName("tsh%d" % i))
		_node[i] = a
		_clip[i] = first.clip
		nodes.append_array([StringName("tsa%d" % i), StringName("tsh%d" % i), StringName("tss%d" % i)])
	root.add_node(&"tsab", AnimationNodeBlend2.new())
	root.connect_node(&"tsab", 0, &"tss0")
	root.connect_node(&"tsab", 1, &"tss1")
	for g in [["tswl", "tswh", "tsws", "walk"], ["tsjl", "tsjh", "tsjs", "jog"], ["tsal", "tsah", "tsas", "ads"]]:
		var bs: = AnimationNodeBlendSpace2D.new()
		bs.min_space = Vector2(-1.1, -1.1)
		bs.max_space = Vector2(1.1, 1.1)
		bs.blend_mode = AnimationNodeBlendSpace2D.BLEND_MODE_INTERPOLATED
		bs.sync = true
		for k in CT.DIRS:
			var r: = CT.row("cr_%s_%s" % [g[3], k])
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
	root.add_node(&"tswj", AnimationNodeBlend2.new())
	root.connect_node(&"tswj", 0, &"tsws")
	root.connect_node(&"tswj", 1, &"tsjs")
	root.add_node(&"tsaw", AnimationNodeBlend2.new())
	root.connect_node(&"tsaw", 0, &"tswj")
	root.connect_node(&"tsaw", 1, &"tsas")
	root.add_node(&"tslm", AnimationNodeBlend2.new())
	root.connect_node(&"tslm", 0, &"tsab")
	root.connect_node(&"tslm", 1, &"tsaw")
	root.add_node(&"tsmix", AnimationNodeBlend2.new())
	root.connect_node(&"tsmix", 1, &"tslm")
	if not ACT_SPLICE.insert(root, &"tsmix", nodes):
		return false
	for nm in [&"tsh0", &"tsh1", &"tswh", &"tsjh", &"tsah"]:
		tree.set(StringName("parameters/%s/scale" % nm), 0.0)
	tree.set(&"parameters/tsab/blend_amount", 0.0)
	tree.set(&"parameters/tslm/blend_amount", 0.0)
	tree.set(&"parameters/tswj/blend_amount", 0.0)
	tree.set(&"parameters/tsaw/blend_amount", 0.0)
	tree.set(&"parameters/tsmix/blend_amount", 0.0)
	_set.clear()
	_spliced = true
	TickCrew.stat(stats, "spliced")
	return true
