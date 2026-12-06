class_name RtsProf
extends RefCounted




























const SLOW_MS: = 4.0
const EVERY: = 120.0
static var sums_on: bool = UserArgs.args.has("--mindprof")


static var _t: = 0
static var _run: = {}


static var _worst: = {}
static var _last: = {}

static var _sums: = {}

static var _runs: = {}



static func begin() -> void :
	_run.clear()
	_t = Time.get_ticks_usec()



static func mark(name: StringName) -> void :
	var now: = Time.get_ticks_usec()
	_run[name] = int(_run.get(name, 0)) + (now - _t)
	_t = now




static func end(key: int, step: int, us: int, last: bool) -> void :
	var w: Array = _worst.get(key, [&"", 0, 0])
	for name in _run:
		var part: int = _run[name]
		if part > int(w[1]):
			w[0] = name
			w[1] = part
		if sums_on:
			_add(_sums, name, part)
	if us > int(w[2]):
		w[2] = us
	_worst[key] = w
	if sums_on:
		_add(_runs, step, us)
	if last:
		_last[key] = w
		_worst.erase(key)


static func _add(table: Dictionary, k: Variant, us: int) -> void :
	var r: Array = table.get(k, [0, 0, 0, 0, 0, 0])
	r[0] = int(r[0]) + 1
	r[1] = int(r[1]) + us
	r[2] = maxi(int(r[2]), us)
	if us >= 5000:
		r[3] = int(r[3]) + 1
	if us >= 10000:
		r[4] = int(r[4]) + 1
	if us >= 20000:
		r[5] = int(r[5]) + 1
	table[k] = r




static func line(key: int) -> String:
	var w: Array = _last.get(key, [])
	if w.is_empty():
		return ""
	var s: = " run=%.1f" % (float(w[2]) * 0.001)
	if float(w[1]) * 0.001 >= SLOW_MS:
		s += " slow=%s:%.1f" % [String(w[0]), float(w[1]) * 0.001]
	return s



static func last_run_ms(key: int) -> float:
	var w: Array = _last.get(key, [])
	return float(w[2]) * 0.001 if not w.is_empty() else 0.0



static func report(step_names: PackedStringArray = PackedStringArray()) -> void :
	if not sums_on or _sums.is_empty():
		return
	var sums: Dictionary = _sums
	var names: Array = sums.keys()
	names.sort_custom( func(a, b) -> bool: return int(sums[a][2]) > int(sums[b][2]))
	for name in names:
		var r: Array = sums[name]
		print("[mindprof] part %-18s n=%-6d mean=%6.2f ms  worst=%6.1f ms  >=5ms %-4d >=10ms %-4d >=20ms %d" % [
			String(name), int(r[0]), float(r[1]) / maxf(float(r[0]), 1.0) * 0.001, float(r[2]) * 0.001, 
			int(r[3]), int(r[4]), int(r[5])])
	var steps: Array = _runs.keys()
	steps.sort()
	for st in steps:
		var r: Array = _runs[st]
		print("[mindprof] run  %-18s n=%-6d mean=%6.2f ms  worst=%6.1f ms  >=5ms %-4d >=10ms %-4d >=20ms %d" % [
			step_names[int(st)] if int(st) < step_names.size() else str(st), int(r[0]), 
			float(r[1]) / maxf(float(r[0]), 1.0) * 0.001, float(r[2]) * 0.001, int(r[3]), int(r[4]), int(r[5])])



static func reset() -> void :
	_run.clear()
	_worst.clear()
	_last.clear()
	_sums.clear()
	_runs.clear()
