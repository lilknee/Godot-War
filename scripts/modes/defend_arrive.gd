class_name DefendArrive
extends RefCounted


static var _cut_cd2d73_1: bool = false
static var _cut_cd2d73_2: bool = false
static var _cut_cd2d73_3: bool = false
static var _cut_cd2d73_4: bool = false
static var _cut_cd2d73_5: bool = false
static var _cut_cd2d73_6: bool = false
static var _cut_cd2d73_7: bool = false
static var _cut_cd2d73_8: bool = false
static var _cut_cd2d73_9: bool = false
static var _cut_cd2d73_10: bool = false
static var _cut_cd2d73_11: bool = false
static var _cut_cd2d73_12: bool = false
static var _cut_cd2d73_13: bool = false
static var _cut_cd2d73_14: bool = false
static var _cut_cd2d73_15: bool = false
static var _cut_cd2d73_16: bool = false
static var _cut_cd2d73_17: bool = false
static var _cut_cd2d73_18: bool = false
static var _cut_cd2d73_19: bool = false
static var _cut_cd2d73_20: bool = false
static var _cut_cd2d73_21: bool = false
static var _cut_cd2d73_22: bool = false
static var _cut_cd2d73_23: bool = false
static var _cut_cd2d73_24: bool = false
static var _cut_cd2d73_25: bool = false
static var _cut_cd2d73_26: bool = false
static var _cut_cd2d73_27: bool = false
const ORDER_WAIT: = 6.0
const ORDER_GAP: = 2.0
const LANE: = 13.0
const DEBUS_NEAR: = 14.0
const DEBUS_STALL: = 16.0
const DEBUS_PROGRESS: = 4.0
const DEBUS_TIMEOUT: = 150.0
const LAND_T: = 14.0
const BARRAGE_SHEAF: = 20.0
const GRAD_SHORT: = 25.0
const GRAD_DRIVE: = 90.0
const PAIR_WAIT: = 6.0
var defend = null
var hunt = null
var game: Node = null
var queue: Array = []
var heading: = ""
var landed: = 0
var waves: = 0
var _carrying: Array = []
var _landing: Array = []
var _grads: Array = []
var _batteries: Array = []
var batteries_called: = 0
var _slot: = [0, 0]
var pushed: = 0
var drop_d: Array = []
var drop_why: Array = []
var drop_out: Array = []
var drop_pos: Array = []
var paired: = 0
func _init(d) -> void :
	if not _cut_cd2d73_1:
		_cut_cd2d73_1 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_init")
static func kinds_of(list: Array) -> Array:
	if not _cut_cd2d73_2:
		_cut_cd2d73_2 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:kinds_of")
	var _cut: Array
	return _cut
static func hull_kind(side: int, role: int, nth: = 0) -> int:
	if not _cut_cd2d73_3:
		_cut_cd2d73_3 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:hull_kind")
	var _cut: int
	return _cut
func coming(side: int) -> int:
	if not _cut_cd2d73_4:
		_cut_cd2d73_4 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:coming")
	var _cut: int
	return _cut
func coming_of(p) -> int:
	if not _cut_cd2d73_5:
		_cut_cd2d73_5 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:coming_of")
	var _cut: int
	return _cut
func _squad(p, kinds: Array, at: Vector3) -> Squad:
	if not _cut_cd2d73_6:
		_cut_cd2d73_6 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_squad")
	var _cut: Squad
	return _cut
func _hull(p, kind: int, at: Vector3, facing: Vector3, placed: Array[Vector3]) -> Vehicle:
	if not _cut_cd2d73_7:
		_cut_cd2d73_7 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_hull")
	var _cut: Vehicle
	return _cut
func lay_kit(p, kit: Dictionary) -> void :
	if not _cut_cd2d73_8:
		_cut_cd2d73_8 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:lay_kit")
func order(p, e: Dictionary, hull: int) -> void :
	if not _cut_cd2d73_9:
		_cut_cd2d73_9 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:order")
func take_back(p, id: String) -> bool:
	if not _cut_cd2d73_10:
		_cut_cd2d73_10 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:take_back")
	var _cut: bool
	return _cut
func tick(delta: float) -> void :
	if not _cut_cd2d73_11:
		_cut_cd2d73_11 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:tick")
func _come_on(row: Dictionary) -> void :
	if not _cut_cd2d73_12:
		_cut_cd2d73_12 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_come_on")
func _waits_for_carrier(row: Dictionary, now: float) -> bool:
	if not _cut_cd2d73_13:
		_cut_cd2d73_13 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_waits_for_carrier")
	var _cut: bool
	return _cut
func _ride_bought(p, v: Vehicle, at: Vector3, rally: Vector3) -> bool:
	if not _cut_cd2d73_14:
		_cut_cd2d73_14 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_ride_bought")
	var _cut: bool
	return _cut
func wave(plan: Dictionary) -> void :
	if not _cut_cd2d73_15:
		_cut_cd2d73_15 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:wave")
static func _compass(d: Vector3) -> String:
	if not _cut_cd2d73_16:
		_cut_cd2d73_16 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_compass")
	var _cut: String
	return _cut
func _spawn_front(pl, p: Dictionary, front: int, f: int) -> void :
	if not _cut_cd2d73_17:
		_cut_cd2d73_17 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_spawn_front")
func _point_at() -> Vector3:
	if not _cut_cd2d73_18:
		_cut_cd2d73_18 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_point_at")
	var _cut: Vector3
	return _cut
func _drop_at(from: Vector3, lane: float) -> Vector3:
	if not _cut_cd2d73_19:
		_cut_cd2d73_19 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_drop_at")
	var _cut: Vector3
	return _cut
func _tick_rides(step: float) -> void :
	if not _cut_cd2d73_20:
		_cut_cd2d73_20 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_tick_rides")
func _let_go(r: Dictionary) -> void :
	if not _cut_cd2d73_21:
		_cut_cd2d73_21 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_let_go")
func _engaged(v: Vehicle, r: Dictionary) -> bool:
	if not _cut_cd2d73_22:
		_cut_cd2d73_22 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_engaged")
	var _cut: bool
	return _cut
func _tick_landing(step: float) -> void :
	if not _cut_cd2d73_23:
		_cut_cd2d73_23 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_tick_landing")
func _batteries_alive() -> Array:
	if not _cut_cd2d73_24:
		_cut_cd2d73_24 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_batteries_alive")
	var _cut: Array
	return _cut
func _tone() -> void :
	if not _cut_cd2d73_25:
		_cut_cd2d73_25 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_tone")
func _call_battery(v: Vehicle) -> void :
	if not _cut_cd2d73_26:
		_cut_cd2d73_26 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_call_battery")
func _tick_barrage() -> void :
	if not _cut_cd2d73_27:
		_cut_cd2d73_27 = true
		print("[demo-cut] res://scripts/modes/defend_arrive.gd:_tick_barrage")
