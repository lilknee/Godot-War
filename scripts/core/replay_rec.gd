class_name ReplayRec
extends Node
























static var allowed: bool = ReplayFile.ENABLED and not OS.has_feature("earlyaccess")
static var path: String = _arg("--replayrec=")
static var on: bool = path != "" and allowed
static var trace_on: bool = UserArgs.args.has("--replaytrace")

static var off_flag: bool = UserArgs.args.has("--noreplays")

static var wanted: bool = UserArgs.args.has("--replaysolo") and not UserArgs.args.has("--noreplays")

static var dir: String = _dir_arg()
static var packets: = 0
static var bytes: = 0
static var _buf: = PackedByteArray()

static var witness: = 0



static var solo: = false


const SOLO_ID: = 2

static var solo_path: = ""
static var _me: ReplayRec = null

const KEEP: = 20
const KEEP_BYTES: = 2147483648
const MIN_FREE: = 2147483648
const FILE_MAX: = 536870912
const FLUSH_S: = 1.0
const FLUSH_MAX_S: = 2.0
const TRACE_S: = 0.1


static var pause_test_s: float = float(_arg("--replaypausetest=")) if _arg("--replaypausetest=") != "" else -1.0
const PAUSE_TEST_S: = 4.0

var game: Game = null
var net: NetGame = null
var _f: FileAccess = null
var _flush_t: = 0.0
var _trace_t: = 0.0
var traces: = 0
var _writing: = -1
var _was_paused: = false
var _file_bytes: = 0
var _cut: = false
var _full: = false
var _opened_us: = 0
var _pause_test_phase: = 0


var _solo_file: = false
var _live_us: = 0
var _last_us: = 0
var _paused_us: = 0
var _pause_from: = 0


static func _arg(prefix: String) -> String:
	for a in UserArgs.args:
		if a.begins_with(prefix):
			return a.substr(prefix.length())
	return ""


static func _dir_arg() -> String:
	var d: = _arg("--replaydir=")
	return d if d != "" else "user://replays"



static func _add(kind: int, t: int, data: PackedByteArray) -> void :
	if _me != null and _me._cut:
		return
	_buf.append_array(ReplayFile.record_bytes(kind, t, data))
	if _me != null:
		_me._last_us = maxi(_me._last_us, t)
	if kind == ReplayFile.Kind.PACKET:
		packets += 1
		bytes += data.size()




static func solo_sent(b: StreamPeerBuffer, to: int) -> void :
	if to != 0 and to != SOLO_ID:
		return
	var data: = b.data_array
	if data.is_empty():
		return
	var k: = data[0] & 127
	if k == Net.Msg.PING or k == Net.Msg.PONG:
		return
	var now: = Time.get_ticks_usec()

	if k == Net.Msg.LIVE and _me != null and _me._live_us == 0:
		_me._live_us = now
	_add(ReplayFile.Kind.PACKET, now, Net.wire_bytes(b))





static func sent(data: PackedByteArray, to: int, kind: int) -> void :
	if kind == Net.Msg.PING or kind == Net.Msg.PONG:
		return
	var s: = Net.session
	if s == null:
		return
	if witness == 0:
		if kind != Net.Msg.WELCOME or to == 0:
			return
		witness = to
		print("[replay] the host records what joiner %d gets" % to)
	if to == 0:
		if not s.clients.has(witness):
			return
		if kind >= Net.GAME_MIN and s.clients[witness].stage != Net.Stage.LIVE:
			return
	elif to != witness:
		return
	_add(ReplayFile.Kind.PACKET, Time.get_ticks_usec(), data)



static func packet(data: PackedByteArray) -> void :
	if data.is_empty():
		return
	var k: = data[0] & 127
	if k == Net.Msg.PONG or k == Net.Msg.PING:
		return
	_add(ReplayFile.Kind.PACKET, Net.host_usec(), data)





static func arm(g: Game, ng: NetGame) -> bool:
	if not allowed or _me == null or not wanted or off_flag or on or Net.role != Net.Role.OFF:
		return false
	if g._menu_backdrop or ReplayPlay.active or Benchmark.active:
		return false
	if g.cfg != null and g.cfg.mode == MatchConfig.Mode.STUDIO:
		return false

	if ng.flags_host_due or ng._lobby_host_pending:
		return false

	if ng.test_running() or UserArgs.args.has("--host"):
		return false
	for a in UserArgs.args:
		if a.begins_with("--nettest") or a.begins_with("--join="):
			return false
	if ng.describe_match().is_empty():
		return false
	return _me._open_solo(g, ng)



static func solo_close(why: String) -> void :
	if not solo:
		return
	solo = false
	if _me != null:
		_me._close()

		if _me.net != null and is_instance_valid(_me.net):
			_me.net.solo_ended()
	print("[replay] the recording ended (%s): %s, %d packets, %.1f MB" % [why, solo_path, packets, 
		float(bytes) / 1048576.0])


func setup(g: Game, ng: NetGame) -> void :
	game = g
	net = ng
	name = "ReplayRec"
	process_mode = Node.PROCESS_MODE_ALWAYS
	_me = self
	if not on:

		set_process(false)
		return
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	_f = FileAccess.open(path, FileAccess.WRITE)
	if _f == null:
		push_warning("[replay] could not write %s (%s)" % [path, error_string(FileAccess.get_open_error())])
		on = false
		set_process(false)
		return
	_write_now(ReplayFile.header_bytes({
		"protocol": Net.PROTOCOL, 
		"made": Time.get_datetime_string_from_system(), 
		"by": "joiner" if UserArgs.args.has("--nettest-child") or _arg("--join=") != "" else "host", 
		"build": BuildStamp.label(), 
		"trace": trace_on, 
	}))
	print("[replay] recording what this joiner hears to %s" % path)


func _open_solo(g: Game, ng: NetGame) -> bool:
	DirAccess.make_dir_recursive_absolute(dir)
	var d: = DirAccess.open(dir)
	if d == null:
		return false
	var free: = d.get_space_left()
	if free >= 0 and free < MIN_FREE:
		print("[replay] not recording this match: %d MB of disk free" % int(free / 1048576))
		return false
	_prune()
	var stamp: = Time.get_datetime_string_from_system().replace("T", "_").replace(":", "-")
	var p: = "%s/replay_%s.dflr" % [dir, stamp]
	var n: = 2
	while FileAccess.file_exists(p):
		p = "%s/replay_%s_%d.dflr" % [dir, stamp, n]
		n += 1
	_f = FileAccess.open(p, FileAccess.WRITE)
	if _f == null:
		print("[replay] could not write %s (%s)" % [p, error_string(FileAccess.get_open_error())])
		return false
	solo_path = p
	packets = 0
	bytes = 0
	traces = 0
	_buf = PackedByteArray()
	_file_bytes = 0
	_cut = false
	_full = false
	_flush_t = 0.0
	_trace_t = 0.0
	var mode_name: = ""
	if g.cfg != null and int(g.cfg.mode) >= 0 and int(g.cfg.mode) < MatchConfig.MODE_NAME.size():
		mode_name = String(MatchConfig.MODE_NAME[int(g.cfg.mode)])

	var words: = ClipShare.match_words(g)
	_write_now(ReplayFile.header_bytes({
		"protocol": Net.PROTOCOL, 
		"made": Time.get_datetime_string_from_system(), 
		"by": "solo", 
		"build": BuildStamp.label(), 
		"fp": ng._fp_cache, 
		"mode": mode_name, 
		"map_words": String(words[0]), 
		"mode_words": String(words[1]), 
		"seed": int(g.cfg.map_seed) if g.cfg != null else 0, 
		"trace": trace_on, 


		TesterMenu.DEMO_FRONT.REPLAY_MARK: TesterMenu.DEMO_FRONT.replay_mark(g.cfg), 
	}))
	solo = true
	_solo_file = true
	_live_us = 0
	_last_us = 0
	_paused_us = 0
	_pause_from = 0
	_opened_us = Time.get_ticks_usec()
	_pause_test_phase = 0
	_was_paused = get_tree().paused
	set_process(true)
	print("[replay] recording this match to %s" % p)
	PlayLog.note("REPLAY", p.get_file())
	return true




func _prune() -> void :
	var d: = DirAccess.open(dir)
	if d == null:
		return
	var names: Array[String] = []
	for f in d.get_files():
		if f.begins_with("replay_") and f.ends_with(".dflr"):
			names.append(f)
	names.sort()
	var total: = 0
	var sizes: = {}
	for f in names:
		var full: = "%s/%s" % [dir, f]
		var s: = 0
		var fa: = FileAccess.open(full, FileAccess.READ)
		if fa != null:
			s = fa.get_length()
			fa.close()
		sizes[f] = s
		total += s
	while not names.is_empty() and (names.size() >= KEEP or total > KEEP_BYTES):
		var old: String = names.pop_front()
		total -= int(sizes.get(old, 0))
		d.remove(old)


func _process(delta: float) -> void :
	if _f == null:
		return
	if solo and pause_test_s >= 0.0:
		_pause_test()
	if solo:


		var p: = get_tree().paused
		if p != _was_paused:
			_was_paused = p
			var now: = Time.get_ticks_usec()
			if p:
				_pause_from = now
			elif _pause_from > 0:

				if _live_us > 0:
					_paused_us += maxi(0, now - maxi(_pause_from, _live_us))
				_pause_from = 0
			_add(ReplayFile.Kind.MARK, now, 
				PackedByteArray([ReplayFile.MARK_PAUSE if p else ReplayFile.MARK_PLAY]))
	if trace_on:
		_trace_t += delta
		if _trace_t >= TRACE_S:
			_trace_t = 0.0
			_trace()
	_flush_t += delta
	if _flush_t >= FLUSH_MAX_S or (_flush_t >= FLUSH_S and game != null and game._idle_frame_ok(delta)):
		_flush_t = 0.0
		var t: int = game._prof_begin() if game != null else 0
		_flush_async()
		if game != null:
			game._prof_end(&"net_replay_write", t)
	if _full and solo:
		solo_close("the file is full")



func _pause_test() -> void :
	var t: = float(Time.get_ticks_usec() - _opened_us) / 1000000.0
	if _pause_test_phase == 0 and t >= pause_test_s:
		_pause_test_phase = 1
		get_tree().paused = true
		print("[replay] pause test: the war stands still at %.1f s" % t)
	elif _pause_test_phase == 1 and t >= pause_test_s + PAUSE_TEST_S:
		_pause_test_phase = 2
		get_tree().paused = false
		print("[replay] pause test: the war goes on at %.1f s" % t)




func _trace() -> void :
	if game == null or not NetSoldier.ider.is_valid():
		return
	var puppets: = Net.puppet()
	if not puppets and not solo:
		return
	var b: = StreamPeerBuffer.new()
	var ids: = PackedInt32Array()
	var at: = PackedVector3Array()
	for s in game.soldiers:
		if not is_instance_valid(s) or s.net_puppet != puppets:
			continue
		var id: = int(NetSoldier.ider.call(s))
		if id <= 0:
			continue
		ids.append(id)
		at.append(s.global_position)
	b.put_u32(ids.size())
	for i in ids.size():
		b.put_u32(ids[i])
		b.put_float(at[i].x)
		b.put_float(at[i].y)
		b.put_float(at[i].z)
	var t: = Net.host_usec() if puppets else (net.tick_usec() if net != null and net.tick_usec() > 0 else Time.get_ticks_usec())
	_add(ReplayFile.Kind.TRACE, t, b.data_array)
	traces += 1



func _flush_async() -> void :
	if _f == null:
		return
	if _writing >= 0:
		if not WorkerThreadPool.is_task_completed(_writing):
			return
		WorkerThreadPool.wait_for_task_completion(_writing)
		_writing = -1
	if _buf.is_empty():
		return
	var chunk: = _buf
	_buf = PackedByteArray()
	_file_bytes += chunk.size()
	if _file_bytes > FILE_MAX and not _cut:
		_cut = true
		print("[replay] %s reached %d MB: the rest of this match is not recorded" % [solo_path, FILE_MAX / 1048576])

		_full = true
	_writing = WorkerThreadPool.add_task(_write_job.bind(_f, chunk), false, "replay")



func _write_job(f: FileAccess, chunk: PackedByteArray) -> void :
	f.store_buffer(chunk)
	f.flush()



func _write_now(data: PackedByteArray) -> void :
	if _f == null or data.is_empty():
		return
	_settle()
	_f.store_buffer(data)
	_file_bytes += data.size()



func _settle() -> void :
	if _writing >= 0:
		WorkerThreadPool.wait_for_task_completion(_writing)
		_writing = -1


func _close() -> void :
	if _f == null:
		return
	_settle()
	if not _buf.is_empty() and not _cut:
		_f.store_buffer(_buf)
	_buf = PackedByteArray()


	if _solo_file and _live_us > 0 and _last_us > _live_us:
		var still: = _paused_us + (maxi(0, _last_us - maxi(_pause_from, _live_us)) if _pause_from > 0 else 0)
		var war: = maxi(1, _last_us - _live_us - still)
		var end: = StreamPeerBuffer.new()
		end.put_u8(ReplayFile.MARK_END)
		end.put_u64(war)
		_f.store_buffer(ReplayFile.record_bytes(ReplayFile.Kind.MARK, _last_us, end.data_array))
	_solo_file = false
	_f.flush()
	_f.close()
	_f = null
	if not on:
		set_process(false)


func _exit_tree() -> void :
	if solo:
		solo_close("the game closed")
		return
	if _f == null:
		return
	_close()
	print("[replay] recorded %d packets (%.1f KB) and %d traces to %s" % [packets, bytes / 1024.0, traces, path])
