class_name CampaignExpand
extends RefCounted


static var _cut_8da562_1: bool = false
static var _cut_8da562_2: bool = false
static var _cut_8da562_3: bool = false
static var _cut_8da562_4: bool = false
static var _cut_8da562_5: bool = false
static var _cut_8da562_6: bool = false
static var _cut_8da562_7: bool = false
static var _cut_8da562_8: bool = false
static var _cut_8da562_9: bool = false
static var _cut_8da562_10: bool = false
static var _cut_8da562_11: bool = false
static var _cut_8da562_12: bool = false
static var _cut_8da562_13: bool = false
static var _cut_8da562_14: bool = false
static var _cut_8da562_15: bool = false
static var _cut_8da562_16: bool = false
static var _cut_8da562_17: bool = false
static var _cut_8da562_18: bool = false
static var _cut_8da562_19: bool = false
static var _cut_8da562_20: bool = false
static var _cut_8da562_21: bool = false
static var _cut_8da562_22: bool = false
static var _cut_8da562_23: bool = false
static var _cut_8da562_24: bool = false
static var _cut_8da562_25: bool = false
static var _cut_8da562_26: bool = false
static var _cut_8da562_27: bool = false
static var _cut_8da562_28: bool = false
static var _cut_8da562_29: bool = false
static var _cut_8da562_30: bool = false
static var _cut_8da562_31: bool = false
static var _cut_8da562_32: bool = false
static var _cut_8da562_33: bool = false
var cm: CampaignCommander = null
var war: CampaignWar = null
var side: = 0
var claims: = {}
var holding: = {}
var _static: = {}
var errands: = 0
var towns_sent: = 0
var depots_sent: = 0
var carried: = 0
var fobs_put: = 0
const CLAIM_FOR: = 900.0
static var towns_first_on: = not UserArgs.args.has("--oldtownrush")
const TOWN_FIRST: = 6.0
const TOWN_NEAR: = 1500.0
const TOWNS_AT_ONCE: = 4
const CONTACT_SEND: = 1
const CONTACT_CLEAR: = 1500.0
const LOOKED: = 8
enum {ZONE_NONE, ZONE_OURS, ZONE_OPEN, ZONE_HIS}
static var zone_errands_on: bool = not UserArgs.args.has("--oldzoneerrands")
func setup(c: CampaignCommander) -> void :
	if not _cut_8da562_1:
		_cut_8da562_1 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:setup")
static func on(w: CampaignWar) -> bool:
	if not _cut_8da562_2:
		_cut_8da562_2 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:on")
	var _cut: bool
	return _cut
func dispatch() -> void :
	if not _cut_8da562_3:
		_cut_8da562_3 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:dispatch")
func _section_queued() -> bool:
	if not _cut_8da562_4:
		_cut_8da562_4 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_section_queued")
	var _cut: bool
	return _cut
func need() -> Array:
	if not _cut_8da562_5:
		_cut_8da562_5 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:need")
	var _cut: Array
	return _cut
const BUDGET_PULL: = 1.5
const LEAN_PULL: = 6.0
func _area_for(u: CampaignUnit, need: Array) -> int:
	if not _cut_8da562_6:
		_cut_8da562_6 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_area_for")
	var _cut: int
	return _cut
func _air_seen() -> Vector2:
	if not _cut_8da562_7:
		_cut_8da562_7 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_air_seen")
	var _cut: Vector2
	return _cut
func advance(a: int, mine: Array[CampaignUnit]) -> void :
	if not _cut_8da562_8:
		_cut_8da562_8 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:advance")
const ON_FLAG: = 40.0
func take_points(a: int, mine: Array[CampaignUnit]) -> void :
	if not _cut_8da562_9:
		_cut_8da562_9 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:take_points")
func _take_depots(a: int, mine: Array[CampaignUnit]) -> void :
	if not _cut_8da562_10:
		_cut_8da562_10 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_take_depots")
func _hulls_take(u: CampaignUnit) -> bool:
	if not _cut_8da562_11:
		_cut_8da562_11 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_hulls_take")
	var _cut: bool
	return _cut
const POINT_CLAIM: = 1000000
const DEPOT_CLAIM: = 2000000
func _free(u: CampaignUnit) -> bool:
	if not _cut_8da562_12:
		_cut_8da562_12 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_free")
	var _cut: bool
	return _cut
func _pick(free: Array[CampaignUnit], at: Vector2, want: int, threat: float, town: bool) -> Array[CampaignUnit]:
	if not _cut_8da562_13:
		_cut_8da562_13 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_pick")
	var _cut: Array[CampaignUnit]
	return _cut
func _cost(u: CampaignUnit, at: Vector2, town: bool) -> float:
	if not _cut_8da562_14:
		_cut_8da562_14 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_cost")
	var _cut: float
	return _cut
func _carry(u: CampaignUnit, spot: Vector2, carriers: Array[CampaignUnit]) -> CampaignUnit:
	if not _cut_8da562_15:
		_cut_8da562_15 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_carry")
	var _cut: CampaignUnit
	return _cut
const CARRY_NEAR: = 450.0
func _worth(k: int) -> float:
	if not _cut_8da562_16:
		_cut_8da562_16 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_worth")
	var _cut: float
	return _cut
func _static_of(k: int) -> Array:
	if not _cut_8da562_17:
		_cut_8da562_17 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_static_of")
	var _cut: Array
	return _cut
func _to_town(u: CampaignUnit) -> bool:
	if not _cut_8da562_18:
		_cut_8da562_18 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_to_town")
	var _cut: bool
	return _cut
func _riders_take() -> bool:
	if not _cut_8da562_19:
		_cut_8da562_19 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_riders_take")
	var _cut: bool
	return _cut
func _town_leap(k: int) -> float:
	if not _cut_8da562_20:
		_cut_8da562_20 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_town_leap")
	var _cut: float
	return _cut
func _zone_state(k: int) -> int:
	if not _cut_8da562_21:
		_cut_8da562_21 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_zone_state")
	var _cut: int
	return _cut
func _borders_ours(k: int) -> bool:
	if not _cut_8da562_22:
		_cut_8da562_22 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_borders_ours")
	var _cut: bool
	return _cut
func _spots(k: int) -> PackedVector2Array:
	if not _cut_8da562_23:
		_cut_8da562_23 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_spots")
	var _cut: PackedVector2Array
	return _cut
func _depot_in(k: int) -> Dictionary:
	if not _cut_8da562_24:
		_cut_8da562_24 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_depot_in")
	var _cut: Dictionary
	return _cut
func _threat_near(p: Vector2, r: float) -> float:
	if not _cut_8da562_25:
		_cut_8da562_25 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_threat_near")
	var _cut: float
	return _cut
func _foe_within(p: Vector2, r: float) -> bool:
	if not _cut_8da562_26:
		_cut_8da562_26 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_foe_within")
	var _cut: bool
	return _cut
func _in_contact(a: int) -> bool:
	if not _cut_8da562_27:
		_cut_8da562_27 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_in_contact")
	var _cut: bool
	return _cut
func _hold_on(u: CampaignUnit, pi: int) -> void :
	if not _cut_8da562_28:
		_cut_8da562_28 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_hold_on")
func _hold_depot(u: CampaignUnit, id: int) -> void :
	if not _cut_8da562_29:
		_cut_8da562_29 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_hold_depot")
func _lapse() -> void :
	if not _cut_8da562_30:
		_cut_8da562_30 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_lapse")
func _fob_for(a: int, mine: Array[CampaignUnit]) -> void :
	if not _cut_8da562_31:
		_cut_8da562_31 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:_fob_for")
func save() -> Dictionary:
	if not _cut_8da562_32:
		_cut_8da562_32 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_8da562_33:
		_cut_8da562_33 = true
		print("[demo-cut] res://scripts/ai/campaign_expand.gd:restore")
