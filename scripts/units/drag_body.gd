class_name DragBody
extends RefCounted












































const DT: = preload("res://scripts/units/drag_take.gd")
const DP: = preload("res://scripts/units/drag_pose.gd")

enum Act{NONE, RUN_IN, GRAB, HAUL, MATE_WALK, MATE_OUT}



const FADE_IN: = 0.24
const FADE_OUT: = 0.42

const XFADE: = 0.26


const RATE: = Vector2(0.96, 1.04)

const IN_RATE: = Vector2(0.92, 1.14)



const ENTRY_REACH: = 0.8
const THROUGH_REACH: = 0.6


const HOLD_GRACE: = 1.2


const ENTRY_TURN: = 0.62

const THROUGH: = Vector2(0.66, 1.08)
const LATE: = 1.28

const JOGGING: = 1.1
const STOOD: = 0.55

const MOMENTUM_T: = 0.12

const RUN_IN_MAX: = 4.6

const STRAY: = 0.4
const STRAY_T: = 0.3

















const RUN_IN_STALL: = 0.35
static var stall_watch: = not UserArgs.args.has("--oldrunin")
var _run_in_kept: = 0.0

var refused_for: = 0

var _stalled_id: = 0
var _stalls: = 0


const PACE_MIN: = 0.02


const BLOCKED_T: = 0.25

const MATE_SMOOTH: = 0.25










const MATE_BEAT_T: = 0.9

const MATE_PULL: = 0.6

const MATE_TEMPO: = Vector2(0.6, 1.9)
const MATE_TEMPO_T: = 0.5

const MATE_SIDE: = 1.2
const MATE_SIDE_MAX: = 0.6



static var old_mate_beat: = UserArgs.args.has("--oldmatebeat")
const MATE_SIDE_PHASE: = 0.25
const MATE_PHASE_SPREAD: = 0.1
const MATE_WANDER: = 0.07
const MATE_WANDER_T: = Vector2(3.5, 6.5)






const MATE_APART_ZONE: = 0.1
const MATE_APART: = 0.5

var _beside: WeakRef = null

var _mate_slip: = 0.0


const FRONT_CONE: = 0.9

const APPROACH: = 2.3

var man: Soldier = null
var act: = Act.NONE

var side: = -1.0



const MATE_ASK: = 0.25
const MATE_OUT_TO: = 0.5

var mate: = false

var _blocked_t: = 0.0
var _mate_v: = 0.0
var _mate_ask_t: = 0.0


var _mate_tempo: = 1.0
var _mate_mark_v: = -1.0
var _mate_blocked_t: = 0.0
var _mate_want: = 0.0


var _mate_walked: = false



var keys: Array[int] = [0, 0]
var ps: Array[float] = [0.0, 0.0]
var cur: = 0
var x: = 0.0

var w: = 0.0
var sw: = 0.0
var rate: = 1.0

var planned: = false
var hold_at: = Vector3.ZERO
var ahead: = Vector3.FORWARD
var right: = Vector3.RIGHT

var whom: Soldier = null
var anchor_at: = Vector3.ZERO

var way_in: = false


var warp: = Vector3.ZERO
var turn0: = 0.0

var arrived: = false
var _arrived_t: = 0.0
var p_in0: = 0.0
var _mom: = Vector3.ZERO
var _t: = 0.0
var _stray_t: = 0.0
var _last_at: = Vector3.INF
var _acts: = 0
var _name_hash: = 0



var _spliced: = false
var _node: Array[AnimationNode] = [null, null]
var _clip: Array[StringName] = [&"", &""]


var _strap_asked: = 0

var _pushed_main: = 0
var _pushed_off: = 0


var _still_t: = 0.0
var _still_m: = 0.0
var _still_said: = 0.0
var _w_set: = -1.0
var _x_set: = -1.0
const SEEK: Array[StringName] = [&"parameters/gseek0/seek_request", &"parameters/gseek1/seek_request"]


func setup(s: Soldier) -> RefCounted:
	man = s
	_name_hash = absi(hash(String(s.name)))
	return self



static var log_on: = UserArgs.args.has("--draglog")
var _said: = ""


func say(what: String) -> void :
	if not log_on or what == _said:
		return
	_said = what
	print("[drag] %s f%d %s" % [str(man.name) if man != null else "?", Engine.get_physics_frames(), what])



func _deal(k: int) -> float:
	return float(absi(hash([_name_hash, _acts, k])) % 10007) / 10006.0



func on() -> bool:
	return act != Act.NONE or w > 0.0


func running_in() -> bool:
	return act == Act.RUN_IN



func mate_on() -> bool:
	return act == Act.MATE_WALK or act == Act.MATE_OUT



func holding() -> bool:
	return act == Act.GRAB or act == Act.HAUL




func has_him() -> bool:
	return act != Act.NONE and not mate_on()





const STAND_WAIT: = 0.45
var _stood_t: = 0.0


func may_begin() -> bool:
	if not planned or act != Act.NONE or man == null:
		return false
	return Vector2(man.velocity.x, man.velocity.z).length() > STOOD or _stood_t < STAND_WAIT



func waited(delta: float) -> void :
	if man != null and Vector2(man.velocity.x, man.velocity.z).length() <= STOOD:
		_stood_t += delta
	else:
		_stood_t = 0.0



func standing() -> bool:
	if act == Act.RUN_IN:
		return true
	if act != Act.GRAB:
		return false
	var r: = DT.row_at(keys[cur])
	return r != null and ps[cur] < r.hold_p


static func yaw_of(d: Vector3) -> float:
	return atan2( - d.x, - d.z)


func _row(i: int) -> DT.Row:
	return DT.row_at(keys[i])


func _scale() -> float:
	return Soldier.MODEL_SCALE








static func shoulders_of(c: Soldier) -> Vector3:
	var sh: Array = c.shoulder_points()
	var a: Vector3 = ((sh[0] as Vector3) + (sh[1] as Vector3)) * 0.5
	a.y = c.global_position.y
	return a




func plan(c: Soldier, dest: Vector3, from: Vector3) -> bool:
	planned = false
	if c == null or not DT.ready():
		return false
	if stall_watch and refused_for != 0 and c.get_instance_id() == refused_for:
		say("not planned: the run-in was given up for this man (fetched the old way)")
		return false
	var a: = shoulders_of(c)
	_stood_t = 0.0
	var way: = dest - a
	way.y = 0.0
	if way.length() < 0.6:

		way = c.global_transform.basis * c.rescue_axis
		way.y = 0.0
	if way.length_squared() < 1e-06:
		return false
	ahead = - way.normalized()
	right = ahead.cross(Vector3.UP).normalized()


	var off: = (from - a).dot(right)
	side = 1.0 if off < -0.35 else -1.0
	var grab: = DT.row_for("grab", side)
	if grab == null:
		return false
	var m: = grab.mid_at(grab.hold_p)
	var s: = _scale()
	hold_at = a - (right * m.x + ahead * m.z) * s
	hold_at.y = a.y
	whom = c
	anchor_at = a
	planned = true
	say("planned: the man on his %s, his place %.2f m from him, %.2f m to his place" % [
		"right" if side > 0.0 else "left", Vector2(hold_at.x - a.x, hold_at.z - a.z).length(), 
		Vector2(hold_at.x - from.x, hold_at.z - from.z).length()])
	return true



func stale(c: Soldier) -> bool:
	var a: = shoulders_of(c)
	return Vector2(a.x - anchor_at.x, a.z - anchor_at.z).length() > 0.3



func in_phase() -> float:
	for i in 2:
		var r: = DT.row_at(keys[i])
		if r != null and r.part == "in":
			return ps[i]
	return 1.0



func anchored(p: float) -> Vector3:
	var r: = DT.row_for("in", side)
	if r == null:
		return hold_at
	var v: = r.path_at(p)
	return hold_at + (right * v.x + ahead * v.z) * _scale()




func goal(from: Vector3) -> Vector3:
	way_in = false
	if not planned:
		return from
	var to: = hold_at - from
	to.y = 0.0
	var along: = to.dot(ahead)
	var across: = absf(to.dot(right))


	if along > APPROACH + 0.6 and across < along * FRONT_CONE:
		way_in = true
		return hold_at - ahead * APPROACH
	if along > 0.9 and across < maxf(0.8, along * FRONT_CONE):
		return hold_at
	return late_at()



func late_at() -> Vector3:
	var r: = DT.row_for("in", side)
	if r == null:
		return hold_at
	return anchored(r.phase_of(LATE))




func _progress(p: float) -> float:
	var r: = DT.row_for("in", side)
	if r == null:
		return 1.0
	var a0: = r.arc_at(p_in0)
	var a1: = r.arc_at(r.hold_p)
	if a1 - a0 < 0.01:
		return clampf((p - p_in0) / maxf(r.hold_p - p_in0, 0.01), 0.0, 1.0)
	return clampf((r.arc_at(p) - a0) / (a1 - a0), 0.0, 1.0)


func _momentum() -> Vector3:
	return _mom * (MOMENTUM_T * (1.0 - exp( - _t / MOMENTUM_T)))




func capsule_at(p: float) -> Vector3:
	return anchored(p) + (warp + _momentum()) * (1.0 - _progress(p))



func _take_velocity(p: float) -> Vector3:
	var r: = DT.row_for("in", side)
	if r == null:
		return Vector3.ZERO
	var dp: = 0.012
	var a: = anchored(clampf(p - dp, 0.0, 1.0))
	var b: = anchored(clampf(p + dp, 0.0, 1.0))
	var v: = (b - a) / (2.0 * dp * r.length / maxf(rate, 0.01))
	v.y = 0.0
	return v




func entry_for(pos: Vector3, vel: Vector3) -> float:
	if not planned:
		return -1.0
	var r: = DT.row_for("in", side)
	if r == null:
		return -1.0
	var v: = Vector3(vel.x, 0.0, vel.z)
	var speed: = v.length()
	if speed >= JOGGING:

		if v.normalized().dot(ahead) < cos(ENTRY_TURN):
			return -1.0
		var best: = -1.0
		var best_d: = THROUGH_REACH
		var p_a: = r.phase_of(THROUGH.x)
		var p_b: = r.phase_of(THROUGH.y)
		for k in 13:
			var p: = lerpf(p_a, p_b, float(k) / 12.0)
			var at: = anchored(p)
			var d: = Vector2(at.x - pos.x, at.z - pos.z).length()
			if d < best_d:
				best_d = d
				best = p
		return best
	if speed <= STOOD:
		var at: = late_at()
		if Vector2(at.x - pos.x, at.z - pos.z).length() <= ENTRY_REACH:
			return r.phase_of(LATE)
	return -1.0



func begin_run_in(p: float, pos: Vector3, yaw: float, vel: Vector3) -> void :
	var r: = DT.row_for("in", side)
	if r == null:
		return
	act = Act.RUN_IN
	mate = false
	arrived = false
	_run_in_kept = 0.0
	p_in0 = p
	keys = [DT.clip_index(r.key), 0]
	ps = [p, 0.0]
	cur = 0
	x = 0.0
	_t = 0.0
	_stray_t = 0.0
	rate = 1.0
	var take_v: = r.speed_at(p) * _scale()
	var speed: = Vector2(vel.x, vel.z).length()
	if take_v > 0.5 and speed > 0.5:
		rate = clampf(speed / take_v, IN_RATE.x, IN_RATE.y)
	var a: = anchored(p)
	warp = Vector3(pos.x - a.x, 0.0, pos.z - a.z)
	turn0 = wrapf(yaw - yaw_of(ahead), - PI, PI)
	var tv: = _take_velocity(p)
	_mom = Vector3(vel.x - tv.x, 0.0, vel.z - tv.z)
	_last_at = pos
	say("run-in begins at %.2f s of the take, going %.2f m/s (the take %.2f), pace x%.2f, %.2f m off its path, turned %+.0f deg off its facing"
		%[r.from + p * r.length, speed, take_v, rate, warp.length(), rad_to_deg(turn0)])




func tick_run_in(delta: float) -> bool:
	var r: = _row(cur)
	if r == null:
		act = Act.NONE
		return false
	_t += delta
	_run_in_kept = 0.0
	ps[cur] = minf(ps[cur] + delta * rate / r.length, 1.0)
	_fade(delta, true)
	if ps[cur] >= r.take_p - 0.5 * XFADE * rate / r.length:
		arrived = true
		_arrived_t = 0.0
		_join()
		return false
	return true




func _join() -> void :
	var from: = _row(cur)
	var g: = DT.row_for("grab", side)
	if g == null:
		act = Act.NONE
		return
	var src_t: = from.from + ps[cur] * from.length if from != null else DT.T_TAKE
	var o: = 1 - cur
	keys[o] = DT.clip_index(g.key)
	ps[o] = g.phase_of(src_t)
	cur = o
	act = Act.GRAB
	say("the join at %.2f s of the take: his hands are at the man" % src_t)





func begin_cold(c: Soldier, yaw: float) -> void :
	var a: = shoulders_of(c)
	a.y = man.global_position.y
	ahead = Vector3( - sin(yaw), 0.0, - cos(yaw))
	right = ahead.cross(Vector3.UP).normalized()
	side = 1.0 if (a - man.global_position).dot(right) > 0.0 else -1.0
	whom = c
	anchor_at = a
	planned = true
	way_in = false
	var r: = DT.row_for("in", side)
	if r == null:
		return
	var p: = r.phase_of(LATE)

	var v: = r.path_at(p)
	hold_at = man.global_position - (right * v.x + ahead * v.z) * _scale()
	say("hold taken with no run-in: from a stand, the man on his %s" % ("right" if side > 0.0 else "left"))
	begin_run_in(p, man.global_position, yaw, Vector3.ZERO)




func tick(delta: float, towing: bool) -> void :
	if mate:
		_mate_tick(delta)
		return
	_t += delta
	var here: = man.global_position
	var moved: = 0.0
	if _last_at != Vector3.INF:
		moved = Vector2(here.x - _last_at.x, here.z - _last_at.z).length()
	_last_at = here
	if towing:
		arrived = false
	elif arrived:

		_arrived_t += delta
		if _arrived_t > HOLD_GRACE:
			if stall_watch:
				say("his hands at the man %.1f s and hold never taken: the run-in given up for him" % _arrived_t)
				_give_up()
			else:
				let_go()
	elif act != Act.NONE and act != Act.RUN_IN:
		let_go()


	if log_on:
		if towing and act == Act.HAUL:
			_still_t += delta
			_still_m += moved
			if _still_t >= 1.0:
				if _still_m < 0.15:
					_still_said += 1.0
					var c: Soldier = man.drag_target if is_instance_valid(man.drag_target) else null
					var slack: float = man.tow_slack(c) if c != null else -1.0
					var dy: float = man.global_position.y - c.global_position.y if c != null else 0.0
					say("held %.0f s with him (%.2f m in the last second): blocked %.2f s, slack %.2f m, his path %d points, moving %s, his floor %+.2f, the man %+.2f under him"
						%[_still_said, _still_m, _blocked_t, slack, man.path.size(), str(man.is_moving()), 
							man.global_position.y, dy])
				else:
					_still_said = 0.0
				_still_t = 0.0
				_still_m = 0.0
		else:
			_still_t = 0.0
			_still_m = 0.0
			_still_said = 0.0
	if act == Act.HAUL and moved > 0.002:

		var f: = - man.global_transform.basis.z
		f.y = 0.0
		if f.length_squared() > 1e-06:
			ahead = f.normalized()
			right = ahead.cross(Vector3.UP).normalized()
	match act:
		Act.GRAB:
			var o: = 1 - cur
			var ro: = _row(o)
			if ro != null and x != float(cur):
				ps[o] = minf(ps[o] + delta * rate / ro.length, 1.0)
			var g: = _row(cur)
			if g == null:
				act = Act.NONE
			elif ps[cur] < g.hold_p:
				ps[cur] = minf(ps[cur] + delta * rate / g.length, g.hold_p)
			elif towing:
				_start_back()
		Act.HAUL:
			_haul_clock(delta, moved)
	x = move_toward(x, float(cur), delta / XFADE)
	_fade(delta, act != Act.NONE)
	if act == Act.NONE and w <= 0.0:
		keys = [0, 0]
		ps = [0.0, 0.0]
		x = float(cur)
		turn0 = 0.0


func _start_back() -> void :
	act = Act.HAUL
	rate = lerpf(RATE.x, RATE.y, _deal(1))
	say("starts back with him, pace x%.2f" % rate)







func _haul_clock(delta: float, moved: float) -> void :
	var r: = _row(cur)
	if r == null:
		act = Act.NONE
		return
	if not man.is_moving():
		_blocked_t = 0.0
		return
	var want_m: = r.speed_at(ps[cur]) * _scale() * rate * delta
	if want_m > 0.004 and moved < 0.3 * want_m:
		_blocked_t += delta
	else:
		_blocked_t = 0.0
	if _blocked_t > BLOCKED_T:
		_haul(moved)
		return
	var np: = ps[cur] + delta * rate / r.length
	if r.part == "grab":
		if np < 1.0:
			ps[cur] = np
			return

		var h: = DT.row_for("haul", side)
		if h == null:
			ps[cur] = 1.0
			return
		keys[cur] = DT.clip_index(h.key)
		ps[cur] = fposmod((np - 1.0) * r.length / h.length, 1.0)
		return
	ps[cur] = fposmod(np, 1.0)




func drives() -> bool:
	return act == Act.HAUL and not mate and _blocked_t <= BLOCKED_T and man != null and man.is_moving()



func _haul(moved: float) -> void :
	var r: = _row(cur)
	if r == null:
		act = Act.NONE
		return
	var m: = moved / _scale()
	if r.part == "grab":
		var left: = r.travel - r.arc_at(ps[cur])
		if m < left:
			ps[cur] = r.advance(ps[cur], m)
			return

		var h: = DT.row_for("haul", side)
		if h == null:
			ps[cur] = 1.0
			return
		keys[cur] = DT.clip_index(h.key)
		ps[cur] = fposmod(h.advance(0.0, m - left), 1.0)
		return
	ps[cur] = fposmod(r.advance(ps[cur], m), 1.0)


func _fade(delta: float, want: bool) -> void :
	w = move_toward(w, 1.0 if want else 0.0, delta / (FADE_IN if want else FADE_OUT))
	sw = w * w * (3.0 - 2.0 * w)





func watch_run_in(delta: float) -> void :
	if act != Act.RUN_IN or not stall_watch:
		return
	_run_in_kept += delta
	if _run_in_kept < RUN_IN_STALL:
		return
	var id: int = whom.get_instance_id() if is_instance_valid(whom) else 0
	_stalls = _stalls + 1 if id == _stalled_id else 1
	_stalled_id = id
	if log_on:
		say("run-in kept from its clock %.2f s (%s): lets go%s" % [_run_in_kept, man.drag_tick_owner(), 
			", the run-in given up for him" if _stalls >= 2 else ", to be planned again when he is free"])
	if _stalls >= 2:
		_give_up()
	else:
		let_go()



func _give_up() -> void :
	refused_for = whom.get_instance_id() if is_instance_valid(whom) else 0
	let_go()




func let_go() -> void :
	if act == Act.NONE:
		return

	if act == Act.HAUL:
		refused_for = 0
	say("lets go (pushed %d times in the act on the game's thread, %d on a crew's)" % [_pushed_main, _pushed_off])
	_pushed_main = 0
	_pushed_off = 0
	act = Act.NONE
	arrived = false
	planned = false
	whom = null
	_acts += 1



func cut() -> void :
	let_go()
	mate = false
	_mate_walked = false
	w = 0.0
	sw = 0.0
	keys = [0, 0]
	ps = [0.0, 0.0]
	x = float(cur)
	turn0 = 0.0
	_last_at = Vector3.INF






func pace() -> float:
	if act == Act.GRAB:
		return 0.0
	if act != Act.HAUL:
		return INF
	var r: = _row(cur)
	if r == null:
		return INF
	return maxf(r.speed_at(ps[cur]) * _scale() * rate, PACE_MIN)




func tow_point() -> Vector3:
	if act == Act.RUN_IN:

		if not is_instance_valid(whom):
			return Vector3.INF
		var a: = whom.global_transform * whom.rescue_anchor
		a.y = man.global_position.y
		return a
	if not holding():
		return Vector3.INF
	var r: = _row(cur)
	if r == null:
		return Vector3.INF
	var m: = r.mid_at(ps[cur])
	var b: = man.global_transform.basis
	var at: = man.global_position + (b.x * m.x - b.z * m.z) * _scale()
	at.y = man.global_position.y
	return at



func hands_y() -> float:
	if not holding():
		return 0.0
	var r: = _row(cur)
	return r.mid_at(ps[cur]).y * _scale() if r != null else 0.0





const STRAP_LIFT: = Vector2(0.12, 0.42)


func strap_lift() -> float:
	if not DP.strap_on or not holding():
		return -1.0
	return clampf(hands_y() - DP.STRAP_LEN, STRAP_LIFT.x, STRAP_LIFT.y)









const TOUCH_BLADE: = 0.35
const TOUCH_BACK: = 0.12


func touch_point(from: Vector3) -> Vector3:
	var p: = man._pose
	var skel: = man._skel
	if not holding() or p == null or skel == null or not p.shoulders_ready or p._spine.is_empty():
		return Vector3.INF
	var xf: = skel.global_transform
	var a: Vector3 = xf * (p.shoulder_local[0] as Vector3)
	var b: Vector3 = xf * (p.shoulder_local[1] as Vector3)
	var near: = a if a.distance_squared_to(from) < b.distance_squared_to(from) else b
	var top: int = p._spine[p._spine.size() - 1]
	var chest: = skel.get_bone_global_pose(top)
	var front: Vector3 = xf.basis * ((chest.basis * skel.get_bone_global_rest(top).basis.inverse()) * Vector3(0, 0, 1))
	var back: = - front.normalized() if front.length_squared() > 1e-08 else Vector3.ZERO
	var mid: = (a + b) * 0.5
	var out: = from - near
	out.y = 0.0
	out = out.normalized() if out.length_squared() > 1e-08 else Vector3.ZERO
	var best: = near + out * 0.1 + Vector3.UP * 0.04

	var low: Vector3 = xf * skel.get_bone_global_pose(p._spine[0]).origin + back * TOUCH_BACK
	for c: Vector3 in [near.lerp(mid, TOUCH_BLADE) + back * TOUCH_BACK, mid + back * TOUCH_BACK + Vector3.UP * 0.04, low]:
		if c.distance_squared_to(from) < best.distance_squared_to(from):
			best = c
	return best



func reach() -> float:
	if mate:
		return 0.0
	if act == Act.RUN_IN:
		var r: = _row(cur)
		if r == null:
			return 0.0
		return smoothstep(r.phase_of(DT.T_TAKE - 0.34), r.phase_of(DT.T_TAKE), ps[cur])
	return 1.0

















func mate_walk(side: = 0, other: Soldier = null) -> void :
	_mate_ask_t = 0.0
	_beside = weakref(other) if other != null else null
	if act == Act.MATE_WALK or (act != Act.NONE and not mate):
		return
	var r: = DT.row("mate_walk")
	if r == null:
		return
	var k: = DT.clip_index("mate_walk")
	var p: = _deal(5)
	if not old_mate_beat:
		p = fposmod((MATE_SIDE_PHASE if side < 0 else 0.0) + MATE_PHASE_SPREAD * (_deal(5) - 0.5), 1.0)
	if w > 0.0 and keys[cur] != 0:
		var o: = 1 - cur
		keys[o] = k
		ps[o] = p
		cur = o
	else:
		keys = [k, 0]
		ps = [p, 0.0]
		cur = 0
		x = 0.0
	act = Act.MATE_WALK
	mate = true
	_mate_walked = true
	_mate_v = 0.0
	_mate_mark_v = -1.0
	_mate_blocked_t = 0.0
	_mate_want = 0.0
	_mate_slip = 0.0
	planned = false
	whom = null
	turn0 = 0.0
	rate = lerpf(0.96, 1.04, _deal(6))
	_last_at = man.global_position
	_acts += 1
	say("walks backwards beside the rescuer, from %.2f of the loop" % p)




func mate_drives() -> bool:
	return act == Act.MATE_WALK and mate and _mate_blocked_t <= BLOCKED_T and man != null and _row(cur) != null







func mate_velocity(err: Vector3, mark_v: Vector3, push: Vector3, delta: float) -> Vector3:
	var r: = _row(cur)
	var back: = man.global_transform.basis.z
	back.y = 0.0
	if r == null or back.length_squared() < 1e-06 or r.length <= 0.0:
		return mark_v + push
	back = back.normalized()
	var mean: = r.travel / r.length * _scale() * rate
	var along: = err.dot(back)
	if _mate_mark_v < 0.0:

		_mate_mark_v = maxf(mark_v.dot(back), 0.0)
		_mate_tempo = clampf(_mate_mark_v / maxf(mean, 0.05), MATE_TEMPO.x, MATE_TEMPO.y)
	else:
		_mate_mark_v = lerpf(_mate_mark_v, maxf(mark_v.dot(back), 0.0), 1.0 - exp( - delta / MATE_BEAT_T))
	var want: = maxf(_mate_mark_v + along * MATE_PULL, 0.0)
	var tempo: = clampf(want / maxf(mean, 0.05), MATE_TEMPO.x, MATE_TEMPO.y)

	if not old_mate_beat:
		var swing: = lerpf(MATE_WANDER_T.x, MATE_WANDER_T.y, _deal(9))
		tempo *= 1.0 + MATE_WANDER * sin(TAU * (_t / swing + _deal(10)))

	_mate_slip = 0.0
	var o = _beside.get_ref() if _beside != null and not old_mate_beat else null
	if is_instance_valid(o) and o.drag_body != null and int(o.drag_body.act) == Act.MATE_WALK:
		var s: = fposmod(ps[cur] - float(o.drag_body.ps[o.drag_body.cur]), 0.5)
		var off: = 0.25 - s
		if absf(off) > 0.25 - MATE_APART_ZONE:
			_mate_slip = MATE_APART * off
	_mate_tempo = lerpf(_mate_tempo, tempo, 1.0 - exp( - delta / MATE_TEMPO_T))
	_mate_want = r.speed_at(ps[cur]) * _scale() * rate * _mate_tempo
	var side: = ((err - back * along) * MATE_SIDE).limit_length(MATE_SIDE_MAX)
	return back * _mate_want + side + (push - back * push.dot(back))





func mate_out() -> void :
	if not _mate_walked or act == Act.MATE_OUT or (act != Act.NONE and not mate):
		return
	_mate_walked = false
	var r: = DT.row("mate_out")
	if r == null:
		return
	var k: = DT.clip_index("mate_out")
	if w > 0.0 and keys[cur] != 0:
		var o: = 1 - cur
		keys[o] = k
		ps[o] = 0.0
		cur = o
	else:
		keys = [k, 0]
		ps = [0.0, 0.0]
		cur = 0
		x = 0.0
	act = Act.MATE_OUT
	mate = true
	rate = lerpf(0.95, 1.06, _deal(7))
	_acts += 1
	say("leaves the rescue on the take's ending")




func _mate_tick(delta: float) -> void :
	_t += delta
	var here: = man.global_position
	var moved: = 0.0
	if _last_at != Vector3.INF:
		var d: = here - _last_at
		d.y = 0.0
		var back: = man.global_transform.basis.z
		back.y = 0.0
		moved = maxf(d.dot(back.normalized()), 0.0) if back.length_squared() > 1e-06 else 0.0
	_last_at = here
	match act:
		Act.MATE_WALK:
			_mate_ask_t += delta
			if _mate_ask_t > MATE_ASK:

				act = Act.NONE
				say("stops walking backwards")
			else:
				var r: = _row(cur)
				if r != null:



					var wanted: = _mate_want * delta
					if wanted > 0.004 and moved < 0.3 * wanted:
						_mate_blocked_t += delta
					else:
						_mate_blocked_t = 0.0
					var v: = moved / maxf(delta, 0.0001)
					_mate_v = lerpf(_mate_v, v, 1.0 - exp( - delta / MATE_SMOOTH))
					if _mate_blocked_t > BLOCKED_T or _mate_mark_v < 0.0:
						ps[cur] = fposmod(r.advance(ps[cur], _mate_v * delta * rate / _scale()) + delta * rate * _mate_slip
							/ r.length, 1.0)
					else:
						ps[cur] = fposmod(ps[cur] + delta * rate * (_mate_tempo + _mate_slip) / r.length, 1.0)
		Act.MATE_OUT:
			var r: = _row(cur)
			if r == null:
				act = Act.NONE
			else:
				ps[cur] = minf(ps[cur] + delta * rate / r.length, 1.0)
				if ps[cur] >= MATE_OUT_TO:
					act = Act.NONE
					say("into what he does next")

	x = move_toward(x, float(cur), delta / XFADE)
	_fade(delta, act != Act.NONE)
	if act == Act.NONE and w <= 0.0:
		keys = [0, 0]
		ps = [0.0, 0.0]
		x = float(cur)
		mate = false






const ACT_SPLICE: = preload("res://scripts/units/act_splice.gd")




func _splice() -> bool:
	var tree: = man._tree
	if tree == null:
		return false
	var root: = tree.tree_root as AnimationNodeBlendTree
	if root == null:
		return false
	if root.has_node(&"gmix"):
		for i in 2:
			_node[i] = root.get_node(StringName("gact%d" % i))
			_clip[i] = &""
		return _node[0] != null and _node[1] != null

	if not root.has_node(&"dmix"):
		return false
	var first: = DT.row_for("in", side)
	if first == null:
		return false
	for i in 2:
		var a: = AnimationNodeAnimation.new()
		a.animation = StringName("robot/" + String(first.clip))
		var hold: = AnimationNodeTimeScale.new()
		var seek: = AnimationNodeTimeSeek.new()
		seek.explicit_elapse = false
		root.add_node(StringName("gact%d" % i), a)
		root.add_node(StringName("ghold%d" % i), hold)
		root.add_node(StringName("gseek%d" % i), seek)
		root.connect_node(StringName("ghold%d" % i), 0, StringName("gact%d" % i))
		root.connect_node(StringName("gseek%d" % i), 0, StringName("ghold%d" % i))
		_node[i] = a
		_clip[i] = first.clip
	root.add_node(&"gab", AnimationNodeBlend2.new())
	root.connect_node(&"gab", 0, &"gseek0")
	root.connect_node(&"gab", 1, &"gseek1")
	root.add_node(&"gmix", AnimationNodeBlend2.new())
	root.connect_node(&"gmix", 1, &"gab")


	if not ACT_SPLICE.insert(root, &"gmix", ACT_SPLICE.two_slots("g", &"gmix")):
		return false


	tree.set(&"parameters/ghold0/scale", 0.0)
	tree.set(&"parameters/ghold1/scale", 0.0)
	tree.set(&"parameters/gab/blend_amount", 0.0)
	tree.set(&"parameters/gmix/blend_amount", 0.0)
	_w_set = 0.0
	_x_set = 0.0
	return true




func push() -> void :
	var p: = man._pose
	if p == null:
		return
	if log_on and act != Act.NONE:
		if DP.may_make_nodes():
			_pushed_main += 1
		else:
			_pushed_off += 1


	if not p.drag_strap.is_empty() and not (holding() and man.drag_blend > 0.3 and DP.strap_on):
		DP.strap_hide(p)
	if w <= 0.0 and act == Act.NONE:
		if _w_set > 0.0 and _spliced and man._tree != null:
			man._tree.set(&"parameters/gmix/blend_amount", 0.0)
			_w_set = 0.0
		p.drag_take_w = 0.0
		p.drag_take_turn = 0.0
		p.drag_arms = 1.0
		return





	if DP.strap_on and not mate and p.drag_strap.is_empty() and man._skel != null:
		if DP.may_make_nodes():
			p.drag_strap = DP.make_strap(man._skel)
			if log_on:
				print("[drag] %s f%d strap made on the game's thread, after %d pushes on a worker"
					%[str(man.name), Engine.get_physics_frames(), _strap_asked])
		else:
			_strap_asked += 1
	var tree: = man._tree
	if tree == null:
		return

	var root: = tree.tree_root as AnimationNodeBlendTree
	if _spliced and (root == null or not root.has_node(&"gmix")):
		_spliced = false
	if not _spliced:
		_spliced = _splice()
		if not _spliced:
			p.drag_take_w = 0.0
			p.drag_take_turn = 0.0
			return
	for i in 2:
		var r: = DT.row_at(keys[i])
		if r == null:
			continue
		if _clip[i] != r.clip:
			_clip[i] = r.clip
			(_node[i] as AnimationNodeAnimation).animation = StringName("robot/" + String(r.clip))
		tree.set(SEEK[i], clampf(ps[i], 0.0, 1.0) * r.length)
	if x != _x_set:
		_x_set = x
		tree.set(&"parameters/gab/blend_amount", x * x * (3.0 - 2.0 * x))
	if sw != _w_set:
		_w_set = sw
		tree.set(&"parameters/gmix/blend_amount", sw)
	p.drag_take_w = sw
	p.drag_take_turn = turn0 * (1.0 - sw)
	p.drag_arms = 0.0 if mate else 1.0
