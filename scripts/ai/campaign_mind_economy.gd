class_name CampaignMindEconomy
extends CampaignMindFaculty


static var _cut_89732d_1: bool = false
static var _cut_89732d_2: bool = false
static var _cut_89732d_3: bool = false
static var _cut_89732d_4: bool = false
static var _cut_89732d_5: bool = false
static var _cut_89732d_6: bool = false
static var _cut_89732d_7: bool = false
static var _cut_89732d_8: bool = false
static var _cut_89732d_9: bool = false
static var _cut_89732d_10: bool = false
static var _cut_89732d_11: bool = false
static var _cut_89732d_12: bool = false
static var _cut_89732d_13: bool = false
static var _cut_89732d_14: bool = false
static var _cut_89732d_15: bool = false
static var _cut_89732d_16: bool = false
static var _cut_89732d_17: bool = false
static var _cut_89732d_18: bool = false
static var _cut_89732d_19: bool = false
static var _cut_89732d_20: bool = false
const COVER_T: = 600.0
const URGENT: = 0.95
const MECH: = "mech"
const MECH_ASSAULT: = "ifv"
const MECH_RESERVE: = "motor"
const MOTOR_FOR: = ["reserve", "pows", "care", "scout"]
const SPEND_K: = 0.8
const ASSAULT_PHASES: = ["SHAPE", "FIX", "STRIKE", "EXPLOIT"]
const CAPPED_BY: = {"reinforce": "thrust"}
static var old_buy: bool = UserArgs.args.has("--oldmindbuy")
var bought: Array = []
func _init() -> void :
	if not _cut_89732d_1:
		_cut_89732d_1 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:_init")
func setup() -> void :
	if not _cut_89732d_2:
		_cut_89732d_2 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:setup")
func propose(pic: CampaignMindPicture) -> Array:
	if not _cut_89732d_3:
		_cut_89732d_3 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:propose")
	var _cut: Array
	return _cut
func _wants() -> Array:
	if not _cut_89732d_4:
		_cut_89732d_4 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:_wants")
	var _cut: Array
	return _cut
func _plan_short(by: String, def_id: String) -> int:
	if not _cut_89732d_5:
		_cut_89732d_5 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:_plan_short")
	var _cut: int
	return _cut
static func _def_for(fac: String, key: String) -> String:
	if not _cut_89732d_6:
		_cut_89732d_6 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:_def_for")
	var _cut: String
	return _cut
func _spend(eco, pic: CampaignMindPicture) -> Dictionary:
	if not _cut_89732d_7:
		_cut_89732d_7 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:_spend")
	var _cut: Dictionary
	return _cut
func _cannot(eco, def_id: String, urgent: bool) -> String:
	if not _cut_89732d_8:
		_cut_89732d_8 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:_cannot")
	var _cut: String
	return _cut
func _make_room(q: Array) -> int:
	if not _cut_89732d_9:
		_cut_89732d_9 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:_make_room")
	var _cut: int
	return _cut
func _mine_at(e: Dictionary) -> bool:
	if not _cut_89732d_10:
		_cut_89732d_10 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:_mine_at")
	var _cut: bool
	return _cut
func _queued(q: Array, def_id: String) -> int:
	if not _cut_89732d_11:
		_cut_89732d_11 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:_queued")
	var _cut: int
	return _cut
func _covered(def_id: String) -> int:
	if not _cut_89732d_12:
		_cut_89732d_12 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:_covered")
	var _cut: int
	return _cut
func _trim(clock: float) -> void :
	if not _cut_89732d_13:
		_cut_89732d_13 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:_trim")
func _def_id(di: int) -> String:
	if not _cut_89732d_14:
		_cut_89732d_14 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:_def_id")
	var _cut: String
	return _cut
func _def_name(di: int) -> String:
	if not _cut_89732d_15:
		_cut_89732d_15 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:_def_name")
	var _cut: String
	return _cut
func on_answer(_p: CampaignMindProposal, verb: String, args: Dictionary, ans: String) -> void :
	if not _cut_89732d_16:
		_cut_89732d_16 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:on_answer")
func expected(pic: CampaignMindPicture) -> bool:
	if not _cut_89732d_17:
		_cut_89732d_17 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:expected")
	var _cut: bool
	return _cut
func save() -> Dictionary:
	if not _cut_89732d_18:
		_cut_89732d_18 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_89732d_19:
		_cut_89732d_19 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_89732d_20:
		_cut_89732d_20 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_economy.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
