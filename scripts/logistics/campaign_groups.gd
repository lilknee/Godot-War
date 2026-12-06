class_name CampaignGroups
extends CampaignSystem


static var _cut_1e1671_1: bool = false
static var _cut_1e1671_2: bool = false
static var _cut_1e1671_3: bool = false
static var _cut_1e1671_4: bool = false
static var _cut_1e1671_5: bool = false
static var _cut_1e1671_6: bool = false
static var _cut_1e1671_7: bool = false
static var _cut_1e1671_8: bool = false
static var _cut_1e1671_9: bool = false
static var _cut_1e1671_10: bool = false
static var _cut_1e1671_11: bool = false
static var _cut_1e1671_12: bool = false
static var _cut_1e1671_13: bool = false
static var _cut_1e1671_14: bool = false
static var _cut_1e1671_15: bool = false
static var _cut_1e1671_16: bool = false
static var _cut_1e1671_17: bool = false
static var _cut_1e1671_18: bool = false
static var _cut_1e1671_19: bool = false
static var _cut_1e1671_20: bool = false
static var _cut_1e1671_21: bool = false
const MECH_SQUAD: = preload("res://scripts/ai/mech_squad.gd")
static var one_squad_on: bool = not UserArgs.args.has("--oldgroupwake")
const NUMBERS: = 9
const CARRY_MIN: = 300.0
const PICKUP_NEAR: = 70.0
const PICKUP_MAX: = 180.0
const STATION: = 50.0
const STATION_FAR: = 180.0
const SPREAD: = 28.0
const EVERY: = 2.0
var groups: Array = [{}, {}]
var going: = {}
var _t: = 0.0
var _seen_n: = 0
var _aboard: = {}
var sent: = 0
var boarded: = 0
var splits: = 0
static var sync_on: = not UserArgs.args.has("--nogroupsync")
func _init() -> void :
	if not _cut_1e1671_1:
		_cut_1e1671_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:_init")
static func key(side: int, num: int) -> String:
	if not _cut_1e1671_2:
		_cut_1e1671_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:key")
	var _cut: String
	return _cut
func group_of(u: CampaignUnit) -> int:
	if not _cut_1e1671_3:
		_cut_1e1671_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:group_of")
	var _cut: int
	return _cut
func members(side: int, num: int) -> Array[CampaignUnit]:
	if not _cut_1e1671_4:
		_cut_1e1671_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:members")
	var _cut: Array[CampaignUnit]
	return _cut
func _take_out(side: int, id: int) -> void :
	if not _cut_1e1671_5:
		_cut_1e1671_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:_take_out")
func order(side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_1e1671_6:
		_cut_1e1671_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:order")
	var _cut: Variant
	return _cut
func _split_off(u: CampaignUnit, idx: Array) -> CampaignUnit:
	if not _cut_1e1671_7:
		_cut_1e1671_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:_split_off")
	var _cut: CampaignUnit
	return _cut
func _send(side: int, num: int, at: Vector2, attack: bool, road: bool) -> String:
	if not _cut_1e1671_8:
		_cut_1e1671_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:_send")
	var _cut: String
	return _cut
func _go(side: int, num: int, g: Dictionary) -> void :
	if not _cut_1e1671_9:
		_cut_1e1671_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:_go")
static func _centre(us: Array) -> Vector2:
	if not _cut_1e1671_10:
		_cut_1e1671_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:_centre")
	var _cut: Vector2
	return _cut
func step(dt: float) -> void :
	if not _cut_1e1671_11:
		_cut_1e1671_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:step")
func _on_the_way(side: int, num: int, g: Dictionary, mem: Array[CampaignUnit], rides) -> void :
	if not _cut_1e1671_12:
		_cut_1e1671_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:_on_the_way")
func _keep_together(mem: Array[CampaignUnit], rides) -> void :
	if not _cut_1e1671_13:
		_cut_1e1671_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:_keep_together")
func wake(c, _s: int, only: = 0) -> void :
	if not _cut_1e1671_14:
		_cut_1e1671_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:wake")
func _premade_his(c, sq) -> bool:
	if not _cut_1e1671_15:
		_cut_1e1671_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:_premade_his")
	var _cut: bool
	return _cut
func before_fold(c) -> void :
	if not _cut_1e1671_16:
		_cut_1e1671_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:before_fold")
func fold(_c, _s: int) -> void :
	if not _cut_1e1671_17:
		_cut_1e1671_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:fold")
func publish(snap: Dictionary) -> void :
	if not _cut_1e1671_18:
		_cut_1e1671_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:publish")
func save() -> Dictionary:
	if not _cut_1e1671_19:
		_cut_1e1671_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_1e1671_20:
		_cut_1e1671_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_1e1671_21:
		_cut_1e1671_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_groups.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
