extends Control


static var _cut_c1e3ae_1: bool = false
static var _cut_c1e3ae_2: bool = false
static var _cut_c1e3ae_3: bool = false
static var _cut_c1e3ae_4: bool = false
static var _cut_c1e3ae_5: bool = false
static var _cut_c1e3ae_6: bool = false
static var _cut_c1e3ae_7: bool = false
static var _cut_c1e3ae_8: bool = false
static var _cut_c1e3ae_9: bool = false
static var _cut_c1e3ae_10: bool = false
static var _cut_c1e3ae_11: bool = false
static var _cut_c1e3ae_12: bool = false
static var _cut_c1e3ae_13: bool = false
static var _cut_c1e3ae_14: bool = false
static var _cut_c1e3ae_15: bool = false
static var _cut_c1e3ae_16: bool = false
static var _cut_c1e3ae_17: bool = false
static var _cut_c1e3ae_18: bool = false
static var _cut_c1e3ae_19: bool = false
static var _cut_c1e3ae_20: bool = false
static var _cut_c1e3ae_21: bool = false
static var _cut_c1e3ae_22: bool = false
static var _cut_c1e3ae_23: bool = false
static var _cut_c1e3ae_24: bool = false
static var _cut_c1e3ae_25: bool = false
static var _cut_c1e3ae_26: bool = false
static var _cut_c1e3ae_27: bool = false
static var _cut_c1e3ae_28: bool = false
static var _cut_c1e3ae_29: bool = false
static var _cut_c1e3ae_30: bool = false
static var _cut_c1e3ae_31: bool = false
static var _cut_c1e3ae_32: bool = false
static var _cut_c1e3ae_33: bool = false
static var _cut_c1e3ae_34: bool = false
static var _cut_c1e3ae_35: bool = false
static var _cut_c1e3ae_36: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const EVERY: = 0.25
const W: = 392.0
const PAD: = 18.0
const HEAD_H: = 44.0
const FIG_B: = 76.0
const BAR_Y: = 101.0
const BAR_H: = 4.0
const LAST_B: = 124.0
const SEC_Y: = 136.0
const ROW: = 22.0
const PLACE_ROW: = 20.0
const PLACES_MOST: = 6
const COL_HOUR: = PAD
const COL_EACH: = PAD + 74.0
const COL_HELD: = PAD + 150.0
const KIND_WORD: = ["FIELDS", "TOWNS", "CITIES"]
const DEPOT_ID: = ["grain", "fuel", "ammo"]
const DEPOT_WORD: = ["GRAIN ELEVATOR", "FUEL DEPOT", "AMMO DUMP"]
const DEPOT_GLYPH: = [&"grain", &"fuel", &"ammo"]
const INK_RAIL: = 0.94
const INK_KIND: = [0.3, 0.5, 0.72]
const INK_DEPOT: = 0.55
const INK_TOWNPAY: = 0.84
const FULL_AT: = 0.95
const ROLL: = 7.0
var map = null
var vm: = {}
var age: = 99.0
var hover: = ""
var _t: = 0.0
var _all: = false
var _hits: Array = []
var _at: = {}
var _shown: = {}
func setup(m) -> void :
	if not _cut_c1e3ae_1:
		_cut_c1e3ae_1 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:setup")
func toggle() -> void :
	if not _cut_c1e3ae_2:
		_cut_c1e3ae_2 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:toggle")
func open() -> void :
	if not _cut_c1e3ae_3:
		_cut_c1e3ae_3 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:open")
func shut() -> void :
	if not _cut_c1e3ae_4:
		_cut_c1e3ae_4 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:shut")
func _process(delta: float) -> void :
	if not _cut_c1e3ae_5:
		_cut_c1e3ae_5 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_process")
func _want(key: String) -> float:
	if not _cut_c1e3ae_6:
		_cut_c1e3ae_6 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_want")
	var _cut: float
	return _cut
static func kind_of(f: CampaignFront, k: int) -> int:
	if not _cut_c1e3ae_7:
		_cut_c1e3ae_7 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:kind_of")
	var _cut: int
	return _cut
static func towns_men(c, side: int) -> Dictionary:
	if not _cut_c1e3ae_8:
		_cut_c1e3ae_8 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:towns_men")
	var _cut: Dictionary
	return _cut
static func towns_men_hour(c, side: int) -> float:
	if not _cut_c1e3ae_9:
		_cut_c1e3ae_9 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:towns_men_hour")
	var _cut: float
	return _cut
static func _flow_men(c) -> bool:
	if not _cut_c1e3ae_10:
		_cut_c1e3ae_10 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_flow_men")
	var _cut: bool
	return _cut
static func zones_men_hour(c, side: int) -> float:
	if not _cut_c1e3ae_11:
		_cut_c1e3ae_11 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:zones_men_hour")
	var _cut: float
	return _cut
static func income(c, side: int) -> Dictionary:
	if not _cut_c1e3ae_12:
		_cut_c1e3ae_12 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:income")
	var _cut: Dictionary
	return _cut
static func _plus(v: float) -> String:
	if not _cut_c1e3ae_13:
		_cut_c1e3ae_13 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_plus")
	var _cut: String
	return _cut
static func _clock(t: float, start: float) -> String:
	if not _cut_c1e3ae_14:
		_cut_c1e3ae_14 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_clock")
	var _cut: String
	return _cut
func refresh() -> void :
	if not _cut_c1e3ae_15:
		_cut_c1e3ae_15 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:refresh")
func _plan() -> Dictionary:
	if not _cut_c1e3ae_16:
		_cut_c1e3ae_16 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_plan")
	var _cut: Dictionary
	return _cut
func _layout() -> void :
	if not _cut_c1e3ae_17:
		_cut_c1e3ae_17 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_layout")
func _place() -> void :
	if not _cut_c1e3ae_18:
		_cut_c1e3ae_18 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_place")
func _close_rect() -> Rect2:
	if not _cut_c1e3ae_19:
		_cut_c1e3ae_19 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_close_rect")
	var _cut: Rect2
	return _cut
func _hit(p: Vector2) -> String:
	if not _cut_c1e3ae_20:
		_cut_c1e3ae_20 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_hit")
	var _cut: String
	return _cut
func _gui_input(e: InputEvent) -> void :
	if not _cut_c1e3ae_21:
		_cut_c1e3ae_21 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_gui_input")
func _notification(what: int) -> void :
	if not _cut_c1e3ae_22:
		_cut_c1e3ae_22 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_notification")
func press(id: String) -> void :
	if not _cut_c1e3ae_23:
		_cut_c1e3ae_23 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:press")
func _look(at: Vector2) -> void :
	if not _cut_c1e3ae_24:
		_cut_c1e3ae_24 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_look")
func _draw() -> void :
	if not _cut_c1e3ae_25:
		_cut_c1e3ae_25 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_draw")
func _draw_head(w: float) -> void :
	if not _cut_c1e3ae_26:
		_cut_c1e3ae_26 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_draw_head")
func _draw_bar(w: float) -> void :
	if not _cut_c1e3ae_27:
		_cut_c1e3ae_27 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_draw_bar")
func _draw_source(r: Dictionary, y: float, w: float) -> void :
	if not _cut_c1e3ae_28:
		_cut_c1e3ae_28 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_draw_source")
func _draw_place(p: Dictionary, y: float, w: float) -> void :
	if not _cut_c1e3ae_29:
		_cut_c1e3ae_29 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_draw_place")
func _draw_foot(top: float, w: float) -> void :
	if not _cut_c1e3ae_30:
		_cut_c1e3ae_30 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_draw_foot")
func _figure(s: String, at: Vector2, struck: bool) -> void :
	if not _cut_c1e3ae_31:
		_cut_c1e3ae_31 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_figure")
func _row_bg(r: Rect2) -> void :
	if not _cut_c1e3ae_32:
		_cut_c1e3ae_32 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_row_bg")
func _hatch(r: Rect2) -> void :
	if not _cut_c1e3ae_33:
		_cut_c1e3ae_33 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_hatch")
func _dash(r: Rect2, a: float) -> void :
	if not _cut_c1e3ae_34:
		_cut_c1e3ae_34 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_dash")
static func ground_glyph(c: CanvasItem, kind: int, m: Vector2, u: float, col: Color, w: = 1.2) -> void :
	if not _cut_c1e3ae_35:
		_cut_c1e3ae_35 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:ground_glyph")
static func _house(c: CanvasItem, foot: Vector2, wd: float, ht: float, col: Color, w: float) -> void :
	if not _cut_c1e3ae_36:
		_cut_c1e3ae_36 = true
		print("[demo-cut] res://scripts/ui/campaign_supply_card.gd:_house")
