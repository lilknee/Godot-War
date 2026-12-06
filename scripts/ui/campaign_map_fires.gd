class_name CampaignMapFires
extends RefCounted


static var _cut_2bccc3_1: bool = false
static var _cut_2bccc3_2: bool = false
static var _cut_2bccc3_3: bool = false
static var _cut_2bccc3_4: bool = false
static var _cut_2bccc3_5: bool = false
static var _cut_2bccc3_6: bool = false
const ARC_LOB: = 0.24
const ARC_PTS: = 16
const LAND_S: = 2.6
const RUNWAY: = Vector2(30.0, 6.0)
const STRIP: = Vector2(20.0, 4.0)
static var HOT: = Color(1.0, 0.86, 0.55)
static var on: = true
static func draw(map, ci: Control, snap: Dictionary, view: Rect2, wclock: float) -> void :
	if not _cut_2bccc3_1:
		_cut_2bccc3_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fires.gd:draw")
static func _arc(ci: Control, a: Vector2, b: Vector2, q: float, col: Color) -> void :
	if not _cut_2bccc3_2:
		_cut_2bccc3_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fires.gd:_arc")
static func _landing(ci: Control, s: Vector2, age: float, sheaf_px: float, n: int, seed_v: int) -> void :
	if not _cut_2bccc3_3:
		_cut_2bccc3_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fires.gd:_landing")
static func _strike(map, ci: Control, s: Dictionary, wclock: float, spd: float, mine: int, 
		fog: bool, room: Rect2, ppm: float) -> void :
	if not _cut_2bccc3_4:
		_cut_2bccc3_4 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fires.gd:_strike")
static func _clip(a: Vector2, b: Vector2, r: Rect2) -> Vector2:
	if not _cut_2bccc3_5:
		_cut_2bccc3_5 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fires.gd:_clip")
	var _cut: Vector2
	return _cut
static func _field(ci: Control, s: Vector2, f: Dictionary, yours: bool, pri: float, font: Font, words = null) -> void :
	if not _cut_2bccc3_6:
		_cut_2bccc3_6 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fires.gd:_field")
