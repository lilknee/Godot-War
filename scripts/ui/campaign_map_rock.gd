class_name CampaignMapRock
extends RefCounted


static var _cut_68d764_1: bool = false
static var _cut_68d764_2: bool = false
static var _cut_68d764_3: bool = false
static var TOP: = Color(0.46, 0.38, 0.29, 0.34)
static var SUMMIT: = Color(0.38, 0.3, 0.22, 0.42)
static var FACE: = Color(0.22, 0.16, 0.11, 0.85)
static var HACHURE: = Color(0.22, 0.16, 0.11, 0.5)
static var PATH: = Color(0.96, 0.92, 0.82, 0.9)
static var INK: = Color(0.2, 0.15, 0.1, 0.9)
static var TRACK: = Color(0.42, 0.3, 0.18, 0.85)
static var RUIN: = Color(0.3, 0.22, 0.14, 0.9)
static var RUIN_FILL: = Color(0.62, 0.5, 0.36, 0.55)
const PLAIN_M: = 196
static var _for: = 0
static var _tris: Array = []
static func _cut(ts: TerraceSet) -> void :
	if not _cut_68d764_1:
		_cut_68d764_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_rock.gd:_cut")
static func draw(map, ci: Control, view: Rect2) -> void :
	if not _cut_68d764_2:
		_cut_68d764_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_rock.gd:draw")
static func _dashed(ci: Control, line: PackedVector2Array, col: Color, w: float, dash: float) -> void :
	if not _cut_68d764_3:
		_cut_68d764_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_rock.gd:_dashed")
