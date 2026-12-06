class_name CampaignMindOps
extends CampaignMindFaculty


static var _cut_8727ae_1: bool = false
static var _cut_8727ae_2: bool = false
static var _cut_8727ae_3: bool = false
static var _cut_8727ae_4: bool = false
static var _cut_8727ae_5: bool = false
static var _cut_8727ae_6: bool = false
static var _cut_8727ae_7: bool = false
static var _cut_8727ae_8: bool = false
static var _cut_8727ae_9: bool = false
static var _cut_8727ae_10: bool = false
static var _cut_8727ae_11: bool = false
static var _cut_8727ae_12: bool = false
static var _cut_8727ae_13: bool = false
static var _cut_8727ae_14: bool = false
static var _cut_8727ae_15: bool = false
static var _cut_8727ae_16: bool = false
static var _cut_8727ae_17: bool = false
static var _cut_8727ae_18: bool = false
static var _cut_8727ae_19: bool = false
static var _cut_8727ae_20: bool = false
static var _cut_8727ae_21: bool = false
static var _cut_8727ae_22: bool = false
static var _cut_8727ae_23: bool = false
static var _cut_8727ae_24: bool = false
static var _cut_8727ae_25: bool = false
static var _cut_8727ae_26: bool = false
static var _cut_8727ae_27: bool = false
static var _cut_8727ae_28: bool = false
static var _cut_8727ae_29: bool = false
static var _cut_8727ae_30: bool = false
static var _cut_8727ae_31: bool = false
static var _cut_8727ae_32: bool = false
static var _cut_8727ae_33: bool = false
static var _cut_8727ae_34: bool = false
static var _cut_8727ae_35: bool = false
static var _cut_8727ae_36: bool = false
static var _cut_8727ae_37: bool = false
static var _cut_8727ae_38: bool = false
static var _cut_8727ae_39: bool = false
static var _cut_8727ae_40: bool = false
static var _cut_8727ae_41: bool = false
static var _cut_8727ae_42: bool = false
static var _cut_8727ae_43: bool = false
static var _cut_8727ae_44: bool = false
static var _cut_8727ae_45: bool = false
static var _cut_8727ae_46: bool = false
static var _cut_8727ae_47: bool = false
static var _cut_8727ae_48: bool = false
static var _cut_8727ae_49: bool = false
static var _cut_8727ae_50: bool = false
static var _cut_8727ae_51: bool = false
static var _cut_8727ae_52: bool = false
static var _cut_8727ae_53: bool = false
static var _cut_8727ae_54: bool = false
static var _cut_8727ae_55: bool = false
static var _cut_8727ae_56: bool = false
static var _cut_8727ae_57: bool = false
static var _cut_8727ae_58: bool = false
static var _cut_8727ae_59: bool = false
static var _cut_8727ae_60: bool = false
static var _cut_8727ae_61: bool = false
const PROBE_AGE: = 1200.0
const PROBES_NEED: = 2
const FRESH_MARGIN: = 150.0
const SHAPE_MAX: = 1800.0
const PROBE_K_MIN: = 0.6
const PROBE_K_MAX: = 1.6
const UNPROBED_K: = 0.8
const RES_FLOOR: = 1.0
const UNSEEN_K: = 0.85
const MAIN_K: = 1.2
const GO_EXTRA: = 480.0
const BARRAGE_LO: = 240.0
const BARRAGE_HI: = 360.0
const TOP: = 3
const SOFTMAX_T: = 0.3
const OP_GAP: = 600.0
const PROBE_ASK_MAX: = 600.0
static var old_probe_ask: bool = UserArgs.args.has("--oldmindprobeask")
const CALL_OFF_K: = 0.5
const CALL_OFF_FIRING: = 0.35
const CALL_OFF_GRACE: = 300.0
const HOLD_GO_LO: = 300.0
const HOLD_GO_HI: = 600.0
const MARK_T: = 150.0
const EV_R: = CampaignMind.GATE_R
const EV_SLACK: = 150.0
const POSTED: = 6
const CANDS_STALE: = 300.0
const PLAN_URGENCY: = 0.9
const RATIO: = 2.5
const RATIO_LINE: = 3.0
const LINE_STAGE: = 3
const COUNTER_K: = 0.75
const LOCAL_R: = 600.0
const RAW_AGE: = 900.0
const NEAR_LOG: = 0.9
const BUILD_MOST: = 4
const PATIENT_T: = 900.0
const PATIENT_FLOOR: = 0.6
const MASS_MOST: = 14
const SEAM_R: = 300.0
const BELT_MEN: = 4.0
const SEAM_FLOOR: = 0.6
const SMOKE_SHORT: = 150.0
const SMOKE_CLEAR: = CampaignSmoke.SCREEN_R + 40.0
const ENG_FAR: = 4000.0
const WIDEN_SHARE: = 0.5
const HOLD_NEAR: = 60.0
const BEATEN_K: = 0.6
const BEATEN_N: = 2
const BEATEN_T: = 10800.0
const STORM_K: = 1.5
const STORM_BARRAGE: = 240.0
const PINCER_TOWN_K: = 1.3
const COMPROMISED_K: = 0.6
const MOVE_GO_LO: = 600.0
const MOVE_GO_HI: = 1200.0
const FLANK_LO: = 400.0
const FLANK_HI: = 700.0
const FLANK_CLEAR: = 700.0
const FLANK_AGE: = 1800.0
const FLANK_GOAL: = 250.0
const FLANK_DEEPER: = [0.0, 200.0, 400.0]
static var mass_on: bool = not UserArgs.args.has("--nomassblow")
const MASS_R: = 300.0
const MASS_R2: = 650.0
const MASS_COME: = 0.5
const MASS_LEAST: = 6.0
const MASS_RATIO: = 2.0
const MASS_RATIO_LINE: = 2.5
const MASS_NO_FIRE: = 1.2
const MASS_FIRE: = 0.3
const MASS_FLOOR: = 1.5
const MASS_SHARE: = 0.6
const MASS_MIN: = 3
const MASS_FAR: = 2400.0
const MASS_SURE: = 1.25
const MASS_AGE: = 600.0
const MASS_GO: = 300.0
const MASS_GO_EXTRA: = 120.0
const MASS_ROLES: = ["mind_reserve", "mind_works"]
var mine: = {}
var shape_since: = -1.0
var last_launch: = - INF
var launches: = 0
var beaten: = {}
var cands_n: = 0
var posted_n: = 0
var log: Array = []
var _last_wait: = ""
var _wait_said: = ""
var _best_m: = 0.0
var _look_n: = [0, 0, 0, 0]
var _plans_seen: Array = []
var _wait_t: = - INF
const WAIT_SAY: = 3600.0
var asked: = {}
var _cands_t: = - INF
var _seams: = {}
var _seams_t: = -1.0
var _mass_note: = ""
var _mass_m: = 0.0
var _fit_n: = 0
var mass_launches: = 0
var _towns: = PackedInt32Array()
var _towns_made: = false
func _init() -> void :
	if not _cut_8727ae_1:
		_cut_8727ae_1 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_init")
func _sgn() -> float:
	if not _cut_8727ae_2:
		_cut_8727ae_2 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_sgn")
	var _cut: float
	return _cut
func propose(pic: CampaignMindPicture) -> Array:
	if not _cut_8727ae_3:
		_cut_8727ae_3 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:propose")
	var _cut: Array
	return _cut
func _post_wait(wait: String, why: String) -> void :
	if not _cut_8727ae_4:
		_cut_8727ae_4 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_post_wait")
func _contact(pic: CampaignMindPicture) -> bool:
	if not _cut_8727ae_5:
		_cut_8727ae_5 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_contact")
	var _cut: bool
	return _cut
func _gate(pic: CampaignMindPicture, hq: CampaignHQ) -> Dictionary:
	if not _cut_8727ae_6:
		_cut_8727ae_6 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_gate")
	var _cut: Dictionary
	return _cut
func _weigh(pic: CampaignMindPicture, hp: Array, cands: Array) -> Array:
	if not _cut_8727ae_7:
		_cut_8727ae_7 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_weigh")
	var _cut: Array
	return _cut
func _probe_k(probed, a: int, mean: float, clock: float) -> float:
	if not _cut_8727ae_8:
		_cut_8727ae_8 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_probe_k")
	var _cut: float
	return _cut
func _mean_res(probed, clock: float) -> float:
	if not _cut_8727ae_9:
		_cut_8727ae_9 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_mean_res")
	var _cut: float
	return _cut
func _fresh_probes(clock: float) -> int:
	if not _cut_8727ae_10:
		_cut_8727ae_10 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_fresh_probes")
	var _cut: int
	return _cut
static func _probe_t(v) -> float:
	if not _cut_8727ae_11:
		_cut_8727ae_11 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_probe_t")
	var _cut: float
	return _cut
static func _probe_res(v) -> float:
	if not _cut_8727ae_12:
		_cut_8727ae_12 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_probe_res")
	var _cut: float
	return _cut
func _habit_k(_areas: Array) -> float:
	if not _cut_8727ae_13:
		_cut_8727ae_13 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_habit_k")
	var _cut: float
	return _cut
func _beaten_n(a: int, clock: float) -> int:
	if not _cut_8727ae_14:
		_cut_8727ae_14 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_beaten_n")
	var _cut: int
	return _cut
func _patience(pic: CampaignMindPicture) -> float:
	if not _cut_8727ae_15:
		_cut_8727ae_15 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_patience")
	var _cut: float
	return _cut
func _storm_at(k: int) -> Vector2:
	if not _cut_8727ae_16:
		_cut_8727ae_16 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_storm_at")
	var _cut: Vector2
	return _cut
func _his_town_in(a: int) -> bool:
	if not _cut_8727ae_17:
		_cut_8727ae_17 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_his_town_in")
	var _cut: bool
	return _cut
func _launch_prop(pic: CampaignMindPicture, hq: CampaignHQ, hp: Array, weighed: Array, gate: Dictionary) -> CampaignMindProposal:
	if not _cut_8727ae_18:
		_cut_8727ae_18 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_launch_prop")
	var _cut: CampaignMindProposal
	return _cut
func _plan_of(pic: CampaignMindPicture, hq: CampaignHQ, hp: Array, e: Dictionary) -> Dictionary:
	if not _cut_8727ae_19:
		_cut_8727ae_19 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_plan_of")
	var _cut: Dictionary
	return _cut
func _build(pic: CampaignMindPicture, hq: CampaignHQ, hp: Array, e: Dictionary, b: Dictionary, weighed: Array, 
		drawn: Dictionary) -> CampaignMindProposal:
	if not _cut_8727ae_20:
		_cut_8727ae_20 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_build")
	var _cut: CampaignMindProposal
	return _cut
func _mass_pool(pic: CampaignMindPicture) -> Array:
	if not _cut_8727ae_21:
		_cut_8727ae_21 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_mass_pool")
	var _cut: Array
	return _cut
func _mass_theirs(pic: CampaignMindPicture, at: Vector2) -> Dictionary:
	if not _cut_8727ae_22:
		_cut_8727ae_22 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_mass_theirs")
	var _cut: Dictionary
	return _cut
func _mass_odds(pic: CampaignMindPicture, force: Array, at: Vector2) -> float:
	if not _cut_8727ae_23:
		_cut_8727ae_23 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_mass_odds")
	var _cut: float
	return _cut
func _mass_prop(pic: CampaignMindPicture, hq: CampaignHQ, hp: Array) -> CampaignMindProposal:
	if not _cut_8727ae_24:
		_cut_8727ae_24 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_mass_prop")
	var _cut: CampaignMindProposal
	return _cut
func _mass_feed(pic: CampaignMindPicture, hq: CampaignHQ, op: Dictionary, m: Dictionary) -> Array:
	if not _cut_8727ae_25:
		_cut_8727ae_25 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_mass_feed")
	var _cut: Array
	return _cut
func _seam(pic: CampaignMindPicture, hp: Array, hq: CampaignHQ, a: int, fire: float, trench_only: = false) -> Dictionary:
	if not _cut_8727ae_26:
		_cut_8727ae_26 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_seam")
	var _cut: Dictionary
	return _cut
func _seam_of(pic: CampaignMindPicture, hp: Array, hq: CampaignHQ, a: int, fire: float, trench_only: bool) -> Dictionary:
	if not _cut_8727ae_27:
		_cut_8727ae_27 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_seam_of")
	var _cut: Dictionary
	return _cut
func _local_odds(pic: CampaignMindPicture, force: Array, at: Vector2, a: int) -> Dictionary:
	if not _cut_8727ae_28:
		_cut_8727ae_28 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_local_odds")
	var _cut: Dictionary
	return _cut
func _belt_at(pic: CampaignMindPicture, at: Vector2) -> bool:
	if not _cut_8727ae_29:
		_cut_8727ae_29 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_belt_at")
	var _cut: bool
	return _cut
func _smoke_for(aim: Vector2, st_key: String) -> Array:
	if not _cut_8727ae_30:
		_cut_8727ae_30 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_smoke_for")
	var _cut: Array
	return _cut
func _echelon_of(a: int) -> String:
	if not _cut_8727ae_31:
		_cut_8727ae_31 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_echelon_of")
	var _cut: String
	return _cut
func _order(pic: CampaignMindPicture, ids: Array, ech: String) -> Array:
	if not _cut_8727ae_32:
		_cut_8727ae_32 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_order")
	var _cut: Array
	return _cut
func _flank(pic: CampaignMindPicture, aim: Vector2, st_key: String, units: Array) -> Dictionary:
	if not _cut_8727ae_33:
		_cut_8727ae_33 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_flank")
	var _cut: Dictionary
	return _cut
func _engineer_near(pic: CampaignMindPicture, at: Vector2, skip: Array) -> Array:
	if not _cut_8727ae_34:
		_cut_8727ae_34 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_engineer_near")
	var _cut: Array
	return _cut
func _evidence(pic: CampaignMindPicture, areas: Array, ins: Array) -> Dictionary:
	if not _cut_8727ae_35:
		_cut_8727ae_35 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_evidence")
	var _cut: Dictionary
	return _cut
func _manage(pic: CampaignMindPicture, hq: CampaignHQ, key: int, op: Dictionary) -> CampaignMindProposal:
	if not _cut_8727ae_36:
		_cut_8727ae_36 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_manage")
	var _cut: CampaignMindProposal
	return _cut
func _step_prop(what: String, key: String, op: Dictionary, score: float) -> CampaignMindProposal:
	if not _cut_8727ae_37:
		_cut_8727ae_37 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_step_prop")
	var _cut: CampaignMindProposal
	return _cut
func _widen(pic: CampaignMindPicture, hq: CampaignHQ, key: int, op: Dictionary, m: Dictionary) -> CampaignMindProposal:
	if not _cut_8727ae_38:
		_cut_8727ae_38 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_widen")
	var _cut: CampaignMindProposal
	return _cut
static func _men_near(pic: CampaignMindPicture, p: Vector2, r: float, age: float) -> Dictionary:
	if not _cut_8727ae_39:
		_cut_8727ae_39 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_men_near")
	var _cut: Dictionary
	return _cut
func _near_of(p: Vector2, pts: Array) -> float:
	if not _cut_8727ae_40:
		_cut_8727ae_40 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_near_of")
	var _cut: float
	return _cut
func _clamp(p: Vector2) -> Vector2:
	if not _cut_8727ae_41:
		_cut_8727ae_41 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_clamp")
	var _cut: Vector2
	return _cut
func _compromised(op: Dictionary, clock: float) -> bool:
	if not _cut_8727ae_42:
		_cut_8727ae_42 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_compromised")
	var _cut: bool
	return _cut
func _has_engineer(hq: CampaignHQ, op: Dictionary) -> bool:
	if not _cut_8727ae_43:
		_cut_8727ae_43 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_has_engineer")
	var _cut: bool
	return _cut
func _mark(what: String, key: String, pic: CampaignMindPicture, at: Vector2, op_key: int) -> CampaignMindProposal:
	if not _cut_8727ae_44:
		_cut_8727ae_44 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_mark")
	var _cut: CampaignMindProposal
	return _cut
func _odds_now(pic: CampaignMindPicture, hq: CampaignHQ, op: Dictionary, m: Dictionary) -> float:
	if not _cut_8727ae_45:
		_cut_8727ae_45 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_odds_now")
	var _cut: float
	return _cut
func on_answer(p: CampaignMindProposal, verb: String, args: Dictionary, ans: String) -> void :
	if not _cut_8727ae_46:
		_cut_8727ae_46 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:on_answer")
func review(pic: CampaignMindPicture) -> void :
	if not _cut_8727ae_47:
		_cut_8727ae_47 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:review")
func _outcome(m: Dictionary, res: String) -> void :
	if not _cut_8727ae_48:
		_cut_8727ae_48 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_outcome")
func on_event(kind: StringName, data: Dictionary) -> float:
	if not _cut_8727ae_49:
		_cut_8727ae_49 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:on_event")
	var _cut: float
	return _cut
func _post_cands(weighed: Array) -> void :
	if not _cut_8727ae_50:
		_cut_8727ae_50 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_post_cands")
func _post_state(hq: CampaignHQ) -> void :
	if not _cut_8727ae_51:
		_cut_8727ae_51 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_post_state")
func expected(pic: CampaignMindPicture) -> bool:
	if not _cut_8727ae_52:
		_cut_8727ae_52 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:expected")
	var _cut: bool
	return _cut
func _op(hq: CampaignHQ, key: int) -> Dictionary:
	if not _cut_8727ae_53:
		_cut_8727ae_53 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_op")
	var _cut: Dictionary
	return _cut
func _label(hp: Array, c: Dictionary) -> String:
	if not _cut_8727ae_54:
		_cut_8727ae_54 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_label")
	var _cut: String
	return _cut
func _sector(p: Vector2) -> String:
	if not _cut_8727ae_55:
		_cut_8727ae_55 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_sector")
	var _cut: String
	return _cut
func _ids(units) -> Array:
	if not _cut_8727ae_56:
		_cut_8727ae_56 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_ids")
	var _cut: Array
	return _cut
func _keys(d: Dictionary) -> Array:
	if not _cut_8727ae_57:
		_cut_8727ae_57 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_keys")
	var _cut: Array
	return _cut
func _stat_bump(k: String) -> void :
	if not _cut_8727ae_58:
		_cut_8727ae_58 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:_stat_bump")
func save() -> Dictionary:
	if not _cut_8727ae_59:
		_cut_8727ae_59 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_8727ae_60:
		_cut_8727ae_60 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_8727ae_61:
		_cut_8727ae_61 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_ops.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
