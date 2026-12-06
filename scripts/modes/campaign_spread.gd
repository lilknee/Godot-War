class_name CampaignSpread
extends RefCounted


static var _cut_1469fc_1: bool = false
static var _cut_1469fc_2: bool = false
static var _cut_1469fc_3: bool = false
static var on: bool = not UserArgs.args.has("--oldspread")
const ACROSS: = 24.0
const HULL_ACROSS: = 14.0
static var spread_n: = 0
static func slots(c, side: int, ids: Array, at: Vector2, road: = false) -> Dictionary:
	if not _cut_1469fc_1:
		_cut_1469fc_1 = true
		print("[demo-cut] res://scripts/modes/campaign_spread.gd:slots")
	var _cut: Dictionary
	return _cut
static func _key(c, u) -> String:
	if not _cut_1469fc_2:
		_cut_1469fc_2 = true
		print("[demo-cut] res://scripts/modes/campaign_spread.gd:_key")
	var _cut: String
	return _cut
static func hull_point(to: Vector3, from: Vector3, k: int, n: int) -> Vector3:
	if not _cut_1469fc_3:
		_cut_1469fc_3 = true
		print("[demo-cut] res://scripts/modes/campaign_spread.gd:hull_point")
	var _cut: Vector3
	return _cut
