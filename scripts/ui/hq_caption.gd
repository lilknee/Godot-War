class_name HqCaption
extends Control


































const LOOK: = preload("res://scripts/ui/hud_look.gd")

static var enabled: bool = not UserArgs.args.has("--nohqcaption")
static var _log: bool = UserArgs.args.has("--hqvoicelog") or UserArgs.args.has("--log")

const TYPE_DIR: = "res://Assets/Audio/hq/type/"

const TICKS: = 10


const TYPE_DB: = -9.5
const TICK_GAP: = 0.03

const PX: = 14
const WEIGHT: = 520

const H: = 38.0
const W_MIN: = 200.0
const W_MAX: = 680.0
const X_WORDS: = 40.0
const PAD_R: = 18.0

const LIFT: = 92.0
const PUSH_MOST: = 300.0
const GAP: = 8.0
const PLACE_EVERY: = 0.25

const CPS_MIN: = 14.0
const CPS_MAX: = 40.0
const TYPE_SHARE: = 0.9

const HOLD: = 2.2
const ARRIVE: = 0.16
const LEAVE: = 0.6
const RISE: = 5.0

static var MARK_QUIET: = Color(0.9, 0.91, 0.92)


var host = null

var words: = ""
var typed: = 0
var line: = ""
var alarm: = false

var said: Array = []
var ticks: = 0

var _t: = 0.0
var _t0: = -100.0
var _type_dur: = 1.0
var _until: = -100.0
var _gone: = -1.0
var _born: = -100.0
var _last_tick: = -100.0
var _place_t: = 0.0
var _off: = Vector2.ZERO
var _w: = W_MIN
var _font: Font = null
var _player: AudioStreamPlayer = null
var _shown: = ""


func _ready() -> void :
	name = "HqCaption"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	visible = false
	_font = Dossier.font(WEIGHT, PX, 0.0)
	var r: = AudioStreamRandomizer.new()
	r.playback_mode = AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS
	r.random_pitch = 1.035
	r.random_volume_offset_db = 1.5
	for i in TICKS:
		var p: = TYPE_DIR + "type_%d.wav" % i
		if ResourceLoader.exists(p):
			r.add_stream(-1, load(p))
	if r.streams_count > 0:
		HqVoice.ensure_buses()
		_player = AudioStreamPlayer.new()
		_player.stream = r
		_player.bus = HqVoice.BUS
		_player.volume_db = TYPE_DB
		_player.max_polyphony = 4
		add_child(_player)
	if DisplayServer.get_name() != "headless":

		_font.get_string_size("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 .,'", HORIZONTAL_ALIGNMENT_LEFT, 
			-1, PX)




func say(s: String, speak: float, bad: bool, id: = "") -> void :
	if s == "":
		return
	words = s
	line = id
	alarm = bad
	typed = 0
	var n: = float(s.length())
	_type_dur = clampf(speak * TYPE_SHARE, n / CPS_MAX, n / CPS_MIN)
	_t0 = _t
	_until = _t + maxf(speak, _type_dur) + HOLD

	if _gone >= 0.0 or not visible or _t - _born > ARRIVE:
		_born = _t
	_gone = -1.0
	_w = clampf(X_WORDS + Dossier.width(_font, s, PX) + PAD_R, W_MIN, W_MAX)
	said.append([id, s])
	if _log:
		print("[hqcaption] %s \"%s\" typed over %.2f s, %s mark" % [id, s, _type_dur, "red" if bad else "quiet"])
	_place_t = 0.0
	_place()
	visible = _hidden_by_host() == false
	queue_redraw()



func clear_now() -> void :
	words = ""
	typed = 0
	_gone = -1.0
	_until = -100.0
	visible = false



func up() -> bool:
	return words != "" and (_gone < 0.0 or _t - _gone < LEAVE)



func tick(delta: float) -> void :
	_t += delta
	if words == "":
		return
	if _gone < 0.0 and _t >= _until:
		_gone = _t
	if _gone >= 0.0 and _t - _gone >= LEAVE:
		clear_now()
		return
	var hide: = _hidden_by_host()
	visible = not hide
	var n: = words.length()
	var due: = clampi(int(floor((_t - _t0) / maxf(_type_dur, 0.01) * float(n))), 0, n)
	if due > typed:
		var sound: = false
		for i in range(typed, due):
			sound = sound or not (words[i] in " .,'")
		typed = due
		if sound and not hide:
			_tick()
	_place_t -= delta
	if _place_t <= 0.0:
		_place_t = PLACE_EVERY
		_place()
	var a: = clampf((_t - _born) / ARRIVE, 0.0, 1.0)
	a = lerpf(0.55, 1.0, a * a * (3.0 - 2.0 * a))
	if _gone >= 0.0:
		a *= 1.0 - clampf((_t - _gone) / LEAVE, 0.0, 1.0)
	modulate = Color(1, 1, 1, a)
	var k: = "%d|%d|%d" % [typed, int(_frac() * 160.0), int((_t - _t0) * 30.0) if _t - _t0 < 1.0 else 30]
	if k != _shown:
		_shown = k
		queue_redraw()


func _hidden_by_host() -> bool:
	return host != null and is_instance_valid(host) and bool(host.call("_should_hide"))


func _tick() -> void :
	if _player == null or _t - _last_tick < TICK_GAP:
		return
	_last_tick = _t
	ticks += 1
	_player.play()



func _frac() -> float:
	return clampf((_until - _t) / maxf(_until - _t0, 0.1), 0.0, 1.0)



func _place() -> void :
	var vp: = get_viewport()
	if vp == null:
		return
	var view: = vp.get_visible_rect()
	var home: = Rect2(roundf((view.size.x - _w) * 0.5), view.size.y - LIFT - H, _w, H)
	var off: = Vector2.ZERO
	if is_inside_tree():
		var taken: Array[Rect2] = ScreenFit.standing(get_tree().root, Rect2(Vector2.ZERO, view.size), self)
		var up: = ScreenFit.room_for(home, taken, PackedFloat32Array([0.0]), home.position.y - PUSH_MOST, GAP)
		if up != Vector2.INF:
			off = up
	_off = off

	if visible:
		ScreenFit.clear_frame = Engine.get_process_frames()
	var a: = clampf((_t - _born) / ARRIVE, 0.0, 1.0)
	a = a * a * (3.0 - 2.0 * a)
	position = Vector2(home.position.x + off.x, roundf(home.position.y + off.y + RISE * (1.0 - a)))
	if size != Vector2(_w, H):
		ScreenFit.resize(self, Vector2(_w, H))



func rect() -> Rect2:
	return Rect2(position, size) if visible and up() else Rect2()


func _draw() -> void :
	if words == "":
		return
	var r: = Rect2(Vector2.ZERO, size)
	LOOK.pane(self, r)
	var mid: = Vector2(21.0, roundf(r.size.y * 0.5))
	if host != null and is_instance_valid(host):
		host.call("mark", self, mid, _t - _t0, false, HighCommandAlerts.MARK_RED if alarm else MARK_QUIET)
	var shown: = words.substr(0, typed)
	var base_y: = roundf(r.size.y * 0.5 + float(PX) * 0.36)
	var w: = Dossier.words(self, _font, Vector2(X_WORDS, base_y), shown, PX, Dossier.INK)

	if typed < words.length():
		draw_rect(Rect2(X_WORDS + w + 2.0, base_y - float(PX) * 0.78, 1.6, float(PX) * 0.92), Color(Dossier.INK, 0.85))

	var y: = r.size.y - 5.0
	var x1: = r.size.x - 14.0
	draw_line(Vector2(X_WORDS, y), Vector2(x1, y), Color(1, 1, 1, 0.07), 1.0)
	var col: Color = Color(HighCommandAlerts.MARK_RED, 0.72) if alarm else Color(1, 1, 1, 0.34)
	draw_line(Vector2(X_WORDS, y), Vector2(lerpf(X_WORDS, x1, _frac()), y), col, 1.5, true)
