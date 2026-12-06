class_name SimClock
extends RefCounted





































static var on: bool = UserArgs.args.has("--chamber")

static var old_pause: bool = UserArgs.args.has("--oldpauseclock")



static var _state: int = 0


static var _held_ms: int = 0
static var _stop_ms: int = -1

static var _hz: int = maxi(int(ProjectSettings.get_setting("physics/common/physics_ticks_per_second", 60)), 1)









static var _acc_us: int = 0



static func tick(delta: float) -> void :
	if on:
		_acc_us += int(round(delta * 1000000.0))



static func ms() -> int:
	if on:
		return int(_acc_us / 1000)
	var st: = _state
	if st >= 0:
		return Time.get_ticks_msec() - st
	return - st - 1



static func s() -> float:
	return float(ms()) * 0.001





static func follow(paused: bool) -> void :
	if on or old_pause:
		return
	if paused:
		if _stop_ms < 0:
			_stop_ms = Time.get_ticks_msec()
			_state = - (_stop_ms - _held_ms) - 1
	elif _stop_ms >= 0:
		_held_ms += Time.get_ticks_msec() - _stop_ms
		_stop_ms = -1
		_state = _held_ms




static func lag_ms() -> int:
	if on:
		return Time.get_ticks_msec() - int(_acc_us / 1000)
	var st: = _state
	if st >= 0:
		return st
	return Time.get_ticks_msec() + st + 1



static func stands() -> bool:
	return _state < 0





static func warm() -> void :
	var _a: int = ms()
	var _b: float = s()
	if not on:
		return
	print("[chamber] the match's own clock: %d physics steps a second of match" % _hz)
	if int(Engine.physics_ticks_per_second) != _hz:
		push_warning("[chamber] the engine's physics rate (%d) is not the project's (%d): the clock runs off true"
			%[int(Engine.physics_ticks_per_second), _hz])
