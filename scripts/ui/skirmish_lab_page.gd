class_name SkirmishLabPage
extends "res://scripts/ui/sim_lab_page.gd"


static var _cut_b43300_1: bool = false
static var _cut_b43300_2: bool = false
static var _cut_b43300_3: bool = false
static var _cut_b43300_4: bool = false
static var _cut_b43300_5: bool = false
static var _cut_b43300_6: bool = false
static var _cut_b43300_7: bool = false
static var _cut_b43300_8: bool = false
static var _cut_b43300_9: bool = false
static var _cut_b43300_10: bool = false
static var _cut_b43300_11: bool = false
static var _cut_b43300_12: bool = false
static var _cut_b43300_13: bool = false
static var _cut_b43300_14: bool = false
static var _cut_b43300_15: bool = false
static var _cut_b43300_16: bool = false
static var _cut_b43300_17: bool = false
const LAB: = "res://scripts/modes/skirmish_lab.gd"
const PANE: = preload("res://scripts/ui/skirmish_sheet_pane.gd")
const MIND_PANE: = "res://scripts/ui/general_mind_pane.gd"
const LEAGUE_PANE: = "res://scripts/ui/general_league_pane.gd"
const MATCH_PICK: = "res://scripts/ui/general_match_pick.gd"
const MAX_SIDES: = 6
const STATE_WORDS: = ["BUILDING THE FIRST MATCH", "BUILDING THE NEXT MATCH", "GETTING READY", "RUNNING", "OVER"]
const HEADS: = ["", "SUPPLY", "MEN", "HULLS", "BASES"]
var _sides_grid: GridContainer = null
var _side_cells: Array = []
var _map_b: = {}
var _size_b: = {}
var _sides_b: = {}
var _cap_b: = {}
var _tab: = 0
var _tab_b: Array = []
var _rot: VBoxContainer = null
var _numbers = null
var _adapt: Label = null
var _plan_b: _Tile = null
var _believe_b: _Tile = null
var _mind = null
var _league = null
var _league_tab: = -1
var _who_plays = null
var _rebels_b: _Tile = null
var _planp: _Pane = null
var _plan_key: Label = null
func _build_card() -> void :
	if not _cut_b43300_1:
		_cut_b43300_1 = true
		print("[demo-cut] res://scripts/ui/skirmish_lab_page.gd:_build_card")
func _plan_press(what: int) -> void :
	if not _cut_b43300_2:
		_cut_b43300_2 = true
		print("[demo-cut] res://scripts/ui/skirmish_lab_page.gd:_plan_press")
var _sel_id: = ""
func _last_rec() -> Dictionary:
	if not _cut_b43300_3:
		_cut_b43300_3 = true
		print("[demo-cut] res://scripts/ui/skirmish_lab_page.gd:_last_rec")
	var _cut: Dictionary
	return _cut
func _row_input(e: InputEvent, i: int) -> void :
	if not _cut_b43300_4:
		_cut_b43300_4 = true
		print("[demo-cut] res://scripts/ui/skirmish_lab_page.gd:_row_input")
func _unit() -> String:
	if not _cut_b43300_5:
		_cut_b43300_5 = true
		print("[demo-cut] res://scripts/ui/skirmish_lab_page.gd:_unit")
	var _cut: String
	return _cut
func _build_prev() -> void :
	if not _cut_b43300_6:
		_cut_b43300_6 = true
		print("[demo-cut] res://scripts/ui/skirmish_lab_page.gd:_build_prev")
func _this_mark() -> String:
	if not _cut_b43300_7:
		_cut_b43300_7 = true
		print("[demo-cut] res://scripts/ui/skirmish_lab_page.gd:_this_mark")
	var _cut: String
	return _cut
func _report_last() -> void :
	if not _cut_b43300_8:
		_cut_b43300_8 = true
		print("[demo-cut] res://scripts/ui/skirmish_lab_page.gd:_report_last")
func _prev_texts(r: Dictionary) -> Dictionary:
	if not _cut_b43300_9:
		_cut_b43300_9 = true
		print("[demo-cut] res://scripts/ui/skirmish_lab_page.gd:_prev_texts")
	var _cut: Dictionary
	return _cut
func _build_vars() -> void :
	if not _cut_b43300_10:
		_cut_b43300_10 = true
		print("[demo-cut] res://scripts/ui/skirmish_lab_page.gd:_build_vars")
func _show_tab(i: int) -> void :
	if not _cut_b43300_11:
		_cut_b43300_11 = true
		print("[demo-cut] res://scripts/ui/skirmish_lab_page.gd:_show_tab")
func _flow(parent: Node) -> HFlowContainer:
	if not _cut_b43300_12:
		_cut_b43300_12 = true
		print("[demo-cut] res://scripts/ui/skirmish_lab_page.gd:_flow")
	var _cut: HFlowContainer
	return _cut
func _turn(what: String, v: int) -> void :
	if not _cut_b43300_13:
		_cut_b43300_13 = true
		print("[demo-cut] res://scripts/ui/skirmish_lab_page.gd:_turn")
func _build_last() -> void :
	if not _cut_b43300_14:
		_cut_b43300_14 = true
		print("[demo-cut] res://scripts/ui/skirmish_lab_page.gd:_build_last")
func _refresh() -> void :
	if not _cut_b43300_15:
		_cut_b43300_15 = true
		print("[demo-cut] res://scripts/ui/skirmish_lab_page.gd:_refresh")
func _layout() -> void :
	if not _cut_b43300_16:
		_cut_b43300_16 = true
		print("[demo-cut] res://scripts/ui/skirmish_lab_page.gd:_layout")
func _how(r: Dictionary) -> String:
	if not _cut_b43300_17:
		_cut_b43300_17 = true
		print("[demo-cut] res://scripts/ui/skirmish_lab_page.gd:_how")
	var _cut: String
	return _cut
