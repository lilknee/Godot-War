extends RefCounted


static var _cut_9f0530_1: bool = false
static var _cut_9f0530_2: bool = false
static var _cut_9f0530_3: bool = false
static var _cut_9f0530_4: bool = false
static var _cut_9f0530_5: bool = false
static var _cut_9f0530_6: bool = false
static var _cut_9f0530_7: bool = false
static var _cut_9f0530_8: bool = false
static var _cut_9f0530_9: bool = false
static var _cut_9f0530_10: bool = false
const SLOWEST: = 0.3
const ARRIVE: = 12.0
static func path(u: CampaignUnit) -> PackedVector2Array:
	if not _cut_9f0530_1:
		_cut_9f0530_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_eta.gd:path")
	var _cut: PackedVector2Array
	return _cut
static func pace(u: CampaignUnit, last: bool) -> float:
	if not _cut_9f0530_2:
		_cut_9f0530_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_eta.gd:pace")
	var _cut: float
	return _cut
static func foot(u: CampaignUnit) -> float:
	if not _cut_9f0530_3:
		_cut_9f0530_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_eta.gd:foot")
	var _cut: float
	return _cut
static func fuel_of(w: CampaignWar):
	if not _cut_9f0530_4:
		_cut_9f0530_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_eta.gd:fuel_of")
static func dry(u: CampaignUnit, fuel) -> bool:
	if not _cut_9f0530_5:
		_cut_9f0530_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_eta.gd:dry")
	var _cut: bool
	return _cut
static func to_goal(u: CampaignUnit, fuel = null) -> float:
	if not _cut_9f0530_6:
		_cut_9f0530_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_eta.gd:to_goal")
	var _cut: float
	return _cut
static func into(u: CampaignUnit, o: Vector2, h: float, margin: float, fuel = null) -> Array:
	if not _cut_9f0530_7:
		_cut_9f0530_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_eta.gd:into")
	var _cut: Array
	return _cut
static func etas(w: CampaignWar, side: int) -> Dictionary:
	if not _cut_9f0530_8:
		_cut_9f0530_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_eta.gd:etas")
	var _cut: Dictionary
	return _cut
static func entry(a: Vector2, b: Vector2, o: Vector2, h: float) -> float:
	if not _cut_9f0530_9:
		_cut_9f0530_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_eta.gd:entry")
	var _cut: float
	return _cut
static func clock(s: float) -> String:
	if not _cut_9f0530_10:
		_cut_9f0530_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_eta.gd:clock")
	var _cut: String
	return _cut
