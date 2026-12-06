class_name CampaignDescent
extends Control


static var _cut_8f7b2b_1: bool = false
static var _cut_8f7b2b_2: bool = false
static var _cut_8f7b2b_3: bool = false
static var _cut_8f7b2b_4: bool = false
static var _cut_8f7b2b_5: bool = false
static var _cut_8f7b2b_6: bool = false
static var _cut_8f7b2b_7: bool = false
static var _cut_8f7b2b_8: bool = false
static var _cut_8f7b2b_9: bool = false
static var _cut_8f7b2b_10: bool = false
static var _cut_8f7b2b_11: bool = false
static var _cut_8f7b2b_12: bool = false
static var _cut_8f7b2b_13: bool = false
static var _cut_8f7b2b_14: bool = false
static var _cut_8f7b2b_15: bool = false
static var _cut_8f7b2b_16: bool = false
static var _cut_8f7b2b_17: bool = false
static var _cut_8f7b2b_18: bool = false
const SHADER: = "res://shaders/campaign_descent.gdshader"
const CLOUDS: = "res://Assets/Campaign/map/clouds.png"
static var enabled: = not UserArgs.args.has("--olddescent")
static var style_force: = _style_arg()
static func _style_arg() -> int:
	for a in UserArgs.args:
		if String(a).begins_with("--descentstyle="):
			return int(String(a).substr(15))
	return -1
enum Phase{IDLE, FALL, BREAK}
const EARLY: = 1.25
const FLOOR: = 132.0
const CRUISE: = 1.3
const LAND: = 120.0
const BREAK_MIN: = 0.95
const BREAK_PER: = 1.1
const BREAK_MAX: = 1.5
const STREAM: = 1.1
const STREAM_K: = 1.4
const BURST: = 3.2
const INK_S: = 0.3
const VEIL_S: = 0.6
const CARD_IN: = 0.8
const CARD_S: = 0.55
const SKY: = [
	{"cover": 0.34, "haze": 0.05, "snow": 0.0, "shade": 0.55, "wind": 2.0, "wall": 0.7}, 
	{"cover": 0.62, "haze": 0.12, "snow": 0.0, "shade": 0.3, "wind": 3.0, "wall": 0.85}, 
	{"cover": 0.56, "haze": 0.14, "snow": 1.0, "shade": 0.26, "wind": 3.5, "wall": 0.85}, 
	{"cover": 0.76, "haze": 0.28, "snow": 2.4, "shade": 0.12, "wind": 14.0, "wall": 0.95}, 
	{"cover": 0.4, "haze": 0.45, "snow": 0.0, "shade": 0.0, "wind": 1.0, "wall": 0.9}, 
	{"cover": 0.6, "haze": 0.15, "snow": 0.45, "shade": 0.26, "wind": 4.0, "wall": 0.85}, 
]
static var COLOURS: = {
	MatchConfig.Style.SNOW: [Color(0.97, 0.975, 0.98), Color(0.7, 0.74, 0.8), Color(0.84, 0.87, 0.91), 
		Color(0.97, 0.98, 1.0)], 
	MatchConfig.Style.GRASS: [Color(0.97, 0.975, 0.98), Color(0.69, 0.72, 0.76), Color(0.82, 0.86, 0.89), 
		Color(0.95, 0.96, 0.97)], 
	MatchConfig.Style.DESERT: [Color(0.97, 0.94, 0.88), Color(0.76, 0.69, 0.6), Color(0.88, 0.83, 0.74), 
		Color(0.82, 0.74, 0.62)], 
}
const LAYERS: = [3, 3, 4, 5, 5, 5, 6, 6]
const TAPS: = [4, 6, 8, 12, 14, 16, 18, 20]
const WARM_FRAMES: = 3
var campaign = null
var phase: = Phase.IDLE
var sector: = -1
var at: = Vector2.ZERO
var t: = 0.0
var veil: = 0.0
var ink: = 1.0
var map_a: = 1.0
var card_a: = 0.0
var stream: = 0.0
var wall_d: = -1.0
var _u: = 0.0
var _v: = 0.0
var _u_aim: = 0.0
var _u_floor: = 0.0
var _u_end: = 0.0
var _stream_v: = 0.0
var _since: = -2.0
var _until: = 1000000000.0
var _wall_m: = -1000.0
var _wall_d0: = -1.0
var _drift: = Vector2.ZERO
var _drift_v: = Vector2.ZERO
var _sky: Dictionary = SKY[1]
var _layers: = 5
var _b_t: = 0.0
var _b_len: = 1.0
var _b_u: = 0.0
var _b_v: = 0.0
var _driving: = false
var _written: = 0.0
var _seen_u: = INF
var _seen_v: = 0.0
var _rect: ColorRect = null
var _card: _Card = null
var mat: ShaderMaterial = null
var _warm: = WARM_FRAMES
func setup(c) -> void :
	if not _cut_8f7b2b_1:
		_cut_8f7b2b_1 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:setup")
func can_fall() -> bool:
	if not _cut_8f7b2b_2:
		_cut_8f7b2b_2 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:can_fall")
	var _cut: bool
	return _cut
func busy() -> bool:
	if not _cut_8f7b2b_3:
		_cut_8f7b2b_3 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:busy")
	var _cut: bool
	return _cut
func falling() -> bool:
	if not _cut_8f7b2b_4:
		_cut_8f7b2b_4 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:falling")
	var _cut: bool
	return _cut
func phase_name() -> String:
	if not _cut_8f7b2b_5:
		_cut_8f7b2b_5 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:phase_name")
	var _cut: String
	return _cut
func drive(delta: float) -> void :
	if not _cut_8f7b2b_6:
		_cut_8f7b2b_6 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:drive")
func _watch(dt: float) -> void :
	if not _cut_8f7b2b_7:
		_cut_8f7b2b_7 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:_watch")
func fall(s: int, p: Vector2) -> void :
	if not _cut_8f7b2b_8:
		_cut_8f7b2b_8 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:fall")
func break_through() -> void :
	if not _cut_8f7b2b_9:
		_cut_8f7b2b_9 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:break_through")
func abort() -> void :
	if not _cut_8f7b2b_10:
		_cut_8f7b2b_10 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:abort")
func _fall_step(dt: float) -> void :
	if not _cut_8f7b2b_11:
		_cut_8f7b2b_11 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:_fall_step")
func _break_step(dt: float) -> void :
	if not _cut_8f7b2b_12:
		_cut_8f7b2b_12 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:_break_step")
func put_camera() -> void :
	if not _cut_8f7b2b_13:
		_cut_8f7b2b_13 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:put_camera")
func _end() -> void :
	if not _cut_8f7b2b_14:
		_cut_8f7b2b_14 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:_end")
static func _ease(x: float) -> float:
	if not _cut_8f7b2b_15:
		_cut_8f7b2b_15 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:_ease")
	var _cut: float
	return _cut
func _look(pre: int) -> void :
	if not _cut_8f7b2b_16:
		_cut_8f7b2b_16 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:_look")
func _process(_delta: float) -> void :
	if not _cut_8f7b2b_17:
		_cut_8f7b2b_17 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:_process")
func _warm_frame() -> void :
	if not _cut_8f7b2b_18:
		_cut_8f7b2b_18 = true
		print("[demo-cut] res://scripts/ui/campaign_descent.gd:_warm_frame")
class _Card extends Control:
	const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
	var descent = null
	var title: = ""
	var town: = ""
	var held: = 0
	var _title_font: Font = null
	const PRINT: = Color(0.13, 0.14, 0.16)
	const AT: = 0.76
	const TITLE_PX: = 40
	const LINE_PX: = 11
	func _ready() -> void :
		pass
	func place(s: int) -> void :
		pass
	func box(view: Vector2) -> Vector4:
		var _cut: Vector4
		return _cut
	func _draw() -> void :
		pass
	func _words(f: Font, p: Vector2, s: String, px: int, col: Color) -> float:
		var _cut: float
		return _cut
	func night() -> float:
		var _cut: float
		return _cut
