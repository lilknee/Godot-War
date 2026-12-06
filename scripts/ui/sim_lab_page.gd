class_name SimLabPage
extends CanvasLayer


static var _cut_04f347_1: bool = false
static var _cut_04f347_2: bool = false
static var _cut_04f347_3: bool = false
static var _cut_04f347_4: bool = false
static var _cut_04f347_5: bool = false
static var _cut_04f347_6: bool = false
static var _cut_04f347_7: bool = false
static var _cut_04f347_8: bool = false
static var _cut_04f347_9: bool = false
static var _cut_04f347_10: bool = false
static var _cut_04f347_11: bool = false
static var _cut_04f347_12: bool = false
static var _cut_04f347_13: bool = false
static var _cut_04f347_14: bool = false
static var _cut_04f347_15: bool = false
static var _cut_04f347_16: bool = false
static var _cut_04f347_17: bool = false
static var _cut_04f347_18: bool = false
static var _cut_04f347_19: bool = false
static var _cut_04f347_20: bool = false
static var _cut_04f347_21: bool = false
static var _cut_04f347_22: bool = false
static var _cut_04f347_23: bool = false
static var _cut_04f347_24: bool = false
static var _cut_04f347_25: bool = false
static var _cut_04f347_26: bool = false
static var _cut_04f347_27: bool = false
static var _cut_04f347_28: bool = false
static var _cut_04f347_29: bool = false
static var _cut_04f347_30: bool = false
static var _cut_04f347_31: bool = false
static var _cut_04f347_32: bool = false
static var _cut_04f347_33: bool = false
static var _cut_04f347_34: bool = false
static var _cut_04f347_35: bool = false
static var _cut_04f347_36: bool = false
static var _cut_04f347_37: bool = false
const DIALS: = preload("res://scripts/ai/cqb_dials.gd")
const VARY: = preload("res://scripts/modes/cqb_lab_vary.gd")
const SIM: = "res://scripts/modes/sim_lab.gd"
const BARE: = "res://scripts/ui/lab_bare.gd"
const LAYER: = 41
const RIGHT_W: = 408.0
const CARD_W: = 640.0
const CARD_Y: = 44.0
const GROUPS: = [["reaction", "REACTION"], ["pathfinding", "PATHFINDING"], ["logic", "LOGIC"]]
const RULES: = [["narrow", "NARROW CORNERS"], ["wait", "SHOULDER HOLD"], ["doorpost", "NO DOOR POSTS"]]
const OUTCOME: = {"cleared": "ATTACKERS WON", "held": "DEFENDERS HELD", "stalemate": "NO WINNER", "skipped": "SKIPPED"}
const STATE_WORD: = ["BUILDING THE GROUND", "GETTING READY", "GETTING READY", "RUNNING", "DONE"]
static var SECTION_INK: = Color(0.8, 0.686, 0.458)
const SLIDE_S: = 0.45
const NEXT_VOTE: = {"": "good", "good": "bad", "bad": "best", "best": "good"}
var lab = null
var _card: _Pane = null
var _prev: _Pane = null
var _vars: _Pane = null
var _lastp: _Pane = null
var _cap: Label = null
var _title: Label = null
var _sub: Label = null
var _line: Label = null
var _vars_line: Label = null
var _moved: Label = null
var _scroll: ScrollContainer = null
var _list: VBoxContainer = null
var _said: Label = null
var _grid: GridContainer = null
var _pause_b: _Tile = null
var _vote_b: = {}
var _rule_b: = {}
var _scene_b: = {}
var _learn_b: _Tile = null
var _learn_box: VBoxContainer = null
var _learn_ls: Array = []
var _explore_b: _Tile = null
var _vary_b: _Tile = null
var _cam_b: _Tile = null
var _tilt: HSlider = null
var _rows: = {}
var _t: = 1.0
var _vp: = Vector2.ZERO
var _this_word: Label = null
var _prev_word: Label = null
var _prev_title: Label = null
var _prev_sub: Label = null
var _prev_result: Label = null
var _prev_line: Label = null
var _prev_vars: Label = null
var _prev_vote_b: = {}
var _prev_rep: _Tile = null
var _base_last = null
var _shown_last = null
var _slide: = 0.0
var _prev_y: = 0.0
var _vote_cells: Array = []
func _ready() -> void :
	if not _cut_04f347_1:
		_cut_04f347_1 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_ready")
class _Pane:
	extends Control
	var col: VBoxContainer = null
	func _init() -> void :
		pass
	func _draw() -> void :
		pass
class _Tile:
	extends Button
	var key: = ""
	var lit: = false
	func _init() -> void :
		pass
	func wear() -> void :
		pass
	func set_lit(on: bool) -> void :
		pass
	func _draw() -> void :
		pass
func _label(parent: Node, px: int, ink: Color, weight: = 450, track: = 0.0, wrap: = false) -> Label:
	if not _cut_04f347_2:
		_cut_04f347_2 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_label")
	var _cut: Label
	return _cut
func _tile(parent: Node, text: String, f: Callable, key: = "", tip: = "") -> _Tile:
	if not _cut_04f347_3:
		_cut_04f347_3 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_tile")
	var _cut: _Tile
	return _cut
func _sim():
	if not _cut_04f347_4:
		_cut_04f347_4 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_sim")
func _game() -> Game:
	if not _cut_04f347_5:
		_cut_04f347_5 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_game")
	var _cut: Game
	return _cut
func _unit() -> String:
	if not _cut_04f347_6:
		_cut_04f347_6 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_unit")
	var _cut: String
	return _cut
func _card_head(c: Node, word: String, now: bool) -> HBoxContainer:
	if not _cut_04f347_7:
		_cut_04f347_7 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_card_head")
	var _cut: HBoxContainer
	return _cut
func _build_card() -> void :
	if not _cut_04f347_8:
		_cut_04f347_8 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_build_card")
func _build_prev() -> void :
	if not _cut_04f347_9:
		_cut_04f347_9 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_build_prev")
func _this_open() -> bool:
	if not _cut_04f347_10:
		_cut_04f347_10 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_this_open")
	var _cut: bool
	return _cut
func _this_mark() -> String:
	if not _cut_04f347_11:
		_cut_04f347_11 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_this_mark")
	var _cut: String
	return _cut
func _vote_this(what: String) -> void :
	if not _cut_04f347_12:
		_cut_04f347_12 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_vote_this")
func _last_rec() -> Dictionary:
	if not _cut_04f347_13:
		_cut_04f347_13 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_last_rec")
	var _cut: Dictionary
	return _cut
func _vote_last(what: String) -> void :
	if not _cut_04f347_14:
		_cut_04f347_14 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_vote_last")
func _report_last() -> void :
	if not _cut_04f347_15:
		_cut_04f347_15 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_report_last")
func _round_name(rid: String) -> String:
	if not _cut_04f347_16:
		_cut_04f347_16 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_round_name")
	var _cut: String
	return _cut
func _prev_texts(r: Dictionary) -> Dictionary:
	if not _cut_04f347_17:
		_cut_04f347_17 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_prev_texts")
	var _cut: Dictionary
	return _cut
func _refresh_prev() -> void :
	if not _cut_04f347_18:
		_cut_04f347_18 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_refresh_prev")
func _make_grid(c: Node, rows: int) -> void :
	if not _cut_04f347_19:
		_cut_04f347_19 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_make_grid")
func _cell_vote(i: int) -> void :
	if not _cut_04f347_20:
		_cut_04f347_20 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_cell_vote")
func _fill_row(i: int, r: Dictionary, cols: Array) -> void :
	if not _cut_04f347_21:
		_cut_04f347_21 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_fill_row")
func _build_vars() -> void :
	if not _cut_04f347_22:
		_cut_04f347_22 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_build_vars")
func _hair(parent: Node) -> void :
	if not _cut_04f347_23:
		_cut_04f347_23 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_hair")
func _section(parent: Node, word: String) -> void :
	if not _cut_04f347_24:
		_cut_04f347_24 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_section")
func _slider(lo: float, hi: float, step: float) -> HSlider:
	if not _cut_04f347_25:
		_cut_04f347_25 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_slider")
	var _cut: HSlider
	return _cut
func _slider_ink(s: HSlider, moved: bool) -> void :
	if not _cut_04f347_26:
		_cut_04f347_26 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_slider_ink")
func _dial_row(parent: Node, r: Array) -> void :
	if not _cut_04f347_27:
		_cut_04f347_27 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_dial_row")
func _toggle_scene(l: String) -> void :
	if not _cut_04f347_28:
		_cut_04f347_28 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_toggle_scene")
func _build_last() -> void :
	if not _cut_04f347_29:
		_cut_04f347_29 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_build_last")
func _clock(secs: float) -> String:
	if not _cut_04f347_30:
		_cut_04f347_30 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_clock")
	var _cut: String
	return _cut
func _unhandled_key_input(e: InputEvent) -> void :
	if not _cut_04f347_31:
		_cut_04f347_31 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_unhandled_key_input")
func _process(delta: float) -> void :
	if not _cut_04f347_32:
		_cut_04f347_32 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_process")
func _place_prev() -> void :
	if not _cut_04f347_33:
		_cut_04f347_33 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_place_prev")
func _refresh() -> void :
	if not _cut_04f347_34:
		_cut_04f347_34 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_refresh")
func _num(v: float, step: float) -> String:
	if not _cut_04f347_35:
		_cut_04f347_35 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_num")
	var _cut: String
	return _cut
func _layout() -> void :
	if not _cut_04f347_36:
		_cut_04f347_36 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_layout")
func _fit_card(p: _Pane, cw: float) -> float:
	if not _cut_04f347_37:
		_cut_04f347_37 = true
		print("[demo-cut] res://scripts/ui/sim_lab_page.gd:_fit_card")
	var _cut: float
	return _cut
