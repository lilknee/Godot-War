class_name PerfLabPanel
extends CanvasLayer


static var _cut_4c6286_1: bool = false
static var _cut_4c6286_2: bool = false
static var _cut_4c6286_3: bool = false
static var _cut_4c6286_4: bool = false
static var _cut_4c6286_5: bool = false
static var _cut_4c6286_6: bool = false
static var _cut_4c6286_7: bool = false
static var _cut_4c6286_8: bool = false
const PANEL_W: = 360.0
const PAD: = 16.0
const TOP: = 56.0
const TABS_Y: = 70.0
const BODY_Y: = 94.0
const ROW_H_MAX: = 22.0
const ROW_H_MIN: = 16.0
const SECTION_H: = 24.0
const KEY: = KEY_F6
enum Tab{LIVE, SWITCHES, TEST, BATTLES, MIND}
const TAB_WORD: = ["LIVE", "SWITCHES", "CHECK", "BATTLES", "MIND"]
const CELL_H_MAX: = 26.0
const CELL_H_MIN: = 18.0
const MIND_H_MAX: = 40.0
const MIND_H_MIN: = 34.0
const MIND_HEAD: = 88.0
const MIND_FOOT: = 112.0
var lab: PerfLab = null
var tab: = Tab.LIVE
var shown: = true
var _body: _Body = null
var _chip: _Chip = null
func _ready() -> void :
	if not _cut_4c6286_1:
		_cut_4c6286_1 = true
		print("[demo-cut] res://scripts/ui/perf_lab_panel.gd:_ready")
func show_panel(on: bool) -> void :
	if not _cut_4c6286_2:
		_cut_4c6286_2 = true
		print("[demo-cut] res://scripts/ui/perf_lab_panel.gd:show_panel")
func refresh() -> void :
	if not _cut_4c6286_3:
		_cut_4c6286_3 = true
		print("[demo-cut] res://scripts/ui/perf_lab_panel.gd:refresh")
func _place() -> void :
	if not _cut_4c6286_4:
		_cut_4c6286_4 = true
		print("[demo-cut] res://scripts/ui/perf_lab_panel.gd:_place")
func _input(e: InputEvent) -> void :
	if not _cut_4c6286_5:
		_cut_4c6286_5 = true
		print("[demo-cut] res://scripts/ui/perf_lab_panel.gd:_input")
static func ms_word(ms: float) -> String:
	if not _cut_4c6286_6:
		_cut_4c6286_6 = true
		print("[demo-cut] res://scripts/ui/perf_lab_panel.gd:ms_word")
	var _cut: String
	return _cut
static func rate_word(x: float) -> String:
	if not _cut_4c6286_7:
		_cut_4c6286_7 = true
		print("[demo-cut] res://scripts/ui/perf_lab_panel.gd:rate_word")
	var _cut: String
	return _cut
static func thousands(n: int) -> String:
	if not _cut_4c6286_8:
		_cut_4c6286_8 = true
		print("[demo-cut] res://scripts/ui/perf_lab_panel.gd:thousands")
	var _cut: String
	return _cut
class _Chip:
	extends Button
	var panel: PerfLabPanel = null
	var word: = "PERFORMANCE"
	var lit: = false
	func _init() -> void :
		pass
	func measure() -> Vector2:
		var _cut: Vector2
		return _cut
	func _draw() -> void :
		pass
class _Body:
	extends Control
	var panel: PerfLabPanel = null
	var _hot: = ""
	var _rects: = {}
	var _row_h: = PerfLabPanel.ROW_H_MAX
	var _cell_h: = PerfLabPanel.CELL_H_MAX
	var _line: = ""
	var _drag: = -1
	var _mind_h: = PerfLabPanel.MIND_H_MAX
	static var _title: Font = null
	static var _tab: Font = null
	static var _big: Font = null
	func _init() -> void :
		pass
	func _ready() -> void :
		pass
	func height(room: float) -> float:
		var _cut: float
		return _cut
	func _gui_input(e: InputEvent) -> void :
		pass
	func _slide(p: int, x: float) -> void :
		pass
	func _notification(what: int) -> void :
		pass
	func _at(p: Vector2) -> String:
		var _cut: String
		return _cut
	func _click(what: String) -> void :
		pass
	func _draw() -> void :
		pass
	func _draw_live(lab: PerfLab) -> void :
		pass
	func _draw_switches(lab: PerfLab) -> void :
		pass
	func _para(text: String, at: Vector2, px: int, col: Color, width: float, lead: = 14.0) -> float:
		var _cut: float
		return _cut
	func _draw_battles(lab: PerfLab) -> void :
		pass
	func _battle_state(id: String) -> String:
		var _cut: String
		return _cut
	func _draw_mind(lab: PerfLab) -> void :
		pass
	func _draw_test(lab: PerfLab) -> void :
		pass
	func _now_word(lab: PerfLab) -> String:
		var _cut: String
		return _cut
	func _draw_views(lab: PerfLab, y: float) -> float:
		var _cut: float
		return _cut
