class_name DefendHud
extends CanvasLayer


static var _cut_eb4692_1: bool = false
static var _cut_eb4692_2: bool = false
static var _cut_eb4692_3: bool = false
static var _cut_eb4692_4: bool = false
static var _cut_eb4692_5: bool = false
static var _cut_eb4692_6: bool = false
static var _cut_eb4692_7: bool = false
static var _cut_eb4692_8: bool = false
static var _cut_eb4692_9: bool = false
static var _cut_eb4692_10: bool = false
static var _cut_eb4692_11: bool = false
static var _cut_eb4692_12: bool = false
static var _cut_eb4692_13: bool = false
static var _cut_eb4692_14: bool = false
static var _cut_eb4692_15: bool = false
static var _cut_eb4692_16: bool = false
static var _cut_eb4692_17: bool = false
static var _cut_eb4692_18: bool = false
static var _cut_eb4692_19: bool = false
static var _cut_eb4692_20: bool = false
static var _cut_eb4692_21: bool = false
static var _cut_eb4692_22: bool = false
const PLATE: = Vector2(430.0, 50.0)
const TOP: = 12.0
const FEED_S: = 6.0
const FEED_MOST: = 3
static var COL_OURS: = Color(0.36, 0.58, 0.88)
static var COL_THEIRS: = Color(1.0, 0.5, 0.44)
const D: = 8.0
const STEP: = 34.0
const BANNER: = Vector2(300.0, 66.0)
const BANNER_GAP: = 7.0
const HOT_S: = 10.0
const TICK_S: = 5
const IN_S: = 3.5
const CHEV_GAP: = 16.0
const CHEV_W: = 3.8
const CHEV_L: = 3.4
const CHEV_BACK: = 0.9
const CHEV_NOTCH: = 0.25
const OCC_RAYS: = 6
static var WARN_COL: = Color(1.0, 0.34, 0.22)
const BAND_GAP: = 90.0
const BAND_SPEED: = 38.0
const ENTRY_R: = 15.0
const TICK_SOUNDS: = ["res://Assets/Audio/ui_tick_0.wav", "res://Assets/Audio/ui_tick_1.wav", 
	"res://Assets/Audio/ui_tick_2.wav"]
const IN_SOUND: = "res://Assets/Audio/radio_up_0.wav"
const SOUND_DB: = -12.0
var defend: Defend = null
var feed: Array = []
var _plate: _Plate = null
var _over: _Over = null
var _sig: = ""
var _banner: _Banner = null
var fight_t: = 0.0
var left_view: = 0.0
var _left_got: = -1.0
var _ticked: = -1
var _phase_was: = -1
var in_t: = -1.0
var _audio: AudioStreamPlayer = null
var _chev: Array = []
var _chev_serial: = -1
var _occ: = {}
var _occ_next: = 0
func setup(d: Defend) -> void :
	if not _cut_eb4692_1:
		_cut_eb4692_1 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:setup")
func heard() -> void :
	if not _cut_eb4692_2:
		_cut_eb4692_2 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:heard")
func local_line(words: String) -> void :
	if not _cut_eb4692_3:
		_cut_eb4692_3 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:local_line")
func me() -> int:
	if not _cut_eb4692_4:
		_cut_eb4692_4 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:me")
	var _cut: int
	return _cut
func col(team: int) -> Color:
	if not _cut_eb4692_5:
		_cut_eb4692_5 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:col")
	var _cut: Color
	return _cut
func warn_col() -> Color:
	if not _cut_eb4692_6:
		_cut_eb4692_6 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:warn_col")
	var _cut: Color
	return _cut
func _ui_on() -> bool:
	if not _cut_eb4692_7:
		_cut_eb4692_7 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:_ui_on")
	var _cut: bool
	return _cut
func _process(delta: float) -> void :
	if not _cut_eb4692_8:
		_cut_eb4692_8 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:_process")
func plate_w() -> float:
	if not _cut_eb4692_9:
		_cut_eb4692_9 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:plate_w")
	var _cut: float
	return _cut
func _signature() -> String:
	if not _cut_eb4692_10:
		_cut_eb4692_10 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:_signature")
	var _cut: String
	return _cut
func quiet_now() -> bool:
	if not _cut_eb4692_11:
		_cut_eb4692_11 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:quiet_now")
	var _cut: bool
	return _cut
func banner_on() -> bool:
	if not _cut_eb4692_12:
		_cut_eb4692_12 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:banner_on")
	var _cut: bool
	return _cut
func warn_alpha() -> float:
	if not _cut_eb4692_13:
		_cut_eb4692_13 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:warn_alpha")
	var _cut: float
	return _cut
func radar_alpha() -> float:
	if not _cut_eb4692_14:
		_cut_eb4692_14 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:radar_alpha")
	var _cut: float
	return _cut
func banner_caption() -> String:
	if not _cut_eb4692_15:
		_cut_eb4692_15 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:banner_caption")
	var _cut: String
	return _cut
func sign_name() -> String:
	if not _cut_eb4692_16:
		_cut_eb4692_16 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:sign_name")
	var _cut: String
	return _cut
func sign_word() -> String:
	if not _cut_eb4692_17:
		_cut_eb4692_17 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:sign_word")
	var _cut: String
	return _cut
func _hidden_from(cam: Camera3D, p: Vector3) -> bool:
	if not _cut_eb4692_18:
		_cut_eb4692_18 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:_hidden_from")
	var _cut: bool
	return _cut
func _clock(delta: float) -> void :
	if not _cut_eb4692_19:
		_cut_eb4692_19 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:_clock")
func _sound(path: String) -> void :
	if not _cut_eb4692_20:
		_cut_eb4692_20 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:_sound")
func _build_chev() -> void :
	if not _cut_eb4692_21:
		_cut_eb4692_21 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:_build_chev")
func _chevron(c: Vector3, dir: Vector3, along: float, wi: int) -> Array:
	if not _cut_eb4692_22:
		_cut_eb4692_22 = true
		print("[demo-cut] res://scripts/ui/defend_hud.gd:_chevron")
	var _cut: Array
	return _cut
class _Plate:
	extends Control
	var hud: DefendHud
	func _ready() -> void :
		pass
	func _draw() -> void :
		pass
	func _point(d: Defend, kk: int, at: Vector2) -> void :
		pass
class _Over:
	extends Control
	var hud: DefendHud
	func _ready() -> void :
		pass
	func _draw() -> void :
		pass
	func _ways(cam: Camera3D, vp: Vector2, d: Defend) -> void :
		pass
	func _entry(cam: Camera3D, vp: Vector2, at: Vector3, colr: Color, a: float, now: float, clock: String) -> void :
		pass
	func _ground_line(cam: Camera3D, vp: Vector2, a: Vector3, b: Vector3, colr: Color) -> void :
		pass
	func _circle(cam: Camera3D, vp: Vector2, c: Vector3, rr: float, colr: Color, w: float) -> void :
		pass
	func _label(cam: Camera3D, vp: Vector2, c: Vector3, word: String, colr: Color, live: bool) -> void :
		pass
	func _radar(d: Defend) -> void :
		pass
	func _radar_ways(d: Defend, rd: RtsRadar, at: Vector2, box: Rect2) -> void :
		pass
	static func _clip(a: Vector2, b: Vector2, box: Rect2) -> PackedVector2Array:
		var _cut: PackedVector2Array
		return _cut
class _Banner:
	extends Control
	var hud: DefendHud
	func _ready() -> void :
		pass
	func calling() -> bool:
		var _cut: bool
		return _cut
	func big() -> String:
		var _cut: String
		return _cut
	func where() -> String:
		var _cut: String
		return _cut
	func want_w() -> float:
		var _cut: float
		return _cut
	func _draw() -> void :
		pass
