class_name CampaignArrivals
extends Control


static var _cut_e17b3b_1: bool = false
static var _cut_e17b3b_2: bool = false
static var _cut_e17b3b_3: bool = false
static var _cut_e17b3b_4: bool = false
static var _cut_e17b3b_5: bool = false
static var _cut_e17b3b_6: bool = false
static var _cut_e17b3b_7: bool = false
static var _cut_e17b3b_8: bool = false
static var _cut_e17b3b_9: bool = false
static var _cut_e17b3b_10: bool = false
static var _cut_e17b3b_11: bool = false
static var _cut_e17b3b_12: bool = false
static var _cut_e17b3b_13: bool = false
static var _cut_e17b3b_14: bool = false
static var _cut_e17b3b_15: bool = false
static var _cut_e17b3b_16: bool = false
static var _cut_e17b3b_17: bool = false
static var _cut_e17b3b_18: bool = false
static var _cut_e17b3b_19: bool = false
static var _cut_e17b3b_20: bool = false
static var _cut_e17b3b_21: bool = false
static var _cut_e17b3b_22: bool = false
static var _cut_e17b3b_23: bool = false
static var _cut_e17b3b_24: bool = false
static var _cut_e17b3b_25: bool = false
static var _cut_e17b3b_26: bool = false
const BORDER: = preload("res://scripts/modes/campaign_border.gd")
const ETA: = preload("res://scripts/logistics/campaign_eta.gd")
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const SHOW_WITHIN: = 600.0
const GROUP: = 80.0
const MARGIN: = 46.0
const ROOM_TOP: = 58.0
const ROOM_BOTTOM: = 96.0
const SPAN: = 34.0
const CORNER: = 20.0
const LIFT: = 42.0
const HEAD: = "REINFORCEMENTS"
const NEAR_FULL: = 35.0
const NEAR: = 80.0
const EDGE: = 12.0
const SMALL_H: = 18.0
const SMALL_CS: = 0.5
const KEEP: = 6.0
const CORNER_CHIPS: = Vector2(178.0, 64.0)
const TUCK_TAB: = Vector2(44.0, 72.0)
const CHIPS_CLEAR: = 110.0
const FAR_A: = 0.82
const HALO: = 3
static var enabled: = not UserArgs.args.has("--noarrivals")
static var old: = UserArgs.args.has("--oldarrivals")
static var old_tags: = UserArgs.args.has("--oldarrivaltags")
static var radar_on: = not UserArgs.args.has("--noarrivalradar")
static var far_on: = not UserArgs.args.has("--nofararrivals")
static var trace: = false
var drawn_as: = {}
var drawn_rect: = {}
var radar_drawn: = 0
var c = null
var groups: Array = []
var _drawn: = 0
var _born: = {}
var _taken: Array = []
const GLYPH: = {"RIFLES": [false, 0], "MG": [false, 1], "AT": [false, 5], "MORTAR": [false, 7], 
	"RECON": [false, 2], "ENGINEERS": [false, 4], "TANKS": [true, 0], "IFV": [true, 1], "APC": [true, 1], 
	"ARTILLERY": [true, 5], "GRAD": [true, 3], "AMMO": [true, 2], "RADAR": [true, 2], "HELI": [true, 6], 
	"HELICOPTER": [true, 6], "AA": [true, 4], "ANTI_AIR": [true, 4]}
func setup(campaign) -> void :
	if not _cut_e17b3b_1:
		_cut_e17b3b_1 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:setup")
func refresh() -> void :
	if not _cut_e17b3b_2:
		_cut_e17b3b_2 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:refresh")
static func _foot_speed(u: CampaignUnit) -> float:
	if not _cut_e17b3b_3:
		_cut_e17b3b_3 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_foot_speed")
	var _cut: float
	return _cut
static func _entry(a: Vector2, b: Vector2, o: Vector2, h: float) -> float:
	if not _cut_e17b3b_4:
		_cut_e17b3b_4 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_entry")
	var _cut: float
	return _cut
func _showing() -> bool:
	if not _cut_e17b3b_5:
		_cut_e17b3b_5 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_showing")
	var _cut: bool
	return _cut
func _process(delta: float) -> void :
	if not _cut_e17b3b_6:
		_cut_e17b3b_6 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_process")
func _draw() -> void :
	if not _cut_e17b3b_7:
		_cut_e17b3b_7 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_draw")
func _in_room(es: Vector2, room: Rect2, view: Vector2, keep: Array) -> bool:
	if not _cut_e17b3b_8:
		_cut_e17b3b_8 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_in_room")
	var _cut: bool
	return _cut
func _gap(cam: Camera3D, view: Vector2, es: Vector2, e: Vector3) -> float:
	if not _cut_e17b3b_9:
		_cut_e17b3b_9 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_gap")
	var _cut: float
	return _cut
func _panels(view: Vector2) -> Array:
	if not _cut_e17b3b_10:
		_cut_e17b3b_10 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_panels")
	var _cut: Array
	return _cut
func _room(view: Vector2) -> Rect2:
	if not _cut_e17b3b_11:
		_cut_e17b3b_11 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_room")
	var _cut: Rect2
	return _cut
func _col(g: Dictionary) -> Color:
	if not _cut_e17b3b_12:
		_cut_e17b3b_12 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_col")
	var _cut: Color
	return _cut
func _names(g: Dictionary) -> String:
	if not _cut_e17b3b_13:
		_cut_e17b3b_13 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_names")
	var _cut: String
	return _cut
func _when(g: Dictionary) -> Array:
	if not _cut_e17b3b_14:
		_cut_e17b3b_14 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_when")
	var _cut: Array
	return _cut
func _ground(cam: Camera3D, g: Dictionary, a: float, keep: Array = []) -> void :
	if not _cut_e17b3b_15:
		_cut_e17b3b_15 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_ground")
static func _under(p: Vector2, keep: Array) -> bool:
	if not _cut_e17b3b_16:
		_cut_e17b3b_16 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_under")
	var _cut: bool
	return _cut
func _pieces(g: Dictionary, at: Vector2, cs: float, right: bool, a: float) -> void :
	if not _cut_e17b3b_17:
		_cut_e17b3b_17 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_pieces")
func _tag(g: Dictionary, es: Vector2, room: Rect2, s: float, age: float, into: Vector2, ledge: = INF, 
		wide: = 0.0) -> void :
	if not _cut_e17b3b_18:
		_cut_e17b3b_18 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_tag")
func _rider(g: Dictionary, p: Vector2, behind: bool, view: Vector2, room: Rect2, s: float, age: float, 
		right: bool) -> void :
	if not _cut_e17b3b_19:
		_cut_e17b3b_19 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_rider")
func _short(g: Dictionary) -> Array:
	if not _cut_e17b3b_20:
		_cut_e17b3b_20 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_short")
	var _cut: Array
	return _cut
func _small(g: Dictionary, p: Vector2, view: Vector2, keep: Array, age: float, k: float) -> bool:
	if not _cut_e17b3b_21:
		_cut_e17b3b_21 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_small")
	var _cut: bool
	return _cut
func _edge_spot(p: Vector2, view: Vector2, sz: Vector2, keep: Array) -> Rect2:
	if not _cut_e17b3b_22:
		_cut_e17b3b_22 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_edge_spot")
	var _cut: Rect2
	return _cut
static func _free_along(want: float, a: float, b: float, spans: Array) -> float:
	if not _cut_e17b3b_23:
		_cut_e17b3b_23 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_free_along")
	var _cut: float
	return _cut
func draw_radar(radar, cv: CanvasItem) -> void :
	if not _cut_e17b3b_24:
		_cut_e17b3b_24 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:draw_radar")
func _draw_old() -> void :
	if not _cut_e17b3b_25:
		_cut_e17b3b_25 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_draw_old")
func _words_left(m: Vector2, outer: float, word: String, clock: String, waiting: bool) -> void :
	if not _cut_e17b3b_26:
		_cut_e17b3b_26 = true
		print("[demo-cut] res://scripts/ui/campaign_arrivals.gd:_words_left")
