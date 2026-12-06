class_name CampaignFuel
extends CampaignSystem


static var _cut_9395c0_1: bool = false
static var _cut_9395c0_2: bool = false
static var _cut_9395c0_3: bool = false
static var _cut_9395c0_4: bool = false
static var _cut_9395c0_5: bool = false
static var _cut_9395c0_6: bool = false
static var _cut_9395c0_7: bool = false
static var _cut_9395c0_8: bool = false
static var _cut_9395c0_9: bool = false
static var _cut_9395c0_10: bool = false
static var _cut_9395c0_11: bool = false
static var _cut_9395c0_12: bool = false
static var _cut_9395c0_13: bool = false
static var _cut_9395c0_14: bool = false
static var _cut_9395c0_15: bool = false
static var _cut_9395c0_16: bool = false
static var _cut_9395c0_17: bool = false
static var _cut_9395c0_18: bool = false
static var _cut_9395c0_19: bool = false
static var _cut_9395c0_20: bool = false
static var _cut_9395c0_21: bool = false
static var _cut_9395c0_22: bool = false
static var _cut_9395c0_23: bool = false
static var _cut_9395c0_24: bool = false
static var _cut_9395c0_25: bool = false
static var _cut_9395c0_26: bool = false
static var _cut_9395c0_27: bool = false
const EVERY: = 4.0
const LOW_EVERY: = 30.0
const NEED: = 0.5
var on: = false
var tanks: = {}
var dry_n: = [0, 0]
var filled: = [0.0, 0.0]
var held: = [0, 0]
var _acc: = 0.0
var _low_t: = [LOW_EVERY * 0.5, LOW_EVERY]
var _seen_wire: = 0
var _said: = {}
var _told: = {}
var _last: = {}
var _live_t: = 0.0
func _init() -> void :
	if not _cut_9395c0_1:
		_cut_9395c0_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:_init")
static func configure(w: CampaignWar, c: MatchConfig, saved: Dictionary) -> void :
	if not _cut_9395c0_2:
		_cut_9395c0_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:configure")
var _low: = 0.25
func setup(w: CampaignWar) -> void :
	if not _cut_9395c0_3:
		_cut_9395c0_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:setup")
static func _rule(k: String, fallback: float) -> float:
	if not _cut_9395c0_4:
		_cut_9395c0_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:_rule")
	var _cut: float
	return _cut
static func def_of(u: CampaignUnit) -> Dictionary:
	if not _cut_9395c0_5:
		_cut_9395c0_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:def_of")
	var _cut: Dictionary
	return _cut
func tank(u: CampaignUnit) -> float:
	if not _cut_9395c0_6:
		_cut_9395c0_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:tank")
	var _cut: float
	return _cut
func pace(u: CampaignUnit) -> float:
	if not _cut_9395c0_7:
		_cut_9395c0_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:pace")
	var _cut: float
	return _cut
func burn(u: CampaignUnit, metres: float) -> void :
	if not _cut_9395c0_8:
		_cut_9395c0_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:burn")
func _put_tank(u: CampaignUnit, t: float) -> void :
	if not _cut_9395c0_9:
		_cut_9395c0_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:_put_tank")
func take_stock(side: int, litres: float) -> float:
	if not _cut_9395c0_10:
		_cut_9395c0_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:take_stock")
	var _cut: float
	return _cut
func can_run(side: int, metres: float) -> bool:
	if not _cut_9395c0_11:
		_cut_9395c0_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:can_run")
	var _cut: bool
	return _cut
func pay_run(side: int, metres: float) -> bool:
	if not _cut_9395c0_12:
		_cut_9395c0_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:pay_run")
	var _cut: bool
	return _cut
static func _run_litres(metres: float) -> float:
	if not _cut_9395c0_13:
		_cut_9395c0_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:_run_litres")
	var _cut: float
	return _cut
func step(dt: float) -> void :
	if not _cut_9395c0_14:
		_cut_9395c0_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:step")
func _trains() -> void :
	if not _cut_9395c0_15:
		_cut_9395c0_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:_trains")
func _send_low(side: int) -> void :
	if not _cut_9395c0_16:
		_cut_9395c0_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:_send_low")
static func needs_of(w: CampaignWar, side: int) -> Array:
	if not _cut_9395c0_17:
		_cut_9395c0_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:needs_of")
	var _cut: Array
	return _cut
static func truck_litres(t: CampaignUnit) -> float:
	if not _cut_9395c0_18:
		_cut_9395c0_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:truck_litres")
	var _cut: float
	return _cut
func issue(t: CampaignUnit, cargo: float, r: float, dt: float) -> float:
	if not _cut_9395c0_19:
		_cut_9395c0_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:issue")
	var _cut: float
	return _cut
func wants_near(t: CampaignUnit, r: float) -> bool:
	if not _cut_9395c0_20:
		_cut_9395c0_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:wants_near")
	var _cut: bool
	return _cut
func wake(_c, _s: int) -> void :
	if not _cut_9395c0_21:
		_cut_9395c0_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:wake")
func fold(_c, _s: int) -> void :
	if not _cut_9395c0_22:
		_cut_9395c0_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:fold")
func live(c, dt: float) -> void :
	if not _cut_9395c0_23:
		_cut_9395c0_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:live")
func publish(snap: Dictionary) -> void :
	if not _cut_9395c0_24:
		_cut_9395c0_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:publish")
func save() -> Dictionary:
	if not _cut_9395c0_25:
		_cut_9395c0_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_9395c0_26:
		_cut_9395c0_26 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_9395c0_27:
		_cut_9395c0_27 = true
		print("[demo-cut] res://scripts/logistics/campaign_fuel.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
