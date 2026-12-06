class_name LabBare
extends CanvasLayer


static var _cut_877e36_1: bool = false
static var _cut_877e36_2: bool = false
static var _cut_877e36_3: bool = false
static var _cut_877e36_4: bool = false
static var _cut_877e36_5: bool = false
static var _cut_877e36_6: bool = false
static var _cut_877e36_7: bool = false
static var _cut_877e36_8: bool = false
static var _cut_877e36_9: bool = false
static var _cut_877e36_10: bool = false
static var _cut_877e36_11: bool = false
static var _cut_877e36_12: bool = false
static var _cut_877e36_13: bool = false
static var _cut_877e36_14: bool = false
static var _cut_877e36_15: bool = false
static var _cut_877e36_16: bool = false
static var _cut_877e36_17: bool = false
const LAYER: = 42
const ALL: = 4294967295
const WORD: = "HIDE UI"
const W: = 70.0
const SKIRMISH: = "res://scripts/modes/skirmish_lab.gd"
const ARROW: = 6.5
const STROKE: = 2.0
const EDGE: = 1.5
const REST: = 0.9
const ON_GROUND: = [[&"trench", ^"WorkFootprint"], [&"tunnels", ^"Plan"]]
static var on: bool = not UserArgs.args.has("--nolabhide")
var page: CanvasLayer = null
var lab = null
var bare: = false
var _b: _Chip = null
var _root: Window = null
var _skirmish: = false
var _hud_off: = false
func _init(p: CanvasLayer = null) -> void :
	if not _cut_877e36_1:
		_cut_877e36_1 = true
		print("[demo-cut] res://scripts/ui/lab_bare.gd:_init")
class _Chip:
	extends Button
	const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
	var bare: = false
	var word: = ""
	func _init() -> void :
		pass
	func dress(v: bool) -> void :
		pass
	func _draw() -> void :
		pass
func _ready() -> void :
	if not _cut_877e36_2:
		_cut_877e36_2 = true
		print("[demo-cut] res://scripts/ui/lab_bare.gd:_ready")
func _exit_tree() -> void :
	if not _cut_877e36_3:
		_cut_877e36_3 = true
		print("[demo-cut] res://scripts/ui/lab_bare.gd:_exit_tree")
func press() -> void :
	if not _cut_877e36_4:
		_cut_877e36_4 = true
		print("[demo-cut] res://scripts/ui/lab_bare.gd:press")
func set_bare(v: bool) -> void :
	if not _cut_877e36_5:
		_cut_877e36_5 = true
		print("[demo-cut] res://scripts/ui/lab_bare.gd:set_bare")
func _process(_delta: float) -> void :
	if not _cut_877e36_6:
		_cut_877e36_6 = true
		print("[demo-cut] res://scripts/ui/lab_bare.gd:_process")
func _game() -> Game:
	if not _cut_877e36_7:
		_cut_877e36_7 = true
		print("[demo-cut] res://scripts/ui/lab_bare.gd:_game")
	var _cut: Game
	return _cut
func _menu_up(g: Game) -> bool:
	if not _cut_877e36_8:
		_cut_877e36_8 = true
		print("[demo-cut] res://scripts/ui/lab_bare.gd:_menu_up")
	var _cut: bool
	return _cut
func _lifted(g: Game) -> bool:
	if not _cut_877e36_9:
		_cut_877e36_9 = true
		print("[demo-cut] res://scripts/ui/lab_bare.gd:_lifted")
	var _cut: bool
	return _cut
func _mask(m: int) -> void :
	if not _cut_877e36_10:
		_cut_877e36_10 = true
		print("[demo-cut] res://scripts/ui/lab_bare.gd:_mask")
func _hold() -> void :
	if not _cut_877e36_11:
		_cut_877e36_11 = true
		print("[demo-cut] res://scripts/ui/lab_bare.gd:_hold")
func _give_back() -> void :
	if not _cut_877e36_12:
		_cut_877e36_12 = true
		print("[demo-cut] res://scripts/ui/lab_bare.gd:_give_back")
func _menu_button(g: Game) -> Control:
	if not _cut_877e36_13:
		_cut_877e36_13 = true
		print("[demo-cut] res://scripts/ui/lab_bare.gd:_menu_button")
	var _cut: Control
	return _cut
func _on_ground(g: Game, e: Array) -> Node3D:
	if not _cut_877e36_14:
		_cut_877e36_14 = true
		print("[demo-cut] res://scripts/ui/lab_bare.gd:_on_ground")
	var _cut: Node3D
	return _cut
func _veil(v: bool) -> void :
	if not _cut_877e36_15:
		_cut_877e36_15 = true
		print("[demo-cut] res://scripts/ui/lab_bare.gd:_veil")
func _input(e: InputEvent) -> void :
	if not _cut_877e36_16:
		_cut_877e36_16 = true
		print("[demo-cut] res://scripts/ui/lab_bare.gd:_input")
func _on_tab(p: Vector2) -> bool:
	if not _cut_877e36_17:
		_cut_877e36_17 = true
		print("[demo-cut] res://scripts/ui/lab_bare.gd:_on_tab")
	var _cut: bool
	return _cut
