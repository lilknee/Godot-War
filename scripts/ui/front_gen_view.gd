class_name FrontGenView
extends Control


static var _cut_f16d7b_1: bool = false
static var _cut_f16d7b_2: bool = false
static var _cut_f16d7b_3: bool = false
static var _cut_f16d7b_4: bool = false
static var _cut_f16d7b_5: bool = false
static var _cut_f16d7b_6: bool = false
static var _cut_f16d7b_7: bool = false
static var _cut_f16d7b_8: bool = false
static var _cut_f16d7b_9: bool = false
static var _cut_f16d7b_10: bool = false
static var _cut_f16d7b_11: bool = false
static var _cut_f16d7b_12: bool = false
static var _cut_f16d7b_13: bool = false
static var _cut_f16d7b_14: bool = false
static var _cut_f16d7b_15: bool = false
static var _cut_f16d7b_16: bool = false
static var _cut_f16d7b_17: bool = false
static var _cut_f16d7b_18: bool = false
static var _cut_f16d7b_19: bool = false
static var _cut_f16d7b_20: bool = false
static var _cut_f16d7b_21: bool = false
static var _cut_f16d7b_22: bool = false
static var _cut_f16d7b_23: bool = false
static var _cut_f16d7b_24: bool = false
static var _cut_f16d7b_25: bool = false
static var _cut_f16d7b_26: bool = false
static var _cut_f16d7b_27: bool = false
static var _cut_f16d7b_28: bool = false
static var _cut_f16d7b_29: bool = false
static var _cut_f16d7b_30: bool = false
static var _cut_f16d7b_31: bool = false
static var _cut_f16d7b_32: bool = false
static var _cut_f16d7b_33: bool = false
signal changed(code: String)
const PIC_MAX: = 476.0
const PIC_SHARE: = 0.42
const LARGE_W: = 952
const GAP: = 28.0
const SEG_GAP: = 8.0
const SEG_W_MAX: = 250.0
const ROWS_Y: = 68.0
const LOW: = 290.0
var local: MapGenPage.Local = null
var locked: = false
var small_only: = false: set = set_small_only
var keep: = Rect2()
var _hover: = ""
var _hits: Array = []
var _pic: Control = null
var _hair: Control = null
var _side: = 0.0
func _init() -> void :
	if not _cut_f16d7b_1:
		_cut_f16d7b_1 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_init")
func _enter_tree() -> void :
	if not _cut_f16d7b_2:
		_cut_f16d7b_2 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_enter_tree")
func _exit_tree() -> void :
	if not _cut_f16d7b_3:
		_cut_f16d7b_3 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_exit_tree")
func _ready() -> void :
	if not _cut_f16d7b_4:
		_cut_f16d7b_4 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_ready")
func code_now() -> String:
	if not _cut_f16d7b_5:
		_cut_f16d7b_5 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:code_now")
	var _cut: String
	return _cut
func ready_to_play() -> bool:
	if not _cut_f16d7b_6:
		_cut_f16d7b_6 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:ready_to_play")
	var _cut: bool
	return _cut
func _size_now() -> int:
	if not _cut_f16d7b_7:
		_cut_f16d7b_7 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_size_now")
	var _cut: int
	return _cut
func set_small_only(v: bool) -> void :
	if not _cut_f16d7b_8:
		_cut_f16d7b_8 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:set_small_only")
func _hold_small() -> void :
	if not _cut_f16d7b_9:
		_cut_f16d7b_9 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_hold_small")
func show_map(code: String) -> void :
	if not _cut_f16d7b_10:
		_cut_f16d7b_10 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:show_map")
func forget() -> void :
	if not _cut_f16d7b_11:
		_cut_f16d7b_11 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:forget")
func set_keep(r: Rect2) -> void :
	if not _cut_f16d7b_12:
		_cut_f16d7b_12 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:set_keep")
func _on_local() -> void :
	if not _cut_f16d7b_13:
		_cut_f16d7b_13 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_on_local")
func _wear() -> void :
	if not _cut_f16d7b_14:
		_cut_f16d7b_14 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_wear")
func _lay() -> void :
	if not _cut_f16d7b_15:
		_cut_f16d7b_15 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_lay")
func _cols() -> int:
	if not _cut_f16d7b_16:
		_cut_f16d7b_16 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_cols")
	var _cut: int
	return _cut
func _seg_h() -> float:
	if not _cut_f16d7b_17:
		_cut_f16d7b_17 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_seg_h")
	var _cut: float
	return _cut
func _cells() -> int:
	if not _cut_f16d7b_18:
		_cut_f16d7b_18 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_cells")
	var _cut: int
	return _cut
func _lines() -> int:
	if not _cut_f16d7b_19:
		_cut_f16d7b_19 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_lines")
	var _cut: int
	return _cut
func _left() -> float:
	if not _cut_f16d7b_20:
		_cut_f16d7b_20 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_left")
	var _cut: float
	return _cut
func _room(y0: float, y1: float) -> float:
	if not _cut_f16d7b_21:
		_cut_f16d7b_21 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_room")
	var _cut: float
	return _cut
func _seg_w() -> float:
	if not _cut_f16d7b_22:
		_cut_f16d7b_22 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_seg_w")
	var _cut: float
	return _cut
func _cell_rect(i: int) -> Rect2:
	if not _cut_f16d7b_23:
		_cut_f16d7b_23 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_cell_rect")
	var _cut: Rect2
	return _cut
func row_rect(row: int) -> Rect2:
	if not _cut_f16d7b_24:
		_cut_f16d7b_24 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:row_rect")
	var _cut: Rect2
	return _cut
func plate_rect() -> Rect2:
	if not _cut_f16d7b_25:
		_cut_f16d7b_25 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:plate_rect")
	var _cut: Rect2
	return _cut
func code_rect() -> Rect2:
	if not _cut_f16d7b_26:
		_cut_f16d7b_26 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:code_rect")
	var _cut: Rect2
	return _cut
func parts() -> Array:
	if not _cut_f16d7b_27:
		_cut_f16d7b_27 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:parts")
	var _cut: Array
	return _cut
func _draw() -> void :
	if not _cut_f16d7b_28:
		_cut_f16d7b_28 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_draw")
func _hit(at: Vector2) -> String:
	if not _cut_f16d7b_29:
		_cut_f16d7b_29 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_hit")
	var _cut: String
	return _cut
func press(id: String) -> void :
	if not _cut_f16d7b_30:
		_cut_f16d7b_30 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:press")
func _size_row(r: int) -> bool:
	if not _cut_f16d7b_31:
		_cut_f16d7b_31 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_size_row")
	var _cut: bool
	return _cut
func _gui_input(e: InputEvent) -> void :
	if not _cut_f16d7b_32:
		_cut_f16d7b_32 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_gui_input")
func _notification(what: int) -> void :
	if not _cut_f16d7b_33:
		_cut_f16d7b_33 = true
		print("[demo-cut] res://scripts/ui/front_gen_view.gd:_notification")
class _Plan extends Control:
	var tex: Texture2D = null
	static var _shader: Shader = null
	func _init() -> void :
		pass
	func wear(t: Texture2D) -> void :
		pass
	func _draw() -> void :
		pass
class _Line extends Control:
	func _init() -> void :
		pass
	func _draw() -> void :
		pass
