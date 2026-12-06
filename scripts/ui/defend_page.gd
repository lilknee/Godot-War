class_name DefendPage
extends VBoxContainer


static var _cut_61ddb3_1: bool = false
static var _cut_61ddb3_2: bool = false
static var _cut_61ddb3_3: bool = false
static var _cut_61ddb3_4: bool = false
static var _cut_61ddb3_5: bool = false
static var _cut_61ddb3_6: bool = false
static var _cut_61ddb3_7: bool = false
static var _cut_61ddb3_8: bool = false
static var _cut_61ddb3_9: bool = false
static var _cut_61ddb3_10: bool = false
signal back_pressed()
signal start_pressed(setup: DefendSetup)
signal rebuilt()
const COL_W: = 330.0
const SEAT_W: = 160.0
const PICTURE: = 300.0
var setup: DefendSetup = null
var make_button: Callable
var _body: VBoxContainer = null
var _why: = ""
func _init(factory: Callable) -> void :
	if not _cut_61ddb3_1:
		_cut_61ddb3_1 = true
		print("[demo-cut] res://scripts/ui/defend_page.gd:_init")
func _ready() -> void :
	if not _cut_61ddb3_2:
		_cut_61ddb3_2 = true
		print("[demo-cut] res://scripts/ui/defend_page.gd:_ready")
func _option(into: Node, label: String, value: String, cb: Callable, key: = "") -> Button:
	if not _cut_61ddb3_3:
		_cut_61ddb3_3 = true
		print("[demo-cut] res://scripts/ui/defend_page.gd:_option")
	var _cut: Button
	return _cut
func rebuild() -> void :
	if not _cut_61ddb3_4:
		_cut_61ddb3_4 = true
		print("[demo-cut] res://scripts/ui/defend_page.gd:rebuild")
func _note(text: String, colour: = MenuStyle.DIM) -> Control:
	if not _cut_61ddb3_5:
		_cut_61ddb3_5 = true
		print("[demo-cut] res://scripts/ui/defend_page.gd:_note")
	var _cut: Control
	return _cut
func _side_word() -> String:
	if not _cut_61ddb3_6:
		_cut_61ddb3_6 = true
		print("[demo-cut] res://scripts/ui/defend_page.gd:_side_word")
	var _cut: String
	return _cut
func _step_side() -> void :
	if not _cut_61ddb3_7:
		_cut_61ddb3_7 = true
		print("[demo-cut] res://scripts/ui/defend_page.gd:_step_side")
func _seat_row(seat: String) -> Control:
	if not _cut_61ddb3_8:
		_cut_61ddb3_8 = true
		print("[demo-cut] res://scripts/ui/defend_page.gd:_seat_row")
	var _cut: Control
	return _cut
func _changed() -> void :
	if not _cut_61ddb3_9:
		_cut_61ddb3_9 = true
		print("[demo-cut] res://scripts/ui/defend_page.gd:_changed")
func _start() -> void :
	if not _cut_61ddb3_10:
		_cut_61ddb3_10 = true
		print("[demo-cut] res://scripts/ui/defend_page.gd:_start")
