class_name CampaignVictory
extends CampaignSystem


static var _cut_128a2d_1: bool = false
static var _cut_128a2d_2: bool = false
static var _cut_128a2d_3: bool = false
static var _cut_128a2d_4: bool = false
static var _cut_128a2d_5: bool = false
static var _cut_128a2d_6: bool = false
static var _cut_128a2d_7: bool = false
static var _cut_128a2d_8: bool = false
static var _cut_128a2d_9: bool = false
static var _cut_128a2d_10: bool = false
static var _cut_128a2d_11: bool = false
static var _cut_128a2d_12: bool = false
static var _cut_128a2d_13: bool = false
static var _cut_128a2d_14: bool = false
static var _cut_128a2d_15: bool = false
static var _cut_128a2d_16: bool = false
const ONEMAP_RAIL_HOLD: = 300.0
const ONEMAP_TOWNS_HOLD: = 600.0
const CONCEDE_ARMY: = 0.4
const CONCEDE_ALONE: = 0.25
const CONCEDE_ODDS: = 2.5
const CONCEDE_AFTER: = 120.0
const CONCEDE_SEEN: = 600.0
static var concede_on: bool = not UserArgs.args.has("--noconcede")
static var old_town_clock: bool = UserArgs.args.has("--oldtownclock")
var winner: = -1
var why: = ""
var held_railhead: = [0.0, 0.0]
var held_front: = [0.0, 0.0]
var held_towns: = [0.0, 0.0]
var hopeless_t: = [0.0, 0.0]
var conceded: = -1
var men_start: = [0, 0]
var men_peak: = [0, 0]
var _t: = 0.0
var _hold_t: = 0.0
func _init() -> void :
	if not _cut_128a2d_1:
		_cut_128a2d_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_victory.gd:_init")
func setup(w: CampaignWar) -> void :
	if not _cut_128a2d_2:
		_cut_128a2d_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_victory.gd:setup")
func _men(side: int) -> int:
	if not _cut_128a2d_3:
		_cut_128a2d_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_victory.gd:_men")
	var _cut: int
	return _cut
static func onemap() -> bool:
	if not _cut_128a2d_4:
		_cut_128a2d_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_victory.gd:onemap")
	var _cut: bool
	return _cut
func step(dt: float) -> void :
	if not _cut_128a2d_5:
		_cut_128a2d_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_victory.gd:step")
var _towns_t: = 0.0
func _towns_hold(dt: float) -> void :
	if not _cut_128a2d_6:
		_cut_128a2d_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_victory.gd:_towns_hold")
func _city_hold(dt: float) -> void :
	if not _cut_128a2d_7:
		_cut_128a2d_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_victory.gd:_city_hold")
func _hopeless(side: int, towns, army_min: int) -> bool:
	if not _cut_128a2d_8:
		_cut_128a2d_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_victory.gd:_hopeless")
	var _cut: bool
	return _cut
func _concede(side: int) -> void :
	if not _cut_128a2d_9:
		_cut_128a2d_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_victory.gd:_concede")
static var conquest_on: = false
func declare(side: int, reason: String) -> void :
	if not _cut_128a2d_10:
		_cut_128a2d_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_victory.gd:declare")
func _win(side: int, reason: String) -> void :
	if not _cut_128a2d_11:
		_cut_128a2d_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_victory.gd:_win")
func order(side: int, kind: String, _args: Dictionary) -> Variant:
	if not _cut_128a2d_12:
		_cut_128a2d_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_victory.gd:order")
	var _cut: Variant
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_128a2d_13:
		_cut_128a2d_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_victory.gd:publish")
func save() -> Dictionary:
	if not _cut_128a2d_14:
		_cut_128a2d_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_victory.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_128a2d_15:
		_cut_128a2d_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_victory.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_128a2d_16:
		_cut_128a2d_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_victory.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
