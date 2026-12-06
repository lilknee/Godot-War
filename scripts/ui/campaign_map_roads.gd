class_name CampaignMapRoads
extends RefCounted


static var _cut_e8267b_1: bool = false
static var _cut_e8267b_2: bool = false
static var _cut_e8267b_3: bool = false
static var _cut_e8267b_4: bool = false
static var _cut_e8267b_5: bool = false
static var _cut_e8267b_6: bool = false
static var _cut_e8267b_7: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
static var EARTH: = Color(0.36, 0.28, 0.2, 0.88)
static var HOLE: = Color(0.16, 0.13, 0.11, 0.9)
static var WRECK: = Color(0.2, 0.2, 0.21, 0.85)
const FIX_SHOW: = 300.0
static var _by_id: = {}
static var _units: Array = []
static var us_sum: = 0
static var us_peak: = 0
static var frames: = 0
static func reset() -> void :
	if not _cut_e8267b_1:
		_cut_e8267b_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_roads.gd:reset")
static func draw_under(map, ci: Control, snap: Dictionary, view: Rect2, wclock: float) -> void :
	if not _cut_e8267b_2:
		_cut_e8267b_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_roads.gd:draw_under")
static var _spent: = 0
static func _lorry(ci: Control, s: Vector2) -> void :
	if not _cut_e8267b_3:
		_cut_e8267b_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_roads.gd:_lorry")
static func _wreck(ci: Control, s: Vector2, k: float) -> void :
	if not _cut_e8267b_4:
		_cut_e8267b_4 = true
		print("[demo-cut] res://scripts/ui/campaign_map_roads.gd:_wreck")
static func _index(_map, snap: Dictionary) -> void :
	if not _cut_e8267b_5:
		_cut_e8267b_5 = true
		print("[demo-cut] res://scripts/ui/campaign_map_roads.gd:_index")
static func draw_over(map, ci: Control, snap: Dictionary, view: Rect2) -> void :
	if not _cut_e8267b_6:
		_cut_e8267b_6 = true
		print("[demo-cut] res://scripts/ui/campaign_map_roads.gd:draw_over")
static func said_tag(ci: CanvasItem, mp: Vector2, said: String) -> void :
	if not _cut_e8267b_7:
		_cut_e8267b_7 = true
		print("[demo-cut] res://scripts/ui/campaign_map_roads.gd:said_tag")
