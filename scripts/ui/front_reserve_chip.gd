class_name FrontReserveChip
extends Control


static var _cut_b2bd14_1: bool = false
static var _cut_b2bd14_2: bool = false
static var _cut_b2bd14_3: bool = false
static var _cut_b2bd14_4: bool = false
static var _cut_b2bd14_5: bool = false
static var _cut_b2bd14_6: bool = false
static var _cut_b2bd14_7: bool = false
static var _cut_b2bd14_8: bool = false
static var _cut_b2bd14_9: bool = false
static var _cut_b2bd14_10: bool = false
static var _cut_b2bd14_11: bool = false
static var _cut_b2bd14_12: bool = false
static var _cut_b2bd14_13: bool = false
static var _cut_b2bd14_14: bool = false
static var _cut_b2bd14_15: bool = false
static var _cut_b2bd14_16: bool = false
static var _cut_b2bd14_17: bool = false
static var _cut_b2bd14_18: bool = false
static var _cut_b2bd14_19: bool = false
static var _cut_b2bd14_20: bool = false
static var _cut_b2bd14_21: bool = false
static var _cut_b2bd14_22: bool = false
static var _cut_b2bd14_23: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const W: = 430.0
const H: = 26.0
const TOP: = 168.0
const RING_R: = 5.0
const RING_W: = 0.42
const DASH: = 3.2
const DASH_GAP: = 2.4
const WAY_W: = 0.34
const LABEL_Y: = 4.6
const ROW_W: = 300.0
const ROW_HEAD: = 26.0
const THUMB: = Vector2(40.0, 33.0)
const THUMB_GAP: = 5.0
const PER_LINE: = 6
const LINES_MOST: = 2
const ROW_PAD: = 12.0
static var GOLD: = Color(1.0, 0.82, 0.48, 0.95)
static var off: bool = UserArgs.args.has("--nofrontreservechip")
static var old_row: bool = UserArgs.args.has("--oldreserverow")
const LORRY_CLEAR: = 13.0
var c = null
var vm: = {}
var _seen: = -1
var _armed_was: = false
var _marks_node: MeshInstance3D = null
var _marks_key: = ""
var _labels: Array[Label3D] = []
var _hits: Array = []
var _hot: = -2
var _pick_was: = ""
var _texs: = {}
var ways: Array = []
func setup(campaign) -> void :
	if not _cut_b2bd14_1:
		_cut_b2bd14_1 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:setup")
static func in_row() -> bool:
	if not _cut_b2bd14_2:
		_cut_b2bd14_2 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:in_row")
	var _cut: bool
	return _cut
static func at_foot() -> bool:
	if not _cut_b2bd14_3:
		_cut_b2bd14_3 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:at_foot")
	var _cut: bool
	return _cut
func glowing() -> bool:
	if not _cut_b2bd14_4:
		_cut_b2bd14_4 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:glowing")
	var _cut: bool
	return _cut
static func view(rs: Dictionary, side: int, force: int, armed: bool, pick: Array = [], keep: = false) -> Dictionary:
	if not _cut_b2bd14_5:
		_cut_b2bd14_5 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:view")
	var _cut: Dictionary
	return _cut
static func lines_most() -> int:
	if not _cut_b2bd14_6:
		_cut_b2bd14_6 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:lines_most")
	var _cut: int
	return _cut
static func row_h(n: int) -> float:
	if not _cut_b2bd14_7:
		_cut_b2bd14_7 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:row_h")
	var _cut: float
	return _cut
func _process(_delta: float) -> void :
	if not _cut_b2bd14_8:
		_cut_b2bd14_8 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:_process")
var _all_armed: = false
func _lay() -> void :
	if not _cut_b2bd14_9:
		_cut_b2bd14_9 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:_lay")
func _hit(p: Vector2) -> int:
	if not _cut_b2bd14_10:
		_cut_b2bd14_10 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:_hit")
	var _cut: int
	return _cut
func _gui_input(ev: InputEvent) -> void :
	if not _cut_b2bd14_11:
		_cut_b2bd14_11 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:_gui_input")
func _notification(what: int) -> void :
	if not _cut_b2bd14_12:
		_cut_b2bd14_12 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:_notification")
func _exit_tree() -> void :
	if not _cut_b2bd14_13:
		_cut_b2bd14_13 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:_exit_tree")
func _outline(g: float) -> PackedVector2Array:
	if not _cut_b2bd14_14:
		_cut_b2bd14_14 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:_outline")
	var _cut: PackedVector2Array
	return _cut
func _tex(id: String) -> Texture2D:
	if not _cut_b2bd14_15:
		_cut_b2bd14_15 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:_tex")
	var _cut: Texture2D
	return _cut
func _draw() -> void :
	if not _cut_b2bd14_16:
		_cut_b2bd14_16 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:_draw")
func _draw_row(armed: bool) -> void :
	if not _cut_b2bd14_17:
		_cut_b2bd14_17 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:_draw_row")
func _marks(rs: Dictionary, side: int) -> void :
	if not _cut_b2bd14_18:
		_cut_b2bd14_18 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:_marks")
func _marks_pass(im: ImmediateMesh, out: Array, armed: bool) -> void :
	if not _cut_b2bd14_19:
		_cut_b2bd14_19 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:_marks_pass")
var _mats: = {}
func _way_mat(over: bool) -> StandardMaterial3D:
	if not _cut_b2bd14_20:
		_cut_b2bd14_20 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:_way_mat")
	var _cut: StandardMaterial3D
	return _cut
static func _head(im: ImmediateMesh, a: Vector3, b: Vector3, col: Color) -> void :
	if not _cut_b2bd14_21:
		_cut_b2bd14_21 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:_head")
static func _way(im: ImmediateMesh, a: Vector3, b: Vector3, col: Color) -> void :
	if not _cut_b2bd14_22:
		_cut_b2bd14_22 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:_way")
static func _ring(im: ImmediateMesh, at: Vector3, radius: float, w: float, col: Color) -> void :
	if not _cut_b2bd14_23:
		_cut_b2bd14_23 = true
		print("[demo-cut] res://scripts/ui/front_reserve_chip.gd:_ring")
