class_name CampaignMindPicture
extends RefCounted


static var _cut_397d70_1: bool = false
static var _cut_397d70_2: bool = false
static var _cut_397d70_3: bool = false
static var _cut_397d70_4: bool = false
static var _cut_397d70_5: bool = false
static var _cut_397d70_6: bool = false
static var _cut_397d70_7: bool = false
static var _cut_397d70_8: bool = false
static var _cut_397d70_9: bool = false
static var _cut_397d70_10: bool = false
static var _cut_397d70_11: bool = false
static var _cut_397d70_12: bool = false
static var _cut_397d70_13: bool = false
static var _cut_397d70_14: bool = false
static var _cut_397d70_15: bool = false
static var _cut_397d70_16: bool = false
static var _cut_397d70_17: bool = false
static var _cut_397d70_18: bool = false
static var _cut_397d70_19: bool = false
static var _cut_397d70_20: bool = false
static var _cut_397d70_21: bool = false
static var _cut_397d70_22: bool = false
static var _cut_397d70_23: bool = false
static var _cut_397d70_24: bool = false
static var _cut_397d70_25: bool = false
static var _cut_397d70_26: bool = false
static var _cut_397d70_27: bool = false
static var _cut_397d70_28: bool = false
static var _cut_397d70_29: bool = false
static var _cut_397d70_30: bool = false
static var _cut_397d70_31: bool = false
static var _cut_397d70_32: bool = false
static var _cut_397d70_33: bool = false
static var _cut_397d70_34: bool = false
static var _cut_397d70_35: bool = false
static var _cut_397d70_36: bool = false
static var _cut_397d70_37: bool = false
static var _cut_397d70_38: bool = false
static var _cut_397d70_39: bool = false
static var _cut_397d70_40: bool = false
static var _cut_397d70_41: bool = false
static var _cut_397d70_42: bool = false
static var _cut_397d70_43: bool = false
static var _cut_397d70_44: bool = false
static var _cut_397d70_45: bool = false
static var _cut_397d70_46: bool = false
static var _cut_397d70_47: bool = false
static var _cut_397d70_48: bool = false
static var _cut_397d70_49: bool = false
static var _cut_397d70_50: bool = false
static var _cut_397d70_51: bool = false
static var _cut_397d70_52: bool = false
static var _cut_397d70_53: bool = false
static var _cut_397d70_54: bool = false
static var _cut_397d70_55: bool = false
static var _cut_397d70_56: bool = false
static var _cut_397d70_57: bool = false
const KNOWN_FOR: = 1800.0
const AGE_W: = 600.0
const RAW_AGE: = 900.0
const SIGHT_N: = 64
const SIGHT_R: = 1100.0
const REACH_CELL: = 1500.0
const ALARM_T: = 300.0
const DEEP: = 500.0
const MASS_K: = 1.5
const MASS_MEN: = 6.0
const TRACK_GAP: = 60.0
const COMING_M: = 60.0
const COMING_T: = 120.0
const AA_R: = 1500.0
const BELT_R: = 150.0
const LINE_PTS: = 8
const LINE_FORGET: = 43200.0
const ALARMS: = ["sector", "broken", "surrendered", "convoy_hit", "truck_hit", "lift_hit", "strike_lost", 
	"airfield_lost", "cb_warning", "breach", "airlift_lost", 

	"stretch_taken", "stretch_retaken", "taken", "raided", "raid_beaten", "freed", "point", "town", "depot", 
	"cb_fix"]
const AIR_ALARMS: = ["strike_lost", "airfield_lost", "airlift_lost"]
const FIGHT_AGE: = 300.0
const FIGHT_R: = 600.0
const FIGHT_HIS_K: = 1.25
const COVER_LINE: = 0.15
const COMING_ETA: = 600.0
const OUT_K: = 1.3
const RELIEF_K: = 0.9
const OUT_GLANCES: = 2
const ETA_T: = 120.0
const COMING_FAR: = 6000.0
const PLUS: = [Vector2i(0, 0), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const NB9: = [-1001, -1000, -999, -1, 0, 1, 999, 1000, 1001]
const WORTH_T: = 300.0
const DEPOT_H: = 6.0
const ETA: = preload("res://scripts/logistics/campaign_eta.gd")
var mind = null
var side: = 0
var clock: = 0.0
var dark: = false
var stock: = {}
var will: = 0.8
var odds_k: = 1.0
var front: = 0.0
var own: = 0.0
var alarms: Array = []
var areas: Array = []
var foes: = {}
var forgot: = {}
const FORGOT_KEEP: = 600.0
var tracks: = {}
var fobs_seen: = {}
var lines_seen: = {}
var units: Array = []
var _ground: Array = []
var own_area: = PackedFloat32Array()
var hq_pic: Array = []
var fresh: Array = []
var clusters: = {}
var air_n: = 0
var air_new: = 0.0
var rear_men: = 0.0
var rear_new: = 0.0
var ops: Array = []
var income: = {"train": 0.0, "town": 0.0, "depot": 0.0, "ground": 0.0}
var trench: = {}
var ours_held: = {}
var we_hold: = {}
var worth: = {}
var fights: = {}
var turned: = 0
var cb_fix: Array = []
var sight_owed: = false
var _seen_n: = 0
var _cursor: = 0
var _primed: = false
var _hq_t: = -1.0
var _ops_seen: = {}
var _home: = Vector2.ZERO
var _fob_cells: = {}
var _reach: = {}
var _drones: = PackedVector2Array()
var _sight_c: = {}
var _sight_k: Array = []
var _r_k: Array = []
var _r_id: = PackedInt32Array()
var _r_a: = PackedInt32Array()
var _r_c: = PackedInt32Array()
var _r_f: = PackedByteArray()
var _mids: = {}
var _his: Array = []
var _his_ids: = PackedInt32Array()
var _his_up: = PackedByteArray()
var _his_of = null
var _his_n: = -1
var _his_id: = -1
var _col_area: = PackedInt32Array()
var _lift: = -99
var _ys: = PackedFloat32Array()
var _ys_t: = - INF
var _slow_t: = - INF
const Y_T: = 60.0
var _worth_t: = - INF
var _slow_owed: = false
var _worth_owed: = false
var _worth_new: = {}
var _worth_half: = 0
var _worth_ch: Array = []
var _eta_c: = {}
var _fz_c: = PackedInt32Array()
var _fz_mm: = PackedFloat64Array()
var _fz_mf: = PackedFloat64Array()
var _fz_t: = - INF
var _town_k: = PackedByteArray()
var _nb: Array = []
var _own_lines: Array = []
var _own_lines_t: = - INF
var _own_geo: = {}
func setup(m, s: int) -> void :
	if not _cut_397d70_1:
		_cut_397d70_1 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:setup")
func look(pieces: = true) -> void :
	if not _cut_397d70_2:
		_cut_397d70_2 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:look")
func sight_pass() -> void :
	if not _cut_397d70_3:
		_cut_397d70_3 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:sight_pass")
func slow_pass() -> void :
	if not _cut_397d70_4:
		_cut_397d70_4 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:slow_pass")
func worth_owed() -> bool:
	if not _cut_397d70_5:
		_cut_397d70_5 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:worth_owed")
	var _cut: bool
	return _cut
func worth_pass(whole: = true) -> void :
	if not _cut_397d70_6:
		_cut_397d70_6 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:worth_pass")
func fights_pass() -> void :
	if not _cut_397d70_7:
		_cut_397d70_7 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:fights_pass")
func area_at(p: Vector2) -> int:
	if not _cut_397d70_8:
		_cut_397d70_8 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:area_at")
	var _cut: int
	return _cut
func hq_picture() -> Array:
	if not _cut_397d70_9:
		_cut_397d70_9 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:hq_picture")
	var _cut: Array
	return _cut
func _listen(w: CampaignWar) -> void :
	if not _cut_397d70_10:
		_cut_397d70_10 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_listen")
func _ours(kind: String, e: Dictionary) -> bool:
	if not _cut_397d70_11:
		_cut_397d70_11 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_ours")
	var _cut: bool
	return _cut
func _alarm_item(kind: String, at) -> String:
	if not _cut_397d70_12:
		_cut_397d70_12 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_alarm_item")
	var _cut: String
	return _cut
func _sense(w: CampaignWar) -> void :
	if not _cut_397d70_13:
		_cut_397d70_13 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_sense")
func _threat(a: int, foe: float, fob: bool) -> float:
	if not _cut_397d70_14:
		_cut_397d70_14 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_threat")
	var _cut: float
	return _cut
func near_fob(p: Vector2) -> bool:
	if not _cut_397d70_15:
		_cut_397d70_15 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:near_fob")
	var _cut: bool
	return _cut
func _sight(w: CampaignWar) -> void :
	if not _cut_397d70_16:
		_cut_397d70_16 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_sight")
func _his_lines(w: CampaignWar) -> Array:
	if not _cut_397d70_17:
		_cut_397d70_17 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_his_lines")
	var _cut: Array
	return _cut
func _mid_of(w: CampaignWar, p: Dictionary) -> Vector2:
	if not _cut_397d70_18:
		_cut_397d70_18 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_mid_of")
	var _cut: Vector2
	return _cut
func _line_pts(p: Dictionary) -> PackedVector2Array:
	if not _cut_397d70_19:
		_cut_397d70_19 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_line_pts")
	var _cut: PackedVector2Array
	return _cut
func _seen_at(w: CampaignWar, p: Vector2) -> bool:
	if not _cut_397d70_20:
		_cut_397d70_20 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_seen_at")
	var _cut: bool
	return _cut
func _reach_cell(p: Vector2) -> int:
	if not _cut_397d70_21:
		_cut_397d70_21 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_reach_cell")
	var _cut: int
	return _cut
func _reached(p: Vector2) -> bool:
	if not _cut_397d70_22:
		_cut_397d70_22 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_reached")
	var _cut: bool
	return _cut
func _seen_by_units(w: CampaignWar, p: Vector2) -> bool:
	if not _cut_397d70_23:
		_cut_397d70_23 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_seen_by_units")
	var _cut: bool
	return _cut
func _sight_for(w: CampaignWar, u: CampaignUnit) -> float:
	if not _cut_397d70_24:
		_cut_397d70_24 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_sight_for")
	var _cut: float
	return _cut
func _seen_by_drones(_w: CampaignWar, p: Vector2) -> bool:
	if not _cut_397d70_25:
		_cut_397d70_25 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_seen_by_drones")
	var _cut: bool
	return _cut
func _forget(w: CampaignWar, slow: bool) -> void :
	if not _cut_397d70_26:
		_cut_397d70_26 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_forget")
func _ops_now(hq) -> void :
	if not _cut_397d70_27:
		_cut_397d70_27 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_ops_now")
func _income(w: CampaignWar) -> void :
	if not _cut_397d70_28:
		_cut_397d70_28 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_income")
func _trench_now(w: CampaignWar) -> void :
	if not _cut_397d70_29:
		_cut_397d70_29 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_trench_now")
func _held_now(w: CampaignWar) -> void :
	if not _cut_397d70_30:
		_cut_397d70_30 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_held_now")
func _column(cols: Array, e: Dictionary, worth_e: int, seen: float) -> void :
	if not _cut_397d70_31:
		_cut_397d70_31 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_column")
static func _aircrew(e: Dictionary) -> bool:
	if not _cut_397d70_32:
		_cut_397d70_32 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_aircrew")
	var _cut: bool
	return _cut
func _worth_now(w: CampaignWar) -> void :
	if not _cut_397d70_33:
		_cut_397d70_33 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_worth_now")
func _worth_range(w: CampaignWar, from: int, to: int, out: Dictionary, ch: Array = []) -> void :
	if not _cut_397d70_34:
		_cut_397d70_34 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_worth_range")
func _pays(w: CampaignWar, gr, k: int) -> bool:
	if not _cut_397d70_35:
		_cut_397d70_35 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_pays")
	var _cut: bool
	return _cut
func _fights(w: CampaignWar) -> void :
	if not _cut_397d70_36:
		_cut_397d70_36 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_fights")
func _eta_of(u: CampaignUnit, fuel) -> float:
	if not _cut_397d70_37:
		_cut_397d70_37 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_eta_of")
	var _cut: float
	return _cut
func own_lines() -> Array:
	if not _cut_397d70_38:
		_cut_397d70_38 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:own_lines")
	var _cut: Array
	return _cut
func _own_geo_of(p: Dictionary) -> Array:
	if not _cut_397d70_39:
		_cut_397d70_39 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_own_geo_of")
	var _cut: Array
	return _cut
func refresh(att, fights: = true) -> Array:
	if not _cut_397d70_40:
		_cut_397d70_40 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:refresh")
	var _cut: Array
	return _cut
func reareas() -> void :
	if not _cut_397d70_41:
		_cut_397d70_41 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:reareas")
func _sums(n: int) -> Array:
	if not _cut_397d70_42:
		_cut_397d70_42 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_sums")
	var _cut: Array
	return _cut
func _believe(w: CampaignWar, area_att: PackedByteArray, events: Array, sums: Array) -> void :
	if not _cut_397d70_43:
		_cut_397d70_43 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_believe")
func _op_events(att, all: bool, events: Array) -> void :
	if not _cut_397d70_44:
		_cut_397d70_44 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_op_events")
func _alarm_events(att, all: bool, events: Array) -> void :
	if not _cut_397d70_45:
		_cut_397d70_45 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_alarm_events")
func _track(id: int, p: Vector2, t: float, kind: int) -> void :
	if not _cut_397d70_46:
		_cut_397d70_46 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:_track")
func own_unit(id: int) -> CampaignUnit:
	if not _cut_397d70_47:
		_cut_397d70_47 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:own_unit")
	var _cut: CampaignUnit
	return _cut
func foe_near(p: Vector2, r: float, max_age: = 900.0) -> Array:
	if not _cut_397d70_48:
		_cut_397d70_48 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:foe_near")
	var _cut: Array
	return _cut
func coming(id: int) -> bool:
	if not _cut_397d70_49:
		_cut_397d70_49 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:coming")
	var _cut: bool
	return _cut
func belt_seen(at: Vector2) -> int:
	if not _cut_397d70_50:
		_cut_397d70_50 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:belt_seen")
	var _cut: int
	return _cut
func fob_seen_near(p: Vector2, r: float) -> Dictionary:
	if not _cut_397d70_51:
		_cut_397d70_51 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:fob_seen_near")
	var _cut: Dictionary
	return _cut
func aa_risk(a: Vector2, b: Vector2) -> float:
	if not _cut_397d70_52:
		_cut_397d70_52 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:aa_risk")
	var _cut: float
	return _cut
static func cell(p: Vector2) -> int:
	if not _cut_397d70_53:
		_cut_397d70_53 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:cell")
	var _cut: int
	return _cut
static func cell_at(key: int) -> Vector2:
	if not _cut_397d70_54:
		_cut_397d70_54 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:cell_at")
	var _cut: Vector2
	return _cut
static func is_air(kind: int) -> bool:
	if not _cut_397d70_55:
		_cut_397d70_55 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:is_air")
	var _cut: bool
	return _cut
func save() -> Dictionary:
	if not _cut_397d70_56:
		_cut_397d70_56 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_397d70_57:
		_cut_397d70_57 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_picture.gd:restore")
