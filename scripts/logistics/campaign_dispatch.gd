class_name CampaignDispatch
extends CampaignSystem


static var _cut_c0eda6_1: bool = false
static var _cut_c0eda6_2: bool = false
static var _cut_c0eda6_3: bool = false
static var _cut_c0eda6_4: bool = false
static var _cut_c0eda6_5: bool = false
static var _cut_c0eda6_6: bool = false
static var _cut_c0eda6_7: bool = false
static var _cut_c0eda6_8: bool = false
static var _cut_c0eda6_9: bool = false
static var _cut_c0eda6_10: bool = false
static var _cut_c0eda6_11: bool = false
var _seen_n: = 0
var sent: = [0, 0]
var _areas: Array = []
var _areas_t: = 0.0
const AREAS_EVERY: = 15.0
func _init() -> void :
	if not _cut_c0eda6_1:
		_cut_c0eda6_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_dispatch.gd:_init")
func step(dt: float) -> void :
	if not _cut_c0eda6_2:
		_cut_c0eda6_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_dispatch.gd:step")
func waiting(side: int) -> Array[CampaignUnit]:
	if not _cut_c0eda6_3:
		_cut_c0eda6_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_dispatch.gd:waiting")
	var _cut: Array[CampaignUnit]
	return _cut
func point_for(side: int, a: int, depth: float) -> Vector2:
	if not _cut_c0eda6_4:
		_cut_c0eda6_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_dispatch.gd:point_for")
	var _cut: Vector2
	return _cut
func order(side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_c0eda6_5:
		_cut_c0eda6_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_dispatch.gd:order")
	var _cut: Variant
	return _cut
func _carrier_for(u: CampaignUnit) -> CampaignUnit:
	if not _cut_c0eda6_6:
		_cut_c0eda6_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_dispatch.gd:_carrier_for")
	var _cut: CampaignUnit
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_c0eda6_7:
		_cut_c0eda6_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_dispatch.gd:publish")
func _area_rows() -> Array:
	if not _cut_c0eda6_8:
		_cut_c0eda6_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_dispatch.gd:_area_rows")
	var _cut: Array
	return _cut
func save() -> Dictionary:
	if not _cut_c0eda6_9:
		_cut_c0eda6_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_dispatch.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_c0eda6_10:
		_cut_c0eda6_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_dispatch.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_c0eda6_11:
		_cut_c0eda6_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_dispatch.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
