class_name CoverBody
extends RefCounted






































const ROOM_STANCE: = preload("res://scripts/ai/room_stance.gd")
const CT: = preload("res://scripts/units/cover_take.gd")

enum Act{NONE, HOLD, UP, AIM, DOWN, RELOAD, SHIFT, LEAVE, FIRE, IN, WALK_IN, WALK, WALK_OUT}
enum Want{NONE, LOW, HIGH}



const FADE_IN: = 0.32
const OUT_K: = 11.0



const XFADE: = 0.16
const SPLICE: = 0.05

const STILL: = 0.35
const STILL_T: = 0.12

const LET_GO_SPEED: = 0.9


const RATE: = Vector2(0.85, 1.3)

const HOLD_RATE: = Vector2(0.92, 1.08)

const SHIFT_AFTER: = Vector2(9.0, 22.0)


const AIM_IN: = Vector2(0.55, 1.0)



const AIM_OUT: = Vector2(0.0, 0.12)

const WANT_HOLD: = 0.25




const UP_RATE: = 1.15
const DOWN_RATE: = 1.0

const FIRE_FROM: = 0.85


const BURST_GAP: = 0.18

const FIRE_XF: = 0.04

const LEFT_RATE: = 5.0

const LEFT_SMOOTH: = 30.0


const SIGHT_RATE: = 6.0

const FACE_SHIFT_MAX: = 0.3


const MAX_TOP: = 1.25











static var walk_on: = not UserArgs.args.has("--nocoverwalk")


const WALK_MIN: = 1.5
const WALK_MAX: = 6.0


const WALK_FACE: = 0.94
const WALK_LINE: = 0.35


const WALK_OFF: = 0.45
const WALK_STALL: = 0.35
const WALK_STALL_T: = 0.4



const WALK_F: = 0.1

const WALK_TURN_RATE: = 1.25




const WALK_LEAD: = 0.05
const WALK_SLOW: = 0.15


const WALK_ARRIVE: = 0.4

const DRAW_RATE: = 0.6
const YAW_RATE: = 1.6


const SET_TURN_UP: = Vector2(0.3, 1.0)
const SET_TURN_DOWN: = Vector2(0.0, 0.7)



const DOWN_TURN_BACK: = 0.55
const XFADE_REVERSE: = 0.26



const WALK_BACK: = 0.04



static var share: = _arg_share()


static func _arg_share() -> float:
	for a in UserArgs.args:
		if str(a).begins_with("--coverset="):
			return clampf(float(str(a).get_slice("=", 1)), 0.0, 1.0)
	return 0.65




static var host_seen: = {}
static var drawn_seen: = {}

static var walks_begun: = 0
static var walks_done: = 0
static var walks_dropped: = 0


static var walk_why: = {}

var body: Soldier = null

var mine: = false
var act: = Act.NONE
var want: = Want.NONE

var side: = 1.0


var slot: = 0
var clip: Array = [null, null]
var phase: = PackedFloat32Array([0.0, 0.0])
var xf: = 1.0
var _xf_len: = XFADE


var w: = 0.0
var aim_w: = 0.0
var rate: = 1.0



var wall_yaw: = 0.0
var turn: = 0.0





var draw: = Vector3.ZERO
var _slot_at: = Vector3.INF
var _slot_n: = Vector3.ZERO

var _slot_edge: = Vector3.INF




var _face_shift: = 0.0





static var high_on: = not UserArgs.args.has("--nocoverhigh")


static var in_on: = not UserArgs.args.has("--nocoverin")




static var trench_on: = not UserArgs.args.has("--nocovertrench")




static var hips_on: = not UserArgs.args.has("--nocoverhips")



static var leave_on: = not UserArgs.args.has("--oldcoverleave")

var _name_hash: = 0
var _dealt: = false
var _seq: = 0
var _want_t: = INF
var _still_t: = 0.0
var _hold_t: = 0.0
var _shift_at: = 15.0
var _wv: = 0.0
var _fade: = 0.0
var _fade_from: = 0.0
var _peek: = false
var _reload: = false


var _reload_owed: = false
var _slot_key: = Vector3i.ZERO





var _walk_to: = Vector3.INF
var _walk_at: = Vector3.INF
var _walk_key: = Vector3i.ZERO
var _walk_dir: = Vector3.ZERO
var _walk_pace: = 0.0
var _walk_f: = 1.0
var _walk_stop: = ""
var _walk_laps: = 0
var _walk_target: = 1.0
var _walk_heard: = INF
var _walk_slow: = 0.0
var _walk_end_t: = INF


var _yaw_drawn: = 0.0
var _draw_low: = Vector3.ZERO


func _init(b: Soldier) -> void :
	body = b






func deal() -> void :


	_name_hash = absi(hash([String(body.name), "cover set"]))
	mine = CT.enabled and CT.ready() and float(_name_hash % 1000) < share * 1000.0
	_dealt = true



func deal_as(on: bool) -> void :
	_name_hash = absi(hash([String(body.name), "cover set"]))
	mine = on and CT.enabled and CT.ready()
	_dealt = true


func _deal(k: int) -> float:
	var h: = absi(hash([_name_hash, _seq, k]))
	return float(h % 10007) / 10006.0


func active() -> bool:
	return act != Act.NONE


func holding() -> bool:
	return act != Act.NONE and act != Act.LEAVE



func up() -> bool:
	return act == Act.AIM





func say(kind: int, peeking: bool, corner: float, at: Vector3, 
		normal: = Vector3.ZERO, edge: = Vector3.INF, brace: = Vector3.INF) -> void :
	if not mine:
		return
	want = kind
	_slot_edge = edge
	_face_shift = _shift_of(kind, at, normal, brace)
	_peek = peeking
	_want_t = 0.0
	var key: = Vector3i(roundi(at.x * 2.0), 0, roundi(at.z * 2.0))


	if _walk_to.x < INF and key == _walk_key:
		_walk_heard = 0.0
		return
	if normal != Vector3.ZERO:
		wall_yaw = atan2(normal.x, normal.z)
		_slot_n = Vector3(normal.x, 0.0, normal.z).normalized()
	_slot_at = at
	if kind == Want.HIGH:
		side = 1.0 if corner >= 0.0 else -1.0
		_slot_key = key
	elif key != _slot_key:
		_slot_key = key


		if act == Act.NONE:
			side = 1.0 if (absi(hash([_name_hash, key])) % 2) == 0 else -1.0




static func _shift_of(kind: int, at: Vector3, normal: Vector3, brace: Vector3) -> float:
	if kind != Want.LOW or brace.x == INF or normal == Vector3.ZERO:
		return 0.0
	var n: = Vector2(normal.x, normal.z).normalized()
	var face: = Vector2(at.x - brace.x, at.z - brace.z).dot(n)
	return clampf(CoverSystem.STANDOFF - face, - FACE_SHIFT_MAX, FACE_SHIFT_MAX)





func can_fire() -> bool:
	if not mine or act == Act.NONE or act == Act.LEAVE:
		return true
	return act == Act.AIM or act == Act.FIRE or (act == Act.UP and phase[slot] >= FIRE_FROM)


func _key(role: String) -> String:
	return CT.key_for(want == Want.HIGH, role, _pack_side())




func _pack_side() -> float:
	return - side if want == Want.HIGH else side


func _high_frame() -> Dictionary:
	return CT.high_frame("r" if _pack_side() >= 0.0 else "l")


func _take(role: String) -> FluidTake:
	return CT.take(_key(role))






func tick(delta: float, speed: float, blocked: bool, reloading: bool) -> void :
	if not mine:
		return
	_want_t += delta
	if _want_t > WANT_HOLD:
		want = Want.NONE
	_walk_heard += delta
	_walk_end_t += delta
	_walk_pace = 0.0
	if _walk_to.x < INF and (_walk_heard > WANT_HOLD or act == Act.NONE or act == Act.LEAVE):

		if act == Act.WALK_IN or act == Act.WALK or act == Act.WALK_OUT:
			if not TickCrew.phase or TickCrew.tally(&"CoverBody.walks_dropped"):
				walks_dropped += 1
		_walk_to = Vector3.INF
	_still_t = _still_t + delta if speed < STILL else 0.0



	var keep: = want != Want.NONE and not blocked\
	and (want == Want.HIGH or speed < LET_GO_SPEED or _walk_to.x < INF)
	if act == Act.NONE:
		if keep and _still_t >= STILL_T and _take("hold") != null:
			var bb: = body.blind_body as BlindBody
			var straight: = bb != null and bb.handing_out()
			_begin_hold(true)






			if reloading:
				_reload = true
				if straight and _take("reload") != null:
					_reload_owed = false
					_begin(Act.RELOAD, "reload", 0.0, 0.0)
				else:
					_reload_owed = true
				return
		_reload = reloading
		return
	if act == Act.LEAVE:
		if keep and _still_t >= STILL_T and _take("hold") != null:

			_begin_hold(false)
		else:
			_tick_leave(delta)
			_reload = reloading
			return
	elif not keep:
		begin_leave()
		_tick_leave(delta)
		_reload = reloading
		return
	_advance_fade(delta)
	_advance_xf(delta)
	if reloading and not _reload:
		_reload_owed = true
	elif not reloading:
		_reload_owed = false





	var settled: = not BodyTempo.joins_on or xf >= 1.0
	match act:
		Act.HOLD:
			_hold_t += delta
			_play_loop(0, delta, rate)
			if not settled:
				pass
			elif _walk_to.x < INF:
				_walk_off(XFADE)
			elif reloading and _reload_owed and _take("reload") != null:
				_reload_owed = false
				_begin(Act.RELOAD, "reload", 0.0, XFADE)
			elif _peek and _take("up") != null:
				_begin(Act.UP, "up", 0.0, XFADE)
				rate = UP_RATE
			elif want != Want.HIGH and _hold_t > _shift_at and _take("shift") != null:
				_begin(Act.SHIFT, "shift", 0.0, XFADE)
		Act.UP:
			if not _peek:


				_begin_matched(Act.DOWN, "down")
			elif _play_once(delta, rate) and settled:
				_begin(Act.AIM, "aim", 0.0, SPLICE)
		Act.AIM:
			_play_loop(0, delta, 1.0)
			if not _peek or _reload_owed:
				_begin(Act.DOWN, "down", 0.0, XFADE)
				rate = DOWN_RATE
			elif settled and _shooting() and _take("fire") != null:
				_begin(Act.FIRE, "fire", 0.0, FIRE_XF)
		Act.FIRE:
			if not _peek or _reload_owed:
				_begin(Act.DOWN, "down", 0.0, XFADE)
				rate = DOWN_RATE
			elif not settled:
				_play_once(delta, 1.0)
			elif _play_once(delta, 1.0):


				if _shooting():
					_begin(Act.FIRE, "fire", 0.0, XFADE)
				else:
					_begin(Act.AIM, "aim", 0.0, XFADE)
			elif not _shooting():
				_begin(Act.AIM, "aim", 0.0, XFADE)
		Act.DOWN:


			if _peek and not reloading and ( not BodyTempo.joins_on
					or phase[slot] >= DOWN_TURN_BACK):
				_begin_matched(Act.UP, "up")
			elif _play_once(delta, rate) and settled:




				if _walk_to.x < INF:
					_walk_off(XFADE)
				else:
					_begin(Act.HOLD, "hold", _deal(3), XFADE)
					rate = lerpf(HOLD_RATE.x, HOLD_RATE.y, _deal(4))
		Act.RELOAD:
			if _play_once(delta, _reload_rate()) and settled:
				_begin(Act.HOLD, "hold", _deal(5), XFADE)
				rate = lerpf(HOLD_RATE.x, HOLD_RATE.y, _deal(4))
		Act.SHIFT:
			if _play_once(delta, rate) and settled:
				side = - side
				if _walk_to.x < INF:
					_walk_off(SPLICE)
				else:
					_begin(Act.HOLD, "hold", 0.0, SPLICE)
					_hold_t = 0.0
					_shift_at = lerpf(SHIFT_AFTER.x, SHIFT_AFTER.y, _deal(6))
		Act.IN:


			if _play_once(delta, 1.0) and settled:
				if _walk_to.x < INF:
					_walk_off(SPLICE)
				else:
					_begin(Act.HOLD, "hold", 0.0, SPLICE)
					rate = lerpf(HOLD_RATE.x, HOLD_RATE.y, _deal(4))
					_hold_t = 0.0
		Act.WALK_IN:

			if _walk_to.x == INF:
				begin_leave()
			elif _walk_step(delta):
				_begin(Act.WALK, "walk", 0.0, 0.0)
				_walk_plan()
		Act.WALK:
			if _walk_to.x == INF:
				begin_leave()
			else:
				_walk_loop(delta)
		Act.WALK_OUT:

			if _walk_step(delta):
				_walk_arrive()
	_reload = reloading
	_update_aim(delta)




func _update_aim(delta: = 0.0) -> void :
	var p: float = phase[slot]
	var up_share: = 0.0
	match act:
		Act.UP:
			up_share = smoothstep(AIM_IN.x, AIM_IN.y, p)
		Act.AIM, Act.FIRE:
			up_share = 1.0
		Act.DOWN:
			up_share = 1.0 - smoothstep(AIM_OUT.x, AIM_OUT.y, p)
	aim_w = up_share * w
	if want == Want.HIGH:

		_high_place()
		return



	var back: = WALK_BACK if act == Act.WALK_IN or act == Act.WALK or act == Act.WALK_OUT else 0.0
	var want_draw: = _slot_n * (_face_shift + back) if _slot_n != Vector3.ZERO else Vector3.ZERO
	_draw_low = _draw_low.move_toward(want_draw, DRAW_RATE * delta)
	_yaw_drawn = rotate_toward(_yaw_drawn, wall_yaw, YAW_RATE * delta)
	draw = _draw_low

	var goal: = wrapf(_yaw_drawn - body.rotation.y, - PI, PI) * (1.0 - up_share)
	if not BodyTempo.joins_on:
		turn = goal
		return









	turn = wrapf(_yaw_drawn - body.rotation.y, - PI, PI) * (1.0 - _yaw_share(p))





func _yaw_share(p: float) -> float:
	match act:
		Act.UP:
			return smoothstep(SET_TURN_UP.x, SET_TURN_UP.y, p)
		Act.AIM, Act.FIRE:
			return 1.0
		Act.DOWN:
			return 1.0 - smoothstep(SET_TURN_DOWN.x, SET_TURN_DOWN.y, p)
	return 0.0




func _shooting() -> bool:
	if body == null or body._pose == null:
		return false
	return (SimClock.ms() - body._pose._shots[0]) * 0.001 < BURST_GAP





func _reload_rate() -> float:
	var c: FluidTake = clip[slot]
	if c == null or body == null or body.cls == null:
		return 1.0
	var left: = body._reload_t if body.reloading else body.cls.reload_time
	return clampf((1.0 - phase[slot]) * c.length / maxf(left, 0.1), RATE.x, RATE.y)


func _begin_hold(fresh: bool) -> void :
	_seq += 1
	var c: = _take("hold")
	if c == null:
		return
	act = Act.HOLD
	TickCrew.keep(host_seen, body.name, true)
	_hold_t = 0.0
	_leave_k = 0
	if fresh or w <= 0.002:

		_yaw_drawn = wall_yaw
		_draw_low = _slot_n * _face_shift if _slot_n != Vector3.ZERO else Vector3.ZERO
	_shift_at = lerpf(SHIFT_AFTER.x, SHIFT_AFTER.y, _deal(6))
	rate = lerpf(HOLD_RATE.x, HOLD_RATE.y, _deal(4))




	var bb: = body.blind_body as BlindBody
	var straight: = fresh and bb != null and bb.handing_out()


	straight = straight or (fresh and body.run_cover != null and body.run_cover.handed_back_recently())
	var way_in: = _take("in") if fresh and in_on and not straight else null
	if way_in != null:

		act = Act.IN
		slot = 0
		clip[0] = way_in
		clip[1] = null
		phase[0] = CT.in_from(way_in)
		xf = 1.0
	elif fresh or w <= 0.002:
		slot = 0
		clip[0] = c
		clip[1] = null
		phase[0] = _deal(3)
		xf = 1.0
	else:
		_swap_in(c, _deal(3), XFADE)
	_begin_fade()
	if straight:
		w = 1.0
		_fade = FADE_IN
		_fade_from = 1.0



func _begin(a: int, role: String, at: float, fade: float) -> void :
	var c: = _take(role)
	if c == null:
		begin_leave()
		return
	act = a
	_swap_in(c, at, fade)
	if a != Act.UP and a != Act.DOWN:
		rate = 1.0



func _begin_matched(a: int, role: String) -> void :
	var c: = _take(role)
	var now: FluidTake = clip[slot]
	if c == null or now == null:
		_begin(a, role, 0.0, XFADE)
		return
	var p: = c.best_phase(now.feature_at(phase[slot]), 0.0, 0.8)
	_begin(a, role, p, XFADE_REVERSE if BodyTempo.joins_on else XFADE)


func _swap_in(c: FluidTake, at: float, fade: float) -> void :
	slot = 1 - slot
	clip[slot] = c
	phase[slot] = at
	xf = 0.0 if fade > 0.0 else 1.0
	_xf_len = maxf(fade, 0.001)


func _advance_xf(delta: float) -> void :
	if xf < 1.0:
		xf = minf(1.0, xf + delta / _xf_len)



func _play_loop(_i: int, delta: float, r: float) -> void :
	var c: FluidTake = clip[slot]
	if c == null:
		return
	phase[slot] = fposmod(phase[slot] + delta * r / maxf(c.length, 0.05), 1.0)



func _play_once(delta: float, r: float) -> bool:
	var c: FluidTake = clip[slot]
	if c == null:
		return true
	phase[slot] = minf(1.0, phase[slot] + delta * r / maxf(c.length, 0.05))
	return phase[slot] >= 1.0


func _begin_fade() -> void :
	_fade = 0.0
	_fade_from = w
	_wv = 0.0


func _advance_fade(delta: float) -> void :
	_fade += delta
	var u: = clampf(_fade / FADE_IN, 0.0, 1.0)
	w = lerpf(_fade_from, 1.0, u * u * (3.0 - 2.0 * u))




func begin_leave() -> void :
	if act == Act.NONE or act == Act.LEAVE:
		return
	act = Act.LEAVE
	_wv = 0.0
	aim_w = 0.0
	_leave_rot = body.rotation.y
	_leave_t = 0.0
	_leave_w0 = w
	_leave_k = 0
	if not leave_on:
		return




	var q: = hips_drawn()
	if q.is_normalized() and body._skel != null:
		var hb: = body._skel.find_bone("Hips")
		if hb >= 0:
			var d: = body._skel.get_bone_rest(hb).basis.get_rotation_quaternion().inverse() * q
			if d.w < 0.0:
				d = - d
			var own: = FluidTake.twist_y(Basis(d))





			var rem: = 0.0
			if BodyTempo.turn_on:
				var f: = body.desired_facing
				if f.x * f.x + f.z * f.z > 1e-06:
					rem = wrapf(atan2( - f.x, - f.z) - body.rotation.y, - PI, PI)
			var best: = turn
			for k in [-1, 1]:
				var c: float = turn + TAU * float(k)
				if absf(rem - c - own) < absf(rem - best - own):
					best = c
					_leave_k = k
			turn = best




var _leave_rot: = 0.0
var _leave_t: = 0.0
var _leave_w0: = 1.0


var _leave_k: = 0


const LEAVE_T: = 0.42


func _tick_leave(delta: float) -> void :
	if leave_on:



		_leave_t += delta
		var x: = clampf(_leave_t / LEAVE_T, 0.0, 1.0)
		w = _leave_w0 * (1.0 - x * x * x * (x * (6.0 * x - 15.0) + 10.0))
	else:
		_wv += (OUT_K * OUT_K * (0.0 - w) - 2.0 * OUT_K * _wv) * delta
		w = clampf(w + _wv * delta, 0.0, 1.0)
	aim_w = 0.0





	if leave_on:
		turn -= wrapf(body.rotation.y - _leave_rot, - PI, PI)
	_leave_rot = body.rotation.y
	if w <= 0.002:
		cut()



func cut() -> void :
	act = Act.NONE
	w = 0.0
	aim_w = 0.0
	_wv = 0.0
	clip = [null, null]
	xf = 1.0
	_leave_k = 0





func slot1_share() -> float:
	if clip[1] == null:
		return 0.0
	if clip[0] == null:
		return 1.0




	return xf if slot == 1 else 1.0 - xf






func walking() -> bool:
	return mine and _walk_to.x < INF and act != Act.NONE and act != Act.LEAVE




func walk_pace() -> float:
	return _walk_pace






func act_moving() -> bool:
	if not walking():
		return false
	var s: = body
	s.set_stance(1.0)
	s.cap_pace(_walk_pace)
	if (act == Act.WALK_IN or act == Act.WALK or act == Act.WALK_OUT) and s.is_moving():
		s.face_travel()
	s.stop_aiming()
	return true




func walked_to(cp) -> bool:
	if not mine or cp == null or act != Act.HOLD or _walk_end_t > 1.5:
		return false
	if Vector3i(roundi(cp.position.x * 2.0), 0, roundi(cp.position.z * 2.0)) != _slot_key:
		return false
	var me: = body.global_position
	return Vector2(me.x - cp.position.x, me.z - cp.position.z).length() <= WALK_ARRIVE + 0.1






func _hear_walk(brain, cp) -> void :
	if not walk_on or act == Act.NONE or act == Act.LEAVE:
		return
	var key: = Vector3i(roundi(cp.position.x * 2.0), 0, roundi(cp.position.z * 2.0))
	var flat: = Vector3(cp.position.x, 0.0, cp.position.z)
	if _walk_to.x == INF:
		if key == _slot_key and act == Act.HOLD and _walk_end_t < 1.5:

			say(Want.LOW, false, 1.0, cp.position, cp.normal, Vector3.INF, cp.brace_at)
			return
		if not _walk_from_ok(brain, cp, flat):
			return
		_walk_to = flat
		_walk_at = cp.position
		_walk_key = key
		_walk_f = 1.0
		_walk_stop = ""
		_walk_laps = 0
		_walk_slow = 0.0


		_walk_target = RATE.x if cp.kind == CoverPoint.Kind.TRENCH or brain.in_trench() else 1.0
		if not TickCrew.phase or TickCrew.tally(&"CoverBody.walks_begun"):
			walks_begun += 1

		body.cancel_cover_entry()
	elif key != _walk_key and act != Act.WALK_OUT:


		var me: = Vector3(body.global_position.x, 0.0, body.global_position.z)
		var off: = flat - _walk_to
		if (off - _walk_dir * off.dot(_walk_dir)).length() > WALK_LINE\
		or (flat - me).dot(_walk_dir) < WALK_MIN or kind_for(brain, cp) != Want.LOW:
			return
		_walk_to = flat
		_walk_at = cp.position
		_walk_key = key
		if act == Act.WALK:
			_walk_plan()
	want = Want.LOW
	_want_t = 0.0
	_walk_heard = 0.0
	_peek = false
	if act != Act.WALK_OUT:
		_face_shift = _shift_of(Want.LOW, cp.position, cp.normal, cp.brace_at)
		if cp.normal != Vector3.ZERO:
			wall_yaw = atan2(cp.normal.x, cp.normal.z)





func _walk_from_ok(brain, cp, flat: Vector3) -> bool:
	var why: = _walk_why_not(brain, cp, flat)
	if why != "":

		if _why_key != cp:
			_why_key = cp
			TickCrew.count(walk_why, why)
		return false
	return true


var _why_key = null


func _walk_why_not(brain, cp, flat: Vector3) -> String:
	if want != Want.LOW or _slot_n == Vector3.ZERO:
		return "not at a low wall"
	if not CT.walk_ready(false):
		return "no walks"
	if not (act == Act.HOLD or act == Act.UP or act == Act.AIM or act == Act.FIRE or act == Act.DOWN\
	or act == Act.IN):
		return "busy (act %d)" % act
	if kind_for(brain, cp) != Want.LOW:
		return "to no low wall"
	var n: = Vector3(cp.normal.x, 0.0, cp.normal.z).normalized()
	if n.dot(_slot_n) < WALK_FACE:
		return "another face"
	var from: = Vector3(_slot_at.x, 0.0, _slot_at.z)
	var off: = flat - from
	if absf(off.dot(_slot_n)) > WALK_LINE:
		return "off the line"
	var along: = off - _slot_n * off.dot(_slot_n)
	var d: = along.length()
	var me: = Vector3(body.global_position.x, 0.0, body.global_position.z)
	if d < WALK_MIN:
		return "nearer than %.1f m" % WALK_MIN
	if d > WALK_MAX:
		return "further than %.0f m" % WALK_MAX
	if me.distance_to(from) > 0.6:
		return "off his slot"
	_walk_dir = along / d
	return ""




func _walk_side() -> float:
	var a: = CT.walk_axis(false, 1.0)
	var w: = Basis(Vector3.UP, _yaw_drawn) * Vector3( - a.x, 0.0, - a.y)
	return 1.0 if w.dot(_walk_dir) >= 0.0 else -1.0




func _walk_off(fade: float) -> void :
	if _walk_side() != side and _take("shift") != null:
		_begin(Act.SHIFT, "shift", 0.0, fade)
		rate = WALK_TURN_RATE
		return
	_begin(Act.WALK_IN, "walk_start", 0.0, fade)





func _walk_step(delta: float) -> bool:
	var c: FluidTake = clip[slot]
	if c == null:
		return true
	var p: float = phase[slot]
	var own: = CT.along_speed(c, p)
	var r: = _walk_target
	if own > WALK_SLOW:
		r = clampf(_along_v() / own, RATE.x, RATE.y)
	phase[slot] = minf(1.0, p + delta * r / maxf(c.length, 0.05))
	var ahead: = minf(1.0, phase[slot] + WALK_LEAD * _walk_target / maxf(c.length, 0.05))
	_walk_pace = CT.along_speed(c, ahead) * _walk_target
	return phase[slot] >= 1.0






func _walk_loop(delta: float) -> void :
	var c: FluidTake = clip[slot]
	if c == null:
		begin_leave()
		return
	var stride: = CT.along_at(c, 1.0)
	var mean: = stride / maxf(c.length, 0.05)
	var v: = _along_v()
	var r: = clampf(v / maxf(_walk_f * mean, 0.1), RATE.x, RATE.y)
	var p0: float = phase[slot]
	var p1: = p0 + delta * r / maxf(c.length, 0.05)
	phase[slot] = fposmod(p1, 1.0)
	_walk_pace = _walk_f * mean * _walk_target
	_walk_slow = _walk_slow + delta if v < mean * _walk_target * WALK_STALL else 0.0
	if _walk_slow > WALK_STALL_T or _off_line() > WALK_OFF:
		if not TickCrew.phase or TickCrew.tally(&"CoverBody.walks_dropped"):
			walks_dropped += 1
		_walk_to = Vector3.INF
		begin_leave()
		return
	var st: = _take(_walk_stop) if _walk_stop != "" else null
	if st == null:
		return
	var pe: = CT.stop_from(st)
	if _crossed(p0, p1, pe):
		if _walk_laps > 0:
			_walk_laps -= 1
		else:


			_begin(Act.WALK_OUT, _walk_stop, 0.0, 0.0)
			phase[slot] = clampf(fposmod(p1 - pe, 1.0) * c.length / maxf(st.length, 0.05), 0.0, 0.2)
			_walk_pace = CT.along_speed(st, phase[slot]) * _walk_target
			return

	var d: = _loop_to(c, phase[slot], pe) + float(_walk_laps) * stride
	if d > 0.1:
		_walk_f = clampf((_walk_left() - CT.along_at(st, 1.0)) / d, 1.0 - WALK_F, 1.0 + WALK_F)






func _walk_plan() -> void :
	var c: FluidTake = clip[slot]
	if c == null or act != Act.WALK:
		return
	var stride: = CT.along_at(c, 1.0)
	var left: = _walk_left()
	var best: = INF
	for role in ["walk_stop", "walk_stop2"]:
		var st: = _take(role)
		var pe: = CT.stop_from(st)
		if st == null or pe < 0.0:
			continue

		var first: = _loop_to(c, phase[slot], pe)
		if fposmod(pe - phase[slot], 1.0) < 0.0001:
			first = stride
		for n in 4:
			var d: = first + float(n) * stride
			var f: = clampf((left - CT.along_at(st, 1.0)) / d, 1.0 - WALK_F, 1.0 + WALK_F)
			var off: = absf(left - CT.along_at(st, 1.0) - f * d)
			var cost: = absf(f - 1.0) + off * 0.5 + (1.0 if off > WALK_ARRIVE else 0.0)
			if cost < best:
				best = cost
				_walk_stop = role
				_walk_laps = n
				_walk_f = f




func _walk_arrive() -> void :
	if _walk_to.x < INF:
		_slot_at = _walk_at
		_slot_key = _walk_key
		if not TickCrew.phase or TickCrew.tally(&"CoverBody.walks_done"):
			walks_done += 1
	_walk_to = Vector3.INF
	_walk_pace = 0.0
	_walk_end_t = 0.0
	_walk_f = 1.0
	_begin(Act.HOLD, "hold", 0.0, SPLICE)
	rate = lerpf(HOLD_RATE.x, HOLD_RATE.y, _deal(4))
	_hold_t = 0.0
	_shift_at = lerpf(SHIFT_AFTER.x, SHIFT_AFTER.y, _deal(6))
	body.halt()



func _along_v() -> float:
	var v: = body._planar_velocity
	return Vector3(v.x, 0.0, v.z).dot(_walk_dir)



func _walk_left() -> float:
	var me: = body.global_position
	return (_walk_to - Vector3(me.x, 0.0, me.z)).dot(_walk_dir)



func _off_line() -> float:
	var me: = body.global_position
	var off: = Vector3(me.x, 0.0, me.z) - _walk_to
	return (off - _walk_dir * off.dot(_walk_dir)).length()




static func _loop_to(c: FluidTake, p: float, pe: float) -> float:
	var a: = CT.along_at(c, p)
	if pe >= p:
		return CT.along_at(c, pe) - a
	return CT.along_at(c, 1.0) - a + CT.along_at(c, pe)



static func _crossed(p0: float, p1: float, pe: float) -> bool:
	return (p0 < pe and pe <= p1) or (p0 < pe + 1.0 and pe + 1.0 <= p1)




const KSEEK: Array[StringName] = [&"parameters/kseek0/seek_request", 
	&"parameters/kseek1/seek_request"]






func hear(brain) -> void :
	if not _dealt:
		deal()
	if not mine:
		return
	var cp = brain.cp
	if cp == null:
		return



	if ROOM_STANCE.holds_off(brain):
		if act != Act.NONE and act != Act.LEAVE:
			begin_leave()
		return


	if preload("res://scripts/ai/cqb_home.gd").peek_now(brain):
		if act != Act.NONE and act != Act.LEAVE:
			begin_leave()
		return
	var st: int = brain.state

	if st == SoldierBrain.State.MOVE_TO_COVER:
		_hear_walk(brain, cp)
		return
	var peeking: bool = st == SoldierBrain.State.PEEK
	if st != SoldierBrain.State.IN_COVER and not peeking:
		return
	var k: = kind_for(brain, cp)
	if k == Want.NONE:
		return



	var fs = brain.fight_slot()

	say(k, peeking, brain._corner_side() if k == Want.HIGH else 1.0, fs.position, fs.normal, 
		_edge_of(cp), brain.fight_crest())





static func _edge_of(cp) -> Vector3:
	if cp.kind != CoverPoint.Kind.HIGH:
		return Vector3.INF
	if cp.mass_edge.x < INF:
		return Vector3(cp.mass_edge.x, 0.0, cp.mass_edge.z)
	var n: = Vector3(cp.normal.x, 0.0, cp.normal.z).normalized()
	var e: Vector3 = cp.position - n * CoverSystem.STANDOFF + cp.lean_axis * CoverSystem.END_INSET
	return Vector3(e.x, 0.0, e.z)





static func kind_for(brain, cp) -> int:
	if cp.carrier != null or cp.upper or cp.window or cp.is_tree()\
	or brain.body.below or brain.trench_fight():
		return Want.NONE

	if preload("res://scripts/units/lip_take.gd").enabled and preload("res://scripts/units/lip_take.gd").ready()\
	and preload("res://scripts/units/lip_body.gd").fits(brain, cp):
		return Want.NONE

	if preload("res://scripts/units/crouch_body.gd").takes_slot(brain, cp):
		return Want.NONE


	var lip: bool = (cp.kind == CoverPoint.Kind.LOW and (trench_on or not brain._is_dug(cp)))\
	or (trench_on and cp.kind == CoverPoint.Kind.TRENCH)



	var fs = brain.fight_slot()
	var crest: Vector3 = brain.fight_crest()
	if lip and crest.y < INF and crest.y - fs.position.y <= MAX_TOP:
		return Want.LOW


	if high_on and cp.kind == CoverPoint.Kind.HIGH and not cp.low and not brain._is_dug(cp)\
	and cp.lean_axis.length_squared() > 0.01 and CT.high_ready():
		return Want.HIGH
	return Want.NONE





func takes_high(brain, cp) -> bool:
	if not _dealt:
		deal()
	return mine and cp != null and kind_for(brain, cp) == Want.HIGH







func peek_at(fallback: Vector3) -> Vector3:
	if not mine or want != Want.HIGH or act == Act.NONE or act == Act.LEAVE:
		return fallback
	var hf: = _high_frame()
	if not hf.has("corner") or _slot_edge == Vector3.INF or _slot_n == Vector3.ZERO:
		return fallback
	var yaw: = _wall_yaw()
	var at: = _frame_origin(hf, yaw) + _c_world(hf.get("aim_head", hf["aim"]), yaw)
	at.y = fallback.y
	return at




static func _c_world(v: Vector2, yaw: float) -> Vector3:
	return Basis(Vector3.UP, yaw) * Vector3( - v.x, 0.0, - v.y) * Soldier.MODEL_SCALE



func _wall_yaw() -> float:
	return atan2(_slot_n.x, _slot_n.z)



func _frame_origin(hf: Dictionary, yaw: float) -> Vector3:
	var o: = _slot_edge - _c_world(hf["corner"], yaw)
	o.y = body.global_position.y
	return o



const HIGH_LEAVE: = 1.3
static var high_leave_on: = not UserArgs.args.has("--oldhighkeep")
static var stats_high_left: = 0





func _high_place() -> void :
	draw = Vector3.ZERO
	if want != Want.HIGH or _slot_edge == Vector3.INF or _slot_n == Vector3.ZERO:
		return
	var hf: = _high_frame()
	if not hf.has("corner"):
		return
	var yaw: = _wall_yaw()
	var was: = draw
	turn = wrapf(yaw - body.rotation.y, - PI, PI)
	draw = _frame_origin(hf, yaw) - body.global_position
	draw.y = 0.0





	if high_leave_on and act != Act.LEAVE and draw.length() > HIGH_LEAVE:
		draw = was if was.length() <= HIGH_LEAVE else draw.normalized() * HIGH_LEAVE
		stats_high_left += 1
		begin_leave()



func _blocked() -> bool:
	var s: = body


	var bb: = s.blind_body as BlindBody
	if bb != null and bb.active() and not bb.handing_out():
		return true
	return s.dead or s.downed or s.blind_fire or s.mounting_weapon or s.in_melee\
	or s.throwing or s.firing_rpg or s.digging or s.aiding or s.carrier != null\
	or s.cover_entry_active() or s.traversing_trench() or s.traversing_ladder()\
	or (s.prone != null and s.prone.active()) or s.surrendered\
	or (s.wall_body != null and s.wall_body.active()) or s.rope_act != 0\
	or s.vault_state != Soldier.Vault.NONE or s.dive_clip != null\
	or s.blast_state != Soldier.Blast.NONE or s.revive_due or s.drown_t >= 0.0\
	or s.crate_drill or s.mortar_loading or s.mortar_kneel or s.seated\
	or s.drag_target != null or s.heal_target != null or s.on_gun != null\
	or s.jam_state != 0



func advance(delta: float) -> void :
	if not mine:
		return
	var v: = body._planar_velocity
	tick(delta, Vector2(v.x, v.z).length(), _blocked(), body.reloading)
	var s: = body
	var on: = act != Act.NONE
	s.ktake_k0 = CT.clip_index(clip[0]) if on else 0
	s.ktake_p0 = phase[0]
	s.ktake_k1 = CT.clip_index(clip[1]) if on else 0
	s.ktake_p1 = phase[1]
	s.ktake_x = slot1_share()
	s.ktake_w = w if on else 0.0
	s.ktake_aim = aim_w if on else 0.0
	s.ktake_yaw = turn - TAU * float(_leave_k) if on else 0.0
	s.ktake_wrap = _leave_k if on else 0
	s.ktake_draw = draw if on else Vector3.ZERO







static var aid_hides_set_on: = not UserArgs.args.has("--oldaidset")

var _kmix_set: = -1.0


func push(_delta: float) -> void :
	var s: = body
	if not s._ktake_ok or s._pose == null:
		return
	var c0: = CT.clip_at(s.ktake_k0)
	var c1: = CT.clip_at(s.ktake_k1)
	var kw: = s.ktake_w if (c0 != null or c1 != null) else 0.0


	var bb: = s.blind_body as BlindBody

	if bb != null:
		bb.settle()
	if bb != null and bb.hides_set():
		kw = 0.0



	var ab = s.aid_body
	if aid_hides_set_on and ab != null and bool(ab.owns) and float(ab.w) > 0.0:
		kw = 0.0

	if not Soldier.push_dedupe or kw != _kmix_set:
		_kmix_set = kw
		s._tree.set(&"parameters/kmix/blend_amount", kw)
	var pose: = s._pose
	pose.cover_take_w = kw
	if kw <= 0.0:
		pose.cover_take_aim = 0.0
		pose.cover_take_left = 1.0
		pose.cover_take_yaw = 0.0
		pose.cover_take_draw = Vector3.ZERO
		pose.cover_take_fire = 0.0
		pose.cover_take_rifle_ok = false
		pose._k_aim_ok = false
		pose.cover_take_left_at = Vector3.ZERO

		pose._k_sock_ok = false
		pose._k_sight_ok = false
		pose._k_sight_live = true
		pose._k_sight_w = 0.0
		return
	_set_slot(0, c0, s.ktake_p0)
	_set_slot(1, c1, s.ktake_p1)
	var x: = s.ktake_x
	if c0 == null:
		x = 1.0
	elif c1 == null:
		x = 0.0
	s._tree.set(&"parameters/kab/blend_amount", x)







	pose.cover_take_hips_ok = kw > 0.98 and hips_on
	pose.cover_take_cb = self
	pose.cover_take_aim = s.ktake_aim
	pose.cover_take_yaw = s.ktake_yaw + TAU * float(s.ktake_wrap)
	pose.cover_take_draw = s.ktake_draw
	pose.cover_take_fire = (x if c1 != null and c1.key.contains("_fire_") else 0.0)\
	+ (1.0 - x if c0 != null and c0.key.contains("_fire_") else 0.0)
	if s.net_puppet and kw > 0.5 and not drawn_seen.has(s.name):
		TickCrew.keep(drawn_seen, s.name, true)
	var l0: = CT.left_on(c0, s.ktake_p0) if c0 != null else 1.0
	var l1: = CT.left_on(c1, s.ktake_p1) if c1 != null else 1.0







	var r0: = CT.has_rifle(c0)
	var r1: = CT.has_rifle(c1)
	pose.cover_take_rifle_ok = (r0 or r1) and (c0 == null or r0) and (c1 == null or r1)
	if pose.cover_take_rifle_ok:
		var m0: = CT.rifle_at(c0, s.ktake_p0) if r0 else Transform3D.IDENTITY
		var m1: = CT.rifle_at(c1, s.ktake_p1) if r1 else Transform3D.IDENTITY
		pose.cover_take_rifle = m1 if c0 == null else (m0 if c1 == null else m0.interpolate_with(m1, x))
		var h0: = CT.left_hand_at(c0, s.ktake_p0) if r0 else Vector3.ZERO
		var h1: = CT.left_hand_at(c1, s.ktake_p1) if r1 else Vector3.ZERO
		var h: = h1 if c0 == null else (h0 if c1 == null else h0.lerp(h1, x))



		pose.cover_take_left_at = h if pose.cover_take_left_at == Vector3.ZERO\
		else pose.cover_take_left_at.lerp(h, 1.0 - exp( - _delta * LEFT_SMOOTH))
		l0 = CT.left_src(c0, s.ktake_p0) if r0 else 1.0
		l1 = CT.left_src(c1, s.ktake_p1) if r1 else 1.0
	pose.cover_take_left_raw = lerpf(l0, l1, x)
	pose.cover_take_left = move_toward(pose.cover_take_left, pose.cover_take_left_raw, 
		LEFT_RATE * _delta)
	pose._k_sight_w = move_toward(pose._k_sight_w, 1.0 if pose._k_sight_ok else 0.0, 
		SIGHT_RATE * _delta)
	if s.ktake_aim > 0.0:
		pose.aim_target = s.aim_point




static var _hips_clip: = {}
static var _hips_track: = {}
var _seek_t: = PackedFloat32Array([0.0, 0.0])
var _hd_seen: Array[StringName] = [&"", &""]
const KPOS: Array[StringName] = [&"parameters/kact0/current_position", 
	&"parameters/kact1/current_position"]






func hips_drawn() -> Quaternion:
	var s: = body
	var none: = Quaternion(0.0, 0.0, 0.0, 0.0)
	if s._tree == null or not s._ktake_ok:
		return none
	var q: Array[Quaternion] = [none, none]
	for i in 2:
		var nm: StringName = s._kact_clip[i]
		if nm == &"":
			continue
		var a: Animation = _hips_clip.get(nm, null)
		var tr: = -1
		if a == null:
			a = s._tree.get_animation(StringName("robot/" + String(nm)))
			if a == null:
				continue
			tr = a.find_track(NodePath("%GeneralSkeleton:Hips"), Animation.TYPE_ROTATION_3D)


			TickCrew.keep(_hips_track, nm, tr)
			TickCrew.keep(_hips_clip, nm, a)
		else:
			tr = int(_hips_track.get(nm, -1))
		if tr < 0:
			continue


		var t: = float(s._tree.get(KPOS[i]))
		if _hd_seen[i] != nm:
			t = _seek_t[i]
			_hd_seen[i] = nm
		q[i] = a.rotation_track_interpolate(tr, t).normalized()
	var x: = clampf(float(s._tree.get(&"parameters/kab/blend_amount")), 0.0, 1.0)
	if q[0].is_normalized() and q[1].is_normalized():
		return q[0].slerp(q[1], x)
	if q[0].is_normalized() and x < 0.5:
		return q[0]
	if q[1].is_normalized() and x >= 0.5:
		return q[1]
	return none


func _set_slot(i: int, c: FluidTake, p: float) -> void :
	var s: = body
	if c == null or s._kact_node[i] == null:
		return
	if s._kact_clip[i] != c.baked:
		s._kact_clip[i] = c.baked
		(s._kact_node[i] as AnimationNodeAnimation).animation = StringName("robot/" + String(c.baked))
	_seek_t[i] = c.time_at(p)
	s._tree.set(KSEEK[i], _seek_t[i])
