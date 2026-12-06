class_name CampaignMindReserve
extends CampaignMindFaculty


static var _cut_24c630_1: bool = false
static var _cut_24c630_2: bool = false
static var _cut_24c630_3: bool = false
static var _cut_24c630_4: bool = false
static var _cut_24c630_5: bool = false
static var _cut_24c630_6: bool = false
static var _cut_24c630_7: bool = false
static var _cut_24c630_8: bool = false
static var _cut_24c630_9: bool = false
static var _cut_24c630_10: bool = false
static var _cut_24c630_11: bool = false
static var _cut_24c630_12: bool = false
static var _cut_24c630_13: bool = false
static var _cut_24c630_14: bool = false
static var _cut_24c630_15: bool = false
static var _cut_24c630_16: bool = false
static var _cut_24c630_17: bool = false
static var _cut_24c630_18: bool = false
static var _cut_24c630_19: bool = false
static var _cut_24c630_20: bool = false
static var _cut_24c630_21: bool = false
static var _cut_24c630_22: bool = false
static var _cut_24c630_23: bool = false
static var _cut_24c630_24: bool = false
static var _cut_24c630_25: bool = false
static var _cut_24c630_26: bool = false
static var _cut_24c630_27: bool = false
static var _cut_24c630_28: bool = false
static var _cut_24c630_29: bool = false
static var _cut_24c630_30: bool = false
static var _cut_24c630_31: bool = false
static var _cut_24c630_32: bool = false
static var _cut_24c630_33: bool = false
static var _cut_24c630_34: bool = false
static var _cut_24c630_35: bool = false
static var _cut_24c630_36: bool = false
static var _cut_24c630_37: bool = false
static var _cut_24c630_38: bool = false
static var _cut_24c630_39: bool = false
static var _cut_24c630_40: bool = false
static var _cut_24c630_41: bool = false
static var _cut_24c630_42: bool = false
static var _cut_24c630_43: bool = false
static var _cut_24c630_44: bool = false
static var _cut_24c630_45: bool = false
static var _cut_24c630_46: bool = false
static var _cut_24c630_47: bool = false
static var _cut_24c630_48: bool = false
static var _cut_24c630_49: bool = false
static var _cut_24c630_50: bool = false
static var _cut_24c630_51: bool = false
static var _cut_24c630_52: bool = false
const SHARE: = [0.15, 0.25]
const SHARE_OVER: = 0.12
const THREE_MOST: = [0.3, 0.37]
const FIELD_MIN: = 10
const BACK_NEAR: = 850.0
const BACK_FAR: = 1250.0
const BACK_LEAST: = 400.0
const DEPTH_K: = 0.85
const PLACE_MOVE: = 600.0
const PLACE_DWELL: = 1200.0
const THERE: = 300.0
const ROAD_OVER: = 2000.0
const MOVES: = 8
const COMMIT: = 1.3
const RELEASE: = 0.8
const COMMIT_MIN: = 3
const COMMIT_ODDS: = 2.0
const COMMIT_WINDOW: = 600.0
const COMMIT_REACH: = 4500.0
const PUSH_R: = 600.0
const COMMIT_MAX: = 2400.0
const MAIN_K: = 1.15
const COMMIT_REST: = 900.0
const PUSH_MEN: = 6.0
const ROTATE_T: = 10800.0
const ROTATE_BAR: = 3600.0
const TASK_PAST: = 1800.0
const AREA_KEEP: = 0.6
const ASSUMED: = CampaignHQ.UNSEEN
const MECH_ETA: = 0.9
const TANK_ETA: = 0.95
const EXPLOIT_REACH: = 2000.0
const RETAKE_T: = 1200.0
const RETAKE_UNITS: = 2
const RETAKE_REACH: = 3500.0
const RETAKE_TUBES: = 2
const RETAKE_AMMO: = 0.5
const COMING_R: = 200.0
const LOST_KINDS: = ["stretch_taken", "point"]
const RELIEF_BEHIND: = 200.0
const RELIEF_MOST: = 2
static var old_brigade: bool = UserArgs.args.has("--oldmindbrigade")
var units: = {}
var place: = Vector2.INF
var place_a: = -1
var place_t: = - INF
var back_d: = 1500.0
var lost: Array = []
var commits: Array = []
var retakes: Array = []
var barred: = {}
var rest_until: = - INF
var _owed: Array = []
var share_now: = 0.0
var mobile_n: = 0
var _pts: = {}
var _pts_made: = false
func _init() -> void :
	if not _cut_24c630_1:
		_cut_24c630_1 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_init")
func _sgn() -> float:
	if not _cut_24c630_2:
		_cut_24c630_2 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_sgn")
	var _cut: float
	return _cut
func _mine(u: CampaignUnit) -> bool:
	if not _cut_24c630_3:
		_cut_24c630_3 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_mine")
	var _cut: bool
	return _cut
func on_event(kind: StringName, data: Dictionary) -> float:
	if not _cut_24c630_4:
		_cut_24c630_4 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:on_event")
	var _cut: float
	return _cut
func propose(pic: CampaignMindPicture) -> Array:
	if not _cut_24c630_5:
		_cut_24c630_5 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:propose")
	var _cut: Array
	return _cut
func _tidy(pic: CampaignMindPicture) -> Dictionary:
	if not _cut_24c630_6:
		_cut_24c630_6 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_tidy")
	var _cut: Dictionary
	return _cut
func _let_go(go: Dictionary, what: String, urgency: float) -> CampaignMindProposal:
	if not _cut_24c630_7:
		_cut_24c630_7 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_let_go")
	var _cut: CampaignMindProposal
	return _cut
func _lost_seen(pic: CampaignMindPicture) -> void :
	if not _cut_24c630_8:
		_cut_24c630_8 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_lost_seen")
func _retakes_seen(pic: CampaignMindPicture) -> void :
	if not _cut_24c630_9:
		_cut_24c630_9 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_retakes_seen")
func _place(pic: CampaignMindPicture) -> void :
	if not _cut_24c630_10:
		_cut_24c630_10 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_place")
func _place_for(pic: CampaignMindPicture, d: float) -> Array:
	if not _cut_24c630_11:
		_cut_24c630_11 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_place_for")
	var _cut: Array
	return _cut
func _own(at: Vector2) -> bool:
	if not _cut_24c630_12:
		_cut_24c630_12 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_own")
	var _cut: bool
	return _cut
func _main_area(pic: CampaignMindPicture) -> int:
	if not _cut_24c630_13:
		_cut_24c630_13 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_main_area")
	var _cut: int
	return _cut
var _guess: = -1
const MAIN_SWITCH: = 1.3
func _main_op() -> Dictionary:
	if not _cut_24c630_14:
		_cut_24c630_14 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_main_op")
	var _cut: Dictionary
	return _cut
func _line_y(x: float) -> float:
	if not _cut_24c630_15:
		_cut_24c630_15 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_line_y")
	var _cut: float
	return _cut
func _commit_sector(pic: CampaignMindPicture, out: Array, go: Dictionary) -> bool:
	if not _cut_24c630_16:
		_cut_24c630_16 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_commit_sector")
	var _cut: bool
	return _cut
func _commit_relief(pic: CampaignMindPicture, out: Array, go: Dictionary) -> bool:
	if not _cut_24c630_17:
		_cut_24c630_17 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_commit_relief")
	var _cut: bool
	return _cut
func _commit_exploit(pic: CampaignMindPicture, out: Array, go: Dictionary) -> bool:
	if not _cut_24c630_18:
		_cut_24c630_18 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_commit_exploit")
	var _cut: bool
	return _cut
func _exploit_at(pic: CampaignMindPicture, op: Dictionary) -> Vector2:
	if not _cut_24c630_19:
		_cut_24c630_19 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_exploit_at")
	var _cut: Vector2
	return _cut
func _commit_retake(pic: CampaignMindPicture, out: Array, go: Dictionary) -> bool:
	if not _cut_24c630_20:
		_cut_24c630_20 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_commit_retake")
	var _cut: bool
	return _cut
func _retake_force(pic: CampaignMindPicture, at: Vector2, go: Dictionary, need: int) -> Array:
	if not _cut_24c630_21:
		_cut_24c630_21 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_retake_force")
	var _cut: Array
	return _cut
func _tubes_for(pic: CampaignMindPicture, at: Vector2) -> Array:
	if not _cut_24c630_22:
		_cut_24c630_22 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_tubes_for")
	var _cut: Array
	return _cut
func _eta_k(u: CampaignUnit, at: Vector2) -> float:
	if not _cut_24c630_23:
		_cut_24c630_23 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_eta_k")
	var _cut: float
	return _cut
const NEAR_LOG: = 0.9
func _pick_force(pic: CampaignMindPicture, at: Vector2, go: Dictionary, unseen: float) -> Dictionary:
	if not _cut_24c630_24:
		_cut_24c630_24 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_pick_force")
	var _cut: Dictionary
	return _cut
func _armour(u: CampaignUnit) -> bool:
	if not _cut_24c630_25:
		_cut_24c630_25 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_armour")
	var _cut: bool
	return _cut
func _near_main(pic: CampaignMindPicture, a: int) -> bool:
	if not _cut_24c630_26:
		_cut_24c630_26 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_near_main")
	var _cut: bool
	return _cut
func _review_commits(pic: CampaignMindPicture, out: Array) -> bool:
	if not _cut_24c630_27:
		_cut_24c630_27 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_review_commits")
	var _cut: bool
	return _cut
func _recall(pic: CampaignMindPicture, c: Dictionary, out: Array) -> bool:
	if not _cut_24c630_28:
		_cut_24c630_28 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_recall")
	var _cut: bool
	return _cut
const RENEW: = 1200.0
func _renew(pic: CampaignMindPicture, out: Array, go: Dictionary) -> void :
	if not _cut_24c630_29:
		_cut_24c630_29 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_renew")
func _said_o(c: Dictionary, res: String, n: Dictionary) -> void :
	if not _cut_24c630_30:
		_cut_24c630_30 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_said_o")
func _rest(c: Dictionary, clock: float) -> void :
	if not _cut_24c630_31:
		_cut_24c630_31 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_rest")
func _drop_commit(sent: Array, clock: float) -> void :
	if not _cut_24c630_32:
		_cut_24c630_32 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_drop_commit")
func _form(pic: CampaignMindPicture, out: Array, go: Dictionary, mobile: float, cur: float, di: int) -> void :
	if not _cut_24c630_33:
		_cut_24c630_33 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_form")
func _choose(pic: CampaignMindPicture, go: Dictionary, cur: float, target: float, most: float, mobile: float, 
		di: int) -> Array:
	if not _cut_24c630_34:
		_cut_24c630_34 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_choose")
	var _cut: Array
	return _cut
func _field(u: CampaignUnit) -> bool:
	if not _cut_24c630_35:
		_cut_24c630_35 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_field")
	var _cut: bool
	return _cut
func _free(pic: CampaignMindPicture, u: CampaignUnit) -> bool:
	if not _cut_24c630_36:
		_cut_24c630_36 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_free")
	var _cut: bool
	return _cut
func _keeps_line(u: CampaignUnit) -> bool:
	if not _cut_24c630_37:
		_cut_24c630_37 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_keeps_line")
	var _cut: bool
	return _cut
func _last_holder(pic: CampaignMindPicture, u: CampaignUnit) -> bool:
	if not _cut_24c630_38:
		_cut_24c630_38 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_last_holder")
	var _cut: bool
	return _cut
func _slot_at(i: int) -> Vector2:
	if not _cut_24c630_39:
		_cut_24c630_39 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_slot_at")
	var _cut: Vector2
	return _cut
func _slots_taken() -> Dictionary:
	if not _cut_24c630_40:
		_cut_24c630_40 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_slots_taken")
	var _cut: Dictionary
	return _cut
func _free_slot(taken: Dictionary) -> int:
	if not _cut_24c630_41:
		_cut_24c630_41 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_free_slot")
	var _cut: int
	return _cut
func _move_args(u: CampaignUnit, at: Vector2) -> Dictionary:
	if not _cut_24c630_42:
		_cut_24c630_42 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_move_args")
	var _cut: Dictionary
	return _cut
func _clamp(p: Vector2) -> Vector2:
	if not _cut_24c630_43:
		_cut_24c630_43 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_clamp")
	var _cut: Vector2
	return _cut
func _sector_name(p: Vector2) -> String:
	if not _cut_24c630_44:
		_cut_24c630_44 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_sector_name")
	var _cut: String
	return _cut
func _ids(role: String) -> Array:
	if not _cut_24c630_45:
		_cut_24c630_45 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_ids")
	var _cut: Array
	return _cut
func _ids_of(list: Array) -> Array:
	if not _cut_24c630_46:
		_cut_24c630_46 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:_ids_of")
	var _cut: Array
	return _cut
func on_answer(p: CampaignMindProposal, verb: String, args: Dictionary, ans: String) -> void :
	if not _cut_24c630_47:
		_cut_24c630_47 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:on_answer")
func review(_pic: CampaignMindPicture) -> void :
	if not _cut_24c630_48:
		_cut_24c630_48 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:review")
func expected(_pic: CampaignMindPicture) -> bool:
	if not _cut_24c630_49:
		_cut_24c630_49 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:expected")
	var _cut: bool
	return _cut
func save() -> Dictionary:
	if not _cut_24c630_50:
		_cut_24c630_50 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_24c630_51:
		_cut_24c630_51 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_24c630_52:
		_cut_24c630_52 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reserve.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
