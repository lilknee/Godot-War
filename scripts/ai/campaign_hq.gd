class_name CampaignHQ
extends RefCounted


static var _cut_dfa8a5_1: bool = false
static var _cut_dfa8a5_2: bool = false
static var _cut_dfa8a5_3: bool = false
static var _cut_dfa8a5_4: bool = false
static var _cut_dfa8a5_5: bool = false
static var _cut_dfa8a5_6: bool = false
static var _cut_dfa8a5_7: bool = false
static var _cut_dfa8a5_8: bool = false
static var _cut_dfa8a5_9: bool = false
static var _cut_dfa8a5_10: bool = false
static var _cut_dfa8a5_11: bool = false
static var _cut_dfa8a5_12: bool = false
static var _cut_dfa8a5_13: bool = false
static var _cut_dfa8a5_14: bool = false
static var _cut_dfa8a5_15: bool = false
static var _cut_dfa8a5_16: bool = false
static var _cut_dfa8a5_17: bool = false
static var _cut_dfa8a5_18: bool = false
static var _cut_dfa8a5_19: bool = false
static var _cut_dfa8a5_20: bool = false
static var _cut_dfa8a5_21: bool = false
static var _cut_dfa8a5_22: bool = false
static var _cut_dfa8a5_23: bool = false
static var _cut_dfa8a5_24: bool = false
static var _cut_dfa8a5_25: bool = false
static var _cut_dfa8a5_26: bool = false
static var _cut_dfa8a5_27: bool = false
static var _cut_dfa8a5_28: bool = false
static var _cut_dfa8a5_29: bool = false
static var _cut_dfa8a5_30: bool = false
static var _cut_dfa8a5_31: bool = false
static var _cut_dfa8a5_32: bool = false
static var _cut_dfa8a5_33: bool = false
static var _cut_dfa8a5_34: bool = false
static var _cut_dfa8a5_35: bool = false
static var _cut_dfa8a5_36: bool = false
static var _cut_dfa8a5_37: bool = false
static var _cut_dfa8a5_38: bool = false
static var _cut_dfa8a5_39: bool = false
static var _cut_dfa8a5_40: bool = false
static var _cut_dfa8a5_41: bool = false
static var _cut_dfa8a5_42: bool = false
static var _cut_dfa8a5_43: bool = false
static var _cut_dfa8a5_44: bool = false
static var _cut_dfa8a5_45: bool = false
static var _cut_dfa8a5_46: bool = false
static var _cut_dfa8a5_47: bool = false
static var _cut_dfa8a5_48: bool = false
static var _cut_dfa8a5_49: bool = false
static var _cut_dfa8a5_50: bool = false
static var _cut_dfa8a5_51: bool = false
static var _cut_dfa8a5_52: bool = false
static var _cut_dfa8a5_53: bool = false
static var _cut_dfa8a5_54: bool = false
static var _cut_dfa8a5_55: bool = false
static var _cut_dfa8a5_56: bool = false
static var _cut_dfa8a5_57: bool = false
static var _cut_dfa8a5_58: bool = false
static var _cut_dfa8a5_59: bool = false
static var _cut_dfa8a5_60: bool = false
static var _cut_dfa8a5_61: bool = false
enum Kind{BREAKTHROUGH, PINCER, COUNTERBLOW}
enum Phase{ASSEMBLE, PREPARE, ASSAULT, EXPLOIT, CONSOLIDATE, DONE}
const KIND_NAME: = ["breakthrough", "pincer", "counterblow"]
const PHASE_NAME: = ["assembling", "barrage", "assault", "exploiting", "consolidating", "done"]
const NAMES: = ["HAMMER", "SPEAR", "ANVIL", "THAW", "BIRCH", "STEPPE", "RAVEN", "FROST", "HARROW", 
	"KESTREL", "IRON GATE", "MILLSTONE", "CROSSBOW", "WINTER ROAD", "LANTERN", "PLOUGH", "FURROW", 
	"BULWARK", "TEMPEST", "SICKLE", "TALON", "BRIDLE", "COMPASS", "HEARTH"]
const THINK_T: = 60.0
const REST_T: = 900.0
const OPS_PER_AREAS: = 5
const ASSEMBLE_MAX: = 1500.0
const BARRAGE_T: = 360.0
const SUPPORT_T: = 180.0
const ASSAULT_MAX: = 1800.0
const EXPLOIT_MAX: = 1500.0
const CONSOLIDATE_T: = 900.0
const START_BACK: = 380.0
const GOAL_PAST: = 220.0
const DEEP_PAST: = 1100.0
const GROUP_MIN: = 4
const ARM_MIN: = 3
const ODDS: = [1.6, 1.3, 2.2, 1.5]
const ODDS_ENOUGH: = 2.5
const TAKE: = 0.6
const ABORT_LOSS: = 0.4
const UNSEEN: = 24.0
const POCKET_WORTH: = 40.0
const BARRAGE_R: = 260.0
const BARRAGE_SUPP: = 0.05
const BARRAGE_MORALE: = 0.004
const BARRAGE_HURT: = 0.0035
var war: CampaignWar = null
var side: = 0
var way: = 0
var ops: Array = []
var next_t: = 0.0
var rest_until: = 0.0
var _seen_last: Array = []
var threatened: = {}
var launched: = 0
var dumps: = 0
var _name_k: = 0
var _looked: = false
var weighed: = {}
func setup(w: CampaignWar, s: int, war_seed: int) -> void :
	if not _cut_dfa8a5_1:
		_cut_dfa8a5_1 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:setup")
func active() -> Dictionary:
	if not _cut_dfa8a5_2:
		_cut_dfa8a5_2 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:active")
	var _cut: Dictionary
	return _cut
func max_ops() -> int:
	if not _cut_dfa8a5_3:
		_cut_dfa8a5_3 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:max_ops")
	var _cut: int
	return _cut
func _running() -> Array:
	if not _cut_dfa8a5_4:
		_cut_dfa8a5_4 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_running")
	var _cut: Array
	return _cut
var struck: = {}
var _notes_t: = -1.0
var _notes_n: = 0
const STRUCK_DIG: = 0.12
const STRUCK_MAX: = 4
func _remember() -> void :
	if not _cut_dfa8a5_5:
		_cut_dfa8a5_5 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_remember")
var _gen = null
func step() -> void :
	if not _cut_dfa8a5_6:
		_cut_dfa8a5_6 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:step")
func _picture() -> Array:
	if not _cut_dfa8a5_7:
		_cut_dfa8a5_7 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_picture")
	var _cut: Array
	return _cut
func _takeable(u: CampaignUnit) -> bool:
	if not _cut_dfa8a5_8:
		_cut_dfa8a5_8 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_takeable")
	var _cut: bool
	return _cut
func _watch_enemy(pic: Array) -> void :
	if not _cut_dfa8a5_9:
		_cut_dfa8a5_9 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_watch_enemy")
func _reinforce(pic: Array, a: int) -> void :
	if not _cut_dfa8a5_10:
		_cut_dfa8a5_10 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_reinforce")
func dig_bonus(a: int) -> float:
	if not _cut_dfa8a5_11:
		_cut_dfa8a5_11 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:dig_bonus")
	var _cut: float
	return _cut
func _plan(pic: Array) -> void :
	if not _cut_dfa8a5_12:
		_cut_dfa8a5_12 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_plan")
func _pick(cands: Array) -> Dictionary:
	if not _cut_dfa8a5_13:
		_cut_dfa8a5_13 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_pick")
	var _cut: Dictionary
	return _cut
func candidates(pic: Array) -> Array:
	if not _cut_dfa8a5_14:
		_cut_dfa8a5_14 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:candidates")
	var _cut: Array
	return _cut
func _enemy_stalled() -> Vector2:
	if not _cut_dfa8a5_15:
		_cut_dfa8a5_15 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_enemy_stalled")
	var _cut: Vector2
	return _cut
func _gather(pic: Array, a: int, want: int, not_from: Array = []) -> Array:
	if not _cut_dfa8a5_16:
		_cut_dfa8a5_16 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_gather")
	var _cut: Array
	return _cut
func _odds(force: Array, pic: Array, areas: Array) -> float:
	if not _cut_dfa8a5_17:
		_cut_dfa8a5_17 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_odds")
	var _cut: float
	return _cut
func _trench_aim(goal: Vector2) -> Vector2:
	if not _cut_dfa8a5_18:
		_cut_dfa8a5_18 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_trench_aim")
	var _cut: Vector2
	return _cut
func _launch(pic: Array, plan: Dictionary, unique: = false) -> void :
	if not _cut_dfa8a5_19:
		_cut_dfa8a5_19 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_launch")
const TOWN_OP: = 0.3
const CUT_OP: = 0.4
func _cut_worth(pic: Array, a: int, k: int) -> float:
	if not _cut_dfa8a5_20:
		_cut_dfa8a5_20 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_cut_worth")
	var _cut: float
	return _cut
func _town_past(pic: Array, a: int) -> int:
	if not _cut_dfa8a5_21:
		_cut_dfa8a5_21 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_town_past")
	var _cut: int
	return _cut
func _fire_in_reach(at: Vector2) -> float:
	if not _cut_dfa8a5_22:
		_cut_dfa8a5_22 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_fire_in_reach")
	var _cut: float
	return _cut
const TOWN_FIRE: = 0.6
const OP_FIRE: = 0.6
const BRING_FAR: = 1200.0
static var small_fire_on: bool = not UserArgs.args.has("--oldopfire")
static var paced_clocks_on: bool = not UserArgs.args.has("--oldopclocks")
func op_fire() -> float:
	if not _cut_dfa8a5_23:
		_cut_dfa8a5_23 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:op_fire")
	var _cut: float
	return _cut
func _clock_pace() -> float:
	if not _cut_dfa8a5_24:
		_cut_dfa8a5_24 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_clock_pace")
	var _cut: float
	return _cut
func _break_in(pic: Array, a: int, k: int) -> Vector2:
	if not _cut_dfa8a5_25:
		_cut_dfa8a5_25 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_break_in")
	var _cut: Vector2
	return _cut
var _tubes: Array = []
var _tubes_on: = false
var _tubes_made: = false
var _cy: = {}
func _tubes_now() -> Array:
	if not _cut_dfa8a5_26:
		_cut_dfa8a5_26 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_tubes_now")
	var _cut: Array
	return _cut
func _contact_at(x: float) -> float:
	if not _cut_dfa8a5_27:
		_cut_dfa8a5_27 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_contact_at")
	var _cut: float
	return _cut
func _fire_plan(at: Vector2) -> Dictionary:
	if not _cut_dfa8a5_28:
		_cut_dfa8a5_28 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_fire_plan")
	var _cut: Dictionary
	return _cut
func _firing_spot(u: CampaignUnit, goal: Vector2) -> Vector2:
	if not _cut_dfa8a5_29:
		_cut_dfa8a5_29 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_firing_spot")
	var _cut: Vector2
	return _cut
func _objective_past(pic: Array, a: int) -> int:
	if not _cut_dfa8a5_30:
		_cut_dfa8a5_30 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_objective_past")
	var _cut: int
	return _cut
const DUMP_NEAR: = 900.0
const DUMP_BACK: = 250.0
func _dump_at(start: Vector2) -> void :
	if not _cut_dfa8a5_31:
		_cut_dfa8a5_31 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_dump_at")
func _group(role: String, units: Array, start: Vector2, goal: Vector2, deep: Vector2) -> Dictionary:
	if not _cut_dfa8a5_32:
		_cut_dfa8a5_32 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_group")
	var _cut: Dictionary
	return _cut
func _spread(i: int) -> Vector2:
	if not _cut_dfa8a5_33:
		_cut_dfa8a5_33 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_spread")
	var _cut: Vector2
	return _cut
const CARRIED: = ["go_t", "barrage_t", "style", "feint_s", "debus", "dec", "aim", "aim2", "widen"]
const GO_SOONEST: = 600.0
const GO_SOONEST_MASS: = 300.0
const BARRAGE_LEAST: = 120.0
const BARRAGE_MOST: = 540.0
func launch(args: Dictionary) -> String:
	if not _cut_dfa8a5_34:
		_cut_dfa8a5_34 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:launch")
	var _cut: String
	return _cut
func op_time(key: int, go_t: = -1.0, barrage_t: = -1.0) -> String:
	if not _cut_dfa8a5_35:
		_cut_dfa8a5_35 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:op_time")
	var _cut: String
	return _cut
func end_op(key: int, why: = "") -> String:
	if not _cut_dfa8a5_36:
		_cut_dfa8a5_36 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:end_op")
	var _cut: String
	return _cut
func op_add(key: int, ids: Array, role: = "reserve") -> String:
	if not _cut_dfa8a5_37:
		_cut_dfa8a5_37 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:op_add")
	var _cut: String
	return _cut
func _op_of(key: int) -> Dictionary:
	if not _cut_dfa8a5_38:
		_cut_dfa8a5_38 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_op_of")
	var _cut: Dictionary
	return _cut
func _key_taken(key: int) -> bool:
	if not _cut_dfa8a5_39:
		_cut_dfa8a5_39 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_key_taken")
	var _cut: bool
	return _cut
func _kind_of(v) -> int:
	if not _cut_dfa8a5_40:
		_cut_dfa8a5_40 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_kind_of")
	var _cut: int
	return _cut
func _units_of(ids) -> Array:
	if not _cut_dfa8a5_41:
		_cut_dfa8a5_41 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_units_of")
	var _cut: Array
	return _cut
func _run(op: Dictionary) -> void :
	if not _cut_dfa8a5_42:
		_cut_dfa8a5_42 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_run")
func _phase(op: Dictionary, p: int) -> void :
	if not _cut_dfa8a5_43:
		_cut_dfa8a5_43 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_phase")
func _alive(op: Dictionary) -> Array:
	if not _cut_dfa8a5_44:
		_cut_dfa8a5_44 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_alive")
	var _cut: Array
	return _cut
func _formed(op: Dictionary) -> float:
	if not _cut_dfa8a5_45:
		_cut_dfa8a5_45 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_formed")
	var _cut: float
	return _cut
func _lost_share(op: Dictionary) -> float:
	if not _cut_dfa8a5_46:
		_cut_dfa8a5_46 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_lost_share")
	var _cut: float
	return _cut
func _taken(op: Dictionary) -> bool:
	if not _cut_dfa8a5_47:
		_cut_dfa8a5_47 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_taken")
	var _cut: bool
	return _cut
func _deep_reached(op: Dictionary) -> bool:
	if not _cut_dfa8a5_48:
		_cut_dfa8a5_48 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_deep_reached")
	var _cut: bool
	return _cut
func _closed(op: Dictionary) -> int:
	if not _cut_dfa8a5_49:
		_cut_dfa8a5_49 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_closed")
	var _cut: int
	return _cut
func _abort(op: Dictionary) -> void :
	if not _cut_dfa8a5_50:
		_cut_dfa8a5_50 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_abort")
func stand_down() -> void :
	if not _cut_dfa8a5_51:
		_cut_dfa8a5_51 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:stand_down")
func _end(op: Dictionary, why: String) -> void :
	if not _cut_dfa8a5_52:
		_cut_dfa8a5_52 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_end")
func _air_at_h_hour(op: Dictionary) -> void :
	if not _cut_dfa8a5_53:
		_cut_dfa8a5_53 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_air_at_h_hour")
func _smoke_at_h_hour(op: Dictionary) -> void :
	if not _cut_dfa8a5_54:
		_cut_dfa8a5_54 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_smoke_at_h_hour")
func _by_road(u: CampaignUnit) -> void :
	if not _cut_dfa8a5_55:
		_cut_dfa8a5_55 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_by_road")
func _want_strip() -> void :
	if not _cut_dfa8a5_56:
		_cut_dfa8a5_56 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_want_strip")
func for_map() -> Array:
	if not _cut_dfa8a5_57:
		_cut_dfa8a5_57 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:for_map")
	var _cut: Array
	return _cut
func _back() -> float:
	if not _cut_dfa8a5_58:
		_cut_dfa8a5_58 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_back")
	var _cut: float
	return _cut
func _by_quiet(pic: Array, a: int) -> Array:
	if not _cut_dfa8a5_59:
		_cut_dfa8a5_59 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_by_quiet")
	var _cut: Array
	return _cut
func _sector_name(p: Vector2) -> String:
	if not _cut_dfa8a5_60:
		_cut_dfa8a5_60 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_sector_name")
	var _cut: String
	return _cut
func _clock(t: float) -> String:
	if not _cut_dfa8a5_61:
		_cut_dfa8a5_61 = true
		print("[demo-cut] res://scripts/ai/campaign_hq.gd:_clock")
	var _cut: String
	return _cut
