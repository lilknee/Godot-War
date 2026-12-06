class_name CqbLabGlitch
extends RefCounted


static var _cut_50e7cb_1: bool = false
static var _cut_50e7cb_2: bool = false
static var _cut_50e7cb_3: bool = false
static var _cut_50e7cb_4: bool = false
static var _cut_50e7cb_5: bool = false
static var _cut_50e7cb_6: bool = false
static var _cut_50e7cb_7: bool = false
static var _cut_50e7cb_8: bool = false
static var _cut_50e7cb_9: bool = false
static var _cut_50e7cb_10: bool = false
static var _cut_50e7cb_11: bool = false
static var _cut_50e7cb_12: bool = false
static var _cut_50e7cb_13: bool = false
static var _cut_50e7cb_14: bool = false
static var _cut_50e7cb_15: bool = false
static var _cut_50e7cb_16: bool = false
static var _cut_50e7cb_17: bool = false
static var _cut_50e7cb_18: bool = false
static var _cut_50e7cb_19: bool = false
static var _cut_50e7cb_20: bool = false
static var _cut_50e7cb_21: bool = false
static var _cut_50e7cb_22: bool = false
const VARY: = preload("res://scripts/modes/cqb_lab_vary.gd")
const SPIN_WIN: = 1.0
const SPIN_GAIN: = 0.3
const HALF_DEG: = 150.0
const HALF_S: = 0.5
const OVERLAP_M: = 0.35
const SHORT_S: = 0.5
const IDLE_V: = 0.2
const OFF_DEG: = 90.0
const SLIDE_V: = 0.5
const FED_V: = 0.15
const DOOR_M: = 3.0
const DIVE_NADE_M: = 15.0
const TAKE_W: = 0.3
var b = null
var game = null
var headless: = false
var men: = {}
var side: = [{}, {}]
var throws: Array = []
var dives: Array = []
var burst_in_t: = -1.0
var burst_to_in: = -1.0
var busy_t: = 0.0
var _q: = PhysicsRayQueryParameters3D.new()
func _init(building, g) -> void :
	if not _cut_50e7cb_1:
		_cut_50e7cb_1 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:_init")
static func yaw_of(d: Vector3) -> float:
	if not _cut_50e7cb_2:
		_cut_50e7cb_2 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:yaw_of")
	var _cut: float
	return _cut
static func face_of(s) -> float:
	if not _cut_50e7cb_3:
		_cut_50e7cb_3 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:face_of")
	var _cut: float
	return _cut
func aim_of(s) -> float:
	if not _cut_50e7cb_4:
		_cut_50e7cb_4 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:aim_of")
	var _cut: float
	return _cut
static func take_of(s) -> String:
	if not _cut_50e7cb_5:
		_cut_50e7cb_5 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:take_of")
	var _cut: String
	return _cut
static func throw_take(s) -> String:
	if not _cut_50e7cb_6:
		_cut_50e7cb_6 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:throw_take")
	var _cut: String
	return _cut
func open_man(s, sd: int) -> void :
	if not _cut_50e7cb_7:
		_cut_50e7cb_7 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:open_man")
func man(s, inside: bool, dt: float, t: float, foes_up: int) -> void :
	if not _cut_50e7cb_8:
		_cut_50e7cb_8 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:man")
func seen(s, foes: Array) -> void :
	if not _cut_50e7cb_9:
		_cut_50e7cb_9 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:seen")
func _near_door(p: Vector3) -> bool:
	if not _cut_50e7cb_10:
		_cut_50e7cb_10 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:_near_door")
	var _cut: bool
	return _cut
func _throw(s, sd: int, t: float) -> void :
	if not _cut_50e7cb_11:
		_cut_50e7cb_11 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:_throw")
func _dive(s, sd: int, t: float) -> void :
	if not _cut_50e7cb_12:
		_cut_50e7cb_12 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:_dive")
func burst_inside(t: float) -> void :
	if not _cut_50e7cb_13:
		_cut_50e7cb_13 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:burst_inside")
func came_in(t: float) -> void :
	if not _cut_50e7cb_14:
		_cut_50e7cb_14 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:came_in")
func sample_extra(s) -> Array:
	if not _cut_50e7cb_15:
		_cut_50e7cb_15 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:sample_extra")
	var _cut: Array
	return _cut
func takes_of(id: int) -> Array:
	if not _cut_50e7cb_16:
		_cut_50e7cb_16 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:takes_of")
	var _cut: Array
	return _cut
func overlap(att: Array, dfn: Array, up: Callable) -> void :
	if not _cut_50e7cb_17:
		_cut_50e7cb_17 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:overlap")
func busy(t: float) -> void :
	if not _cut_50e7cb_18:
		_cut_50e7cb_18 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:busy")
func stale(ever_in: bool, a_up: int, t: float) -> String:
	if not _cut_50e7cb_19:
		_cut_50e7cb_19 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:stale")
	var _cut: String
	return _cut
func side_out(sd: int) -> Dictionary:
	if not _cut_50e7cb_20:
		_cut_50e7cb_20 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:side_out")
	var _cut: Dictionary
	return _cut
func door_throws() -> Dictionary:
	if not _cut_50e7cb_21:
		_cut_50e7cb_21 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:door_throws")
	var _cut: Dictionary
	return _cut
func def_end(dfn: Array) -> Array:
	if not _cut_50e7cb_22:
		_cut_50e7cb_22 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_glitch.gd:def_end")
	var _cut: Array
	return _cut
