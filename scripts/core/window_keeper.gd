class_name WindowKeeper
extends Node





















































static var switch_gate: bool = not UserArgs.args.has("--oldwindowswitch")

const DRAIN_MS: = 60

const STEADY_MS: = 120

const MOST_MS: = 900

static var _live: WindowKeeper = null

static var holds: = 0
static var last_hold_ms: = 0
var _gate: = 0
var _gate_jobs: Array[Callable] = []
var _gate_t: = 0
var _gate_since: = 0
var _gate_size: = Vector2i.ZERO
var _gate_why: = ""


const LOOK_S: = 1.0

const MAX_PUTS: = 4

const SETTLED_LOOKS: = 30



const COVER_SLACK: = 3

const FIT_SHARE: = 0.92


var wanted: = false


var chosen: = false

var puts: = 0

var gave_up: = false

var _watch: = false
var _settled: = 0
var _looks: = 0
var _timer: Timer = null


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	_live = self
	set_process(false)
	_watch = DisplayServer.get_name() != "headless" and not UserArgs.args.has("--nowindowkeep")\
	and (OS.get_name() == "Windows" or UserArgs.args.has("--windowkeep"))
	wanted = is_full(get_window().mode)
	if not _watch:
		return
	_timer = Timer.new()
	_timer.wait_time = LOOK_S
	_timer.ignore_time_scale = true
	_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	_timer.timeout.connect(look)
	add_child(_timer)
	_timer.start()
	get_window().size_changed.connect( func() -> void : look.call_deferred())


func _notification(what: int) -> void :
	if what == NOTIFICATION_APPLICATION_FOCUS_IN and _watch:
		look.call_deferred()


static func is_full(m: int) -> bool:
	return m == Window.MODE_FULLSCREEN or m == Window.MODE_EXCLUSIVE_FULLSCREEN




func choose(on: bool, why: String) -> void :
	wanted = on
	chosen = true
	puts = 0
	gave_up = false
	_settled = 0
	_looks = 0
	if why == "boot":
		PlayLog.note("WINDOW", "screens: " + screens())
	_set_mode(on)
	PlayLog.note("WINDOW", "%s asked (%s): %s" % [_word(on), why, describe()])




func shown_fullscreen() -> bool:
	return wanted if chosen else is_full(get_window().mode)




func look() -> void :
	if not _watch or not chosen or _gate != 0:
		return
	var w: = get_window()
	_looks += 1
	var act: = decide(wanted, w.mode, covers_screen(), puts, gave_up)
	if act == "ok":
		_settled += 1
		if _settled >= SETTLED_LOOKS:
			puts = 0

		if _settled == 2:
			PlayLog.note("WINDOW", "settled: " + describe())
		return
	_settled = 0
	if act == "wait":
		return
	if act == "give up":
		gave_up = true
		PlayLog.note("WINDOW", "still out of fullscreen after %d tries, left as it is: %s"
			%[MAX_PUTS, describe()])
		return
	puts += 1
	PlayLog.note("WINDOW", "out of fullscreen by itself, put back (%d of %d): %s"
		%[puts, MAX_PUTS, describe()])



	var was_full: = is_full(w.mode)
	change_screen( func() -> void :
		if was_full and is_instance_valid(w):
			w.mode = Window.MODE_WINDOWED
		_apply_mode(true), "put back")







static func decide(want_full: bool, mode: int, covers: bool, tries: int, 
		given_up: bool) -> String:
	if not want_full:
		return "ok"
	if mode == Window.MODE_MINIMIZED:
		return "wait"
	if is_full(mode) and covers:
		return "ok"
	if given_up:
		return "wait"
	if tries >= MAX_PUTS:
		return "give up"
	return "put back"



func covers_screen() -> bool:
	var s: = DisplayServer.window_get_current_screen()
	var sp: = DisplayServer.screen_get_position(s)
	var ss: = DisplayServer.screen_get_size(s)
	var wp: = DisplayServer.window_get_position()
	var ws: = DisplayServer.window_get_size()
	return absi(wp.x - sp.x) <= COVER_SLACK and absi(wp.y - sp.y) <= COVER_SLACK\
	and absi(ws.x - ss.x) <= COVER_SLACK and absi(ws.y - ss.y) <= COVER_SLACK


func _set_mode(on: bool) -> void :
	change_screen(_apply_mode.bind(on), "fullscreen" if on else "windowed")


func _apply_mode(on: bool) -> void :
	var w: = get_window()



	if on:


		if _watch and not is_full(w.mode) and not _inside_a_screen():
			fit_windowed(DisplayServer.window_get_current_screen())
		w.mode = Window.MODE_EXCLUSIVE_FULLSCREEN if OS.get_name() == "macOS"\
		else Window.MODE_FULLSCREEN
	else:
		var s: = DisplayServer.window_get_current_screen()
		w.mode = Window.MODE_WINDOWED
		if _watch:
			fit_windowed(s)



	if OS.get_name() == "Windows":
		Input.mouse_mode = Input.MOUSE_MODE_CONFINED if on else Input.MOUSE_MODE_VISIBLE



func _inside_a_screen() -> bool:
	var r: = Rect2i(DisplayServer.window_get_position_with_decorations(), 
		DisplayServer.window_get_size_with_decorations())
	for i in DisplayServer.get_screen_count():
		if DisplayServer.screen_get_usable_rect(i).encloses(r):
			return true
	return false





func fit_windowed(screen: int) -> void :
	if get_window().mode != Window.MODE_WINDOWED:
		return
	if screen < 0 or screen >= DisplayServer.get_screen_count():
		screen = DisplayServer.get_primary_screen()
	var area: = DisplayServer.screen_get_usable_rect(screen)
	if area.size.x <= 0 or area.size.y <= 0:
		return
	var size: = DisplayServer.window_get_size()
	var deco: = DisplayServer.window_get_size_with_decorations() - size
	var room: = Vector2(area.size) * FIT_SHARE - Vector2(deco)
	if size.x > room.x or size.y > room.y:



		var canvas: = Vector2(float(ProjectSettings.get_setting("display/window/size/viewport_width", 1600)), 
			float(ProjectSettings.get_setting("display/window/size/viewport_height", 900)))
		var k: = minf(room.x / canvas.x, room.y / canvas.y)
		size = Vector2i(maxi(floori(canvas.x * k), 320), maxi(floori(canvas.y * k), 180))
		DisplayServer.window_set_size(size)
	var whole: = Rect2i(DisplayServer.window_get_position_with_decorations(), size + deco)
	if area.encloses(whole) and DisplayServer.window_get_current_screen() == screen:
		return

	var frame_off: = DisplayServer.window_get_position()\
	- DisplayServer.window_get_position_with_decorations()
	DisplayServer.window_set_position(area.position + (area.size - (size + deco)) / 2 + frame_off)



static func gate_on() -> bool:
	if not switch_gate or DisplayServer.get_name() == "headless":
		return false
	if OS.get_name() != "Windows" and not UserArgs.args.has("--switchgate"):
		return false
	return RenderingServer.get_rendering_device() != null




static func change_screen(job: Callable, why: String = "") -> void :
	if _live == null or not is_instance_valid(_live) or not _live.is_inside_tree() or not gate_on():
		job.call()
		return
	_live._hold(job, why)


func _hold(job: Callable, why: String) -> void :
	if _gate == 2:

		job.call()
		_gate_t = Time.get_ticks_msec()
		_gate_why += ", " + why
		return
	_gate_jobs.append(job)
	if _gate == 1:
		_gate_why += ", " + why
		return
	_gate = 1
	_gate_why = why
	RenderingServer.render_loop_enabled = false

	RenderingServer.force_sync()
	_gate_t = Time.get_ticks_msec()
	_gate_since = _gate_t
	set_process(true)


func _process(_delta: float) -> void :
	if _gate == 0:
		set_process(false)
		return
	var now: = Time.get_ticks_msec()
	if _gate == 1:
		if now - _gate_t < DRAIN_MS:
			return
		var jobs: = _gate_jobs.duplicate()
		_gate_jobs.clear()
		for j: Callable in jobs:
			if j.is_valid():
				j.call()
		_gate = 2
		_gate_t = now
		_gate_size = DisplayServer.window_get_size()
		return
	var size: = DisplayServer.window_get_size()
	if size != _gate_size:
		_gate_size = size
		_gate_t = now
	if now - _gate_t < STEADY_MS and now - _gate_since < MOST_MS:
		return
	_release(now)


func _release(now: int) -> void :
	_gate = 0
	set_process(false)
	RenderingServer.render_loop_enabled = true
	holds += 1
	last_hold_ms = now - _gate_since
	PlayLog.note("WINDOW", "drawing held %d ms across the change (%s): %s" % [last_hold_ms, _gate_why, describe()])


func _exit_tree() -> void :

	if _gate != 0:
		for j: Callable in _gate_jobs:
			if j.is_valid():
				j.call()
		_gate_jobs.clear()
		_release(Time.get_ticks_msec())
	if _live == self:
		_live = null


static func _word(on: bool) -> String:
	return "fullscreen" if on else "a window"



static func describe() -> String:
	var m: = DisplayServer.window_get_mode()
	var word: String = {DisplayServer.WINDOW_MODE_WINDOWED: "windowed", 
		DisplayServer.WINDOW_MODE_MINIMIZED: "minimised", 
		DisplayServer.WINDOW_MODE_MAXIMIZED: "maximised", 
		DisplayServer.WINDOW_MODE_FULLSCREEN: "fullscreen", 
		DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN: "exclusive fullscreen"}.get(m, "mode %d" % m)
	var s: = DisplayServer.window_get_current_screen()
	var ws: = DisplayServer.window_get_size()
	var wp: = DisplayServer.window_get_position()
	return "%s, %dx%d at %d,%d on screen %d of %d" % [word, ws.x, ws.y, wp.x, wp.y, 
		s + 1, DisplayServer.get_screen_count()]



static func screens() -> String:
	var parts: PackedStringArray = []
	var main: = DisplayServer.get_primary_screen()
	for i in DisplayServer.get_screen_count():
		var sz: = DisplayServer.screen_get_size(i)
		var p: = DisplayServer.screen_get_position(i)
		var u: = DisplayServer.screen_get_usable_rect(i)
		parts.append("%d%s %dx%d at %d,%d (free %dx%d) %d dpi %.0f Hz" % [i + 1, 
			" main" if i == main else "", sz.x, sz.y, p.x, p.y, u.size.x, u.size.y, 
			DisplayServer.screen_get_dpi(i), DisplayServer.screen_get_refresh_rate(i)])
	return "; ".join(parts)
