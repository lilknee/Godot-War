extends RefCounted


static var _cut_6fd282_1: bool = false
static var _cut_6fd282_2: bool = false
static var _cut_6fd282_3: bool = false
static var _cut_6fd282_4: bool = false
static var _cut_6fd282_5: bool = false
static var _cut_6fd282_6: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const WORDS: = preload("res://scripts/ui/campaign_map_words.gd")
const GLYPH: = [&"grain", &"fuel", &"ammo"]
const NAME: = ["GRAIN ELEVATOR", "FUEL DEPOT", "AMMO DUMP"]
const KIND_ID: = ["grain", "fuel", "ammo"]
const WASH: = 0.16
const EDGE: = 0.3
static var CUT_INK: = Color(0.86, 0.46, 0.16)
const FIGURE_PX: = 54.0
const DISC_R: = 11.0
const NAME_ZOOM: = 2600.0
const FIGURE_ZOOM: = 1500.0
static func overlay(ci: CanvasItem, map, snap: Dictionary, view: Rect2) -> void :
	if not _cut_6fd282_1:
		_cut_6fd282_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_ground.gd:overlay")
static func _holder(snap: Dictionary, k: int, map) -> int:
	if not _cut_6fd282_2:
		_cut_6fd282_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_ground.gd:_holder")
	var _cut: int
	return _cut
static func _hatch(ci: CanvasItem, q: PackedVector2Array, col: Color) -> void :
	if not _cut_6fd282_3:
		_cut_6fd282_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_ground.gd:_hatch")
static func road_home(ci: CanvasItem, map, snap: Dictionary, k: int) -> void :
	if not _cut_6fd282_4:
		_cut_6fd282_4 = true
		print("[demo-cut] res://scripts/ui/campaign_map_ground.gd:road_home")
static func depots(ci: CanvasItem, map, snap: Dictionary, view: Rect2) -> void :
	if not _cut_6fd282_5:
		_cut_6fd282_5 = true
		print("[demo-cut] res://scripts/ui/campaign_map_ground.gd:depots")
static func _gives(d: Dictionary, bk: CampaignBook, fuel_war: bool, sight: = false) -> String:
	if not _cut_6fd282_6:
		_cut_6fd282_6 = true
		print("[demo-cut] res://scripts/ui/campaign_map_ground.gd:_gives")
	var _cut: String
	return _cut
