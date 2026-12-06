class_name CampaignRaids
extends CampaignSystem


static var _cut_c7118b_1: bool = false
static var _cut_c7118b_2: bool = false
static var _cut_c7118b_3: bool = false
static var _cut_c7118b_4: bool = false
static var _cut_c7118b_5: bool = false
static var _cut_c7118b_6: bool = false
static var _cut_c7118b_7: bool = false
static var _cut_c7118b_8: bool = false
static var _cut_c7118b_9: bool = false
static var _cut_c7118b_10: bool = false
static var _cut_c7118b_11: bool = false
static var _cut_c7118b_12: bool = false
static var _cut_c7118b_13: bool = false
static var _cut_c7118b_14: bool = false
const AT_R: = 60.0
const WITH_R: = 150.0
const GUARD_R: = 220.0
const ODDS: = 1.1
const LIFE: = 3600.0
const COLUMN_R: = 400.0
const RETASK_R: = 90.0
var raids: = {}
var won: = [0, 0]
var beaten: = [0, 0]
var freed_n: = [0, 0]
func _init() -> void :
	if not _cut_c7118b_1:
		_cut_c7118b_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_raids.gd:_init")
func order(side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_c7118b_2:
		_cut_c7118b_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_raids.gd:order")
	var _cut: Variant
	return _cut
func held_at(side: int, fob: int) -> int:
	if not _cut_c7118b_3:
		_cut_c7118b_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_raids.gd:held_at")
	var _cut: int
	return _cut
func column_near(side: int, at: Vector2, out: Array = []) -> int:
	if not _cut_c7118b_4:
		_cut_c7118b_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_raids.gd:column_near")
	var _cut: int
	return _cut
func step(_dt: float) -> void :
	if not _cut_c7118b_5:
		_cut_c7118b_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_raids.gd:step")
func _where(r: Dictionary) -> String:
	if not _cut_c7118b_6:
		_cut_c7118b_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_raids.gd:_where")
	var _cut: String
	return _cut
func _at_pen(u: CampaignUnit, r: Dictionary) -> void :
	if not _cut_c7118b_7:
		_cut_c7118b_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_raids.gd:_at_pen")
func _after_column(u: CampaignUnit, r: Dictionary) -> void :
	if not _cut_c7118b_8:
		_cut_c7118b_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_raids.gd:_after_column")
func _strongest(side: int, at: Vector2) -> CampaignUnit:
	if not _cut_c7118b_9:
		_cut_c7118b_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_raids.gd:_strongest")
	var _cut: CampaignUnit
	return _cut
func _home(u: CampaignUnit) -> void :
	if not _cut_c7118b_10:
		_cut_c7118b_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_raids.gd:_home")
func publish(snap: Dictionary) -> void :
	if not _cut_c7118b_11:
		_cut_c7118b_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_raids.gd:publish")
func save() -> Dictionary:
	if not _cut_c7118b_12:
		_cut_c7118b_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_raids.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_c7118b_13:
		_cut_c7118b_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_raids.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_c7118b_14:
		_cut_c7118b_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_raids.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
