class_name ActDeal
extends RefCounted
















































































static var on: bool = not UserArgs.args.has("--noactdeal") and OS.get_environment("DEFILADE_PLAIN").strip_edges() != "1"

static var measure: bool = not UserArgs.args.has("--actdealnofit")

static var dealing: = false




static var split_drain: bool = UserArgs.args.has("--splitdrain")

static var _due: Array = []

static var _calm: = 0

static var dealt: = 0
static var served: = 0
static var owed: = 0

static var ticks: = 0


const CALM_FRAMES: = 20
const NEED_MOST: = 3600
const HELD_GOOD: = 600
static var _need: = CALM_FRAMES
static var _held: = 0

static var cut: = 0
const CUT_TICKS: = 3



static var share16: = 16
static var share_force: int = _arg_int("--dealshare=", 0)

static var moved_us: = 0.0

static var _turn: = 0
static var _turn_pf: = -1

static var _share_wait: = 0
const SHARE_STEP_FRAMES: = 16


const SHARE_IN: = 3.0
const SHARE_OUT: = 1.5
const SHARE_DEAD: = 1.5

static var fit_by_mean: bool = not UserArgs.args.has("--fitbymax")
const HI_IN: = 1.0
const HI_OUT: = 1.15



static var w_us: = PackedFloat64Array([0.0, 0.0])
static var w_n: = PackedInt32Array([0, 0])

static var pair_us: = 0.0
static var pair_hi_us: = 0.0
static var pair_n: = 0


static var minds_us: = 0.0
static var minds_acc_us: = 0
static var _minds_pf: = -1

static var fits: = false
static var needed: = false

static var multi: = 0
static var _last_tick_work: = -1.0


static var _settle: = 0
const SETTLE_FRAMES: = 12
const W_FRAMES: = 16
const PAIR_MIN: = 24

static var fit_in: float = _arg_share("--fitin=", 0.855)
static var fit_out: float = _arg_share("--fitout=", 0.945)
const NEED_IN: = 0.405
const NEED_OUT: = 0.36

const NEED_GAIN_IN: = 1.15
const NEED_GAIN_OUT: = 0.85
const NEED_GAIN_FLOOR_US: = 300.0


static func _arg_int(flag: String, otherwise: int) -> int:
	for a in UserArgs.args:
		if String(a).begins_with(flag):
			return int(String(a).substr(flag.length()))
	return otherwise


static func _arg_share(flag: String, otherwise: float) -> float:
	for a in UserArgs.args:
		if String(a).begins_with(flag):
			return clampf(float(String(a).substr(flag.length())), 0.3, 1.2)
	return otherwise



static func note_frame(ticks: int, work_us: float) -> void :
	if ticks >= 2:

		multi += 1
		_last_tick_work = -1.0
		pair_hi_us = maxf(pair_hi_us, _tick_us())
		return
	var k: = 1 if ticks == 1 else 0
	if k == 0 and _last_tick_work < 0.0:


		return
	w_n[k] = mini(w_n[k] + 1, W_FRAMES)
	w_us[k] += (work_us - w_us[k]) / float(w_n[k])
	if k == 1:
		_last_tick_work = work_us
	else:
		var pair: = _last_tick_work + work_us
		_last_tick_work = -1.0
		pair_n = mini(pair_n + 1, 1 << 20)
		pair_us += (pair - pair_us) / float(mini(pair_n, W_FRAMES))

		pair_hi_us = maxf(pair, pair_hi_us + (pair - pair_hi_us) * 0.02)


static func _tick_us() -> float:
	return 1000000.0 / float(maxi(Engine.physics_ticks_per_second, 1))



static func undealt() -> Vector2:
	var m: = moved_us if dealing else 0.0
	return Vector2(w_us[1] + m, maxf(w_us[0] - m, 0.0))




static func level16() -> float:
	var u: = undealt()
	return clampf((u.x - u.y) / (2.0 * maxf(minds_us, 1.0)), 0.0, 1.0) * 16.0





static func take() -> bool:
	var pf: = Engine.get_physics_frames()
	if pf != _turn_pf:
		_turn_pf = pf
		_turn = (pf * 7) & 15


		_due.clear()
	_turn += 1
	return (_turn & 15) < share16



static func _want() -> bool:
	if not measure:
		return true
	if pair_n < PAIR_MIN:
		return false
	if _settle > 0:
		_settle -= 1
		return fits and needed
	var tick: = _tick_us()
	if fit_by_mean:

		if fits:
			if pair_us > tick * fit_out or pair_hi_us > tick * HI_OUT:
				fits = false
		elif pair_us < tick * fit_in and pair_hi_us < tick * HI_IN:
			fits = true
	elif fits:
		if pair_hi_us > tick * fit_out:
			fits = false
	elif pair_hi_us < tick * fit_in:
		fits = true
	var u: = undealt()
	var level: = level16()
	if needed:
		if u.x < tick * NEED_OUT or level < SHARE_OUT:
			needed = false
	elif u.x > tick * NEED_IN and level >= SHARE_IN:
		needed = true
	return fits and needed



static func _changed() -> void :
	w_n[0] = 0
	w_n[1] = 0
	_settle = SETTLE_FRAMES



static func reset_fit() -> void :
	w_us[0] = 0.0
	w_us[1] = 0.0
	w_n[0] = 0
	w_n[1] = 0
	pair_us = 0.0
	pair_hi_us = 0.0
	pair_n = 0
	minds_us = 0.0
	minds_acc_us = 0
	moved_us = 0.0
	fits = false
	needed = false
	_last_tick_work = -1.0
	_settle = 0
	_share_wait = 0



static func fit_line() -> String:
	var u: = undealt()
	return "fit: a tick's frame %.1f ms undealt, the frame between %.1f, the two %.1f (slow max %.1f) of %.1f | minds %.1f ms, %.1f of it moved | fits %s, needed %s, dealing %s, share %d/16 (level %.1f) | cut %d, frames with two ticks %d" % [
		u.x / 1000.0, u.y / 1000.0, pair_us / 1000.0, pair_hi_us / 1000.0, _tick_us() / 1000.0, minds_us / 1000.0, 
		(moved_us if dealing else 0.0) / 1000.0, str(fits), str(needed), str(dealing), share16, level16(), cut, multi]



static func start_clock(parent: Node) -> void :
	if parent == null or parent.has_node(^"ActDealClock"):
		return
	var c: = Clock.new()
	c.name = "ActDealClock"
	parent.add_child(c)







class Clock extends Node:
	var _first: = 0
	var _ticks: = 0
	var _end: = 0
	var _pre_frame: = -1
	var _main_thread: int = OS.get_main_thread_id()

	var _phase: = 0

	func _ready() -> void :
		process_priority = 1 << 20
		process_mode = Node.PROCESS_MODE_ALWAYS
		get_tree().physics_frame.connect(_on_tick)
		get_tree().process_frame.connect(_on_frame)
		RenderingServer.frame_pre_draw.connect(_on_pre_draw)
		RenderingServer.frame_post_draw.connect(_on_post_draw)

	func _close() -> void :
		if _first > 0 and _end > _first:





			var from: = _first
			var pacer: = FramePacer._live
			if pacer != null and is_instance_valid(pacer) and pacer._woke > _first and pacer._woke < _end:
				from = pacer._woke
			ActDeal.note_frame(_ticks, float(_end - from))
		_first = 0
		_ticks = 0
		_end = 0
		_pre_frame = -1

	func _on_tick() -> void :
		if _phase != 1:
			_close()
			_first = Time.get_ticks_usec()
			_phase = 1
		_ticks += 1

	func _on_frame() -> void :
		if _phase != 1:
			_close()
			_first = Time.get_ticks_usec()
		_phase = 2

	func _process(_delta: float) -> void :
		_end = Time.get_ticks_usec()
		_phase = 3

	func _on_pre_draw() -> void :
		if _phase == 3:
			_end = Time.get_ticks_usec()
			_pre_frame = Engine.get_process_frames()

	func _on_post_draw() -> void :



		if OS.get_thread_caller_id() != _main_thread:
			return
		if _phase == 3 and _pre_frame == Engine.get_process_frames():
			_end = Time.get_ticks_usec()



static func deal(brain: Node) -> void :
	_due.append(brain)
	if not TickCrew.phase or TickCrew.tally(&"ActDeal.dealt"):
		dealt += 1





static func frame(had_tick: bool, ticks_without_idle: int, host: bool) -> void :
	var pf: = Engine.get_physics_frames()
	if pf != _minds_pf:

		if _minds_pf >= 0 and minds_acc_us > 0:
			var per: = float(minds_acc_us) / float(maxi(pf - _minds_pf, 1))
			minds_us += (per - minds_us) / float(W_FRAMES) if minds_us > 0.0 else per
		minds_acc_us = 0
		_minds_pf = pf
	if not on or host:
		dealing = false
		_calm = 0
		_due.clear()
		return
	if had_tick:
		if ticks_without_idle >= CUT_TICKS:


			if dealing and _held < HELD_GOOD:
				_need = mini(_need * 2, NEED_MOST)
				cut += 1
			if dealing:
				_changed()
			dealing = false
			_calm = 0
			_held = 0
			_due.clear()
		return
	_calm += 1
	var want: = _want()
	if dealing:
		_held += 1
		if _held >= HELD_GOOD:
			_need = CALM_FRAMES
		if not want:


			dealing = false
			_changed()
		elif share_force > 0:
			share16 = clampi(share_force, 1, 16)
		elif _share_wait > 0:
			_share_wait -= 1
		elif measure and _settle == 0 and w_n[0] >= W_FRAMES and w_n[1] >= W_FRAMES:

			var level: = level16()
			if absf(level - float(share16)) >= SHARE_DEAD:
				share16 = clampi(share16 + (1 if level > float(share16) else -1), 1, 16)
				_share_wait = SHARE_STEP_FRAMES
	elif want and _calm >= _need:

		if share_force > 0:
			share16 = clampi(share_force, 1, 16)
		elif measure:
			share16 = clampi(roundi(level16()), 1, 16)
		else:
			share16 = 16
		dealing = true
		_held = 0
		moved_us = 0.0
		_share_wait = SHARE_STEP_FRAMES
		_changed()
	if _due.is_empty():
		return
	var t0: = Time.get_ticks_usec()
	for b in _due:
		if is_instance_valid(b) and b.serve_dealt():
			if not TickCrew.phase or TickCrew.tally(&"ActDeal.served"):
				served += 1
	_due.clear()
	var took: = float(Time.get_ticks_usec() - t0)
	moved_us += (took - moved_us) / float(W_FRAMES) if moved_us > 0.0 else took
