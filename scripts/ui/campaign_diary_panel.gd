class_name CampaignDiaryPanel
extends Control


static var _cut_91f410_1: bool = false
static var _cut_91f410_2: bool = false
static var _cut_91f410_3: bool = false
static var _cut_91f410_4: bool = false
static var _cut_91f410_5: bool = false
static var _cut_91f410_6: bool = false
static var _cut_91f410_7: bool = false
static var _cut_91f410_8: bool = false
static var _cut_91f410_9: bool = false
static var _cut_91f410_10: bool = false
static var _cut_91f410_11: bool = false
static var _cut_91f410_12: bool = false
static var _cut_91f410_13: bool = false
const EVERY: = 0.25
const W: = 540.0
const PAD: = 18.0
const LIST_H: = 330.0
const ROLL_KEEP: = 40
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
var map = null
var vm: = {}
var age: = 99.0
var hover: = -1
var list: _DiaryList = null
var _t: = 0.0
var _won_shown: = false
var _recs: = {}
func setup(m) -> void :
	if not _cut_91f410_1:
		_cut_91f410_1 = true
		print("[demo-cut] res://scripts/ui/campaign_diary_panel.gd:setup")
func toggle() -> void :
	if not _cut_91f410_2:
		_cut_91f410_2 = true
		print("[demo-cut] res://scripts/ui/campaign_diary_panel.gd:toggle")
func _go(at: Vector2) -> void :
	if not _cut_91f410_3:
		_cut_91f410_3 = true
		print("[demo-cut] res://scripts/ui/campaign_diary_panel.gd:_go")
func _process(delta: float) -> void :
	if not _cut_91f410_4:
		_cut_91f410_4 = true
		print("[demo-cut] res://scripts/ui/campaign_diary_panel.gd:_process")
func refresh() -> void :
	if not _cut_91f410_5:
		_cut_91f410_5 = true
		print("[demo-cut] res://scripts/ui/campaign_diary_panel.gd:refresh")
func _fallen_row(n) -> Dictionary:
	if not _cut_91f410_6:
		_cut_91f410_6 = true
		print("[demo-cut] res://scripts/ui/campaign_diary_panel.gd:_fallen_row")
	var _cut: Dictionary
	return _cut
func _head_h() -> float:
	if not _cut_91f410_7:
		_cut_91f410_7 = true
		print("[demo-cut] res://scripts/ui/campaign_diary_panel.gd:_head_h")
	var _cut: float
	return _cut
func _layout() -> void :
	if not _cut_91f410_8:
		_cut_91f410_8 = true
		print("[demo-cut] res://scripts/ui/campaign_diary_panel.gd:_layout")
func _close_rect() -> Rect2:
	if not _cut_91f410_9:
		_cut_91f410_9 = true
		print("[demo-cut] res://scripts/ui/campaign_diary_panel.gd:_close_rect")
	var _cut: Rect2
	return _cut
func _gui_input(e: InputEvent) -> void :
	if not _cut_91f410_10:
		_cut_91f410_10 = true
		print("[demo-cut] res://scripts/ui/campaign_diary_panel.gd:_gui_input")
func _notification(what: int) -> void :
	if not _cut_91f410_11:
		_cut_91f410_11 = true
		print("[demo-cut] res://scripts/ui/campaign_diary_panel.gd:_notification")
func _draw() -> void :
	if not _cut_91f410_12:
		_cut_91f410_12 = true
		print("[demo-cut] res://scripts/ui/campaign_diary_panel.gd:_draw")
class _DiaryList:
	extends Control
	var diary = null
	var rows: Array = []
	var scroll: = 0.0
	var hover: = -1
	const HEAD_H: = 30.0
	const ROW_H: = 20.0
	const PADL: = 18.0
	func _init() -> void :
		pass
	func set_rows(r: Array) -> void :
		pass
	func _h(row: Dictionary) -> float:
		var _cut: float
		return _cut
	func content_h() -> float:
		var _cut: float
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
static func _name_of(n) -> String:
	if not _cut_91f410_13:
		_cut_91f410_13 = true
		print("[demo-cut] res://scripts/ui/campaign_diary_panel.gd:_name_of")
	var _cut: String
	return _cut
