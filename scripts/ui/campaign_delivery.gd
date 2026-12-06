extends Control


static var _cut_73a508_1: bool = false
static var _cut_73a508_2: bool = false
static var _cut_73a508_3: bool = false
static var _cut_73a508_4: bool = false
static var _cut_73a508_5: bool = false
static var _cut_73a508_6: bool = false
static var _cut_73a508_7: bool = false
static var _cut_73a508_8: bool = false
static var _cut_73a508_9: bool = false
static var _cut_73a508_10: bool = false
static var _cut_73a508_11: bool = false
static var _cut_73a508_12: bool = false
static var _cut_73a508_13: bool = false
static var _cut_73a508_14: bool = false
static var _cut_73a508_15: bool = false
static var _cut_73a508_16: bool = false
static var _cut_73a508_17: bool = false
static var _cut_73a508_18: bool = false
static var _cut_73a508_19: bool = false
static var _cut_73a508_20: bool = false
static var _cut_73a508_21: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
static var enabled: = not UserArgs.args.has("--nodelivery")
const TYPE_STEP: = 0.075
const ROW_STAGGER: = 0.22
const RULE_OPEN: = 0.3
const LAUNCH: = 0.85
const TOKEN_GAP: = 0.07
const FLIGHT: = 0.85
const LIFE: = 3.4
const FADE_IN: = 0.14
const FADE_OUT: = 0.5
const SUPPLY_PER_CRATE: = 400.0
const CRATES: = Vector2i(4, 9)
const MEN_PER_TOKEN: = 3.0
const MEN_TOKENS: = Vector2i(2, 6)
const TOKEN_R: = 8.0
const TOAST_LIFE: = 3.8
const TOAST_Y: = 92.0
const FOB_MIN: = 0.08
const FOB_LIFE: = 2.4
const FOB_RISE: = 16.0
const TOWN_LIFE: = 2.6
const TOWN_FADE: = 0.6
const TOWN_RISE: = 22.0
const TOWN_LIFT: = 8.0
const TOWN_PX: = 17
const TOWN_WORD_PX: = 9
const TOWN_GAP: = 6.0
static var TOWN_GOLD: = Color(0.5, 0.37, 0.08)
const TOWN_HALO: = 6
const TOWN_HALO_A: = 0.86
static var SUPPLY_TINT: = Color(0.96, 0.83, 0.42)
static var MEN_TINT: = Color(0.66, 0.8, 0.98)
static var FUEL_TINT: = Color(0.86, 0.68, 0.46)
const DEPOT_HEAD: = ["GRAIN ELEVATOR", "FUEL DEPOT", "AMMO DUMP"]
const EDGE: = 56.0
var map = null
var _seen: = -1
var _snap_n: = -1
var _items: Array = []
var _fobs: = {}
var _depots: = {}
var _fob_marks: Array = []
var _town_seen: = -1
var _town_marks: Array = []
var town_shown_n: = 0
var _drawn: = false
var shown_n: = 0
var landed_n: = 0
func setup(m) -> void :
	if not _cut_73a508_1:
		_cut_73a508_1 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:setup")
func _process(delta: float) -> void :
	if not _cut_73a508_2:
		_cut_73a508_2 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_process")
func _look(c, snap: Dictionary) -> void :
	if not _cut_73a508_3:
		_cut_73a508_3 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_look")
func arrive(sup: float, men: float, head: = "TRAIN IN", at: = Vector2.INF, fuel: = 0.0) -> void :
	if not _cut_73a508_4:
		_cut_73a508_4 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:arrive")
func town_paid(k: int, n: float) -> void :
	if not _cut_73a508_5:
		_cut_73a508_5 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:town_paid")
static func _typed_s(m: Dictionary) -> float:
	if not _cut_73a508_6:
		_cut_73a508_6 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_typed_s")
	var _cut: float
	return _cut
static func _town_figure(m: Dictionary) -> String:
	if not _cut_73a508_7:
		_cut_73a508_7 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_town_figure")
	var _cut: String
	return _cut
static func _rows(sup: float, men: float) -> Array:
	if not _cut_73a508_8:
		_cut_73a508_8 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_rows")
	var _cut: Array
	return _cut
func _land_all(e: Dictionary) -> void :
	if not _cut_73a508_9:
		_cut_73a508_9 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_land_all")
func _shown(e: Dictionary, r: int) -> int:
	if not _cut_73a508_10:
		_cut_73a508_10 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_shown")
	var _cut: int
	return _cut
func _alpha(e: Dictionary) -> float:
	if not _cut_73a508_11:
		_cut_73a508_11 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_alpha")
	var _cut: float
	return _cut
func _draw() -> void :
	if not _cut_73a508_12:
		_cut_73a508_12 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_draw")
func _anchor_on_screen(view: Rect2, e: Dictionary) -> Array:
	if not _cut_73a508_13:
		_cut_73a508_13 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_anchor_on_screen")
	var _cut: Array
	return _cut
func _draw_band(e: Dictionary, m: Vector2, toast: bool) -> void :
	if not _cut_73a508_14:
		_cut_73a508_14 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_draw_band")
func _draw_tokens(e: Dictionary, anchor: Vector2) -> void :
	if not _cut_73a508_15:
		_cut_73a508_15 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_draw_tokens")
func _band_figure(e: Dictionary, m: Vector2, r: int) -> Vector2:
	if not _cut_73a508_16:
		_cut_73a508_16 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_band_figure")
	var _cut: Vector2
	return _cut
static func _path(a: Vector2, b: Vector2, bend: float, u: float) -> Vector2:
	if not _cut_73a508_17:
		_cut_73a508_17 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_path")
	var _cut: Vector2
	return _cut
static func _ease(u: float) -> float:
	if not _cut_73a508_18:
		_cut_73a508_18 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_ease")
	var _cut: float
	return _cut
func _draw_town(m: Dictionary, view: Rect2) -> void :
	if not _cut_73a508_19:
		_cut_73a508_19 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_draw_town")
func _paper(font: Font, at: Vector2, s: String, px: int, col: Color) -> void :
	if not _cut_73a508_20:
		_cut_73a508_20 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_paper")
func _draw_fob(f: Dictionary, view: Rect2) -> void :
	if not _cut_73a508_21:
		_cut_73a508_21 = true
		print("[demo-cut] res://scripts/ui/campaign_delivery.gd:_draw_fob")
