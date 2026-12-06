class_name DefendIncoming
extends RefCounted


static var _cut_726447_1: bool = false
static var _cut_726447_2: bool = false
static var _cut_726447_3: bool = false
static var _cut_726447_4: bool = false
static var _cut_726447_5: bool = false
static var _cut_726447_6: bool = false
static var _cut_726447_7: bool = false
static var _cut_726447_8: bool = false
static var _cut_726447_9: bool = false
static var _cut_726447_10: bool = false
static var _cut_726447_11: bool = false
static var _cut_726447_12: bool = false
static var _cut_726447_13: bool = false
static var _cut_726447_14: bool = false
static var _cut_726447_15: bool = false
static var _cut_726447_16: bool = false
static var _cut_726447_17: bool = false
const LANE_K: = 0.62
const SHARE_GAP: = 24.0
const SHOW_INTO_FIGHT: = 50.0
const FADE: = 10.0
static var enabled: bool = not UserArgs.args.has("--nodefendwarn")
var defend = null
var ways: Array = []
var of_seat: = {}
var wave: = 0
var point: = 0
var serial: = 0
var _last_lane: = -9
func _init(d) -> void :
	if not _cut_726447_1:
		_cut_726447_1 = true
		print("[demo-cut] res://scripts/modes/defend_incoming.gd:_init")
func has_plan() -> bool:
	if not _cut_726447_2:
		_cut_726447_2 = true
		print("[demo-cut] res://scripts/modes/defend_incoming.gd:has_plan")
	var _cut: bool
	return _cut
func clear() -> void :
	if not _cut_726447_3:
		_cut_726447_3 = true
		print("[demo-cut] res://scripts/modes/defend_incoming.gd:clear")
func plan(next_wave: int, s: int, fronts: int) -> void :
	if not _cut_726447_4:
		_cut_726447_4 = true
		print("[demo-cut] res://scripts/modes/defend_incoming.gd:plan")
func _plan_ring(seats: Array, fronts: int, next_wave: int) -> void :
	if not _cut_726447_5:
		_cut_726447_5 = true
		print("[demo-cut] res://scripts/modes/defend_incoming.gd:_plan_ring")
func _plan_line(seats: Array, s: int, fronts: int, next_wave: int) -> void :
	if not _cut_726447_6:
		_cut_726447_6 = true
		print("[demo-cut] res://scripts/modes/defend_incoming.gd:_plan_line")
func _pick_lanes(n: int, next_wave: int, s: int) -> Array:
	if not _cut_726447_7:
		_cut_726447_7 = true
		print("[demo-cut] res://scripts/modes/defend_incoming.gd:_pick_lanes")
	var _cut: Array
	return _cut
func _way_line(lane: int) -> Dictionary:
	if not _cut_726447_8:
		_cut_726447_8 = true
		print("[demo-cut] res://scripts/modes/defend_incoming.gd:_way_line")
	var _cut: Dictionary
	return _cut
func lat_of_lane(lane: int) -> float:
	if not _cut_726447_9:
		_cut_726447_9 = true
		print("[demo-cut] res://scripts/modes/defend_incoming.gd:lat_of_lane")
	var _cut: float
	return _cut
func _shares(seats: Array) -> void :
	if not _cut_726447_10:
		_cut_726447_10 = true
		print("[demo-cut] res://scripts/modes/defend_incoming.gd:_shares")
func way_index(p, front: = 0) -> int:
	if not _cut_726447_11:
		_cut_726447_11 = true
		print("[demo-cut] res://scripts/modes/defend_incoming.gd:way_index")
	var _cut: int
	return _cut
func way_of(p, front: = 0) -> Dictionary:
	if not _cut_726447_12:
		_cut_726447_12 = true
		print("[demo-cut] res://scripts/modes/defend_incoming.gd:way_of")
	var _cut: Dictionary
	return _cut
func count_of(p) -> int:
	if not _cut_726447_13:
		_cut_726447_13 = true
		print("[demo-cut] res://scripts/modes/defend_incoming.gd:count_of")
	var _cut: int
	return _cut
func lateral_of(p, front: = 0) -> float:
	if not _cut_726447_14:
		_cut_726447_14 = true
		print("[demo-cut] res://scripts/modes/defend_incoming.gd:lateral_of")
	var _cut: float
	return _cut
func way_word(w: Dictionary, me: int) -> String:
	if not _cut_726447_15:
		_cut_726447_15 = true
		print("[demo-cut] res://scripts/modes/defend_incoming.gd:way_word")
	var _cut: String
	return _cut
func words(me: int) -> String:
	if not _cut_726447_16:
		_cut_726447_16 = true
		print("[demo-cut] res://scripts/modes/defend_incoming.gd:words")
	var _cut: String
	return _cut
func from_host(ser: int, wv: int, pt: int, got: Array) -> void :
	if not _cut_726447_17:
		_cut_726447_17 = true
		print("[demo-cut] res://scripts/modes/defend_incoming.gd:from_host")
