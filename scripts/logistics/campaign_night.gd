class_name CampaignNight
extends CampaignSystem


static var _cut_4a0c49_1: bool = false
static var _cut_4a0c49_2: bool = false
static var _cut_4a0c49_3: bool = false
static var _cut_4a0c49_4: bool = false
static var _cut_4a0c49_5: bool = false
static var _cut_4a0c49_6: bool = false
static var _cut_4a0c49_7: bool = false
static var _cut_4a0c49_8: bool = false
static var _cut_4a0c49_9: bool = false
static var _cut_4a0c49_10: bool = false
static var _cut_4a0c49_11: bool = false
static var _cut_4a0c49_12: bool = false
static var _cut_4a0c49_13: bool = false
static var _cut_4a0c49_14: bool = false
static var _cut_4a0c49_15: bool = false
static var _cut_4a0c49_16: bool = false
static var _cut_4a0c49_17: bool = false
static var _cut_4a0c49_18: bool = false
static var _cut_4a0c49_19: bool = false
static var _cut_4a0c49_20: bool = false
static var _cut_4a0c49_21: bool = false
static var _cut_4a0c49_22: bool = false
static var _cut_4a0c49_23: bool = false
static var _cut_4a0c49_24: bool = false
static var _cut_4a0c49_25: bool = false
static var _cut_4a0c49_26: bool = false
const THERMAL_CUT: = 0.15
const NIGHT_FIRE: = 0.55
const NIGHT_GOOD: = 0.85
const NIGHT_BLIND: = 1.25
const PAPER_BURN: = 55.0
const PAPER_R: = 330.0
const ROUNDS: = 1
const KEEP: = 0.45
const GAP: = 40.0
const KEEP_R: = 380.0
const DEFEND_R: = 320.0
const LIVE_MAX: = 3
static var on: = false
static var night: = 1.0
static var dark: = 0.0
var flares: Array = []
var _fired: = {}
var keeping: Array = [[], []]
var fired: = [0, 0]
var live_flares: = 0
var _live_hour: = -99.0
func _init() -> void :
	if not _cut_4a0c49_1:
		_cut_4a0c49_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:_init")
static func reset_statics() -> void :
	if not _cut_4a0c49_2:
		_cut_4a0c49_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:reset_statics")
func setup(w: CampaignWar) -> void :
	if not _cut_4a0c49_3:
		_cut_4a0c49_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:setup")
func _read_hour() -> void :
	if not _cut_4a0c49_4:
		_cut_4a0c49_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:_read_hour")
static func is_thermal(u: CampaignUnit) -> bool:
	if not _cut_4a0c49_5:
		_cut_4a0c49_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:is_thermal")
	var _cut: bool
	return _cut
static func thermal_back(u: CampaignUnit) -> float:
	if not _cut_4a0c49_6:
		_cut_4a0c49_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:thermal_back")
	var _cut: float
	return _cut
func fire_k(a: CampaignUnit, b: CampaignUnit) -> float:
	if not _cut_4a0c49_7:
		_cut_4a0c49_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:fire_k")
	var _cut: float
	return _cut
func lit(p: Vector2) -> bool:
	if not _cut_4a0c49_8:
		_cut_4a0c49_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:lit")
	var _cut: bool
	return _cut
static func attack_odds_k(w: CampaignWar, side: int, force: Array, at: = Vector2.INF) -> float:
	if not _cut_4a0c49_9:
		_cut_4a0c49_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:attack_odds_k")
	var _cut: float
	return _cut
static func light_op(w: CampaignWar, side: int, op: Dictionary) -> void :
	if not _cut_4a0c49_10:
		_cut_4a0c49_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:light_op")
func order(side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_4a0c49_11:
		_cut_4a0c49_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:order")
	var _cut: Variant
	return _cut
func _keep(side: int, at: Vector2) -> void :
	if not _cut_4a0c49_12:
		_cut_4a0c49_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:_keep")
func _fire(side: int, at: Vector2, own: = false) -> String:
	if not _cut_4a0c49_13:
		_cut_4a0c49_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:_fire")
	var _cut: String
	return _cut
func _tube_for(side: int, at: Vector2, own: = false) -> CampaignUnit:
	if not _cut_4a0c49_14:
		_cut_4a0c49_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:_tube_for")
	var _cut: CampaignUnit
	return _cut
func step(dt: float) -> void :
	if not _cut_4a0c49_15:
		_cut_4a0c49_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:step")
var _look_t: = 0.0
func _keep_lit() -> void :
	if not _cut_4a0c49_16:
		_cut_4a0c49_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:_keep_lit")
func _attacking_near(side: int, at: Vector2) -> bool:
	if not _cut_4a0c49_17:
		_cut_4a0c49_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:_attacking_near")
	var _cut: bool
	return _cut
func _ours_near(side: int, p: Vector2) -> bool:
	if not _cut_4a0c49_18:
		_cut_4a0c49_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:_ours_near")
	var _cut: bool
	return _cut
func detect_lit() -> void :
	if not _cut_4a0c49_19:
		_cut_4a0c49_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:detect_lit")
func _seen(side: int, e: CampaignUnit) -> void :
	if not _cut_4a0c49_20:
		_cut_4a0c49_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:_seen")
func wake(c, _s: int) -> void :
	if not _cut_4a0c49_21:
		_cut_4a0c49_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:wake")
func live(c, _dt: float) -> void :
	if not _cut_4a0c49_22:
		_cut_4a0c49_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:live")
func publish(snap: Dictionary) -> void :
	if not _cut_4a0c49_23:
		_cut_4a0c49_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:publish")
func save() -> Dictionary:
	if not _cut_4a0c49_24:
		_cut_4a0c49_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_4a0c49_25:
		_cut_4a0c49_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_4a0c49_26:
		_cut_4a0c49_26 = true
		print("[demo-cut] res://scripts/logistics/campaign_night.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
