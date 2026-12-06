class_name SkirmishWatch
extends RefCounted


static var _cut_6bb3db_1: bool = false
static var _cut_6bb3db_2: bool = false
static var _cut_6bb3db_3: bool = false
static var _cut_6bb3db_4: bool = false
static var _cut_6bb3db_5: bool = false
static var _cut_6bb3db_6: bool = false
static var _cut_6bb3db_7: bool = false
static var _cut_6bb3db_8: bool = false
static var _cut_6bb3db_9: bool = false
static var _cut_6bb3db_10: bool = false
static var _cut_6bb3db_11: bool = false
static var _cut_6bb3db_12: bool = false
static var _cut_6bb3db_13: bool = false
static var _cut_6bb3db_14: bool = false
static var _cut_6bb3db_15: bool = false
static var _cut_6bb3db_16: bool = false
static var _cut_6bb3db_17: bool = false
static var _cut_6bb3db_18: bool = false
static var _cut_6bb3db_19: bool = false
static var _cut_6bb3db_20: bool = false
static var _cut_6bb3db_21: bool = false
static var _cut_6bb3db_22: bool = false
static var _cut_6bb3db_23: bool = false
static var _cut_6bb3db_24: bool = false
static var _cut_6bb3db_25: bool = false
static var _cut_6bb3db_26: bool = false
static var _cut_6bb3db_27: bool = false
static var _cut_6bb3db_28: bool = false
const WATCH_S: = 240.0
const IDLE_S: = 30.0
const RULES: = {
	"price up": "A unit's price raised a quarter or more.", 
	"price down": "A unit's price lowered a fifth or more.", 
	"supply cut": "The supply a delivery brings cut a quarter or more.", 
	"lorries lost": "Two of his lorries lost within a minute.", 
	"base lost": "A base of his lost.", 
}
var lab = null
var game: Game = null
var watch_s: = WATCH_S
var sums: = {}
var purchases: = {}
var watches: Array = []
var _sec: = 0.0
var _pass_n: = {}
var _pass_word: = {}
var _note: = {}
var _groups: = {}
var _wrecks: = {}
var _lorry_lost: = {}
var _last_buy: = {}
var _last_act: = {}
var _formed_at: = {}
var _connected: = false
func _init(l, g: Game) -> void :
	if not _cut_6bb3db_1:
		_cut_6bb3db_1 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:_init")
func begin() -> void :
	if not _cut_6bb3db_2:
		_cut_6bb3db_2 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:begin")
func _m() -> float:
	if not _cut_6bb3db_3:
		_cut_6bb3db_3 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:_m")
	var _cut: float
	return _cut
static func name_of(what: String, kind: int, unit: int) -> String:
	if not _cut_6bb3db_4:
		_cut_6bb3db_4 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:name_of")
	var _cut: String
	return _cut
static func key_of(what: String, kind: int, unit: int) -> String:
	if not _cut_6bb3db_5:
		_cut_6bb3db_5 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:key_of")
	var _cut: String
	return _cut
func _on_bought(team: int, what: String, kind: int, unit: int, price: float) -> void :
	if not _cut_6bb3db_6:
		_cut_6bb3db_6 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:_on_bought")
func _on_base_lost(f: Fob) -> void :
	if not _cut_6bb3db_7:
		_cut_6bb3db_7 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:_on_base_lost")
func delivered(team: int, amount: float) -> void :
	if not _cut_6bb3db_8:
		_cut_6bb3db_8 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:delivered")
func tick(delta: float) -> void :
	if not _cut_6bb3db_9:
		_cut_6bb3db_9 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:tick")
func changed(id: String, from: float, to: float) -> void :
	if not _cut_6bb3db_10:
		_cut_6bb3db_10 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:changed")
static func rule_for(id: String, from: float, to: float) -> String:
	if not _cut_6bb3db_11:
		_cut_6bb3db_11 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:rule_for")
	var _cut: String
	return _cut
func _watching(rule: String, team: int) -> bool:
	if not _cut_6bb3db_12:
		_cut_6bb3db_12 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:_watching")
	var _cut: bool
	return _cut
func _open(w: Dictionary, teams: Array) -> void :
	if not _cut_6bb3db_13:
		_cut_6bb3db_13 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:_open")
static func id_name(id: String) -> String:
	if not _cut_6bb3db_14:
		_cut_6bb3db_14 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:id_name")
	var _cut: String
	return _cut
func tally(team: int, m0: float, m1: float, thing: String) -> Dictionary:
	if not _cut_6bb3db_15:
		_cut_6bb3db_15 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:tally")
	var _cut: Dictionary
	return _cut
func _judge_due(m: float, ending: bool) -> void :
	if not _cut_6bb3db_16:
		_cut_6bb3db_16 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:_judge_due")
func _formed_since(team: int, m0: float) -> int:
	if not _cut_6bb3db_17:
		_cut_6bb3db_17 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:_formed_since")
	var _cut: int
	return _cut
static func judge_price(up: bool, before: Dictionary, after: Dictionary, span_before: float, span_after: float) -> Array:
	if not _cut_6bb3db_18:
		_cut_6bb3db_18 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:judge_price")
	var _cut: Array
	return _cut
static func judge_supply(before: Dictionary, after: Dictionary) -> Array:
	if not _cut_6bb3db_19:
		_cut_6bb3db_19 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:judge_supply")
	var _cut: Array
	return _cut
static func _clock(secs: float) -> String:
	if not _cut_6bb3db_20:
		_cut_6bb3db_20 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:_clock")
	var _cut: String
	return _cut
func finish() -> void :
	if not _cut_6bb3db_21:
		_cut_6bb3db_21 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:finish")
func words() -> Array:
	if not _cut_6bb3db_22:
		_cut_6bb3db_22 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:words")
	var _cut: Array
	return _cut
static func thing_word(id: String) -> String:
	if not _cut_6bb3db_23:
		_cut_6bb3db_23 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:thing_word")
	var _cut: String
	return _cut
static func _num(v: float) -> String:
	if not _cut_6bb3db_24:
		_cut_6bb3db_24 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:_num")
	var _cut: String
	return _cut
func measures(team: int) -> Dictionary:
	if not _cut_6bb3db_25:
		_cut_6bb3db_25 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:measures")
	var _cut: Dictionary
	return _cut
static func _whole(d: Dictionary) -> Dictionary:
	if not _cut_6bb3db_26:
		_cut_6bb3db_26 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:_whole")
	var _cut: Dictionary
	return _cut
static func _top(d: Dictionary, n: int) -> Dictionary:
	if not _cut_6bb3db_27:
		_cut_6bb3db_27 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:_top")
	var _cut: Dictionary
	return _cut
func watch_recs() -> Array:
	if not _cut_6bb3db_28:
		_cut_6bb3db_28 = true
		print("[demo-cut] res://scripts/modes/skirmish_watch.gd:watch_recs")
	var _cut: Array
	return _cut
