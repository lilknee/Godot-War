class_name CampaignMapAirlift
extends RefCounted


static var _cut_1d0c7b_1: bool = false
static var _cut_1d0c7b_2: bool = false
static var _cut_1d0c7b_3: bool = false
static func on(_map) -> bool:
	if not _cut_1d0c7b_1:
		_cut_1d0c7b_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_airlift.gd:on")
	var _cut: bool
	return _cut
static func right_click(_map, _mb: InputEventMouseButton, _at: Vector2) -> bool:
	if not _cut_1d0c7b_2:
		_cut_1d0c7b_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_airlift.gd:right_click")
	var _cut: bool
	return _cut
static func draw(_map, _ci: CanvasItem, _snap: Dictionary, _view) -> void :
	if not _cut_1d0c7b_3:
		_cut_1d0c7b_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_airlift.gd:draw")
