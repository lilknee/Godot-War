class_name CampaignMindScout
extends CampaignMindFaculty


static var _cut_7109da_1: bool = false
static var _cut_7109da_2: bool = false
static var _cut_7109da_3: bool = false
static var _cut_7109da_4: bool = false
static var _cut_7109da_5: bool = false
static var _cut_7109da_6: bool = false
static var _cut_7109da_7: bool = false
static var _cut_7109da_8: bool = false
static var _cut_7109da_9: bool = false
static var _cut_7109da_10: bool = false
static var _cut_7109da_11: bool = false
static var _cut_7109da_12: bool = false
static var _cut_7109da_13: bool = false
static var _cut_7109da_14: bool = false
static var _cut_7109da_15: bool = false
static var _cut_7109da_16: bool = false
static var _cut_7109da_17: bool = false
static var _cut_7109da_18: bool = false
static var _cut_7109da_19: bool = false
static var _cut_7109da_20: bool = false
static var _cut_7109da_21: bool = false
static var _cut_7109da_22: bool = false
static var _cut_7109da_23: bool = false
static var _cut_7109da_24: bool = false
static var _cut_7109da_25: bool = false
static var _cut_7109da_26: bool = false
static var _cut_7109da_27: bool = false
static var _cut_7109da_28: bool = false
static var _cut_7109da_29: bool = false
static var _cut_7109da_30: bool = false
static var _cut_7109da_31: bool = false
static var _cut_7109da_32: bool = false
static var _cut_7109da_33: bool = false
static var _cut_7109da_34: bool = false
static var _cut_7109da_35: bool = false
static var _cut_7109da_36: bool = false
static var _cut_7109da_37: bool = false
static var _cut_7109da_38: bool = false
static var _cut_7109da_39: bool = false
static var _cut_7109da_40: bool = false
static var _cut_7109da_41: bool = false
static var _cut_7109da_42: bool = false
static var _cut_7109da_43: bool = false
static var _cut_7109da_44: bool = false
static var _cut_7109da_45: bool = false
static var _cut_7109da_46: bool = false
static var _cut_7109da_47: bool = false
static var _cut_7109da_48: bool = false
const AXES_MIN: = 2
const AXES_MAX: = 3
const PAIR: = 2
const PAST: = 300.0
const PAIR_GAP: = 120.0
const TRENCH_PAST: = [1.0, 0.5, 0.25]
const LOSS: = 0.2
const HOLD_T: = 300.0
const OUT_MAX: = 1200.0
const CONTACT_R: = 200.0
const BOX_W: = 1200.0
const BOX_NEAR: = 300.0
const BOX_FAR: = 1500.0
const REPROBE_T: = 1800.0
const RETRY_T: = 600.0
const PAIR_FAR: = 1300.0
const KIND_M: = 400.0
const KEEP_LINE: = 2
const MORALE_MIN: = 0.55
const PROBERS: = [CampaignUnit.Kind.RECON, CampaignUnit.Kind.RIFLES, CampaignUnit.Kind.MG, CampaignUnit.Kind.IFV, 
	CampaignUnit.Kind.APC, CampaignUnit.Kind.AT]
const TRIES: = 6
const ROUND_GAP: = 300.0
const STILL_GOOD: = 600.0
const REFRESH_T: = CampaignMindOps.PROBE_AGE - CampaignMindOps.FRESH_MARGIN - HOLD_T
const SEND_MOST: = 2
const DRONE_DEEP: = 500.0
const DRONES_OWN: = 1
const EYE_PAST: = 400.0
const EYE_T: = 300.0
const PLANNED_KEEP: = 150.0
const JAM_R: = CampaignIntel.JAM_R
const HUNT_DEEP: = 1250.0
const HUNT_BEFORE: = 600.0
const ROAD_T: = 1200.0
const ROAD_PAST: = 1500.0
const TOWN_OUT: = 800.0
const WATCH_BACK: = 200.0
const WATCH_STEP: = 100.0
const WATCH_OWN: = 0.9
const WATCH_KEEP: = 0.5
const WATCH_CLEAR: = 80.0
const WATCH_FAR: = 2500.0
const WATCH_T: = 1800.0
const WATCH_RENEW: = 0.5
const WATCH_MOVE: = 600.0
const PLAN_URGENCY: = 0.9
var round_n: = 0
var round_t: = - INF
var axes: Array = []
var wild: = -1
var axis_state: = {}
var tries: = {}
var none_t: = {}
var next_round_t: = 0.0
var probes: = {}
var probed: = {}
var drones: Array = []
var hunted: = {}
var road: = {"i": 0, "t": - INF}
var watch: = {}
var _road_at: = {}
var sent: = 0
var back: = 0
var flown: = 0
var eyes_n: = 0
var hunts: = 0
var road_n: = 0
var watch_n: = 0
var watch_off_n: = 0
var log: Array = []
func _init() -> void :
	if not _cut_7109da_1:
		_cut_7109da_1 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_init")
func propose(pic: CampaignMindPicture) -> Array:
	if not _cut_7109da_2:
		_cut_7109da_2 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:propose")
	var _cut: Array
	return _cut
func _axis_prop(pic: CampaignMindPicture, a: int, drone_busy: bool) -> Dictionary:
	if not _cut_7109da_3:
		_cut_7109da_3 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_axis_prop")
	var _cut: Dictionary
	return _cut
func _probe_prop(pic: CampaignMindPicture, a: int, at: Vector2, yc: float) -> CampaignMindProposal:
	if not _cut_7109da_4:
		_cut_7109da_4 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_probe_prop")
	var _cut: CampaignMindProposal
	return _cut
func _eyes_prop(pic: CampaignMindPicture, a: int, eye: Vector2, yc: float, gated: bool) -> CampaignMindProposal:
	if not _cut_7109da_5:
		_cut_7109da_5 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_eyes_prop")
	var _cut: CampaignMindProposal
	return _cut
func _pair(pic: CampaignMindPicture, a: int, at: Vector2) -> Array:
	if not _cut_7109da_6:
		_cut_7109da_6 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_pair")
	var _cut: Array
	return _cut
func _state(pic: CampaignMindPicture, pr: Dictionary) -> Dictionary:
	if not _cut_7109da_7:
		_cut_7109da_7 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_state")
	var _cut: Dictionary
	return _cut
func _due_back(pr: Dictionary, st: Dictionary, clock: float) -> bool:
	if not _cut_7109da_8:
		_cut_7109da_8 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_due_back")
	var _cut: bool
	return _cut
func _back_prop(pic: CampaignMindPicture, a: int, pr: Dictionary, st: Dictionary) -> CampaignMindProposal:
	if not _cut_7109da_9:
		_cut_7109da_9 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_back_prop")
	var _cut: CampaignMindProposal
	return _cut
func _found(pic: CampaignMindPicture, pr: Dictionary) -> Dictionary:
	if not _cut_7109da_10:
		_cut_7109da_10 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_found")
	var _cut: Dictionary
	return _cut
func _depth_of(pr: Dictionary) -> Vector2:
	if not _cut_7109da_11:
		_cut_7109da_11 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_depth_of")
	var _cut: Vector2
	return _cut
func _drone_prop(pic: CampaignMindPicture, a: int, pr: Dictionary) -> CampaignMindProposal:
	if not _cut_7109da_12:
		_cut_7109da_12 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_drone_prop")
	var _cut: CampaignMindProposal
	return _cut
func _drone_ok(pic: CampaignMindPicture, at: Vector2, planned: = false) -> bool:
	if not _cut_7109da_13:
		_cut_7109da_13 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_drone_ok")
	var _cut: bool
	return _cut
func _jammer_near(pic: CampaignMindPicture, at: Vector2) -> bool:
	if not _cut_7109da_14:
		_cut_7109da_14 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_jammer_near")
	var _cut: bool
	return _cut
func _drones_trim(clock: float) -> void :
	if not _cut_7109da_15:
		_cut_7109da_15 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_drones_trim")
func _hunt_prop(pic: CampaignMindPicture) -> CampaignMindProposal:
	if not _cut_7109da_16:
		_cut_7109da_16 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_hunt_prop")
	var _cut: CampaignMindProposal
	return _cut
func roads(pic: CampaignMindPicture) -> Array:
	if not _cut_7109da_17:
		_cut_7109da_17 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:roads")
	var _cut: Array
	return _cut
static func _along_back(r: PackedVector2Array, back: float) -> Vector2:
	if not _cut_7109da_18:
		_cut_7109da_18 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_along_back")
	var _cut: Vector2
	return _cut
func _road_prop(pic: CampaignMindPicture, rs: Array) -> CampaignMindProposal:
	if not _cut_7109da_19:
		_cut_7109da_19 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_road_prop")
	var _cut: CampaignMindProposal
	return _cut
func _watch_prop(pic: CampaignMindPicture, rs: Array) -> CampaignMindProposal:
	if not _cut_7109da_20:
		_cut_7109da_20 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_watch_prop")
	var _cut: CampaignMindProposal
	return _cut
func _post_at(cross: Vector2) -> Vector2:
	if not _cut_7109da_21:
		_cut_7109da_21 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_post_at")
	var _cut: Vector2
	return _cut
func _watch_off(u: CampaignUnit, why: String) -> CampaignMindProposal:
	if not _cut_7109da_22:
		_cut_7109da_22 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_watch_off")
	var _cut: CampaignMindProposal
	return _cut
func _own(at: Vector2, k: float) -> bool:
	if not _cut_7109da_23:
		_cut_7109da_23 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_own")
	var _cut: bool
	return _cut
func _watcher(pic: CampaignMindPicture, at: Vector2) -> CampaignUnit:
	if not _cut_7109da_24:
		_cut_7109da_24 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_watcher")
	var _cut: CampaignUnit
	return _cut
func _round_due(pic: CampaignMindPicture, clock: float) -> bool:
	if not _cut_7109da_25:
		_cut_7109da_25 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_round_due")
	var _cut: bool
	return _cut
func _rolling() -> bool:
	if not _cut_7109da_26:
		_cut_7109da_26 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_rolling")
	var _cut: bool
	return _cut
func _refresh(clock: float) -> void :
	if not _cut_7109da_27:
		_cut_7109da_27 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_refresh")
func _may_probe(pic: CampaignMindPicture) -> bool:
	if not _cut_7109da_28:
		_cut_7109da_28 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_may_probe")
	var _cut: bool
	return _cut
func _new_round(pic: CampaignMindPicture, clock: float) -> void :
	if not _cut_7109da_29:
		_cut_7109da_29 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_new_round")
func _ranked(pic: CampaignMindPicture) -> Array:
	if not _cut_7109da_30:
		_cut_7109da_30 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_ranked")
	var _cut: Array
	return _cut
func _round_list() -> Array:
	if not _cut_7109da_31:
		_cut_7109da_31 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_round_list")
	var _cut: Array
	return _cut
func on_answer(p: CampaignMindProposal, verb: String, args: Dictionary, ans: String) -> void :
	if not _cut_7109da_32:
		_cut_7109da_32 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:on_answer")
func review(pic: CampaignMindPicture) -> void :
	if not _cut_7109da_33:
		_cut_7109da_33 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:review")
func _close(a: int, pr: Dictionary, st: Dictionary, res: String) -> void :
	if not _cut_7109da_34:
		_cut_7109da_34 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_close")
func _finish(a: int, pr: Dictionary, res: String) -> void :
	if not _cut_7109da_35:
		_cut_7109da_35 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_finish")
func _round_spent() -> bool:
	if not _cut_7109da_36:
		_cut_7109da_36 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_round_spent")
	var _cut: bool
	return _cut
func _post() -> void :
	if not _cut_7109da_37:
		_cut_7109da_37 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_post")
func expected(pic: CampaignMindPicture) -> bool:
	if not _cut_7109da_38:
		_cut_7109da_38 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:expected")
	var _cut: bool
	return _cut
func _mine(id: int) -> CampaignUnit:
	if not _cut_7109da_39:
		_cut_7109da_39 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_mine")
	var _cut: CampaignUnit
	return _cut
func _men(u: CampaignUnit) -> int:
	if not _cut_7109da_40:
		_cut_7109da_40 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_men")
	var _cut: int
	return _cut
func _trench_war() -> bool:
	if not _cut_7109da_41:
		_cut_7109da_41 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_trench_war")
	var _cut: bool
	return _cut
func _back() -> float:
	if not _cut_7109da_42:
		_cut_7109da_42 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_back")
	var _cut: float
	return _cut
func _clamp(p: Vector2) -> Vector2:
	if not _cut_7109da_43:
		_cut_7109da_43 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_clamp")
	var _cut: Vector2
	return _cut
func _sector(p: Vector2) -> String:
	if not _cut_7109da_44:
		_cut_7109da_44 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_sector")
	var _cut: String
	return _cut
func _keys(d: Dictionary) -> Array:
	if not _cut_7109da_45:
		_cut_7109da_45 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:_keys")
	var _cut: Array
	return _cut
func save() -> Dictionary:
	if not _cut_7109da_46:
		_cut_7109da_46 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_7109da_47:
		_cut_7109da_47 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_7109da_48:
		_cut_7109da_48 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_scout.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
