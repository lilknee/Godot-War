class_name PlayLog
extends Node























































const AI_SUPPLY: = preload("res://scripts/logistics/ai_supply.gd")
const DIR: = "user://play_logs"
const KEEP: = 30

const FLUSH_S: = 1.0

const STATE_S: = 15.0

const HITCH_MS: = 100.0

const SLOW_MS: = 33.4







static var hitch_shaders: bool = not UserArgs.args.has("--oldhitchline")


const BURST_S: = 0.4

const DRAG_PX: = 7.0


const LINE_MAX: = 480
const FILE_MAX: = 64 * 1024 * 1024


static var on: = false


var _shaders_at: = PackedInt64Array([-1, -1, -1])
var _shaders_new: = PackedInt64Array([0, 0, 0])


static var path: = ""
static var _me: PlayLog = null
static var _mutex: = Mutex.new()
static var _lines: = PackedStringArray()
static var _t0: = 0

static var _urgent: = false


static var _ip: = RegEx.create_from_string("\\b\\d{1,3}(?:\\.\\d{1,3}){3}\\b")

static var _last: = ""
static var _repeats: = 0

var game: Node = null
var _file: FileAccess = null
var _logger: EngineLog = null
var _written: = 0
var _full: = false
var _flush_t: = 0.0
var _state_t: = 0.0

var _frames: = 0
var _span: = 0.0
var _worst: = 0.0
var _slow: = 0


var _cost_us: = 0

var _down: = {}

var _burst: = ""
var _burst_n: = 0
var _burst_t: = 0
var _typed: = 0

var _phase: = ""
var _arena_id: = 0
var _match_us: = 0
var _supply_id: = 0
var _seen: = {}
var _last_supply: = {}
var _session_id: = 0
var _pause_id: = 0
var _menu_id: = 0

var _record: MatchRecord = null
var _records: = PackedStringArray()
var _match_n: = 0
var _marks: = 0

var _record_over: = 0

var _toast: Label = null
var _toast_t: = 0.0





var _note_layer: CanvasLayer = null
var _note_edit: LineEdit = null
var _note_mark: = 0


static var typing: = false



const KEEP_RECORDS: = 30



const SOURCE_REPORTS: = "res://_source/records/reports"




static func start(g: Node) -> void :
	if _me != null or UserArgs.args.has("--noplaylog"):
		return
	if not (bool(g.get("locked")) or UserArgs.args.has("--playlog")):
		return
	var n: = PlayLog.new()
	n.name = "PlayLog"
	n.game = g
	if not n._open():
		n.free()
		return
	_me = n






	var tree: = g.get_tree()
	var attach: = func() -> void :
		if is_instance_valid(n) and not n.is_inside_tree():
			tree.root.add_child(n)
	tree.process_frame.connect(attach, CONNECT_ONE_SHOT)




static func note(tag: String, text: String) -> void :
	if not on:
		return
	var body: = "%-8s %s" % [tag, scrub(text.replace("\n", " | "))]
	var stamp: = _clock(Time.get_ticks_usec() - _t0)
	_mutex.lock()
	if body == _last:
		_repeats += 1
	else:
		if _repeats > 0:
			_lines.append("%s  %-8s (the line before, %d more times)" % [stamp, "REPEAT", _repeats])
		_repeats = 0
		_last = body
		var line: = stamp + "  " + body
		if line.length() > LINE_MAX:
			line = line.left(LINE_MAX - 1) + "…"
		_lines.append(line)
	_mutex.unlock()
	if SentryReport.on:
		SentryReport.crumb(tag, text)


	if SteamClips.live:
		SteamClips.heard(tag, text)




static func scrub(s: String) -> String:
	if s.count(".") < 3:
		return s
	return _ip.sub(s, "x.x.x.x", true)



static func folder() -> String:
	return ProjectSettings.globalize_path(DIR)



static func _clock(us: int) -> String:
	var ms: = us / 1000
	return "%d:%02d:%02d.%03d" % [ms / 3600000, (ms / 60000) % 60, (ms / 1000) % 60, ms % 1000]




func _open() -> bool:
	DirAccess.make_dir_recursive_absolute(DIR)
	_prune()
	var d: = Time.get_datetime_dict_from_system()
	var stamp: = "%04d-%02d-%02d_%02d-%02d-%02d" % [d.year, d.month, d.day, d.hour, d.minute, d.second]
	path = "%s/play_%s.log" % [DIR, stamp]
	_file = FileAccess.open(path, FileAccess.WRITE)
	if _file == null:
		return false
	_t0 = Time.get_ticks_usec()
	on = true
	_header()
	_logger = EngineLog.new()
	OS.add_logger(_logger)
	_flush()
	return true




func _prune() -> void :
	var da: = DirAccess.open(DIR)
	if da == null:
		return
	var logs: Array[String] = []
	var recs: Array[String] = []
	for f in da.get_files():
		if f.begins_with("play_") and f.ends_with(".log"):
			logs.append(f)
		elif f.begins_with("rec_") and f.ends_with(".jsonl"):
			recs.append(f)
	logs.sort()
	while logs.size() >= KEEP:
		da.remove(logs.pop_front())
	recs.sort()
	while recs.size() >= KEEP_RECORDS:
		da.remove(recs.pop_front())


func _header() -> void :
	var mem: Dictionary = OS.get_memory_info()
	var gb: = float(mem.get("physical", -1)) / 1073741800.0
	var scr: = DisplayServer.screen_get_size()
	var win: = DisplayServer.window_get_size()
	_mutex.lock()
	_lines.append("DEFILADE PLAY LOG")
	_lines.append("started   %s" % Time.get_datetime_string_from_system(false, true))
	_lines.append("build     %s" % BuildStamp.label())
	_lines.append("machine   %s %s  |  %s  |  %d threads  |  %s" % [OS.get_name(), 
		OS.get_version(), OS.get_processor_name(), OS.get_processor_count(), 
		("%.1f GB" % gb) if gb > 0.0 else "memory unknown"])
	_lines.append("gpu       %s  |  %s  |  %s  |  api %s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_vendor(), 
		Quality.renderer_label(), RenderingServer.get_video_adapter_api_version()])
	_lines.append("screen    %dx%d at %.0f Hz  |  window %dx%d" % [scr.x, scr.y, 
		DisplayServer.screen_get_refresh_rate(), win.x, win.y])
	_lines.append("locale    %s" % OS.get_locale())
	_lines.append("args      %s" % " ".join(OS.get_cmdline_user_args()))
	_lines.append("file      %s" % ProjectSettings.globalize_path(path))
	_lines.append("")
	_lines.append("Times are hours:minutes:seconds since the game started. A CLICK is a press:")
	_lines.append("L/R/M the button, x,y on the screen, then what was under it -- a menu row or card")
	_lines.append("(ui ...), or on the map what stood there, the ground's x,z and what was held.")
	_lines.append("")
	_mutex.unlock()




func _flush() -> void :
	if _file == null:
		return
	_settle()
	_write_job(_take())












func _flush_async() -> void :
	if _file == null:
		return
	if old_write:
		_flush()
		return
	if _writing >= 0:
		if not WorkerThreadPool.is_task_completed(_writing):
			return
		WorkerThreadPool.wait_for_task_completion(_writing)
		_writing = -1
	var job: = _take()
	if String(job.log) == "" and String(job.rec) == "":
		return
	_writing = WorkerThreadPool.add_task(_write_job.bind(job), false, "play log")



func _settle() -> void :
	if _writing >= 0:
		WorkerThreadPool.wait_for_task_completion(_writing)
		_writing = -1




func _take() -> Dictionary:
	_mutex.lock()


	if _repeats > 0:
		_lines.append("%s  %-8s (the line before, %d more times)"
			%[_clock(Time.get_ticks_usec() - _t0), "REPEAT", _repeats])
		_repeats = 0
	var out: = _lines
	_lines = PackedStringArray()
	_mutex.unlock()
	var rec: = ""
	var rf: FileAccess = null
	if _record != null:
		rec = _record.take()
		rf = _record.file()
	var s: = ""
	if not out.is_empty() and not _full:
		s = "\n".join(out) + "\n"
		if _written + s.length() > FILE_MAX:
			s = """%s  %-8s the log is full (%d MB); nothing more is written
""" %[_clock(Time.get_ticks_usec() - _t0), "LOG", FILE_MAX / 1048576]
			_full = true
		_written += s.length()
	return {"log": s, "rec": rec, "rf": rf}





func _write_job(job: Dictionary) -> void :
	var s: String = job.log
	var rec: String = job.rec
	var rf: FileAccess = job.rf
	if slow_ms > 0:
		OS.delay_msec(slow_ms)
	if rec != "" and rf != null:
		rf.store_string(rec)
		rf.flush()
	if s != "" and _file != null:
		_file.store_string(s)
		_file.flush()



var _writing: = -1
static var old_write: bool = UserArgs.args.has("--oldlogwrite")


static var slow_ms: int = _arg_int("--logslow=")


static func _arg_int(prefix: String) -> int:
	for a in UserArgs.args:
		if String(a).begins_with(prefix):
			return int(String(a).substr(prefix.length()))
	return 0





func _close(why: String) -> void :
	if _file == null:
		return
	note("LOG", why)
	if _logger != null:
		OS.remove_logger(_logger)
		_logger = null
	on = false
	_flush()
	_end_record()
	_file.close()
	_file = null
	if _me == self:
		_me = null


func _exit_tree() -> void :
	_close("closed")


func _notification(what: int) -> void :
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			note("WINDOW", "lost focus")
		NOTIFICATION_APPLICATION_FOCUS_IN:
			note("WINDOW", "got focus back")
		NOTIFICATION_WM_CLOSE_REQUEST:
			note("WINDOW", "closed by the player")
			_flush()
		NOTIFICATION_CRASH:
			note("CRASH", "the engine is crashing; its own report is in godot.log beside this folder")
			_flush()
		NOTIFICATION_PREDELETE:
			_close("closed")


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_viewport().size_changed.connect(_on_resized)




func _unhandled_key_input(_e: InputEvent) -> void :
	if typing:
		get_viewport().set_input_as_handled()




static var resize_guard: bool = not UserArgs.args.has("--oldhudexit")


func _on_resized() -> void :
	if resize_guard and not is_inside_tree():
		return
	var s: = get_viewport().get_visible_rect().size
	note("WINDOW", "size %dx%d%s" % [s.x, s.y, 
		"  fullscreen" if DisplayServer.window_get_mode() >= DisplayServer.WINDOW_MODE_FULLSCREEN else ""])




func _process(delta: float) -> void :
	var ms: = delta * 1000.0
	_frames += 1
	_span += delta
	_worst = maxf(_worst, ms)
	if ms > SLOW_MS:
		_slow += 1
	if hitch_shaders:
		_read_shaders()
	if ms > HITCH_MS:
		var why: = _hitch_note()
		note("HITCH", "%.0f ms frame%s%s" % [ms, why, _shaders_said()])
		if SentryReport.on:
			SentryReport.hitch(ms, why, _shaders_attrs())
	if _burst_n > 0 and Time.get_ticks_msec() - _burst_t > int(BURST_S * 1000.0):
		_end_burst()
	if _toast_t > 0.0 and _toast != null:
		_toast_t -= delta
		_toast.modulate.a = clampf(_toast_t / 0.6, 0.0, 1.0)
		if _toast_t <= 0.0:
			_toast.visible = false
	_flush_t += delta
	_state_t += delta
	if _flush_t < FLUSH_S and not _urgent:
		return


	var idle: = true
	if game != null and is_instance_valid(game) and game.has_method(&"_idle_frame_ok"):
		idle = bool(game.call(&"_idle_frame_ok", delta))
	if not idle and _flush_t < FLUSH_S * 2.0:
		return
	_flush_t = 0.0
	_urgent = false
	var t0: = Time.get_ticks_usec()
	_housekeep()
	_flush_async()
	_cost_us = maxi(_cost_us, Time.get_ticks_usec() - t0)



func _read_shaders() -> void :
	var now: = PackedInt64Array([int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW)), 
		int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE))
			+ int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_MESH)), 
		int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_CANVAS))])
	for i in 3:
		_shaders_new[i] = now[i] - _shaders_at[i] if _shaders_at[i] >= 0 else 0
	_shaders_at = now



func _shaders_said() -> String:
	if not hitch_shaders or (_shaders_new[0] <= 0 and _shaders_new[1] <= 0 and _shaders_new[2] <= 0):
		return ""
	var parts: Array = []
	if _shaders_new[0] > 0:
		parts.append("%d on the spot" % _shaders_new[0])
	if _shaders_new[1] > 0:
		parts.append("%d ahead" % _shaders_new[1])
	if _shaders_new[2] > 0:
		parts.append("%d 2D" % _shaders_new[2])
	return "  · shaders built: %s" % ", ".join(parts)


func _shaders_attrs() -> Dictionary:
	if not hitch_shaders:
		return {}
	return {"shaders_spot": _shaders_new[0], "shaders_ahead": _shaders_new[1], "shaders_2d": _shaders_new[2]}





func _hitch_note() -> String:
	if game == null or not is_instance_valid(game):
		return ""
	var a = game.get("arena")
	if a == null or not is_instance_valid(a) or a.get_instance_id() != _arena_id:
		return "  (loading)"
	if Time.get_ticks_usec() - _match_us < 4000000:
		return "  (a match starting)"
	return ""




func _input(e: InputEvent) -> void :

	if typing and e is InputEventKey and (e as InputEventKey).pressed\
	and (e as InputEventKey).keycode == KEY_ESCAPE:
		_close_note()
		get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseButton:
		_mouse(e as InputEventMouseButton)
	elif e is InputEventKey:
		_key(e as InputEventKey)
	elif e is InputEventMagnifyGesture:
		_count_burst("PINCH")
	elif e is InputEventPanGesture:
		_count_burst("PAN (trackpad)")


func _mouse(e: InputEventMouseButton) -> void :
	var b: = e.button_index
	if b in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, 
			MOUSE_BUTTON_WHEEL_RIGHT]:
		if e.pressed:
			_count_burst("WHEEL " + ["UP", "DOWN", "LEFT", "RIGHT"][b - MOUSE_BUTTON_WHEEL_UP])
		return
	var name: = _button_name(b)
	if e.pressed:
		_end_burst()
		_down[b] = e.position
		note("CLICK", "%s%s%s at %d,%d  %s" % [name, " double" if e.double_click else "", 
			_mods(e), roundi(e.position.x), roundi(e.position.y), _under()])
	elif _down.has(b):
		var from: Vector2 = _down[b]
		_down.erase(b)
		if from.distance_to(e.position) >= DRAG_PX:
			note("DRAG", "%s from %d,%d to %d,%d  %s" % [name, roundi(from.x), roundi(from.y), 
				roundi(e.position.x), roundi(e.position.y), _under()])


func _key(e: InputEventKey) -> void :
	if not e.pressed or e.echo:
		return
	var focus: = get_viewport().gui_get_focus_owner()
	var typing: = focus is LineEdit or focus is TextEdit
	if typing and not (e.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE, KEY_TAB]):
		_typed += 1
		return
	if not typing and (_mark_key(e) or _rec_key(e)):
		get_viewport().set_input_as_handled()
		return
	_end_burst()
	var words: = e.as_text_keycode() if e.keycode != KEY_NONE else e.as_text_physical_keycode()
	if typing and _typed > 0:
		words += "  (after typing %d keys)" % _typed
		_typed = 0
	elif focus != null and e.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		words += "  on ui " + ui_words(focus)
	note("KEY", words)


func _count_burst(what: String) -> void :
	if what != _burst:
		_end_burst()
		_burst = what
	_burst_n += 1
	_burst_t = Time.get_ticks_msec()


func _end_burst() -> void :
	if _burst_n > 0:
		note("SCROLL", "%s x%d" % [_burst, _burst_n])
	_burst = ""
	_burst_n = 0


static func _button_name(b: int) -> String:
	match b:
		MOUSE_BUTTON_LEFT:
			return "L"
		MOUSE_BUTTON_RIGHT:
			return "R"
		MOUSE_BUTTON_MIDDLE:
			return "M"
		MOUSE_BUTTON_XBUTTON1:
			return "X1"
		MOUSE_BUTTON_XBUTTON2:
			return "X2"
	return "B%d" % b


static func _mods(e: InputEventWithModifiers) -> String:
	var s: = ""
	if e.shift_pressed:
		s += "+shift"
	if e.ctrl_pressed:
		s += "+ctrl"
	if e.alt_pressed:
		s += "+alt"
	if e.meta_pressed:
		s += "+cmd"
	return (" " + s) if s != "" else ""





func _under() -> String:
	var c: = get_viewport().gui_get_hovered_control()
	if c != null and c.is_visible_in_tree():
		return "ui " + ui_words(c)
	if game == null or not is_instance_valid(game):
		return ""
	var cl = game.get("command")
	if cl == null or not is_instance_valid(cl) or game.get("arena") == null:
		return "map"
	var parts: = PackedStringArray()


	var o = cl.hover_target() if not bool(cl.spectating) else null
	if o != null:
		parts.append("on " + thing(o))
	var g: Vector3 = cl._ground_under_mouse()
	if g != Vector3.INF:
		parts.append("ground %.1f,%.1f" % [g.x, g.z])
	var held: = _held(cl)
	if held != "":
		parts.append(held)
	return "  ".join(parts)


func _held(cl) -> String:
	var parts: = PackedStringArray()
	var men: int = (cl.selected_men as Array).size()
	var hulls: int = (cl.selected_vehicles as Array).size()
	if bool(cl.squad_held):
		parts.append("section %d held" % (int(cl.selected) + 1))
	if men > 0:
		parts.append("%d men held" % men if men != 1 else "1 man held")
	if hulls > 0:
		parts.append("%d hulls held" % hulls if hulls != 1 else "1 hull held")
	if cl.selected_fob != null and is_instance_valid(cl.selected_fob):
		parts.append("base held")
	if cl.selected_facility != null and is_instance_valid(cl.selected_facility):
		parts.append("%s held" % Facility.KIND_NAME[cl.selected_facility.kind])
	if bool(cl.build_mode):
		parts.append("tool %s" % CommandLayer.TOOL_NAME[clampi(int(cl.tool), 0, 
			CommandLayer.TOOL_NAME.size() - 1)])
	return "  ".join(parts)





static func ui_words(c: Control) -> String:
	var n: = String(c.name)
	if n.begins_with("Tool") and n.substr(4).is_valid_int():
		var t: = int(n.substr(4))
		if t >= 0 and t < CommandLayer.TOOL_NAME.size():
			n = "card " + String(CommandLayer.TOOL_NAME[t])
	var words: = ""


	if c.has_method("word_at"):
		words = str(c.call("word_at", c.get_local_mouse_position()))
	var at: Node = c
	for i in 4:
		if words != "":
			break
		if at is Button and (at as Button).text.strip_edges() != "":
			words = (at as Button).text


			var v = at.get_meta("value") if at.has_meta("value") else null
			if v is Label and (v as Label).text != "":
				words += " = " + (v as Label).text
			break
		if at is Label and (at as Label).text.strip_edges() != "":
			words = (at as Label).text
			break
		at = at.get_parent()
		if not (at is Control):
			break
	var owner: = ""
	var up: Node = c
	while up != null:
		var sc: = up.get_script() as Script
		if sc != null and up != c and String(sc.get_global_name()) != "":
			owner = String(sc.get_global_name())
			break
		up = up.get_parent()
	var s: = (owner + "/" if owner != "" else "") + n
	words = words.strip_edges().replace("\n", " / ")
	if words != "":
		s += " \"%s\"" % (words.left(48) + ("…" if words.length() > 48 else ""))
	return s




static func thing(o) -> String:
	if o == null or (o is Object and not is_instance_valid(o)):
		return "nothing"
	if o is SoldierBrain:
		o = (o as SoldierBrain).body
	if o is Soldier:
		var s: = o as Soldier
		var w: = "%s %s" % [side(s.team), SoldierClass.NAME[clampi(int(s.cls.kind), 0, 
			SoldierClass.NAME.size() - 1)]]
		if s.dead:
			w += " (dead)"
		elif s.downed:
			w += " (down)"
		return w
	if o is Vehicle:
		var v: = o as Vehicle
		return "%s %s%s" % [side(v.team), Vehicle.KIND_NAME[clampi(v.kind, 0, 
			Vehicle.KIND_NAME.size() - 1)], " (knocked out)" if v.dead else ""]
	if o is Fob:
		return "%s %s%s" % [side(o.team), "OUTPOST" if o.outpost != null else "FORWARD BASE", _going_up(o)]
	if o is Facility:
		return "%s %s%s" % [side(o.team), Facility.KIND_NAME[(o as Facility).kind], _going_up(o)]
	if o is Tower:
		return "%s TOWER%s" % [side(o.team), _going_up(o)]
	if o is TankPit:
		return "%s TANK PIT%s" % [side(o.team), _going_up(o)]
	if o is Object:
		var sc: = (o as Object).get_script() as Script
		if sc != null and String(sc.get_global_name()) != "":
			return String(sc.get_global_name())
		return (o as Object).get_class()
	return str(o)


static func _going_up(o: Node) -> String:
	if bool(o.get("built")):
		return ""
	var g = (o as Node).get("game")
	return "  (going up, %d%%)" % int(floor(SiteMenu.site_done(g, o) * 100.0))


static func side(team: int) -> String:
	if team >= 0 and team < Game.TEAM_NAME.size():
		return String(Game.TEAM_NAME[team])
	return "team %d" % team


static func at(n: Node) -> String:
	if n is Node3D and is_instance_valid(n):
		var p: = (n as Node3D).global_position
		return "%.0f,%.0f" % [p.x, p.z]
	return "?"






func _housekeep() -> void :
	if game == null or not is_instance_valid(game):
		return
	_watch_session()
	_watch_menus()
	SteamClips.flush()
	var arena = game.get("arena")
	var phase: = "none"
	if arena != null and is_instance_valid(arena):
		if bool(game.get("_menu_backdrop")):
			phase = "menu"
		elif bool(game.get("match_over")):
			phase = "over"
		else:
			phase = "match"

	var aid: int = arena.get_instance_id() if arena != null and is_instance_valid(arena) else 0
	if phase == "match" and aid != _arena_id:
		_seen.clear()
		_last_supply.clear()
		_supply_id = 0
		_match_us = Time.get_ticks_usec()
		_state_t = 0.0
		_frames = 0
		_span = 0.0
		_worst = 0.0
		_slow = 0
		var words: = _match_words()
		note("MATCH", "start  " + words)

		EngineLog.GFX_FALLBACK.match_started()
		if SentryReport.on:
			SentryReport.match_started(words)
		_start_record()
		SteamClips.match_started(game)
	elif phase == "over" and _phase != "over":
		var verdict: = _verdict()
		var clock: = _match_clock()
		note("MATCH", "over  %s  after %s" % [verdict, clock])
		if SentryReport.on:
			SentryReport.match_over(verdict, clock)
		_close_note()
		SteamClips.match_over(verdict, clock)

		ClipRecorder.match_over()
	elif phase == "menu" and _phase != "menu":
		note("MENU", "the front end (its own battle behind it)")
		var kept: = _record != null
		_end_record()
		_save_every(kept)
		SteamClips.menu()
		ClipRecorder.match_left()
	elif phase == "none" and _phase != "none" and _phase != "":
		note("MENU", "no match")
		var kept2: = _record != null
		_end_record()
		_save_every(kept2)
		ClipRecorder.match_left()
	_arena_id = aid
	_phase = phase
	if phase == "match" or phase == "over":
		_watch_world()


	if _record != null and (phase == "match" or (phase == "over" and _record_over < 3)):
		if phase == "over":
			_record_over += 1
		_record.tick()
	if phase == "match" and _state_t >= STATE_S:
		_state_t = 0.0
		var words: = _state_words()
		note("STATE", words)
		if SentryReport.on:
			SentryReport.state(words, float(_frames) / maxf(_span, 0.001), _worst, _slow)
		_frames = 0
		_span = 0.0
		_worst = 0.0
		_slow = 0
		_cost_us = 0


func _match_words() -> String:
	var c = game.get("cfg")
	if c == null:
		return ""
	var parts: = PackedStringArray()
	parts.append(c.mode_word())
	parts.append("%s, %s" % [MatchConfig.LAYOUT_NAME[clampi(int(c.layout), 0, 
		MatchConfig.LAYOUT_NAME.size() - 1)], MatchConfig.STYLE_NAME[clampi(int(c.style), 0, 
		MatchConfig.STYLE_NAME.size() - 1)]])
	parts.append("size " + String(c.scale_label()))
	var sides: = PackedStringArray()
	for t in int(c.teams):
		var f: = String(Faction.NAME[clampi(Game.faction_of(t), 0, Faction.NAME.size() - 1)])
		sides.append("%s%s%s" % [side(t), "" if f == side(t) else " (%s)" % f, 
			" (you)" if t == int(game.get("player_team")) and not bool(c.spectator) else ""])
	parts.append(" v ".join(sides))
	parts.append("seed %d" % int(c.map_seed))
	var how: = "single player"
	if Net.role == Net.Role.HOST:
		how = "hosting " + ("VERSUS" if bool(c.versus) else "CO-OP")
	elif Net.role == Net.Role.CLIENT:
		how = "joined " + ("VERSUS" if bool(c.versus) else "CO-OP")
	if bool(c.spectator):
		how += ", spectating"
	parts.append(how)
	var q = game.get("quality")
	if q != null:
		parts.append("graphics %s" % Quality.PRESET_NAME[clampi(int(q.preset), 0, 
			Quality.PRESET_NAME.size() - 1)])




	if c.mode == MatchConfig.Mode.RTS:
		parts.append(_rules_words(c))
		parts.append("ai %s" % AiGeneralPick.word(AiGeneralPick.of(c)))


		parts.append("ai-supply %d%%" % AI_SUPPLY.acting(game))
	return "  |  ".join(parts)



func _rules_words(c) -> String:
	var cq = RtsConquest.of(game)
	if int(c.rts_rules) == MatchConfig.RtsRules.CONQUEST:
		var n: = 0
		if cq != null and (cq.tickets as Array).size() > 0:
			n = roundi(float(cq.tickets[0]))
		return "rules CONQUEST %d" % n if n > 0 else "rules CONQUEST"
	return "rules LEGACY"


func _verdict() -> String:
	var w: = int(game.get("winner"))
	var why: = String(game.get("win_reason"))
	var who: = "nobody" if w < 0 else side(w)
	var me: = int(game.get("player_team"))
	var you: = "" if w < 0 else ("  (you won)" if w == me else "  (you lost)")
	return "%s wins%s%s" % [who, (": " + why) if why != "" else "", you]


func _match_clock() -> String:
	var s: = int(float(game.get("_round_t")))
	return "%d:%02d" % [s / 60, s % 60]





func _start_record() -> void :
	_end_record()
	if not MatchRecord.enabled or path == "":
		return
	_match_n += 1
	_record_over = 0
	var rp: = "%s/%s_%d.jsonl" % [DIR, path.get_file().get_basename().replace("play_", "rec_"), 
		_match_n]
	var r: = MatchRecord.new()
	if not r.open(game, rp):
		note("LOG", "the match record could not be opened at %s" % rp.get_file())
		return
	_record = r
	_records.append(rp)
	note("LOG", "match record %s" % rp.get_file())


func _end_record() -> void :
	_close_note()
	if _record != null:
		_settle()
		_record.close()
		_record = null





func _mark_key(e: InputEventKey) -> bool:
	if e.keycode != KEY_M or e.ctrl_pressed or e.alt_pressed or e.meta_pressed:
		return false
	var locked: = bool(game.get("locked")) if game != null and is_instance_valid(game) else false
	if e.shift_pressed == locked:
		return false
	if _phase != "match":
		return false
	if SkirmishNote.for_match(game):
		return false
	var pm = game.get("pause_menu")
	if pm != null and is_instance_valid(pm) and bool(pm.get("is_open")):
		return false
	mark()
	return true









func _rec_key(e: InputEventKey) -> bool:
	if e.keycode != KEY_R or e.shift_pressed or e.ctrl_pressed or e.alt_pressed or e.meta_pressed:
		return false
	if not ClipRecorder.enabled or not ClipShare.enabled:
		return false
	if game == null or not is_instance_valid(game) or not bool(game.get("locked")):
		return false
	if _phase != "match":
		return false
	var pm = game.get("pause_menu")
	if pm != null and is_instance_valid(pm) and bool(pm.get("is_open")):
		return false
	if game.has_method(&"scope_view_active") and bool(game.call(&"scope_view_active")):
		return false
	if _campaign_map_up():
		return false

	if game.get("operation") != null:
		return false

	for menu_name: StringName in [&"loadout_menu", &"force_menu", &"army_menu"]:
		var menu = game.get(menu_name)
		if menu != null and is_instance_valid(menu) and bool(menu.get("visible")):
			return false
	note("REC", "R at m%s" % _match_clock())
	ClipRecorder.press(game)
	return true



func _campaign_map_up() -> bool:
	var c = game.get("campaign")
	if c == null or not is_instance_valid(c):
		return false
	var m = c.get("map")
	if m == null or not is_instance_valid(m) or not m.has_method(&"shown") or not m.shown():
		return false
	var hud = game.get("hud")
	return hud == null or not is_instance_valid(hud) or not bool(hud.get("ui_on"))



func mark() -> void :
	_marks += 1
	var cam: = Vector3.ZERO
	var zoom: = 0.0
	if game != null and game.has_method(&"camera_focus"):
		cam = game.camera_focus()
		zoom = float(game.get("_zoom_to"))
	note("MARK", "#%d at m%s  camera %.0f,%.0f zoom %.0f" % [_marks, _match_clock(), cam.x, cam.z, zoom])
	if _record != null:
		_record.mark(cam, zoom)
	_urgent = true
	_show_toast("MARKED  ·  %s" % _match_clock())
	_open_note(_marks)



func _open_note(n: int) -> void :
	if _note_layer == null:
		_note_layer = CanvasLayer.new()
		_note_layer.layer = 44
		add_child(_note_layer)
		var box: = PanelContainer.new()
		box.name = "MarkNote"
		MenuStyle.pane_panel(box, 10.0)
		box.set_anchors_preset(Control.PRESET_CENTER_TOP)
		box.custom_minimum_size = Vector2(420.0, 0.0)
		_note_layer.add_child(box)
		_note_edit = LineEdit.new()
		_note_edit.placeholder_text = "what happened?   ENTER to save  ·  ESC to skip"
		_note_edit.max_length = 200
		_note_edit.add_theme_font_override("font", MenuStyle.font(450, 13))
		_note_edit.add_theme_font_size_override("font_size", 13)
		_note_edit.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		_note_edit.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		_note_edit.text_submitted.connect(_save_note)
		box.add_child(_note_edit)
	_note_mark = n
	var box: = _note_layer.get_node("MarkNote") as Control
	box.reset_size()
	box.position = Vector2((get_viewport().get_visible_rect().size.x - box.size.x) * 0.5, 80.0)
	_note_layer.visible = true
	_note_edit.text = ""
	_note_edit.grab_focus()
	_note_edit.edit()
	typing = true



func _save_note(text: String) -> void :
	var t: = text.strip_edges()
	if t != "":
		note("MARK", "#%d note: %s" % [_note_mark, t])
		if _record != null:
			_record.mark_note(_note_mark, t)
		_urgent = true
	_close_note()


func _close_note() -> void :
	if _note_layer == null or not _note_layer.visible:
		typing = false
		return
	_note_layer.visible = false
	if _note_edit.has_focus():
		_note_edit.unedit()
		_note_edit.release_focus()
	typing = false


func _show_toast(text: String) -> void :
	if _toast == null:
		var layer: = CanvasLayer.new()
		layer.layer = 44
		add_child(layer)
		_toast = Label.new()
		_toast.add_theme_font_override("font", MenuStyle.font(650, 13, 3.0))
		_toast.add_theme_font_size_override("font_size", 13)
		_toast.add_theme_color_override("font_color", MenuStyle.INK)
		_toast.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
		_toast.add_theme_constant_override("shadow_offset_y", 1)
		_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_toast.set_anchors_preset(Control.PRESET_CENTER_TOP)
		_toast.position.y = 54.0
		_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(_toast)
	_toast.text = text
	_toast.reset_size()
	_toast.position.x = (get_viewport().get_visible_rect().size.x - _toast.size.x) * 0.5
	_toast.modulate.a = 1.0
	_toast.visible = true
	_toast_t = 1.8





static func save_report() -> String:
	if _me == null:
		last_report_error = "no play log is being kept"
		return ""
	return _me._save_report()








static var save_every: = false
const EVERY_DIR: = "Defilade reports"

static var auto_saved: = 0


func _save_every(had_match: bool) -> void :
	if not save_every or not had_match:
		return
	if _save_report(true) != "":
		auto_saved += 1


static var last_report_error: = ""


static func record_paths() -> PackedStringArray:
	if _me == null:
		return PackedStringArray()
	var out: = _me._records.duplicate()
	out.append_array(_attached)
	return out


static var _attached: = PackedStringArray()
static func attach(file: String) -> void :
	if file != "" and not _attached.has(file):
		_attached.append(file)



static func flush_now() -> void :
	CampaignMindJournal.flush_now()
	if _me != null:
		_me._flush()



static var report_dir: = ""


func _save_report(quiet: = false) -> String:

	CampaignMindJournal.flush_now()
	_flush()
	var dir: = OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP)

	if quiet and dir != "":
		dir = dir.path_join(EVERY_DIR)
		DirAccess.make_dir_recursive_absolute(dir)
	if report_dir != "":
		dir = ProjectSettings.globalize_path(report_dir)
		DirAccess.make_dir_recursive_absolute(dir)
	if dir == "" or not DirAccess.dir_exists_absolute(dir):
		dir = folder()
	var d: = Time.get_datetime_dict_from_system()
	var out: = dir.path_join("Defilade report %04d-%02d-%02d %02d.%02d.zip" % [d.year, d.month, 
		d.day, d.hour, d.minute])
	if quiet:
		out = dir.path_join("Defilade report %04d-%02d-%02d %02d.%02d.%02d.zip" % [d.year, d.month, 
			d.day, d.hour, d.minute, d.second])
	var zp: = ZIPPacker.new()
	if zp.open(out) != OK:
		last_report_error = "could not write %s" % out
		note("REPORT", last_report_error)
		return ""
	var files: = PackedStringArray([path])
	files.append_array(_records)
	files.append_array(_attached)
	var sizes: = 0
	for f in files:
		var bytes: = FileAccess.get_file_as_bytes(f)
		if bytes.is_empty():
			continue
		zp.start_file(f.get_file())
		zp.write_file(bytes)
		zp.close_file()
		sizes += bytes.size()


	var readme: = "Defilade match report, %s.\n\n" % Time.get_datetime_string_from_system(false, true)
	if SentryReport.on:
		readme += "Every note (L) and REPORT A PROBLEM already sends RBGames this log and the "\
		+ "battle records up to that moment, so only send this file if RBGames asks for it.\n\n"
	else:
		readme += "Reports are switched off in OPTIONS, so none of this reached RBGames by "\
		+ "itself. Send this file to RBGames on Discord.\n\n"
	readme += "play_*.log is everything that happened, line by line. rec_*.jsonl is the "\
	+ "battlefield once a second and what the AI was thinking. MARK lines are the "\
	+ "moments you marked with M. cnotes_*.jsonl are the campaign's field notes (L), "\
	+ "each with the war it was written in beside it.\n"
	zp.start_file("READ ME.txt")
	zp.write_file(readme.to_utf8_buffer())
	zp.close_file()
	zp.close()
	last_report_error = ""
	note("REPORT", "saved %s (%d files, %.1f MB before packing)" % [out.get_file(), 
		files.size(), float(sizes) / 1048576.0])


	if report_dir == "" and OS.has_feature("editor") and not quiet:
		var keep: = ProjectSettings.globalize_path(SOURCE_REPORTS)
		DirAccess.make_dir_recursive_absolute(keep)
		if DirAccess.copy_absolute(out, keep.path_join(out.get_file())) == OK:
			note("REPORT", "...and a copy in _source/records/reports")
	_urgent = true
	if report_dir == "" and DisplayServer.get_name() != "headless" and not quiet:
		OS.shell_show_in_file_manager(out, true)
	return out



func _state_words() -> String:
	var fps: = float(_frames) / maxf(_span, 0.001)
	var parts: = PackedStringArray()
	parts.append("m%s" % _match_clock())
	parts.append("%.0f fps, worst %.0f ms, %d slow" % [fps, _worst, _slow])
	var c = game.get("cfg")
	var teams: int = int(c.teams) if c != null else 2
	var men: = {}
	var hulls: = {}
	for s in game.get("soldiers"):
		if is_instance_valid(s) and not s.dead:
			men[s.team] = int(men.get(s.team, 0)) + 1
	for v in game.get("vehicles"):
		if is_instance_valid(v) and not v.dead:
			hulls[v.team] = int(hulls.get(v.team, 0)) + 1
	var net = game.get("supply")
	for t in teams:
		var w: = "%s %d men %d hulls" % [side(t), int(men.get(t, 0)), int(hulls.get(t, 0))]
		if net != null:
			var bases: = 0
			var sheds: = 0
			for f in net.fobs:
				if is_instance_valid(f) and f.team == t and f.built:
					bases += 1
			for f in net.facilities:
				if is_instance_valid(f) and f.team == t and f.built:
					sheds += 1
			w += " %d bases %d sheds, supply %d, manpower %d" % [bases, sheds, 
				int(net.balance(t)), int(net.men(t))]


			if net.points != null:
				w += ", flags %d" % int(net.points.held(t))
			var cq = RtsConquest.of(game)
			if cq != null and t < (cq.tickets as Array).size():
				w += ", tickets %d" % roundi(float(cq.tickets[t]))
		parts.append(w)
	if game.has_method(&"camera_focus"):
		var f: Vector3 = game.camera_focus()
		parts.append("camera %.0f,%.0f zoom %.0f" % [f.x, f.z, float(game.get("_zoom_to"))])
	parts.append("this log %.2f ms at most" % (float(_cost_us) / 1000.0))
	return "  |  ".join(parts)




func _watch_world() -> void :
	var net = game.get("supply")
	if net != null and is_instance_valid(net) and net.get_instance_id() != _supply_id:
		_supply_id = net.get_instance_id()

		for t in (net.supply as Array).size():
			_last_supply[t] = float(net.balance(t))
		net.supply_changed.connect(_on_supply)
		net.fob_built.connect( func(f): note("BUILT", "%s FORWARD BASE at %s" % [side(f.team), at(f)]))
		net.fob_lost.connect( func(f): note("LOST", "%s FORWARD BASE at %s" % [side(f.team), at(f)]))
		net.fob_captured.connect( func(f, from): note("CAPTURED", 
			"%s took %s's FORWARD BASE at %s" % [side(f.team), side(from), at(f)]))
		net.delivered.connect( func(f, amount): note("DELIVERY", 
			"%.0f supply to %s's base at %s" % [amount, side(f.team), at(f)]))
		net.lorry_lost.connect( func(f): note("LOST", "%s's supply lorry (base at %s)"
			%[side(f.team), at(f)]))
		net.ammo_truck_delivered.connect( func(f, _v): note("MADE", 
			"%s AMMO TRUCK at the base at %s" % [side(f.team), at(f)]))
		net.radar_called.connect( func(t, _v): note("MADE", "%s RADAR TRUCK on its way" % side(t)))
		net.tank_called.connect( func(t, v): note("MADE", "%s %s called in at the gate"
			%[side(t), thing(v)]))

		net.town_taken.connect( func(i, t, from): note("TOWN", ("%s took town %d from %s"
			%[side(t), i, side(from) if from >= 0 else "nobody"]) if t >= 0
			else "town %d is nobody's now (was %s)" % [i, side(from)]))
	if net != null and net.points != null and is_instance_valid(net.points)\
	and not _seen.has(net.points.get_instance_id()):
		_seen[net.points.get_instance_id()] = true
		net.points.point_taken.connect( func(i, t, from): note("POINT", 
			("%s took capture point %d from %s" % [side(t), i + 1, 
			side(from) if from >= 0 else "nobody"]) if t >= 0
			else "capture point %d is nobody's now (was %s)" % [i + 1, side(from)]))
	if net != null:
		for f in net.facilities:
			if is_instance_valid(f) and not _seen.has(f.get_instance_id()):
				_seen[f.get_instance_id()] = true
				f.finished.connect(_on_finished)
				f.produced.connect(_on_produced)




	for v in game.get("vehicles"):
		if is_instance_valid(v) and not _seen.has(v.get_instance_id()):
			_seen[v.get_instance_id()] = true


			if not v.knocked_out.is_connected(_on_knocked):
				v.knocked_out.connect(_on_knocked)


func _on_supply(team: int, amount: float) -> void :
	if not game.has_method(&"human_team") or not bool(game.human_team(team)):
		return
	var was = _last_supply.get(team)
	_last_supply[team] = amount
	if was == null:
		return
	var d: = amount - float(was)
	if absf(d) < 0.5:
		return
	note("SUPPLY", "%s %+d, now %d" % [side(team), int(round(d)), int(round(amount))])



static func killed(who: Soldier) -> void :
	if on:
		note("KILLED", "%s at %s" % [thing(who), at(who)])


func _on_knocked(who) -> void :
	note("KNOCKED", "%s at %s%s" % [thing(who), at(who), _knocked_by(who)])







static func _knocked_by(v) -> String:
	if not (v is Vehicle) or not is_instance_valid(v):
		return ""
	var by = (v as Vehicle).hit_by
	if by == null or not is_instance_valid(by)\
	or SimClock.ms() - (v as Vehicle).hit_by_ms > 4000:
		return ""
	if by is Soldier or by is Vehicle:
		return "  by %s" % thing(by)
	var what: = thing(by).to_lower()
	for key in [&"shooter", &"thrower", &"operator"]:
		var o = by.get(key)
		if o != null and is_instance_valid(o) and o != by:
			return "  by %s (%s)" % [thing(o), what]
	return "  by %s" % what


func _on_finished(who) -> void :
	note("BUILT", "%s %s at %s" % [side(who.team), Facility.KIND_NAME[who.kind], at(who)])


func _on_produced(who, kind: int, unit: int) -> void :
	var what: = "a unit it chose"
	if unit == SupplyNet.AIRSTRIKE_UNIT:
		what = "AIR STRIKE (in stock)"
	elif unit == SupplyNet.NUKE_UNIT:
		what = "TACTICAL NUKE (in stock)"
	elif unit >= 0 and (kind == Facility.Kind.BARRACKS or kind == Facility.Kind.MEDIC_TENT):
		what = SoldierClass.NAME[clampi(unit, 0, SoldierClass.NAME.size() - 1)]
	elif unit >= 0:
		what = Vehicle.KIND_NAME[clampi(unit, 0, Vehicle.KIND_NAME.size() - 1)]
	note("MADE", "%s %s out of the %s at %s" % [side(int(who.team)), what, 
		Facility.KIND_NAME[clampi(kind, 0, Facility.KIND_NAME.size() - 1)], at(who)])



func _watch_session() -> void :
	var s: Net = Net.session
	if s == null or not is_instance_valid(s) or s.get_instance_id() == _session_id:
		return
	_session_id = s.get_instance_id()
	if Net.role != Net.Role.OFF:
		note("NET", "session open as %s" % ["off", "host", "joiner"][clampi(int(Net.role), 0, 2)])
	s.status.connect( func(text): note("NET", text))
	s.client_live.connect( func(id): note("NET", "player %d is in the match" % id))
	s.client_left.connect( func(id, who, live): note("NET", "player %d (%s) left%s"
		%[id, who, " the match" if live else ""]))
	s.refused.connect( func(id, why): note("NET", "player %d turned away: %s" % [id, why]))
	s.closed.connect( func(why): note("NET", "session closed: %s" % why))
	s.match_ended.connect( func(why): note("NET", "the host ended the match: %s" % why))
	s.chat.connect( func(_id, who, _team, text): note("CHAT", "%s: %s" % [who, text]))




func _watch_menus() -> void :
	var pm = game.get("pause_menu")
	if pm != null and is_instance_valid(pm) and pm.get_instance_id() != _pause_id:
		_pause_id = pm.get_instance_id()
		pm.opened.connect( func(): note("MENU", "pause menu open"))
		pm.closed.connect( func(): note("MENU", "pause menu closed"))
		pm.forfeit_pressed.connect( func(): note("MENU", "FORFEIT"))
		pm.quit_pressed.connect( func(): note("MENU", "QUIT TO MAIN MENU"))
	var tm = game.get("tester_menu")
	if tm != null and is_instance_valid(tm) and tm.get_instance_id() != _menu_id:
		_menu_id = tm.get_instance_id()
		tm.play_pressed.connect( func(m): note("MENU", "PLAY, map %d" % int(m)))
		tm.quit_pressed.connect( func(): note("MENU", "QUIT"))
		tm.host_pressed.connect( func(): note("MENU", "HOST"))
		tm.join_requested.connect( func(_a): note("MENU", "JOIN"))
		tm.graphics_changed.connect( func(p): note("SETTING", "graphics %s"
			%Quality.PRESET_NAME[clampi(int(p), 0, Quality.PRESET_NAME.size() - 1)]))







class EngineLog extends Logger:
	const LOST_CARD: = preload("res://scripts/core/lost_card.gd")
	const DAMAGED_FILES: = preload("res://scripts/core/damaged_files.gd")
	const GFX_FALLBACK: = preload("res://scripts/core/graphics_fallback.gd")
	const VSYNC_GUARD: = preload("res://scripts/core/vsync_guard.gd")

	func _log_message(message: String, error: bool) -> void :
		var m: = message.strip_edges()
		if m != "":
			PlayLog.note("STDERR" if error else "PRINT", m)

	func _log_error(function: String, file: String, line: int, code: String, 
			rationale: String, _editor_notify: bool, error_type: int, 
			script_backtraces: Array[ScriptBacktrace]) -> void :
		var tag: String = ["ERROR", "WARNING", "SCRIPT", "SHADER"][clampi(error_type, 0, 3)]
		var what: = rationale if rationale != "" else code

		DAMAGED_FILES.engine_said(what)

		LOST_CARD.engine_said(what)

		GFX_FALLBACK.engine_said(what)

		VSYNC_GUARD.engine_said(what)
		var where: = "%s:%d in %s" % [file.get_file(), line, function]
		for bt in script_backtraces:
			if bt != null and bt.get_frame_count() > 0:
				where = "%s:%d in %s" % [bt.get_frame_file(0).get_file(), bt.get_frame_line(0), 
					bt.get_frame_function(0)]
				break
		PlayLog.note(tag, "%s  (%s)" % [what, where])
		PlayLog._urgent = true
