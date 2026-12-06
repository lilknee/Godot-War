class_name RoyalePactPanel
extends Control


static var _cut_734e92_1: bool = false
static var _cut_734e92_2: bool = false
static var _cut_734e92_3: bool = false
static var _cut_734e92_4: bool = false
static var _cut_734e92_5: bool = false
static var _cut_734e92_6: bool = false
static var _cut_734e92_7: bool = false
static var _cut_734e92_8: bool = false
static var _cut_734e92_9: bool = false
const ROW: = 22.0
const HEAD: = 28.0
const PAD: = 10.0
var hud: RoyaleHud = null
var open: = false
var gift_step: = 0
var _hits: Array = []
var _hover: = Vector2(-1000.0, -1000.0)
var _at: = Vector2.ZERO
var _right: = 0.0
func _ready() -> void :
	if not _cut_734e92_1:
		_cut_734e92_1 = true
		print("[demo-cut] res://scripts/ui/royale_pact_panel.gd:_ready")
func place(at: Vector2, right: Vector2) -> void :
	if not _cut_734e92_2:
		_cut_734e92_2 = true
		print("[demo-cut] res://scripts/ui/royale_pact_panel.gd:place")
func _others(r: Royale) -> Array:
	if not _cut_734e92_3:
		_cut_734e92_3 = true
		print("[demo-cut] res://scripts/ui/royale_pact_panel.gd:_others")
	var _cut: Array
	return _cut
func _offer() -> int:
	if not _cut_734e92_4:
		_cut_734e92_4 = true
		print("[demo-cut] res://scripts/ui/royale_pact_panel.gd:_offer")
	var _cut: int
	return _cut
func _gui_input(e: InputEvent) -> void :
	if not _cut_734e92_5:
		_cut_734e92_5 = true
		print("[demo-cut] res://scripts/ui/royale_pact_panel.gd:_gui_input")
func _notification(what: int) -> void :
	if not _cut_734e92_6:
		_cut_734e92_6 = true
		print("[demo-cut] res://scripts/ui/royale_pact_panel.gd:_notification")
func _do(what: String, team: int) -> void :
	if not _cut_734e92_7:
		_cut_734e92_7 = true
		print("[demo-cut] res://scripts/ui/royale_pact_panel.gd:_do")
func _draw() -> void :
	if not _cut_734e92_8:
		_cut_734e92_8 = true
		print("[demo-cut] res://scripts/ui/royale_pact_panel.gd:_draw")
func _button(at: Vector2, words: String, what: String, team: int, px: int) -> float:
	if not _cut_734e92_9:
		_cut_734e92_9 = true
		print("[demo-cut] res://scripts/ui/royale_pact_panel.gd:_button")
	var _cut: float
	return _cut
