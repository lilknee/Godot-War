class_name CqbLabPanel
extends CanvasLayer


static var _cut_5a5d1e_1: bool = false
static var _cut_5a5d1e_2: bool = false
static var _cut_5a5d1e_3: bool = false
static var _cut_5a5d1e_4: bool = false
static var _cut_5a5d1e_5: bool = false
static var _cut_5a5d1e_6: bool = false
const DIALS: = preload("res://scripts/ai/cqb_dials.gd")
const W: = 470.0
const LAYER: = 41
const GROUPS: = [["reaction", "REACTION"], ["pathfinding", "PATHFINDING"], ["logic", "LOGIC"]]
var lab = null
var _box: PanelContainer = null
var _col: VBoxContainer = null
var _head: Label = null
var _status: Label = null
var _list: Label = null
var _log: Label = null
var _pause_b: Button = null
var _cam_b: Button = null
var _explore_b: Button = null
var _scenes: LineEdit = null
var _scroll: ScrollContainer = null
var _tilt: HSlider = null
var _rule_b: = {}
var _rows: = {}
var _t: = 0.0
func _ready() -> void :
	if not _cut_5a5d1e_1:
		_cut_5a5d1e_1 = true
		print("[demo-cut] res://scripts/ui/cqb_lab_panel.gd:_ready")
func _label(parent: Node, size: int, wrap: = true) -> Label:
	if not _cut_5a5d1e_2:
		_cut_5a5d1e_2 = true
		print("[demo-cut] res://scripts/ui/cqb_lab_panel.gd:_label")
	var _cut: Label
	return _cut
func _button(parent: Node, text: String, f: Callable) -> Button:
	if not _cut_5a5d1e_3:
		_cut_5a5d1e_3 = true
		print("[demo-cut] res://scripts/ui/cqb_lab_panel.gd:_button")
	var _cut: Button
	return _cut
func _dial_row(parent: Node, r: Array) -> void :
	if not _cut_5a5d1e_4:
		_cut_5a5d1e_4 = true
		print("[demo-cut] res://scripts/ui/cqb_lab_panel.gd:_dial_row")
func _mark(what: String) -> void :
	if not _cut_5a5d1e_5:
		_cut_5a5d1e_5 = true
		print("[demo-cut] res://scripts/ui/cqb_lab_panel.gd:_mark")
func _process(delta: float) -> void :
	if not _cut_5a5d1e_6:
		_cut_5a5d1e_6 = true
		print("[demo-cut] res://scripts/ui/cqb_lab_panel.gd:_process")
