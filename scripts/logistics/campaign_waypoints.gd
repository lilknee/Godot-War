class_name CampaignWaypoints
extends CampaignSystem


static var _cut_37ff09_1: bool = false
static var _cut_37ff09_2: bool = false
static var _cut_37ff09_3: bool = false
static var _cut_37ff09_4: bool = false
static var _cut_37ff09_5: bool = false
static var _cut_37ff09_6: bool = false
static var _cut_37ff09_7: bool = false
static var _cut_37ff09_8: bool = false
static var _cut_37ff09_9: bool = false
static var _cut_37ff09_10: bool = false
static var on: bool = not UserArgs.args.has("--nomapwaypoints")
const MAX: = 8
var queued: = {}
var popped: = 0
func _init() -> void :
	if not _cut_37ff09_1:
		_cut_37ff09_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_waypoints.gd:_init")
func order(side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_37ff09_2:
		_cut_37ff09_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_waypoints.gd:order")
	var _cut: Variant
	return _cut
func clear(ids: Array) -> void :
	if not _cut_37ff09_3:
		_cut_37ff09_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_waypoints.gd:clear")
func step(_dt: float) -> void :
	if not _cut_37ff09_4:
		_cut_37ff09_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_waypoints.gd:step")
func live(c, _dt: float) -> void :
	if not _cut_37ff09_5:
		_cut_37ff09_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_waypoints.gd:live")
func _next(u: CampaignUnit) -> bool:
	if not _cut_37ff09_6:
		_cut_37ff09_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_waypoints.gd:_next")
	var _cut: bool
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_37ff09_7:
		_cut_37ff09_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_waypoints.gd:publish")
func save() -> Dictionary:
	if not _cut_37ff09_8:
		_cut_37ff09_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_waypoints.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_37ff09_9:
		_cut_37ff09_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_waypoints.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_37ff09_10:
		_cut_37ff09_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_waypoints.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
