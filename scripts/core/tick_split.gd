class_name TickSplit
extends RefCounted




















static var sum_cb_us: = 0
static var sum_eng_us: = 0
static var sum_ticks: = 0
static var sum_frames: = 0
static var _start_us: = 0
static var _end_us: = 0
static var _frame_id: = -1



static func tick_begin(now: int) -> void :
	if _end_us > 0:

		sum_eng_us += now - _end_us
		_end_us = 0
	_start_us = now



static func tick_end(now: int) -> void :
	if _start_us <= 0:
		return
	sum_cb_us += now - _start_us
	sum_ticks += 1
	_start_us = 0
	_end_us = now



static func frame(now: int) -> void :
	var id: = Engine.get_process_frames()
	if id == _frame_id:
		return
	_frame_id = id
	if _end_us > 0:
		sum_eng_us += now - _end_us
		_end_us = 0
	sum_frames += 1



static func take() -> Dictionary:
	var out: = {"ticks": sum_ticks, "frames": sum_frames}
	if sum_ticks > 0:
		out["tcb_ms"] = snappedf(float(sum_cb_us) * 0.001 / float(sum_ticks), 0.01)
		out["teng_ms"] = snappedf(float(sum_eng_us) * 0.001 / float(sum_ticks), 0.01)
	sum_cb_us = 0
	sum_eng_us = 0
	sum_ticks = 0
	sum_frames = 0
	return out
