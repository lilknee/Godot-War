class_name CampaignMapTerrain
extends RefCounted


static var _cut_945015_1: bool = false
static var _cut_945015_2: bool = false
static var _cut_945015_3: bool = false
static var WATER: = Color(0.3, 0.44, 0.58, 0.9)
static var WATER_EDGE: = Color(0.16, 0.24, 0.33, 0.9)
static var BRIDGE: = Color(0.18, 0.17, 0.16)
static func ditch(map, ci: Control, ln: Dictionary, col: Color) -> void :
	if not _cut_945015_1:
		_cut_945015_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_terrain.gd:ditch")
static func rivers(map, ci: Control, snap: Dictionary, view: Rect2, water: = true) -> void :
	if not _cut_945015_2:
		_cut_945015_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_terrain.gd:rivers")
static func water_ground(ci: CanvasItem, rv: Dictionary) -> void :
	if not _cut_945015_3:
		_cut_945015_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_terrain.gd:water_ground")
