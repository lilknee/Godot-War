class_name TrenchMode
extends Node


static var _cut_8d10e8_1: bool = false
static var _cut_8d10e8_2: bool = false
static var _cut_8d10e8_3: bool = false
static var _cut_8d10e8_4: bool = false
static var _cut_8d10e8_5: bool = false
static var _cut_8d10e8_6: bool = false
static var _cut_8d10e8_7: bool = false
static var _cut_8d10e8_8: bool = false
static var _cut_8d10e8_9: bool = false
static var _cut_8d10e8_10: bool = false
static var _cut_8d10e8_11: bool = false
static var _cut_8d10e8_12: bool = false
static var _cut_8d10e8_13: bool = false
static var _cut_8d10e8_14: bool = false
static var _cut_8d10e8_15: bool = false
static var _cut_8d10e8_16: bool = false
static var _cut_8d10e8_17: bool = false
static var _cut_8d10e8_18: bool = false
static var _cut_8d10e8_19: bool = false
static var _cut_8d10e8_20: bool = false
static var _cut_8d10e8_21: bool = false
static var _cut_8d10e8_22: bool = false
static var _cut_8d10e8_23: bool = false
static var _cut_8d10e8_24: bool = false
static var _cut_8d10e8_25: bool = false
enum Phase{BUILD, ASSAULT, WON, LOST}
const PHASE_NAME: = ["BUILD", "ASSAULT", "HELD", "OVERRUN"]
const FIRST_BUILD: = 120.0
const BUILD_TIME: = 55.0
const HOLD_RADIUS: = 8.0
const TOWN_HOLD_RADIUS: = 19.0
const BREACH_TIME: = 18.0
const WAVE_REWARD: = 45
const WAVE_BONUS: = 18
var game: Node = null
var phase: int = Phase.BUILD
var wave: = 0
var timer: = FIRST_BUILD
var breach: = 0.0
var objective: = Vector3.ZERO
const STANDOFF: = 34.0
const RECCE_TIME: = 7.0
const FLANK_TIME: = 26.0
func _recce_time() -> float:
	if not _cut_8d10e8_1:
		_cut_8d10e8_1 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_recce_time")
	var _cut: float
	return _cut
func _flank_time() -> float:
	if not _cut_8d10e8_2:
		_cut_8d10e8_2 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_flank_time")
	var _cut: float
	return _cut
func _pressure() -> float:
	if not _cut_8d10e8_3:
		_cut_8d10e8_3 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_pressure")
	var _cut: float
	return _cut
const HULL_HOLD: = 90.0
const HULL_SPACING: = 11.0
var _marker: Node3D = null
var _attack: Array = []
var _wave_hulls: Array = []
var _hull_hold: = 0.0
var _carrying: Array = []
var _debus_t: = 0.0
var mounted: = 0
func setup(g: Node) -> void :
	if not _cut_8d10e8_4:
		_cut_8d10e8_4 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:setup")
func _chosen_town() -> Vector3:
	if not _cut_8d10e8_5:
		_cut_8d10e8_5 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_chosen_town")
	var _cut: Vector3
	return _cut
func _physics_process(delta: float) -> void :
	if not _cut_8d10e8_6:
		_cut_8d10e8_6 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_physics_process")
func begin_assault() -> void :
	if not _cut_8d10e8_7:
		_cut_8d10e8_7 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:begin_assault")
func _start_wave() -> void :
	if not _cut_8d10e8_8:
		_cut_8d10e8_8 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_start_wave")
func _plan_attack(delta: float) -> void :
	if not _cut_8d10e8_9:
		_cut_8d10e8_9 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_plan_attack")
func _spawn_wave_hulls(bearing: float, r: float) -> void :
	if not _cut_8d10e8_10:
		_cut_8d10e8_10 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_spawn_wave_hulls")
const DEBUS_RANGE: = 26.0
const DEBUS_TIMEOUT: = 75.0
const DEBUS_STALL: = 16.0
const DEBUS_PROGRESS: = 4.0
func _mount_wave() -> void :
	if not _cut_8d10e8_11:
		_cut_8d10e8_11 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_mount_wave")
func _seat_somewhere(body: Soldier, carriers: Array[Vehicle]) -> bool:
	if not _cut_8d10e8_12:
		_cut_8d10e8_12 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_seat_somewhere")
	var _cut: bool
	return _cut
func _tick_debus(delta: float) -> void :
	if not _cut_8d10e8_13:
		_cut_8d10e8_13 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_tick_debus")
func riding() -> int:
	if not _cut_8d10e8_14:
		_cut_8d10e8_14 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:riding")
	var _cut: int
	return _cut
func _hulls_alive() -> int:
	if not _cut_8d10e8_15:
		_cut_8d10e8_15 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_hulls_alive")
	var _cut: int
	return _cut
func _tick_assault(delta: float) -> void :
	if not _cut_8d10e8_16:
		_cut_8d10e8_16 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_tick_assault")
func _clear_wave() -> void :
	if not _cut_8d10e8_17:
		_cut_8d10e8_17 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_clear_wave")
func _withdraw_hulls() -> void :
	if not _cut_8d10e8_18:
		_cut_8d10e8_18 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_withdraw_hulls")
func _spent(sq: Squad) -> bool:
	if not _cut_8d10e8_19:
		_cut_8d10e8_19 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_spent")
	var _cut: bool
	return _cut
func _defenders() -> int:
	if not _cut_8d10e8_20:
		_cut_8d10e8_20 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_defenders")
	var _cut: int
	return _cut
func _attackers() -> int:
	if not _cut_8d10e8_21:
		_cut_8d10e8_21 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_attackers")
	var _cut: int
	return _cut
func hold_radius() -> float:
	if not _cut_8d10e8_22:
		_cut_8d10e8_22 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:hold_radius")
	var _cut: float
	return _cut
func time_left() -> float:
	if not _cut_8d10e8_23:
		_cut_8d10e8_23 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:time_left")
	var _cut: float
	return _cut
func breach_fraction() -> float:
	if not _cut_8d10e8_24:
		_cut_8d10e8_24 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:breach_fraction")
	var _cut: float
	return _cut
func _build_marker() -> void :
	if not _cut_8d10e8_25:
		_cut_8d10e8_25 = true
		print("[demo-cut] res://scripts/modes/trench_mode.gd:_build_marker")
