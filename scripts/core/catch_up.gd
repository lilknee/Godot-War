class_name CatchUp
extends RefCounted























const MOST: = 2
const ENGINE_DEFAULT: = 8

const ENTER_MS: = 50.0
const LEAVE_MS: = 33.3
const ENTER_S: = 3.0
const LEAVE_S: = 5.0
const TAU_S: = 1.0

static var on: bool = not UserArgs.args.has("--oldcatchup")
static var always: bool = UserArgs.args.has("--catchupalways")
static var engaged: = false

static var engaged_s: = 0.0
static var engages: = 0
static var ema_ms: = 16.7
static var _last_us: = 0
static var _slow_s: = 0.0
static var _fast_s: = 0.0

static var _mine: = ENGINE_DEFAULT



static func apply() -> void :
	engaged = on and always
	_mine = MOST if engaged else ENGINE_DEFAULT
	Engine.max_physics_steps_per_frame = _mine



static func frame() -> void :
	if not on or always:
		return
	var now: = Time.get_ticks_usec()
	if _last_us == 0:
		_last_us = now
		return
	var dt: = float(now - _last_us) / 1000.0
	_last_us = now

	if dt > 1000.0:
		return
	ema_ms = lerpf(ema_ms, dt, 1.0 - exp( - dt / (TAU_S * 1000.0)))
	var s: = dt / 1000.0
	if not engaged:
		_slow_s = _slow_s + s if ema_ms > ENTER_MS else 0.0
		if _slow_s >= ENTER_S:
			engaged = true
			engages += 1
			_fast_s = 0.0
			_put(MOST)
	else:
		engaged_s += s
		_fast_s = _fast_s + s if ema_ms < LEAVE_MS else 0.0
		if _fast_s >= LEAVE_S:
			engaged = false
			_slow_s = 0.0
			_put(ENGINE_DEFAULT)


static func _put(n: int) -> void :
	if Engine.max_physics_steps_per_frame != _mine:
		return
	_mine = n
	Engine.max_physics_steps_per_frame = n
