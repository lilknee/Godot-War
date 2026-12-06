class_name CampaignBasePanel
extends Control


static var _cut_982d38_1: bool = false
static var _cut_982d38_2: bool = false
static var _cut_982d38_3: bool = false
static var _cut_982d38_4: bool = false
static var _cut_982d38_5: bool = false
static var _cut_982d38_6: bool = false
static var _cut_982d38_7: bool = false
static var _cut_982d38_8: bool = false
static var _cut_982d38_9: bool = false
static var _cut_982d38_10: bool = false
static var _cut_982d38_11: bool = false
static var _cut_982d38_12: bool = false
static var _cut_982d38_13: bool = false
static var _cut_982d38_14: bool = false
static var _cut_982d38_15: bool = false
static var _cut_982d38_16: bool = false
static var _cut_982d38_17: bool = false
static var _cut_982d38_18: bool = false
static var _cut_982d38_19: bool = false
static var _cut_982d38_20: bool = false
static var _cut_982d38_21: bool = false
static var _cut_982d38_22: bool = false
static var _cut_982d38_23: bool = false
static var _cut_982d38_24: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const PRISONERS_PANEL: = preload("res://scripts/ui/campaign_prisoners_panel.gd")
const HULL_READOUT: = preload("res://scripts/ui/hull_readout.gd")
const EVERY: = 0.2
const W: = 300.0
const TOP: = 31.0
const PAD: = 15.0
const ROW: = 48.0
const THUMB: = Vector2(48.0, 40.0)
const WAIT_THUMB: = Vector2(40.0, 33.0)
const FOOT: = 44.0
const COLS: = 3
const COLS_MOST: = 6
const CARD_GAP: = 8.0
const SAID_MS: = 1800
const TOP_ROOM: = 64.0
static var old_train_place: bool = UserArgs.args.has("--oldtraindrawer")
static func in_console() -> bool:
	if not _cut_982d38_1:
		_cut_982d38_1 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:in_console")
	var _cut: bool
	return _cut
static var card_send_on: bool = not UserArgs.args.has("--oldcardsend")
static func waiting_of(c, id: String) -> Array:
	if not _cut_982d38_2:
		_cut_982d38_2 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:waiting_of")
	var _cut: Array
	return _cut
static func armed_of(c, ns: Array) -> bool:
	if not _cut_982d38_3:
		_cut_982d38_3 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:armed_of")
	var _cut: bool
	return _cut
const SIDE_TOP: = 210.0
const CARD_LEAST: = 50.0
const WAIT_ROWS: = 4
static var old_drawer: = UserArgs.args.has("--olddrawer")
var campaign = null
var vm: = {}
var age: = 99.0
var hover: = ""
var _t: = 0.0
var _drawer: _Drawer = null
var _thumbs: Array = []
var _waits: Array = []
var _hits: Array = []
var _picked: = {}
var _settings: = {}
var _faction: = 0
var _pows_y: = 0.0
var _wait_shown: = 0
var _forming: = 0
var _forming_ms: = 0
const FORMING_MS: = 8000
func forming_group() -> int:
	if not _cut_982d38_4:
		_cut_982d38_4 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:forming_group")
	var _cut: int
	return _cut
func setup(c) -> void :
	if not _cut_982d38_5:
		_cut_982d38_5 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:setup")
func offered(d: Dictionary) -> bool:
	if not _cut_982d38_6:
		_cut_982d38_6 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:offered")
	var _cut: bool
	return _cut
var _con_was: = false
var _tab_seen: = -2
var _slot_seen: = Rect2()
var _under_seen: = 0.0
func _console_page() -> void :
	if not _cut_982d38_7:
		_cut_982d38_7 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:_console_page")
func _process(delta: float) -> void :
	if not _cut_982d38_8:
		_cut_982d38_8 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:_process")
func refresh() -> void :
	if not _cut_982d38_9:
		_cut_982d38_9 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:refresh")
func _layout() -> void :
	if not _cut_982d38_10:
		_cut_982d38_10 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:_layout")
func _room() -> Vector2:
	if not _cut_982d38_11:
		_cut_982d38_11 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:_room")
	var _cut: Vector2
	return _cut
func _shut_rolls() -> void :
	if not _cut_982d38_12:
		_cut_982d38_12 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:_shut_rolls")
func shut_drawer() -> void :
	if not _cut_982d38_13:
		_cut_982d38_13 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:shut_drawer")
func _place_thumbs() -> void :
	if not _cut_982d38_14:
		_cut_982d38_14 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:_place_thumbs")
func _rect(id: String) -> Rect2:
	if not _cut_982d38_15:
		_cut_982d38_15 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:_rect")
	var _cut: Rect2
	return _cut
func _hit(p: Vector2) -> String:
	if not _cut_982d38_16:
		_cut_982d38_16 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:_hit")
	var _cut: String
	return _cut
func _gui_input(e: InputEvent) -> void :
	if not _cut_982d38_17:
		_cut_982d38_17 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:_gui_input")
func _notification(what: int) -> void :
	if not _cut_982d38_18:
		_cut_982d38_18 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:_notification")
func _draw() -> void :
	if not _cut_982d38_19:
		_cut_982d38_19 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:_draw")
class _Drawer:
	extends Control
	var panel: CampaignBasePanel = null
	var cards: Array = []
	var age: = 99.0
	var hover: = -1
	var _heads: Array = []
	const HEAD: = 34.0
	const TEAMS_H: = 22.0
	const SECTION_H: = 16.0
	const SECTIONS: = ["CARRIERS", "FOOT", "SUPPORT"]
	var console: = false
	var only_foot: = true
	func _shows(sec: int) -> bool:
		var _cut: bool
		return _cut
	func _init() -> void :
		pass
	func build() -> void :
		pass
	static func section_of(d: Dictionary) -> int:
		var _cut: int
		return _cut
	func _draw_teams(tc, y: float) -> void :
		pass
	var _y0: = 0.0
	var cols: = CampaignBasePanel.COLS
	func place() -> void :
		pass
	func _wall(cw: float, ch: float) -> float:
		var _cut: float
		return _cut
	func refresh(eco: Dictionary) -> void :
		pass
	func _process(delta: float) -> void :
		pass
	func _close_rect() -> Rect2:
		var _cut: Rect2
		return _cut
	func _gui_input(e: InputEvent) -> void :
		pass
	func _draw() -> void :
		pass
class _TrainCard:
	extends Control
	var drawer = null
	var def: = -1
	var section: = 2
	var d: = {}
	var _teams: Array = []
	var tex: Texture2D = null
	var hover: = false
	var ok: = true
	var why: = ""
	var short_supply: = false
	var short_men: = false
	var said: = ""
	var said_ms: = 0
	var booked: = 0
	var frac: = 0.0
	var in_reserve: Array = []
	var armed_here: = false
	var _pic: Control = null
	func _init() -> void :
		pass
	func _ready() -> void :
		pass
	func refresh(eco: Dictionary) -> void :
		pass
	func _gui_input(e: InputEvent) -> void :
		pass
	func _notification(what: int) -> void :
		pass
	func _draw() -> void :
		pass
static var old_card_purse: bool = UserArgs.args.has("--oldcardpurse")
static func own_queue(c, mine: Dictionary) -> Array:
	if not _cut_982d38_20:
		_cut_982d38_20 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:own_queue")
	var _cut: Array
	return _cut
static func own_eco(c, mine: Dictionary) -> Dictionary:
	if not _cut_982d38_21:
		_cut_982d38_21 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:own_eco")
	var _cut: Dictionary
	return _cut
static func teams_of(men: PackedInt32Array) -> Array:
	if not _cut_982d38_22:
		_cut_982d38_22 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:teams_of")
	var _cut: Array
	return _cut
static func _clock(s: float) -> String:
	if not _cut_982d38_23:
		_cut_982d38_23 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:_clock")
	var _cut: String
	return _cut
static func _thousands(n: int) -> String:
	if not _cut_982d38_24:
		_cut_982d38_24 = true
		print("[demo-cut] res://scripts/ui/campaign_base_panel.gd:_thousands")
	var _cut: String
	return _cut
class OpeningBar:
	extends Control
	var campaign = null
	var vm: = {}
	var age: = 99.0
	var _go: AutoBattlerPage._GlassButton = null
	var _t: = 0.0
	const H: = 42.0
	const GO: = Vector2(132.0, 42.0)
	static var fob_figures: = false
	func setup(c) -> void :
		pass
	func _process(delta: float) -> void :
		pass
	func _draw() -> void :
		pass
