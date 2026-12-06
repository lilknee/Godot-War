class_name CampaignAsLeft
extends RefCounted


static var _cut_36f5b3_1: bool = false
static var _cut_36f5b3_2: bool = false
static var _cut_36f5b3_3: bool = false
static var _cut_36f5b3_4: bool = false
static var _cut_36f5b3_5: bool = false
static var _cut_36f5b3_6: bool = false
static var _cut_36f5b3_7: bool = false
static var _cut_36f5b3_8: bool = false
static var _cut_36f5b3_9: bool = false
static var _cut_36f5b3_10: bool = false
static var _cut_36f5b3_11: bool = false
static var _cut_36f5b3_12: bool = false
static var _cut_36f5b3_13: bool = false
static var _cut_36f5b3_14: bool = false
static var _cut_36f5b3_15: bool = false
static var on: bool = not UserArgs.args.has("--noasleft")
const DRIFT: = 2.0
const MAN_N: = 8
const HULL_N: = 7
static var restored: = 0
static var men_placed: = 0
static var why_not: = {}
const WHY_KEPT: = 64
static var unstuck: = 0
const HULL_GROUND: = preload("res://scripts/vehicles/hull_ground.gd")
static func capture(c, u: CampaignUnit, s: int, bodies: Array, hulls: Array, sq) -> void :
	if not _cut_36f5b3_1:
		_cut_36f5b3_1 = true
		print("[demo-cut] res://scripts/modes/campaign_as_left.gd:capture")
static func capture_live(c, s: int) -> void :
	if not _cut_36f5b3_2:
		_cut_36f5b3_2 = true
		print("[demo-cut] res://scripts/modes/campaign_as_left.gd:capture_live")
static func note_hull(u: CampaignUnit, h: Dictionary, v) -> void :
	if not _cut_36f5b3_3:
		_cut_36f5b3_3 = true
		print("[demo-cut] res://scripts/modes/campaign_as_left.gd:note_hull")
static func read_hulls(u: CampaignUnit, vs: Array) -> void :
	if not _cut_36f5b3_4:
		_cut_36f5b3_4 = true
		print("[demo-cut] res://scripts/modes/campaign_as_left.gd:read_hulls")
static func hull_load(v) -> Array:
	if not _cut_36f5b3_5:
		_cut_36f5b3_5 = true
		print("[demo-cut] res://scripts/modes/campaign_as_left.gd:hull_load")
	var _cut: Array
	return _cut
static func set_hull_load(v, load: Array) -> void :
	if not _cut_36f5b3_6:
		_cut_36f5b3_6 = true
		print("[demo-cut] res://scripts/modes/campaign_as_left.gd:set_hull_load")
static func hull_ammo_frac(v) -> float:
	if not _cut_36f5b3_7:
		_cut_36f5b3_7 = true
		print("[demo-cut] res://scripts/modes/campaign_as_left.gd:hull_ammo_frac")
	var _cut: float
	return _cut
static func set_hull_ammo(v, frac: float) -> void :
	if not _cut_36f5b3_8:
		_cut_36f5b3_8 = true
		print("[demo-cut] res://scripts/modes/campaign_as_left.gd:set_hull_ammo")
static func fits(c, u: CampaignUnit, s: int) -> bool:
	if not _cut_36f5b3_9:
		_cut_36f5b3_9 = true
		print("[demo-cut] res://scripts/modes/campaign_as_left.gd:fits")
	var _cut: bool
	return _cut
static func hull_spot(h: Dictionary) -> Vector3:
	if not _cut_36f5b3_10:
		_cut_36f5b3_10 = true
		print("[demo-cut] res://scripts/modes/campaign_as_left.gd:hull_spot")
	var _cut: Vector3
	return _cut
static func restore(c, u: CampaignUnit, s: int, sq, vs: Array) -> int:
	if not _cut_36f5b3_11:
		_cut_36f5b3_11 = true
		print("[demo-cut] res://scripts/modes/campaign_as_left.gd:restore")
	var _cut: int
	return _cut
static func _open(m, p: Vector3) -> bool:
	if not _cut_36f5b3_12:
		_cut_36f5b3_12 = true
		print("[demo-cut] res://scripts/modes/campaign_as_left.gd:_open")
	var _cut: bool
	return _cut
static func apply_hull(v, h: Dictionary, u: CampaignUnit) -> void :
	if not _cut_36f5b3_13:
		_cut_36f5b3_13 = true
		print("[demo-cut] res://scripts/modes/campaign_as_left.gd:apply_hull")
static func airborne(c, u: CampaignUnit, v, at: Vector3, alt: float) -> void :
	if not _cut_36f5b3_14:
		_cut_36f5b3_14 = true
		print("[demo-cut] res://scripts/modes/campaign_as_left.gd:airborne")
static func _why(u: CampaignUnit, words: String) -> void :
	if not _cut_36f5b3_15:
		_cut_36f5b3_15 = true
		print("[demo-cut] res://scripts/modes/campaign_as_left.gd:_why")
