class_name NetBlockFallTest
extends RefCounted


























static var on: = UserArgs.args.has("--nettest-blockfall")



const STALL_MS: = 1000.0

const QUIET_S: = 15.0


static var _t: = 0.0
static var _stage: = 0
static var _blk: PanelBlock = null
static var _men: = 0
static var _tos: Vehicle = null
static var _said: = PackedStringArray()
static var _watch: FrameWatch = null
static var _quiet: = ""

static var _jwatch: FrameWatch = null
static var _jlive_ms: = 0

static var _jq: = [0, 0, 0, 0.0]




class FrameWatch extends Node:
	var counting: = false
	var frames: = 0
	var slow: = 0
	var hitch: = 0
	var worst: = 0.0
	var _last: = 0

	func _ready() -> void :
		process_mode = Node.PROCESS_MODE_ALWAYS
		process_priority = -1000

	func begin() -> void :
		counting = true
		frames = 0
		slow = 0
		hitch = 0
		worst = 0.0

	func _process(_delta: float) -> void :
		var now: = Time.get_ticks_usec()
		if counting and _last > 0:
			var ms: = float(now - _last) * 0.001
			frames += 1
			worst = maxf(worst, ms)
			if ms > 33.4:
				slow += 1
			if ms > 100.0:
				hitch += 1
			if ms > 250.0:
				_autopsy(ms)
		_last = now




	func _autopsy(ms: float) -> void :
		var g = get_parent()
		if g == null or g.get("_win_ms") == null:
			return
		var rows: Array = []
		var sc: Dictionary = g._win_scopes
		for k in sc:
			rows.append([float(sc[k]) * 0.001, String(k)])
		rows.sort_custom( func(a, b): return a[0] > b[0])
		var top: = PackedStringArray()
		for r in rows.slice(0, 8):
			top.append("%s=%.1f" % [r[1], r[0]])
		print("[nettest] %s: a %.0f ms frame -- %d ticks, phys %.1f, proc %.1f (cb %.1f tail %.1f), the longest run %s %.1f ms, before Game._process %.1f, nodes %+d | %s" % [
			"joiner" if Net.is_client() else "host", ms, g._win_ticks, g._win_phys_ms, g._win_proc_ms, 
			g._win_pcb_ms, g._win_ptail_ms, g._win_top_seg, g._win_top_ms, g._win_pre_ms, g._win_nodes, 
			" ".join(top)])

	func line() -> String:
		return "%d frames, %d over 33 ms, %d over 100 ms, the longest %.0f ms" % [frames, slow, hitch, worst]



static func host_tick(game: Node, delta: float) -> void :
	if game.arena == null:
		return
	_t += delta
	match _stage:
		0:
			if _t < 5.0:
				return
			_blk = BlockStage.city_block(game.arena)
			if _blk == null:
				print("[nettest] host: no block of three sections on this map; the block's fall is not staged")
				_stage = 8
				return
			_men = BlockStage.garrison_new(game, _blk, 0, 20).size()
			print("[nettest] host: %s garrisoned with %d men of side 0" % [_blk.summary(), _men])
			_watch = FrameWatch.new()
			game.add_child(_watch)
			_watch.begin()
			_stage = 1
			_t = 0.0
		1:
			if _t < QUIET_S:
				return
			_quiet = _watch.line()
			_tos = BlockStage.tos_on(game, _blk, 1, 300.0)
			if _tos == null:
				_said.append("no TOS-1A could be put down by the block, or its plan was refused")
				_stage = 9
				return
			_watch.begin()
			print("[nettest] host: the quiet %.0f s before -- %s" % [QUIET_S, _quiet])
			print("[nettest] host: a TOS-1A's load on its ground storey")
			_stage = 2
			_t = 0.0
		2:
			BlockStage.keep_loaded(_tos)
			if _t < 40.0:
				return
			_watch.counting = false
			print("[nettest] host: the stage over -- %s; sections down on the block %d, pieces lost %d"
				%[_watch.line(), _blk.damage.falls, _blk.damage.pieces_lost])
			_stage = 3




static func client_tick(game: Node) -> void :
	if _jwatch == null:
		_jwatch = FrameWatch.new()
		game.add_child(_jwatch)
		_jlive_ms = Time.get_ticks_msec()
	if _jq[0] > 0 or _jwatch.get_meta(&"event", false):
		return
	if not _jwatch.counting:
		if Time.get_ticks_msec() - _jlive_ms > 3000:
			_jwatch.begin()
		return
	for c in game.get_children():
		if c is TosRocket:
			_jq = [_jwatch.frames, _jwatch.slow, _jwatch.hitch, _jwatch.worst]
			print("[nettest] joiner: the quiet window before -- %s" % _jwatch.line())
			_jwatch.begin()
			_jwatch.set_meta(&"event", true)
			print("[nettest] joiner: the TOS-1A's rockets in the air; timing the frames")
			return



static func _blocks(game: Node) -> Array:
	var falls: = 0
	var lost: = 0
	var h: = 0
	if game.arena != null:
		for b in game.arena.blocks:
			if not is_instance_valid(b) or b.damage == null:
				continue
			falls += int(b.damage.falls)
			lost += int(b.damage.pieces_lost)
			for p: PanelPiece in b.pieces:
				if p.alive:
					h = (h * 31 + p.id + 1) & 2147483647


			for bb: Array in b.balconies_standing():
				h = (h * 31 + int(b.balcony_index(int(bb[0]), int(bb[1]), int(bb[2]))) + 7) & 2147483647
			h = (h * 131 + b.cell.size()) & 2147483647
	return [falls, lost, h]


static func report(game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	var bl: = _blocks(game)
	r["bf_falls"] = bl[0]
	r["bf_lost"] = bl[1]
	r["bf_hash"] = bl[2]
	if _jwatch != null:
		r["bf_timed"] = bool(_jwatch.get_meta(&"event", false))
		r["bf_quiet"] = _jq
		r["bf_frames"] = _jwatch.frames
		r["bf_slow"] = _jwatch.slow
		r["bf_hitch"] = _jwatch.hitch
		r["bf_worst"] = _jwatch.worst



static func finish(game: Node, last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  THE BLOCK'S FALL: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	if _stage == 8:
		print("[nettest] SKIP  THE BLOCK'S FALL: no block on this map")
		return 0
	if _stage < 3:
		print("[nettest] SKIP  THE BLOCK'S FALL: the stage did not finish (step %d) -- a longer --nettest=" % _stage)
		return 0
	var bl: = _blocks(game)
	var jw: = float(last.get("bf_worst", 0.0))
	var jq: Array = last.get("bf_quiet", [0, 0, 0, 0.0])
	if jq.size() == 4:
		print("[nettest] the joiner's quiet window before the salvo: %d frames, %d over 33 ms, %d over 100 ms, the longest %.0f ms"
			%[int(jq[0]), int(jq[1]), int(jq[2]), float(jq[3])])
	print("[nettest] the host's quiet %.0f s before it: %s" % [QUIET_S, _quiet])
	var lines: = [
		[bl[0] > 0, "the TOS-1A brought the garrisoned block down (%d sections, %d pieces, %d men in it)"
			%[bl[0], bl[1], _men]], 
		[int(last.get("bf_falls", -1)) == bl[0], 
			"...as many sections down on the joiner (%d, host %d)" % [int(last.get("bf_falls", -1)), bl[0]]], 
		[int(last.get("bf_hash", -1)) == bl[2], 
			"...the same pieces standing there (lost %d, host %d)" % [int(last.get("bf_lost", -1)), bl[1]]], 
		[_watch != null and _watch.worst < STALL_MS, 
			"the host's frames through it under %.0f ms: %s" % [STALL_MS, _watch.line() if _watch != null else "untimed"]], 
		[bool(last.get("bf_timed", false)) and jw < STALL_MS, 
			"the joiner's frames through it under %.0f ms: %d frames, %d over 33 ms, %d over 100 ms, the longest %.0f ms"
			%[STALL_MS, int(last.get("bf_frames", 0)), int(last.get("bf_slow", 0)), int(last.get("bf_hitch", 0)), jw]], 
	]
	for e in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(e[0]) else "FAIL", String(e[1])])
		fails += 0 if bool(e[0]) else 1
	return fails
