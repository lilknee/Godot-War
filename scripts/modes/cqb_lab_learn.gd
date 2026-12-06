class_name CqbLabLearn
extends RefCounted


static var _cut_9f3d66_1: bool = false
static var _cut_9f3d66_2: bool = false
static var _cut_9f3d66_3: bool = false
static var _cut_9f3d66_4: bool = false
static var _cut_9f3d66_5: bool = false
static var _cut_9f3d66_6: bool = false
static var _cut_9f3d66_7: bool = false
static var _cut_9f3d66_8: bool = false
static var _cut_9f3d66_9: bool = false
static var _cut_9f3d66_10: bool = false
static var _cut_9f3d66_11: bool = false
static var _cut_9f3d66_12: bool = false
static var _cut_9f3d66_13: bool = false
static var _cut_9f3d66_14: bool = false
static var _cut_9f3d66_15: bool = false
static var _cut_9f3d66_16: bool = false
static var _cut_9f3d66_17: bool = false
static var _cut_9f3d66_18: bool = false
static var _cut_9f3d66_19: bool = false
static var _cut_9f3d66_20: bool = false
static var _cut_9f3d66_21: bool = false
static var _cut_9f3d66_22: bool = false
static var _cut_9f3d66_23: bool = false
static var _cut_9f3d66_24: bool = false
static var _cut_9f3d66_25: bool = false
static var _cut_9f3d66_26: bool = false
static var _cut_9f3d66_27: bool = false
static var _cut_9f3d66_28: bool = false
static var _cut_9f3d66_29: bool = false
static var _cut_9f3d66_30: bool = false
static var _cut_9f3d66_31: bool = false
static var _cut_9f3d66_32: bool = false
static var _cut_9f3d66_33: bool = false
static var _cut_9f3d66_34: bool = false
static var _cut_9f3d66_35: bool = false
const SWITCHES: = [
	["order", "AUTO ORDER", "order", "AUTO picked on the squad's card, against the plain attack click"], 
	["fireteam", "FIRE TEAM OUTSIDE", "held", "two rifles or three kept outside, firing on the windows till the entry"], 
	["blind", "BLIND FIRE AT THE DOOR", "held", "a man at a room's corner or its door fires round it blind more often"], 
	["narrow", "NARROW CORNERS", "rule", "the corner places of a narrow room"], 
	["wait", "SHOULDER HOLD", "rule", "a man waiting his turn holds on the doorway's shoulder"], 
	["doorpost", "NO DOOR POSTS", "rule", "no corner place at the door's own posts"], 
	["teamfirst", "TEAM ON THE WALL FIRST", "held", "the first grenade waits for the team on the wall"], 
]
const DEALT: = ["order", "fireteam", "blind"]
const S_ID: = 0
const S_WORD: = 1
const S_KIND: = 2
const S_WHAT: = 3
const HELD: = {"fireteam": ["res://scripts/ai/fire_team.gd", "on"], "blind": ["res://scripts/ai/cqb_blind.gd", "on"], 
	"teamfirst": ["res://scripts/ai/door_bowl.gd", "team_first_on"]}
const W_WON: = 0.45
const W_KEPT: = 0.25
const W_TIME: = 0.1
const W_CLEAN: = 0.2
const STALE_WON: = 0.25
const FAST_S: = 30.0
const SLOW_S: = 150.0
const FIRE_FROM: = 5
const GLITCH_AT: = {"half_turns": 2.0, "overlap_n": 29.0, "short_stays": 22.0, "idle_alive_s": 68.0, 
	"rifle_off_s": 3.2, "slide_s": 3.7}
const OWN_NADE: = 0.5
const VOTE: = {"bad": -0.25, "good": 0.15, "best": 0.3}
const KINDS: = ["trial", "best", "base"]
const KIND_WORDS: = {"trial": "a trial, every switch a coin", "best": "its best set so far", "base": "the lab as it is"}
const P_TRIAL: = 0.5
const P_BEST: = 0.3
const BEST_MARGIN: = 0.02
const BEST_MIN: = 5
const PRIOR_MEAN: = 0.5
const PRIOR_N: = 2.0
const MIN_SD: = 0.12
const SCENE_MIN: = 8
const SURE_MIN: = 20
const CALL: = 0.99
const LEAN: = 0.9
const KEEP_LAST: = 60
const FILE: = "learn.json"
const SHEET: = 3
const VARY: = preload("res://scripts/modes/cqb_lab_vary.gd")
static var held_on: bool = UserArgs.args.has("--cqblab-learn-all")
var dir: = ""
var code: = ""
var arms: = {}
var sets: = {}
var bests: = {}
var kinds: = {}
var rounds: = 0
var dealt: = {}
var _last: = {}
var _order: Array = []
var _held_was: = {}
var base_seen: = {}
static func _blank() -> Dictionary:
	if not _cut_9f3d66_1:
		_cut_9f3d66_1 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:_blank")
	var _cut: Dictionary
	return _cut
static func _plain() -> Dictionary:
	if not _cut_9f3d66_2:
		_cut_9f3d66_2 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:_plain")
	var _cut: Dictionary
	return _cut
static func dealt_here(id: String) -> bool:
	if not _cut_9f3d66_3:
		_cut_9f3d66_3 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:dealt_here")
	var _cut: bool
	return _cut
static func active() -> Array:
	if not _cut_9f3d66_4:
		_cut_9f3d66_4 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:active")
	var _cut: Array
	return _cut
static func cannot(att: int) -> Array:
	if not _cut_9f3d66_5:
		_cut_9f3d66_5 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:cannot")
	var _cut: Array
	return _cut
func _fresh() -> void :
	if not _cut_9f3d66_6:
		_cut_9f3d66_6 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:_fresh")
func open(folder: String, stamp: String) -> void :
	if not _cut_9f3d66_7:
		_cut_9f3d66_7 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:open")
static func _read_cell(src: Dictionary, with_by: bool) -> Dictionary:
	if not _cut_9f3d66_8:
		_cut_9f3d66_8 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:_read_cell")
	var _cut: Dictionary
	return _cut
static func _read_table(src: Variant, into: Dictionary) -> void :
	if not _cut_9f3d66_9:
		_cut_9f3d66_9 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:_read_table")
func save() -> void :
	if not _cut_9f3d66_10:
		_cut_9f3d66_10 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:save")
static func parts(rec: Dictionary) -> Dictionary:
	if not _cut_9f3d66_11:
		_cut_9f3d66_11 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:parts")
	var _cut: Dictionary
	return _cut
static func score(rec: Dictionary) -> float:
	if not _cut_9f3d66_12:
		_cut_9f3d66_12 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:score")
	var _cut: float
	return _cut
func _cell(id: String, v: int, letter: String) -> Dictionary:
	if not _cut_9f3d66_13:
		_cut_9f3d66_13 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:_cell")
	var _cut: Dictionary
	return _cut
static func smooth(c: Dictionary) -> float:
	if not _cut_9f3d66_14:
		_cut_9f3d66_14 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:smooth")
	var _cut: float
	return _cut
func best_set(letter: String, base: Dictionary = {}) -> Dictionary:
	if not _cut_9f3d66_15:
		_cut_9f3d66_15 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:best_set")
	var _cut: Dictionary
	return _cut
func best_said() -> String:
	if not _cut_9f3d66_16:
		_cut_9f3d66_16 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:best_said")
	var _cut: String
	return _cut
func deal(letter: String, rng: RandomNumberGenerator, base: Dictionary, without: Array = []) -> Dictionary:
	if not _cut_9f3d66_17:
		_cut_9f3d66_17 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:deal")
	var _cut: Dictionary
	return _cut
static func arm_words(arm: Dictionary) -> String:
	if not _cut_9f3d66_18:
		_cut_9f3d66_18 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:arm_words")
	var _cut: String
	return _cut
static func arm_said(arm: Dictionary) -> String:
	if not _cut_9f3d66_19:
		_cut_9f3d66_19 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:arm_said")
	var _cut: String
	return _cut
static func _put(c: Dictionary, x: float, k: float) -> void :
	if not _cut_9f3d66_20:
		_cut_9f3d66_20 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:_put")
func _count(arm: Dictionary, how: String, letter: String, x: float, k: float) -> void :
	if not _cut_9f3d66_21:
		_cut_9f3d66_21 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:_count")
func scored(rec: Dictionary) -> void :
	if not _cut_9f3d66_22:
		_cut_9f3d66_22 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:scored")
func voted(rid: String, what: String) -> void :
	if not _cut_9f3d66_23:
		_cut_9f3d66_23 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:voted")
static func phi(z: float) -> float:
	if not _cut_9f3d66_24:
		_cut_9f3d66_24 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:phi")
	var _cut: float
	return _cut
static func stat(c: Dictionary) -> Dictionary:
	if not _cut_9f3d66_25:
		_cut_9f3d66_25 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:stat")
	var _cut: Dictionary
	return _cut
static func sure_of(a: Dictionary, b: Dictionary) -> float:
	if not _cut_9f3d66_26:
		_cut_9f3d66_26 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:sure_of")
	var _cut: float
	return _cut
static func says_of(sure: float, up: String, down: String) -> String:
	if not _cut_9f3d66_27:
		_cut_9f3d66_27 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:says_of")
	var _cut: String
	return _cut
func table() -> Array:
	if not _cut_9f3d66_28:
		_cut_9f3d66_28 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:table")
	var _cut: Array
	return _cut
func headline() -> Dictionary:
	if not _cut_9f3d66_29:
		_cut_9f3d66_29 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:headline")
	var _cut: Dictionary
	return _cut
func table_words() -> PackedStringArray:
	if not _cut_9f3d66_30:
		_cut_9f3d66_30 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:table_words")
	var _cut: PackedStringArray
	return _cut
func page_rows() -> Array:
	if not _cut_9f3d66_31:
		_cut_9f3d66_31 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:page_rows")
	var _cut: Array
	return _cut
static func cap(text: String) -> String:
	if not _cut_9f3d66_32:
		_cut_9f3d66_32 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:cap")
	var _cut: String
	return _cut
func held_now() -> Dictionary:
	if not _cut_9f3d66_33:
		_cut_9f3d66_33 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:held_now")
	var _cut: Dictionary
	return _cut
func apply_held(arm: Dictionary) -> void :
	if not _cut_9f3d66_34:
		_cut_9f3d66_34 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:apply_held")
func restore_held() -> void :
	if not _cut_9f3d66_35:
		_cut_9f3d66_35 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_learn.gd:restore_held")
