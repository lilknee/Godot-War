class_name MidgameStage
extends RefCounted


static var _cut_5f3b07_1: bool = false
static var _cut_5f3b07_2: bool = false
static var _cut_5f3b07_3: bool = false
static var _cut_5f3b07_4: bool = false
static var _cut_5f3b07_5: bool = false
static var _cut_5f3b07_6: bool = false
static var _cut_5f3b07_7: bool = false
static var _cut_5f3b07_8: bool = false
const SHEET: = "res://scripts/modes/skirmish_sheet.gd"
const DIALS: = [["truck_load", "mul"], ["delivery_interval", "div"], ["train_time", "div"], ["build_rate", "mul"], 
	["mp_refill", "mul"], ["mp_max", "mul"]]
const SAY_S: = 30.0
static var open_s: float = _arg_f("--midgame=", 0.0)
static var gained_s: = 0.0
static var speed: float = maxf(_arg_f("--midgame-x=", 4.0), 1.0)
var game: Node = null
var was: = {}
var on: = false
var done: = false
var _said_t: = -1000000000.0
static func _arg_f(prefix: String, dflt: float) -> float:
	for a: String in UserArgs.args:
		if a.begins_with(prefix):
			return float(a.substr(prefix.length()))
	return dflt
static func wanted() -> bool:
	if not _cut_5f3b07_1:
		_cut_5f3b07_1 = true
		print("[demo-cut] res://scripts/modes/midgame_stage.gd:wanted")
	var _cut: bool
	return _cut
func begin(g: Node) -> void :
	if not _cut_5f3b07_2:
		_cut_5f3b07_2 = true
		print("[demo-cut] res://scripts/modes/midgame_stage.gd:begin")
func tick(round_t: float) -> void :
	if not _cut_5f3b07_3:
		_cut_5f3b07_3 = true
		print("[demo-cut] res://scripts/modes/midgame_stage.gd:tick")
func restore() -> void :
	if not _cut_5f3b07_4:
		_cut_5f3b07_4 = true
		print("[demo-cut] res://scripts/modes/midgame_stage.gd:restore")
func _say(s: String) -> void :
	if not _cut_5f3b07_5:
		_cut_5f3b07_5 = true
		print("[demo-cut] res://scripts/modes/midgame_stage.gd:_say")
func _say_state(round_t: float, what: String) -> void :
	if not _cut_5f3b07_6:
		_cut_5f3b07_6 = true
		print("[demo-cut] res://scripts/modes/midgame_stage.gd:_say_state")
static func _num(v: float) -> String:
	if not _cut_5f3b07_7:
		_cut_5f3b07_7 = true
		print("[demo-cut] res://scripts/modes/midgame_stage.gd:_num")
	var _cut: String
	return _cut
static func _clock(s: float) -> String:
	if not _cut_5f3b07_8:
		_cut_5f3b07_8 = true
		print("[demo-cut] res://scripts/modes/midgame_stage.gd:_clock")
	var _cut: String
	return _cut
