class_name CityAssaultAI
extends RefCounted


static var _cut_91ec1d_1: bool = false
static var _cut_91ec1d_2: bool = false
static var _cut_91ec1d_3: bool = false
static var _cut_91ec1d_4: bool = false
static var _cut_91ec1d_5: bool = false
static var _cut_91ec1d_6: bool = false
static var _cut_91ec1d_7: bool = false
static var _cut_91ec1d_8: bool = false
static var _cut_91ec1d_9: bool = false
static var _cut_91ec1d_10: bool = false
static var _cut_91ec1d_11: bool = false
static var _cut_91ec1d_12: bool = false
static var _cut_91ec1d_13: bool = false
static var _cut_91ec1d_14: bool = false
static var _cut_91ec1d_15: bool = false
static var _cut_91ec1d_16: bool = false
static var _cut_91ec1d_17: bool = false
static var _cut_91ec1d_18: bool = false
static var _cut_91ec1d_19: bool = false
static var _cut_91ec1d_20: bool = false
const ROLE: = "flag"
const GARRISON: = 5.0
const TAKE_EMPTY: = 5.0
const TAKE_HIS: = 9.0
const ODDS: = 1.4
const FOE_R: = 110.0
const FOE_FRESH: = 120.0
const ON_FLAG: = 24.0
const V_LOSING: = 7.0
const V_EMPTY: = 5.0
const V_HIS: = 4.0
const V_OURS: = 2.0
const V_WHOLE: = 6.0
const PER_M: = 1.0 / 450.0
const FOBS_FORWARD: = 1
const FOB_UNITS: = 5
const FOB_KEEP_SUPPLY: = 2000.0
const FOB_OFF: = [235.0, 270.0, 300.0]
const FOB_ACROSS: = [0.0, 60.0, -60.0, 120.0, -120.0]
var cm = null
var war: CampaignWar = null
var side: = 0
var posted: = {}
var sent: = 0
var armour_sent: = 0
var fobs_put: = 0
func setup(c) -> void :
	if not _cut_91ec1d_1:
		_cut_91ec1d_1 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:setup")
func _wants(committed: Dictionary) -> Array:
	if not _cut_91ec1d_2:
		_cut_91ec1d_2 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:_wants")
	var _cut: Array
	return _cut
func _at(p: Dictionary) -> Vector2:
	if not _cut_91ec1d_3:
		_cut_91ec1d_3 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:_at")
	var _cut: Vector2
	return _cut
func _foe_near(at: Vector2) -> float:
	if not _cut_91ec1d_4:
		_cut_91ec1d_4 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:_foe_near")
	var _cut: float
	return _cut
func _committed() -> Dictionary:
	if not _cut_91ec1d_5:
		_cut_91ec1d_5 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:_committed")
	var _cut: Dictionary
	return _cut
func _release(id: int, u) -> void :
	if not _cut_91ec1d_6:
		_cut_91ec1d_6 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:_release")
func _free(u: CampaignUnit) -> bool:
	if not _cut_91ec1d_7:
		_cut_91ec1d_7 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:_free")
	var _cut: bool
	return _cut
func step() -> void :
	if not _cut_91ec1d_8:
		_cut_91ec1d_8 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:step")
func _keep_on(tw) -> void :
	if not _cut_91ec1d_9:
		_cut_91ec1d_9 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:_keep_on")
func _nearest(free: Array[CampaignUnit], at: Vector2) -> CampaignUnit:
	if not _cut_91ec1d_10:
		_cut_91ec1d_10 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:_nearest")
	var _cut: CampaignUnit
	return _cut
func _order_for(p: Dictionary, foe: float) -> int:
	if not _cut_91ec1d_11:
		_cut_91ec1d_11 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:_order_for")
	var _cut: int
	return _cut
func _post(u: CampaignUnit, i: int, p: Dictionary, foe: float, waiting: bool) -> void :
	if not _cut_91ec1d_12:
		_cut_91ec1d_12 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:_post")
func send_waiting(u: CampaignUnit) -> bool:
	if not _cut_91ec1d_13:
		_cut_91ec1d_13 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:send_waiting")
	var _cut: bool
	return _cut
func _pull_calm(tw, committed: Dictionary) -> void :
	if not _cut_91ec1d_14:
		_cut_91ec1d_14 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:_pull_calm")
func home_d(p: Dictionary) -> float:
	if not _cut_91ec1d_15:
		_cut_91ec1d_15 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:home_d")
	var _cut: float
	return _cut
func _armour(tw) -> void :
	if not _cut_91ec1d_16:
		_cut_91ec1d_16 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:_armour")
func _forward_fob() -> void :
	if not _cut_91ec1d_17:
		_cut_91ec1d_17 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:_forward_fob")
func _carrying(u: CampaignUnit) -> bool:
	if not _cut_91ec1d_18:
		_cut_91ec1d_18 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:_carrying")
	var _cut: bool
	return _cut
func save() -> Dictionary:
	if not _cut_91ec1d_19:
		_cut_91ec1d_19 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_91ec1d_20:
		_cut_91ec1d_20 = true
		print("[demo-cut] res://scripts/ai/city_assault_ai.gd:restore")
