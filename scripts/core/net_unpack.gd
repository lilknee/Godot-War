class_name NetUnpack
extends RefCounted

































static var on: bool = NetPack._engine_ok() and not SpeedSwitch.old("netunpack")

const MIN_MEN: = 96

const CHUNK: = 48
static var verify: bool = UserArgs.args.has("--netunpackverify")
static var force_pool: bool = UserArgs.args.has("--netunpackpool")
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
static var read: = 0
static var loop_men: = 0
static var last_us: = 0
static var differed: = 0
static var checked: = 0


const TSIZE: Array[int] = [1, 1, 1, 2, 4, 12, 6, 8, 4, 4, 4, 2, -3, 8, -1]


const HEAD: = 42
const GAITS_AT: = 22
const MASK_AT: = 38

static var _fixed: = PackedInt32Array()

static var _mask_size: = {}

static var _kind: = 0
static var _pool_snap: = false
static var _timing: = false
static var _snap_us: = 0
static var _snap_men: = 0
static var _skip: = 0
static var _out: Array = []
static var _offs: = PackedInt32Array()
static var _ends: = PackedInt32Array()
static var _m: = 0
static var _i: = 0
static var _bufs: Array = []
static var _bytes: = PackedByteArray()
static var _big: = false
static var _main: int = OS.get_main_thread_id()



static func begin(kind: int) -> void :
	_kind = kind
	_m = 0
	_i = 0
	_skip = 0
	_snap_us = 0
	_snap_men = 0
	_timing = false
	_pool_snap = false
	if not on:
		return
	if verify or force_pool:
		_pool_snap = true
	elif _trial > 0:
		_pool_snap = (_trial & 1) == 0
		_timing = true
	else:
		_pool_snap = use_pool
		_since += 1
		if _since >= RETRY:
			_since = 0
			_trial = 2 * TRY
			_t_pool = 0
			_t_loop = 0




static func next(b: StreamPeerBuffer, left: int) -> Dictionary:
	if _i < _m:
		var st: Dictionary = _out[_i]
		b.seek(_ends[_i])
		_i += 1
		return st
	if not _pool_snap or _skip > 0 or left < MIN_MEN or b.big_endian:
		if _skip > 0:
			_skip -= 1
		if _pool_snap:
			loop_men += 1
		if not _timing:
			return NetSoldier.unpack(b)
		var tl: = Time.get_ticks_usec()
		var one: = NetSoldier.unpack(b)
		_snap_us += Time.get_ticks_usec() - tl
		_snap_men += 1
		return one

	var t0: = Time.get_ticks_usec()
	_bytes = b.data_array
	var size: = _bytes.size()
	var p: = b.get_position()
	var k: = 0
	if _offs.size() < left:
		_offs.resize(left)
		_ends.resize(left)
	while k < left:
		var s: = _size_at(p, size)
		if s < 0:
			break
		_offs[k] = p
		p += s
		_ends[k] = p
		k += 1

		if p + 5 > size or _bytes[p + 4] != _kind:
			break
		p += 5
	if k < MIN_MEN:

		_skip = maxi(k, 1) - 1
		_bytes = PackedByteArray()
		loop_men += 1
		var tl2: = Time.get_ticks_usec()
		var first: = NetSoldier.unpack(b)
		if _timing:
			_snap_us += Time.get_ticks_usec() - tl2 + (tl2 - t0)
			_snap_men += 1
		return first
	var runs: = (k + CHUNK - 1) / CHUNK
	while _bufs.size() < runs:
		_bufs.append(StreamPeerBuffer.new())
	_big = b.big_endian
	for r in runs:
		var sb: StreamPeerBuffer = _bufs[r]
		sb.big_endian = _big
		sb.data_array = _bytes
	_out.resize(k)
	_m = k
	var id: = WorkerThreadPool.add_group_task(_work, runs, -1, true, "net unpack")
	if PoseCrew.help:
		WorkerThreadPool.call(&"wait_for_group_task_completion_helping", id)
	else:
		WorkerThreadPool.wait_for_group_task_completion(id)
	last_us = Time.get_ticks_usec() - t0
	passes += 1
	read += k
	if verify:
		_verify()

	for r in runs:
		(_bufs[r] as StreamPeerBuffer).data_array = PackedByteArray()
	_bytes = PackedByteArray()
	if _timing:
		_snap_us += last_us
		_snap_men += k
	var st0: Dictionary = _out[0]
	b.seek(_ends[0])
	_i = 1
	return st0



static func end() -> void :
	_out = []
	_m = 0
	_i = 0
	if not _timing or _snap_men < MIN_MEN:
		return
	if _pool_snap:
		_t_pool += _snap_us
	else:
		_t_loop += _snap_us
	_trial -= 1
	if _trial > 0:
		return
	trials += 1
	trial_pool_us = _t_pool
	trial_loop_us = _t_loop
	use_pool = _t_pool * 100 <= _t_loop * WIN



static func _size_at(p: int, size: int) -> int:
	if p + HEAD > size:
		return -1
	var limp: = 1 if (_bytes[p + GAITS_AT] & 128) != 0 else 0
	var mo: = p + MASK_AT + limp
	if mo + 4 > size:
		return -1
	var mask: = _bytes.decode_u32(mo)
	var ms = _mask_size.get(mask)
	if ms == null:
		ms = _mask_new(mask)
	var n: int = ms
	if n >= 0:
		return HEAD + limp + n if p + HEAD + limp + n <= size else -1
	if n == -2:
		return -1

	var q: = mo + 4
	for kb in NetSoldier._ks(mask):
		var f: int = _fixed[kb]
		if f >= 0:
			q += f
			continue
		for fd in NetSoldier.BLOCKS[kb]:
			var ts: int = TSIZE[int(fd[1])]
			if ts >= 0:
				q += ts
			elif ts == -1:
				if q >= size:
					return -1
				q += 1 + 6 * int(_bytes[q])
			else:
				if q + 4 > size:
					return -1
				var vl: = _bytes.decode_s32(q)
				if vl < 0:
					return -1
				q += 4 + vl
	return q - p if q <= size else -1



static func _mask_new(mask: int) -> int:
	if _fixed.is_empty():
		_fixed.resize(NetSoldier.BLOCKS.size())
		for kb in NetSoldier.BLOCKS.size():
			var total: = 0
			var kind: = 0
			for fd in NetSoldier.BLOCKS[kb]:
				var ts: int = TSIZE[int(fd[1])]
				if ts >= 0:
					total += ts
				else:
					kind = -1
			_fixed[kb] = total if kind == 0 else kind
	var sum: = 0
	var worst: = 0
	for kb in NetSoldier._ks(mask):
		var f: int = _fixed[kb]
		if f >= 0:
			sum += f
		else:
			worst = -1
	var got: = sum if worst == 0 else worst
	_mask_size[mask] = got
	return got



static func _work(r: int) -> void :
	if OS.get_thread_caller_id() != _main:
		Thread.set_thread_safety_checks_enabled(false)
	var sb: StreamPeerBuffer = _bufs[r]
	var last: = mini((r + 1) * CHUNK, _m)
	for j in range(r * CHUNK, last):
		sb.seek(_offs[j])
		_out[j] = NetSoldier.unpack(sb)




static func _verify() -> void :
	var one: = StreamPeerBuffer.new()
	one.big_endian = _big
	one.data_array = _bytes
	for j in _m:
		one.seek(_offs[j])
		var st: = NetSoldier.unpack(one)
		checked += 1
		if one.get_position() != _ends[j] or st != _out[j]:
			differed += 1
			if differed <= 8:
				print("[netunpack] DIFFERS: man %d of the run of %d: the loop ends at %d, measured %d; the same values %s" % [
					j, _m, one.get_position(), _ends[j], str(st == _out[j])])



static func line() -> String:
	return "[netunpack] %s: runs on the pool %d, men read there %d (%.1f a run), left to the loop in a pooled snapshot %d, the last run %.2f ms; %d trial(s), the last: pool %.2f ms a snapshot against the loop's %.2f, so %s; verified %d men, %d differed" % [
		"on" if on else "off", passes, read, float(read) / float(maxi(passes, 1)), loop_men, float(last_us) * 0.001, 
		trials, float(trial_pool_us) * 0.001 / float(TRY), float(trial_loop_us) * 0.001 / float(TRY), 
		"the pool" if use_pool else "the loop", checked, differed]
