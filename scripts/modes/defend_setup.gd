class_name DefendSetup
extends RefCounted


static var _cut_33fab5_1: bool = false
static var _cut_33fab5_2: bool = false
static var _cut_33fab5_3: bool = false
static var _cut_33fab5_4: bool = false
static var _cut_33fab5_5: bool = false
static var _cut_33fab5_6: bool = false
static var _cut_33fab5_7: bool = false
static var _cut_33fab5_8: bool = false
static var _cut_33fab5_9: bool = false
static var _cut_33fab5_10: bool = false
static var _cut_33fab5_11: bool = false
static var _cut_33fab5_12: bool = false
static var _cut_33fab5_13: bool = false
static var _cut_33fab5_14: bool = false
static var _cut_33fab5_15: bool = false
static var _cut_33fab5_16: bool = false
static var _cut_33fab5_17: bool = false
static var _cut_33fab5_18: bool = false
static var _cut_33fab5_19: bool = false
static var _cut_33fab5_20: bool = false
static var _cut_33fab5_21: bool = false
static var _cut_33fab5_22: bool = false
static var _cut_33fab5_23: bool = false
static var _cut_33fab5_24: bool = false
static var _cut_33fab5_25: bool = false
static var _cut_33fab5_26: bool = false
const SAVE_PATH: = "user://defend.cfg"
const MAP_DOOR: = preload("res://scripts/world/map_door.gd")
const KEY: = "dsetup"
const BUILD_CHOICES: = [60, 150, 300, 480, 720, 1200]
const BREAK_CHOICES: = [20, 40, 75, 120, 180, 300]
const WAVE_LEN_CHOICES: = [120, 180, 240, 300, 420]
const STRENGTH_CHOICES: = [75, 100, 125, 150, 200]
const SUPPLY_CHOICES: = [50, 100, 150, 200, 300]
const WAVE_CHOICES: = [6, 10, 15, 20, 0]
const MATCH_ROWS: = ["type", "attack", "waves", "wavelen", "build", "break", "strength", "supply"]
const MAP_ROWS: = ["biome", "towns", "hills", "woods"]
const LABEL: = {"type": "Type", "attack": "Attack", "waves": "Waves", "wavelen": "Wave length", "build": "Setup time", 
	"break": "Break between waves", "strength": "Enemy strength", "supply": "Defenders' supply", "biome": "Biome", 
	"towns": "Towns", "hills": "Hills", "woods": "Woods"}
static var persist: = true
const PICTURE_W: = 384
const PICTURE_KEEP: = 6
const MARK: = Color(0.91, 0.78, 0.52)
const MARK_EDGE: = Color(0.1, 0.1, 0.11)
const OUTSIDE: = 0.8
static var _pictures: = {}
static var _picture_order: Array[String] = []
var kind: = Defend.Kind.LINE
var rule: = Defend.Rule.WAVES
var waves: = 10
var build: = 150
var wave_len: = 180
var brk: = 40
var strength: = 100
var supply: = 100
var biome: = MapGen.Biome.WINTER
var towns: = 2
var hills: = 0
var woods: = 1
var seed: = 1
var me: = "w1"
var who: = {}
var fog: = true
var black: = false
func _init() -> void :
	if not _cut_33fab5_1:
		_cut_33fab5_1 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:_init")
func match_rows() -> Array:
	if not _cut_33fab5_2:
		_cut_33fab5_2 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:match_rows")
	var _cut: Array
	return _cut
func map_rows() -> Array:
	if not _cut_33fab5_3:
		_cut_33fab5_3 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:map_rows")
	var _cut: Array
	return _cut
static func label(key: String) -> String:
	if not _cut_33fab5_4:
		_cut_33fab5_4 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:label")
	var _cut: String
	return _cut
func label_now(key: String) -> String:
	if not _cut_33fab5_5:
		_cut_33fab5_5 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:label_now")
	var _cut: String
	return _cut
func value(key: String) -> String:
	if not _cut_33fab5_6:
		_cut_33fab5_6 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:value")
	var _cut: String
	return _cut
func note(key: String) -> String:
	if not _cut_33fab5_7:
		_cut_33fab5_7 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:note")
	var _cut: String
	return _cut
static func _next(list: Array, cur: int) -> int:
	if not _cut_33fab5_8:
		_cut_33fab5_8 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:_next")
	var _cut: int
	return _cut
func step(key: String) -> void :
	if not _cut_33fab5_9:
		_cut_33fab5_9 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:step")
func reroll() -> void :
	if not _cut_33fab5_10:
		_cut_33fab5_10 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:reroll")
func settings() -> MapGen.Settings:
	if not _cut_33fab5_11:
		_cut_33fab5_11 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:settings")
	var _cut: MapGen.Settings
	return _cut
func picture() -> Dictionary:
	if not _cut_33fab5_12:
		_cut_33fab5_12 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:picture")
	var _cut: Dictionary
	return _cut
func _mark(img: Image, f: CampaignFront, t: MapGen.Settings) -> void :
	if not _cut_33fab5_13:
		_cut_33fab5_13 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:_mark")
static func _tile(img: Image, p: Vector2) -> void :
	if not _cut_33fab5_14:
		_cut_33fab5_14 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:_tile")
func map_line() -> String:
	if not _cut_33fab5_15:
		_cut_33fab5_15 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:map_line")
	var _cut: String
	return _cut
func apply(c: MatchConfig) -> void :
	if not _cut_33fab5_16:
		_cut_33fab5_16 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:apply")
func slot_rows() -> Array:
	if not _cut_33fab5_17:
		_cut_33fab5_17 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:slot_rows")
	var _cut: Array
	return _cut
func in_play(side: int) -> int:
	if not _cut_33fab5_18:
		_cut_33fab5_18 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:in_play")
	var _cut: int
	return _cut
func cap(seat: String) -> int:
	if not _cut_33fab5_19:
		_cut_33fab5_19 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:cap")
	var _cut: int
	return _cut
func can_start() -> String:
	if not _cut_33fab5_20:
		_cut_33fab5_20 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:can_start")
	var _cut: String
	return _cut
func text() -> String:
	if not _cut_33fab5_21:
		_cut_33fab5_21 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:text")
	var _cut: String
	return _cut
static func from_text(t: String) -> DefendSetup:
	if not _cut_33fab5_22:
		_cut_33fab5_22 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:from_text")
	var _cut: DefendSetup
	return _cut
static func of_lobby(lb) -> DefendSetup:
	if not _cut_33fab5_23:
		_cut_33fab5_23 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:of_lobby")
	var _cut: DefendSetup
	return _cut
static func step_lobby(lb, key: String) -> void :
	if not _cut_33fab5_24:
		_cut_33fab5_24 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:step_lobby")
func save() -> void :
	if not _cut_33fab5_25:
		_cut_33fab5_25 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:save")
static func load_saved() -> DefendSetup:
	if not _cut_33fab5_26:
		_cut_33fab5_26 = true
		print("[demo-cut] res://scripts/modes/defend_setup.gd:load_saved")
	var _cut: DefendSetup
	return _cut
