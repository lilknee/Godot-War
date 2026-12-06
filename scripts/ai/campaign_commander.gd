class_name CampaignCommander
extends RefCounted


static var _cut_ffb7b4_1: bool = false
static var _cut_ffb7b4_2: bool = false
static var _cut_ffb7b4_3: bool = false
static var _cut_ffb7b4_4: bool = false
static var _cut_ffb7b4_5: bool = false
static var _cut_ffb7b4_6: bool = false
static var _cut_ffb7b4_7: bool = false
static var _cut_ffb7b4_8: bool = false
static var _cut_ffb7b4_9: bool = false
static var _cut_ffb7b4_10: bool = false
static var _cut_ffb7b4_11: bool = false
static var _cut_ffb7b4_12: bool = false
static var _cut_ffb7b4_13: bool = false
static var _cut_ffb7b4_14: bool = false
static var _cut_ffb7b4_15: bool = false
static var _cut_ffb7b4_16: bool = false
static var _cut_ffb7b4_17: bool = false
static var _cut_ffb7b4_18: bool = false
static var _cut_ffb7b4_19: bool = false
static var _cut_ffb7b4_20: bool = false
static var _cut_ffb7b4_21: bool = false
static var _cut_ffb7b4_22: bool = false
static var _cut_ffb7b4_23: bool = false
static var _cut_ffb7b4_24: bool = false
static var _cut_ffb7b4_25: bool = false
static var _cut_ffb7b4_26: bool = false
static var _cut_ffb7b4_27: bool = false
static var _cut_ffb7b4_28: bool = false
static var _cut_ffb7b4_29: bool = false
static var _cut_ffb7b4_30: bool = false
static var _cut_ffb7b4_31: bool = false
static var _cut_ffb7b4_32: bool = false
static var _cut_ffb7b4_33: bool = false
static var _cut_ffb7b4_34: bool = false
static var _cut_ffb7b4_35: bool = false
static var _cut_ffb7b4_36: bool = false
static var _cut_ffb7b4_37: bool = false
enum Way{BALANCED, AGGRESSOR, TURTLE, CREATIVE}
const WAY_NAME: = ["balanced", "aggressive", "careful", "goes for the supply"]
const ODDS: = [2.0, 1.5, 3.0, 1.8]
const PATIENCE: = [1500.0, 900.0, 2700.0, 1200.0]
const RESERVE: = [0.25, 0.15, 0.35, 0.25]
const FORCE_MIN: = 3
const RESERVE_FAR: = 1500.0
const RESERVE_BAND: = 650.0
const PUSH_AT: = 700.0
const PUSH_BACK: = [450.0, 600.0, 750.0, 950.0]
const COUNTER_ODDS: = 1.2
const COUNTER_NEAR: = 900.0
const COUNTER_GAP: = 600.0
const LEND_GAP: = 900.0
const SPARE: = 1.6
var war: CampaignWar
var side: = 0
var ways: Array[int] = []
var names: Array[String] = []
const RANKS: = ["Col.", "Lt Col.", "Maj."]
const NAME_HEAD: = [["Har", "Mor", "Wel", "Ash", "Brack", "Cor", "Dun", "Fen", "Hal", "Lan", "Pen", "Rad", "Sel", "Thorn"], 
	["Vor", "Kal", "Zar", "Bel", "Dra", "Mir", "Tar", "Gor", "Sev", "Lom", "Ost", "Rud", "Shev", "Yar"]]
const NAME_TAIL: = [["wick", "ton", "ley", "ford", "more", "by", "den", "ell", "ham", "ridge", "stow"], 
	["ov", "in", "enko", "ich", "sky", "ak", "uk", "yan", "ets", "ar", "ko"]]
var next_attack: Array[float] = []
var attacks: = 0
var next_counter: Array[float] = []
var lend_t: Array[float] = []
var counters: = 0
var lent: = 0
var next_raid: Array[float] = []
var raids_sent: = 0
var expand: = CampaignExpand.new()
var flags: = CityAssaultAI.new()
func setup(w: CampaignWar, s: int, war_seed: int) -> void :
	if not _cut_ffb7b4_1:
		_cut_ffb7b4_1 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:setup")
func area_name(a: int) -> String:
	if not _cut_ffb7b4_2:
		_cut_ffb7b4_2 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:area_name")
	var _cut: String
	return _cut
func who(a: int) -> String:
	if not _cut_ffb7b4_3:
		_cut_ffb7b4_3 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:who")
	var _cut: String
	return _cut
func think() -> void :
	if not _cut_ffb7b4_4:
		_cut_ffb7b4_4 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:think")
static var old_mix: = UserArgs.args.has("--oldcampaignmix")
const MIX: = {CampaignUnit.Kind.RIFLES: 0.42, CampaignUnit.Kind.MG: 0.1, CampaignUnit.Kind.AT: 0.1, 
	CampaignUnit.Kind.MORTAR: 0.07, CampaignUnit.Kind.RECON: 0.04, CampaignUnit.Kind.TANKS: 0.08, 
	CampaignUnit.Kind.IFV: 0.13, CampaignUnit.Kind.ENGINEERS: 0.03, CampaignUnit.Kind.ARTILLERY: 0.01, 
	CampaignUnit.Kind.GRAD: 0.01, CampaignUnit.Kind.AMMO: 0.01, CampaignUnit.Kind.RADAR: 0.0, 
	CampaignUnit.Kind.APC: 0.03, CampaignUnit.Kind.HELI: 0.02, CampaignUnit.Kind.AA: 0.0}
const RECON_TEAM: = preload("res://scripts/units/recon_team.gd")
const ATGM_TEAM: = preload("res://scripts/units/atgm_team.gd")
func _buy() -> void :
	if not _cut_ffb7b4_5:
		_cut_ffb7b4_5 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_buy")
static func lot_of(d: Dictionary) -> int:
	if not _cut_ffb7b4_6:
		_cut_ffb7b4_6 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:lot_of")
	var _cut: int
	return _cut
static var old_lot: = UserArgs.args.has("--oldtanklot")
static func _share(role: int) -> float:
	if not _cut_ffb7b4_7:
		_cut_ffb7b4_7 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_share")
	var _cut: float
	return _cut
func _buy_def(role: int) -> int:
	if not _cut_ffb7b4_8:
		_cut_ffb7b4_8 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_buy_def")
	var _cut: int
	return _cut
static var mech_first_on: bool = not UserArgs.args.has("--oldonemapopening")
func _buy_opening(eco, keep: float, have: Dictionary) -> bool:
	if not _cut_ffb7b4_9:
		_cut_ffb7b4_9 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_buy_opening")
	var _cut: bool
	return _cut
func _buy_fuel_truck(eco, keep: float) -> bool:
	if not _cut_ffb7b4_10:
		_cut_ffb7b4_10 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_buy_fuel_truck")
	var _cut: bool
	return _cut
func _area(a: int) -> void :
	if not _cut_ffb7b4_11:
		_cut_ffb7b4_11 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_area")
func _pressed(mine: Array[CampaignUnit]) -> bool:
	if not _cut_ffb7b4_12:
		_cut_ffb7b4_12 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_pressed")
	var _cut: bool
	return _cut
func _push_fob(a: int, mine: Array[CampaignUnit]) -> void :
	if not _cut_ffb7b4_13:
		_cut_ffb7b4_13 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_push_fob")
func _back(p: Vector2) -> Vector2:
	if not _cut_ffb7b4_14:
		_cut_ffb7b4_14 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_back")
	var _cut: Vector2
	return _cut
func _nearest_line(p: Vector2) -> int:
	if not _cut_ffb7b4_15:
		_cut_ffb7b4_15 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_nearest_line")
	var _cut: int
	return _cut
func _line_point(k: int) -> Vector2:
	if not _cut_ffb7b4_16:
		_cut_ffb7b4_16 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_line_point")
	var _cut: Vector2
	return _cut
func _consider_attack(a: int, mine: Array[CampaignUnit]) -> void :
	if not _cut_ffb7b4_17:
		_cut_ffb7b4_17 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_consider_attack")
const TOWN_ATTACK: = 1.15
const SCOUT_AGE: = 240.0
func _scout(at: Vector2) -> void :
	if not _cut_ffb7b4_18:
		_cut_ffb7b4_18 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_scout")
const ENGINEERS_FAR: = 1600.0
func _engineers_with(at: Vector2) -> void :
	if not _cut_ffb7b4_19:
		_cut_ffb7b4_19 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_engineers_with")
func _counter(a: int, mine: Array[CampaignUnit]) -> bool:
	if not _cut_ffb7b4_20:
		_cut_ffb7b4_20 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_counter")
	var _cut: bool
	return _cut
const RAID_GAP: = 1200.0
const RAID_LOOK: = 300.0
const RAID_REACH: = 1600.0
const RAID_ODDS: = 1.2
const RAID_GUARD_R: = 260.0
const RAID_DEEP: = 300.0
const RAID_STEP: = 60.0
func _raid(a: int, mine: Array[CampaignUnit]) -> bool:
	if not _cut_ffb7b4_21:
		_cut_ffb7b4_21 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_raid")
	var _cut: bool
	return _cut
func _deep(a: Vector2, b: Vector2) -> float:
	if not _cut_ffb7b4_22:
		_cut_ffb7b4_22 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_deep")
	var _cut: float
	return _cut
func _raided(rd, fob: int, at: Vector2) -> bool:
	if not _cut_ffb7b4_23:
		_cut_ffb7b4_23 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_raided")
	var _cut: bool
	return _cut
func _share_reserves() -> void :
	if not _cut_ffb7b4_24:
		_cut_ffb7b4_24 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_share_reserves")
func _reserve_of(b: int) -> CampaignUnit:
	if not _cut_ffb7b4_25:
		_cut_ffb7b4_25 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_reserve_of")
	var _cut: CampaignUnit
	return _cut
func _reserve_point(a: int) -> Vector2:
	if not _cut_ffb7b4_26:
		_cut_ffb7b4_26 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_reserve_point")
	var _cut: Vector2
	return _cut
func _seen_behind(p: Vector2) -> bool:
	if not _cut_ffb7b4_27:
		_cut_ffb7b4_27 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_seen_behind")
	var _cut: bool
	return _cut
func _near_their_fob(p: Vector2) -> bool:
	if not _cut_ffb7b4_28:
		_cut_ffb7b4_28 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_near_their_fob")
	var _cut: bool
	return _cut
func _carry_arrow(a: int, plan: Dictionary, mine: Array[CampaignUnit]) -> void :
	if not _cut_ffb7b4_29:
		_cut_ffb7b4_29 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_carry_arrow")
const WAY_GAP: = 120.0
static func arrow_way(pts: PackedVector2Array, from: Vector2) -> PackedVector2Array:
	if not _cut_ffb7b4_30:
		_cut_ffb7b4_30 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:arrow_way")
	var _cut: PackedVector2Array
	return _cut
func _hold_plan(plan: Dictionary, mine: Array[CampaignUnit]) -> void :
	if not _cut_ffb7b4_31:
		_cut_ffb7b4_31 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_hold_plan")
const LIFT_KEEP: = 450.0
func _on_way(u: CampaignUnit, spot: Vector2, near: float) -> bool:
	if not _cut_ffb7b4_32:
		_cut_ffb7b4_32 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_on_way")
	var _cut: bool
	return _cut
static func _along(pts: PackedVector2Array, p: Vector2) -> float:
	if not _cut_ffb7b4_33:
		_cut_ffb7b4_33 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_along")
	var _cut: float
	return _cut
static func _point_at(pts: PackedVector2Array, d: float) -> Vector2:
	if not _cut_ffb7b4_34:
		_cut_ffb7b4_34 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_point_at")
	var _cut: Vector2
	return _cut
func _hold_line(a: int, mine: Array[CampaignUnit]) -> void :
	if not _cut_ffb7b4_35:
		_cut_ffb7b4_35 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_hold_line")
func _held(p: Vector2, u: CampaignUnit) -> bool:
	if not _cut_ffb7b4_36:
		_cut_ffb7b4_36 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_held")
	var _cut: bool
	return _cut
func _say_once(u: CampaignUnit, key: String, fmt: String) -> void :
	if not _cut_ffb7b4_37:
		_cut_ffb7b4_37 = true
		print("[demo-cut] res://scripts/ai/campaign_commander.gd:_say_once")
