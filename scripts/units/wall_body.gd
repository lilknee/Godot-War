class_name WallBody
extends RefCounted












































const WT: = preload("res://scripts/units/wall_take.gd")

enum Act{NONE, RUN_IN, SETTLE, HOLD, LEAVE}



const FADE_IN: = 0.22
const SETTLE_FADE: = 0.26


const OUT_K: = 15.0






const LEAVE_TEMPO: = 0.5


const RATE: = Vector2(0.9, 1.25)



const RATE_TEMPO: = Vector2(0.9, 1.1)

const HOLD_RATE: = 0.28


const ENTRY_TURN: = 0.7


const ENTRY_REACH: = 0.45

const CLAMP_SOFT: = 0.1

const MOMENTUM_T: = 0.12


const SETTLE_SQUARE: = 0.93
const SETTLE_STILL: = 0.3
const LET_GO_SQUARE: = 0.8
const LET_GO_SPEED: = 0.75


const WANT_GRACE: = 0.35

var body: Soldier = null
var act: = Act.NONE
var clip: FluidTake = null
var ends: WT.Ends = null
var side: = 1.0
var phase: = 0.0
var rate: = 1.0

var w: = 0.0

var on: = 0.0

var draw_off: = Vector3.ZERO




var normal: = Vector3.FORWARD
var right_v: = Vector3.LEFT
var face_at: = Vector3.ZERO
var line_out: = 0.66
var pelvis_out: = 0.26
var end_at: = Vector3.ZERO
var slot: = Vector3.ZERO

var p0: = 0.0
var warp: = Vector3.ZERO
var warp_yaw: = 0.0



var cap_lag: = Vector3.ZERO
var _mom_v: = Vector3.ZERO



var _cap_mom_v: = Vector3.ZERO
var _t: = 0.0
var _fade: = 0.0
var _fade_len: = FADE_IN
var _fade_from: = 0.0
var _wv: = 0.0
var _leave_off: = Vector3.ZERO
var _leave_on: = 0.0
var _leave_w: = 1.0
var _hold_dir: = 1.0
var _since_in: = INF


var _ease_w0: = 0.0
var _ease_t: = 0.0


func _init(b: Soldier) -> void :
	body = b


func active() -> bool:
	return act != Act.NONE


func running_in() -> bool:
	return act == Act.RUN_IN



func holding() -> bool:
	return act == Act.RUN_IN or act == Act.SETTLE or act == Act.HOLD





func drawn_w() -> float:
	return maxf(w, _ease_w0 * (1.0 - smoothstep(0.0, LEAVE_TEMPO, _ease_t)))



static func yaw_of(d: Vector3) -> float:
	return atan2( - d.x, - d.z)





func frame(n: Vector3, at: Vector3, out: float, pelvis: float, corner: float) -> bool:
	var flat: = Vector3(n.x, 0.0, n.z)
	if flat.length_squared() < 1e-06:
		return false
	normal = flat.normalized()
	right_v = normal.cross(Vector3.UP)
	side = 1.0 if corner >= 0.0 else -1.0
	var key: = WT.key_for(side)
	clip = WT.take(key)
	ends = WT.ends(key)
	if clip == null or ends == null:
		return false
	slot = at
	line_out = out
	pelvis_out = clampf(pelvis, 0.1, out)
	face_at = at - normal * out
	end_at = face_at + normal * pelvis_out
	return true




func anchored(p: float) -> Vector3:
	var s: = Soldier.MODEL_SCALE
	return end_at + (normal * ends.fwd_at(p) + right_v * ends.right_at(p)) * s




func entry_for_yaw(yaw: float) -> Array:
	return WT.entry_for(ends, wrapf(yaw - yaw_of(normal), - PI, PI))






func plan_entry(pos: Vector3) -> Dictionary:
	var p: = WT.ENTRY.x
	var at: = anchored(p)
	var off: = INF
	for i in 4:
		var d: = at - pos
		d.y = 0.0
		if d.length() < 0.25:
			break
		var r: = entry_for_yaw(yaw_of(d.normalized()))
		off = r[1]
		if absf(float(r[0]) - p) < 0.004 and i > 0:
			p = r[0]
			at = anchored(p)
			break
		p = r[0]
		at = anchored(p)
	return {"phase": p, "at": at, "off": off}


func _arc_progress(p: float) -> float:
	var a0: = ends.arc_at(p0)
	var a1: = ends.arc_at(ends.on_phase)
	if a1 - a0 < 0.005:
		return clampf((p - p0) / maxf(ends.on_phase - p0, 0.01), 0.0, 1.0)
	return clampf((ends.arc_at(p) - a0) / (a1 - a0), 0.0, 1.0)


func _turn_progress(p: float) -> float:
	var a0: = ends.turn_arc_at(p0)
	var a1: = ends.turn_arc_at(ends.on_phase)
	if a1 - a0 < 0.01:
		return clampf((p - p0) / maxf(ends.on_phase - p0, 0.01), 0.0, 1.0)
	return clampf((ends.turn_arc_at(p) - a0) / (a1 - a0), 0.0, 1.0)




func _momentum() -> Vector3:
	return _mom_v * (MOMENTUM_T * (1.0 - exp( - _t / MOMENTUM_T)))




func pelvis_at(p: float) -> Vector3:
	return anchored(p) + (warp + _momentum()) * (1.0 - _arc_progress(p))




func yaw_at(p: float) -> float:
	return yaw_of(normal) + ends.turn_at(p) + warp_yaw * (1.0 - _turn_progress(p))





func capsule_for(drawn: Vector3) -> Vector3:
	var inside: = line_out - (drawn - face_at).dot(normal)
	var k: = CLAMP_SOFT
	var push: = k * log(1.0 + exp(clampf(inside / k, -30.0, 30.0)))
	return drawn + normal * push




func capsule_at(p: float) -> Vector3:
	var lag: = cap_lag + _cap_mom_v * (MOMENTUM_T * (1.0 - exp( - _t / MOMENTUM_T)))
	return capsule_for(pelvis_at(p)) + lag * (1.0 - _arc_progress(p))



func _take_velocity(p: float) -> Vector3:
	var dp: = 0.012
	var a: = anchored(clampf(p - dp, 0.0, 1.0))
	var b: = anchored(clampf(p + dp, 0.0, 1.0))
	var v: = (b - a) / (2.0 * dp * clip.length / maxf(rate, 0.01))
	v.y = 0.0
	return v


func _begin_fade(len: float) -> void :
	_fade = 0.0
	_fade_len = len
	_fade_from = w
	_wv = 0.0


func _advance_fade(delta: float) -> void :
	_fade += delta
	var u: = clampf(_fade / maxf(_fade_len, 0.01), 0.0, 1.0)
	w = lerpf(_fade_from, 1.0, u * u * (3.0 - 2.0 * u))



func _on_now() -> float:
	var left: = (pelvis_at(phase) - end_at)
	left.y = 0.0
	return w * (1.0 - smoothstep(0.02, 0.3, left.length()))





func begin_run_in(p: float, drawn: Vector3, capsule: Vector3, yaw: float, vel: Vector3, 
		r: = 1.0, cap_vel: = Vector3.INF) -> void :
	_cap_mom_v = Vector3.ZERO if cap_vel == Vector3.INF\
	else Vector3(cap_vel.x - vel.x, 0.0, cap_vel.z - vel.z)
	p0 = p
	phase = p
	var rr: = RATE_TEMPO if BodyTempo.joins_on else RATE
	rate = clampf(r, rr.x, rr.y)
	_t = 0.0
	var a: = anchored(p)
	warp = Vector3(drawn.x - a.x, 0.0, drawn.z - a.z)
	cap_lag = Vector3(capsule.x - drawn.x, 0.0, capsule.z - drawn.z)
	warp_yaw = wrapf(yaw - (yaw_of(normal) + ends.turn_at(p)), - PI, PI)
	var tv: = _take_velocity(p)
	_mom_v = Vector3(vel.x - tv.x, 0.0, vel.z - tv.z)
	act = Act.RUN_IN
	_since_in = INF
	_begin_fade(FADE_IN)
	draw_off = Vector3.ZERO
	on = 0.0




func tick_run_in(delta: float) -> bool:
	_t += delta
	phase = minf(phase + delta * rate / clip.length, 1.0)
	_advance_fade(delta)
	on = _on_now()
	if phase >= ends.on_phase:
		act = Act.HOLD
		_since_in = 0.0
		on = w
		return false
	return true





func begin_settle(capsule: Vector3, drawn: Vector3) -> void :
	var out: = (capsule - face_at).dot(normal)

	end_at = capsule - normal * (out - pelvis_out)
	end_at.y = capsule.y
	var r: = WT.settle_for(ends, out - pelvis_out)
	p0 = r[0]
	phase = p0
	rate = 1.0
	_t = 0.0
	_mom_v = Vector3.ZERO
	var a: = anchored(p0)
	warp = Vector3(drawn.x - a.x, 0.0, drawn.z - a.z)
	warp_yaw = 0.0
	act = Act.SETTLE
	_since_in = INF
	_begin_fade(SETTLE_FADE)



func begin_leave() -> void :
	if act == Act.NONE or act == Act.LEAVE:
		return


	if BodyTempo.joins_on:
		_ease_w0 = drawn_w()
		_ease_t = 0.0
	act = Act.LEAVE
	_leave_off = draw_off
	_leave_on = on
	_leave_w = maxf(w, 0.001)
	_wv = 0.0







func tick(delta: float, want: bool, square: float, speed: float, capsule: Vector3) -> void :

	_ease_t += delta
	match act:
		Act.RUN_IN:
			return
		Act.SETTLE, Act.HOLD:
			_since_in += delta
			var keep: = want or _since_in < WANT_GRACE
			if not keep or square < LET_GO_SQUARE or speed > LET_GO_SPEED:
				begin_leave()
			else:
				_t += delta
				_advance_fade(delta)
				if act == Act.SETTLE:
					phase = minf(phase + delta * rate / clip.length, 1.0)
					on = _on_now()
					if phase >= ends.on_phase:
						act = Act.HOLD
						_since_in = WANT_GRACE
				else:
					_hold(delta)
					on = w
				var drawn: = pelvis_at(phase)
				draw_off = Vector3(drawn.x - capsule.x, 0.0, drawn.z - capsule.z)
				return
	if act == Act.LEAVE:
		_wv += (OUT_K * OUT_K * (0.0 - w) - 2.0 * OUT_K * _wv) * delta
		w = clampf(w + _wv * delta, 0.0, 1.0)
		var k: = w / _leave_w


		var dw: = drawn_w()
		draw_off = _leave_off * (dw / _ease_w0 if _ease_w0 > 0.0 else k)
		on = _leave_on * k
		if dw <= 0.002:
			act = Act.NONE
			w = 0.0
			on = 0.0
			draw_off = Vector3.ZERO
			_ease_w0 = 0.0



func _hold(delta: float) -> void :
	if phase < WT.HOLD.x:
		phase = minf(phase + delta * rate / clip.length, WT.HOLD.y)
		return
	phase += _hold_dir * delta * HOLD_RATE / clip.length
	if phase >= WT.HOLD.y:
		phase = WT.HOLD.y
		_hold_dir = -1.0
	elif phase <= WT.HOLD.x:
		phase = WT.HOLD.x
		_hold_dir = 1.0



func may_settle(want: bool, square: float, speed: float) -> bool:
	return want and (act == Act.NONE or act == Act.LEAVE)\
	and square >= SETTLE_SQUARE and speed < SETTLE_STILL



func drop() -> void :
	begin_leave()
	_wv = - OUT_K * 2.0 * w

	_ease_w0 = 0.0




func cut() -> void :
	act = Act.NONE
	w = 0.0
	on = 0.0
	draw_off = Vector3.ZERO
	_wv = 0.0
	_ease_w0 = 0.0
