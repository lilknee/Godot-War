class_name CampaignMindWorks
extends CampaignMindFaculty


static var _cut_139585_1: bool = false
static var _cut_139585_2: bool = false
static var _cut_139585_3: bool = false
static var _cut_139585_4: bool = false
static var _cut_139585_5: bool = false
static var _cut_139585_6: bool = false
static var _cut_139585_7: bool = false
static var _cut_139585_8: bool = false
static var _cut_139585_9: bool = false
static var _cut_139585_10: bool = false
static var _cut_139585_11: bool = false
static var _cut_139585_12: bool = false
static var _cut_139585_13: bool = false
static var _cut_139585_14: bool = false
static var _cut_139585_15: bool = false
static var _cut_139585_16: bool = false
static var _cut_139585_17: bool = false
static var _cut_139585_18: bool = false
static var _cut_139585_19: bool = false
static var _cut_139585_20: bool = false
static var _cut_139585_21: bool = false
static var _cut_139585_22: bool = false
static var _cut_139585_23: bool = false
static var _cut_139585_24: bool = false
static var _cut_139585_25: bool = false
static var _cut_139585_26: bool = false
static var _cut_139585_27: bool = false
static var _cut_139585_28: bool = false
static var _cut_139585_29: bool = false
static var _cut_139585_30: bool = false
static var _cut_139585_31: bool = false
static var _cut_139585_32: bool = false
static var _cut_139585_33: bool = false
static var _cut_139585_34: bool = false
static var _cut_139585_35: bool = false
static var _cut_139585_36: bool = false
static var _cut_139585_37: bool = false
static var _cut_139585_38: bool = false
static var _cut_139585_39: bool = false
static var _cut_139585_40: bool = false
static var _cut_139585_41: bool = false
static var _cut_139585_42: bool = false
static var _cut_139585_43: bool = false
static var _cut_139585_44: bool = false
static var _cut_139585_45: bool = false
static var _cut_139585_46: bool = false
static var _cut_139585_47: bool = false
static var _cut_139585_48: bool = false
static var _cut_139585_49: bool = false
static var _cut_139585_50: bool = false
static var _cut_139585_51: bool = false
static var _cut_139585_52: bool = false
static var _cut_139585_53: bool = false
static var _cut_139585_54: bool = false
static var _cut_139585_55: bool = false
static var _cut_139585_56: bool = false
static var _cut_139585_57: bool = false
static var _cut_139585_58: bool = false
static var _cut_139585_59: bool = false
static var _cut_139585_60: bool = false
static var _cut_139585_61: bool = false
static var _cut_139585_62: bool = false
static var _cut_139585_63: bool = false
static var _cut_139585_64: bool = false
static var _cut_139585_65: bool = false
static var _cut_139585_66: bool = false
static var _cut_139585_67: bool = false
static var _cut_139585_68: bool = false
static var _cut_139585_69: bool = false
static var _cut_139585_70: bool = false
static var _cut_139585_71: bool = false
static var _cut_139585_72: bool = false
static var _cut_139585_73: bool = false
static var _cut_139585_74: bool = false
static var _cut_139585_75: bool = false
static var _cut_139585_76: bool = false
static var _cut_139585_77: bool = false
static var _cut_139585_78: bool = false
static var _cut_139585_79: bool = false
static var _cut_139585_80: bool = false
static var _cut_139585_81: bool = false
static var _cut_139585_82: bool = false
static var _cut_139585_83: bool = false
const STROKE_LEN: = Vector2(112.0, 156.0)
const STROKE_GAP: = Vector2(27.0, 37.0)
const CHAIN_N: = Vector2i(3, 5)
const BOW: = 5.0
const EDGE_SHIFT: = 48.0
const EDGE_STEP: = 8.0
const PACE: = Vector2(480.0, 720.0)
const UNDUG_AREA: = 3
const UNDUG_SIDE: = 12
const STANDING_AREA: = 8
const STANDING_SIDE: = 24
const AI_ROOM: = 16
const CLEAR: = 60.0
const SAME_RANK: = 600.0
const SNAP: = CampaignLines.SNAP_LINE
const LINE_SPAN: = 320.0
const OWN: = 0.5
const STOP_T: = 600.0
const CONSOLIDATE_T: = 120.0
const STILL_R: = 40.0
const OPEN_R: = 150.0
const CONTACT_R: = 1000.0
const FOE_R: = 1500.0
const GROUP_R: = 500.0
const ARMOUR_R: = 1500.0
const ARMOUR_AGE: = 1800.0
const DIG_NEAR: = 340.0
const TREES: = 150.0
const FOOT: = [CampaignUnit.Kind.RIFLES, CampaignUnit.Kind.MG, CampaignUnit.Kind.AT, CampaignUnit.Kind.ENGINEERS]
const BITE_T: = 120.0
const BITE_IN: = -40.0
const BITE_PAST: = 60.0
const BITE_TRIM: = 8.0
const SEAL_T: = 1200.0
const SWITCH_IN: = 40.0
const SWITCH_FRONT: = 80.0
const SWITCH_BACK: = 850.0
const SWITCH_SLANT: = 120.0
const SWITCH_LINE: = 400.0
const POSTS: = 2
const POSTS_T: = 3600.0
const BAD_RATIO: = 0.5
const BAD_T: = 600.0
const BAD_FOES: = 6.0
const BREAK_RATIO: = 0.33
const FALL_BACK: = 1300.0
const FALL_NEAR: = 400.0
const FALL_FAR: = 2000.0
const MORTAR_R: = 1400.0
const TRACK_AGE: = 1800.0
const TRACKS: = 2
const COMING_M: = 40.0
const KILL_OUT: = Vector2(100.0, 170.0)
const KILL_MAIN: = 400.0
const CHOKES: = 3
const NEAR_CONTACT: = 1500.0
const TOWN_SEEN: = 2000.0
const CHOKE_SEEN: = 2500.0
const RING_OUT: = 60.0
const RING_R: = Vector2(180.0, 270.0)
const BLOCK_BEHIND: = 150.0
const BLOCK_LEN: = Vector2(118.0, 146.0)
const PARTY_R: = 2500.0
const PARTY_BACK: = 300.0
const PARTY_T: = 3600.0
const PARTY_LEAVE: = 900.0
static var towns_on: = not UserArgs.args.has("--notownlines")
static var towns_debug: = UserArgs.args.has("--townlinesdebug")
const TAKEN_T: = 1800.0
const EDGE_OUT: = 45.0
const EDGE_R: = Vector2(150.0, 260.0)
const EDGE_FOE: = 110.0
const EDGE_TRY_R: = [0.0, 35.0, 70.0, -20.0]
const EDGE_TRY_A: = [0.0, 0.3, -0.3]
const PUSH_PAD: = 30.0
const PUSH_T: = 900.0
const INNER_K: = 0.55
const INNER_MIN: = 35.0
const INNER_N: = 2
const INNER_LEN: = Vector2(55.0, 80.0)
const INNER_GAP: = Vector2(16.0, 24.0)
const INNER_BACK: = 0.75
const TOWN_RETRY: = 300.0
const HOLDERS: = 2
const HOLDERS_CITY: = 3
const TOWN_MEN_R: = 420.0
const HOLD_T: = 1800.0
const HOLD_LEAVE: = 90.0
const HOLD_BACK: = 3.0
const MAN_PER_THINK: = 3
const MAN_SOON: = 12.0
const TOWN_FOOT: = [CampaignUnit.Kind.RIFLES, CampaignUnit.Kind.MG, CampaignUnit.Kind.AT, CampaignUnit.Kind.ENGINEERS, 
	CampaignUnit.Kind.IFV, CampaignUnit.Kind.APC]
const TOWN_MEN: = 4
const EV_NEAR: = 700.0
const EV_SLACK: = 150.0
const MATCH_R: = 15.0
const ASK_AGAIN: = 1800.0
const RETRY_T: = 1200.0
const REPORT_T: = 3600.0
const FORGET_T: = 7200.0
const KIT_FIELD: = DefenceLine.Kit.NETS | DefenceLine.Kit.GUNS | DefenceLine.Kit.WIRE
const KIT_ARMOUR: = KIT_FIELD | DefenceLine.Kit.TRAPS | DefenceLine.Kit.PITS | DefenceLine.Kit.MINES
const KIT_HASTY: = DefenceLine.Kit.GUNS | DefenceLine.Kit.WIRE
const KIT_RING: = DefenceLine.Kit.NETS | DefenceLine.Kit.GUNS | DefenceLine.Kit.BUNKERS | DefenceLine.Kit.WIRE
const KIT_ROAD: = DefenceLine.Kit.WIRE | DefenceLine.Kit.TRAPS | DefenceLine.Kit.PITS | DefenceLine.Kit.MINES
static func road_kit() -> int:
	if not _cut_139585_1:
		_cut_139585_1 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:road_kit")
	var _cut: int
	return _cut
const KIT_TOWN: = KIT_RING | DefenceLine.Kit.MINES
const KIT_INNER: = DefenceLine.Kit.GUNS | DefenceLine.Kit.BUNKERS | DefenceLine.Kit.WIRE | DefenceLine.Kit.MINES
const KIT_TANKS: = DefenceLine.Kit.TRAPS | DefenceLine.Kit.PITS
const PURPOSE: = {
	"bite": {"sc": 2.0, "rank": CampaignLines.Rank.FORWARD, "paced": false}, 

	"inner": {"sc": 2.05, "rank": -1, "paced": false}, 
	"edge": {"sc": 1.9, "rank": -1, "paced": false}, 
	"ask": {"sc": 1.8, "rank": -1, "paced": false}, 
	"seal": {"sc": 1.6, "rank": -1, "paced": true}, 
	"fallback": {"sc": 1.4, "rank": CampaignLines.Rank.FALLBACK, "paced": true}, 
	"stop": {"sc": 1.2, "rank": CampaignLines.Rank.FORWARD, "paced": true}, 
	"ring": {"sc": 1.15, "rank": -1, "paced": true}, 
	"block": {"sc": 1.1, "rank": -1, "paced": true}, 
	"kill": {"sc": 1.05, "rank": -1, "paced": true}, 
}
var plans: Array = []
var _pending: = {}
var mine: = {}
var stopped: = {}
var lost_k: = {}
var held_k: = {}
var bitten: = {}
var bad_since: = {}
var asks: = {}
var next_new: = 0.0
var made_n: = 0
var drawn_n: = 0
var refused_n: = 0
var _seq: = 0
var _last_id: = 0
var _owed: Array = []
var _cy: = PackedFloat64Array()
var _ai_undug: = 0
var _undug: = {}
var _standing: = {}
var _undug_n: = 0
var _standing_n: = 0
var _spots: Array = []
var _stopped_n: = 0
var _by_id: = {}
var _line_cells: = {}
var _foe_cells: = {}
var _rank_lines: Array = [[], [], []]
var _tried: = {}
var _ranked: Array = []
var _ranked_of = null
var _road_pts: = {}
var town_t: = {}
var pushed: = {}
var holders: = {}
var edges_n: = 0
var inners_n: = 0
var held_sent: = 0
var held_let: = 0
func _init() -> void :
	if not _cut_139585_2:
		_cut_139585_2 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_init")
func setup() -> void :
	if not _cut_139585_3:
		_cut_139585_3 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:setup")
func on_event(kind: StringName, data: Dictionary) -> float:
	if not _cut_139585_4:
		_cut_139585_4 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:on_event")
	var _cut: float
	return _cut
func propose(pic: CampaignMindPicture) -> Array:
	if not _cut_139585_5:
		_cut_139585_5 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:propose")
	var _cut: Array
	return _cut
func _contact() -> void :
	if not _cut_139585_6:
		_cut_139585_6 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_contact")
func _cy_at(x: float) -> float:
	if not _cut_139585_7:
		_cut_139585_7 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_cy_at")
	var _cut: float
	return _cut
func _listen(pic: CampaignMindPicture) -> void :
	if not _cut_139585_8:
		_cut_139585_8 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_listen")
func _book(pic: CampaignMindPicture, lines: Array) -> void :
	if not _cut_139585_9:
		_cut_139585_9 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_book")
func _stage_of(s: Dictionary) -> int:
	if not _cut_139585_10:
		_cut_139585_10 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_stage_of")
	var _cut: int
	return _cut
func _watch(pic: CampaignMindPicture, _lines: Array) -> void :
	if not _cut_139585_11:
		_cut_139585_11 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_watch")
func _report() -> void :
	if not _cut_139585_12:
		_cut_139585_12 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_report")
func _grow(pic: CampaignMindPicture, lines: Array) -> CampaignMindProposal:
	if not _cut_139585_13:
		_cut_139585_13 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_grow")
	var _cut: CampaignMindProposal
	return _cut
func _stage_last(plan: Dictionary) -> int:
	if not _cut_139585_14:
		_cut_139585_14 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_stage_last")
	var _cut: int
	return _cut
func _party(pic: CampaignMindPicture, _lines: Array) -> CampaignMindProposal:
	if not _cut_139585_15:
		_cut_139585_15 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_party")
	var _cut: CampaignMindProposal
	return _cut
func _wants_party(plan: Dictionary) -> bool:
	if not _cut_139585_16:
		_cut_139585_16 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_wants_party")
	var _cut: bool
	return _cut
func _first_drawn(plan: Dictionary):
	if not _cut_139585_17:
		_cut_139585_17 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_first_drawn")
func _holder_near(pic: CampaignMindPicture, at: Vector2, r: float) -> bool:
	if not _cut_139585_18:
		_cut_139585_18 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_holder_near")
	var _cut: bool
	return _cut
func _free_foot(pic: CampaignMindPicture, at: Vector2) -> CampaignUnit:
	if not _cut_139585_19:
		_cut_139585_19 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_free_foot")
	var _cut: CampaignUnit
	return _cut
func _release(pic: CampaignMindPicture) -> CampaignMindProposal:
	if not _cut_139585_20:
		_cut_139585_20 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_release")
	var _cut: CampaignMindProposal
	return _cut
func _alive(plan: Dictionary) -> int:
	if not _cut_139585_21:
		_cut_139585_21 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_alive")
	var _cut: int
	return _cut
func _bites(pic: CampaignMindPicture, lines: Array, cands: Array) -> void :
	if not _cut_139585_22:
		_cut_139585_22 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_bites")
func _asks(pic: CampaignMindPicture, lines: Array, cands: Array) -> void :
	if not _cut_139585_23:
		_cut_139585_23 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_asks")
func _seals(pic: CampaignMindPicture, lines: Array, cands: Array) -> void :
	if not _cut_139585_24:
		_cut_139585_24 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_seals")
func _fallbacks(pic: CampaignMindPicture, lines: Array, cands: Array) -> void :
	if not _cut_139585_25:
		_cut_139585_25 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_fallbacks")
func _stops(pic: CampaignMindPicture, lines: Array, cands: Array) -> void :
	if not _cut_139585_26:
		_cut_139585_26 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_stops")
func _rings(pic: CampaignMindPicture, lines: Array, cands: Array) -> void :
	if not _cut_139585_27:
		_cut_139585_27 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_rings")
func _towns_watch(_pic: CampaignMindPicture) -> void :
	if not _cut_139585_28:
		_cut_139585_28 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_towns_watch")
func _edges(pic: CampaignMindPicture, lines: Array, cands: Array) -> void :
	if not _cut_139585_29:
		_cut_139585_29 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_edges")
func _inners(pic: CampaignMindPicture, lines: Array, cands: Array) -> void :
	if not _cut_139585_30:
		_cut_139585_30 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_inners")
func _foot_near(pic: CampaignMindPicture, at: Vector2, r: float) -> bool:
	if not _cut_139585_31:
		_cut_139585_31 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_foot_near")
	var _cut: bool
	return _cut
func _stays(u: CampaignUnit, at: Vector2) -> bool:
	if not _cut_139585_32:
		_cut_139585_32 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_stays")
	var _cut: bool
	return _cut
func _town_r(k: int) -> float:
	if not _cut_139585_33:
		_cut_139585_33 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_town_r")
	var _cut: float
	return _cut
func _toward_him(c: Vector2, r: float) -> Vector2:
	if not _cut_139585_34:
		_cut_139585_34 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_toward_him")
	var _cut: Vector2
	return _cut
func _lost_edge(k: int) -> Vector2:
	if not _cut_139585_35:
		_cut_139585_35 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_lost_edge")
	var _cut: Vector2
	return _cut
func _short_chain(c: Vector2, along: Vector2, face: Vector2, n: int) -> Array:
	if not _cut_139585_36:
		_cut_139585_36 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_short_chain")
	var _cut: Array
	return _cut
func _man(pic: CampaignMindPicture, picked: = {}) -> CampaignMindProposal:
	if not _cut_139585_37:
		_cut_139585_37 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_man")
	var _cut: CampaignMindProposal
	return _cut
func _let_go(pic: CampaignMindPicture) -> CampaignMindProposal:
	if not _cut_139585_38:
		_cut_139585_38 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_let_go")
	var _cut: CampaignMindProposal
	return _cut
func _chokes(pic: CampaignMindPicture, lines: Array, cands: Array) -> void :
	if not _cut_139585_39:
		_cut_139585_39 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_chokes")
func _kills(pic: CampaignMindPicture, lines: Array, cands: Array) -> void :
	if not _cut_139585_40:
		_cut_139585_40 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_kills")
func _line_prop(pic: CampaignMindPicture, c: Dictionary, all: Array) -> CampaignMindProposal:
	if not _cut_139585_41:
		_cut_139585_41 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_line_prop")
	var _cut: CampaignMindProposal
	return _cut
func on_answer(p: CampaignMindProposal, verb: String, args: Dictionary, ans: String) -> void :
	if not _cut_139585_42:
		_cut_139585_42 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:on_answer")
func review(_pic: CampaignMindPicture) -> void :
	if not _cut_139585_43:
		_cut_139585_43 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:review")
func _paced_waiting() -> bool:
	if not _cut_139585_44:
		_cut_139585_44 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_paced_waiting")
	var _cut: bool
	return _cut
func _plan(key: String):
	if not _cut_139585_45:
		_cut_139585_45 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_plan")
func expected(_pic: CampaignMindPicture) -> bool:
	if not _cut_139585_46:
		_cut_139585_46 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:expected")
	var _cut: bool
	return _cut
func _room(a: int) -> int:
	if not _cut_139585_47:
		_cut_139585_47 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_room")
	var _cut: int
	return _cut
func _take_room(pic: CampaignMindPicture, pts: PackedVector2Array, took: Dictionary) -> bool:
	if not _cut_139585_48:
		_cut_139585_48 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_take_room")
	var _cut: bool
	return _cut
func _has(why: String, tag: String) -> bool:
	if not _cut_139585_49:
		_cut_139585_49 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_has")
	var _cut: bool
	return _cut
func _same_rank(lines: Array, why: String, at: Vector2) -> bool:
	if not _cut_139585_50:
		_cut_139585_50 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_same_rank")
	var _cut: bool
	return _cut
func _foe_within(_pic: CampaignMindPicture, p: Vector2, r: float) -> bool:
	if not _cut_139585_51:
		_cut_139585_51 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_foe_within")
	var _cut: bool
	return _cut
func _foes_around(p: Vector2, r: float) -> Array:
	if not _cut_139585_52:
		_cut_139585_52 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_foes_around")
	var _cut: Array
	return _cut
func _lines_near(p: Vector2, r: float) -> Array:
	if not _cut_139585_53:
		_cut_139585_53 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_lines_near")
	var _cut: Array
	return _cut
func _line_near(_lines: Array, p: Vector2, r: float) -> bool:
	if not _cut_139585_54:
		_cut_139585_54 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_line_near")
	var _cut: bool
	return _cut
func _clear_of(pts: PackedVector2Array, _lines: Array, skip: String, begun_only: = false) -> bool:
	if not _cut_139585_55:
		_cut_139585_55 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_clear_of")
	var _cut: bool
	return _cut
func _ta_spots(pic: CampaignMindPicture) -> void :
	if not _cut_139585_56:
		_cut_139585_56 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_ta_spots")
static func _geom(e: Dictionary) -> Array:
	if not _cut_139585_57:
		_cut_139585_57 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_geom")
	var _cut: Array
	return _cut
func _fits(pts: PackedVector2Array, lines: Array, skip: = "", begun_only: = false) -> bool:
	if not _cut_139585_58:
		_cut_139585_58 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_fits")
	var _cut: bool
	return _cut
func _own(p: Vector2) -> bool:
	if not _cut_139585_59:
		_cut_139585_59 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_own")
	var _cut: bool
	return _cut
func _pieces(pts: PackedVector2Array) -> int:
	if not _cut_139585_60:
		_cut_139585_60 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_pieces")
	var _cut: int
	return _cut
func _armour_seen(_pic: CampaignMindPicture, at: Vector2) -> bool:
	if not _cut_139585_61:
		_cut_139585_61 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_armour_seen")
	var _cut: bool
	return _cut
func _road_spot(k: int, sgn: float) -> Dictionary:
	if not _cut_139585_62:
		_cut_139585_62 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_road_spot")
	var _cut: Dictionary
	return _cut
func _roads_of(k: int) -> Array:
	if not _cut_139585_63:
		_cut_139585_63 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_roads_of")
	var _cut: Array
	return _cut
func _chain(c: Vector2, along: Vector2, face: Vector2, n: int, anchored: = false) -> Array:
	if not _cut_139585_64:
		_cut_139585_64 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_chain")
	var _cut: Array
	return _cut
static func _run(strokes: Array, faces: Array, oks: Array) -> Array:
	if not _cut_139585_65:
		_cut_139585_65 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_run")
	var _cut: Array
	return _cut
func _cut(a: Vector2, b: Vector2) -> bool:
	if not _cut_139585_66:
		_cut_139585_66 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_cut")
	var _cut: bool
	return _cut
func _arc(c: Vector2, r: float, theta: float, n: int) -> Array:
	if not _cut_139585_67:
		_cut_139585_67 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_arc")
	var _cut: Array
	return _cut
func _along(raw: PackedVector2Array) -> Array:
	if not _cut_139585_68:
		_cut_139585_68 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_along")
	var _cut: Array
	return _cut
func _clamp(p: Vector2) -> Vector2:
	if not _cut_139585_69:
		_cut_139585_69 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_clamp")
	var _cut: Vector2
	return _cut
static func _middle(pts: PackedVector2Array) -> Vector2:
	if not _cut_139585_70:
		_cut_139585_70 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_middle")
	var _cut: Vector2
	return _cut
static func _gap(p: Vector2, pts: PackedVector2Array) -> float:
	if not _cut_139585_71:
		_cut_139585_71 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_gap")
	var _cut: float
	return _cut
static func _poly_gap(a: PackedVector2Array, b: PackedVector2Array) -> float:
	if not _cut_139585_72:
		_cut_139585_72 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_poly_gap")
	var _cut: float
	return _cut
func _len_of(strokes: Array) -> float:
	if not _cut_139585_73:
		_cut_139585_73 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_len_of")
	var _cut: float
	return _cut
func _own_least(strokes: Array) -> float:
	if not _cut_139585_74:
		_cut_139585_74 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_own_least")
	var _cut: float
	return _cut
func _ev(_pic: CampaignMindPicture, at: Vector2) -> PackedInt32Array:
	if not _cut_139585_75:
		_cut_139585_75 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_ev")
	var _cut: PackedInt32Array
	return _cut
static func _ids(foes: Array, n: int) -> PackedInt32Array:
	if not _cut_139585_76:
		_cut_139585_76 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_ids")
	var _cut: PackedInt32Array
	return _cut
static func _men(g: Array) -> int:
	if not _cut_139585_77:
		_cut_139585_77 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_men")
	var _cut: int
	return _cut
func _sector_name(at: Vector2) -> String:
	if not _cut_139585_78:
		_cut_139585_78 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_sector_name")
	var _cut: String
	return _cut
static func _round2(v) -> Array:
	if not _cut_139585_79:
		_cut_139585_79 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_round2")
	var _cut: Array
	return _cut
func save() -> Dictionary:
	if not _cut_139585_80:
		_cut_139585_80 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_139585_81:
		_cut_139585_81 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:restore")
static func _ints(v) -> Dictionary:
	if not _cut_139585_82:
		_cut_139585_82 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:_ints")
	var _cut: Dictionary
	return _cut
func ai_rows() -> PackedStringArray:
	if not _cut_139585_83:
		_cut_139585_83 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_works.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
