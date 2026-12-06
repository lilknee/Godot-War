class_name CampaignMindAttention
extends RefCounted


static var _cut_84ad6e_1: bool = false
static var _cut_84ad6e_2: bool = false
static var _cut_84ad6e_3: bool = false
static var _cut_84ad6e_4: bool = false
static var _cut_84ad6e_5: bool = false
static var _cut_84ad6e_6: bool = false
static var _cut_84ad6e_7: bool = false
static var _cut_84ad6e_8: bool = false
static var _cut_84ad6e_9: bool = false
static var _cut_84ad6e_10: bool = false
static var _cut_84ad6e_11: bool = false
static var _cut_84ad6e_12: bool = false
const K: = 3
const GLANCE_T: = 25.0
const GLANCE_CONCERN_T: = 15.0
const GLANCE_QUIET_T: = 40.0
const CONCERN_OPEN: = 0.6
const CONCERN_CLOSE: = 0.35
const W_THREAT: = 1.2
const W_STAKE: = 0.8
const W_STALE: = 0.5
const W_ALARM: = 1.5
const W_NOISE: = 0.15
const NOVELTY_MEN: = 20.0
const STALE_T: = 600.0
const STAKE_MAIN: = 0.6
const STAKE_OWN: = 1.0
const CLUSTER_MEN: = 40.0
const REAR_MEN: = 12.0
const CLUSTER_MIN: = 6.0
const MISSED_N: = 3
const REACT_MIN: = 20.0
const REACT_MAX: = 600.0
var mind = null
var side: = 0
var dice: = RandomNumberGenerator.new()
var glance_dice: = RandomNumberGenerator.new()
var next_glance: = 0.0
var attended: Array = []
var missed: Array = []
var concerns: = {}
var sees_all: = false
var _att: = {}
var _att_c: = {}
var _last: = {}
var _born: = 0.0
var _quiet: = true
func setup(m, s: int) -> void :
	if not _cut_84ad6e_1:
		_cut_84ad6e_1 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_attention.gd:setup")
func due(clock: float) -> bool:
	if not _cut_84ad6e_2:
		_cut_84ad6e_2 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_attention.gd:due")
	var _cut: bool
	return _cut
func glance(pic: CampaignMindPicture) -> Array:
	if not _cut_84ad6e_3:
		_cut_84ad6e_3 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_attention.gd:glance")
	var _cut: Array
	return _cut
static func _best(names: PackedStringArray, sal: PackedFloat64Array, n: int) -> PackedInt32Array:
	if not _cut_84ad6e_4:
		_cut_84ad6e_4 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_attention.gd:_best")
	var _cut: PackedInt32Array
	return _cut
func _sal(item: String, novelty: float, threat: float, stake: float, alarm_by: Dictionary, clock: float) -> float:
	if not _cut_84ad6e_5:
		_cut_84ad6e_5 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_attention.gd:_sal")
	var _cut: float
	return _cut
func update_concerns(pic: CampaignMindPicture) -> bool:
	if not _cut_84ad6e_6:
		_cut_84ad6e_6 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_attention.gd:update_concerns")
	var _cut: bool
	return _cut
func next_after(clock: float, concern: bool, alarm: bool) -> float:
	if not _cut_84ad6e_7:
		_cut_84ad6e_7 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_attention.gd:next_after")
	var _cut: float
	return _cut
func delay(mean: float, inits: int, dark: bool, habit_n: int) -> float:
	if not _cut_84ad6e_8:
		_cut_84ad6e_8 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_attention.gd:delay")
	var _cut: float
	return _cut
func attends(item: String) -> bool:
	if not _cut_84ad6e_9:
		_cut_84ad6e_9 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_attention.gd:attends")
	var _cut: bool
	return _cut
func attends_cell(key: int) -> bool:
	if not _cut_84ad6e_10:
		_cut_84ad6e_10 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_attention.gd:attends_cell")
	var _cut: bool
	return _cut
func save() -> Dictionary:
	if not _cut_84ad6e_11:
		_cut_84ad6e_11 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_attention.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_84ad6e_12:
		_cut_84ad6e_12 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_attention.gd:restore")
