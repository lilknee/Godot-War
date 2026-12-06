class_name CampaignMindIntent
extends CampaignMindFaculty


static var _cut_625c69_1: bool = false
static var _cut_625c69_2: bool = false
static var _cut_625c69_3: bool = false
static var _cut_625c69_4: bool = false
static var _cut_625c69_5: bool = false
static var _cut_625c69_6: bool = false
static var _cut_625c69_7: bool = false
static var _cut_625c69_8: bool = false
static var _cut_625c69_9: bool = false
static var _cut_625c69_10: bool = false
static var _cut_625c69_11: bool = false
static var _cut_625c69_12: bool = false
static var _cut_625c69_13: bool = false
static var _cut_625c69_14: bool = false
static var _cut_625c69_15: bool = false
static var _cut_625c69_16: bool = false
static var _cut_625c69_17: bool = false
static var _cut_625c69_18: bool = false
static var _cut_625c69_19: bool = false
static var _cut_625c69_20: bool = false
static var _cut_625c69_21: bool = false
static var _cut_625c69_22: bool = false
static var _cut_625c69_23: bool = false
static var _cut_625c69_24: bool = false
static var _cut_625c69_25: bool = false
static var _cut_625c69_26: bool = false
static var _cut_625c69_27: bool = false
static var _cut_625c69_28: bool = false
static var _cut_625c69_29: bool = false
static var _cut_625c69_30: bool = false
static var _cut_625c69_31: bool = false
static var _cut_625c69_32: bool = false
static var _cut_625c69_33: bool = false
static var _cut_625c69_34: bool = false
static var _cut_625c69_35: bool = false
static var _cut_625c69_36: bool = false
static var _cut_625c69_37: bool = false
static var _cut_625c69_38: bool = false
static var _cut_625c69_39: bool = false
static var _cut_625c69_40: bool = false
static var _cut_625c69_41: bool = false
static var _cut_625c69_42: bool = false
static var _cut_625c69_43: bool = false
static var _cut_625c69_44: bool = false
static var _cut_625c69_45: bool = false
static var _cut_625c69_46: bool = false
static var _cut_625c69_47: bool = false
static var _cut_625c69_48: bool = false
static var _cut_625c69_49: bool = false
static var _cut_625c69_50: bool = false
static var _cut_625c69_51: bool = false
static var _cut_625c69_52: bool = false
static var _cut_625c69_53: bool = false
static var _cut_625c69_54: bool = false
static var _cut_625c69_55: bool = false
static var _cut_625c69_56: bool = false
static var _cut_625c69_57: bool = false
static var _cut_625c69_58: bool = false
static var _cut_625c69_59: bool = false
static var _cut_625c69_60: bool = false
static var _cut_625c69_61: bool = false
static var _cut_625c69_62: bool = false
const PHASES: = ["SHAPE", "FIX", "STRIKE", "EXPLOIT", "RECOVER", "DEFEND"]
const SHAPE_MAX: = 2700.0
const SHAPE_P: = 1800.0
const SHAPE_WANDER: = 0.2
const PROBES: = 2
const PROBED_T: = 1200.0
const FIRST_BY: = 1800.0
const FIX_MAX: = 2400.0
const STRIKE_WAIT: = 1800.0
const RECOVER_MIN: = 1200.0
const RECOVER_MAX: = 3600.0
const RECOVER_BASE: = 1800.0
const RECOVER_LOSS: = 3.0
const RECOVER_ODDS: = 1.4
const DEFEND_IN: = 0.8
const DEFEND_OUT: = 1.0
const WILL_IN: = 0.35
const WILL_OUT: = 0.45
const DEFEND_MEN: = 12.0
const ODDS_TAU: = 600.0
const DEFEND_DWELL: = 900.0
const WILL_ODDS_IN: = 1.2
const WILL_ODDS_OUT: = 1.45
const FOE_K: = 1.25
const NONE_SEEN: = 6.0
const ASSUMED: = CampaignHQ.UNSEEN
const ODDS_CAP: = CampaignHQ.ODDS_ENOUGH
const TOWN_K: = 1.15
const TOWN_PAST: = CampaignGenerals.TOWN_PAST
const OBJ_NEAR: = CampaignHQ.GOAL_PAST * 0.5
const OBJ_FAR: = CampaignHQ.DEEP_PAST * 1.5
const WORTH_REF: = 750.0
const WORTH_K: = 0.25
const WORTH_MAX: = 1.6
const COMPROMISED_K: = 0.8
const OUTNUMBERED_K: = 0.75
const OUT_R: = 900.0
const NOT_STORMED: = ["bypass", "besiege"]
const CITY_WANT: = 2
const CHOKES: = 3
const CHOKE_NEAR: = 1500.0
const CHOKE_AT: = 0.45
const THIRDS: = {"forward": 0.25, "main": 0.5, "reserve": 0.25}
const INCOMES: = ["train", "town", "depot", "ground"]
const HALF_LIGHT: = [5.5, 19.5]
const PROBE_LO: = 0.6
const PROBE_HI: = 1.6
const UNPROBED: = 0.8
const MAIN_BAR: = 1.2
const SOFT_T: = 0.3
const TOP: = 3
const SWITCH_K: = 1.3
const MAIN_DWELL: = 1200.0
const FAIL_SC: = 0.8
const STRIKE_FAIL: = 0.6
const STRIKE_MASS: = 1.5
const FIRST_ODDS: = 1.0
const MASS_HOLD: = 900.0
const MASS_NEAR: = 0.75
static var old_tempo: bool = UserArgs.args.has("--oldmindtempo")
static var old_defend: bool = UserArgs.args.has("--oldminddefend")
static var old_recover: bool = UserArgs.args.has("--oldmindrecover")
const FAILED_T: = 1800.0
const WANT_T: = 900.0
const MAIN_PIN: = 2400.0
const REPIN_T: = 900.0
const HOLD_PIN: = 900.0
const HOLD_AT: = CampaignMindAttention.CONCERN_OPEN
const HOLD_LET: = CampaignMindAttention.CONCERN_CLOSE
const KEEP_OBJ: = -2
const MAIN_WEIGHT: = CampaignGenerals.WEIGHT_MAX
const HOLD_WEIGHT: = CampaignGenerals.WEIGHT_START + 1
const P0: = 0.2
const P_STOCK: = 0.1
const STOCK_HOURS: = 3.0
const P_TAKEN: = 0.2
const P_ABORT: = 0.25
const P_LOSS: = 0.1
const P_WINDOW: = 7200.0
const HOUR: = 3600.0
const REACT: = {&"ground_lost": 60.0, &"new_mass": 120.0, &"op_phase": 45.0}
var phase: = "SHAPE"
var phase_t: = 0.0
var shape_end: = -1.0
var recover_end: = -1.0
var main: = -1
var main_t: = -1.0
var main_dec: = ""
var fix: = -1
var press: = 0.0
var failed: = {}
var ops_seen: = {}
var taken_t: Array = []
var abort_t: Array = []
var men_log: Array = []
var _want: = {}
var _last_main: = -1
var _last_why: = ""
var _spans: = PackedInt32Array()
var _op_key: = 0
var _op_res: = ""
var _tempo_key: = 0
var contact_t: = -1.0
var strikes: = 0
var odds_s: = -1.0
var odds_t: = -1.0
var lost_share: = 0.0
var launched_n: = 0
var main_blow: = false
var income: = {}
var stock_h: = 0.0
var _chokes_of = null
var _chokes_were: = {}
func _init() -> void :
	if not _cut_625c69_1:
		_cut_625c69_1 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_init")
func setup() -> void :
	if not _cut_625c69_2:
		_cut_625c69_2 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:setup")
func on_event(kind: StringName, _data: Dictionary) -> float:
	if not _cut_625c69_3:
		_cut_625c69_3 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:on_event")
	var _cut: float
	return _cut
func propose(pic: CampaignMindPicture) -> Array:
	if not _cut_625c69_4:
		_cut_625c69_4 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:propose")
	var _cut: Array
	return _cut
func review(pic: CampaignMindPicture) -> void :
	if not _cut_625c69_5:
		_cut_625c69_5 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:review")
func expected(pic: CampaignMindPicture) -> bool:
	if not _cut_625c69_6:
		_cut_625c69_6 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:expected")
	var _cut: bool
	return _cut
func score_areas(pic: CampaignMindPicture) -> Dictionary:
	if not _cut_625c69_7:
		_cut_625c69_7 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:score_areas")
	var _cut: Dictionary
	return _cut
func _richest(a: int, b: Dictionary, worths: Dictionary, fate, tw) -> Dictionary:
	if not _cut_625c69_8:
		_cut_625c69_8 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_richest")
	var _cut: Dictionary
	return _cut
func _outnumbered(outn, b: Dictionary) -> bool:
	if not _cut_625c69_9:
		_cut_625c69_9 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_outnumbered")
	var _cut: bool
	return _cut
func _mean_res(probed, res, clock: float) -> float:
	if not _cut_625c69_10:
		_cut_625c69_10 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_mean_res")
	var _cut: float
	return _cut
func _probe_k(a: int, probed, res, mean_res: float, clock: float) -> float:
	if not _cut_625c69_11:
		_cut_625c69_11 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_probe_k")
	var _cut: float
	return _cut
func _probes_ok(clock: float) -> bool:
	if not _cut_625c69_12:
		_cut_625c69_12 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_probes_ok")
	var _cut: bool
	return _cut
static func _probe_t(v) -> float:
	if not _cut_625c69_13:
		_cut_625c69_13 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_probe_t")
	var _cut: float
	return _cut
static func _at(d: Dictionary, a: int, def):
	if not _cut_625c69_14:
		_cut_625c69_14 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_at")
func _town_in(a: int, b: Dictionary) -> int:
	if not _cut_625c69_15:
		_cut_625c69_15 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_town_in")
	var _cut: int
	return _cut
func _phase_step(pic: CampaignMindPicture, _sc: Dictionary) -> void :
	if not _cut_625c69_16:
		_cut_625c69_16 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_phase_step")
func _to(ph: String, why: String, pic: CampaignMindPicture, ratio: float) -> void :
	if not _cut_625c69_17:
		_cut_625c69_17 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_to")
func _shape_len() -> float:
	if not _cut_625c69_18:
		_cut_625c69_18 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_shape_len")
	var _cut: float
	return _cut
func first_by() -> float:
	if not _cut_625c69_19:
		_cut_625c69_19 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:first_by")
	var _cut: float
	return _cut
func blow_t() -> float:
	if not _cut_625c69_20:
		_cut_625c69_20 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:blow_t")
	var _cut: float
	return _cut
func _contact(pic: CampaignMindPicture) -> void :
	if not _cut_625c69_21:
		_cut_625c69_21 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_contact")
func _recover_len() -> float:
	if not _cut_625c69_22:
		_cut_625c69_22 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_recover_len")
	var _cut: float
	return _cut
func _feint_on() -> bool:
	if not _cut_625c69_23:
		_cut_625c69_23 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_feint_on")
	var _cut: bool
	return _cut
func _mains(pic: CampaignMindPicture, sc: Dictionary) -> Array:
	if not _cut_625c69_24:
		_cut_625c69_24 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_mains")
	var _cut: Array
	return _cut
func _first_blow(sc: Dictionary) -> Array:
	if not _cut_625c69_25:
		_cut_625c69_25 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_first_blow")
	var _cut: Array
	return _cut
func _top(sc: Dictionary) -> Array:
	if not _cut_625c69_26:
		_cut_625c69_26 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_top")
	var _cut: Array
	return _cut
func draw(top: Array) -> Dictionary:
	if not _cut_625c69_27:
		_cut_625c69_27 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:draw")
	var _cut: Dictionary
	return _cut
func _rival(sc: Dictionary) -> int:
	if not _cut_625c69_28:
		_cut_625c69_28 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_rival")
	var _cut: int
	return _cut
func _fails(pic: CampaignMindPicture, sc: Dictionary) -> String:
	if not _cut_625c69_29:
		_cut_625c69_29 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_fails")
	var _cut: String
	return _cut
func _taken(_pic: CampaignMindPicture) -> String:
	if not _cut_625c69_30:
		_cut_625c69_30 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_taken")
	var _cut: String
	return _cut
func _ours(k: int, tw) -> bool:
	if not _cut_625c69_31:
		_cut_625c69_31 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_ours")
	var _cut: bool
	return _cut
func _drop(why: String, res: String) -> void :
	if not _cut_625c69_32:
		_cut_625c69_32 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_drop")
func _repin_due(pic: CampaignMindPicture, sc: Dictionary) -> bool:
	if not _cut_625c69_33:
		_cut_625c69_33 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_repin_due")
	var _cut: bool
	return _cut
func main_proposal(pic: CampaignMindPicture, sc: Dictionary, a: int, kind: String) -> CampaignMindProposal:
	if not _cut_625c69_34:
		_cut_625c69_34 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:main_proposal")
	var _cut: CampaignMindProposal
	return _cut
func _main_acts(pic: CampaignMindPicture, sc: Dictionary, a: int, always: = false) -> Array:
	if not _cut_625c69_35:
		_cut_625c69_35 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_main_acts")
	var _cut: Array
	return _cut
func _mass_hold(pic: CampaignMindPicture) -> CampaignMindProposal:
	if not _cut_625c69_36:
		_cut_625c69_36 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_mass_hold")
	var _cut: CampaignMindProposal
	return _cut
func _acts_for(a: int, st: int, weight: int, lean: int, obj: = KEEP_OBJ, always: = false) -> Array:
	if not _cut_625c69_37:
		_cut_625c69_37 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_acts_for")
	var _cut: Array
	return _cut
func _objective_for(a: int, sc: Dictionary) -> int:
	if not _cut_625c69_38:
		_cut_625c69_38 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_objective_for")
	var _cut: int
	return _cut
func _cands(sc: Dictionary) -> Array:
	if not _cut_625c69_39:
		_cut_625c69_39 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_cands")
	var _cut: Array
	return _cut
func _let_go(pic: CampaignMindPicture, a: int, why: String) -> CampaignMindProposal:
	if not _cut_625c69_40:
		_cut_625c69_40 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_let_go")
	var _cut: CampaignMindProposal
	return _cut
func _strays(pic: CampaignMindPicture, chokes: Dictionary) -> Array:
	if not _cut_625c69_41:
		_cut_625c69_41 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_strays")
	var _cut: Array
	return _cut
func _mine(a: int) -> bool:
	if not _cut_625c69_42:
		_cut_625c69_42 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_mine")
	var _cut: bool
	return _cut
func _waiting(key: String) -> bool:
	if not _cut_625c69_43:
		_cut_625c69_43 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_waiting")
	var _cut: bool
	return _cut
func _fix_area(pic: CampaignMindPicture) -> int:
	if not _cut_625c69_44:
		_cut_625c69_44 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_fix_area")
	var _cut: int
	return _cut
func _holds(pic: CampaignMindPicture, chokes: Dictionary, only_chokes: bool) -> Array:
	if not _cut_625c69_45:
		_cut_625c69_45 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_holds")
	var _cut: Array
	return _cut
func _watch_ops(clock: float) -> void :
	if not _cut_625c69_46:
		_cut_625c69_46 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_watch_ops")
func _ended(key: int, rec: Dictionary, clock: float) -> void :
	if not _cut_625c69_47:
		_cut_625c69_47 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_ended")
func _main_best() -> int:
	if not _cut_625c69_48:
		_cut_625c69_48 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_main_best")
	var _cut: int
	return _cut
func incomes(pic: CampaignMindPicture) -> Dictionary:
	if not _cut_625c69_49:
		_cut_625c69_49 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:incomes")
	var _cut: Dictionary
	return _cut
func _pressure(pic: CampaignMindPicture) -> void :
	if not _cut_625c69_50:
		_cut_625c69_50 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_pressure")
func _moved() -> void :
	if not _cut_625c69_51:
		_cut_625c69_51 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_moved")
func _chokes(pic: CampaignMindPicture) -> Dictionary:
	if not _cut_625c69_52:
		_cut_625c69_52 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_chokes")
	var _cut: Dictionary
	return _cut
func half_light(pic: CampaignMindPicture) -> float:
	if not _cut_625c69_53:
		_cut_625c69_53 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:half_light")
	var _cut: float
	return _cut
func _held_list() -> Array:
	if not _cut_625c69_54:
		_cut_625c69_54 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_held_list")
	var _cut: Array
	return _cut
func _city_want(pic: CampaignMindPicture) -> Dictionary:
	if not _cut_625c69_55:
		_cut_625c69_55 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_city_want")
	var _cut: Dictionary
	return _cut
func _post_all(pic: CampaignMindPicture) -> void :
	if not _cut_625c69_56:
		_cut_625c69_56 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_post_all")
func on_answer(_p: CampaignMindProposal, verb: String, args: Dictionary, ans: String) -> void :
	if not _cut_625c69_57:
		_cut_625c69_57 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:on_answer")
func save() -> Dictionary:
	if not _cut_625c69_58:
		_cut_625c69_58 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_625c69_59:
		_cut_625c69_59 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:restore")
static func _dict(v) -> Dictionary:
	if not _cut_625c69_60:
		_cut_625c69_60 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_dict")
	var _cut: Dictionary
	return _cut
static func _arr(v) -> Array:
	if not _cut_625c69_61:
		_cut_625c69_61 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:_arr")
	var _cut: Array
	return _cut
func ai_rows() -> PackedStringArray:
	if not _cut_625c69_62:
		_cut_625c69_62 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_intent.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
