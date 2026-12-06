extends Control


static var _cut_7dbdc8_1: bool = false
static var _cut_7dbdc8_2: bool = false
static var _cut_7dbdc8_3: bool = false
static var _cut_7dbdc8_4: bool = false
static var _cut_7dbdc8_5: bool = false
static var _cut_7dbdc8_6: bool = false
static var _cut_7dbdc8_7: bool = false
static var _cut_7dbdc8_8: bool = false
static var _cut_7dbdc8_9: bool = false
static var _cut_7dbdc8_10: bool = false
static var _cut_7dbdc8_11: bool = false
static var _cut_7dbdc8_12: bool = false
static var _cut_7dbdc8_13: bool = false
static var _cut_7dbdc8_14: bool = false
static var _cut_7dbdc8_15: bool = false
static var _cut_7dbdc8_16: bool = false
static var _cut_7dbdc8_17: bool = false
static var _cut_7dbdc8_18: bool = false
static var _cut_7dbdc8_19: bool = false
static var _cut_7dbdc8_20: bool = false
static var _cut_7dbdc8_21: bool = false
static var _cut_7dbdc8_22: bool = false
static var _cut_7dbdc8_23: bool = false
static var _cut_7dbdc8_24: bool = false
static var _cut_7dbdc8_25: bool = false
static var _cut_7dbdc8_26: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const ROAD: = {"WALKING": 0, "FORWARD": 1, "TO THE RAILHEAD": 2, "RAILHEAD": 3, "REAR": 4, "MISSING": 5}
const ON_ROAD_R: = 120.0
const REAR_NAMED: = 5
const SUPPLY_STEP: = 25.0
const NOW_FOR: = 20.0
const RAID_SEEN_FOR: = 60.0
const ROOM_BACK: = 12.0
var map = null
var campaign = null
var open: = false
var vm: = {}
var _pw = null
var _tab: _Tab
var _roll: _Roll
var _marks: = {}
var _mine: = 0
var _armed: = -1
var _note: = ""
var _note_until: = 0
const NOTE_MS: = 6000
func setup(m) -> void :
	if not _cut_7dbdc8_1:
		_cut_7dbdc8_1 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:setup")
func _process(delta: float) -> void :
	if not _cut_7dbdc8_2:
		_cut_7dbdc8_2 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_process")
func refresh() -> void :
	if not _cut_7dbdc8_3:
		_cut_7dbdc8_3 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:refresh")
func _layout() -> void :
	if not _cut_7dbdc8_4:
		_cut_7dbdc8_4 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_layout")
func toggle() -> void :
	if not _cut_7dbdc8_5:
		_cut_7dbdc8_5 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:toggle")
func go(at: Vector2) -> void :
	if not _cut_7dbdc8_6:
		_cut_7dbdc8_6 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:go")
func act(r: Dictionary) -> void :
	if not _cut_7dbdc8_7:
		_cut_7dbdc8_7 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:act")
func _say(why: String) -> void :
	if not _cut_7dbdc8_8:
		_cut_7dbdc8_8 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_say")
func ex_button(id: String) -> void :
	if not _cut_7dbdc8_9:
		_cut_7dbdc8_9 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:ex_button")
func _now() -> void :
	if not _cut_7dbdc8_10:
		_cut_7dbdc8_10 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_now")
func _vm(snap: Dictionary, pw: Dictionary, mine: int, ats: Array) -> Dictionary:
	if not _cut_7dbdc8_11:
		_cut_7dbdc8_11 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_vm")
	var _cut: Dictionary
	return _cut
func _ex_vm(ex: Dictionary) -> Dictionary:
	if not _cut_7dbdc8_12:
		_cut_7dbdc8_12 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_ex_vm")
	var _cut: Dictionary
	return _cut
static func _worth(x: float) -> String:
	if not _cut_7dbdc8_13:
		_cut_7dbdc8_13 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_worth")
	var _cut: String
	return _cut
func _section(list: Array, holding: bool, mine: int, pens: Dictionary, cols: Array, clock: float, fog: bool, 
		raids: Dictionary, wait: String, cut: bool, rows: Array, ats: Array) -> bool:
	if not _cut_7dbdc8_14:
		_cut_7dbdc8_14 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_section")
	var _cut: bool
	return _cut
func _men_rows(gr: Dictionary, cap: int, rows: Array, ats: Array) -> bool:
	if not _cut_7dbdc8_15:
		_cut_7dbdc8_15 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_men_rows")
	var _cut: bool
	return _cut
static func _best(men: Array, k: int) -> Array:
	if not _cut_7dbdc8_16:
		_cut_7dbdc8_16 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_best")
	var _cut: Array
	return _cut
static func _before(a: Dictionary, b: Dictionary) -> bool:
	if not _cut_7dbdc8_17:
		_cut_7dbdc8_17 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_before")
	var _cut: bool
	return _cut
static func _known(r: Dictionary, where: String, mine: int, pen: Dictionary, cols: Array, clock: float, 
		fog: bool) -> bool:
	if not _cut_7dbdc8_18:
		_cut_7dbdc8_18 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_known")
	var _cut: bool
	return _cut
static func _seen(p: Dictionary, side: int, clock: float) -> bool:
	if not _cut_7dbdc8_19:
		_cut_7dbdc8_19 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_seen")
	var _cut: bool
	return _cut
func _raids(snap: Dictionary, pens: Dictionary, mine: int, clock: float, fog: bool) -> Dictionary:
	if not _cut_7dbdc8_20:
		_cut_7dbdc8_20 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_raids")
	var _cut: Dictionary
	return _cut
static func _raid_word(gr: Dictionary, raids: Dictionary) -> String:
	if not _cut_7dbdc8_21:
		_cut_7dbdc8_21 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_raid_word")
	var _cut: String
	return _cut
static func _place_at(where: String, r: Dictionary, pen: Dictionary) -> Vector2:
	if not _cut_7dbdc8_22:
		_cut_7dbdc8_22 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_place_at")
	var _cut: Vector2
	return _cut
func _place_row(gr: Dictionary, holding: bool, mine: int, pens: Dictionary, clock: float, fog: bool, 
		raids: Dictionary, wait: String, cut: bool) -> Dictionary:
	if not _cut_7dbdc8_23:
		_cut_7dbdc8_23 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_place_row")
	var _cut: Dictionary
	return _cut
static func _sight(pen: Dictionary, mine: int, clock: float, fog: bool) -> String:
	if not _cut_7dbdc8_24:
		_cut_7dbdc8_24 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:_sight")
	var _cut: String
	return _cut
static func span(s: float) -> String:
	if not _cut_7dbdc8_25:
		_cut_7dbdc8_25 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:span")
	var _cut: String
	return _cut
static func cuffs(c: CanvasItem, at: Vector2, k: float, col: Color) -> void :
	if not _cut_7dbdc8_26:
		_cut_7dbdc8_26 = true
		print("[demo-cut] res://scripts/ui/campaign_prisoners_panel.gd:cuffs")
class _Part:
	extends Control
	var panel = null
	var age: = 99.0
	var hover: = -1
	func _init() -> void :
		pass
	func arrive() -> void :
		pass
	func lift() -> float:
		var _cut: float
		return _cut
	func step(delta: float) -> bool:
		var _cut: bool
		return _cut
	func _notification(what: int) -> void :
		pass
	func set_hover(i: int) -> void :
		pass
class _Tab:
	extends _Part
	var form: = 0
	var _word_w: = -1.0
	func measure() -> void :
		pass
	func width_of(f: int) -> float:
		var _cut: float
		return _cut
	func _gui_input(e: InputEvent) -> void :
		pass
	func _draw() -> void :
		pass
class _Roll:
	extends _Part
	var vm: = {}
	var list: _List
	const TOP: = 82.0
	const FOOT: = 10.0
	const EX_LINES: = 62.0
	const EX_BTN_H: = 22.0
	const EX_GAP: = 6.0
	const EX_FOOT: = 12.0
	func _init() -> void :
		super ()
		pass
	func show_vm(v: Dictionary, ats: Array, now: = false) -> void :
		pass
	func fit(room: float) -> void :
		pass
	func step(delta: float) -> bool:
		var _cut: bool
		return _cut
	func _top() -> float:
		var _cut: float
		return _cut
	func _ex_buttons() -> Array:
		var _cut: Array
		return _cut
	func _close_rect() -> Rect2:
		var _cut: Rect2
		return _cut
	func _hit(p: Vector2) -> int:
		var _cut: int
		return _cut
	func _gui_input(e: InputEvent) -> void :
		pass
	func _draw() -> void :
		pass
	func _ex_draw(ex: Dictionary, w: float) -> void :
		pass
class _List:
	extends Control
	var roll = null
	var rows: Array = []
	var ats: Array = []
	var rank_w: = 0.0
	var scroll: = 0.0
	var hover: = -1
	var _on: = false
	var _held: = false
	var _held_rows: Array = []
	var _held_ats: Array = []
	const HEAD_H: = 30.0
	const PLACE_H: = 22.0
	const MORE_H: = 18.0
	const PADL: = 16.0
	func _init() -> void :
		pass
	func offer(r: Array, a: Array) -> void :
		pass
	func aim(a: Array) -> void :
		pass
	func leave() -> void :
		pass
	func _put(r: Array, a: Array) -> void :
		pass
	func _h(row: Dictionary) -> float:
		var _cut: float
		return _cut
	func content_h() -> float:
		var _cut: float
		return _cut
	func _at(i: int) -> Vector2:
		var _cut: Vector2
		return _cut
	func _row_at(p: Vector2) -> int:
		var _cut: int
		return _cut
	func _gui_input(e: InputEvent) -> void :
		pass
	func _notification(what: int) -> void :
		pass
	func _draw() -> void :
		pass
	func _head(r: Dictionary, y: float, h: float, w: float) -> void :
		pass
	func _place(r: Dictionary, y: float, h: float, w: float, hot: bool) -> void :
		pass
	func _man(r: Dictionary, y: float, h: float, w: float, hot: bool) -> void :
		pass
	func _lit(y: float, h: float, w: float) -> void :
		pass
