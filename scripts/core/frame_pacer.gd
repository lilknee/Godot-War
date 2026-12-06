class_name FramePacer
extends Node













































































































static var enabled: = OS.get_name() == "macOS"


const MARGIN_START_US: = 1500

const MARGIN_MIN_US: = 300
const MARGIN_MAX_US: = 4000

const MARGIN_PAD_US: = 300

const LATE_FADE_US: = 2



const FREE_OVER: = 0.7
const FREE_UNDER: = 0.6
const FREE_FRAMES: = 30


const WORK_CLAMP: = 2.0



static var old_free: = UserArgs.args.has("--oldpacerfree")


const WATCH_SECS: = 8
const WATCH_SHORT: = 0.9
const WATCH_LATE: = 0.25

const LATE_RELEASE_US: = 1000


static var old_hold: = UserArgs.args.has("--oldpacerhold")


const KIND_FRAMES: = 12
const KIND_MIN: = 4

static var _holds: = -1

static var _live: FramePacer = null

static var handed_off: = false

static var _test_late: = 9000 if UserArgs.args.has("--pacertest=oversleep") else 0

var game: Node = null

var _next: = 0
var _margin: = MARGIN_START_US

var _late_peak: = 0

var _woke: = 0

var _work_max: = 0


var _sec_t0: = 0
var _sec_frames: = 0
var _sec_work: = 0
var _sec_slept: = 0
var _sec_late: = 0

var last_fps: = 0.0
var last_work_ms: = 0.0
var last_late_share: = 0.0

var _bad_secs: = 0


var free: = false
var _work_avg: = 0.0

var _held_tick: = false


var _kind: = 0
var _kind_work: = PackedFloat64Array([0.0, 0.0])
var _kind_n: = PackedInt32Array([0, 0])

var _end: = 0


var _tick_max: = 0
var last_tick_ms: = 0.0







static func holds_cap() -> bool:
	if _holds < 0:
		_holds = 0
		if enabled and DisplayServer.get_name() != "headless":
			var out: Array = []
			OS.execute("ps", ["-o", "command=", "-p", str(OS.get_process_id())], out)
			var line: = "" if out.is_empty() else String(out[0])
			_holds = 0 if line.contains("--fixed-fps") or line.contains("--write-movie") else 1
	return _holds == 1





static func engine_cap(cap: int, vsync: bool) -> int:
	if not holds_cap() or (handed_off and not vsync):
		return maxi(cap, 0)
	return 0



static func start(g: Node) -> FramePacer:
	var p: = FramePacer.new()
	p.name = "FramePacer"
	p.game = g
	g.add_child(p)
	_live = p
	return p





static func physics_ms() -> float:
	var p: = _live
	if p != null and is_instance_valid(p) and p._holding_ticks():
		return p.last_tick_ms
	return Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0


func _ready() -> void :


	process_priority = -1000000
	process_physics_priority = -1000000
	process_mode = Node.PROCESS_MODE_ALWAYS


func _holding_ticks() -> bool:
	return not old_hold and not handed_off and _cap() > 0


func _cap() -> int:
	if not holds_cap() or handed_off or game == null or not is_instance_valid(game):
		return 0
	var q = game.get("quality")
	return int(q.fps_cap) if q != null else 0




func _physics_process(_delta: float) -> void :
	if _held_tick or not _holding_ticks():
		return
	_held_tick = true
	if Engine.max_fps != 0:
		Engine.max_fps = 0
	_hold(1)


func _process(_delta: float) -> void :
	if _cap() <= 0:
		_next = 0
		_end = 0
		_held_tick = false
		return


	if Engine.max_fps != 0:
		Engine.max_fps = 0
	if _held_tick:

		_held_tick = false
		_tick_max = maxi(_tick_max, Time.get_ticks_usec() - _woke)
		return
	_hold(0)




func _hold(kind: = 0) -> void :
	var period: = 1000000 / _cap()
	var now: = Time.get_ticks_usec()
	if _woke > 0:
		var work: = now - _woke
		_work_max = maxi(_work_max, work)
		_watch(now, work, period)
		if handed_off:
			return
		var w: = float(work) if old_free else minf(float(work), float(period) * WORK_CLAMP)
		_work_avg += (w - _work_avg) / float(FREE_FRAMES)
		if not free and _work_avg > float(period) * FREE_OVER:
			free = true
		elif free and _work_avg < float(period) * FREE_UNDER:
			free = false

		_kind_n[_kind] = mini(_kind_n[_kind] + 1, KIND_FRAMES)
		_kind_work[_kind] += (w - _kind_work[_kind]) / float(_kind_n[_kind])
	_kind = kind
	if not old_hold:
		_hold_end(kind, now, period)
		return
	if free:
		if old_free:
			_next = 0
			_woke = now
			return




		if _next > 0 and now < _next + period:
			_wait_until(_next + period, now)
		else:
			_woke = now
		_next = _woke
		return






	if _next == 0 or now - _next > period:
		_next = now
		if not old_free:
			_woke = now
			return
	_next += period
	_wait_until(_next, now)






func _hold_end(kind: int, now: int, period: int) -> void :
	var w: = int(_kind_work[kind]) if _kind_n[kind] >= KIND_MIN else 0

	if _end == 0 or now - _end > period:
		_end = now + w
		_woke = now
		return
	_end = maxi(_end + period, now + w)
	var start: = _end - w
	if start > now:
		_wait_until(start, now)
	else:
		_woke = now




func _wait_until(mark: int, now: int) -> void :
	var left: = mark - now
	var slept: = left > _margin
	if slept:
		var want: = left - _margin
		var t0: = Time.get_ticks_usec()
		OS.delay_usec(want + _test_late)
		var late: = Time.get_ticks_usec() - t0 - want
		_late_peak = maxi(late, _late_peak - LATE_FADE_US)
		_margin = clampi(_late_peak + MARGIN_PAD_US, MARGIN_MIN_US, MARGIN_MAX_US)
	while Time.get_ticks_usec() < mark:
		pass
	_woke = Time.get_ticks_usec()
	if slept:
		_sec_slept += 1
		if _woke - mark > LATE_RELEASE_US:
			_sec_late += 1



func _watch(now: int, work: int, period: int) -> void :
	if _sec_t0 == 0:
		_sec_t0 = now
		return
	_sec_frames += 1
	_sec_work += work
	if now - _sec_t0 < 1000000:
		return
	var fps: = float(_sec_frames) * 1000000.0 / float(now - _sec_t0)
	var work_ms: = float(_sec_work) * 0.001 / maxf(1.0, float(_sec_frames))
	var late_share: = float(_sec_late) / maxf(1.0, float(_sec_slept))
	last_fps = fps
	last_work_ms = work_ms
	last_late_share = late_share
	last_tick_ms = float(_tick_max) * 0.001
	_tick_max = 0
	_sec_t0 = now
	_sec_frames = 0
	_sec_work = 0
	_sec_slept = 0
	_sec_late = 0
	var cap: = 1000000.0 / float(period)
	var hz: = DisplayServer.screen_get_refresh_rate()

	var judged: = DisplayServer.window_can_draw() and (hz <= 0.0 or cap <= hz + 0.5)




	var short: = fps < cap * WATCH_SHORT or not old_hold
	if judged and short and late_share >= WATCH_LATE:
		_bad_secs += 1
	else:
		_bad_secs = 0
	if _bad_secs >= WATCH_SECS:
		_hand_off(fps, cap, work_ms)



func _hand_off(fps: float, cap: float, work_ms: float) -> void :
	handed_off = true
	_next = 0
	var vs: = DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED
	Engine.max_fps = engine_cap(roundi(cap), vs)
	print("[pacing] the %d fps cap was not holding: %.0f fps for %d s running, %.0f%% of the frames it slept for let go late, %.1f ms of work a frame, sleeps waking %.1f ms late -- %s for the rest of this session"
		%[roundi(cap), fps, WATCH_SECS, last_late_share * 100.0, work_ms, 
			float(_late_peak) * 0.001, 
			"handed to vsync" if vs else "handed back to Godot's limiter"])




func take_work_max() -> float:
	var ms: = float(_work_max) * 0.001
	_work_max = 0
	return ms if _cap() > 0 else 0.0
