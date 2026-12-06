class_name NetPack
extends RefCounted






































static var on: bool = _engine_ok() and not SpeedSwitch.old("netpack")

const MIN_MEN: = 96

const CHUNK: = 48
static var verify: bool = UserArgs.args.has("--netpackverify")

static var force_pool: bool = UserArgs.args.has("--netpackpool")


const TRY: = 8
const WIN: = 85
const RETRY: = 900

static var use_pool: = false
static var trials: = 0
static var trial_pool_us: = 0
static var trial_loop_us: = 0
static var _trial: = 2 * TRY
static var _t_pool: = 0
static var _t_loop: = 0
static var _since: = 0


static var passes: = 0
static var packed: = 0
static var last_us: = 0
static var differed: = 0
static var checked: = 0

static var most_men: = 0

static var passing: = false
static var _men: Array = []
static var _ids: = PackedInt32Array()
static var _kind: = 0
static var _big: = false
static var _bufs: Array = []
static var _lens: = PackedInt32Array()
static var _n: = 0
static var _late: Array = []
static var _late_mx: = Mutex.new()
static var _main: int = OS.get_main_thread_id()


static func _engine_ok() -> bool:
	return WorkerThreadPool.has_method(&"defilade_crew_phase")\
	and int(String(Engine.get_version_info().get("build", "")).trim_prefix("defilade_mt")) >= 5




static func write(b: StreamPeerBuffer, men: Array, ids: PackedInt32Array, kind: int) -> void :
	var n: = men.size()
	if n > most_men:
		most_men = n
	if not on or n < MIN_MEN:
		for i in n:
			b.put_u32(ids[i])
			b.put_u8(kind)
			NetSoldier.pack(men[i], b)
		return

	var pool: = use_pool
	if verify or force_pool:
		pool = true
	elif _trial > 0:
		pool = (_trial & 1) == 0
	else:
		_since += 1
		if _since >= RETRY:
			_since = 0
			_trial = 2 * TRY
			_t_pool = 0
			_t_loop = 0
	if not pool:
		var tl: = Time.get_ticks_usec()
		for i in n:
			b.put_u32(ids[i])
			b.put_u8(kind)
			NetSoldier.pack(men[i], b)
		if _trial > 0:
			_t_loop += Time.get_ticks_usec() - tl
			_trial_step()
		return
	var runs: = (n + CHUNK - 1) / CHUNK
	while _bufs.size() < runs:
		_bufs.append(StreamPeerBuffer.new())
	_lens.resize(runs)
	_men = men
	_ids = ids
	_kind = kind
	_n = n
	_big = b.big_endian
	var t0: = Time.get_ticks_usec()
	passing = true
	var id: = WorkerThreadPool.add_group_task(_work, runs, -1, true, "net pack")
	if PoseCrew.help:
		WorkerThreadPool.call(&"wait_for_group_task_completion_helping", id)
	else:
		WorkerThreadPool.wait_for_group_task_completion(id)
	passing = false
	for r in runs:
		b.put_data((_bufs[r] as StreamPeerBuffer).data_array.slice(0, _lens[r]))

	if not _late.is_empty():
		for row in _late:
			NetSoldier._unnumbered(row[0], row[1])
		_late.clear()
	last_us = Time.get_ticks_usec() - t0
	passes += 1
	packed += n
	if _trial > 0 and not (verify or force_pool):
		_t_pool += last_us
		_trial_step()
	if verify:
		_verify(n)
	_men = []



static func _trial_step() -> void :
	_trial -= 1
	if _trial > 0:
		return
	trials += 1
	trial_pool_us = _t_pool
	trial_loop_us = _t_loop
	use_pool = _t_pool * 100 <= _t_loop * WIN




static func _work(r: int) -> void :
	if OS.get_thread_caller_id() != _main:
		Thread.set_thread_safety_checks_enabled(false)
	var sb: StreamPeerBuffer = _bufs[r]
	sb.big_endian = _big
	sb.seek(0)
	var kind: = _kind
	var last: = mini((r + 1) * CHUNK, _n)
	for i in range(r * CHUNK, last):
		sb.put_u32(_ids[i])
		sb.put_u8(kind)
		NetSoldier.pack(_men[i], sb)
	_lens[r] = sb.get_position()



static func late(field: StringName, c) -> void :
	_late_mx.lock()
	_late.append([field, c])
	_late_mx.unlock()




static func _verify(n: int) -> void :
	var one: = StreamPeerBuffer.new()
	one.big_endian = _big
	var runs: = (n + CHUNK - 1) / CHUNK
	for r in runs:
		one.clear()
		var first: = r * CHUNK
		var last: = mini(first + CHUNK, n)
		for i in range(first, last):
			one.put_u32(_ids[i])
			one.put_u8(_kind)
			NetSoldier.pack(_men[i], one)
		checked += last - first
		var got: PackedByteArray = (_bufs[r] as StreamPeerBuffer).data_array.slice(0, _lens[r])
		if one.data_array != got:
			differed += last - first
			if differed <= 5 * CHUNK:
				print("[netpack] DIFFERS: the run of men %d to %d of %d: %d bytes on the pool, %d by the loop" % [
					first, last - 1, n, got.size(), one.data_array.size()])



static func line() -> String:
	return "[netpack] %s: passes on the pool %d, men packed there %d (%.1f a pass), the last %.2f ms; %d trial(s), the last: pool %.2f ms a snapshot against the loop's %.2f, so %s; verified %d, differed %d" % [
		"on" if on else "off", passes, packed, float(packed) / float(maxi(passes, 1)), float(last_us) * 0.001, 
		trials, float(trial_pool_us) * 0.001 / float(TRY), float(trial_loop_us) * 0.001 / float(TRY), 
		"the pool" if use_pool else "the loop", checked, differed]
