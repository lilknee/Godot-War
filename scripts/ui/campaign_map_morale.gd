extends RefCounted


static var _cut_f09130_1: bool = false
static var _cut_f09130_2: bool = false
static var _cut_f09130_3: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const WORDS: = preload("res://scripts/ui/campaign_map_words.gd")
const TRAIL: = 120.0
const DASH: = 6.0
const GAP: = 4.0
const FRESH: = 300.0
static var CUT_INK: = Color(0.62, 0.38, 0.1)
static var FLAG: = Color(0.97, 0.97, 0.95)
static func draw(ci: CanvasItem, map, snap: Dictionary, view: Rect2) -> void :
	if not _cut_f09130_1:
		_cut_f09130_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_morale.gd:draw")
static func _trail(ci: CanvasItem, a: Vector2, b: Vector2, ink: Color) -> void :
	if not _cut_f09130_2:
		_cut_f09130_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_morale.gd:_trail")
static func _flag(ci: CanvasItem, s: Vector2, a: float) -> void :
	if not _cut_f09130_3:
		_cut_f09130_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_morale.gd:_flag")
