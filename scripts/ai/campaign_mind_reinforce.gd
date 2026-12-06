class_name CampaignMindReinforce
extends CampaignMindFaculty


static var _cut_95c1ab_1: bool = false
static var _cut_95c1ab_2: bool = false
static var _cut_95c1ab_3: bool = false
static var _cut_95c1ab_4: bool = false
static var _cut_95c1ab_5: bool = false
static var _cut_95c1ab_6: bool = false
static var _cut_95c1ab_7: bool = false
static var _cut_95c1ab_8: bool = false
static var _cut_95c1ab_9: bool = false
static var _cut_95c1ab_10: bool = false
static var _cut_95c1ab_11: bool = false
static var _cut_95c1ab_12: bool = false
static var _cut_95c1ab_13: bool = false
static var _cut_95c1ab_14: bool = false
static var _cut_95c1ab_15: bool = false
static var _cut_95c1ab_16: bool = false
static var _cut_95c1ab_17: bool = false
static var _cut_95c1ab_18: bool = false
static var _cut_95c1ab_19: bool = false
static var _cut_95c1ab_20: bool = false
static var _cut_95c1ab_21: bool = false
static var _cut_95c1ab_22: bool = false
static var _cut_95c1ab_23: bool = false
static var _cut_95c1ab_24: bool = false
static var _cut_95c1ab_25: bool = false
static var _cut_95c1ab_26: bool = false
static var _cut_95c1ab_27: bool = false
static var _cut_95c1ab_28: bool = false
static var _cut_95c1ab_29: bool = false
static var _cut_95c1ab_30: bool = false
static var _cut_95c1ab_31: bool = false
static var _cut_95c1ab_32: bool = false
static var _cut_95c1ab_33: bool = false
static var _cut_95c1ab_34: bool = false
static var _cut_95c1ab_35: bool = false
static var _cut_95c1ab_36: bool = false
static var _cut_95c1ab_37: bool = false
static var _cut_95c1ab_38: bool = false
static var _cut_95c1ab_39: bool = false
const ETA: = preload("res://scripts/logistics/campaign_eta.gd")
const RELIEF_K: = 1.2
const BULK_T: = CampaignMindPicture.COMING_ETA
const ETA_MOST: = 1200.0
const FAR_MOST: = 2
const SEND_MOST: = 6
const FIGHTS_MOST: = 3
const EXACT_N: = 10
const ROUTES_MOST: = 2
const QUIET_T: = 90.0
const KEEP_T: = 120.0
const REVIEW_T: = 30.0
const SAME_R: = 400.0
const BEHIND_NEAR: = 150.0
const BEHIND_FAR: = 250.0
const BEHIND_STEP: = 50.0
const BEHIND_NEAR_MOST: = 300.0
const BEHIND_MOST: = 700.0
const OWN_K: = CampaignWar.OWN_T
const SPREAD: = Vector2(90.0, 60.0)
const MECH_ETA: = 0.9
const FIT_MORALE: = 0.5
const FIT_AMMO: = 0.4
const SPARE_K: = 0.5
const AREA_KEEP: = 0.5
const LOCAL_R: = 350.0
const LOCAL_MOST: = 2
const ROAD_OVER: = 900.0
const HOLD_T: = 1200.0
const RENEW_T: = 240.0
const RENEW_BY: = 600.0
const GONE_T: = 120.0
const MIN_HOLD: = 600.0
const HELD_MOST: = 2700.0
const ASSOC_R: = CampaignMindPicture.FIGHT_R
const EV_R: = 580.0
const EV_N: = 10
const MECH_DEF: = "ifv"
const MECH_MEN: = 18.0
const WANT_FIGHT: = 2
const WANT_MOST: = 2
const FLANK_IN: = 240.0
const FLANK_EV: = 600.0
const THERE: = 300.0
const ROLE: = "mind_reinforce"
const KINDS: = [CampaignUnit.Kind.RIFLES, CampaignUnit.Kind.MG, CampaignUnit.Kind.AT, CampaignUnit.Kind.TANKS, 
	CampaignUnit.Kind.IFV]
var sent: = {}
var reliefs: Array = []
var sent_n: = 0
var flank_n: = 0
var base_n: = 0
var road_n: = 0
var reliefs_n: = 0
var wants_n: = 0
var _owed: Array = []
var _pts: = {}
var _pts_made: = false
var _nothing: = {}
var _out_keys: = {}
var _out_at: = PackedVector2Array()
var _next_keep: = - INF
var _next_review: = - INF
var _fcells: = {}
var _fcells_t: = - INF
func _init() -> void :
	if not _cut_95c1ab_1:
		_cut_95c1ab_1 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_init")
func _sgn() -> float:
	if not _cut_95c1ab_2:
		_cut_95c1ab_2 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_sgn")
	var _cut: float
	return _cut
func _mine(u: CampaignUnit) -> bool:
	if not _cut_95c1ab_3:
		_cut_95c1ab_3 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_mine")
	var _cut: bool
	return _cut
func wants(pic: CampaignMindPicture) -> bool:
	if not _cut_95c1ab_4:
		_cut_95c1ab_4 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:wants")
	var _cut: bool
	return _cut
func propose(pic: CampaignMindPicture) -> Array:
	if not _cut_95c1ab_5:
		_cut_95c1ab_5 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:propose")
	var _cut: Array
	return _cut
func _open(pic: CampaignMindPicture) -> Array:
	if not _cut_95c1ab_6:
		_cut_95c1ab_6 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_open")
	var _cut: Array
	return _cut
func _ctx(pic: CampaignMindPicture) -> Dictionary:
	if not _cut_95c1ab_7:
		_cut_95c1ab_7 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_ctx")
	var _cut: Dictionary
	return _cut
func _free(pic: CampaignMindPicture, u: CampaignUnit, held: Dictionary, riding: Dictionary) -> bool:
	if not _cut_95c1ab_8:
		_cut_95c1ab_8 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_free")
	var _cut: bool
	return _cut
func _held_by_others(pic: CampaignMindPicture) -> Dictionary:
	if not _cut_95c1ab_9:
		_cut_95c1ab_9 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_held_by_others")
	var _cut: Dictionary
	return _cut
func _to_fight(pic: CampaignMindPicture, goal: Vector2) -> bool:
	if not _cut_95c1ab_10:
		_cut_95c1ab_10 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_to_fight")
	var _cut: bool
	return _cut
func _riding() -> Dictionary:
	if not _cut_95c1ab_11:
		_cut_95c1ab_11 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_riding")
	var _cut: Dictionary
	return _cut
func _keeps_line(u: CampaignUnit) -> bool:
	if not _cut_95c1ab_12:
		_cut_95c1ab_12 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_keeps_line")
	var _cut: bool
	return _cut
func _relief(pic: CampaignMindPicture, o: Dictionary, ctx: Dictionary) -> Dictionary:
	if not _cut_95c1ab_13:
		_cut_95c1ab_13 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_relief")
	var _cut: Dictionary
	return _cut
func coming_to(pic: CampaignMindPicture, fg: Dictionary, ctx: Dictionary) -> Dictionary:
	if not _cut_95c1ab_14:
		_cut_95c1ab_14 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:coming_to")
	var _cut: Dictionary
	return _cut
func behind(at: Vector2, d: = BEHIND_NEAR) -> Vector2:
	if not _cut_95c1ab_15:
		_cut_95c1ab_15 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:behind")
	var _cut: Vector2
	return _cut
func _ranked(pic: CampaignMindPicture, ctx: Dictionary, key: int, to: Vector2, at: = Vector2.INF) -> Array:
	if not _cut_95c1ab_16:
		_cut_95c1ab_16 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_ranked")
	var _cut: Array
	return _cut
func _eta_to(u: CampaignUnit, to: Vector2, ctx: Dictionary) -> Array:
	if not _cut_95c1ab_17:
		_cut_95c1ab_17 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_eta_to")
	var _cut: Array
	return _cut
func _pace_of(u: CampaignUnit, ctx: Dictionary) -> Vector2:
	if not _cut_95c1ab_18:
		_cut_95c1ab_18 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_pace_of")
	var _cut: Vector2
	return _cut
func eta_of(u: CampaignUnit, to: Vector2) -> Array:
	if not _cut_95c1ab_19:
		_cut_95c1ab_19 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:eta_of")
	var _cut: Array
	return _cut
func ranked_for(pic: CampaignMindPicture, key: int, to: Vector2) -> Array:
	if not _cut_95c1ab_20:
		_cut_95c1ab_20 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:ranked_for")
	var _cut: Array
	return _cut
func free_now(pic: CampaignMindPicture, u: CampaignUnit) -> bool:
	if not _cut_95c1ab_21:
		_cut_95c1ab_21 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:free_now")
	var _cut: bool
	return _cut
static func _road_k(u: CampaignUnit) -> float:
	if not _cut_95c1ab_22:
		_cut_95c1ab_22 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_road_k")
	var _cut: float
	return _cut
func _may_go(pic: CampaignMindPicture, u: CampaignUnit, key: int, ctx: Dictionary, at: = Vector2.INF) -> bool:
	if not _cut_95c1ab_23:
		_cut_95c1ab_23 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_may_go")
	var _cut: bool
	return _cut
func _take(pic: CampaignMindPicture, u: CampaignUnit, ctx: Dictionary) -> void :
	if not _cut_95c1ab_24:
		_cut_95c1ab_24 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_take")
static func _eff(u: CampaignUnit) -> float:
	if not _cut_95c1ab_25:
		_cut_95c1ab_25 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_eff")
	var _cut: float
	return _cut
func _last_on_point(pic: CampaignMindPicture, u: CampaignUnit, ctx: Dictionary) -> bool:
	if not _cut_95c1ab_26:
		_cut_95c1ab_26 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_last_on_point")
	var _cut: bool
	return _cut
func _ev_near(pic: CampaignMindPicture, at: Vector2, r: float) -> Array:
	if not _cut_95c1ab_27:
		_cut_95c1ab_27 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_ev_near")
	var _cut: Array
	return _cut
func _flank(pic: CampaignMindPicture, at: Vector2, u: CampaignUnit) -> Dictionary:
	if not _cut_95c1ab_28:
		_cut_95c1ab_28 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_flank")
	var _cut: Dictionary
	return _cut
func _keep(pic: CampaignMindPicture, out: Array) -> void :
	if not _cut_95c1ab_29:
		_cut_95c1ab_29 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_keep")
func _fight_near(pic: CampaignMindPicture, at: Vector2):
	if not _cut_95c1ab_30:
		_cut_95c1ab_30 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_fight_near")
func on_answer(p: CampaignMindProposal, verb: String, args: Dictionary, ans: String) -> void :
	if not _cut_95c1ab_31:
		_cut_95c1ab_31 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:on_answer")
func review(pic: CampaignMindPicture) -> void :
	if not _cut_95c1ab_32:
		_cut_95c1ab_32 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:review")
func _said(g: Dictionary, res: String, n: Dictionary) -> void :
	if not _cut_95c1ab_33:
		_cut_95c1ab_33 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_said")
func expected(pic: CampaignMindPicture) -> bool:
	if not _cut_95c1ab_34:
		_cut_95c1ab_34 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:expected")
	var _cut: bool
	return _cut
func save() -> Dictionary:
	if not _cut_95c1ab_35:
		_cut_95c1ab_35 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_95c1ab_36:
		_cut_95c1ab_36 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_95c1ab_37:
		_cut_95c1ab_37 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
func _clamp(p: Vector2) -> Vector2:
	if not _cut_95c1ab_38:
		_cut_95c1ab_38 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_clamp")
	var _cut: Vector2
	return _cut
func _sector_name(p: Vector2) -> String:
	if not _cut_95c1ab_39:
		_cut_95c1ab_39 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_reinforce.gd:_sector_name")
	var _cut: String
	return _cut
