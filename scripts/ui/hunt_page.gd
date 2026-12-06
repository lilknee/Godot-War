class_name HuntPage
extends VBoxContainer


static var _cut_f8cb16_1: bool = false
static var _cut_f8cb16_2: bool = false
static var _cut_f8cb16_3: bool = false
static var _cut_f8cb16_4: bool = false
static var _cut_f8cb16_5: bool = false
static var _cut_f8cb16_6: bool = false
static var _cut_f8cb16_7: bool = false
static var _cut_f8cb16_8: bool = false
static var _cut_f8cb16_9: bool = false
static var _cut_f8cb16_10: bool = false
static var _cut_f8cb16_11: bool = false
static var _cut_f8cb16_12: bool = false
static var _cut_f8cb16_13: bool = false
static var _cut_f8cb16_14: bool = false
signal back_pressed()
signal start_pressed(slots: HuntSlots)
signal rebuilt()
const ROW_W: = 380.0
const SEAT_W: = 300.0
const SEAT_W_MANY: = 172.0
const TEAM_HEAD_W: = 74.0
var slots: HuntSlots = null
var make_button: Callable
var open_army: Callable
var _body: VBoxContainer = null
var _why: = ""
func _init(factory: Callable, army_opener: Callable) -> void :
	if not _cut_f8cb16_1:
		_cut_f8cb16_1 = true
		print("[demo-cut] res://scripts/ui/hunt_page.gd:_init")
func _ready() -> void :
	if not _cut_f8cb16_2:
		_cut_f8cb16_2 = true
		print("[demo-cut] res://scripts/ui/hunt_page.gd:_ready")
func _keep_me() -> void :
	if not _cut_f8cb16_3:
		_cut_f8cb16_3 = true
		print("[demo-cut] res://scripts/ui/hunt_page.gd:_keep_me")
func rebuild() -> void :
	if not _cut_f8cb16_4:
		_cut_f8cb16_4 = true
		print("[demo-cut] res://scripts/ui/hunt_page.gd:rebuild")
func _note(text: String, colour: = MenuStyle.DIM) -> Control:
	if not _cut_f8cb16_5:
		_cut_f8cb16_5 = true
		print("[demo-cut] res://scripts/ui/hunt_page.gd:_note")
	var _cut: Control
	return _cut
func _seat_row(seat: String) -> Control:
	if not _cut_f8cb16_6:
		_cut_f8cb16_6 = true
		print("[demo-cut] res://scripts/ui/hunt_page.gd:_seat_row")
	var _cut: Control
	return _cut
func _seat_word(seat: String) -> String:
	if not _cut_f8cb16_7:
		_cut_f8cb16_7 = true
		print("[demo-cut] res://scripts/ui/hunt_page.gd:_seat_word")
	var _cut: String
	return _cut
func _next_seat(from: String) -> String:
	if not _cut_f8cb16_8:
		_cut_f8cb16_8 = true
		print("[demo-cut] res://scripts/ui/hunt_page.gd:_next_seat")
	var _cut: String
	return _cut
func _move_me(to: String) -> void :
	if not _cut_f8cb16_9:
		_cut_f8cb16_9 = true
		print("[demo-cut] res://scripts/ui/hunt_page.gd:_move_me")
static var fill_on: bool = not UserArgs.args.has("--oldhuntfill")
func _fill_teams() -> void :
	if not _cut_f8cb16_10:
		_cut_f8cb16_10 = true
		print("[demo-cut] res://scripts/ui/hunt_page.gd:_fill_teams")
func _changed() -> void :
	if not _cut_f8cb16_11:
		_cut_f8cb16_11 = true
		print("[demo-cut] res://scripts/ui/hunt_page.gd:_changed")
func _start() -> void :
	if not _cut_f8cb16_12:
		_cut_f8cb16_12 = true
		print("[demo-cut] res://scripts/ui/hunt_page.gd:_start")
static func ground_word(g: int) -> String:
	if not _cut_f8cb16_13:
		_cut_f8cb16_13 = true
		print("[demo-cut] res://scripts/ui/hunt_page.gd:ground_word")
	var _cut: String
	return _cut
static func next_ground(g: int) -> int:
	if not _cut_f8cb16_14:
		_cut_f8cb16_14 = true
		print("[demo-cut] res://scripts/ui/hunt_page.gd:next_ground")
	var _cut: int
	return _cut
