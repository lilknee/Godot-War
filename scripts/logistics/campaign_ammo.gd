class_name CampaignAmmo
extends CampaignSystem


static var _cut_c69da1_1: bool = false
static var _cut_c69da1_2: bool = false
static var _cut_c69da1_3: bool = false
static var _cut_c69da1_4: bool = false
static var _cut_c69da1_5: bool = false
static var _cut_c69da1_6: bool = false
static var _cut_c69da1_7: bool = false
static var _cut_c69da1_8: bool = false
static var _cut_c69da1_9: bool = false
static var _cut_c69da1_10: bool = false
static var _cut_c69da1_11: bool = false
static var _cut_c69da1_12: bool = false
static var _cut_c69da1_13: bool = false
static var _cut_c69da1_14: bool = false
static var _cut_c69da1_15: bool = false
static var _cut_c69da1_16: bool = false
static var _cut_c69da1_17: bool = false
static var _cut_c69da1_18: bool = false
static var _cut_c69da1_19: bool = false
static var _cut_c69da1_20: bool = false
static var _cut_c69da1_21: bool = false
static var _cut_c69da1_22: bool = false
static var _cut_c69da1_23: bool = false
static var _cut_c69da1_24: bool = false
static var _cut_c69da1_25: bool = false
static var _cut_c69da1_26: bool = false
static var _cut_c69da1_27: bool = false
static var _cut_c69da1_28: bool = false
const CARGO: = 0.5
const LOW: = 0.05
const ISSUE_R: = 220.0
const REFILL_COST: = 0.12
const LOAD_TIME: = 90.0
const FOB_KEEP: = 0.15
const FUEL_LEAST: = 1000.0
const NEED_AMMO: = 0.7
const NEED_FAR: = 260.0
const PLACE_EVERY: = 90.0
const PLACE_MOVE: = 400.0
const PLACE_BACK: = 150.0
const WARD_BACK: = 70.0
const WARD_SLACK: = 120.0
const REFILL_GUNS: = 0.25
enum St{STAND, TO_BASE, LOAD, BACK}
const ST_NAME: = ["stand", "to_base", "load", "back"]
var trucks: = {}
var _place_t: = [0.0, PLACE_EVERY * 0.5]
var _live_t: = 0.0
var loads: = 0
var filled: = 0.0
var walked_off: = 0
func _init() -> void :
	if not _cut_c69da1_1:
		_cut_c69da1_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:_init")
func _entry(u: CampaignUnit) -> Dictionary:
	if not _cut_c69da1_2:
		_cut_c69da1_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:_entry")
	var _cut: Dictionary
	return _cut
func order(side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_c69da1_3:
		_cut_c69da1_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:order")
	var _cut: Variant
	return _cut
func put_on(u: CampaignUnit, o: CampaignUnit, player: bool) -> void :
	if not _cut_c69da1_4:
		_cut_c69da1_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:put_on")
func _go_to_ward(u: CampaignUnit, e: Dictionary, o: CampaignUnit) -> void :
	if not _cut_c69da1_5:
		_cut_c69da1_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:_go_to_ward")
func ward_spot(o: CampaignUnit) -> Vector2:
	if not _cut_c69da1_6:
		_cut_c69da1_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:ward_spot")
	var _cut: Vector2
	return _cut
func _ward_of(e: Dictionary) -> CampaignUnit:
	if not _cut_c69da1_7:
		_cut_c69da1_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:_ward_of")
	var _cut: CampaignUnit
	return _cut
func cargo_of(id: int) -> float:
	if not _cut_c69da1_8:
		_cut_c69da1_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:cargo_of")
	var _cut: float
	return _cut
static func carries(u: CampaignUnit) -> String:
	if not _cut_c69da1_9:
		_cut_c69da1_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:carries")
	var _cut: String
	return _cut
const EVERY: = 2.0
var _acc: = 0.0
func step(dt: float) -> void :
	if not _cut_c69da1_10:
		_cut_c69da1_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:step")
func _errand(u: CampaignUnit, e: Dictionary, dt: float) -> void :
	if not _cut_c69da1_11:
		_cut_c69da1_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:_errand")
func _issue(u: CampaignUnit, e: Dictionary, dt: float) -> void :
	if not _cut_c69da1_12:
		_cut_c69da1_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:_issue")
func _go_load(u: CampaignUnit, e: Dictionary) -> void :
	if not _cut_c69da1_13:
		_cut_c69da1_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:_go_load")
func _send(u: CampaignUnit, e: Dictionary, to: Vector2) -> void :
	if not _cut_c69da1_14:
		_cut_c69da1_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:_send")
func _base_for(side: int, p: Vector2, fuel: = false, force: = -1) -> Dictionary:
	if not _cut_c69da1_15:
		_cut_c69da1_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:_base_for")
	var _cut: Dictionary
	return _cut
func _load(u: CampaignUnit, e: Dictionary) -> void :
	if not _cut_c69da1_16:
		_cut_c69da1_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:_load")
func _place(side: int) -> void :
	if not _cut_c69da1_17:
		_cut_c69da1_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:_place")
func _place_for(side: int, what: String) -> void :
	if not _cut_c69da1_18:
		_cut_c69da1_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:_place_for")
func _serving(u: CampaignUnit) -> bool:
	if not _cut_c69da1_19:
		_cut_c69da1_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:_serving")
	var _cut: bool
	return _cut
static func needs_of(w: CampaignWar, side: int) -> Array:
	if not _cut_c69da1_20:
		_cut_c69da1_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:needs_of")
	var _cut: Array
	return _cut
func wake(c, _s: int) -> void :
	if not _cut_c69da1_21:
		_cut_c69da1_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:wake")
func _take_on(c, u: CampaignUnit, e: Dictionary) -> void :
	if not _cut_c69da1_22:
		_cut_c69da1_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:_take_on")
func live(c, dt: float) -> void :
	if not _cut_c69da1_23:
		_cut_c69da1_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:live")
func _truck(c, u: CampaignUnit) -> AmmoTruck:
	if not _cut_c69da1_24:
		_cut_c69da1_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:_truck")
	var _cut: AmmoTruck
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_c69da1_25:
		_cut_c69da1_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:publish")
func save() -> Dictionary:
	if not _cut_c69da1_26:
		_cut_c69da1_26 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_c69da1_27:
		_cut_c69da1_27 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_c69da1_28:
		_cut_c69da1_28 = true
		print("[demo-cut] res://scripts/logistics/campaign_ammo.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
