class_name CampaignLiveFobs
extends RefCounted


static var _cut_3bc424_1: bool = false
static var _cut_3bc424_2: bool = false
static var _cut_3bc424_3: bool = false
static var _cut_3bc424_4: bool = false
static var _cut_3bc424_5: bool = false
static var _cut_3bc424_6: bool = false
static var _cut_3bc424_7: bool = false
static var _cut_3bc424_8: bool = false
static var _cut_3bc424_9: bool = false
static var _cut_3bc424_10: bool = false
static var _cut_3bc424_11: bool = false
static var _cut_3bc424_12: bool = false
static var _cut_3bc424_13: bool = false
const BORDER: = preload("res://scripts/modes/campaign_border.gd")
const FRONT_HOLD: = preload("res://scripts/logistics/front_hold.gd")
const FRONT_POSTS: = preload("res://scripts/modes/front_posts.gd")
static func make_live(c, fob_id: int, side: int, l: Vector3, main: bool, link) -> Fob:
	if not _cut_3bc424_1:
		_cut_3bc424_1 = true
		print("[demo-cut] res://scripts/modes/campaign_live_fobs.gd:make_live")
	var _cut: Fob
	return _cut
static func raise(c) -> int:
	if not _cut_3bc424_2:
		_cut_3bc424_2 = true
		print("[demo-cut] res://scripts/modes/campaign_live_fobs.gd:raise")
	var _cut: int
	return _cut
static func sync(c) -> void :
	if not _cut_3bc424_3:
		_cut_3bc424_3 = true
		print("[demo-cut] res://scripts/modes/campaign_live_fobs.gd:sync")
static func _hand_taken(c) -> void :
	if not _cut_3bc424_4:
		_cut_3bc424_4 = true
		print("[demo-cut] res://scripts/modes/campaign_live_fobs.gd:_hand_taken")
static func _adopt_built(c) -> void :
	if not _cut_3bc424_5:
		_cut_3bc424_5 = true
		print("[demo-cut] res://scripts/modes/campaign_live_fobs.gd:_adopt_built")
static func stock_owed(c) -> Dictionary:
	if not _cut_3bc424_6:
		_cut_3bc424_6 = true
		print("[demo-cut] res://scripts/modes/campaign_live_fobs.gd:stock_owed")
	var _cut: Dictionary
	return _cut
static func bases_owed(c) -> Array:
	if not _cut_3bc424_7:
		_cut_3bc424_7 = true
		print("[demo-cut] res://scripts/modes/campaign_live_fobs.gd:bases_owed")
	var _cut: Array
	return _cut
static func note(c) -> void :
	if not _cut_3bc424_8:
		_cut_3bc424_8 = true
		print("[demo-cut] res://scripts/modes/campaign_live_fobs.gd:note")
static func _lose_destroyed(c) -> void :
	if not _cut_3bc424_9:
		_cut_3bc424_9 = true
		print("[demo-cut] res://scripts/modes/campaign_live_fobs.gd:_lose_destroyed")
static func taken(c) -> Dictionary:
	if not _cut_3bc424_10:
		_cut_3bc424_10 = true
		print("[demo-cut] res://scripts/modes/campaign_live_fobs.gd:taken")
	var _cut: Dictionary
	return _cut
static func fold(c) -> void :
	if not _cut_3bc424_11:
		_cut_3bc424_11 = true
		print("[demo-cut] res://scripts/modes/campaign_live_fobs.gd:fold")
static var one_base_on: bool = not UserArgs.args.has("--olddoublefob")
static var live_owe_on: bool = not UserArgs.args.has("--oldliveraise")
const LINK_R: = 60.0
static func _unlinked_base(sn, side: int, l: Vector3) -> Fob:
	if not _cut_3bc424_12:
		_cut_3bc424_12 = true
		print("[demo-cut] res://scripts/modes/campaign_live_fobs.gd:_unlinked_base")
	var _cut: Fob
	return _cut
static func _live_of(sn, id: int) -> Fob:
	if not _cut_3bc424_13:
		_cut_3bc424_13 = true
		print("[demo-cut] res://scripts/modes/campaign_live_fobs.gd:_live_of")
	var _cut: Fob
	return _cut
