class_name CampaignMindCare
extends CampaignMindFaculty


static var _cut_e53c96_1: bool = false
static var _cut_e53c96_2: bool = false
static var _cut_e53c96_3: bool = false
static var _cut_e53c96_4: bool = false
static var _cut_e53c96_5: bool = false
static var _cut_e53c96_6: bool = false
static var _cut_e53c96_7: bool = false
static var _cut_e53c96_8: bool = false
static var _cut_e53c96_9: bool = false
static var _cut_e53c96_10: bool = false
static var _cut_e53c96_11: bool = false
static var _cut_e53c96_12: bool = false
static var _cut_e53c96_13: bool = false
static var _cut_e53c96_14: bool = false
static var _cut_e53c96_15: bool = false
static var _cut_e53c96_16: bool = false
static var _cut_e53c96_17: bool = false
static var _cut_e53c96_18: bool = false
static var _cut_e53c96_19: bool = false
static var _cut_e53c96_20: bool = false
static var _cut_e53c96_21: bool = false
static var _cut_e53c96_22: bool = false
static var _cut_e53c96_23: bool = false
static var _cut_e53c96_24: bool = false
static var _cut_e53c96_25: bool = false
static var _cut_e53c96_26: bool = false
static var _cut_e53c96_27: bool = false
static var _cut_e53c96_28: bool = false
static var _cut_e53c96_29: bool = false
static var _cut_e53c96_30: bool = false
static var _cut_e53c96_31: bool = false
static var _cut_e53c96_32: bool = false
static var _cut_e53c96_33: bool = false
static var _cut_e53c96_34: bool = false
static var _cut_e53c96_35: bool = false
static var _cut_e53c96_36: bool = false
const PULL_STRENGTH: = 0.4
const BACK_STRENGTH: = 0.7
const PULL_AMMO: = 0.2
const BACK_AMMO: = 0.6
const PULL_MORALE: = 0.45
const BACK_MORALE: = 0.65
const CAP_SHORT: = 0.05
const MORALE_GAP: = 0.08
const NEAR: = 600.0
const NEAR_AGE: = 300.0
const CLOSE_T: = 60.0
const DIRE_MORALE: = 0.3
const DIRE_STRENGTH: = 0.25
const DIRE_AMMO: = 0.08
const REST_MIN: = 240.0
const REST_MAX: = 1800.0
const REST_BAR: = 3600.0
const TASK_PAST: = 900.0
const PULLS: = 4
const END_LOSS: = 0.25
const END_ODDS: = 0.8
const ASSUMED: = CampaignHQ.UNSEEN
const SHORT_OF: = 140.0
const ROT_SHARE: = 0.7
const ROT_MORALE: = 0.45
const FRESH_SHARE: = 0.8
const FRESH_MORALE: = 0.65
const FRESH_AMMO: = 0.6
const ROT_REACH: = 2500.0
const ROT_T: = 1800.0
const ROT_THERE: = 60.0
const POCKET_AMMO: = 0.3
const PINS_K: = 3.0
const PINS_R: = 1000.0
const STAGES: = 2
const HELD: = 0.35
const DELAY_K: = 6.0
const DELAY_BOUND: = 300.0
const FIGHT_R: = 600.0
var pulled: = {}
var spent: = {}
var barred: = {}
var ended: = {}
var pulls_n: = 0
var backs_n: = 0
var gone_n: = 0
var reliefs: = {}
var relieved: = {}
var delays: = {}
var delayed: = {}
var rot_n: = 0
var out_n: = 0
var delay_n: = 0
const NO_SAFE_T: = 300.0
var _no_safe: = {}
const RELIEVED_BAR: = 3600.0
const DELAY_HOLD: = 600.0
const DELAY_AGAIN: = 1800.0
static var old_delay: bool = UserArgs.args.has("--oldminddelay")
var _owed: Array = []
var _pts: = {}
var _pts_made: = false
var _mp: = {}
var _mp_on: = false
func _init() -> void :
	if not _cut_e53c96_1:
		_cut_e53c96_1 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_init")
func _mine(u: CampaignUnit) -> bool:
	if not _cut_e53c96_2:
		_cut_e53c96_2 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_mine")
	var _cut: bool
	return _cut
func on_event(kind: StringName, _data: Dictionary) -> float:
	if not _cut_e53c96_3:
		_cut_e53c96_3 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:on_event")
	var _cut: float
	return _cut
func propose(pic: CampaignMindPicture) -> Array:
	if not _cut_e53c96_4:
		_cut_e53c96_4 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:propose")
	var _cut: Array
	return _cut
func _rested(pic: CampaignMindPicture, mo, out: Array) -> void :
	if not _cut_e53c96_5:
		_cut_e53c96_5 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_rested")
func _fit(pic: CampaignMindPicture, u: CampaignUnit, why: Array) -> bool:
	if not _cut_e53c96_6:
		_cut_e53c96_6 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_fit")
	var _cut: bool
	return _cut
func _back_morale(pic: CampaignMindPicture) -> float:
	if not _cut_e53c96_7:
		_cut_e53c96_7 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_back_morale")
	var _cut: float
	return _cut
func _share(u: CampaignUnit) -> float:
	if not _cut_e53c96_8:
		_cut_e53c96_8 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_share")
	var _cut: float
	return _cut
func _pull(pic: CampaignMindPicture, mo, out: Array) -> void :
	if not _cut_e53c96_9:
		_cut_e53c96_9 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_pull")
func _may_pull(pic: CampaignMindPicture, u: CampaignUnit, mo) -> bool:
	if not _cut_e53c96_10:
		_cut_e53c96_10 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_may_pull")
	var _cut: bool
	return _cut
func _may_pull_now(_pic: CampaignMindPicture, u: CampaignUnit, mo) -> bool:
	if not _cut_e53c96_11:
		_cut_e53c96_11 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_may_pull_now")
	var _cut: bool
	return _cut
func _in_line(u: CampaignUnit) -> bool:
	if not _cut_e53c96_12:
		_cut_e53c96_12 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_in_line")
	var _cut: bool
	return _cut
func _holds(pic: CampaignMindPicture, u: CampaignUnit) -> bool:
	if not _cut_e53c96_13:
		_cut_e53c96_13 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_holds")
	var _cut: bool
	return _cut
func _last_holder(pic: CampaignMindPicture, u: CampaignUnit) -> bool:
	if not _cut_e53c96_14:
		_cut_e53c96_14 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_last_holder")
	var _cut: bool
	return _cut
func _rotate(pic: CampaignMindPicture, out: Array) -> void :
	if not _cut_e53c96_15:
		_cut_e53c96_15 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_rotate")
func _fresh_for(pic: CampaignMindPicture, w: CampaignUnit) -> CampaignUnit:
	if not _cut_e53c96_16:
		_cut_e53c96_16 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_fresh_for")
	var _cut: CampaignUnit
	return _cut
func _reliefs(pic: CampaignMindPicture, mo, out: Array) -> void :
	if not _cut_e53c96_17:
		_cut_e53c96_17 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_reliefs")
func _pocket(pic: CampaignMindPicture, mo, out: Array) -> void :
	if not _cut_e53c96_18:
		_cut_e53c96_18 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_pocket")
func _pins(pic: CampaignMindPicture, k: int) -> float:
	if not _cut_e53c96_19:
		_cut_e53c96_19 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_pins")
	var _cut: float
	return _cut
func _joined(p: Vector2) -> Vector2:
	if not _cut_e53c96_20:
		_cut_e53c96_20 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_joined")
	var _cut: Vector2
	return _cut
func _delay(pic: CampaignMindPicture, out: Array) -> void :
	if not _cut_e53c96_21:
		_cut_e53c96_21 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_delay")
func _delays(pic: CampaignMindPicture, out: Array) -> void :
	if not _cut_e53c96_22:
		_cut_e53c96_22 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_delays")
static func _foe_within(pic: CampaignMindPicture, p: Vector2, r: float, age: float) -> bool:
	if not _cut_e53c96_23:
		_cut_e53c96_23 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_foe_within")
	var _cut: bool
	return _cut
func _sector_name(p: Vector2) -> String:
	if not _cut_e53c96_24:
		_cut_e53c96_24 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_sector_name")
	var _cut: String
	return _cut
func _clamp(p: Vector2) -> Vector2:
	if not _cut_e53c96_25:
		_cut_e53c96_25 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_clamp")
	var _cut: Vector2
	return _cut
func _end_ops(pic: CampaignMindPicture, out: Array) -> void :
	if not _cut_e53c96_26:
		_cut_e53c96_26 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_end_ops")
func _blocked(pic: CampaignMindPicture, h: CampaignHQ, op: Dictionary) -> bool:
	if not _cut_e53c96_27:
		_cut_e53c96_27 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_blocked")
	var _cut: bool
	return _cut
func _op_odds(pic: CampaignMindPicture, op: Dictionary) -> float:
	if not _cut_e53c96_28:
		_cut_e53c96_28 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_op_odds")
	var _cut: float
	return _cut
func on_answer(p: CampaignMindProposal, verb: String, args: Dictionary, ans: String) -> void :
	if not _cut_e53c96_29:
		_cut_e53c96_29 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:on_answer")
func review(_pic: CampaignMindPicture) -> void :
	if not _cut_e53c96_30:
		_cut_e53c96_30 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:review")
func _o(r: Dictionary, res: String, n: Dictionary) -> void :
	if not _cut_e53c96_31:
		_cut_e53c96_31 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_o")
func _pulled_ids() -> Array:
	if not _cut_e53c96_32:
		_cut_e53c96_32 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:_pulled_ids")
	var _cut: Array
	return _cut
func expected(pic: CampaignMindPicture) -> bool:
	if not _cut_e53c96_33:
		_cut_e53c96_33 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:expected")
	var _cut: bool
	return _cut
func save() -> Dictionary:
	if not _cut_e53c96_34:
		_cut_e53c96_34 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_e53c96_35:
		_cut_e53c96_35 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_e53c96_36:
		_cut_e53c96_36 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_care.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
