class_name CampaignMapGuns
extends RefCounted


static var _cut_139b0c_1: bool = false
static var _cut_139b0c_2: bool = false
static var _cut_139b0c_3: bool = false
static var _cut_139b0c_4: bool = false
static var _cut_139b0c_5: bool = false
static var _cut_139b0c_6: bool = false
static var _cut_139b0c_7: bool = false
static var _cut_139b0c_8: bool = false
static var _cut_139b0c_9: bool = false
static var _cut_139b0c_10: bool = false
static var _cut_139b0c_11: bool = false
static var _cut_139b0c_12: bool = false
static var _cut_139b0c_13: bool = false
static var _cut_139b0c_14: bool = false
static var _cut_139b0c_15: bool = false
static var _cut_139b0c_16: bool = false
static var _cut_139b0c_17: bool = false
static var _cut_139b0c_18: bool = false
static var _cut_139b0c_19: bool = false
static var _cut_139b0c_20: bool = false
static var _cut_139b0c_21: bool = false
static var _cut_139b0c_22: bool = false
static var _cut_139b0c_23: bool = false
static var _cut_139b0c_24: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const WORDS: = preload("res://scripts/ui/campaign_map_words.gd")
const ARC_LOB: = 0.24
const ARC_PTS: = 18
const RETICLE: = 10.0
const OWN_SHARE: = 0.5
static var pointer: = Vector2.INF
static var ground_moves: bool = not UserArgs.args.has("--oldbatteryground")
static func on(map) -> bool:
	if not _cut_139b0c_1:
		_cut_139b0c_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:on")
	var _cut: bool
	return _cut
static func fire_def(u: Dictionary) -> Dictionary:
	if not _cut_139b0c_2:
		_cut_139b0c_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:fire_def")
	var _cut: Dictionary
	return _cut
static func reach_of(u: Dictionary) -> float:
	if not _cut_139b0c_3:
		_cut_139b0c_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:reach_of")
	var _cut: float
	return _cut
static func own_ground(snap: Dictionary, side: int, p: Vector2) -> bool:
	if not _cut_139b0c_4:
		_cut_139b0c_4 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:own_ground")
	var _cut: bool
	return _cut
static func firing_spot(snap: Dictionary, side: int, from: Vector2, reach: float, at: Vector2) -> Vector2:
	if not _cut_139b0c_5:
		_cut_139b0c_5 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:firing_spot")
	var _cut: Vector2
	return _cut
static func held(map) -> Dictionary:
	if not _cut_139b0c_6:
		_cut_139b0c_6 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:held")
	var _cut: Dictionary
	return _cut
static func enemy_under(map, sp: Vector2) -> int:
	if not _cut_139b0c_7:
		_cut_139b0c_7 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:enemy_under")
	var _cut: int
	return _cut
static func own_under(map, sp: Vector2) -> int:
	if not _cut_139b0c_8:
		_cut_139b0c_8 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:own_under")
	var _cut: int
	return _cut
static func _unit(map, id: int) -> Dictionary:
	if not _cut_139b0c_9:
		_cut_139b0c_9 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:_unit")
	var _cut: Dictionary
	return _cut
static func preview(map, sp: Vector2) -> Dictionary:
	if not _cut_139b0c_10:
		_cut_139b0c_10 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:preview")
	var _cut: Dictionary
	return _cut
static func right_click(map, mb: InputEventMouseButton, at: Vector2) -> bool:
	if not _cut_139b0c_11:
		_cut_139b0c_11 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:right_click")
	var _cut: bool
	return _cut
static var HALO: = Color(0.97, 0.97, 0.95, 0.55)
static func draw(map, ci: Control, snap: Dictionary, view: Rect2) -> void :
	if not _cut_139b0c_12:
		_cut_139b0c_12 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:draw")
static func draw_over(map, ci: Control, view: Rect2) -> void :
	if not _cut_139b0c_13:
		_cut_139b0c_13 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:draw_over")
static func _draw_targets(map, ci: Control, view: Rect2) -> void :
	if not _cut_139b0c_14:
		_cut_139b0c_14 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:_draw_targets")
static func _draw_fire(map, ci: Control, pv: Dictionary, mp: Vector2) -> void :
	if not _cut_139b0c_15:
		_cut_139b0c_15 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:_draw_fire")
static func _stroke(map, ci: CanvasItem, a: Vector2, b: Vector2, col: Color, w: float, on_px: float, 
		off_px: float) -> void :
	if not _cut_139b0c_16:
		_cut_139b0c_16 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:_stroke")
static func _secs(t: float) -> String:
	if not _cut_139b0c_17:
		_cut_139b0c_17 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:_secs")
	var _cut: String
	return _cut
static func _km(m: float) -> String:
	if not _cut_139b0c_18:
		_cut_139b0c_18 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:_km")
	var _cut: String
	return _cut
static func _word(u: Dictionary) -> String:
	if not _cut_139b0c_19:
		_cut_139b0c_19 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:_word")
	var _cut: String
	return _cut
static func ring(map, ci: Control, c: Vector2, r: float, view: Rect2, label: String) -> void :
	if not _cut_139b0c_20:
		_cut_139b0c_20 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:ring")
static func reticle(ci: CanvasItem, at: Vector2, col: Color, k: = 1.0) -> void :
	if not _cut_139b0c_21:
		_cut_139b0c_21 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:reticle")
static func _arc(ci: CanvasItem, a: Vector2, b: Vector2, col: Color) -> void :
	if not _cut_139b0c_22:
		_cut_139b0c_22 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:_arc")
static func pips(ci: CanvasItem, s: Vector2, ammo: float, cs: float, own: bool) -> void :
	if not _cut_139b0c_23:
		_cut_139b0c_23 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:pips")
static func aim_shown(map, snap: Dictionary, a: Dictionary, tu: Dictionary) -> Vector2:
	if not _cut_139b0c_24:
		_cut_139b0c_24 = true
		print("[demo-cut] res://scripts/ui/campaign_map_guns.gd:aim_shown")
	var _cut: Vector2
	return _cut
