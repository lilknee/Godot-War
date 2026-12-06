class_name DeadDress
extends RefCounted




















static var on: bool = not SpeedSwitch.old("deaddress")





static var sun_far: bool = not SpeedSwitch.old("deadsun")
const SUN_KEY: = &"dd_sun_off"



const MOVE: = 0.15

const PER_FRAME: = 24


static var _px: = -1.0

static var _pass_px: = -1.0
static var _todo: Array = []

static var passes: = 0
static var dressed: = 0



static func view(g) -> void :
	if not on:
		return
	var px: float = g.soldier_px
	if _pass_px < 0.0:
		if _px > 0.0 and absf(px - _px) <= maxf(_px, 1.0) * MOVE:
			return
		_px = px
		if g.retired.is_empty():
			return
		_pass_px = px
		_todo = g.retired.duplicate()
		passes += 1


	var n: = 0
	while n < PER_FRAME and not _todo.is_empty():
		var s = _todo.pop_back()
		if not is_instance_valid(s) or not s.retired or s.is_queued_for_deletion():
			continue
		s._update_range_lod(px)
		sun(s, px)
		dressed += 1
		n += 1
	if _todo.is_empty():
		_pass_px = -1.0

		if absf(px - _px) > maxf(_px, 1.0) * MOVE:
			_px = -1.0




static func sun(s, px: float) -> void :
	var off: bool = sun_far and Soldier.far_out_live and px < Soldier.far_out_px
	if off == bool(s.get_meta(SUN_KEY, false)):
		return
	s.set_meta(SUN_KEY, off)
	var mode: = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if off or not s._casts_shadow\
	else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for m in s._skin:
		if is_instance_valid(m):
			m.cast_shadow = mode


static func reset() -> void :
	_px = -1.0
	_pass_px = -1.0
	_todo = []
