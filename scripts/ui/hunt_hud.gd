class_name HuntHud
extends CanvasLayer


static var _cut_e7d623_1: bool = false
static var _cut_e7d623_2: bool = false
static var _cut_e7d623_3: bool = false
static var _cut_e7d623_4: bool = false
static var _cut_e7d623_5: bool = false
static var _cut_e7d623_6: bool = false
static var _cut_e7d623_7: bool = false
static var _cut_e7d623_8: bool = false
static var _cut_e7d623_9: bool = false
static var _cut_e7d623_10: bool = false
static var _cut_e7d623_11: bool = false
static var _cut_e7d623_12: bool = false
static var _cut_e7d623_13: bool = false
static var _cut_e7d623_14: bool = false
const PLATE: = Vector2(268.0, 100.0)
const TOP: = 14.0
const RIGHT: = 14.0
const FEED_S: = 7.0
const FEED_MOST: = 4
const ROW_H: = 22.0
static var LINE_COL: = Color(1.0, 0.42, 0.3)
var hunt: Hunt = null
var game: Node = null
var feed: Array = []
var watching: = ""
var _say: = ""
var _top: _Top = null
var _watch: _Watch = null
var _over: _Over = null
var shop: HuntShopView = null
var _was_out: = false
func setup(h: Hunt) -> void :
	if not _cut_e7d623_1:
		_cut_e7d623_1 = true
		print("[demo-cut] res://scripts/ui/hunt_hud.gd:setup")
func say(words: String) -> void :
	if not _cut_e7d623_2:
		_cut_e7d623_2 = true
		print("[demo-cut] res://scripts/ui/hunt_hud.gd:say")
func feed_line(words: String) -> void :
	if not _cut_e7d623_3:
		_cut_e7d623_3 = true
		print("[demo-cut] res://scripts/ui/hunt_hud.gd:feed_line")
func feed_for(p, words: String) -> void :
	if not _cut_e7d623_4:
		_cut_e7d623_4 = true
		print("[demo-cut] res://scripts/ui/hunt_hud.gd:feed_for")
func _tuck():
	if not _cut_e7d623_5:
		_cut_e7d623_5 = true
		print("[demo-cut] res://scripts/ui/hunt_hud.gd:_tuck")
func _radar():
	if not _cut_e7d623_6:
		_cut_e7d623_6 = true
		print("[demo-cut] res://scripts/ui/hunt_hud.gd:_radar")
func _place() -> void :
	if not _cut_e7d623_7:
		_cut_e7d623_7 = true
		print("[demo-cut] res://scripts/ui/hunt_hud.gd:_place")
func _process(delta: float) -> void :
	if not _cut_e7d623_8:
		_cut_e7d623_8 = true
		print("[demo-cut] res://scripts/ui/hunt_hud.gd:_process")
func _unhandled_input(e: InputEvent) -> void :
	if not _cut_e7d623_9:
		_cut_e7d623_9 = true
		print("[demo-cut] res://scripts/ui/hunt_hud.gd:_unhandled_input")
func toggle_shop() -> void :
	if not _cut_e7d623_10:
		_cut_e7d623_10 = true
		print("[demo-cut] res://scripts/ui/hunt_hud.gd:toggle_shop")
func _watch_next(d: int) -> void :
	if not _cut_e7d623_11:
		_cut_e7d623_11 = true
		print("[demo-cut] res://scripts/ui/hunt_hud.gd:_watch_next")
func watch(seat: String) -> void :
	if not _cut_e7d623_12:
		_cut_e7d623_12 = true
		print("[demo-cut] res://scripts/ui/hunt_hud.gd:watch")
func _ours() -> Vector3i:
	if not _cut_e7d623_13:
		_cut_e7d623_13 = true
		print("[demo-cut] res://scripts/ui/hunt_hud.gd:_ours")
	var _cut: Vector3i
	return _cut
func _line_word() -> Array:
	if not _cut_e7d623_14:
		_cut_e7d623_14 = true
		print("[demo-cut] res://scripts/ui/hunt_hud.gd:_line_word")
	var _cut: Array
	return _cut
class _Top:
	extends Control
	var hud: HuntHud
	func _ready() -> void :
		pass
	func _shop_rect() -> Rect2:
		var _cut: Rect2
		return _cut
	func _build_rect() -> Rect2:
		var _cut: Rect2
		return _cut
	func _gui_input(e: InputEvent) -> void :
		pass
	func _draw() -> void :
		pass
class _Over:
	extends Control
	var hud: HuntHud
	func _ready() -> void :
		pass
	func _draw() -> void :
		pass
	func _circle(cam: Camera3D, vp: Vector2, c: Vector2, rr: float, col: Color, w: float, dotted: bool) -> void :
		pass
	func _radar(h: Hunt) -> void :
		pass
	func _radar_circle(rd: RtsRadar, at: Vector2, box: Rect2, c: Vector2, rr: float, col: Color) -> void :
		pass
class _Watch:
	extends Control
	var hud: HuntHud
	func _ready() -> void :
		pass
	func _gui_input(e: InputEvent) -> void :
		pass
	func _draw() -> void :
		pass
