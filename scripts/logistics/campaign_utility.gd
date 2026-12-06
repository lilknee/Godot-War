class_name CampaignUtility
extends CampaignSystem


static var _cut_9f551a_1: bool = false
static var _cut_9f551a_2: bool = false
static var _cut_9f551a_3: bool = false
static var _cut_9f551a_4: bool = false
static var _cut_9f551a_5: bool = false
static var _cut_9f551a_6: bool = false
static var _cut_9f551a_7: bool = false
static var _cut_9f551a_8: bool = false
static var _cut_9f551a_9: bool = false
static var _cut_9f551a_10: bool = false
const EVERY: = 20.0
const BACK: = 110.0
const MIN_MEN: = 6
const RESEND: = 60.0
const CAMPAIGN_REACH: = 240.0
var stations: = {}
var sent: = [0, 0]
var _t: = 0.0
func _init() -> void :
	if not _cut_9f551a_1:
		_cut_9f551a_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_utility.gd:_init")
static func starting_pair(w: CampaignWar) -> int:
	if not _cut_9f551a_2:
		_cut_9f551a_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_utility.gd:starting_pair")
	var _cut: int
	return _cut
func step(dt: float) -> void :
	if not _cut_9f551a_3:
		_cut_9f551a_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_utility.gd:step")
static func _lifting(rides, u: CampaignUnit) -> bool:
	if not _cut_9f551a_4:
		_cut_9f551a_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_utility.gd:_lifting")
	var _cut: bool
	return _cut
func _areas(side: int) -> Array:
	if not _cut_9f551a_5:
		_cut_9f551a_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_utility.gd:_areas")
	var _cut: Array
	return _cut
func wake(_c, _s: int) -> void :
	if not _cut_9f551a_6:
		_cut_9f551a_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_utility.gd:wake")
func publish(snap: Dictionary) -> void :
	if not _cut_9f551a_7:
		_cut_9f551a_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_utility.gd:publish")
func save() -> Dictionary:
	if not _cut_9f551a_8:
		_cut_9f551a_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_utility.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_9f551a_9:
		_cut_9f551a_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_utility.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_9f551a_10:
		_cut_9f551a_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_utility.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
