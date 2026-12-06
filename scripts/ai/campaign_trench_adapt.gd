class_name CampaignTrenchAdapt
extends RefCounted


static var _cut_771f36_1: bool = false
static var _cut_771f36_2: bool = false
static var _cut_771f36_3: bool = false
static var _cut_771f36_4: bool = false
static var _cut_771f36_5: bool = false
static var _cut_771f36_6: bool = false
static var _cut_771f36_7: bool = false
static var _cut_771f36_8: bool = false
static var _cut_771f36_9: bool = false
static var _cut_771f36_10: bool = false
static var _cut_771f36_11: bool = false
static var _cut_771f36_12: bool = false
static var _cut_771f36_13: bool = false
static var _cut_771f36_14: bool = false
static var _cut_771f36_15: bool = false
const TICK: = 15.0
const KIT: = DefenceLine.Kit.GUNS | DefenceLine.Kit.WIRE
const TRIES: = 3
var tw: CampaignTrenchWar = null
var war: CampaignWar = null
var breaches: Array = []
var _manned: = {}
var _acc: = 0.0
var block_len: = 70.0
var cut_depth: = 170.0
var man_every: = 90.0
var man_r: = 1300.0
var answer_s: = 5400.0
var answer_after: = 90.0
var ai_lines_max: = 24
var push_r: = 350.0
var push_seen: = 2
var reinforce_n: = 3
var reinforce_every: = 600.0
var reinforce_r: = 2600.0
var _pushed: Array = [{}, {}]
const PUSH_SPAN: = 500.0
var reinforced: = [0, 0]
var drawn: = [0, 0]
var sent: = [0, 0]
func setup(t: CampaignTrenchWar) -> void :
	if not _cut_771f36_1:
		_cut_771f36_1 = true
		print("[demo-cut] res://scripts/ai/campaign_trench_adapt.gd:setup")
func lost(st: Dictionary) -> void :
	if not _cut_771f36_2:
		_cut_771f36_2 = true
		print("[demo-cut] res://scripts/ai/campaign_trench_adapt.gd:lost")
func retaken(st: Dictionary) -> void :
	if not _cut_771f36_3:
		_cut_771f36_3 = true
		print("[demo-cut] res://scripts/ai/campaign_trench_adapt.gd:retaken")
func step(dt: float) -> void :
	if not _cut_771f36_4:
		_cut_771f36_4 = true
		print("[demo-cut] res://scripts/ai/campaign_trench_adapt.gd:step")
func _answer(b: Dictionary) -> void :
	if not _cut_771f36_5:
		_cut_771f36_5 = true
		print("[demo-cut] res://scripts/ai/campaign_trench_adapt.gd:_answer")
func _block(side: int, sh: Dictionary, lost_st: Dictionary) -> bool:
	if not _cut_771f36_6:
		_cut_771f36_6 = true
		print("[demo-cut] res://scripts/ai/campaign_trench_adapt.gd:_block")
	var _cut: bool
	return _cut
func _cut_off(side: int, lost_st: Dictionary) -> bool:
	if not _cut_771f36_7:
		_cut_771f36_7 = true
		print("[demo-cut] res://scripts/ai/campaign_trench_adapt.gd:_cut_off")
	var _cut: bool
	return _cut
func _draw(side: int, pts: PackedVector2Array, face: Vector2) -> bool:
	if not _cut_771f36_8:
		_cut_771f36_8 = true
		print("[demo-cut] res://scripts/ai/campaign_trench_adapt.gd:_draw")
	var _cut: bool
	return _cut
func man(side: int) -> void :
	if not _cut_771f36_9:
		_cut_771f36_9 = true
		print("[demo-cut] res://scripts/ai/campaign_trench_adapt.gd:man")
func _man_one(st: Dictionary, side: int) -> void :
	if not _cut_771f36_10:
		_cut_771f36_10 = true
		print("[demo-cut] res://scripts/ai/campaign_trench_adapt.gd:_man_one")
func pushes(side: int) -> void :
	if not _cut_771f36_11:
		_cut_771f36_11 = true
		print("[demo-cut] res://scripts/ai/campaign_trench_adapt.gd:pushes")
func _reinforce(side: int, st: Dictionary) -> void :
	if not _cut_771f36_12:
		_cut_771f36_12 = true
		print("[demo-cut] res://scripts/ai/campaign_trench_adapt.gd:_reinforce")
func for_map() -> Array:
	if not _cut_771f36_13:
		_cut_771f36_13 = true
		print("[demo-cut] res://scripts/ai/campaign_trench_adapt.gd:for_map")
	var _cut: Array
	return _cut
func save() -> Dictionary:
	if not _cut_771f36_14:
		_cut_771f36_14 = true
		print("[demo-cut] res://scripts/ai/campaign_trench_adapt.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_771f36_15:
		_cut_771f36_15 = true
		print("[demo-cut] res://scripts/ai/campaign_trench_adapt.gd:restore")
