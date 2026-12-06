class_name ColdCode
extends RefCounted

























const FARM_PLAN: = &"farm plan"

static var _lock: = Mutex.new()

static var _lanes: = {}



static func alone(key: StringName, job: Callable) -> Variant:
	_lock.lock()
	var m: Mutex = _lanes.get(key)
	if m == null:
		m = Mutex.new()
		_lanes[key] = m
	_lock.unlock()
	m.lock()
	var got = job.call()
	m.unlock()
	return got
