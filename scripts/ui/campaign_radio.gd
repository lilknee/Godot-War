extends Control


static var _cut_49ba39_1: bool = false
static var _cut_49ba39_2: bool = false
static var _cut_49ba39_3: bool = false
static var _cut_49ba39_4: bool = false
static var _cut_49ba39_5: bool = false
static var _cut_49ba39_6: bool = false
static var _cut_49ba39_7: bool = false
static var _cut_49ba39_8: bool = false
static var _cut_49ba39_9: bool = false
static var _cut_49ba39_10: bool = false
static var _cut_49ba39_11: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const LINE: = 25.0
const H: = 20.0
const MOST: = 5
const KEEP: = 240.0
const W_MAX: = 620.0
const SLIDE: = 0.28
const LOSS: = ["is lost", "overrun", "has fallen", "is cut off", "surrendered", "were lost", "destroyed", 
	"killed", "was hit", "were taken", "was taken"]
var map = null
var lines: Array = []
var hover: = -1
var _born: = {}
var _sliding: = false
func setup(m) -> void :
	if not _cut_49ba39_1:
		_cut_49ba39_1 = true
		print("[demo-cut] res://scripts/ui/campaign_radio.gd:setup")
func refresh() -> void :
	if not _cut_49ba39_2:
		_cut_49ba39_2 = true
		print("[demo-cut] res://scripts/ui/campaign_radio.gd:refresh")
static func _split(s: String) -> Array:
	if not _cut_49ba39_3:
		_cut_49ba39_3 = true
		print("[demo-cut] res://scripts/ui/campaign_radio.gd:_split")
	var _cut: Array
	return _cut
static func _kind(s: String) -> int:
	if not _cut_49ba39_4:
		_cut_49ba39_4 = true
		print("[demo-cut] res://scripts/ui/campaign_radio.gd:_kind")
	var _cut: int
	return _cut
func _layout() -> void :
	if not _cut_49ba39_5:
		_cut_49ba39_5 = true
		print("[demo-cut] res://scripts/ui/campaign_radio.gd:_layout")
func _line_w(e: Dictionary) -> float:
	if not _cut_49ba39_6:
		_cut_49ba39_6 = true
		print("[demo-cut] res://scripts/ui/campaign_radio.gd:_line_w")
	var _cut: float
	return _cut
func _line_at(p: Vector2) -> int:
	if not _cut_49ba39_7:
		_cut_49ba39_7 = true
		print("[demo-cut] res://scripts/ui/campaign_radio.gd:_line_at")
	var _cut: int
	return _cut
func _gui_input(e: InputEvent) -> void :
	if not _cut_49ba39_8:
		_cut_49ba39_8 = true
		print("[demo-cut] res://scripts/ui/campaign_radio.gd:_gui_input")
func _notification(what: int) -> void :
	if not _cut_49ba39_9:
		_cut_49ba39_9 = true
		print("[demo-cut] res://scripts/ui/campaign_radio.gd:_notification")
func _process(_delta: float) -> void :
	if not _cut_49ba39_10:
		_cut_49ba39_10 = true
		print("[demo-cut] res://scripts/ui/campaign_radio.gd:_process")
func _draw() -> void :
	if not _cut_49ba39_11:
		_cut_49ba39_11 = true
		print("[demo-cut] res://scripts/ui/campaign_radio.gd:_draw")
