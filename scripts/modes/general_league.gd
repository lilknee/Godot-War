class_name GeneralLeague
extends RefCounted


static var _cut_129257_1: bool = false
static var _cut_129257_2: bool = false
static var _cut_129257_3: bool = false
static var _cut_129257_4: bool = false
static var _cut_129257_5: bool = false
static var _cut_129257_6: bool = false
static var _cut_129257_7: bool = false
static var _cut_129257_8: bool = false
static var _cut_129257_9: bool = false
static var _cut_129257_10: bool = false
static var _cut_129257_11: bool = false
static var _cut_129257_12: bool = false
static var _cut_129257_13: bool = false
static var _cut_129257_14: bool = false
static var _cut_129257_15: bool = false
static var _cut_129257_16: bool = false
static var _cut_129257_17: bool = false
static var _cut_129257_18: bool = false
static var _cut_129257_19: bool = false
static var _cut_129257_20: bool = false
static var _cut_129257_21: bool = false
static var _cut_129257_22: bool = false
static var _cut_129257_23: bool = false
static var _cut_129257_24: bool = false
static var _cut_129257_25: bool = false
static var _cut_129257_26: bool = false
static var _cut_129257_27: bool = false
static var _cut_129257_28: bool = false
static var _cut_129257_29: bool = false
static var _cut_129257_30: bool = false
static var _cut_129257_31: bool = false
static var _cut_129257_32: bool = false
static var _cut_129257_33: bool = false
static var _cut_129257_34: bool = false
static var _cut_129257_35: bool = false
static var _cut_129257_36: bool = false
static var _cut_129257_37: bool = false
static var _cut_129257_38: bool = false
static var _cut_129257_39: bool = false
static var _cut_129257_40: bool = false
static var _cut_129257_41: bool = false
static var _cut_129257_42: bool = false
static var _cut_129257_43: bool = false
const ROSTER: = preload("res://scripts/logistics/general_roster.gd")
const LEARN_PATH: = "res://scripts/modes/general_learn.gd"
static var asked: bool = UserArgs.args.has("--league")
const ARMIES: = [[0, 1], [1, 0]]
const MAPS: = ["EASTERN FRONTLINE VILLAGE"]
const SIZES: = ["MEDIUM", "LARGE"]
const FIRST_PAIRS: = 28
const CYCLE: = ["T", "L", "T", "C", "T"]
const TRIAL_Q: = 0.2
const W_GROUND: = 0.45
const W_FORCE: = 0.35
const W_KILLS: = 0.2
const SPAN: = 0.45
const SPEED_MIN: = 0.85
const SCREEN_BASE: = 1000000
const PICK_BASE: = 2000000
const CFG_V: = 2
const WON_AT: = 0.55
var lab: Node = null
var on: = false
var mode: = "off"
var first: = "experimental"
var second: = "experimental_v2"
var _picks: = 0
var demo_records: Array = []
var dir: = ""
var worker: = 0
var workers: = 1
var screen: = true
var lane: = "screen"
var state: = {}
var pair: = {}
var leg: = 0
var _wall0: = 0.0
var _done: = {}
func setup(l: Node) -> void :
	if not _cut_129257_1:
		_cut_129257_1 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:setup")
static func offered() -> bool:
	if not _cut_129257_2:
		_cut_129257_2 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:offered")
	var _cut: bool
	return _cut
static func default_mode() -> String:
	if not _cut_129257_3:
		_cut_129257_3 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:default_mode")
	var _cut: String
	return _cut
var _view_t: = 0
var _view_m: = 0
func view() -> Dictionary:
	if not _cut_129257_4:
		_cut_129257_4 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:view")
	var _cut: Dictionary
	return _cut
func who(team: int) -> String:
	if not _cut_129257_5:
		_cut_129257_5 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:who")
	var _cut: String
	return _cut
static func league_dir(rec_dir: String, of_screen: bool, named: = "", own_place: = false) -> String:
	if not _cut_129257_6:
		_cut_129257_6 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:league_dir")
	var _cut: String
	return _cut
func _own_cfg() -> Dictionary:
	if not _cut_129257_7:
		_cut_129257_7 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:_own_cfg")
	var _cut: Dictionary
	return _cut
func _save_cfg() -> void :
	if not _cut_129257_8:
		_cut_129257_8 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:_save_cfg")
static func _known(id: String) -> String:
	if not _cut_129257_9:
		_cut_129257_9 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:_known")
	var _cut: String
	return _cut
func _join() -> void :
	if not _cut_129257_10:
		_cut_129257_10 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:_join")
func set_mode(m: String) -> void :
	if not _cut_129257_11:
		_cut_129257_11 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:set_mode")
func set_pick(side: int, id: String) -> void :
	if not _cut_129257_12:
		_cut_129257_12 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:set_pick")
func set_on(v: bool) -> void :
	if not _cut_129257_13:
		_cut_129257_13 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:set_on")
static func kind_of(j: int) -> String:
	if not _cut_129257_14:
		_cut_129257_14 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:kind_of")
	var _cut: String
	return _cut
static func league_index(j: int) -> int:
	if not _cut_129257_15:
		_cut_129257_15 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:league_index")
	var _cut: int
	return _cut
static func pairings() -> Array:
	if not _cut_129257_16:
		_cut_129257_16 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:pairings")
	var _cut: Array
	return _cut
func _maps() -> Array:
	if not _cut_129257_17:
		_cut_129257_17 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:_maps")
	var _cut: Array
	return _cut
func _sizes() -> Array:
	if not _cut_129257_18:
		_cut_129257_18 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:_sizes")
	var _cut: Array
	return _cut
func _deal(j: int) -> Dictionary:
	if not _cut_129257_19:
		_cut_129257_19 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:_deal")
	var _cut: Dictionary
	return _cut
static func pair_word(j: int) -> String:
	if not _cut_129257_20:
		_cut_129257_20 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:pair_word")
	var _cut: String
	return _cut
func met() -> Dictionary:
	if not _cut_129257_21:
		_cut_129257_21 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:met")
	var _cut: Dictionary
	return _cut
func _least_met(all: Array) -> int:
	if not _cut_129257_22:
		_cut_129257_22 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:_least_met")
	var _cut: int
	return _cut
func fixtures(n: int) -> Array:
	if not _cut_129257_23:
		_cut_129257_23 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:fixtures")
	var _cut: Array
	return _cut
func results(n: int) -> Array:
	if not _cut_129257_24:
		_cut_129257_24 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:results")
	var _cut: Array
	return _cut
static func _coin(rng: RandomNumberGenerator) -> Dictionary:
	if not _cut_129257_25:
		_cut_129257_25 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:_coin")
	var _cut: Dictionary
	return _cut
static func moved(base: Dictionary, x: Dictionary, id: String, name: String) -> Dictionary:
	if not _cut_129257_26:
		_cut_129257_26 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:moved")
	var _cut: Dictionary
	return _cut
func pick() -> Dictionary:
	if not _cut_129257_27:
		_cut_129257_27 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:pick")
	var _cut: Dictionary
	return _cut
func lay(c: MatchConfig, p: Dictionary) -> void :
	if not _cut_129257_28:
		_cut_129257_28 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:lay")
func sides_now() -> Array:
	if not _cut_129257_29:
		_cut_129257_29 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:sides_now")
	var _cut: Array
	return _cut
func began() -> void :
	if not _cut_129257_30:
		_cut_129257_30 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:began")
func words() -> String:
	if not _cut_129257_31:
		_cut_129257_31 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:words")
	var _cut: String
	return _cut
func standing(lost: Array) -> Array:
	if not _cut_129257_32:
		_cut_129257_32 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:standing")
	var _cut: Array
	return _cut
static func score_of(st: Array, winner: int) -> Array:
	if not _cut_129257_33:
		_cut_129257_33 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:score_of")
	var _cut: Array
	return _cut
func close(rec: Dictionary) -> void :
	if not _cut_129257_34:
		_cut_129257_34 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:close")
func keep() -> void :
	if not _cut_129257_35:
		_cut_129257_35 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:keep")
static func line_attrs(rec: Dictionary) -> Dictionary:
	if not _cut_129257_36:
		_cut_129257_36 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:line_attrs")
	var _cut: Dictionary
	return _cut
static func _nums(g: Dictionary) -> String:
	if not _cut_129257_37:
		_cut_129257_37 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:_nums")
	var _cut: String
	return _cut
static func _x_words(x: Dictionary) -> String:
	if not _cut_129257_38:
		_cut_129257_38 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:_x_words")
	var _cut: String
	return _cut
func records() -> Array:
	if not _cut_129257_39:
		_cut_129257_39 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:records")
	var _cut: Array
	return _cut
func _load_state() -> void :
	if not _cut_129257_40:
		_cut_129257_40 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:_load_state")
func _save_state() -> void :
	if not _cut_129257_41:
		_cut_129257_41 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:_save_state")
func _resume() -> void :
	if not _cut_129257_42:
		_cut_129257_42 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:_resume")
func _next_j() -> int:
	if not _cut_129257_43:
		_cut_129257_43 = true
		print("[demo-cut] res://scripts/modes/general_league.gd:_next_j")
	var _cut: int
	return _cut
