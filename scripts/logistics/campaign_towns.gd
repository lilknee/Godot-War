class_name CampaignTowns
extends CampaignSystem


static var _cut_290bd1_1: bool = false
static var _cut_290bd1_2: bool = false
static var _cut_290bd1_3: bool = false
static var _cut_290bd1_4: bool = false
static var _cut_290bd1_5: bool = false
static var _cut_290bd1_6: bool = false
static var _cut_290bd1_7: bool = false
static var _cut_290bd1_8: bool = false
static var _cut_290bd1_9: bool = false
static var _cut_290bd1_10: bool = false
static var _cut_290bd1_11: bool = false
static var _cut_290bd1_12: bool = false
static var _cut_290bd1_13: bool = false
static var _cut_290bd1_14: bool = false
static var _cut_290bd1_15: bool = false
static var _cut_290bd1_16: bool = false
static var _cut_290bd1_17: bool = false
static var _cut_290bd1_18: bool = false
static var _cut_290bd1_19: bool = false
static var _cut_290bd1_20: bool = false
static var _cut_290bd1_21: bool = false
static var _cut_290bd1_22: bool = false
static var _cut_290bd1_23: bool = false
static var _cut_290bd1_24: bool = false
static var _cut_290bd1_25: bool = false
const LETTERS: = ["A", "B", "C", "D", "E"]
const STEP: = 4.0
var points: Array = []
var _of: = {}
var _t: = 0.0
var _pay_t: = 0.0
var paid: = [0.0, 0.0]
var taken: = [0, 0]
var _live_map: Array = []
static var zone_quiet_on: bool = not UserArgs.args.has("--oldzonesaid")
static var _prepared_sector: = -1
static var _prepared: Array = []
func _init() -> void :
	if not _cut_290bd1_1:
		_cut_290bd1_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:_init")
func setup(w: CampaignWar) -> void :
	if not _cut_290bd1_2:
		_cut_290bd1_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:setup")
func step(dt: float) -> void :
	if not _cut_290bd1_3:
		_cut_290bd1_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:step")
func _hold(step_s: float) -> void :
	if not _cut_290bd1_4:
		_cut_290bd1_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:_hold")
func _hold_by_ground() -> void :
	if not _cut_290bd1_5:
		_cut_290bd1_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:_hold_by_ground")
func _town_turned(k: int, was: int, now: int) -> void :
	if not _cut_290bd1_6:
		_cut_290bd1_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:_town_turned")
static func holds(u: CampaignUnit) -> int:
	if not _cut_290bd1_7:
		_cut_290bd1_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:holds")
	var _cut: int
	return _cut
func _taken(p: Dictionary, was: int) -> void :
	if not _cut_290bd1_8:
		_cut_290bd1_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:_taken")
func _was_whole(k: int, side: int) -> bool:
	if not _cut_290bd1_9:
		_cut_290bd1_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:_was_whole")
	var _cut: bool
	return _cut
func holder_of(k: int) -> int:
	if not _cut_290bd1_10:
		_cut_290bd1_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:holder_of")
	var _cut: int
	return _cut
func unheld_share(k: int, side: int) -> float:
	if not _cut_290bd1_11:
		_cut_290bd1_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:unheld_share")
	var _cut: float
	return _cut
func held_by(side: int) -> int:
	if not _cut_290bd1_12:
		_cut_290bd1_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:held_by")
	var _cut: int
	return _cut
func _pay(dt: float) -> void :
	if not _cut_290bd1_13:
		_cut_290bd1_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:_pay")
static func prepare(c, s: int) -> void :
	if not _cut_290bd1_14:
		_cut_290bd1_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:prepare")
func wake(c, s: int) -> void :
	if not _cut_290bd1_15:
		_cut_290bd1_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:wake")
func live(c, _dt: float) -> void :
	if not _cut_290bd1_16:
		_cut_290bd1_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:live")
func fold(c, _s: int) -> void :
	if not _cut_290bd1_17:
		_cut_290bd1_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:fold")
func _mirror(c) -> void :
	if not _cut_290bd1_18:
		_cut_290bd1_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:_mirror")
func _wake_flags(c, s: int, cp) -> void :
	if not _cut_290bd1_19:
		_cut_290bd1_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:_wake_flags")
const MOUNTED_EVERY: = 90.0
var _mounted_t: = {}
func _mounted(p: Dictionary, bp) -> void :
	if not _cut_290bd1_20:
		_cut_290bd1_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:_mounted")
static func _posts(c):
	if not _cut_290bd1_21:
		_cut_290bd1_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:_posts")
func publish(snap: Dictionary) -> void :
	if not _cut_290bd1_22:
		_cut_290bd1_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:publish")
func save() -> Dictionary:
	if not _cut_290bd1_23:
		_cut_290bd1_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_290bd1_24:
		_cut_290bd1_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_290bd1_25:
		_cut_290bd1_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_towns.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
