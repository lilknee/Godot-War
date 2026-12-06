class_name CampaignTownSupply
extends CampaignSystem


static var _cut_718936_1: bool = false
static var _cut_718936_2: bool = false
static var _cut_718936_3: bool = false
static var _cut_718936_4: bool = false
static var _cut_718936_5: bool = false
static var _cut_718936_6: bool = false
static var _cut_718936_7: bool = false
static var _cut_718936_8: bool = false
static var _cut_718936_9: bool = false
static var _cut_718936_10: bool = false
static var _cut_718936_11: bool = false
static var _cut_718936_12: bool = false
static var _cut_718936_13: bool = false
static var _cut_718936_14: bool = false
static var _cut_718936_15: bool = false
const KEPT: = 24
var _by: = {}
var _t: = {}
var paid: = [0.0, 0.0]
var serial: = 0
var pulses: Array = []
func _init() -> void :
	if not _cut_718936_1:
		_cut_718936_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_supply.gd:_init")
func setup(w: CampaignWar) -> void :
	if not _cut_718936_2:
		_cut_718936_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_supply.gd:setup")
static func _every() -> float:
	if not _cut_718936_3:
		_cut_718936_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_supply.gd:_every")
	var _cut: float
	return _cut
func pay_of(k: int) -> float:
	if not _cut_718936_4:
		_cut_718936_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_supply.gd:pay_of")
	var _cut: float
	return _cut
func hour_of(k: int) -> float:
	if not _cut_718936_5:
		_cut_718936_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_supply.gd:hour_of")
	var _cut: float
	return _cut
func hour(side: int) -> float:
	if not _cut_718936_6:
		_cut_718936_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_supply.gd:hour")
	var _cut: float
	return _cut
func worth(k: int, side: int) -> float:
	if not _cut_718936_7:
		_cut_718936_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_supply.gd:worth")
	var _cut: float
	return _cut
static func pay_k(w: CampaignWar, k: int) -> float:
	if not _cut_718936_8:
		_cut_718936_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_supply.gd:pay_k")
	var _cut: float
	return _cut
func step(dt: float) -> void :
	if not _cut_718936_9:
		_cut_718936_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_supply.gd:step")
var _flag_t: = [0.0, 0.0]
func _step_flags(dt: float, eco, every: float) -> void :
	if not _cut_718936_10:
		_cut_718936_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_supply.gd:_step_flags")
func _pay(side: int, k: int, eco, amount: = -1.0, force: = -1) -> void :
	if not _cut_718936_11:
		_cut_718936_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_supply.gd:_pay")
func publish(snap: Dictionary) -> void :
	if not _cut_718936_12:
		_cut_718936_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_supply.gd:publish")
func save() -> Dictionary:
	if not _cut_718936_13:
		_cut_718936_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_supply.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_718936_14:
		_cut_718936_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_supply.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_718936_15:
		_cut_718936_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_supply.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
