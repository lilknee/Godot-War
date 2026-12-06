class_name AssaultTest
extends Node


static var _cut_a57b21_1: bool = false
static var _cut_a57b21_2: bool = false
static var _cut_a57b21_3: bool = false
static var _cut_a57b21_4: bool = false
static var _cut_a57b21_5: bool = false
static var _cut_a57b21_6: bool = false
static var _cut_a57b21_7: bool = false
static var _cut_a57b21_8: bool = false
static var _cut_a57b21_9: bool = false
static var _cut_a57b21_10: bool = false
static var _cut_a57b21_11: bool = false
static var _cut_a57b21_12: bool = false
static var _cut_a57b21_13: bool = false
static var _cut_a57b21_14: bool = false
static var _cut_a57b21_15: bool = false
static var _cut_a57b21_16: bool = false
static var _cut_a57b21_17: bool = false
static var _cut_a57b21_18: bool = false
static var _cut_a57b21_19: bool = false
const SCENES: = ["position", "trench", "house"]
var g: Game = null
var scene: = "position"
var gap: = 110.0
var extra: = 1
var way: = "bare"
var seed: = 4242
var map: = "winter"
var site: = 0
var staged: = false
var e: = Vector3.ZERO
var away: = Vector3.FORWARD
var a: = Vector3.ZERO
var ours: Array = []
var theirs: Array = []
var squad: Squad = null
var second: = ""
var squad2: Squad = null
var failed: = ""
var mortar: = false
var drone: = false
var support: Array = []
var coming: = false
static func wanted() -> bool:
	if not _cut_a57b21_1:
		_cut_a57b21_1 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:wanted")
	var _cut: bool
	return _cut
static func begin(game: Game) -> AssaultTest:
	if not _cut_a57b21_2:
		_cut_a57b21_2 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:begin")
	var _cut: AssaultTest
	return _cut
func start() -> void :
	if not _cut_a57b21_3:
		_cut_a57b21_3 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:start")
func ready_to_stage() -> bool:
	if not _cut_a57b21_4:
		_cut_a57b21_4 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:ready_to_stage")
	var _cut: bool
	return _cut
func _process(_delta: float) -> void :
	if not _cut_a57b21_5:
		_cut_a57b21_5 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:_process")
func stage() -> void :
	if not _cut_a57b21_6:
		_cut_a57b21_6 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:stage")
func _make_squad() -> void :
	if not _cut_a57b21_7:
		_cut_a57b21_7 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:_make_squad")
static func flat(p: Vector3, q: Vector3) -> float:
	if not _cut_a57b21_8:
		_cut_a57b21_8 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:flat")
	var _cut: float
	return _cut
func in_house(p: Vector3, pad: float) -> bool:
	if not _cut_a57b21_9:
		_cut_a57b21_9 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:in_house")
	var _cut: bool
	return _cut
func _put(s: Soldier, p: Vector3, face: Vector3) -> void :
	if not _cut_a57b21_10:
		_cut_a57b21_10 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:_put")
func _open_ground(p: Vector3) -> Vector3:
	if not _cut_a57b21_11:
		_cut_a57b21_11 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:_open_ground")
	var _cut: Vector3
	return _cut
func _line_ours(face: Vector3) -> void :
	if not _cut_a57b21_12:
		_cut_a57b21_12 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:_line_ours")
func _cover_on(at: Vector3, dir: Vector3, far: float) -> float:
	if not _cut_a57b21_13:
		_cut_a57b21_13 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:_cover_on")
	var _cut: float
	return _cut
func _way_in(at: Vector3, far: float) -> Vector3:
	if not _cut_a57b21_14:
		_cut_a57b21_14 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:_way_in")
	var _cut: Vector3
	return _cut
const SITE_APART: = 55.0
func _held_ground() -> Vector3:
	if not _cut_a57b21_15:
		_cut_a57b21_15 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:_held_ground")
	var _cut: Vector3
	return _cut
func _stage_position() -> bool:
	if not _cut_a57b21_16:
		_cut_a57b21_16 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:_stage_position")
	var _cut: bool
	return _cut
func _field_open(m: Vector2, f: Vector2) -> bool:
	if not _cut_a57b21_17:
		_cut_a57b21_17 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:_field_open")
	var _cut: bool
	return _cut
func _stage_trench() -> bool:
	if not _cut_a57b21_18:
		_cut_a57b21_18 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:_stage_trench")
	var _cut: bool
	return _cut
func _stage_house() -> bool:
	if not _cut_a57b21_19:
		_cut_a57b21_19 = true
		print("[demo-cut] res://scripts/modes/assault_test.gd:_stage_house")
	var _cut: bool
	return _cut
