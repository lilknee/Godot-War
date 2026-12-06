class_name CampaignMapNight
extends RefCounted


static var _cut_b07399_1: bool = false
static var POOL: = Color(1.0, 0.88, 0.62)
static var CORE: = Color(1.0, 0.98, 0.92)
static func draw(map, ci: Control, snap: Dictionary, view: Rect2) -> void :
	if not _cut_b07399_1:
		_cut_b07399_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_night.gd:draw")
