class_name HuntShopView
extends Control


static var _cut_b1070d_1: bool = false
static var _cut_b1070d_2: bool = false
static var _cut_b1070d_3: bool = false
static var _cut_b1070d_4: bool = false
static var _cut_b1070d_5: bool = false
static var _cut_b1070d_6: bool = false
static var _cut_b1070d_7: bool = false
const W: = 268.0
const ROW: = 21.0
const HEAD: = 46.0
var hunt: Hunt = null
var said: = ""
var _hover: = -1
func _ready() -> void :
	if not _cut_b1070d_1:
		_cut_b1070d_1 = true
		print("[demo-cut] res://scripts/ui/hunt_shop_view.gd:_ready")
func _book() -> Array:
	if not _cut_b1070d_2:
		_cut_b1070d_2 = true
		print("[demo-cut] res://scripts/ui/hunt_shop_view.gd:_book")
	var _cut: Array
	return _cut
func _process(_delta: float) -> void :
	if not _cut_b1070d_3:
		_cut_b1070d_3 = true
		print("[demo-cut] res://scripts/ui/hunt_shop_view.gd:_process")
func _row_at(y: float) -> int:
	if not _cut_b1070d_4:
		_cut_b1070d_4 = true
		print("[demo-cut] res://scripts/ui/hunt_shop_view.gd:_row_at")
	var _cut: int
	return _cut
func _gui_input(e: InputEvent) -> void :
	if not _cut_b1070d_5:
		_cut_b1070d_5 = true
		print("[demo-cut] res://scripts/ui/hunt_shop_view.gd:_gui_input")
func _notification(what: int) -> void :
	if not _cut_b1070d_6:
		_cut_b1070d_6 = true
		print("[demo-cut] res://scripts/ui/hunt_shop_view.gd:_notification")
func _draw() -> void :
	if not _cut_b1070d_7:
		_cut_b1070d_7 = true
		print("[demo-cut] res://scripts/ui/hunt_shop_view.gd:_draw")
