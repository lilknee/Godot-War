class_name CampaignRide
extends CampaignSystem


static var _cut_b0498d_1: bool = false
static var _cut_b0498d_2: bool = false
static var _cut_b0498d_3: bool = false
static var _cut_b0498d_4: bool = false
static var _cut_b0498d_5: bool = false
static var _cut_b0498d_6: bool = false
static var _cut_b0498d_7: bool = false
static var _cut_b0498d_8: bool = false
static var _cut_b0498d_9: bool = false
static var _cut_b0498d_10: bool = false
static var _cut_b0498d_11: bool = false
static var _cut_b0498d_12: bool = false
static var _cut_b0498d_13: bool = false
static var _cut_b0498d_14: bool = false
static var _cut_b0498d_15: bool = false
static var _cut_b0498d_16: bool = false
static var _cut_b0498d_17: bool = false
static var _cut_b0498d_18: bool = false
static var _cut_b0498d_19: bool = false
static var _cut_b0498d_20: bool = false
static var _cut_b0498d_21: bool = false
static var _cut_b0498d_22: bool = false
static var _cut_b0498d_23: bool = false
static var _cut_b0498d_24: bool = false
static var _cut_b0498d_25: bool = false
static var _cut_b0498d_26: bool = false
static var _cut_b0498d_27: bool = false
static var _cut_b0498d_28: bool = false
static var _cut_b0498d_29: bool = false
static var _cut_b0498d_30: bool = false
static var _cut_b0498d_31: bool = false
static var _cut_b0498d_32: bool = false
static var _cut_b0498d_33: bool = false
const LIFT_MIN: = 1500.0
const LIFT_PICKUP: = 450.0
const LIFT_DROP: = 900.0
const LIFTS: = 4
const HIT_MEN: = 3
const DESANT_NEAR: = 260.0
const RIDE_OFF: = 500.0
const EVERY: = 8.0
const DISMOUNT_NEAR: = 160.0
const THREAT_NEAR: = 260.0
const BOARD_NEAR: = 60.0
const BOARD_WAIT: = 80.0
const WALK_EVERY: = 9.0
const ABOARD_SHARE: = 0.6
static var old_live_ride: bool = UserArgs.args.has("--oldliveride")
static func live_rides() -> bool:
	if not _cut_b0498d_1:
		_cut_b0498d_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:live_rides")
	var _cut: bool
	return _cut
static func carry_min() -> float:
	if not _cut_b0498d_2:
		_cut_b0498d_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:carry_min")
	var _cut: float
	return _cut
const MOVE_OFF: = 120.0
const OWN_WAIT: = 40.0
const SAME_GOAL: = 60.0
const HIS_WORD: = preload("res://scripts/modes/campaign_his_word.gd")
var _t: = 0.0
var riding: = {}
var mounted: = {}
var his_asked: = {}
var his_hulls: = {}
var lifts: = 0
var desants: = 0
var lifts_hit: = 0
var riders_raised: = 0
func _init() -> void :
	if not _cut_b0498d_3:
		_cut_b0498d_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:_init")
func step(dt: float) -> void :
	if not _cut_b0498d_4:
		_cut_b0498d_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:step")
func _lift(u: CampaignUnit) -> bool:
	if not _cut_b0498d_5:
		_cut_b0498d_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:_lift")
	var _cut: bool
	return _cut
static func road_between(L: CampaignLogistics, a: Dictionary, b: Dictionary) -> PackedVector2Array:
	if not _cut_b0498d_6:
		_cut_b0498d_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:road_between")
	var _cut: PackedVector2Array
	return _cut
static func _chain(L: CampaignLogistics, f: Dictionary) -> Array:
	if not _cut_b0498d_7:
		_cut_b0498d_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:_chain")
	var _cut: Array
	return _cut
func _fob_near(side: int, p: Vector2, r: float) -> Dictionary:
	if not _cut_b0498d_8:
		_cut_b0498d_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:_fob_near")
	var _cut: Dictionary
	return _cut
func _road(dt: float) -> void :
	if not _cut_b0498d_9:
		_cut_b0498d_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:_road")
func _desant(u: CampaignUnit) -> void :
	if not _cut_b0498d_10:
		_cut_b0498d_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:_desant")
func carries(t: CampaignUnit) -> bool:
	if not _cut_b0498d_11:
		_cut_b0498d_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:carries")
	var _cut: bool
	return _cut
func room(t: CampaignUnit, u: CampaignUnit) -> bool:
	if not _cut_b0498d_12:
		_cut_b0498d_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:room")
	var _cut: bool
	return _cut
func board(u: CampaignUnit, t: CampaignUnit) -> bool:
	if not _cut_b0498d_13:
		_cut_b0498d_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:board")
	var _cut: bool
	return _cut
func raise_rider(t: CampaignUnit) -> CampaignUnit:
	if not _cut_b0498d_14:
		_cut_b0498d_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:raise_rider")
	var _cut: CampaignUnit
	return _cut
func walking(id: int) -> bool:
	if not _cut_b0498d_15:
		_cut_b0498d_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:walking")
	var _cut: bool
	return _cut
func waiting_on(id: int) -> bool:
	if not _cut_b0498d_16:
		_cut_b0498d_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:waiting_on")
	var _cut: bool
	return _cut
func _walk_aboard(c) -> void :
	if not _cut_b0498d_17:
		_cut_b0498d_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:_walk_aboard")
func _carrying(t: CampaignUnit) -> int:
	if not _cut_b0498d_18:
		_cut_b0498d_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:_carrying")
	var _cut: int
	return _cut
func _still_on_tank(u: CampaignUnit) -> void :
	if not _cut_b0498d_19:
		_cut_b0498d_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:_still_on_tank")
func _on_deck() -> void :
	if not _cut_b0498d_20:
		_cut_b0498d_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:_on_deck")
static func _same_way(u: CampaignUnit, t: CampaignUnit) -> bool:
	if not _cut_b0498d_21:
		_cut_b0498d_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:_same_way")
	var _cut: bool
	return _cut
func _off(u: CampaignUnit, id: int) -> void :
	if not _cut_b0498d_22:
		_cut_b0498d_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:_off")
func wake(c, _s: int) -> void :
	if not _cut_b0498d_23:
		_cut_b0498d_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:wake")
func fold(_c, _s: int) -> void :
	if not _cut_b0498d_24:
		_cut_b0498d_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:fold")
func live(c, _dt: float) -> void :
	if not _cut_b0498d_25:
		_cut_b0498d_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:live")
static var told_bridge_on: bool = not UserArgs.args.has("--oldtoldout")
func _told_out(c, u: CampaignUnit, t: CampaignUnit, m: Dictionary) -> bool:
	if not _cut_b0498d_26:
		_cut_b0498d_26 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:_told_out")
	var _cut: bool
	return _cut
func _board(c) -> void :
	if not _cut_b0498d_27:
		_cut_b0498d_27 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:_board")
static func mount_own(sq: Squad, vs: Array) -> void :
	if not _cut_b0498d_28:
		_cut_b0498d_28 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:mount_own")
func order(side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_b0498d_29:
		_cut_b0498d_29 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:order")
	var _cut: Variant
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_b0498d_30:
		_cut_b0498d_30 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:publish")
func save() -> Dictionary:
	if not _cut_b0498d_31:
		_cut_b0498d_31 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_b0498d_32:
		_cut_b0498d_32 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_b0498d_33:
		_cut_b0498d_33 = true
		print("[demo-cut] res://scripts/logistics/campaign_ride.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
