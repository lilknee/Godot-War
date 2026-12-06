class_name NetCopyClock
extends RefCounted
















static var on: bool = not UserArgs.args.has("--oldcopyclock")

static var rate: = 1.0

const MOST: = 4.0

const TAU_S: = 0.5

const SLACK: = 0.03

static var test_puppet: = false
static var _last_phys: = -1
static var _last_us: = 0
static var _last_tps: = 0
static var _wall: = 0.0
static var _phys: = 0.0



static func frame() -> void :
	if not on or not (test_puppet or Net.puppet()):
		rate = 1.0
		_last_phys = -1
		return
	var now: = Time.get_ticks_usec()
	var pf: = Engine.get_physics_frames()
	var tps: = Engine.physics_ticks_per_second


	if _last_phys < 0 or now - _last_us > 1000000 or tps != _last_tps:
		_last_phys = pf
		_last_us = now
		_last_tps = tps
		_wall = 0.0
		_phys = 0.0
		rate = 1.0
		return
	var wall: = float(now - _last_us) * 1e-06
	var phys: = float(pf - _last_phys) / float(maxi(Engine.physics_ticks_per_second, 1))
	_last_phys = pf
	_last_us = now
	var keep: = exp( - wall / TAU_S)
	_wall = _wall * keep + wall
	_phys = _phys * keep + phys
	if _phys <= 1e-06:
		return
	rate = clampf(1.0 + maxf(_wall / _phys - 1.0 - SLACK, 0.0), 1.0, MOST)



static func step(delta: float) -> float:
	return delta * rate
