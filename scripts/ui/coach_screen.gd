class_name CoachScreen
extends Control





























const LOOK: = preload("res://scripts/ui/hud_look.gd")
const SHADER: = preload("res://shaders/coach_screen.gdshader")
const PICTURE: = preload("res://Assets/UI/coach/instructor.png")
const WAVE: = "res://Assets/Audio/tutorial_mission/wave.json"

static var on: bool = not UserArgs.args.has("--nocoachscreen")


const TUBE: = Vector2(216.0, 144.0)
const PAD: = 6.0
const HEAD: = 20.0

const GAP: = 14.0
const CLEAR: = 8.0

const LANE: = 28.0
const LIFT_MOST: = 260.0
const PLACE_EVERY: = 0.25

const GLIDE: = 14.0

const ON_T: = 0.45
const OFF_T: = 0.28
const OFF_AFTER: = 4.0
const KEY_UP: = 0.16

const SNOW_TALK: = 0.045
const SNOW_IDLE: = 0.09
const SNOW_KEY: = 0.5

const TRACE_W: = 0.6
const TRACE_FOOT: = 15.0
const TRACE_AMP: = 13.0
const TRACE_N: = 72

const ATTACK: = 0.025
const RELEASE: = 0.09
static var GOLD: Color:
	get: return LOOK.GOLD
static var RED: = Color(0.93, 0.36, 0.3)


var coach: Node = null

var state: = 0

var power: = 0.0
var silent: = 0.0

var level: = 0.0
var edge: = 0.0

var line: = ""

var blocked: = false

static var cost_us: = 0.0

var _tube: Control
var _trace: Control
var _mat: ShaderMaterial
var _clock: = 0.0
var _key: = 0.0
var _tx: = false
var _place_t: = 0.0
var _cap_was: = Rect2()
var _target: = Vector2.INF
var _hide: = 0.0
var _phase: = Vector2.ZERO
var _tick: = -1
var _pts: = PackedVector2Array()
var _ghosts: Array = []
var _lv: = PackedByteArray()
var _edge: = PackedByteArray()

var _fed: = Vector3(-1.0, -1.0, -1.0)

static var _taper: = PackedFloat32Array()


static var _waves: = {}
static var _rate: = 60.0
static var _read: = false


func _init() -> void :

	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void :
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	ScreenFit.resize(self, card_size())
	_tube = Control.new()
	_tube.name = "Tube"
	_tube.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tube.position = Vector2(PAD, HEAD)
	_tube.size = TUBE
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_mat.set_shader_parameter(&"rows", TUBE.y)
	_tube.material = _mat
	_tube.draw.connect(_draw_tube)
	add_child(_tube)
	_trace = Control.new()
	_trace.name = "Trace"
	_trace.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trace.position = Vector2(PAD, HEAD)
	_trace.size = TUBE
	var add: = CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_trace.material = add
	_trace.draw.connect(_draw_trace)
	add_child(_trace)
	visible = false
	_read_waves()


static func card_size() -> Vector2:
	return Vector2(TUBE.x + PAD * 2.0, HEAD + TUBE.y + PAD)



static func _read_waves() -> void :
	if _read:
		return
	_read = true
	if not FileAccess.file_exists(WAVE):
		return
	var f: = FileAccess.open(WAVE, FileAccess.READ)
	if f == null:
		return
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if data is Dictionary and (data as Dictionary).get("lines") is Dictionary:
		_waves = data.lines
		_rate = maxf(float((data as Dictionary).get("rate", 60.0)), 1.0)



static func baked(id: String) -> bool:
	_read_waves()
	return _waves.has(id)


func _voice() -> Node:
	if coach == null or not is_instance_valid(coach):
		return null
	var m = coach.get("mission")
	if m == null or not is_instance_valid(m):
		return null
	var v = (m as Node).get("voice")
	return v if v != null and is_instance_valid(v) else null


func _process(delta: float) -> void :
	if coach == null or not is_instance_valid(coach):
		return
	var t0: = Time.get_ticks_usec()
	var cap: Rect2 = coach.call(&"caption_rect")

	if state == 0 and cap.size.x <= 0.0:
		line = ""
		cost_us = lerpf(cost_us, float(Time.get_ticks_usec() - t0), 0.05)
		return
	_clock += delta
	var voice: = _voice()
	var speaking: bool = voice != null and bool(voice.call(&"busy"))
	var ended: = bool(coach.get("end_up"))
	var want: = not ended and (cap.size.x > 0.0 or (state != 0 and speaking))
	silent = 0.0 if want else silent + delta
	_hear(voice, speaking)
	match state:
		0:
			if want and cap.size.x > 0.0:
				state = 1
				power = 0.0
				_target = Vector2.INF
				_place_t = 0.0
				visible = true
		1:
			power = minf(power + delta / ON_T, 1.0)
			if power >= 1.0:
				state = 2
		2:
			if ended or silent >= OFF_AFTER:
				state = 3
		3:
			if want and not ended:
				state = 1
			else:
				power = maxf(power - delta / OFF_T, 0.0)
				if power <= 0.0:
					state = 0
					visible = false
					_ghosts.clear()
	if visible:

		if cap != _cap_was:
			_cap_was = cap
			if cap.size.x > 0.0:
				_place_t = 0.0
		_place_t -= delta
		if _place_t <= 0.0:
			_place_t = PLACE_EVERY
			_place(cap)
		_move(delta)


		if _feed(delta) or state == 1 or state == 3:
			_trace.queue_redraw()
	cost_us = lerpf(cost_us, float(Time.get_ticks_usec() - t0), 0.05)



func _hear(voice: Node, speaking: bool) -> void :
	var id: = String(voice.get("line")) if voice != null else ""
	if id != line:
		line = id
		if id != "":
			_key = KEY_UP
			var w = _waves.get(id)
			if w is Dictionary:
				_lv = Marshalls.base64_to_raw(String((w as Dictionary).get("lv", "")))
				_edge = Marshalls.base64_to_raw(String((w as Dictionary).get("edge", "")))
			else:
				_lv = PackedByteArray()
				_edge = PackedByteArray()
	var tx: = speaking and bool(voice.get("voiced"))
	if tx != _tx:
		_tx = tx
		queue_redraw()
	var want_lv: = 0.0
	var want_edge: = 0.0
	if speaking:
		var t: = float(voice.get("t"))
		if not _lv.is_empty():
			want_lv = _at(_lv, t)
			want_edge = _at(_edge, t)
		else:
			want_lv = _fallback_level(voice.get("words") as Array, t)
			want_edge = 0.3
	var d: = get_process_delta_time()
	var tau: = ATTACK if want_lv > level else RELEASE
	level += (want_lv - level) * (1.0 - exp( - d / tau))
	edge += (want_edge - edge) * (1.0 - exp( - d / 0.06))



func _at(b: PackedByteArray, t: float) -> float:
	var f: = maxf(t, 0.0) * _rate
	var i: = int(f)
	if i >= b.size() - 1:
		return float(b[b.size() - 1]) / 255.0 if not b.is_empty() and i == b.size() - 1 else 0.0
	return lerpf(float(b[i]), float(b[i + 1]), f - float(i)) / 255.0



static func _fallback_level(words: Array, t: float) -> float:
	for w in words:
		if not (w is Dictionary):
			continue
		var t0: = float((w as Dictionary).get("t", 0.0))
		var dur: = maxf(float((w as Dictionary).get("d", 0.2)), 0.06)
		if t >= t0 and t < t0 + dur:
			return 0.45 + 0.4 * absf(sin(PI * (t - t0) / minf(dur, 0.2)))
	return 0.0



func _place(cap: Rect2) -> void :
	var vs: Vector2 = coach.call(&"view_size")
	var s: = card_size()
	var home: Rect2
	if cap.size.x > 0.0:
		home = Rect2(Vector2(cap.position.x - GAP - s.x, cap.end.y - s.y), s)
	elif _target != Vector2.INF:
		home = Rect2(_target, s)
	else:
		return
	var view: = Rect2(Vector2.ZERO, vs)
	var taken: Array[Rect2] = ScreenFit.standing(get_tree().root, view, self)
	if coach.has_method(&"keys_rect"):
		var k: Rect2 = coach.call(&"keys_rect")
		if k.size.x > 1.0:
			taken.append(k)
	var lanes: = PackedFloat32Array()
	for i in 24:
		var dx: = - LANE * float(i)
		if home.position.x + dx < LOOK.EDGE:
			break
		lanes.append(dx)
	var off: = Vector2.INF
	if not lanes.is_empty():

		off = ScreenFit.room_for(home, taken, lanes, home.position.y, CLEAR)
		if off == Vector2.INF:
			off = ScreenFit.room_for(home, taken, lanes, home.position.y - LIFT_MOST, CLEAR)
	blocked = off == Vector2.INF
	if not blocked:
		var at: = ScreenFit.inside(Rect2(home.position + off, s), view, LOOK.EDGE)
		var first: = _target == Vector2.INF
		_target = at.round()


		var here: = Rect2(position, s).grow(-0.5)
		var clash: = false
		for k in taken:
			if k.intersects(here):
				clash = true
				break
		if first or clash:
			position = _target
	if visible and not blocked:
		ScreenFit.clear_frame = Engine.get_process_frames()


func _move(delta: float) -> void :
	_hide = clampf(_hide + (delta / 0.2 if blocked else - delta / 0.2), 0.0, 1.0)
	if _target != Vector2.INF and position != _target:
		var p: = position.lerp(_target, 1.0 - exp( - GLIDE * delta))
		position = _target if p.distance_to(_target) < 0.6 else p

	modulate.a = clampf(power * 3.0, 0.0, 1.0) * (1.0 - _hide)



func _feed(delta: float) -> bool:
	_key = maxf(_key - delta, 0.0)
	var snow: = lerpf(SNOW_IDLE, SNOW_TALK, clampf(level * 3.0, 0.0, 1.0))
	snow += SNOW_KEY * (_key / KEY_UP)
	if state == 1 or state == 3:
		snow += 0.75 * (1.0 - power)
	snow = clampf(snow, 0.0, 1.0)

	_mat.set_shader_parameter(&"clock", _clock)
	if absf(power - _fed.x) > 0.001:
		_fed.x = power
		_mat.set_shader_parameter(&"power", power)
	if absf(snow - _fed.y) > 0.003:
		_fed.y = snow
		_mat.set_shader_parameter(&"snow", snow)
	if absf(level - _fed.z) > 0.01:
		_fed.z = level
		_mat.set_shader_parameter(&"level", level)
	_phase.x = fposmod(_phase.x + delta * (1.1 + 2.2 * level), 1.0)
	_phase.y = fposmod(_phase.y - delta * (2.3 + 3.5 * edge), 1.0)

	var tick: = int(_clock * 30.0)
	if tick == _tick and not _pts.is_empty():
		return false
	_tick = tick
	if not _pts.is_empty():
		_ghosts.push_front(_pts)
		while _ghosts.size() > 2:
			_ghosts.pop_back()
	_pts = _shape(tick)
	return true


func _shape(tick: int) -> PackedVector2Array:
	if _taper.is_empty():
		_taper.resize(TRACE_N)
		for i in TRACE_N:
			_taper[i] = pow(sin(PI * float(i) / float(TRACE_N - 1)), 1.4)
	var pts: = PackedVector2Array()
	pts.resize(TRACE_N)
	var w: = TUBE.x * TRACE_W
	var x0: = (TUBE.x - w) * 0.5
	var y0: = TUBE.y - TRACE_FOOT
	var f1: = TAU * (2.2 + 3.0 * edge)
	var f2: = TAU * (6.5 + 10.0 * edge)
	var p1: = TAU * _phase.x
	var p2: = TAU * _phase.y
	var amp: = TRACE_AMP * level + 0.7
	var fuzz: = 0.4 + 0.6 * edge
	var salt: = (tick % 997) * 7919
	for i in TRACE_N:
		var u: = float(i) / float(TRACE_N - 1)
		var v: = 0.62 * sin(f1 * u + p1) + 0.38 * sin(f2 * u + p2)

		var h: = ((i * 1103515245 + salt * 12345) >> 8) & 65535
		v += (float(h) / 65535.0 - 0.5) * fuzz
		pts[i] = Vector2(x0 + w * u, y0 - v * amp * _taper[i])
	return pts




func _draw() -> void :
	Dossier.type()
	var r: = Rect2(Vector2.ZERO, size)
	LOOK.pane(self, r, 1.15)

	draw_rect(Rect2(Vector2(PAD - 1.0, HEAD - 1.0), TUBE + Vector2(2.0, 2.0)), Color(0.0, 0.0, 0.0, 0.6), true)
	Dossier.words(self, Dossier.caps_font, Vector2(PAD + 2.0, 14.0), "INSTRUCTOR", 9, Color(GOLD, 0.88))

	var lamp: = Vector2(size.x - PAD - 4.0, 10.0)
	var tw: = Dossier.width(Dossier.caps_font, "TX", 9)
	Dossier.words(self, Dossier.caps_font, Vector2(lamp.x - 8.0 - tw, 14.0), "TX", 9, 
		Color(1.0, 1.0, 1.0, 0.72 if _tx else 0.32))
	if _tx:
		draw_circle(lamp, 5.5, Color(RED, 0.16), true, -1.0, true)
		draw_circle(lamp, 2.7, RED, true, -1.0, true)
	else:
		draw_circle(lamp, 2.7, Color(1.0, 1.0, 1.0, 0.16), true, -1.0, true)


func _draw_tube() -> void :
	_tube.draw_texture_rect(PICTURE, Rect2(Vector2.ZERO, TUBE), false)


func _draw_trace() -> void :

	var a: = clampf((power - 0.55) / 0.45, 0.0, 1.0)
	if a <= 0.0 or _pts.is_empty():
		return
	var w: = TUBE.x * TRACE_W
	var x0: = (TUBE.x - w) * 0.5
	var y0: = TUBE.y - TRACE_FOOT
	_trace.draw_line(Vector2(x0, y0), Vector2(x0 + w, y0), Color(GOLD, 0.07 * a), 1.0)
	for k in _ghosts.size():
		_trace.draw_polyline(_ghosts[k] as PackedVector2Array, Color(GOLD, (0.2 if k == 0 else 0.09) * a), 1.2, true)
	_trace.draw_polyline(_pts, Color(GOLD, 0.15 * a), 4.0, true)
	_trace.draw_polyline(_pts, Color(GOLD, 0.95 * a), 1.3, true)

	var ink: = Color(1.0, 1.0, 1.0, 0.22 * a)
	var m: = 7.0
	var l: = 9.0
	for cx: float in [m, TUBE.x - m]:
		for cy: float in [m, TUBE.y - m]:
			var sx: = 1.0 if cx < TUBE.x * 0.5 else -1.0
			var sy: = 1.0 if cy < TUBE.y * 0.5 else -1.0
			_trace.draw_polyline(PackedVector2Array([Vector2(cx, cy + sy * l), Vector2(cx, cy), Vector2(cx + sx * l, cy)]), 
				ink, 1.0)



func rect() -> Rect2:
	return Rect2(position, size) if visible and modulate.a > 0.02 else Rect2()
