class_name CampaignMindSight
extends RefCounted


static var _cut_25378f_1: bool = false
static var _cut_25378f_2: bool = false
static var _cut_25378f_3: bool = false
static var _cut_25378f_4: bool = false
static var _cut_25378f_5: bool = false
static var _cut_25378f_6: bool = false
static var _cut_25378f_7: bool = false
static var _cut_25378f_8: bool = false
static var _cut_25378f_9: bool = false
static var _cut_25378f_10: bool = false
static var _cut_25378f_11: bool = false
static var _cut_25378f_12: bool = false
static var _cut_25378f_13: bool = false
static var _cut_25378f_14: bool = false
static var _cut_25378f_15: bool = false
static var _old: = OS.get_cmdline_user_args().has("--oldfairness")
const HEARD_R: = 800.0
const HEARD_S: = 120.0
const CLOSING_M: = 60.0
const CLOSING_S: = 120.0
const SAMPLE_T: = 10.0
const LIVE_S: = 60.0
const UP_HIGH: = 2.0
static func fair(w: CampaignWar, side: int) -> bool:
	if not _cut_25378f_1:
		_cut_25378f_1 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_sight.gd:fair")
	var _cut: bool
	return _cut
static func fob_known(w: CampaignWar, side: int, f: Dictionary) -> bool:
	if not _cut_25378f_2:
		_cut_25378f_2 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_sight.gd:fob_known")
	var _cut: bool
	return _cut
static func belt(w: CampaignWar, side: int, at: Vector2) -> int:
	if not _cut_25378f_3:
		_cut_25378f_3 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_sight.gd:belt")
	var _cut: int
	return _cut
static func heard(w: CampaignWar, side: int, e: Dictionary) -> bool:
	if not _cut_25378f_4:
		_cut_25378f_4 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_sight.gd:heard")
	var _cut: bool
	return _cut
static func closing(w: CampaignWar, side: int, id: int) -> bool:
	if not _cut_25378f_5:
		_cut_25378f_5 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_sight.gd:closing")
	var _cut: bool
	return _cut
static func dug(w: CampaignWar, side: int, id: int) -> float:
	if not _cut_25378f_6:
		_cut_25378f_6 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_sight.gd:dug")
	var _cut: float
	return _cut
static func sees_live(w: CampaignWar, side: int, e: CampaignUnit) -> bool:
	if not _cut_25378f_7:
		_cut_25378f_7 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_sight.gd:sees_live")
	var _cut: bool
	return _cut
static func squad_near(sq, at: Vector3, r: float) -> bool:
	if not _cut_25378f_8:
		_cut_25378f_8 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_sight.gd:squad_near")
	var _cut: bool
	return _cut
static func own_squads(c, side: int) -> Array:
	if not _cut_25378f_9:
		_cut_25378f_9 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_sight.gd:own_squads")
	var _cut: Array
	return _cut
static func seen_up_high(c, side: int, at: Vector2, r: float) -> Dictionary:
	if not _cut_25378f_10:
		_cut_25378f_10 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_sight.gd:seen_up_high")
	var _cut: Dictionary
	return _cut
static func relay_seen(c, side: int, sq, ids: Array) -> int:
	if not _cut_25378f_11:
		_cut_25378f_11 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_sight.gd:relay_seen")
	var _cut: int
	return _cut
static func _ledger(w: CampaignWar, side: int) -> Dictionary:
	if not _cut_25378f_12:
		_cut_25378f_12 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_sight.gd:_ledger")
	var _cut: Dictionary
	return _cut
static func _sample(w: CampaignWar, side: int) -> void :
	if not _cut_25378f_13:
		_cut_25378f_13 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_sight.gd:_sample")
static func _pic(w: CampaignWar, side: int) -> CampaignMindPicture:
	if not _cut_25378f_14:
		_cut_25378f_14 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_sight.gd:_pic")
	var _cut: CampaignMindPicture
	return _cut
static func _has(d: Dictionary, id: int) -> bool:
	if not _cut_25378f_15:
		_cut_25378f_15 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_sight.gd:_has")
	var _cut: bool
	return _cut
