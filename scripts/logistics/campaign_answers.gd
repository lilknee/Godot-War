class_name CampaignAnswers
extends CampaignSystem


static var _cut_0efeff_1: bool = false
static var _cut_0efeff_2: bool = false
static var _cut_0efeff_3: bool = false
static var _cut_0efeff_4: bool = false
static var _cut_0efeff_5: bool = false
static var _cut_0efeff_6: bool = false
static var _cut_0efeff_7: bool = false
static var _cut_0efeff_8: bool = false
static var _cut_0efeff_9: bool = false
static var _cut_0efeff_10: bool = false
static var _cut_0efeff_11: bool = false
static var _cut_0efeff_12: bool = false
static var _cut_0efeff_13: bool = false
static var _cut_0efeff_14: bool = false
static var _cut_0efeff_15: bool = false
static var _cut_0efeff_16: bool = false
const EVERY: = 20.0
const AIR_FRESH: = 600.0
const AA_MAX: = 3
const MANPADS_FIRST: = 2
const TRUCK_PER_SHORT: = 3
const TRUCKS_MAX: = 3
const PAD_AFTER: = 420.0
const PAD_UNITS: = 6
const PAD_RETRY: = 120.0
const PAD_RAISE: = 60.0
static var pad_party_on: bool = not UserArgs.args.has("--oldgeneralpads")
const PAD_RADII: = [30.0, 38.0, 46.0, 56.0]
const PAD_BEARINGS: = 12
var pads: = [0, 0]
var answered: = [0, 0]
var trucks: = [0, 0]
var pads_built: = [0, 0]
var _t: = 0.0
var _pad_try: = [ - INF, - INF]
func _init() -> void :
	if not _cut_0efeff_1:
		_cut_0efeff_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_answers.gd:_init")
func step(dt: float) -> void :
	if not _cut_0efeff_2:
		_cut_0efeff_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_answers.gd:step")
func air_seen(side: int) -> int:
	if not _cut_0efeff_3:
		_cut_0efeff_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_answers.gd:air_seen")
	var _cut: int
	return _cut
func _have(side: int, kind: int, def_id: = "") -> int:
	if not _cut_0efeff_4:
		_cut_0efeff_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_answers.gd:_have")
	var _cut: int
	return _cut
func _answer_air(side: int) -> void :
	if not _cut_0efeff_5:
		_cut_0efeff_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_answers.gd:_answer_air")
func _answer_ammo(side: int) -> void :
	if not _cut_0efeff_6:
		_cut_0efeff_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_answers.gd:_answer_ammo")
func live(c, _delta: float) -> void :
	if not _cut_0efeff_7:
		_cut_0efeff_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_answers.gd:live")
static func _pads_standing(sn, side: int) -> int:
	if not _cut_0efeff_8:
		_cut_0efeff_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_answers.gd:_pads_standing")
	var _cut: int
	return _cut
static func _pad_going_up(sn, side: int):
	if not _cut_0efeff_9:
		_cut_0efeff_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_answers.gd:_pad_going_up")
func _raise_pad(g, f, dt: float) -> void :
	if not _cut_0efeff_10:
		_cut_0efeff_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_answers.gd:_raise_pad")
static func pads_of(w: CampaignWar, side: int) -> bool:
	if not _cut_0efeff_11:
		_cut_0efeff_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_answers.gd:pads_of")
	var _cut: bool
	return _cut
func _build_pad(c, sn, side: int) -> void :
	if not _cut_0efeff_12:
		_cut_0efeff_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_answers.gd:_build_pad")
func publish(snap: Dictionary) -> void :
	if not _cut_0efeff_13:
		_cut_0efeff_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_answers.gd:publish")
func save() -> Dictionary:
	if not _cut_0efeff_14:
		_cut_0efeff_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_answers.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_0efeff_15:
		_cut_0efeff_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_answers.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_0efeff_16:
		_cut_0efeff_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_answers.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
