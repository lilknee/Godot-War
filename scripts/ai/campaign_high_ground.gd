class_name CampaignHighGround
extends RefCounted


static var _cut_8793e8_1: bool = false
static var _cut_8793e8_2: bool = false
static var _cut_8793e8_3: bool = false
static var _cut_8793e8_4: bool = false
static var off: = UserArgs.args.has("--nohighground")
static var ruins_off: = UserArgs.args.has("--noruinhold")
const REACH: = 1100.0
const HELD_R: = 70.0
const SHOULDER_IN: = 20.0
const CLAIM_S: = 300.0
const MAX_HELD: = 6
const MAX_HULLS_HELD: = 2
const MAX_RUINS_HELD: = 2
static var _claims: = {}
static var sent: = 0
static func shoulders(ts: TerraceSet, pa: Dictionary) -> Array[Vector2]:
	if not _cut_8793e8_1:
		_cut_8793e8_1 = true
		print("[demo-cut] res://scripts/ai/campaign_high_ground.gd:shoulders")
	var _cut: Array[Vector2]
	return _cut
static func hold(ex, a: int, mine: Array) -> void :
	if not _cut_8793e8_2:
		_cut_8793e8_2 = true
		print("[demo-cut] res://scripts/ai/campaign_high_ground.gd:hold")
static func _ruins_held(ex, w, ts: TerraceSet, side: int, a: int, free: Array, claims: Dictionary) -> void :
	if not _cut_8793e8_3:
		_cut_8793e8_3 = true
		print("[demo-cut] res://scripts/ai/campaign_high_ground.gd:_ruins_held")
static func _hulls_up(ex, w, ts: TerraceSet, side: int, spots: Array, mine: Array, claims: Dictionary) -> void :
	if not _cut_8793e8_4:
		_cut_8793e8_4 = true
		print("[demo-cut] res://scripts/ai/campaign_high_ground.gd:_hulls_up")
