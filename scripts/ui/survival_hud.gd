class_name SurvivalHud
extends CanvasLayer


static var _cut_5d2cb6_1: bool = false
static var _cut_5d2cb6_2: bool = false
static var _cut_5d2cb6_3: bool = false
static var _cut_5d2cb6_4: bool = false
static var _cut_5d2cb6_5: bool = false
static var _cut_5d2cb6_6: bool = false
static var _cut_5d2cb6_7: bool = false
const PLATE: = Vector2(296.0, 64.0)
const TOP: = 14.0
const CALL_FOR: = 3.2
const CALL_FADE: = 0.6
const SEND: = Rect2(206.0, 30.0, 78.0, 24.0)
var survival: Node = null
var _plate: Control = null
var _call: Control = null
var _note: Control = null
var _shown: = ""
var _call_wave: = 0
var _call_t: = -1.0
var _note_shown: = ""
var _hover_send: = false
const ASK_EVERY: = 0.25
var _ask_t: = 0.0
func _ready() -> void :
	if not _cut_5d2cb6_1:
		_cut_5d2cb6_1 = true
		print("[demo-cut] res://scripts/ui/survival_hud.gd:_ready")
class _Plate:
	extends Control
	var hud = null
	func _init() -> void :
		pass
	func _draw() -> void :
		pass
	func _gui_input(e: InputEvent) -> void :
		pass
class _Canvas:
	extends Control
	var hud = null
	var what: = ""
	func _draw() -> void :
		pass
func _process(delta: float) -> void :
	if not _cut_5d2cb6_2:
		_cut_5d2cb6_2 = true
		print("[demo-cut] res://scripts/ui/survival_hud.gd:_process")
static func _fade(t: float, hold: float, fade: float) -> float:
	if not _cut_5d2cb6_3:
		_cut_5d2cb6_3 = true
		print("[demo-cut] res://scripts/ui/survival_hud.gd:_fade")
	var _cut: float
	return _cut
func _key() -> String:
	if not _cut_5d2cb6_4:
		_cut_5d2cb6_4 = true
		print("[demo-cut] res://scripts/ui/survival_hud.gd:_key")
	var _cut: String
	return _cut
func _plate_input(e: InputEvent) -> void :
	if not _cut_5d2cb6_5:
		_cut_5d2cb6_5 = true
		print("[demo-cut] res://scripts/ui/survival_hud.gd:_plate_input")
func _draw_plate(c: Control) -> void :
	if not _cut_5d2cb6_6:
		_cut_5d2cb6_6 = true
		print("[demo-cut] res://scripts/ui/survival_hud.gd:_draw_plate")
func _draw_canvas(c: Control, what: String) -> void :
	if not _cut_5d2cb6_7:
		_cut_5d2cb6_7 = true
		print("[demo-cut] res://scripts/ui/survival_hud.gd:_draw_canvas")
