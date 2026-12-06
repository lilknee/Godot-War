class_name RoyaleRoster
extends RefCounted


static var _cut_05decb_1: bool = false
static var _cut_05decb_2: bool = false
static var _cut_05decb_3: bool = false
static var _cut_05decb_4: bool = false
static var _cut_05decb_5: bool = false
static var _cut_05decb_6: bool = false
static var _cut_05decb_7: bool = false
const ROW_H: = 24.0
const PANEL_W: = 320.0
const DOT_STEP: = 13.0
const DOT_STEP_MANY: = 10.0
static func wanted() -> bool:
	if not _cut_05decb_1:
		_cut_05decb_1 = true
		print("[demo-cut] res://scripts/ui/royale_roster.gd:wanted")
	var _cut: bool
	return _cut
static func people(rows: Array) -> Array:
	if not _cut_05decb_2:
		_cut_05decb_2 = true
		print("[demo-cut] res://scripts/ui/royale_roster.gd:people")
	var _cut: Array
	return _cut
static func mark_out(rows: Array, game: Node) -> void :
	if not _cut_05decb_3:
		_cut_05decb_3 = true
		print("[demo-cut] res://scripts/ui/royale_roster.gd:mark_out")
static func dot_step(n: int) -> float:
	if not _cut_05decb_4:
		_cut_05decb_4 = true
		print("[demo-cut] res://scripts/ui/royale_roster.gd:dot_step")
	var _cut: float
	return _cut
static func chip_width(n: int) -> float:
	if not _cut_05decb_5:
		_cut_05decb_5 = true
		print("[demo-cut] res://scripts/ui/royale_roster.gd:chip_width")
	var _cut: float
	return _cut
static func panel_size(rows: Array) -> Vector2:
	if not _cut_05decb_6:
		_cut_05decb_6 = true
		print("[demo-cut] res://scripts/ui/royale_roster.gd:panel_size")
	var _cut: Vector2
	return _cut
static func draw_panel(c: Control, rows: Array) -> void :
	if not _cut_05decb_7:
		_cut_05decb_7 = true
		print("[demo-cut] res://scripts/ui/royale_roster.gd:draw_panel")
