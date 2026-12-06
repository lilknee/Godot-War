class_name CampaignMindThrust
extends CampaignMindFaculty


static var _cut_274e3f_1: bool = false
static var _cut_274e3f_2: bool = false
static var _cut_274e3f_3: bool = false
static var _cut_274e3f_4: bool = false
static var _cut_274e3f_5: bool = false
static var _cut_274e3f_6: bool = false
static var _cut_274e3f_7: bool = false
static var _cut_274e3f_8: bool = false
static var _cut_274e3f_9: bool = false
static var _cut_274e3f_10: bool = false
static var _cut_274e3f_11: bool = false
static var _cut_274e3f_12: bool = false
static var _cut_274e3f_13: bool = false
static var _cut_274e3f_14: bool = false
static var _cut_274e3f_15: bool = false
static var _cut_274e3f_16: bool = false
static var _cut_274e3f_17: bool = false
static var _cut_274e3f_18: bool = false
static var _cut_274e3f_19: bool = false
static var _cut_274e3f_20: bool = false
static var _cut_274e3f_21: bool = false
static var _cut_274e3f_22: bool = false
static var _cut_274e3f_23: bool = false
static var _cut_274e3f_24: bool = false
static var _cut_274e3f_25: bool = false
static var _cut_274e3f_26: bool = false
static var _cut_274e3f_27: bool = false
static var _cut_274e3f_28: bool = false
static var _cut_274e3f_29: bool = false
static var _cut_274e3f_30: bool = false
static var _cut_274e3f_31: bool = false
static var _cut_274e3f_32: bool = false
static var _cut_274e3f_33: bool = false
static var _cut_274e3f_34: bool = false
static var _cut_274e3f_35: bool = false
static var _cut_274e3f_36: bool = false
static var _cut_274e3f_37: bool = false
static var _cut_274e3f_38: bool = false
static var _cut_274e3f_39: bool = false
static var _cut_274e3f_40: bool = false
static var _cut_274e3f_41: bool = false
static var _cut_274e3f_42: bool = false
static var _cut_274e3f_43: bool = false
static var _cut_274e3f_44: bool = false
static var _cut_274e3f_45: bool = false
static var _cut_274e3f_46: bool = false
static var _cut_274e3f_47: bool = false
static var _cut_274e3f_48: bool = false
static var _cut_274e3f_49: bool = false
static var _cut_274e3f_50: bool = false
static var _cut_274e3f_51: bool = false
static var _cut_274e3f_52: bool = false
static var _cut_274e3f_53: bool = false
static var _cut_274e3f_54: bool = false
static var _cut_274e3f_55: bool = false
static var _cut_274e3f_56: bool = false
const MECH_SHARE: = 0.2
const MECH_MIX: = 0.13
const MOTOR_SHARE: = 1.0 / 3.0
const WANT_MOST: = 2
const STRIKE_PHASES: = ["SHAPE", "FIX", "STRIKE", "EXPLOIT"]
const AT_HEAVY: = 3
const URGENT_LO: = 0.5
const URGENT_HI: = 0.75
const CANNON: = CampaignMindEconomy.MECH_ASSAULT
const MOTOR: = CampaignMindEconomy.MECH_RESERVE
const BELT_STAGE: = 2
const BELT_NEAR: = 400.0
const LANE_BACK: = [0.0, 60.0, 120.0, 180.0]
const FLANK_MOST: = 2
const FLANK_REACH: = 2500.0
const FLANK_HOLD: = 1800.0
const FLANK_REST: = 600.0
const TASK_SLACK: = 600.0
const HOLD_ROLE: = "mech"
const FLANK_DEEPER: = [0.0, 200.0, 400.0]
const CLOSED: = ["running", "gap", "recover", "defend", "contact", "none"]
const FLANK_PHASES: = ["SHAPE", "FIX", "STRIKE"]
const PLAN_URGENCY: = 0.9
const THRUST_MIN: = 2
const ARMOUR_SHARE: = 0.6
const AT_LOW: = 1
const AT_K: = 6.0
const AXIS_AGE: = 1200.0
const INF_MOST: = 6
const GO_EXTRA: = 300.0
const BARRAGE_SPAN: = 60.0
const THRUST_PHASES: = ["SHAPE", "FIX", "STRIKE", "EXPLOIT"]
const CALL_OFF_K: = CampaignMindOps.CALL_OFF_K
const CALL_OFF_GRACE: = CampaignMindOps.CALL_OFF_GRACE
const ON_FOOT_R: = 300.0
const AT_FOOT: = 2
const TOWN_R: = 150.0
const CITY_R: = 250.0
const RPG_MEN: = 2.0
const RIDE_KEEP: = 25.0
const RIDE_FRESH: = 60.0
const FIT_MORALE: = 0.55
const FIT_AMMO: = 0.5
var holds: = {}
var rest: = {}
var mine: = {}
var last_launch: = - INF
var launches: = 0
var urgent_on: = false
var notes: Array = []
var _riding: = {}
var _flank_ids: = {}
var _hold_a: = -1
var _pts: = {}
var _pts_t: = - INF
var _posted: = ""
var _towns: = PackedInt32Array()
var _towns_made: = false
func _init() -> void :
	if not _cut_274e3f_1:
		_cut_274e3f_1 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_init")
func _sgn() -> float:
	if not _cut_274e3f_2:
		_cut_274e3f_2 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_sgn")
	var _cut: float
	return _cut
func propose(pic: CampaignMindPicture) -> Array:
	if not _cut_274e3f_3:
		_cut_274e3f_3 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:propose")
	var _cut: Array
	return _cut
func _mech_of(pic: CampaignMindPicture) -> Array:
	if not _cut_274e3f_4:
		_cut_274e3f_4 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_mech_of")
	var _cut: Array
	return _cut
func _wants(pic: CampaignMindPicture, phase: String, mech: Array) -> Dictionary:
	if not _cut_274e3f_5:
		_cut_274e3f_5 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_wants")
	var _cut: Dictionary
	return _cut
func _at_on_axis(pic: CampaignMindPicture) -> int:
	if not _cut_274e3f_6:
		_cut_274e3f_6 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_at_on_axis")
	var _cut: int
	return _cut
func _axis() -> int:
	if not _cut_274e3f_7:
		_cut_274e3f_7 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_axis")
	var _cut: int
	return _cut
static func _def_id(u: CampaignUnit) -> String:
	if not _cut_274e3f_8:
		_cut_274e3f_8 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_def_id")
	var _cut: String
	return _cut
func _echelons(pic: CampaignMindPicture, hq: CampaignHQ, tw: CampaignTrenchWar) -> Dictionary:
	if not _cut_274e3f_9:
		_cut_274e3f_9 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_echelons")
	var _cut: Dictionary
	return _cut
func _focus(hq: CampaignHQ) -> Dictionary:
	if not _cut_274e3f_10:
		_cut_274e3f_10 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_focus")
	var _cut: Dictionary
	return _cut
func _belts_by_area(pic: CampaignMindPicture) -> Dictionary:
	if not _cut_274e3f_11:
		_cut_274e3f_11 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_belts_by_area")
	var _cut: Dictionary
	return _cut
func _likely_aim(pic: CampaignMindPicture, tw: CampaignTrenchWar, a: int) -> Vector2:
	if not _cut_274e3f_12:
		_cut_274e3f_12 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_likely_aim")
	var _cut: Vector2
	return _cut
func _lane_at(aim: Vector2) -> bool:
	if not _cut_274e3f_13:
		_cut_274e3f_13 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_lane_at")
	var _cut: bool
	return _cut
func _belted(pic: CampaignMindPicture, tw: CampaignTrenchWar, at: Vector2) -> bool:
	if not _cut_274e3f_14:
		_cut_274e3f_14 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_belted")
	var _cut: bool
	return _cut
func _town_axis(pic: CampaignMindPicture, a: int) -> bool:
	if not _cut_274e3f_15:
		_cut_274e3f_15 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_town_axis")
	var _cut: bool
	return _cut
func _points(pic: CampaignMindPicture, a: int) -> PackedVector2Array:
	if not _cut_274e3f_16:
		_cut_274e3f_16 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_points")
	var _cut: PackedVector2Array
	return _cut
func _on_foot(pic: CampaignMindPicture, hq: CampaignHQ, mech: Array) -> Dictionary:
	if not _cut_274e3f_17:
		_cut_274e3f_17 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_on_foot")
	var _cut: Dictionary
	return _cut
func _op_goals(hq: CampaignHQ) -> Dictionary:
	if not _cut_274e3f_18:
		_cut_274e3f_18 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_op_goals")
	var _cut: Dictionary
	return _cut
func _blocks_near(p: Vector2) -> bool:
	if not _cut_274e3f_19:
		_cut_274e3f_19 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_blocks_near")
	var _cut: bool
	return _cut
func _at_units(pic: CampaignMindPicture, p: Vector2, r: float) -> int:
	if not _cut_274e3f_20:
		_cut_274e3f_20 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_at_units")
	var _cut: int
	return _cut
static func _is_at(f: Dictionary) -> bool:
	if not _cut_274e3f_21:
		_cut_274e3f_21 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_is_at")
	var _cut: bool
	return _cut
func _flank_props(pic: CampaignMindPicture, phase: String, mech: Array) -> Array:
	if not _cut_274e3f_22:
		_cut_274e3f_22 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_flank_props")
	var _cut: Array
	return _cut
func _holds_ok() -> bool:
	if not _cut_274e3f_23:
		_cut_274e3f_23 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_holds_ok")
	var _cut: bool
	return _cut
func _flank_open(phase: String) -> bool:
	if not _cut_274e3f_24:
		_cut_274e3f_24 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_flank_open")
	var _cut: bool
	return _cut
func _next_area() -> int:
	if not _cut_274e3f_25:
		_cut_274e3f_25 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_next_area")
	var _cut: int
	return _cut
func _free(pic: CampaignMindPicture, u: CampaignUnit) -> bool:
	if not _cut_274e3f_26:
		_cut_274e3f_26 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_free")
	var _cut: bool
	return _cut
func _free_cheap(u: CampaignUnit) -> bool:
	if not _cut_274e3f_27:
		_cut_274e3f_27 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_free_cheap")
	var _cut: bool
	return _cut
func _last_on_point(pic: CampaignMindPicture, u: CampaignUnit) -> bool:
	if not _cut_274e3f_28:
		_cut_274e3f_28 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_last_on_point")
	var _cut: bool
	return _cut
func _fit(u: CampaignUnit) -> bool:
	if not _cut_274e3f_29:
		_cut_274e3f_29 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_fit")
	var _cut: bool
	return _cut
func _mine(u: CampaignUnit) -> bool:
	if not _cut_274e3f_30:
		_cut_274e3f_30 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_mine")
	var _cut: bool
	return _cut
func _holds_line(u: CampaignUnit) -> bool:
	if not _cut_274e3f_31:
		_cut_274e3f_31 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_holds_line")
	var _cut: bool
	return _cut
func _in_town(p: Vector2) -> bool:
	if not _cut_274e3f_32:
		_cut_274e3f_32 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_in_town")
	var _cut: bool
	return _cut
func _uses(hq: CampaignHQ, mech: Array) -> Dictionary:
	if not _cut_274e3f_33:
		_cut_274e3f_33 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_uses")
	var _cut: Dictionary
	return _cut
func _thrust_prop(pic: CampaignMindPicture, hq: CampaignHQ, tw: CampaignTrenchWar, phase: String) -> CampaignMindProposal:
	if not _cut_274e3f_34:
		_cut_274e3f_34 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_thrust_prop")
	var _cut: CampaignMindProposal
	return _cut
func _thrust_plan(pic: CampaignMindPicture, tw: CampaignTrenchWar, ops: CampaignMindOps, a: int, armour: Array, 
		inf: Array) -> Dictionary:
	if not _cut_274e3f_35:
		_cut_274e3f_35 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_thrust_plan")
	var _cut: Dictionary
	return _cut
func _build(pic: CampaignMindPicture, plan: Dictionary) -> CampaignMindProposal:
	if not _cut_274e3f_36:
		_cut_274e3f_36 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_build")
	var _cut: CampaignMindProposal
	return _cut
func _assembly(pic: CampaignMindPicture, aim: Vector2) -> Dictionary:
	if not _cut_274e3f_37:
		_cut_274e3f_37 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_assembly")
	var _cut: Dictionary
	return _cut
func _manage(pic: CampaignMindPicture, hq: CampaignHQ) -> CampaignMindProposal:
	if not _cut_274e3f_38:
		_cut_274e3f_38 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_manage")
	var _cut: CampaignMindProposal
	return _cut
func riding_hit(p: CampaignMindProposal) -> int:
	if not _cut_274e3f_39:
		_cut_274e3f_39 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:riding_hit")
	var _cut: int
	return _cut
func _riding_now(clock: float) -> Dictionary:
	if not _cut_274e3f_40:
		_cut_274e3f_40 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_riding_now")
	var _cut: Dictionary
	return _cut
func _journal_posts(pic: CampaignMindPicture, want: Dictionary, ech: Dictionary, foot: Dictionary, mech: Array) -> void :
	if not _cut_274e3f_41:
		_cut_274e3f_41 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_journal_posts")
func on_answer(p: CampaignMindProposal, verb: String, args: Dictionary, ans: String) -> void :
	if not _cut_274e3f_42:
		_cut_274e3f_42 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:on_answer")
func review(pic: CampaignMindPicture) -> void :
	if not _cut_274e3f_43:
		_cut_274e3f_43 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:review")
func _outcome(m: Dictionary, res: String) -> void :
	if not _cut_274e3f_44:
		_cut_274e3f_44 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_outcome")
func on_event(kind: StringName, data: Dictionary) -> float:
	if not _cut_274e3f_45:
		_cut_274e3f_45 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:on_event")
	var _cut: float
	return _cut
func expected(pic: CampaignMindPicture) -> bool:
	if not _cut_274e3f_46:
		_cut_274e3f_46 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:expected")
	var _cut: bool
	return _cut
func _trench() -> CampaignTrenchWar:
	if not _cut_274e3f_47:
		_cut_274e3f_47 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_trench")
	var _cut: CampaignTrenchWar
	return _cut
func _ops() -> CampaignMindOps:
	if not _cut_274e3f_48:
		_cut_274e3f_48 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_ops")
	var _cut: CampaignMindOps
	return _cut
func _town_sectors() -> PackedInt32Array:
	if not _cut_274e3f_49:
		_cut_274e3f_49 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_town_sectors")
	var _cut: PackedInt32Array
	return _cut
func _op(hq: CampaignHQ, key: int) -> Dictionary:
	if not _cut_274e3f_50:
		_cut_274e3f_50 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_op")
	var _cut: Dictionary
	return _cut
func _sector(p) -> String:
	if not _cut_274e3f_51:
		_cut_274e3f_51 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_sector")
	var _cut: String
	return _cut
func _clamp(p: Vector2) -> Vector2:
	if not _cut_274e3f_52:
		_cut_274e3f_52 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_clamp")
	var _cut: Vector2
	return _cut
func _keys(d: Dictionary) -> Array:
	if not _cut_274e3f_53:
		_cut_274e3f_53 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:_keys")
	var _cut: Array
	return _cut
func save() -> Dictionary:
	if not _cut_274e3f_54:
		_cut_274e3f_54 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_274e3f_55:
		_cut_274e3f_55 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_274e3f_56:
		_cut_274e3f_56 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_thrust.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
