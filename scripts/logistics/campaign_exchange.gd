class_name CampaignExchange
extends CampaignSystem


static var _cut_811105_1: bool = false
static var _cut_811105_2: bool = false
static var _cut_811105_3: bool = false
static var _cut_811105_4: bool = false
static var _cut_811105_5: bool = false
static var _cut_811105_6: bool = false
static var _cut_811105_7: bool = false
static var _cut_811105_8: bool = false
static var _cut_811105_9: bool = false
static var _cut_811105_10: bool = false
static var _cut_811105_11: bool = false
static var _cut_811105_12: bool = false
static var _cut_811105_13: bool = false
static var _cut_811105_14: bool = false
static var _cut_811105_15: bool = false
static var _cut_811105_16: bool = false
static var _cut_811105_17: bool = false
static var _cut_811105_18: bool = false
static var _cut_811105_19: bool = false
static var _cut_811105_20: bool = false
static var _cut_811105_21: bool = false
static var _cut_811105_22: bool = false
static var _cut_811105_23: bool = false
const LIST_ROUND: = 3600.0
const CROSSING: = 21600.0
const CROSSING_SLACK: = 3600.0
const MOST: = 40
const PINS: = 3
const PIN_K: = 1.5
const SUPPLY_MOST: = 0.25
const TRUST_START: = 50.0
const COLD: = 25.0
const WARM: = 75.0
const BAND_SLACK: = 5.0
const KEPT: = 5.0
const SENT_PER: = 2.0
const SENT_MOST: = 15.0
const RAIDED: = 10.0
const PREMIUM: = 0.25
const GAP_MOST: = 1.0
const BAND_NAME: = ["COLD", "FAIR", "WARM"]
var trust: = TRUST_START
var band: = 1
var next_list: = LIST_ROUND
var next_crossing: = CROSSING
var card: = {}
var sent_trust: = 0.0
var ai_card: Array = [{}, {}]
var last: = {}
var crossings: = 0
var refused: = 0
var price: = {}
var _cached: = {}
var _cached_key: = []
var _cached_t: = - INF
var _rounds: = 0
const CACHE_FOR: = 30.0
func _init() -> void :
	if not _cut_811105_1:
		_cut_811105_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:_init")
func setup(w: CampaignWar) -> void :
	if not _cut_811105_2:
		_cut_811105_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:setup")
func step(_dt: float) -> void :
	if not _cut_811105_3:
		_cut_811105_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:step")
func _me() -> int:
	if not _cut_811105_4:
		_cut_811105_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:_me")
	var _cut: int
	return _cut
func _list() -> void :
	if not _cut_811105_5:
		_cut_811105_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:_list")
func _price() -> Dictionary:
	if not _cut_811105_6:
		_cut_811105_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:_price")
	var _cut: Dictionary
	return _cut
func _crossers(side: int) -> Array:
	if not _cut_811105_7:
		_cut_811105_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:_crossers")
	var _cut: Array
	return _cut
func offer_now() -> Dictionary:
	if not _cut_811105_8:
		_cut_811105_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:offer_now")
	var _cut: Dictionary
	return _cut
func _pair(theirs: Array, ours: Array, send: Array, back: Array, even: bool) -> void :
	if not _cut_811105_9:
		_cut_811105_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:_pair")
func _asked(e: Dictionary) -> float:
	if not _cut_811105_10:
		_cut_811105_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:_asked")
	var _cut: float
	return _cut
func _sum(list: Array, asked: bool) -> float:
	if not _cut_811105_11:
		_cut_811105_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:_sum")
	var _cut: float
	return _cut
func _ai_first(side: int, list: Array) -> Array:
	if not _cut_811105_12:
		_cut_811105_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:_ai_first")
	var _cut: Array
	return _cut
func answer(o: Dictionary) -> Dictionary:
	if not _cut_811105_13:
		_cut_811105_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:answer")
	var _cut: Dictionary
	return _cut
func _cross() -> void :
	if not _cut_811105_14:
		_cut_811105_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:_cross")
func _band() -> void :
	if not _cut_811105_15:
		_cut_811105_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:_band")
func raided(side: int) -> void :
	if not _cut_811105_16:
		_cut_811105_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:raided")
func raid_would_cost(side: int) -> bool:
	if not _cut_811105_17:
		_cut_811105_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:raid_would_cost")
	var _cut: bool
	return _cut
func order(side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_811105_18:
		_cut_811105_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:order")
	var _cut: Variant
	return _cut
func _ai_order(side: int, args: Dictionary) -> String:
	if not _cut_811105_19:
		_cut_811105_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:_ai_order")
	var _cut: String
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_811105_20:
		_cut_811105_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:publish")
func save() -> Dictionary:
	if not _cut_811105_21:
		_cut_811105_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_811105_22:
		_cut_811105_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_811105_23:
		_cut_811105_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_exchange.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
