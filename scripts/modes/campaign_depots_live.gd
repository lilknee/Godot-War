class_name CampaignDepotsLive
extends RefCounted


static var _cut_be9ebc_1: bool = false
static var _cut_be9ebc_2: bool = false
static var _cut_be9ebc_3: bool = false
static var _cut_be9ebc_4: bool = false
static var _cut_be9ebc_5: bool = false
static var _cut_be9ebc_6: bool = false
static var _cut_be9ebc_7: bool = false
static var _cut_be9ebc_8: bool = false
static var _cut_be9ebc_9: bool = false
const LETTER: = "D"
const CRATE_STOCK: = 0.25
const CRATES_MOST: = 16
const RING: = Vector2(6.0, 11.0)
static var _sector: = -1
static var _post_i: = -1
static var _depot_id: = -1
static var _mapped: = false
static var _crates: Array = []
static var _charges_out: = 0
static var _stock_out: = 0.0
static func prepare(c, s: int) -> void :
	if not _cut_be9ebc_1:
		_cut_be9ebc_1 = true
		print("[demo-cut] res://scripts/modes/campaign_depots_live.gd:prepare")
static func _depot(sys) -> Dictionary:
	if not _cut_be9ebc_2:
		_cut_be9ebc_2 = true
		print("[demo-cut] res://scripts/modes/campaign_depots_live.gd:_depot")
	var _cut: Dictionary
	return _cut
static func _post(c):
	if not _cut_be9ebc_3:
		_cut_be9ebc_3 = true
		print("[demo-cut] res://scripts/modes/campaign_depots_live.gd:_post")
static func wake(sys, c, s: int) -> void :
	if not _cut_be9ebc_4:
		_cut_be9ebc_4 = true
		print("[demo-cut] res://scripts/modes/campaign_depots_live.gd:wake")
static func mirror(sys, c) -> void :
	if not _cut_be9ebc_5:
		_cut_be9ebc_5 = true
		print("[demo-cut] res://scripts/modes/campaign_depots_live.gd:mirror")
static func fold(sys, c, _s: int) -> void :
	if not _cut_be9ebc_6:
		_cut_be9ebc_6 = true
		print("[demo-cut] res://scripts/modes/campaign_depots_live.gd:fold")
static func live_stock() -> float:
	if not _cut_be9ebc_7:
		_cut_be9ebc_7 = true
		print("[demo-cut] res://scripts/modes/campaign_depots_live.gd:live_stock")
	var _cut: float
	return _cut
static func _put_crates(c, d: Dictionary, at: Vector3) -> void :
	if not _cut_be9ebc_8:
		_cut_be9ebc_8 = true
		print("[demo-cut] res://scripts/modes/campaign_depots_live.gd:_put_crates")
static func _clear(c) -> void :
	if not _cut_be9ebc_9:
		_cut_be9ebc_9 = true
		print("[demo-cut] res://scripts/modes/campaign_depots_live.gd:_clear")
