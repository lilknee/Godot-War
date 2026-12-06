class_name SentryReport
extends Node










































































const HANG_MS: = 8000
const ARM_MS: = 15000
const HITCH_CAP: = 60
const BURST_MS: = 2000
const BURST_N: = 3
const CONTEXT_S: = 1.0
const METRICS_LOOK_MS: = 20000
const LEVEL_INFO: = 1
const LEVEL_ERROR: = 3




const CRUMB_SKIP: Array[String] = ["CLICK", "KEY", "SCROLL", "DRAG", "WHEEL", "MOVE", 
	"FOCUS", "TYPED", "ERROR", "WARN", "WARNING", "PRINT", "REPEAT", "SCRIPT", "SHADER", 
	"CHAT", "LOG"]

static var on: = false
static var _me: SentryReport = null
static var _game: Node = null


static var prefs_path: = "user://display.cfg"
static var _sdk: Object = null
static var _log: Object = null



static var _auto: Object = null


static var sink: Callable = Callable()

static var test_watchdog: = false



static var building: = false





const BUILT_MS: = 30000
static var hang_words_split: bool = not UserArgs.args.has("--oldhangwords")



static var build_seen_frame: bool = not UserArgs.args.has("--oldbuildseen")



static var preset_switch_ms: = 0

var game: Node = null

var _built_ms: = 0
var _tester: = ""
var _t: = 0.0
var _boot_ms: = 0
var _last_tick_ms: = 0

var _long_gap_ms: = 0
var _in_match: = false
var _match_ms: = 0
var _last_state: = ""
var _last_state_ms: = 0
var _hitches: = 0
var _hitch_lines: = 0
var _hitch_load: = 0
var _hitch_stamps: Array[int] = []
var _worst: = 0.0
var _slow: = 0
var _fps: Array[float] = []
var _thread: Thread = null
var _stop: = false





const MARK_PHYSICS: = 1
const MARK_PROCESS: = 2
const MARK_DRAW: = 3
const MARK_AFTER_DRAW: = 4
const MARK_WAR: = 5


const MARK_WAR_ROADS: = 6
const MARK_WAR_LINES: = 7
const MARK_WAR_SYSTEMS: = 8
const MARK_WAR_ARRIVALS: = 9
const MARK_WAR_PUBLISH: = 10
const MARK_WAR_LIVE: = 11
const MARK_WAR_DOORS: = 12














const MARK_PHYSICS_DONE: = 13
const MARK_PROCESS_DONE: = 14
const MARK_PHYSICS_FLUSHED: = 15
const MARK_FRAME_DONE: = 16
const MARK_WORDS: = ["start", "physics", "scripts", "drawing", "after drawing", "campaign war", 
	"campaign war: roads and layouts", "campaign war: lines", "campaign war: systems", "campaign war: arrivals", 
	"campaign war: publish", "campaign war: live battle", "campaign war: doors and scars", 
	"the physics step's deferred calls", "the frame's deferred calls", "the physics engine", "after the frame's work"]


const AT_BETWEEN: = "between frames"
const AT_DRAWING_WAIT: = "waiting for the drawing thread"
static var mark: = 0
static var hang_place_on: bool = not UserArgs.args.has("--oldhangmark")

static var threaded: = false

const RT_LOOK_MS: = 1000

static var rt_answers: = 0
static var _rt_answer_cb: = Callable()

static var hang_ms: = HANG_MS
var _hang_sent: = false
var _hang_told: = false
var _testing: = false
var _test_step: = 0
var _test_storm: = 0
var _metrics_done: = false



class QuietLog extends RefCounted:
	func info(_message: String, _params: Array = [], _attributes: Dictionary = {}) -> void :
		pass

	func warn(_message: String, _params: Array = [], _attributes: Dictionary = {}) -> void :
		pass







static func start(g: Node) -> void :
	if _me != null or UserArgs.args.has("--noreport"):
		return
	var dsn: = _source_dsn()
	if not Engine.has_singleton("SentrySDK"):
		if dsn != "":
			push_warning("[report] --report asked for Sentry but addons/sentry is not loaded")
		return
	_sdk = Engine.get_singleton("SentrySDK")
	_game = g





	if OS.has_feature("editor") and dsn == "" and bool(_sdk.call("is_enabled")):
		_sdk.call("close")
		print("[report] a run from source found a DSN in the project settings (a build in progress?): closed, nothing sent")
		return
	var wanted: = true
	var tester: = ""
	var prefs: = ConfigFile.new()
	if PlainVar.load_config(prefs, prefs_path) == OK:
		wanted = bool(prefs.get_value("reports", "on", true))
		tester = String(prefs.get_value("reports", "name", ""))
	if not wanted:


		if bool(_sdk.call("is_enabled")):
			_sdk.call("close")
		print("[report] off by the tester's choice (OPTIONS)")
		return
	_begin(g, dsn, tester)




static func _begin(g: Node, dsn: String, tester: String) -> void :
	if not bool(_sdk.call("is_enabled")):
		if dsn != "":
			_sdk.call("init", Callable(SentryReport, "_configure").bind(dsn))
		elif String(ProjectSettings.get_setting("sentry/options/dsn", "")) != "":

			_sdk.call("init", Callable(SentryReport, "_hooks"))
		else:
			return
		if not bool(_sdk.call("is_enabled")):
			push_warning("[report] Sentry did not start with the DSN given")
			return
	else:
		_hook()
	ReportBudget.begin(_sdk)
	_log = _sdk.get("logger")
	_auto = _log if ReportBudget.logs_wanted() else QuietLog.new()
	var n: = SentryReport.new()
	n.name = "SentryReport"



	n.process_mode = Node.PROCESS_MODE_ALWAYS
	n.game = g
	n._tester = tester.strip_edges()
	_me = n
	on = true
	n._enrich()


	var tree: = g.get_tree()
	var attach: = func() -> void :
		if is_instance_valid(n) and not n.is_inside_tree():
			tree.root.add_child(n)
	tree.process_frame.connect(attach, CONNECT_ONE_SHOT)
	print("[report] on: %s" % ("as " + n._tester if n._tester != "" else "anonymous"))
	if ReportBudget.public_build():
		print("[report] the launch's budget: %s" % (("this install reports everything (one in %d does)" % ReportBudget.PUBLIC_ONE_IN)
			if ReportBudget.in_sample() else "this install reports a crash and what its player sends, nothing else"))
	elif ReportBudget.lean_demo():
		print("[report] the demo's budget: every crash and freeze, each other error once a session (%d at most), no log lines"
			%ReportBudget.PUBLIC_SESSION_CAP)




static func set_enabled(want: bool) -> void :
	if want == on:
		return
	if not want:
		stop()
		print("[report] off (OPTIONS)")
		return
	if _game == null or _sdk == null or not is_instance_valid(_game):
		return
	var tester: = ""
	var prefs: = ConfigFile.new()
	if PlainVar.load_config(prefs, prefs_path) == OK:
		tester = String(prefs.get_value("reports", "name", ""))
	_begin(_game, _source_dsn(), tester)



static func set_tester(name: String) -> void :
	if _me == null:
		return
	_me._tester = name.strip_edges()
	_me._set_user()



static func stop() -> void :
	if _me != null:
		if is_instance_valid(_me):
			if _me.is_inside_tree():
				_me.get_parent().remove_child(_me)
			_me.free()
		_me = null
	on = false
	ReportBudget.end()
	if _sdk != null and bool(_sdk.call("is_enabled")):
		_sdk.call("close")


static func _source_dsn() -> String:
	for a in UserArgs.args:
		if a.begins_with("--report="):
			return a.substr(9)
	return OS.get_environment("DEFILADE_SENTRY_DSN")




static func _configure(options: Object, dsn: String) -> void :
	options.set("dsn", dsn)
	options.set("environment", "source")
	options.set("release", "Defilade@" + (BuildStamp.VERSION if BuildStamp.VERSION != "" else "source"))
	_hooks(options)





static func _hooks(options: Object) -> void :
	options.set("attach_log", false)
	options.set("before_send", Callable(SentryReport, "_before_send"))
	if sink.is_valid():
		options.set("before_send_log", Callable(SentryReport, "_before_send_log"))
		options.set("before_send_metric", Callable(SentryReport, "_before_send_metric"))








static func _hook() -> void :
	if _sdk.has_method("_set_before_send"):
		_sdk.call("_set_before_send", Callable(SentryReport, "_before_send"))
	else:
		push_warning("[report] this Sentry SDK has no _set_before_send: no error cap and the whole log on every report")






static func _before_send(event: Object) -> Variant:
	if bool(event.call("is_crash")):
		if sink.is_valid():
			sink.call("event", event)
			return null
		return event
	var keep: = ReportBudget.admit(event)
	if sink.is_valid():
		sink.call("event", event)
		return null
	return event if keep else null


static func _before_send_log(entry: Object) -> Variant:
	if sink.is_valid():
		sink.call("log", entry)
		return null
	return entry


static func _before_send_metric(metric: Object) -> Variant:
	if sink.is_valid():
		sink.call("metric", metric)
		return null
	return metric




func _enrich() -> void :
	_boot_ms = Time.get_ticks_msec()
	_last_tick_ms = _boot_ms
	_set_user()
	var build: = BuildStamp.tag()
	var locked: Variant = game.get("locked")
	_sdk.call("set_tags", {
		"build": build if build != "" else "source", 
		"batch": BuildStamp.BATCH if BuildStamp.BATCH != "" else "none", 
		"locked": str(locked == true), 
		"demo": str(OS.has_feature("demo")), 
		"renderer": Quality.renderer_label(), 
		"display": DisplayServer.get_name(), 
		"net_role": _net_role(), 


		"editor": str(OS.has_feature("editor")), 


		"metrics": ("all" if ReportBudget.one_in() == 1 else "sampled") if ReportBudget.metrics_wanted() else "off", 


		"errors": "once" if ReportBudget.lean_demo() else "all", 


		"prepass": "off" if DepthPrepass.off else "on", 



		"render_thread": RenderThread.tag(), 


		"card_mb": str(CardMemory.mb()), 


		"gfx_fallback": "on" if load("res://scripts/core/graphics_fallback.gd").active() else "off", 

		"lost_card": load("res://scripts/core/lost_card.gd").tag(), 
	})
	if ReportBudget.one_in() > 1 and ReportBudget.metrics_wanted():


		_sdk.call("set_attribute", "metrics.one_in", ReportBudget.one_in())




	for k in machine_info():
		_sdk.call("set_attribute", "pc." + String(k), machine_info()[k])
	_context()



func _set_user() -> void :
	var u: Object = ClassDB.instantiate("SentryUser")
	if u == null:
		return
	u.set("id", _anon_id())
	if _tester != "":
		u.set("username", _tester)



	_sdk.call("set_user", u)



	_sdk.call("set_tags", {"tester": _tester if _tester != "" else _anon_id()})



static func _anon_id() -> String:
	return "t-" + OS.get_unique_id().sha256_text().substr(0, 12)


static func _net_role() -> String:
	if Net.role == Net.Role.HOST:
		return "host"
	if Net.role == Net.Role.CLIENT:
		return "joiner"
	return "solo"





static func _frame_numbers() -> Dictionary:
	return {
		"fps": Engine.get_frames_per_second(), 
		"process_ms": Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 
		"physics_ms": FramePacer.physics_ms(), 
		"objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)), 
	}



func _context() -> void :
	var now: = Time.get_ticks_msec()
	var c: = {
		"phase": "match" if _in_match else "menu", 
		"state": _last_state, 
		"state_age_s": (now - _last_state_ms) / 1000 if _last_state != "" else -1, 
		"hitches": _hitches, 
	}
	if _in_match:
		c["match_s"] = (now - _match_ms) / 1000
	c.merge(_frame_numbers())
	_sdk.call("set_context", "defilade", c)
	_picture_tags()







var _picture_was: = ""


func _picture_tags() -> void :
	if game == null or not is_instance_valid(game):
		return
	var q: Variant = game.get("quality")

	if q == null or not game.is_inside_tree():
		return
	var vp: = game.get_viewport()
	var px: = Quality.target_px(vp)
	var res: = "%dx%d" % [roundi(px.x * vp.scaling_3d_scale), roundi(px.y * vp.scaling_3d_scale)]
	var win: = "fullscreen" if WindowKeeper.is_full(game.get_window().mode) else "windowed"
	var preset: = String(q.call("label"))
	var now: = preset + "|" + res + "|" + win
	if now == _picture_was:
		return
	_picture_was = now
	_sdk.call("set_tags", {"preset": preset, "res3d": res, "window": win})


func _ready() -> void :
	_testing = UserArgs.args.has("--reporttest")
	if hang_place_on:
		threaded = RenderThread.running() == RenderThread.SEPARATE
		_rt_answer_cb = Callable(SentryReport, &"_rt_answer")
		var end: = FrameEnd.new()
		end.name = "FrameEnd"
		add_child(end)
	get_tree().physics_frame.connect(_mark_physics)
	get_tree().process_frame.connect(_mark_process)
	RenderingServer.frame_pre_draw.connect(_mark_draw)


	if not (hang_place_on and threaded):
		RenderingServer.frame_post_draw.connect(_mark_after_draw)
	_thread = Thread.new()
	_thread.start(_watch)








static var focus_words: bool = not UserArgs.args.has("--oldhangfocus")
static var unfocused: = false


func _notification(what: int) -> void :
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		unfocused = true
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		unfocused = false


func _mark_physics() -> void :
	mark = MARK_PHYSICS


func _mark_process() -> void :
	mark = MARK_PROCESS


func _mark_draw() -> void :
	mark = MARK_DRAW


func _mark_after_draw() -> void :
	mark = MARK_AFTER_DRAW






class FrameEnd extends Node:
	func _ready() -> void :
		process_mode = Node.PROCESS_MODE_ALWAYS
		process_priority = 2147483647
		process_physics_priority = 2147483647

	func _physics_process(_delta: float) -> void :
		SentryReport.mark = SentryReport.MARK_PHYSICS_DONE
		_physics_flushed.call_deferred()

	func _process(_delta: float) -> void :
		SentryReport.mark = SentryReport.MARK_PROCESS_DONE
		_frame_flushed.call_deferred()

	func _physics_flushed() -> void :
		SentryReport.mark = SentryReport.MARK_PHYSICS_FLUSHED

	func _frame_flushed() -> void :
		SentryReport.mark = SentryReport.MARK_FRAME_DONE



static func _rt_answer() -> void :
	rt_answers += 1






func _drawing_thread() -> String:
	var seen: = rt_answers
	RenderingServer.call_on_render_thread(_rt_answer_cb)
	var t0: = Time.get_ticks_msec()
	while rt_answers == seen and Time.get_ticks_msec() - t0 < RT_LOOK_MS:
		OS.delay_msec(20)
	return "keeping up" if rt_answers != seen else "stuck"


func _exit_tree() -> void :
	_stop = true
	if _thread != null and _thread.is_started():
		_thread.wait_to_finish()
	_thread = null


func _process(delta: float) -> void :
	if building and build_seen_frame:
		_built_ms = Time.get_ticks_msec()
	building = false
	var was_ms: = _last_tick_ms
	_last_tick_ms = Time.get_ticks_msec()
	if was_ms > 0 and _last_tick_ms - was_ms >= hang_ms:
		_long_gap_ms = _last_tick_ms - was_ms
	if _hang_sent and not _hang_told:


		_hang_told = true
		var over: = {"hitches": _hitches}
		if hang_place_on:
			over["hang_s"] = snappedf(float(maxi(_long_gap_ms, _last_tick_ms - was_ms)) / 1000.0, 0.1)
		_long_gap_ms = 0
		_auto.call("warn", "hang over, the frame came back", [], over)
	if _testing:
		_test_tick()
	if not _metrics_done:
		_metrics_rule()
	_t += delta
	if _t < CONTEXT_S:
		return


	var idle: = true
	if game != null and is_instance_valid(game) and game.has_method(&"_idle_frame_ok"):
		idle = bool(game.call(&"_idle_frame_ok", delta))
	if not idle and _t < CONTEXT_S * 2.0:
		return
	_t = 0.0
	_context()







func _metrics_rule() -> void :
	if ReportBudget.metrics_wanted():
		_metrics_done = true
		return
	for c in get_tree().root.get_children(true):
		if c.get_class() == "SentryAutoMetrics":
			c.process_mode = Node.PROCESS_MODE_DISABLED
			_metrics_done = true
			var who: = "a demo build sends none"
			if ReportBudget.public_build() or UserArgs.args.has("--olddemometrics"):
				who = "%s sends them from one in %d" % [
					"the Early Access build" if ReportBudget.public_build() else "a demo build", ReportBudget.one_in()]
			print("[report] frame metrics off on this install (%s)" % who)
			return
	if Time.get_ticks_msec() - _boot_ms > METRICS_LOOK_MS:
		_metrics_done = true





static func crumb(tag: String, text: String) -> void :
	if not on or CRUMB_SKIP.has(tag):
		return



	var b: Variant = ClassDB.class_call_static("SentryBreadcrumb", "create", text)
	if b == null:
		return
	b.set("category", tag.to_lower())
	_sdk.call("add_breadcrumb", b)




static func steam_gate(word: String, shut: bool, why: String) -> void :
	if not on or _sdk == null:
		return
	_sdk.call("set_tags", {"steam": word})


	var lines: Object = _log if ReportBudget.lean_demo() and _log != null else _auto
	if shut and lines != null:
		lines.call("warn", "steam gate shut: %s", [why], {"steam": word})

	elif why != "" and lines != null:
		lines.call("warn", "steam gate passed: %s", [why], {"steam": word})




static func hitch(ms: float, why: String, extra: = {}) -> void :
	if on and _me != null:
		_me._hitch(ms, why, extra)



func _hitch(ms: float, why: String, extra: = {}) -> void :
	_worst = maxf(_worst, ms)
	if why != "":
		_hitch_load += 1
		return
	_hitches += 1
	var now: = Time.get_ticks_msec()
	_hitch_stamps.append(now)
	while _hitch_stamps.size() > 0 and now - _hitch_stamps[0] > BURST_MS:
		_hitch_stamps.pop_front()


	if _hitch_stamps.size() > BURST_N or _hitch_lines >= HITCH_CAP:
		return
	_hitch_lines += 1
	var attrs: = {"frame_ms": ms, "hitches": _hitches, "phase": "match" if _in_match else "menu"}
	if _in_match:
		attrs["match_s"] = (now - _match_ms) / 1000
	attrs.merge(_frame_numbers())
	attrs.merge(extra)
	if _last_state != "":
		attrs["state"] = _last_state
	_auto.call("warn", "hitch %d ms", [int(ms)], attrs)






const CHAT_CAP: = 600
static var _chat_lines: = 0


static func chat_line(who: String, side: int, text: String, attrs: Dictionary) -> void :

	if not on or _log == null or _chat_lines >= CHAT_CAP or ReportBudget.public_build():
		return
	_chat_lines += 1
	var a: = attrs.duplicate()
	a["side"] = side
	a["who"] = who

	_log.call("info", "chat %s%s: %s", [who, " (team)" if str(a.get("channel", "")) == "team" else "", text], a)



static func state(words: String, fps: float, worst: float, slow: int) -> void :
	if on and _me != null:
		_me._state(words, fps, worst, slow)


func _state(words: String, fps: float, worst: float, slow: int) -> void :
	_last_state = words
	_last_state_ms = Time.get_ticks_msec()
	_fps.append(fps)
	_slow += slow
	_worst = maxf(_worst, worst)
	_auto.call("info", "state %s", [words], {"fps": fps, "worst_ms": worst, "slow": slow, 
		"match_s": (_last_state_ms - _match_ms) / 1000 if _in_match else -1})



static func match_started(words: String) -> void :
	if on and _me != null:
		_me._match_started(words)


func _match_started(words: String) -> void :
	_in_match = true
	_match_ms = Time.get_ticks_msec()
	_hitches = 0
	_hitch_lines = 0
	_hitch_load = 0
	_hitch_stamps.clear()
	_worst = 0.0
	_slow = 0
	_fps.clear()
	_last_state = ""
	var tags: = {"net_role": _net_role()}
	var c: Variant = game.get("cfg") if game != null and is_instance_valid(game) else null
	if c != null:
		tags["mode"] = c.mode_word()
		tags["layout"] = String(MatchConfig.LAYOUT_NAME[clampi(int(c.layout), 0, MatchConfig.LAYOUT_NAME.size() - 1)])
		tags["style"] = String(MatchConfig.STYLE_NAME[clampi(int(c.style), 0, MatchConfig.STYLE_NAME.size() - 1)])
		tags["size"] = String(c.scale_label())
		tags["seed"] = str(int(c.map_seed))
		tags["versus"] = str(bool(c.versus))

		if int(c.mode) == MatchConfig.Mode.RTS:
			tags["rules"] = "CONQUEST" if int(c.rts_rules) == MatchConfig.RtsRules.CONQUEST else "LEGACY"
			tags["ai"] = AiGeneralPick.of(c)
	_sdk.call("set_tags", tags)



	for k in ["mode", "layout", "style", "size", "rules", "ai"]:
		if tags.has(k):
			_sdk.call("set_attribute", "match." + k, tags[k])
	var q: Variant = game.get("quality") if game != null and is_instance_valid(game) else null
	if q != null:
		_sdk.call("set_attribute", "pc.preset", String(Quality.PRESET_NAME[clampi(int(q.preset), 0, Quality.PRESET_NAME.size() - 1)]))
	_auto.call("info", "match start %s", [words], {})
	_context()


	if game != null and is_instance_valid(game) and game is Game:
		FieldProfile.start(game as Game)



static func set_preset(preset: int) -> void :
	if on and _sdk != null:
		_sdk.call("set_attribute", "pc.preset", String(Quality.PRESET_NAME[clampi(preset, 0, Quality.PRESET_NAME.size() - 1)]))


static var _machine: = {}



static func machine_info() -> Dictionary:
	if not _machine.is_empty():
		return _machine
	var drv: = OS.get_video_adapter_driver_info()
	var mem: = OS.get_memory_info()
	var scr: = DisplayServer.screen_get_size() if DisplayServer.get_name() != "headless" else Vector2i.ZERO
	_machine = {
		"cpu": OS.get_processor_name(), "cores": OS.get_processor_count(), 
		"gpu": RenderingServer.get_video_adapter_name(), "gpu_vendor": RenderingServer.get_video_adapter_vendor(), 
		"driver": " ".join(drv) if not drv.is_empty() else "", "api": RenderingServer.get_video_adapter_api_version(), 
		"ram_gb": roundi(float(mem.get("physical", 0)) / 1073741800.0), "os": "%s %s" % [OS.get_name(), OS.get_version()], 
		"renderer": Quality.renderer_label(), "screen": "%dx%d" % [scr.x, scr.y], 
		"refresh": roundi(DisplayServer.screen_get_refresh_rate()) if DisplayServer.get_name() != "headless" else 0, 



		"engine": String(Engine.get_version_info().get("build", "")), 
		"draw_thread": "game" if RenderingServer.is_on_render_thread() else "own", 
		"fps60": "plain" if OS.get_environment("DEFILADE_PLAIN").strip_edges() == "1" else ("on" if PoseCrew.on else "off"), 


		"tick_crew": "on" if TickCrew.on else "off", 

		"mp_crew": "on" if (TickCrew.mp_on or PoseCrew.mp_on) else "off", 
	}
	return _machine






static func bench(words: String, attrs: Dictionary) -> bool:
	if not on or _me == null or _log == null:
		return false
	_log.call("info", "bench result %s", [words], attrs)
	return true




static func field_sample(words: String, attrs: Dictionary) -> bool:
	if not on or _me == null or _log == null:
		return false
	_log.call("info", "field %s", [words], attrs)
	return true




static func bench_line(kind: String, words: String, attrs: Dictionary) -> bool:
	if not on or _me == null or _log == null:
		return false
	_log.call("info", "bench %s %s", [kind, words], attrs)
	return true





static func lab_line(kind: String, words: String, attrs: Dictionary) -> bool:
	if not on or _me == null or _log == null:
		return false
	_log.call("info", "lab %s %s", [kind, words], attrs)
	return true



static func match_over(verdict: String, clock: String) -> void :
	if on and _me != null:
		_me._match_over(verdict, clock)


func _match_over(verdict: String, clock: String) -> void :
	if not _in_match:
		return
	_in_match = false
	var med: = 0.0
	if _fps.size() > 0:
		var s: = _fps.duplicate()
		s.sort()
		med = s[s.size() / 2]
	_auto.call("info", "match over %s after %s", [verdict, clock], {
		"verdict": verdict, "clock": clock, 
		"seconds": (Time.get_ticks_msec() - _match_ms) / 1000, 
		"hitches": _hitches, "hitch_lines": _hitch_lines, "load_hitches": _hitch_load, 
		"worst_ms": _worst, "slow": _slow, "fps_median": med, "states": _fps.size()})
	_context()












static func send_report(words: String, paths: Array = [], shot: Image = null) -> bool:
	if not on or _me == null:
		return false
	var fb: Object = ClassDB.instantiate("SentryFeedback")
	if fb == null:
		return false
	fb.set("message", words)
	if _me._tester != "":
		fb.set("name", _me._tester)
	var files: Array = []
	var shot_bytes: = PackedByteArray()
	var with_files: = ReportBudget.report_files()
	if with_files:
		if PlayLog.on and PlayLog.path != "":
			PlayLog.flush_now()
			files.append(PlayLog.path)
		for p in paths:
			files.append(String(p))
		files = ReportBudget.pack(files)
		shot_bytes = ReportBudget.shot_jpg(shot)
	ReportBudget.dress_report(with_files)
	var inner: = func(scope: Object) -> void :
		for p in files:
			if FileAccess.file_exists(p):
				var a: Variant = ClassDB.class_call_static("SentryAttachment", "create_with_path", p)
				if a != null:
					scope.call("add_attachment", a)
		if not shot_bytes.is_empty():
			var pic: Variant = ClassDB.class_call_static("SentryAttachment", "create_with_bytes", shot_bytes, "screenshot.jpg")
			if pic != null:
				pic.set("content_type", "image/jpeg")
				scope.call("add_attachment", pic)
		_sdk.call("capture_feedback", fb)
	_sdk.call("with_scope", inner)
	PlayLog.note("REPORT", "sent to RBGames%s: %s" % [(" (%.2f MB)" % (ReportBudget.last_bytes / 1048576.0))
		if with_files else " (words only)", words.left(80)])
	return true








func _watch() -> void :
	while not _stop:
		OS.delay_msec(500)
		if _stop:
			continue
		ReportBudget.tick()
		if _hang_sent:
			continue
		if building:
			_last_tick_ms = Time.get_ticks_msec()
			_built_ms = _last_tick_ms
			continue
		var now: = Time.get_ticks_msec()
		var gap: = now - _last_tick_ms
		if gap < hang_ms:
			continue
		if not test_watchdog:
			if now - _boot_ms < ARM_MS or not _in_match or now - _match_ms < 20000:
				continue


		var m: = mark
		var last: = _last_tick_ms
		var at: String = MARK_WORDS[clampi(m, 0, MARK_WORDS.size() - 1)]
		var drawing: = ""
		if hang_place_on:
			drawing = "none"
			if threaded:
				if m == MARK_DRAW:
					at = AT_BETWEEN
				drawing = _drawing_thread()
				if drawing == "stuck" and m == MARK_FRAME_DONE:
					at = AT_DRAWING_WAIT
		_hang_sent = true
		var words: = "hang: %d s without a frame" % (gap / 1000)
		if hang_words_split and _built_ms > 0 and last - _built_ms < BUILT_MS:
			words += " while the match was built"
		elif build_seen_frame and preset_switch_ms > 0 and last - preset_switch_ms < 15000:
			words += " after the preset was changed"
		elif focus_words and unfocused:
			words += " with the window out of focus"
		elif at == AT_DRAWING_WAIT:
			words += " " + AT_DRAWING_WAIT
		PlayLog.note("HANG", "%s, in %s%s" % [words, at, ("; the drawing thread %s" % drawing) if drawing != "" else ""])
		ReportBudget.tail_next()
		var tags: = {"stalled_in": at}
		if drawing != "":
			tags["drawing_thread"] = drawing
		_sdk.call("set_tags", tags)
		_sdk.call("capture_message", words, LEVEL_ERROR)




func _test_tick() -> void :
	var s: = float(Time.get_ticks_msec() - _boot_ms) / 1000.0
	if _test_step == 0 and s > 2.0:
		_test_step = 1
		push_warning("REPORT TEST: a warning")
		push_error("REPORT TEST: an error")
		print("[report] test: a warning and an error")
	elif _test_step == 1 and s > 2.4 and _test_storm < 7:




		_test_storm += 1
		push_error("REPORT TEST: storm %d of 7" % _test_storm)
		if _test_storm == 7:
			print("[report] test: one error seven times (five go, the first with the log's tail)")
	elif _test_step == 1 and s > 3.0:
		_test_step = 2
		_hitch(180.0, "")
		_state("REPORT TEST state  |  55 fps, worst 180 ms, 3 slow", 55.0, 180.0, 3)
		print("[report] test: a hitch and a state line")
	elif _test_step == 2 and s > 4.0:
		_test_step = 3
		_sdk.call("capture_message", "REPORT TEST: a message", LEVEL_INFO)
		print("[report] test: a message")
	elif _test_step == 3 and s > 5.0:
		_test_step = 4
		var shot: Image = null
		if DisplayServer.get_name() != "headless":
			shot = get_viewport().get_texture().get_image()
		send_report("REPORT TEST: a bug report from --reporttest", Array(PlayLog.record_paths()), shot)
		print("[report] test: a bug report%s" % (" with a screenshot" if shot != null else ""))
	elif _test_step == 4 and s > 6.0:
		_test_step = 5
		if UserArgs.args.has("--reportcrash"):
			print("[report] test: crashing on purpose")
			OS.crash("REPORT TEST: crash")
		elif UserArgs.args.has("--reporthang"):
			test_watchdog = true
			print("[report] test: stalling 9.5 s")
			OS.delay_msec(9500)
		else:
			print("[report] test: done; quitting flushes what is queued")
