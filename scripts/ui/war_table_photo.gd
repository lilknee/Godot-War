class_name WarTablePhoto
extends RefCounted


static var _cut_e6ab70_1: bool = false
static var _cut_e6ab70_2: bool = false
static var _cut_e6ab70_3: bool = false
static var _cut_e6ab70_4: bool = false
static var _cut_e6ab70_5: bool = false
static var _cut_e6ab70_6: bool = false
static var _cut_e6ab70_7: bool = false
static var _cut_e6ab70_8: bool = false
const MAP_PHOTO: = preload("res://scripts/ui/map_photo.gd")
const TILE: = 1024
const MAX_PX: = 4096
const M_PX: = 0.55
const FIRST_FRAMES: = 3
const NEXT_FRAMES: = 1
const UNITS: = ["soldiers", "vehicles"]
const DAY_ELEV: = 52.0
const DAY_EXPOSURE: = 0.62
static var tex: ImageTexture = null
static var area: = Rect2()
static var daylight: = UserArgs.args.has("--wartabledaylight")
const DARK_FOR_DAY: = 0.5
static var version: = 0
static var ms_tiles: = 0.0
static var ms_finish: = 0.0
static var lo: = Color(0.0, 0.0, 0.0)
static var hi: = Color(1.0, 1.0, 1.0)
static var _of: = 0
static var _taking: = false
static func wanted(g: Node) -> bool:
	if not _cut_e6ab70_1:
		_cut_e6ab70_1 = true
		print("[demo-cut] res://scripts/ui/war_table_photo.gd:wanted")
	var _cut: bool
	return _cut
static func for_game(g: Node) -> ImageTexture:
	if not _cut_e6ab70_2:
		_cut_e6ab70_2 = true
		print("[demo-cut] res://scripts/ui/war_table_photo.gd:for_game")
	var _cut: ImageTexture
	return _cut
static func take(g: Node) -> void :
	if not _cut_e6ab70_3:
		_cut_e6ab70_3 = true
		print("[demo-cut] res://scripts/ui/war_table_photo.gd:take")
static func _day(g: Node) -> bool:
	if not _cut_e6ab70_4:
		_cut_e6ab70_4 = true
		print("[demo-cut] res://scripts/ui/war_table_photo.gd:_day")
	var _cut: bool
	return _cut
static func _levels(img: Image) -> void :
	if not _cut_e6ab70_5:
		_cut_e6ab70_5 = true
		print("[demo-cut] res://scripts/ui/war_table_photo.gd:_levels")
static func _finish(img: Image) -> void :
	if not _cut_e6ab70_6:
		_cut_e6ab70_6 = true
		print("[demo-cut] res://scripts/ui/war_table_photo.gd:_finish")
static var _dump_to: = _dump_arg()
static func _dump_arg() -> String:
	for a: String in UserArgs.args:
		if a.begins_with("--wartablephoto="):
			return a.substr(16)
	return ""
static func _hide(g: Node) -> Array:
	if not _cut_e6ab70_7:
		_cut_e6ab70_7 = true
		print("[demo-cut] res://scripts/ui/war_table_photo.gd:_hide")
	var _cut: Array
	return _cut
static func _show(hid: Array) -> void :
	if not _cut_e6ab70_8:
		_cut_e6ab70_8 = true
		print("[demo-cut] res://scripts/ui/war_table_photo.gd:_show")
