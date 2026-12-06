class_name CampaignIntel
extends CampaignSystem


static var _cut_2df36e_1: bool = false
static var _cut_2df36e_2: bool = false
static var _cut_2df36e_3: bool = false
static var _cut_2df36e_4: bool = false
static var _cut_2df36e_5: bool = false
static var _cut_2df36e_6: bool = false
static var _cut_2df36e_7: bool = false
static var _cut_2df36e_8: bool = false
static var _cut_2df36e_9: bool = false
static var _cut_2df36e_10: bool = false
static var _cut_2df36e_11: bool = false
static var _cut_2df36e_12: bool = false
static var _cut_2df36e_13: bool = false
const DRONE_COST: = 150.0
const DRONE_RANGE: = 6000.0
const DRONE_SECONDS: = 600.0
const DRONE_EYE: = 700.0
const DRONES: = 2
const TOLD_R: = 2500.0
const JAM_R: = 1200.0
const JAM_CHANCE: = 0.3
var drones: Array = []
var _seen_n: = 0
var _talk_said: = {}
const TALK_SAY_GAP: = 1800.0
var told: = 0
var flown: = 0
var jammed: = 0
var _taken_live: = {}
var _live_acc: = 0.0
var battle_told: = 0
func _init() -> void :
	if not _cut_2df36e_1:
		_cut_2df36e_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_intel.gd:_init")
func order(side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_2df36e_2:
		_cut_2df36e_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_intel.gd:order")
	var _cut: Variant
	return _cut
const EVERY: = 2.0
var _acc: = 0.0
func step(dt: float) -> void :
	if not _cut_2df36e_3:
		_cut_2df36e_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_intel.gd:step")
func live(c, delta: float) -> void :
	if not _cut_2df36e_4:
		_cut_2df36e_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_intel.gd:live")
func fold(c, _s: int) -> void :
	if not _cut_2df36e_5:
		_cut_2df36e_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_intel.gd:fold")
func _tell_taken() -> void :
	if not _cut_2df36e_6:
		_cut_2df36e_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_intel.gd:_tell_taken")
func _know(side: int, e: CampaignUnit, by_word: bool) -> void :
	if not _cut_2df36e_7:
		_cut_2df36e_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_intel.gd:_know")
func _jammed(side: int, p: Vector2) -> bool:
	if not _cut_2df36e_8:
		_cut_2df36e_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_intel.gd:_jammed")
	var _cut: bool
	return _cut
func over(side: int, p: Vector2) -> bool:
	if not _cut_2df36e_9:
		_cut_2df36e_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_intel.gd:over")
	var _cut: bool
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_2df36e_10:
		_cut_2df36e_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_intel.gd:publish")
func save() -> Dictionary:
	if not _cut_2df36e_11:
		_cut_2df36e_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_intel.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_2df36e_12:
		_cut_2df36e_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_intel.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_2df36e_13:
		_cut_2df36e_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_intel.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
