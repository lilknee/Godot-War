extends RefCounted


static var _cut_d29c8e_1: bool = false
static var _cut_d29c8e_2: bool = false
static var _cut_d29c8e_3: bool = false
static var _cut_d29c8e_4: bool = false
static var _cut_d29c8e_5: bool = false
static var _cut_d29c8e_6: bool = false
static var _cut_d29c8e_7: bool = false
static var _cut_d29c8e_8: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const WORDS: = preload("res://scripts/ui/campaign_map_words.gd")
const STANCE_IN: = Vector2(1100.0, 1900.0)
const STANCE_BACK: = 560.0
const HANDLE: = Vector2(12.0, 34.0)
static var INK: = Color(0.11, 0.13, 0.14)
var dragging: = -1
var drag_col: = -1
var hover_edge: = -1
static var _stance_font: Font = null
static func stance_font() -> Font:
	if not _cut_d29c8e_1:
		_cut_d29c8e_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_staff.gd:stance_font")
	var _cut: Font
	return _cut
static func warm() -> void :
	if not _cut_d29c8e_2:
		_cut_d29c8e_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_staff.gd:warm")
func _mine(map) -> Dictionary:
	if not _cut_d29c8e_3:
		_cut_d29c8e_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_staff.gd:_mine")
	var _cut: Dictionary
	return _cut
func stance_words(map, words, zoom: float) -> void :
	if not _cut_d29c8e_4:
		_cut_d29c8e_4 = true
		print("[demo-cut] res://scripts/ui/campaign_map_staff.gd:stance_words")
func draw(map, ci: CanvasItem, words, zoom: float) -> void :
	if not _cut_d29c8e_5:
		_cut_d29c8e_5 = true
		print("[demo-cut] res://scripts/ui/campaign_map_staff.gd:draw")
func _handle_at(map, x: float) -> Vector2:
	if not _cut_d29c8e_6:
		_cut_d29c8e_6 = true
		print("[demo-cut] res://scripts/ui/campaign_map_staff.gd:_handle_at")
	var _cut: Vector2
	return _cut
func _handle(ci: CanvasItem, m: Vector2, hot: bool) -> void :
	if not _cut_d29c8e_7:
		_cut_d29c8e_7 = true
		print("[demo-cut] res://scripts/ui/campaign_map_staff.gd:_handle")
func input(map, e: InputEvent) -> bool:
	if not _cut_d29c8e_8:
		_cut_d29c8e_8 = true
		print("[demo-cut] res://scripts/ui/campaign_map_staff.gd:input")
	var _cut: bool
	return _cut
