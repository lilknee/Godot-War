class_name CampaignEconomy
extends CampaignSystem


static var _cut_df0048_1: bool = false
static var _cut_df0048_2: bool = false
static var _cut_df0048_3: bool = false
static var _cut_df0048_4: bool = false
static var _cut_df0048_5: bool = false
static var _cut_df0048_6: bool = false
static var _cut_df0048_7: bool = false
static var _cut_df0048_8: bool = false
static var _cut_df0048_9: bool = false
static var _cut_df0048_10: bool = false
static var _cut_df0048_11: bool = false
static var _cut_df0048_12: bool = false
static var _cut_df0048_13: bool = false
static var _cut_df0048_14: bool = false
static var _cut_df0048_15: bool = false
static var _cut_df0048_16: bool = false
static var _cut_df0048_17: bool = false
static var _cut_df0048_18: bool = false
static var _cut_df0048_19: bool = false
static var _cut_df0048_20: bool = false
static var _cut_df0048_21: bool = false
static var _cut_df0048_22: bool = false
static var _cut_df0048_23: bool = false
static var _cut_df0048_24: bool = false
static var _cut_df0048_25: bool = false
static var _cut_df0048_26: bool = false
static var _cut_df0048_27: bool = false
static var _cut_df0048_28: bool = false
static var _cut_df0048_29: bool = false
static var _cut_df0048_30: bool = false
static var _cut_df0048_31: bool = false
static var _cut_df0048_32: bool = false
static var _cut_df0048_33: bool = false
static var _cut_df0048_34: bool = false
static var _cut_df0048_35: bool = false
static var _cut_df0048_36: bool = false
static var _cut_df0048_37: bool = false
static var _cut_df0048_38: bool = false
static var _cut_df0048_39: bool = false
static var _cut_df0048_40: bool = false
static var _cut_df0048_41: bool = false
static var _cut_df0048_42: bool = false
static var _cut_df0048_43: bool = false
static var _cut_df0048_44: bool = false
const ONEMAP_TRAIN: = 30.0 / 330.0
const ORDERED_SQUAD: = preload("res://scripts/modes/ordered_squad.gd")
static func pace() -> float:
	if not _cut_df0048_1:
		_cut_df0048_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:pace")
	var _cut: float
	return _cut
static func train_seconds(d: Dictionary) -> float:
	if not _cut_df0048_2:
		_cut_df0048_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:train_seconds")
	var _cut: float
	return _cut
const ONEMAP_CAP: = 100
const ONEMAP_HULL_K: = 2.0
const ONEMAP_CAP_BASE: = 84
const ONEMAP_CAP_CITY: = 12
const ONEMAP_CAP_TOWN: = 4
const ONEMAP_STOCK_CAP: = 16000.0
const ONEMAP_TRAIN_PACE: = 5.0
static var old_trains: bool = UserArgs.args.has("--oldonemaptrains")
var spent_loads: Array = [0.0, 0.0]
static func onemap() -> bool:
	if not _cut_df0048_3:
		_cut_df0048_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:onemap")
	var _cut: bool
	return _cut
const FRONT_MEN_K: = 1.25
static var more_men_on: bool = not UserArgs.args.has("--oldfrontmen")
static func men_k() -> float:
	if not _cut_df0048_4:
		_cut_df0048_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:men_k")
	var _cut: float
	return _cut
static func train_pace() -> float:
	if not _cut_df0048_5:
		_cut_df0048_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:train_pace")
	var _cut: float
	return _cut
const ROOM: = 100
const ASSAULT_FLAGS: = 4
static var fixed_room: bool = not UserArgs.args.has("--oldfrontcap")
static func room_of_side() -> int:
	if not _cut_df0048_6:
		_cut_df0048_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:room_of_side")
	var _cut: int
	return _cut
static var old_cap_split: bool = UserArgs.args.has("--oldcapsplit")
func cap_of(side: int, force: = -1) -> int:
	if not _cut_df0048_7:
		_cut_df0048_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:cap_of")
	var _cut: int
	return _cut
func held(side: int, force: = -1) -> float:
	if not _cut_df0048_8:
		_cut_df0048_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:held")
	var _cut: float
	return _cut
func split(side: int) -> bool:
	if not _cut_df0048_9:
		_cut_df0048_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:split")
	var _cut: bool
	return _cut
var _ai_turn: Array = [0, 0]
func in_turn(side: int, cost: Dictionary) -> Vector2i:
	if not _cut_df0048_10:
		_cut_df0048_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:in_turn")
	var _cut: Vector2i
	return _cut
func _split_now() -> void :
	if not _cut_df0048_11:
		_cut_df0048_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:_split_now")
func purses(side: int) -> int:
	if not _cut_df0048_12:
		_cut_df0048_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:purses")
	var _cut: int
	return _cut
const MOST_PURSES: = 3
static func _weight(d: Dictionary) -> float:
	if not _cut_df0048_13:
		_cut_df0048_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:_weight")
	var _cut: float
	return _cut
func full(side: int, force: = -1) -> bool:
	if not _cut_df0048_14:
		_cut_df0048_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:full")
	var _cut: bool
	return _cut
func room(side: int, d: Dictionary, force: = -1) -> bool:
	if not _cut_df0048_15:
		_cut_df0048_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:room")
	var _cut: bool
	return _cut
const SUPPLY_PER_STOCK: = 2000.0
const LINES: = 3
var stock: Array = [{}, {}]
var train_t: Array = [0.0, 0.0]
var queue: Array = [[], []]
var _offered: Array = [{}, {}]
var last_train: Array = [{}, {}]
var trained: Array = [0, 0]
var trains_in: Array = [0, 0]
func _init() -> void :
	if not _cut_df0048_16:
		_cut_df0048_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:_init")
func setup(w: CampaignWar) -> void :
	if not _cut_df0048_17:
		_cut_df0048_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:setup")
static func in_war(w: CampaignWar, e: Dictionary) -> bool:
	if not _cut_df0048_18:
		_cut_df0048_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:in_war")
	var _cut: bool
	return _cut
var fstock: Array = [[{}, {}, {}], [{}, {}, {}]]
func amount(side: int, res: String, force: = -1) -> float:
	if not _cut_df0048_19:
		_cut_df0048_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:amount")
	var _cut: float
	return _cut
func can_pay(side: int, cost: Dictionary, force: = -1) -> bool:
	if not _cut_df0048_20:
		_cut_df0048_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:can_pay")
	var _cut: bool
	return _cut
func pay(side: int, cost: Dictionary, force: = -1) -> bool:
	if not _cut_df0048_21:
		_cut_df0048_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:pay")
	var _cut: bool
	return _cut
func _pay_side(side: int, res: String, cost: float) -> bool:
	if not _cut_df0048_22:
		_cut_df0048_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:_pay_side")
	var _cut: bool
	return _cut
func earn(side: int, res: String, n: float, force: = -1) -> void :
	if not _cut_df0048_23:
		_cut_df0048_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:earn")
func _refund(side: int, force: int, res: String, n: float) -> void :
	if not _cut_df0048_24:
		_cut_df0048_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:_refund")
func charge_load(side: int, load: float, force: = -1, side_load: = false) -> bool:
	if not _cut_df0048_25:
		_cut_df0048_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:charge_load")
	var _cut: bool
	return _cut
func step(dt: float) -> void :
	if not _cut_df0048_26:
		_cut_df0048_26 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:step")
func load_of(side: int, arriving: = false) -> Vector2:
	if not _cut_df0048_27:
		_cut_df0048_27 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:load_of")
	var _cut: Vector2
	return _cut
func base_load(side: int) -> Vector2:
	if not _cut_df0048_28:
		_cut_df0048_28 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:base_load")
	var _cut: Vector2
	return _cut
func _ground_k(side: int) -> float:
	if not _cut_df0048_29:
		_cut_df0048_29 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:_ground_k")
	var _cut: float
	return _cut
func _rail_cut(side: int) -> bool:
	if not _cut_df0048_30:
		_cut_df0048_30 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:_rail_cut")
	var _cut: bool
	return _cut
func _train(side: int, dt: float) -> void :
	if not _cut_df0048_31:
		_cut_df0048_31 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:_train")
func order(side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_df0048_32:
		_cut_df0048_32 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:order")
	var _cut: Variant
	return _cut
func wake(c, _s: int) -> void :
	if not _cut_df0048_33:
		_cut_df0048_33 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:wake")
func _settle_purses(side: int, res: String, spent: float, by: Dictionary) -> void :
	if not _cut_df0048_34:
		_cut_df0048_34 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:_settle_purses")
func _sum_purses(side: int, res: String) -> void :
	if not _cut_df0048_35:
		_cut_df0048_35 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:_sum_purses")
func _tell_battle(net, side: int) -> void :
	if not _cut_df0048_36:
		_cut_df0048_36 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:_tell_battle")
func live(c, _delta: float) -> void :
	if not _cut_df0048_37:
		_cut_df0048_37 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:live")
func settle(c) -> void :
	if not _cut_df0048_38:
		_cut_df0048_38 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:settle")
func fold(c, _s: int) -> void :
	if not _cut_df0048_39:
		_cut_df0048_39 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:fold")
func publish(snap: Dictionary) -> void :
	if not _cut_df0048_40:
		_cut_df0048_40 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:publish")
func _forces_out(side: int) -> Array:
	if not _cut_df0048_41:
		_cut_df0048_41 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:_forces_out")
	var _cut: Array
	return _cut
func save() -> Dictionary:
	if not _cut_df0048_42:
		_cut_df0048_42 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_df0048_43:
		_cut_df0048_43 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_df0048_44:
		_cut_df0048_44 = true
		print("[demo-cut] res://scripts/logistics/campaign_economy.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
