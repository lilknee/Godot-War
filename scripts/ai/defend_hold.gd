class_name DefendHold
extends RefCounted


static var _cut_fccd01_1: bool = false
static var _cut_fccd01_2: bool = false
static var _cut_fccd01_3: bool = false
static var _cut_fccd01_4: bool = false
static var _cut_fccd01_5: bool = false
static var _cut_fccd01_6: bool = false
static var _cut_fccd01_7: bool = false
static var _cut_fccd01_8: bool = false
static var _cut_fccd01_9: bool = false
static var _cut_fccd01_10: bool = false
static var _cut_fccd01_11: bool = false
static var _cut_fccd01_12: bool = false
static var _cut_fccd01_13: bool = false
static var _cut_fccd01_14: bool = false
static var _cut_fccd01_15: bool = false
static var _cut_fccd01_16: bool = false
const FIELD_ORDER: = preload("res://scripts/ai/field_order.gd")
const THINK: = 3.0
const LINE_OUT: = 34.0
const FLANK_OUT: = 46.0
const RESERVE_BACK: = 44.0
const HULL_BACK: = 30.0
const SUPPORT_BACK: = 64.0
const LINE_HALF: = 56.0
const WORKS_KEEP: = 40.0
const BELT_OUT: = 82.0
const BELT_HALF: = 46.0
const BELT_SUPPLY: = 180.0
const SANDBAG_SUPPLY: = 1100.0
const MORTAR_KNOT: = 3
const MORTAR_FRESH: = 12.0
const MORTAR_SAFE: = 42.0
const MORTAR_GAP: = 20.0
const MORTAR_ROUNDS: = 4
const MAN_S: = 22.0
const WORK_R: = 150.0
const WORK_NEAR: = 64.0
const WORK_ROLE: = 30
const COUNTER_AT: = 0.35
const WARN_TURN: = 0.6
const REFACE: = 0.3
const COUNTER_OFF: = 0.05
const EARLY_BACK: = 0.7
var defend = null
var hunt = null
var game: Node = null
var seats: = {}
var lines: = 0
var counters: = 0
var bought: = 0
var missions: = 0
var refaced: = 0
var _t: = 0.0
var _mortar_t: = {}
func _init(d) -> void :
	if not _cut_fccd01_1:
		_cut_fccd01_1 = true
		print("[demo-cut] res://scripts/ai/defend_hold.gd:_init")
func take(p) -> void :
	if not _cut_fccd01_2:
		_cut_fccd01_2 = true
		print("[demo-cut] res://scripts/ai/defend_hold.gd:take")
func fall_back() -> void :
	if not _cut_fccd01_3:
		_cut_fccd01_3 = true
		print("[demo-cut] res://scripts/ai/defend_hold.gd:fall_back")
func tick(step: float) -> void :
	if not _cut_fccd01_4:
		_cut_fccd01_4 = true
		print("[demo-cut] res://scripts/ai/defend_hold.gd:tick")
func open_works(team: int, at: Vector3) -> Array:
	if not _cut_fccd01_5:
		_cut_fccd01_5 = true
		print("[demo-cut] res://scripts/ai/defend_hold.gd:open_works")
	var _cut: Array
	return _cut
func _quiet() -> bool:
	if not _cut_fccd01_6:
		_cut_fccd01_6 = true
		print("[demo-cut] res://scripts/ai/defend_hold.gd:_quiet")
	var _cut: bool
	return _cut
func _work(p) -> bool:
	if not _cut_fccd01_7:
		_cut_fccd01_7 = true
		print("[demo-cut] res://scripts/ai/defend_hold.gd:_work")
	var _cut: bool
	return _cut
func _squads(p) -> Array:
	if not _cut_fccd01_8:
		_cut_fccd01_8 = true
		print("[demo-cut] res://scripts/ai/defend_hold.gd:_squads")
	var _cut: Array
	return _cut
func _front(p) -> Vector3:
	if not _cut_fccd01_9:
		_cut_fccd01_9 = true
		print("[demo-cut] res://scripts/ai/defend_hold.gd:_front")
	var _cut: Vector3
	return _cut
func _warned_front() -> Vector3:
	if not _cut_fccd01_10:
		_cut_fccd01_10 = true
		print("[demo-cut] res://scripts/ai/defend_hold.gd:_warned_front")
	var _cut: Vector3
	return _cut
func _post(p) -> void :
	if not _cut_fccd01_11:
		_cut_fccd01_11 = true
		print("[demo-cut] res://scripts/ai/defend_hold.gd:_post")
func _counter(p) -> void :
	if not _cut_fccd01_12:
		_cut_fccd01_12 = true
		print("[demo-cut] res://scripts/ai/defend_hold.gd:_counter")
func _dig(p) -> void :
	if not _cut_fccd01_13:
		_cut_fccd01_13 = true
		print("[demo-cut] res://scripts/ai/defend_hold.gd:_dig")
func _fire_support(p) -> void :
	if not _cut_fccd01_14:
		_cut_fccd01_14 = true
		print("[demo-cut] res://scripts/ai/defend_hold.gd:_fire_support")
func shop(p) -> void :
	if not _cut_fccd01_15:
		_cut_fccd01_15 = true
		print("[demo-cut] res://scripts/ai/defend_hold.gd:shop")
func _has(p, kind: int) -> bool:
	if not _cut_fccd01_16:
		_cut_fccd01_16 = true
		print("[demo-cut] res://scripts/ai/defend_hold.gd:_has")
	var _cut: bool
	return _cut
