extends RefCounted


static var _cut_495c63_1: bool = false
static var _cut_495c63_2: bool = false
static var _cut_495c63_3: bool = false
static var _cut_495c63_4: bool = false
static var _cut_495c63_5: bool = false
static var _cut_495c63_6: bool = false
static var _cut_495c63_7: bool = false
static var _cut_495c63_8: bool = false
static var _cut_495c63_9: bool = false
static var _cut_495c63_10: bool = false
static var _cut_495c63_11: bool = false
const WORDS: = preload("res://scripts/ui/campaign_map_words.gd")
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
static var AMBER: = Color(0.8, 0.45, 0.12)
static var AMBER_FILL: = Color(0.98, 0.9, 0.8)
const HIT_PX: = 16.0
const NAMED_PPM: = 0.035
const NOW_FOR: = 20.0
static func draw(map, ci: Control, snap: Dictionary, view: Rect2) -> void :
	if not _cut_495c63_1:
		_cut_495c63_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_pens.gd:draw")
static func _known(p: Dictionary, side: int, clock: float, fog: bool) -> bool:
	if not _cut_495c63_2:
		_cut_495c63_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_pens.gd:_known")
	var _cut: bool
	return _cut
static func _our_pen(map, ci: Control, s: Vector2, p: Dictionary, named: bool) -> void :
	if not _cut_495c63_3:
		_cut_495c63_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_pens.gd:_our_pen")
static func _their_pen(map, ci: Control, s: Vector2, p: Dictionary, mine: int, clock: float, fog: bool, 
		named: bool) -> void :
	if not _cut_495c63_4:
		_cut_495c63_4 = true
		print("[demo-cut] res://scripts/ui/campaign_map_pens.gd:_their_pen")
static func _column(map, ci: Control, col: Dictionary, mine: int, view: Rect2, named: bool, held_ours: int) -> void :
	if not _cut_495c63_5:
		_cut_495c63_5 = true
		print("[demo-cut] res://scripts/ui/campaign_map_pens.gd:_column")
static func _cuffs(ci: CanvasItem, at: Vector2, col: Color, k: float) -> void :
	if not _cut_495c63_6:
		_cut_495c63_6 = true
		print("[demo-cut] res://scripts/ui/campaign_map_pens.gd:_cuffs")
static func _span(s: float) -> String:
	if not _cut_495c63_7:
		_cut_495c63_7 = true
		print("[demo-cut] res://scripts/ui/campaign_map_pens.gd:_span")
	var _cut: String
	return _cut
static func target_at(map, sp: Vector2) -> Dictionary:
	if not _cut_495c63_8:
		_cut_495c63_8 = true
		print("[demo-cut] res://scripts/ui/campaign_map_pens.gd:target_at")
	var _cut: Dictionary
	return _cut
static func right_click(map, mb: InputEventMouseButton, _at: Vector2) -> bool:
	if not _cut_495c63_9:
		_cut_495c63_9 = true
		print("[demo-cut] res://scripts/ui/campaign_map_pens.gd:right_click")
	var _cut: bool
	return _cut
static func _unit(map, id: int) -> Dictionary:
	if not _cut_495c63_10:
		_cut_495c63_10 = true
		print("[demo-cut] res://scripts/ui/campaign_map_pens.gd:_unit")
	var _cut: Dictionary
	return _cut
static func _raider(u: Dictionary) -> bool:
	if not _cut_495c63_11:
		_cut_495c63_11 = true
		print("[demo-cut] res://scripts/ui/campaign_map_pens.gd:_raider")
	var _cut: bool
	return _cut
