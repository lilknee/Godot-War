class_name CampaignGenerals
extends CampaignSystem


static var _cut_d48879_1: bool = false
static var _cut_d48879_2: bool = false
static var _cut_d48879_3: bool = false
static var _cut_d48879_4: bool = false
static var _cut_d48879_5: bool = false
static var _cut_d48879_6: bool = false
static var _cut_d48879_7: bool = false
static var _cut_d48879_8: bool = false
static var _cut_d48879_9: bool = false
static var _cut_d48879_10: bool = false
static var _cut_d48879_11: bool = false
static var _cut_d48879_12: bool = false
static var _cut_d48879_13: bool = false
static var _cut_d48879_14: bool = false
static var _cut_d48879_15: bool = false
static var _cut_d48879_16: bool = false
static var _cut_d48879_17: bool = false
static var _cut_d48879_18: bool = false
static var _cut_d48879_19: bool = false
static var _cut_d48879_20: bool = false
static var _cut_d48879_21: bool = false
static var _cut_d48879_22: bool = false
static var _cut_d48879_23: bool = false
static var _cut_d48879_24: bool = false
static var _cut_d48879_25: bool = false
static var _cut_d48879_26: bool = false
static var _cut_d48879_27: bool = false
static var _cut_d48879_28: bool = false
static var _cut_d48879_29: bool = false
static var _cut_d48879_30: bool = false
static var _cut_d48879_31: bool = false
static var _cut_d48879_32: bool = false
static var _cut_d48879_33: bool = false
static var _cut_d48879_34: bool = false
static var _cut_d48879_35: bool = false
static var _cut_d48879_36: bool = false
static var _cut_d48879_37: bool = false
static var _cut_d48879_38: bool = false
static var _cut_d48879_39: bool = false
static var _cut_d48879_40: bool = false
static var _cut_d48879_41: bool = false
static var _cut_d48879_42: bool = false
static var _cut_d48879_43: bool = false
static var _cut_d48879_44: bool = false
static var _cut_d48879_45: bool = false
static var _cut_d48879_46: bool = false
static var _cut_d48879_47: bool = false
static var _cut_d48879_48: bool = false
static var _cut_d48879_49: bool = false
static var _cut_d48879_50: bool = false
static var _cut_d48879_51: bool = false
static var _cut_d48879_52: bool = false
static var _cut_d48879_53: bool = false
static var _cut_d48879_54: bool = false
static var _cut_d48879_55: bool = false
static var _cut_d48879_56: bool = false
static var _cut_d48879_57: bool = false
static var _cut_d48879_58: bool = false
static var _cut_d48879_59: bool = false
const STANCE_NAME: = ["BALANCED", "ATTACK", "HOLD", "SPECIALIST"]
enum Stance{BALANCED, ATTACK, HOLD, SPECIALIST}
const RANK: = ["MAJ", "LT COL", "COL", "BRIG"]
const RANK_RADIO: = ["Maj.", "Lt Col.", "Col.", "Brig."]
const RANK_WORD: = ["major", "lieutenant colonel", "colonel", "brigadier"]
const PROMOTE: = [0.0, 10.0, 24.0, 44.0]
const PTS_OP_WON: = 4.0
const PTS_TAKEN: = 2.0
const PTS_ATTACK_WON: = 1.5
const PTS_OP: = 1.0
const PTS_LOST: = -1.5
const PTS_HOUR: = 0.125
const PTS_MAN: = -0.025
const WON_AFTER: = 1200.0
enum Lean{NONE, INFANTRY, ARMOUR, ANTI_TANK}
const LEAN_NAME: = ["AS IT COMES", "INFANTRY", "ARMOUR", "ANTI-TANK"]
const LEAN_MIX: = [{}, {CampaignUnit.Kind.RIFLES: 0.12, CampaignUnit.Kind.MG: 0.04}, 
	{CampaignUnit.Kind.TANKS: 0.1, CampaignUnit.Kind.IFV: 0.05, CampaignUnit.Kind.APC: 0.02}, 
	{CampaignUnit.Kind.AT: 0.12}]
const WEIGHT_MIN: = 1
const WEIGHT_MAX: = 4
const WEIGHT_START: = 2
const HOLD_DIG: = 1.4
const ATTACK_OP: = 1.25
const OBJECTIVE_OP: = 0.35
const OBJECTIVE_ATTACK: = 1.3
const OBJECTIVE_NEAR: = 700.0
const ATTACK_SOON: = 60.0
const RECORD_T: = 15.0
const THINK_T: = 60.0
const DWELL: = 480.0
const ATTACK_IN: = 1.6
const ATTACK_OUT: = 1.2
const THREAT_K: = 1.3
const THREAT_MEN: = 8.0
const CALM_FOR: = 600.0
const FOB_NEAR: = 1500.0
const FOB_WEAK: = 10.0
const TOWN_PAST: = 1600.0
const STALE: = 600.0
const DEEDS: = 4
var gens: Array = [[], []]
var supreme: = [false, false]
var enemy_supreme: = true
var sup: Array = [{}, {}]
var _rng: = RandomNumberGenerator.new()
var _record_acc: = 0.0
var _notes_t: = -1.0
var _notes_n: = 0
var _seen_n: = 0
var _pending: Array = []
var _last: = {}
const SUP_HEAD: = [["Al", "Bran", "Cal", "Dor", "Ed", "Gar", "Hol", "Ken", "Mar", "Os", "Rav", "Stan"], 
	["Bor", "Dmi", "Gen", "Kon", "Lev", "Mak", "Niko", "Pav", "Rom", "Ser", "Val", "Yur"]]
const SUP_TAIL: = [["mond", "dale", "croft", "worth", "ing", "sby", "ton", "well"], 
	["ovich", "enko", "in", "ov", "sky", "ik", "yuk", "anov"]]
func _init() -> void :
	if not _cut_d48879_1:
		_cut_d48879_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_init")
func setup(w: CampaignWar) -> void :
	if not _cut_d48879_2:
		_cut_d48879_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:setup")
func ensure() -> void :
	if not _cut_d48879_3:
		_cut_d48879_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:ensure")
func _fit_commander(cm: CampaignCommander, n: int) -> void :
	if not _cut_d48879_4:
		_cut_d48879_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_fit_commander")
func g(side: int, a: int) -> Dictionary:
	if not _cut_d48879_5:
		_cut_d48879_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:g")
	var _cut: Dictionary
	return _cut
func surname(side: int, a: int) -> String:
	if not _cut_d48879_6:
		_cut_d48879_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:surname")
	var _cut: String
	return _cut
func radio_name(side: int, a: int) -> String:
	if not _cut_d48879_7:
		_cut_d48879_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:radio_name")
	var _cut: String
	return _cut
func stance(side: int, a: int) -> int:
	if not _cut_d48879_8:
		_cut_d48879_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:stance")
	var _cut: int
	return _cut
func holds(side: int, a: int) -> bool:
	if not _cut_d48879_9:
		_cut_d48879_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:holds")
	var _cut: bool
	return _cut
func attacking(side: int, a: int) -> bool:
	if not _cut_d48879_10:
		_cut_d48879_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:attacking")
	var _cut: bool
	return _cut
func objective(side: int, a: int) -> int:
	if not _cut_d48879_11:
		_cut_d48879_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:objective")
	var _cut: int
	return _cut
func share(side: int, a: int) -> float:
	if not _cut_d48879_12:
		_cut_d48879_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:share")
	var _cut: float
	return _cut
func shares_even(side: int) -> bool:
	if not _cut_d48879_13:
		_cut_d48879_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:shares_even")
	var _cut: bool
	return _cut
func mix_bias(side: int) -> Dictionary:
	if not _cut_d48879_14:
		_cut_d48879_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:mix_bias")
	var _cut: Dictionary
	return _cut
func leans_to(side: int, a: int, kind: int) -> bool:
	if not _cut_d48879_15:
		_cut_d48879_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:leans_to")
	var _cut: bool
	return _cut
func supreme_on(side: int) -> bool:
	if not _cut_d48879_16:
		_cut_d48879_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:supreme_on")
	var _cut: bool
	return _cut
func order(side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_d48879_17:
		_cut_d48879_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:order")
	var _cut: Variant
	return _cut
func _area_arg(side: int, args: Dictionary) -> int:
	if not _cut_d48879_18:
		_cut_d48879_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_area_arg")
	var _cut: int
	return _cut
func _order_stance(side: int, args: Dictionary) -> String:
	if not _cut_d48879_19:
		_cut_d48879_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_order_stance")
	var _cut: String
	return _cut
func _order_objective(side: int, args: Dictionary) -> String:
	if not _cut_d48879_20:
		_cut_d48879_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_order_objective")
	var _cut: String
	return _cut
func _order_budget(side: int, args: Dictionary) -> String:
	if not _cut_d48879_21:
		_cut_d48879_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_order_budget")
	var _cut: String
	return _cut
func _order_stretch(side: int, args: Dictionary) -> String:
	if not _cut_d48879_22:
		_cut_d48879_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_order_stretch")
	var _cut: String
	return _cut
func _stretches_moved(side: int) -> void :
	if not _cut_d48879_23:
		_cut_d48879_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_stretches_moved")
func _order_supreme(side: int, args: Dictionary) -> String:
	if not _cut_d48879_24:
		_cut_d48879_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_order_supreme")
	var _cut: String
	return _cut
func step(dt: float) -> void :
	if not _cut_d48879_25:
		_cut_d48879_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:step")
func _record() -> void :
	if not _cut_d48879_26:
		_cut_d48879_26 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_record")
func _read_notes() -> void :
	if not _cut_d48879_27:
		_cut_d48879_27 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_read_notes")
func _read_wire() -> void :
	if not _cut_d48879_28:
		_cut_d48879_28 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_read_wire")
func _since(n: int) -> int:
	if not _cut_d48879_29:
		_cut_d48879_29 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_since")
	var _cut: int
	return _cut
func _deed(side: int, text: String, t: float) -> void :
	if not _cut_d48879_30:
		_cut_d48879_30 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_deed")
func _read_losses() -> void :
	if not _cut_d48879_31:
		_cut_d48879_31 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_read_losses")
func _judge_attacks() -> void :
	if not _cut_d48879_32:
		_cut_d48879_32 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_judge_attacks")
func _promote(side: int, a: int) -> void :
	if not _cut_d48879_33:
		_cut_d48879_33 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_promote")
func _promote_why(d: Dictionary) -> String:
	if not _cut_d48879_34:
		_cut_d48879_34 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_promote_why")
	var _cut: String
	return _cut
func _points(d: Dictionary) -> float:
	if not _cut_d48879_35:
		_cut_d48879_35 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_points")
	var _cut: float
	return _cut
func progress(side: int, a: int) -> float:
	if not _cut_d48879_36:
		_cut_d48879_36 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:progress")
	var _cut: float
	return _cut
func _objective_taken(side: int, a: int) -> void :
	if not _cut_d48879_37:
		_cut_d48879_37 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_objective_taken")
func _route_trained() -> void :
	if not _cut_d48879_38:
		_cut_d48879_38 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_route_trained")
var _routes_n: = 0
func _seen_routes() -> void :
	if not _cut_d48879_39:
		_cut_d48879_39 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_seen_routes")
func _new_trained() -> Array:
	if not _cut_d48879_40:
		_cut_d48879_40 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_new_trained")
	var _cut: Array
	return _cut
func _short_area(side: int, u: CampaignUnit) -> int:
	if not _cut_d48879_41:
		_cut_d48879_41 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_short_area")
	var _cut: int
	return _cut
func _think_t() -> float:
	if not _cut_d48879_42:
		_cut_d48879_42 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_think_t")
	var _cut: float
	return _cut
func _dwell() -> float:
	if not _cut_d48879_43:
		_cut_d48879_43 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_dwell")
	var _cut: float
	return _cut
func _calm_for() -> float:
	if not _cut_d48879_44:
		_cut_d48879_44 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_calm_for")
	var _cut: float
	return _cut
func think(side: int) -> void :
	if not _cut_d48879_45:
		_cut_d48879_45 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:think")
func _picture(side: int) -> Array:
	if not _cut_d48879_46:
		_cut_d48879_46 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_picture")
	var _cut: Array
	return _cut
func _player_plan(side: int, a: int) -> bool:
	if not _cut_d48879_47:
		_cut_d48879_47 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_player_plan")
	var _cut: bool
	return _cut
func _weak_fob(side: int, a: int, pic: Array) -> Vector2:
	if not _cut_d48879_48:
		_cut_d48879_48 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_weak_fob")
	var _cut: Vector2
	return _cut
func _pick_objective(side: int, a: int, pic: Array) -> int:
	if not _cut_d48879_49:
		_cut_d48879_49 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_pick_objective")
	var _cut: int
	return _cut
func _scout(side: int, pic: Array) -> void :
	if not _cut_d48879_50:
		_cut_d48879_50 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_scout")
func place_opening(side: int) -> int:
	if not _cut_d48879_51:
		_cut_d48879_51 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:place_opening")
	var _cut: int
	return _cut
func _say_stance(side: int, a: int, st: int, by: String) -> void :
	if not _cut_d48879_52:
		_cut_d48879_52 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_say_stance")
func _sup_deed(side: int, line: String) -> void :
	if not _cut_d48879_53:
		_cut_d48879_53 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_sup_deed")
func _letters(side: int, a: int) -> String:
	if not _cut_d48879_54:
		_cut_d48879_54 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_letters")
	var _cut: String
	return _cut
func _middle(side: int, a: int) -> Vector2:
	if not _cut_d48879_55:
		_cut_d48879_55 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:_middle")
	var _cut: Vector2
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_d48879_56:
		_cut_d48879_56 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:publish")
func save() -> Dictionary:
	if not _cut_d48879_57:
		_cut_d48879_57 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_d48879_58:
		_cut_d48879_58 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_d48879_59:
		_cut_d48879_59 = true
		print("[demo-cut] res://scripts/logistics/campaign_generals.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
