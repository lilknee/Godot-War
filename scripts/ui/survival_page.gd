class_name SurvivalPage
extends CanvasLayer


static var _cut_70df1f_1: bool = false
static var _cut_70df1f_2: bool = false
static var _cut_70df1f_3: bool = false
static var _cut_70df1f_4: bool = false
static var _cut_70df1f_5: bool = false
static var _cut_70df1f_6: bool = false
static var _cut_70df1f_7: bool = false
static var _cut_70df1f_8: bool = false
static var _cut_70df1f_9: bool = false
static var _cut_70df1f_10: bool = false
static var _cut_70df1f_11: bool = false
static var _cut_70df1f_12: bool = false
signal deployed()
signal backed()
const MARGIN: = 72.0
const TITLE_Y: = 92.0
const PANEL_Y: = 120.0
const PANEL_W: = 1000.0
const PAD: = 24.0
const COLS: = 6
const CARD_GAP: = 10.0
const CARD_ASPECT: = 424.0 / 512.0
const BUTTON: = Vector2(204.0, 50.0)
const PULSE: = 0.22
const WARN_FOR: = 1.1
var cfg: MatchConfig = null
var army: Army = null
var _root: Control = null
var _cards: Array = []
var _deploy = null
var _back = null
var _panel: = Rect2()
var _inf_y: = 0.0
var _veh_y: = 0.0
var _foot_y: = 0.0
var _warn: = 0.0
var _said: = ""
var _best: = 0
func _ready() -> void :
	if not _cut_70df1f_1:
		_cut_70df1f_1 = true
		print("[demo-cut] res://scripts/ui/survival_page.gd:_ready")
func _record() -> int:
	if not _cut_70df1f_2:
		_cut_70df1f_2 = true
		print("[demo-cut] res://scripts/ui/survival_page.gd:_record")
	var _cut: int
	return _cut
func _go() -> void :
	if not _cut_70df1f_3:
		_cut_70df1f_3 = true
		print("[demo-cut] res://scripts/ui/survival_page.gd:_go")
func step_card(u: _Card, n: int) -> void :
	if not _cut_70df1f_4:
		_cut_70df1f_4 = true
		print("[demo-cut] res://scripts/ui/survival_page.gd:step_card")
static func _word(n: int) -> String:
	if not _cut_70df1f_5:
		_cut_70df1f_5 = true
		print("[demo-cut] res://scripts/ui/survival_page.gd:_word")
	var _cut: String
	return _cut
func _refuse(why: String) -> void :
	if not _cut_70df1f_6:
		_cut_70df1f_6 = true
		print("[demo-cut] res://scripts/ui/survival_page.gd:_refuse")
func _refresh() -> void :
	if not _cut_70df1f_7:
		_cut_70df1f_7 = true
		print("[demo-cut] res://scripts/ui/survival_page.gd:_refresh")
func _process(delta: float) -> void :
	if not _cut_70df1f_8:
		_cut_70df1f_8 = true
		print("[demo-cut] res://scripts/ui/survival_page.gd:_process")
func _layout() -> void :
	if not _cut_70df1f_9:
		_cut_70df1f_9 = true
		print("[demo-cut] res://scripts/ui/survival_page.gd:_layout")
func _draw_root(c: Control) -> void :
	if not _cut_70df1f_10:
		_cut_70df1f_10 = true
		print("[demo-cut] res://scripts/ui/survival_page.gd:_draw_root")
func _draw_panel(c: Control) -> void :
	if not _cut_70df1f_11:
		_cut_70df1f_11 = true
		print("[demo-cut] res://scripts/ui/survival_page.gd:_draw_panel")
func _input_root(e: InputEvent) -> void :
	if not _cut_70df1f_12:
		_cut_70df1f_12 = true
		print("[demo-cut] res://scripts/ui/survival_page.gd:_input_root")
class _Root:
	extends Control
	var page = null
	func _draw() -> void :
		pass
	func _unhandled_input(e: InputEvent) -> void :
		pass
class _Card:
	extends Control
	var page = null
	var card: Dictionary = {}
	var tex: Texture2D = null
	var hover: = false
	var pulse: = 0.0
	var _pic: Control = null
	func _init() -> void :
		pass
	func _ready() -> void :
		pass
	func _gui_input(e: InputEvent) -> void :
		pass
	func _notification(what: int) -> void :
		pass
	func _draw() -> void :
		pass
