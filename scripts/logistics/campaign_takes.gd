class_name CampaignTakes
extends CampaignSystem


static var _cut_b7fd5e_1: bool = false
static var _cut_b7fd5e_2: bool = false
static var _cut_b7fd5e_3: bool = false
static var _cut_b7fd5e_4: bool = false
static var _cut_b7fd5e_5: bool = false
static var _cut_b7fd5e_6: bool = false
static var _cut_b7fd5e_7: bool = false
static var _cut_b7fd5e_8: bool = false
static var _cut_b7fd5e_9: bool = false
static var _cut_b7fd5e_10: bool = false
static var _cut_b7fd5e_11: bool = false
static var _cut_b7fd5e_12: bool = false
static var _cut_b7fd5e_13: bool = false
const OVERRUN_BASE: = 0.12
const OVERRUN_NERVE: = 0.3
const OVERRUN_DRY: = 0.15
const OVERRUN_DUG: = 0.1
const OVERRUN_MOST: = 0.55
const BEATEN_BASE: = 0.04
const BEATEN_NERVE: = 0.12
const LEFT_R: = 120.0
const LEFT_CLOSE_R: = 60.0
const LEFT_BROKEN: = 0.45
const LEFT_CLOSE: = 0.12
const LEFT_NEAR: = 0.04
const FLUSH: = 240.0
const WILL_PER_MAN: = 0.0012
const WILL_MOST: = 0.008
var tally: = {}
const OVER_AGAIN: = 240.0
var _over_t: = {}
var overrun_n: = [0, 0]
var beaten_n: = [0, 0]
var left_n: = [0, 0]
func _init() -> void :
	if not _cut_b7fd5e_1:
		_cut_b7fd5e_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_takes.gd:_init")
func fresh(d: CampaignUnit) -> bool:
	if not _cut_b7fd5e_2:
		_cut_b7fd5e_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_takes.gd:fresh")
	var _cut: bool
	return _cut
func overrun(d: CampaignUnit, a: CampaignUnit) -> int:
	if not _cut_b7fd5e_3:
		_cut_b7fd5e_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_takes.gd:overrun")
	var _cut: int
	return _cut
func beaten_off(a: CampaignUnit, d: CampaignUnit) -> int:
	if not _cut_b7fd5e_4:
		_cut_b7fd5e_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_takes.gd:beaten_off")
	var _cut: int
	return _cut
func left_behind(u: CampaignUnit, man: Dictionary) -> bool:
	if not _cut_b7fd5e_5:
		_cut_b7fd5e_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_takes.gd:left_behind")
	var _cut: bool
	return _cut
func _take(from: CampaignUnit, by: CampaignUnit, n: int, how: String, counter: Array) -> int:
	if not _cut_b7fd5e_6:
		_cut_b7fd5e_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_takes.gd:_take")
	var _cut: int
	return _cut
func _round(x: float) -> int:
	if not _cut_b7fd5e_7:
		_cut_b7fd5e_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_takes.gd:_round")
	var _cut: int
	return _cut
func _count(from: CampaignUnit, by: CampaignUnit, n: int) -> void :
	if not _cut_b7fd5e_8:
		_cut_b7fd5e_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_takes.gd:_count")
static func _who(d: Dictionary) -> String:
	if not _cut_b7fd5e_9:
		_cut_b7fd5e_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_takes.gd:_who")
	var _cut: String
	return _cut
func step(_dt: float) -> void :
	if not _cut_b7fd5e_10:
		_cut_b7fd5e_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_takes.gd:step")
func save() -> Dictionary:
	if not _cut_b7fd5e_11:
		_cut_b7fd5e_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_takes.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_b7fd5e_12:
		_cut_b7fd5e_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_takes.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_b7fd5e_13:
		_cut_b7fd5e_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_takes.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
