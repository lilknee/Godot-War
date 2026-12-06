extends Control


static var _cut_a9cb27_1: bool = false
static var _cut_a9cb27_2: bool = false
static var _cut_a9cb27_3: bool = false
static var _cut_a9cb27_4: bool = false
static var _cut_a9cb27_5: bool = false
static var _cut_a9cb27_6: bool = false
static var _cut_a9cb27_7: bool = false
static var _cut_a9cb27_8: bool = false
static var _cut_a9cb27_9: bool = false
static var _cut_a9cb27_10: bool = false
static var _cut_a9cb27_11: bool = false
static var _cut_a9cb27_12: bool = false
static var _cut_a9cb27_13: bool = false
static var _cut_a9cb27_14: bool = false
static var _cut_a9cb27_15: bool = false
static var _cut_a9cb27_16: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const AMMO_CHIPS: = preload("res://scripts/ui/ammo_chips.gd")
const SUPPLY_CARD: = preload("res://scripts/ui/campaign_supply_card.gd")
const H: = 42.0
const TOP: = 12.0
const PAD: = 16.0
const GROUP: = 15.0
const CHIP: = Vector2(34.0, 30.0)
const CHIP_GAP: = 6.0
const NEWS_WORD: = "SLOW ON NEWS"
var map = null
var vm: = {}
var age: = 99.0
var hover: = ""
var _hits: Array = []
var _bar_w: = 0.0
var _x: = {}
var shown: = {}
var pending: = {}
var flash: = {}
var _actual: = {}
var _pend_t: = {}
var _fig: = {}
const ROLL: = 7.0
const FLASH: = 0.65
const PEND_MAX: = 6.0
const MORALE_LOW: = 0.35
const TREND_FOR: = 180.0
func setup(m) -> void :
	if not _cut_a9cb27_1:
		_cut_a9cb27_1 = true
		print("[demo-cut] res://scripts/ui/campaign_top_bar.gd:setup")
func refresh() -> void :
	if not _cut_a9cb27_2:
		_cut_a9cb27_2 = true
		print("[demo-cut] res://scripts/ui/campaign_top_bar.gd:refresh")
func _process(delta: float) -> void :
	if not _cut_a9cb27_3:
		_cut_a9cb27_3 = true
		print("[demo-cut] res://scripts/ui/campaign_top_bar.gd:_process")
func pend(res: String, n: float) -> void :
	if not _cut_a9cb27_4:
		_cut_a9cb27_4 = true
		print("[demo-cut] res://scripts/ui/campaign_top_bar.gd:pend")
func land(res: String, n: float) -> void :
	if not _cut_a9cb27_5:
		_cut_a9cb27_5 = true
		print("[demo-cut] res://scripts/ui/campaign_top_bar.gd:land")
func figure_at(res: String) -> Vector2:
	if not _cut_a9cb27_6:
		_cut_a9cb27_6 = true
		print("[demo-cut] res://scripts/ui/campaign_top_bar.gd:figure_at")
	var _cut: Vector2
	return _cut
func _fig_s(res: String) -> String:
	if not _cut_a9cb27_7:
		_cut_a9cb27_7 = true
		print("[demo-cut] res://scripts/ui/campaign_top_bar.gd:_fig_s")
	var _cut: String
	return _cut
static func _signed(v: float) -> String:
	if not _cut_a9cb27_8:
		_cut_a9cb27_8 = true
		print("[demo-cut] res://scripts/ui/campaign_top_bar.gd:_signed")
	var _cut: String
	return _cut
func _speed_w(i: int) -> float:
	if not _cut_a9cb27_9:
		_cut_a9cb27_9 = true
		print("[demo-cut] res://scripts/ui/campaign_top_bar.gd:_speed_w")
	var _cut: float
	return _cut
func _layout() -> void :
	if not _cut_a9cb27_10:
		_cut_a9cb27_10 = true
		print("[demo-cut] res://scripts/ui/campaign_top_bar.gd:_layout")
func _hit(p: Vector2) -> String:
	if not _cut_a9cb27_11:
		_cut_a9cb27_11 = true
		print("[demo-cut] res://scripts/ui/campaign_top_bar.gd:_hit")
	var _cut: String
	return _cut
func _gui_input(e: InputEvent) -> void :
	if not _cut_a9cb27_12:
		_cut_a9cb27_12 = true
		print("[demo-cut] res://scripts/ui/campaign_top_bar.gd:_gui_input")
func _notification(what: int) -> void :
	if not _cut_a9cb27_13:
		_cut_a9cb27_13 = true
		print("[demo-cut] res://scripts/ui/campaign_top_bar.gd:_notification")
func offered() -> Array:
	if not _cut_a9cb27_14:
		_cut_a9cb27_14 = true
		print("[demo-cut] res://scripts/ui/campaign_top_bar.gd:offered")
	var _cut: Array
	return _cut
func figure_x(res: String) -> float:
	if not _cut_a9cb27_15:
		_cut_a9cb27_15 = true
		print("[demo-cut] res://scripts/ui/campaign_top_bar.gd:figure_x")
	var _cut: float
	return _cut
func _draw() -> void :
	if not _cut_a9cb27_16:
		_cut_a9cb27_16 = true
		print("[demo-cut] res://scripts/ui/campaign_top_bar.gd:_draw")
