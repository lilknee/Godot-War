class_name ViewTurn
extends RefCounted






































const TIME: = 0.135


const V0_MAX: = 4.0
const V0_MIN: = -3.0



const EXPORTS: = true


static var enabled: = not UserArgs.args.has("--noturnease")\
and (EXPORTS or not (OS.has_feature("template") or OS.has_feature("tester")))


var live: = false


var shown: = 0.0

var rate: = 0.0

var _from: = 0.0
var _to: = 0.0
var _t: = 0.0
var _time: = TIME
var _v0: = 0.0




func begin(was: float, by: float) -> void :
	if not enabled:
		return
	var at: = shown if live else was
	var going: = rate if live else 0.0
	_to = (_to if live else was) + by
	_from = at
	var span: = _to - _from
	if absf(span) < 0.5:
		stop()
		return
	_time = TIME * sqrt(clampf(absf(span) / 90.0, 0.25, 4.0))
	_v0 = clampf(going * _time / span, V0_MIN, V0_MAX)
	_t = 0.0
	shown = _from
	rate = going
	live = true



func step(delta: float) -> void :
	if not live:
		return
	_t += maxf(delta, 0.0)
	var s: = clampf(_t / _time, 0.0, 1.0)
	var span: = _to - _from
	shown = _from + span * _curve(s)
	rate = span * _slope(s) / _time
	if s >= 1.0:
		stop()





func yaw_for(goal: float) -> float:
	if live and absf(angle_difference(deg_to_rad(_to), deg_to_rad(goal))) < 0.0001:
		return wrapf(shown, 0.0, 360.0)
	if live:
		stop()
	return goal



func stop() -> void :
	live = false
	shown = _to
	rate = 0.0





func _curve(s: float) -> float:
	var v: = _v0
	return s * (v + s * ((6.0 - 3.0 * v) + s * ((3.0 * v - 8.0) + s * (3.0 - v))))


func _slope(s: float) -> float:
	var v: = _v0
	return v + s * (2.0 * (6.0 - 3.0 * v) + s * (3.0 * (3.0 * v - 8.0) + s * 4.0 * (3.0 - v)))
