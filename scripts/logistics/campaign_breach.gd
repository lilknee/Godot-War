class_name CampaignBreach
extends CampaignSystem


static var _cut_c7a221_1: bool = false
static var _cut_c7a221_2: bool = false
static var _cut_c7a221_3: bool = false
static var _cut_c7a221_4: bool = false
static var _cut_c7a221_5: bool = false
static var _cut_c7a221_6: bool = false
static var _cut_c7a221_7: bool = false
static var _cut_c7a221_8: bool = false
static var _cut_c7a221_9: bool = false
static var _cut_c7a221_10: bool = false
static var _cut_c7a221_11: bool = false
static var _cut_c7a221_12: bool = false
static var _cut_c7a221_13: bool = false
static var _cut_c7a221_14: bool = false
const WORK_NEAR: = 220.0
const LANE_R: = 18.0
const SAME: = 70.0
const CUT_SECONDS: = 120.0
const DITCH_SECONDS: = 300.0
const DITCH_GAP: = 7.0
var lanes: Array = []
const EVERY: = 4.0
var _acc: = 0.0
var _at_ditch: = {}
func _init() -> void :
	if not _cut_c7a221_1:
		_cut_c7a221_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_breach.gd:_init")
func step(dt: float) -> void :
	if not _cut_c7a221_2:
		_cut_c7a221_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_breach.gd:step")
func _work_ditch(u: CampaignUnit, x: Vector2, dt: float) -> void :
	if not _cut_c7a221_3:
		_cut_c7a221_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_breach.gd:_work_ditch")
func ditch_open(side: int, p: Vector2) -> float:
	if not _cut_c7a221_4:
		_cut_c7a221_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_breach.gd:ditch_open")
	var _cut: float
	return _cut
func _engineers_near(u: CampaignUnit) -> bool:
	if not _cut_c7a221_5:
		_cut_c7a221_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_breach.gd:_engineers_near")
	var _cut: bool
	return _cut
func _lane_at(side: int, p: Vector2, kind: = "") -> Dictionary:
	if not _cut_c7a221_6:
		_cut_c7a221_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_breach.gd:_lane_at")
	var _cut: Dictionary
	return _cut
func cleared_near(side: int, p: Vector2) -> float:
	if not _cut_c7a221_7:
		_cut_c7a221_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_breach.gd:cleared_near")
	var _cut: float
	return _cut
func _cut_record(lane: Dictionary) -> void :
	if not _cut_c7a221_8:
		_cut_c7a221_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_breach.gd:_cut_record")
static func _crosses(line: PackedVector2Array, c: Vector2, r2: float) -> bool:
	if not _cut_c7a221_9:
		_cut_c7a221_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_breach.gd:_crosses")
	var _cut: bool
	return _cut
static func _outside(line: PackedVector2Array, arc: PackedFloat32Array, c: Vector2, 
		r2: float) -> PackedVector2Array:
	if not _cut_c7a221_10:
		_cut_c7a221_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_breach.gd:_outside")
	var _cut: PackedVector2Array
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_c7a221_11:
		_cut_c7a221_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_breach.gd:publish")
func save() -> Dictionary:
	if not _cut_c7a221_12:
		_cut_c7a221_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_breach.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_c7a221_13:
		_cut_c7a221_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_breach.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_c7a221_14:
		_cut_c7a221_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_breach.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
