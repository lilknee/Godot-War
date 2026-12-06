class_name CampaignPowLive
extends RefCounted


static var _cut_6b1cf5_1: bool = false
static var _cut_6b1cf5_2: bool = false
static var _cut_6b1cf5_3: bool = false
static var _cut_6b1cf5_4: bool = false
static var _cut_6b1cf5_5: bool = false
static var _cut_6b1cf5_6: bool = false
static var _cut_6b1cf5_7: bool = false
static var _cut_6b1cf5_8: bool = false
static var _cut_6b1cf5_9: bool = false
static var _cut_6b1cf5_10: bool = false
const PER_FRAME: = 2
const MOST: = 30
static var enabled: = not UserArgs.args.has("--nolivepows")
static func wake(c, sy: CampaignPrisoners, s: int) -> void :
	if not _cut_6b1cf5_1:
		_cut_6b1cf5_1 = true
		print("[demo-cut] res://scripts/modes/campaign_pow_live.gd:wake")
static func live(c, sy: CampaignPrisoners) -> void :
	if not _cut_6b1cf5_2:
		_cut_6b1cf5_2 = true
		print("[demo-cut] res://scripts/modes/campaign_pow_live.gd:live")
static func entry(w: CampaignWar, side: int, pid: int) -> Dictionary:
	if not _cut_6b1cf5_3:
		_cut_6b1cf5_3 = true
		print("[demo-cut] res://scripts/modes/campaign_pow_live.gd:entry")
	var _cut: Dictionary
	return _cut
static func _put_down(c, sy: CampaignPrisoners, side: int, e: Dictionary) -> void :
	if not _cut_6b1cf5_4:
		_cut_6b1cf5_4 = true
		print("[demo-cut] res://scripts/modes/campaign_pow_live.gd:_put_down")
static func _left(w: CampaignWar, by: int, e: Dictionary) -> float:
	if not _cut_6b1cf5_5:
		_cut_6b1cf5_5 = true
		print("[demo-cut] res://scripts/modes/campaign_pow_live.gd:_left")
	var _cut: float
	return _cut
static func _record_of(c, side: int, man: Dictionary) -> Array:
	if not _cut_6b1cf5_6:
		_cut_6b1cf5_6 = true
		print("[demo-cut] res://scripts/modes/campaign_pow_live.gd:_record_of")
	var _cut: Array
	return _cut
const FRIEND_R: = 25.0
const ENEMY_R: = 35.0
static func taken_lying(c, b, u: CampaignUnit, man: Dictionary) -> bool:
	if not _cut_6b1cf5_7:
		_cut_6b1cf5_7 = true
		print("[demo-cut] res://scripts/modes/campaign_pow_live.gd:taken_lying")
	var _cut: bool
	return _cut
static func name_book(c) -> void :
	if not _cut_6b1cf5_8:
		_cut_6b1cf5_8 = true
		print("[demo-cut] res://scripts/modes/campaign_pow_live.gd:name_book")
static func live_fob(c, fob: int) -> Node:
	if not _cut_6b1cf5_9:
		_cut_6b1cf5_9 = true
		print("[demo-cut] res://scripts/modes/campaign_pow_live.gd:live_fob")
	var _cut: Node
	return _cut
static func fold(c, sy: CampaignPrisoners) -> void :
	if not _cut_6b1cf5_10:
		_cut_6b1cf5_10 = true
		print("[demo-cut] res://scripts/modes/campaign_pow_live.gd:fold")
