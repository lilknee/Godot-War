class_name Operation
extends Node3D


static var _cut_910241_1: bool = false
static var _cut_910241_2: bool = false
static var _cut_910241_3: bool = false
static var _cut_910241_4: bool = false
static var _cut_910241_5: bool = false
static var _cut_910241_6: bool = false
static var _cut_910241_7: bool = false
static var _cut_910241_8: bool = false
static var _cut_910241_9: bool = false
static var _cut_910241_10: bool = false
static var _cut_910241_11: bool = false
static var _cut_910241_12: bool = false
static var _cut_910241_13: bool = false
static var _cut_910241_14: bool = false
static var _cut_910241_15: bool = false
static var _cut_910241_16: bool = false
static var _cut_910241_17: bool = false
static var _cut_910241_18: bool = false
static var _cut_910241_19: bool = false
static var _cut_910241_20: bool = false
static var _cut_910241_21: bool = false
static var _cut_910241_22: bool = false
static var _cut_910241_23: bool = false
static var _cut_910241_24: bool = false
static var _cut_910241_25: bool = false
static var _cut_910241_26: bool = false
signal finished(winner: int)
enum Phase{FIGHT, OVER}
const TICK: = 0.25
const ARRIVE_DELAY: = 12.0
const TICKET_PER_MAN: = 1
const CAPTURE_RADIUS: = 12.0
const BLEED_PER_POINT: = 0.18
const CORNER_INSET: = 9.0
const CORNER_NAME: = ["NORTH-WEST", "NORTH-EAST", "SOUTH-WEST", "SOUTH-EAST"]
var game: Node = null
var cfg: MatchConfig = null
var conquest: Conquest = null
var commander: Commander = null
var phase: int = Phase.FIGHT
var clock: = 0.0
var winner: = -1
var tickets: Array[float] = []
var cooldown: Array[float] = []
var _inbound: Array = []
var _t: = 0.0
var _next_squad_index: = 0
var _zones: = {}
const WORLD_TAGS: = preload("res://scripts/ui/world_tags.gd")
func setup(g: Node) -> void :
	if not _cut_910241_1:
		_cut_910241_1 = true
		print("[demo-cut] res://scripts/modes/operation.gd:setup")
func _physics_process(delta: float) -> void :
	if not _cut_910241_2:
		_cut_910241_2 = true
		print("[demo-cut] res://scripts/modes/operation.gd:_physics_process")
const REINFORCE_SQUAD: = [SoldierClass.Kind.LMG, SoldierClass.Kind.MEDIC, 
	SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, 
	SoldierClass.Kind.SUPPORT]
func call_cost() -> int:
	if not _cut_910241_3:
		_cut_910241_3 = true
		print("[demo-cut] res://scripts/modes/operation.gd:call_cost")
	var _cut: int
	return _cut
func can_call(team: int) -> bool:
	if not _cut_910241_4:
		_cut_910241_4 = true
		print("[demo-cut] res://scripts/modes/operation.gd:can_call")
	var _cut: bool
	return _cut
func corners() -> Array[Vector3]:
	if not _cut_910241_5:
		_cut_910241_5 = true
		print("[demo-cut] res://scripts/modes/operation.gd:corners")
	var _cut: Array[Vector3]
	return _cut
func best_corner(team: int) -> int:
	if not _cut_910241_6:
		_cut_910241_6 = true
		print("[demo-cut] res://scripts/modes/operation.gd:best_corner")
	var _cut: int
	return _cut
func call_in(team: int, at: Vector3) -> bool:
	if not _cut_910241_7:
		_cut_910241_7 = true
		print("[demo-cut] res://scripts/modes/operation.gd:call_in")
	var _cut: bool
	return _cut
func _tick_inbound(delta: float) -> void :
	if not _cut_910241_8:
		_cut_910241_8 = true
		print("[demo-cut] res://scripts/modes/operation.gd:_tick_inbound")
func _land(r: Dictionary) -> void :
	if not _cut_910241_9:
		_cut_910241_9 = true
		print("[demo-cut] res://scripts/modes/operation.gd:_land")
func landing_point(team: int) -> Vector3:
	if not _cut_910241_10:
		_cut_910241_10 = true
		print("[demo-cut] res://scripts/modes/operation.gd:landing_point")
	var _cut: Vector3
	return _cut
func landing_name(team: int) -> String:
	if not _cut_910241_11:
		_cut_910241_11 = true
		print("[demo-cut] res://scripts/modes/operation.gd:landing_name")
	var _cut: String
	return _cut
func _show_zone(r: Dictionary) -> void :
	if not _cut_910241_12:
		_cut_910241_12 = true
		print("[demo-cut] res://scripts/modes/operation.gd:_show_zone")
func tag_points() -> Array:
	if not _cut_910241_13:
		_cut_910241_13 = true
		print("[demo-cut] res://scripts/modes/operation.gd:tag_points")
	var _cut: Array
	return _cut
func _pulse_zone(r: Dictionary) -> void :
	if not _cut_910241_14:
		_cut_910241_14 = true
		print("[demo-cut] res://scripts/modes/operation.gd:_pulse_zone")
func _hide_zone(r: Dictionary) -> void :
	if not _cut_910241_15:
		_cut_910241_15 = true
		print("[demo-cut] res://scripts/modes/operation.gd:_hide_zone")
func cooldown_left(team: int) -> float:
	if not _cut_910241_16:
		_cut_910241_16 = true
		print("[demo-cut] res://scripts/modes/operation.gd:cooldown_left")
	var _cut: float
	return _cut
func inbound_left(team: int) -> float:
	if not _cut_910241_17:
		_cut_910241_17 = true
		print("[demo-cut] res://scripts/modes/operation.gd:inbound_left")
	var _cut: float
	return _cut
func time_left() -> float:
	if not _cut_910241_18:
		_cut_910241_18 = true
		print("[demo-cut] res://scripts/modes/operation.gd:time_left")
	var _cut: float
	return _cut
func standing(team: int) -> int:
	if not _cut_910241_19:
		_cut_910241_19 = true
		print("[demo-cut] res://scripts/modes/operation.gd:standing")
	var _cut: int
	return _cut
func _bleed(delta: float) -> void :
	if not _cut_910241_20:
		_cut_910241_20 = true
		print("[demo-cut] res://scripts/modes/operation.gd:_bleed")
func eliminated(team: int) -> bool:
	if not _cut_910241_21:
		_cut_910241_21 = true
		print("[demo-cut] res://scripts/modes/operation.gd:eliminated")
	var _cut: bool
	return _cut
func _check_end() -> void :
	if not _cut_910241_22:
		_cut_910241_22 = true
		print("[demo-cut] res://scripts/modes/operation.gd:_check_end")
func _leader_by_flags() -> int:
	if not _cut_910241_23:
		_cut_910241_23 = true
		print("[demo-cut] res://scripts/modes/operation.gd:_leader_by_flags")
	var _cut: int
	return _cut
func _end(w: int) -> void :
	if not _cut_910241_24:
		_cut_910241_24 = true
		print("[demo-cut] res://scripts/modes/operation.gd:_end")
func objective_for(team: int, from: Vector3) -> Vector3:
	if not _cut_910241_25:
		_cut_910241_25 = true
		print("[demo-cut] res://scripts/modes/operation.gd:objective_for")
	var _cut: Vector3
	return _cut
func held_by(team: int) -> int:
	if not _cut_910241_26:
		_cut_910241_26 = true
		print("[demo-cut] res://scripts/modes/operation.gd:held_by")
	var _cut: int
	return _cut
