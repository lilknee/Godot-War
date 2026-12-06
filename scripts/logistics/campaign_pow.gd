class_name CampaignPow
extends RefCounted


static var _cut_4ad5d2_1: bool = false
static var _cut_4ad5d2_2: bool = false
static var _cut_4ad5d2_3: bool = false
static var _cut_4ad5d2_4: bool = false
static var _cut_4ad5d2_5: bool = false
static var _cut_4ad5d2_6: bool = false
static var _cut_4ad5d2_7: bool = false
static var _cut_4ad5d2_8: bool = false
static var _cut_4ad5d2_9: bool = false
const HOME_ROAD: = 3600.0
const HELD_R: = 160.0
static func worth(man: Dictionary) -> int:
	if not _cut_4ad5d2_1:
		_cut_4ad5d2_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_pow.gd:worth")
	var _cut: int
	return _cut
static func file(w: CampaignWar, side: int, label: String, uid: int, man: Dictionary, by: int, 
		hold: int, fob: int, at: Vector2, how: String, wounded: = false) -> Dictionary:
	if not _cut_4ad5d2_2:
		_cut_4ad5d2_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_pow.gd:file")
	var _cut: Dictionary
	return _cut
static func sync(w: CampaignWar) -> void :
	if not _cut_4ad5d2_3:
		_cut_4ad5d2_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_pow.gd:sync")
static func free_entry(w: CampaignWar, side: int, e: Dictionary, deed: String, escaped: bool) -> void :
	if not _cut_4ad5d2_4:
		_cut_4ad5d2_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_pow.gd:free_entry")
static func free_held_by(w: CampaignWar, holder: int, side: int, deed: String, near: = Vector2.INF) -> int:
	if not _cut_4ad5d2_5:
		_cut_4ad5d2_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_pow.gd:free_held_by")
	var _cut: int
	return _cut
static func free_at_fob(w: CampaignWar, fob: int, deed: String) -> Array:
	if not _cut_4ad5d2_6:
		_cut_4ad5d2_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_pow.gd:free_at_fob")
	var _cut: Array
	return _cut
static func move_pen(w: CampaignWar, fob: int, to: int) -> void :
	if not _cut_4ad5d2_7:
		_cut_4ad5d2_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_pow.gd:move_pen")
static func held(w: CampaignWar, side: int) -> int:
	if not _cut_4ad5d2_8:
		_cut_4ad5d2_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_pow.gd:held")
	var _cut: int
	return _cut
static func held_worth(w: CampaignWar, side: int) -> int:
	if not _cut_4ad5d2_9:
		_cut_4ad5d2_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_pow.gd:held_worth")
	var _cut: int
	return _cut
