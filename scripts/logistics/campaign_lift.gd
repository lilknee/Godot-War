class_name CampaignLift
extends CampaignSystem


static var _cut_65a920_1: bool = false
static var _cut_65a920_2: bool = false
static var _cut_65a920_3: bool = false
static var _cut_65a920_4: bool = false
static var _cut_65a920_5: bool = false
static var _cut_65a920_6: bool = false
static var _cut_65a920_7: bool = false
static var _cut_65a920_8: bool = false
static var _cut_65a920_9: bool = false
static var _cut_65a920_10: bool = false
const MEN_MAX: = 12
const REACH: = 9000.0
const FETCH_R: = 150.0
const DROP_R: = 120.0
const EVERY: = 2.0
var state: = {}
var lost: = [0, 0]
var landed: = [0, 0]
func _init() -> void :
	if not _cut_65a920_1:
		_cut_65a920_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_lift.gd:_init")
func ready(_side: int) -> bool:
	if not _cut_65a920_2:
		_cut_65a920_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_lift.gd:ready")
	var _cut: bool
	return _cut
func order(_side: int, _kind: String, _args: Dictionary) -> Variant:
	if not _cut_65a920_3:
		_cut_65a920_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_lift.gd:order")
	var _cut: Variant
	return _cut
func step(_dt: float) -> void :
	if not _cut_65a920_4:
		_cut_65a920_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_lift.gd:step")
func wake(_c, _s: int) -> void :
	if not _cut_65a920_5:
		_cut_65a920_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_lift.gd:wake")
func live(_c, _delta: float) -> void :
	if not _cut_65a920_6:
		_cut_65a920_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_lift.gd:live")
func publish(_snap: Dictionary) -> void :
	if not _cut_65a920_7:
		_cut_65a920_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_lift.gd:publish")
func save() -> Dictionary:
	if not _cut_65a920_8:
		_cut_65a920_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_lift.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_65a920_9:
		_cut_65a920_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_lift.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_65a920_10:
		_cut_65a920_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_lift.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
