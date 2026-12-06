class_name CampaignDepots
extends CampaignSystem


static var _cut_ea8e73_1: bool = false
static var _cut_ea8e73_2: bool = false
static var _cut_ea8e73_3: bool = false
static var _cut_ea8e73_4: bool = false
static var _cut_ea8e73_5: bool = false
static var _cut_ea8e73_6: bool = false
static var _cut_ea8e73_7: bool = false
static var _cut_ea8e73_8: bool = false
static var _cut_ea8e73_9: bool = false
static var _cut_ea8e73_10: bool = false
static var _cut_ea8e73_11: bool = false
static var _cut_ea8e73_12: bool = false
static var _cut_ea8e73_13: bool = false
static var _cut_ea8e73_14: bool = false
static var _cut_ea8e73_15: bool = false
static var _cut_ea8e73_16: bool = false
static var _cut_ea8e73_17: bool = false
static var _cut_ea8e73_18: bool = false
static var _cut_ea8e73_19: bool = false
static var _cut_ea8e73_20: bool = false
static var _cut_ea8e73_21: bool = false
static var _cut_ea8e73_22: bool = false
static var _cut_ea8e73_23: bool = false
static var _cut_ea8e73_24: bool = false
static var _cut_ea8e73_25: bool = false
static var _cut_ea8e73_26: bool = false
static var _cut_ea8e73_27: bool = false
enum Kind{GRAIN, FUEL, AMMO}
const KIND_ID: = ["grain", "fuel", "ammo"]
const KIND_NAME: = ["GRAIN ELEVATOR", "FUEL DEPOT", "AMMO DUMP"]
static var old_kinds: = UserArgs.args.has("--olddepotkinds")
const STEP: = 4.0
const BESIDE: = 160.0
var depots: Array = []
var _t: = 0.0
var _pay_t: = 0.0
var hauled: = [0.0, 0.0]
var trickled: = [0.0, 0.0]
var hauls: = [0, 0]
var drawn: = [0.0, 0.0]
func _init() -> void :
	if not _cut_ea8e73_1:
		_cut_ea8e73_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:_init")
func setup(w: CampaignWar) -> void :
	if not _cut_ea8e73_2:
		_cut_ea8e73_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:setup")
const EDGE_IN: = 120.0
func _lay() -> void :
	if not _cut_ea8e73_3:
		_cut_ea8e73_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:_lay")
func _mirror(k: int) -> int:
	if not _cut_ea8e73_4:
		_cut_ea8e73_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:_mirror")
	var _cut: int
	return _cut
func _free(k: int) -> bool:
	if not _cut_ea8e73_5:
		_cut_ea8e73_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:_free")
	var _cut: bool
	return _cut
static func _apart_of(f: CampaignFront, k: int, used: Array[int], spread: int) -> bool:
	if not _cut_ea8e73_6:
		_cut_ea8e73_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:_apart_of")
	var _cut: bool
	return _cut
func _apart(k: int, used: Array[int], spread: int) -> bool:
	if not _cut_ea8e73_7:
		_cut_ea8e73_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:_apart")
	var _cut: bool
	return _cut
func step(dt: float) -> void :
	if not _cut_ea8e73_8:
		_cut_ea8e73_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:step")
func _hold(step_s: float) -> void :
	if not _cut_ea8e73_9:
		_cut_ea8e73_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:_hold")
func taken(d: Dictionary, was: int) -> void :
	if not _cut_ea8e73_10:
		_cut_ea8e73_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:taken")
func _haul(d: Dictionary, side: int) -> Dictionary:
	if not _cut_ea8e73_11:
		_cut_ea8e73_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:_haul")
	var _cut: Dictionary
	return _cut
func _fuel_war() -> bool:
	if not _cut_ea8e73_12:
		_cut_ea8e73_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:_fuel_war")
	var _cut: bool
	return _cut
func _pay(dt: float) -> void :
	if not _cut_ea8e73_13:
		_cut_ea8e73_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:_pay")
func _rearm(span: float) -> void :
	if not _cut_ea8e73_14:
		_cut_ea8e73_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:_rearm")
func destroy(d: Dictionary, by: int) -> void :
	if not _cut_ea8e73_15:
		_cut_ea8e73_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:destroy")
var blown: = [0, 0]
func near(p: Vector2, r: float) -> Dictionary:
	if not _cut_ea8e73_16:
		_cut_ea8e73_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:near")
	var _cut: Dictionary
	return _cut
func in_sector(k: int) -> Dictionary:
	if not _cut_ea8e73_17:
		_cut_ea8e73_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:in_sector")
	var _cut: Dictionary
	return _cut
func worth(d: Dictionary, side: int) -> float:
	if not _cut_ea8e73_18:
		_cut_ea8e73_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:worth")
	var _cut: float
	return _cut
static func prepare(c, s: int) -> void :
	if not _cut_ea8e73_19:
		_cut_ea8e73_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:prepare")
func wake(c, s: int) -> void :
	if not _cut_ea8e73_20:
		_cut_ea8e73_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:wake")
func live(c, _dt: float) -> void :
	if not _cut_ea8e73_21:
		_cut_ea8e73_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:live")
func fold(c, s: int) -> void :
	if not _cut_ea8e73_22:
		_cut_ea8e73_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:fold")
func publish(snap: Dictionary) -> void :
	if not _cut_ea8e73_23:
		_cut_ea8e73_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:publish")
func save() -> Dictionary:
	if not _cut_ea8e73_24:
		_cut_ea8e73_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:save")
	var _cut: Dictionary
	return _cut
func save_view(_c, _s: int) -> Dictionary:
	if not _cut_ea8e73_25:
		_cut_ea8e73_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:save_view")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_ea8e73_26:
		_cut_ea8e73_26 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_ea8e73_27:
		_cut_ea8e73_27 = true
		print("[demo-cut] res://scripts/logistics/campaign_depots.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
