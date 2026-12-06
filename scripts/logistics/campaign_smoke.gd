class_name CampaignSmoke
extends CampaignSystem


static var _cut_cdc00f_1: bool = false
static var _cut_cdc00f_2: bool = false
static var _cut_cdc00f_3: bool = false
static var _cut_cdc00f_4: bool = false
static var _cut_cdc00f_5: bool = false
static var _cut_cdc00f_6: bool = false
static var _cut_cdc00f_7: bool = false
static var _cut_cdc00f_8: bool = false
static var _cut_cdc00f_9: bool = false
const SCREEN_R: = 240.0
const SCREEN_SECONDS: = 150.0
const THROUGH: = 0.45
const AMMO_COST: = 0.08
const SMOKE_GAP: = 300.0
const SMOKE_KEEP: = 0.5
const DRIFT: = 0.6
var screens: Array = []
var _laid: = {}
func _init() -> void :
	if not _cut_cdc00f_1:
		_cut_cdc00f_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_smoke.gd:_init")
func order(side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_cdc00f_2:
		_cut_cdc00f_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_smoke.gd:order")
	var _cut: Variant
	return _cut
func _tube_for(side: int, at: Vector2) -> CampaignUnit:
	if not _cut_cdc00f_3:
		_cut_cdc00f_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_smoke.gd:_tube_for")
	var _cut: CampaignUnit
	return _cut
func step(dt: float) -> void :
	if not _cut_cdc00f_4:
		_cut_cdc00f_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_smoke.gd:step")
func through(a: Vector2, b: Vector2) -> float:
	if not _cut_cdc00f_5:
		_cut_cdc00f_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_smoke.gd:through")
	var _cut: float
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_cdc00f_6:
		_cut_cdc00f_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_smoke.gd:publish")
func save() -> Dictionary:
	if not _cut_cdc00f_7:
		_cut_cdc00f_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_smoke.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_cdc00f_8:
		_cut_cdc00f_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_smoke.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_cdc00f_9:
		_cut_cdc00f_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_smoke.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
