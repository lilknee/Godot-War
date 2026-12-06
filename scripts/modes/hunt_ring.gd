class_name HuntRing
extends RefCounted


static var _cut_a346e9_1: bool = false
static var _cut_a346e9_2: bool = false
static var _cut_a346e9_3: bool = false
static var _cut_a346e9_4: bool = false
static var _cut_a346e9_5: bool = false
static var _cut_a346e9_6: bool = false
static var _cut_a346e9_7: bool = false
static var _cut_a346e9_8: bool = false
static var _cut_a346e9_9: bool = false
static var _cut_a346e9_10: bool = false
static var _cut_a346e9_11: bool = false
static var _cut_a346e9_12: bool = false
static var _cut_a346e9_13: bool = false
const STAGES: = [[0.76, 420.0, 560.0], [0.56, 840.0, 980.0], [0.4, 1200.0, 1320.0], [0.27, 1500.0, 1610.0], 
	[0.17, 1760.0, 1860.0], [0.09, 1980.0, 2070.0], [0.0, 2220.0, 2340.0]]
const FIRST_K: = 0.74
const MID_OFF: = 0.08
const SLACK: = 2.0
const GAP_FIRST: = 7.0
const GAP_LAST: = 3.5
const SPREAD_FIRST: = 40.0
const SPREAD_LAST: = 22.0
const SPREAD_LATE: = 8.0
const SPREAD_STAYED: = 0.45
const STAYED_S: = 60.0
const MOST_DUE: = 3
const ROUND_EVERY: = 2.4
const ROUND_EVERY_LATE: = 1.2
const LAND_S: = 1.3
const AFTER_S: = 40.0
static var guns_on: bool = not UserArgs.args.has("--nohuntguns")
var game: Node = null
var hunt = null
var centres: Array[Vector2] = []
var radii: Array[float] = []
var _due: Array = []
var _next: = {}
var _stayed: = {}
var _round_t: = 0.0
var _thump_t: = 0.0
var _turn: = 0
var fired: = 0
func _init(h) -> void :
	if not _cut_a346e9_1:
		_cut_a346e9_1 = true
		print("[demo-cut] res://scripts/modes/hunt_ring.gd:_init")
static func first_of(g: Node, rng: RandomNumberGenerator) -> Array:
	if not _cut_a346e9_2:
		_cut_a346e9_2 = true
		print("[demo-cut] res://scripts/modes/hunt_ring.gd:first_of")
	var _cut: Array
	return _cut
func plan(dice: int, c0: Vector2, r0: float) -> void :
	if not _cut_a346e9_3:
		_cut_a346e9_3 = true
		print("[demo-cut] res://scripts/modes/hunt_ring.gd:plan")
func stage_at(clock: float) -> int:
	if not _cut_a346e9_4:
		_cut_a346e9_4 = true
		print("[demo-cut] res://scripts/modes/hunt_ring.gd:stage_at")
	var _cut: int
	return _cut
func now(clock: float) -> Array:
	if not _cut_a346e9_5:
		_cut_a346e9_5 = true
		print("[demo-cut] res://scripts/modes/hunt_ring.gd:now")
	var _cut: Array
	return _cut
func next(clock: float) -> Array:
	if not _cut_a346e9_6:
		_cut_a346e9_6 = true
		print("[demo-cut] res://scripts/modes/hunt_ring.gd:next")
	var _cut: Array
	return _cut
func outside(p: Vector3, clock: float) -> float:
	if not _cut_a346e9_7:
		_cut_a346e9_7 = true
		print("[demo-cut] res://scripts/modes/hunt_ring.gd:outside")
	var _cut: float
	return _cut
func in_next(p: Vector3, clock: float, margin: = 0.0) -> bool:
	if not _cut_a346e9_8:
		_cut_a346e9_8 = true
		print("[demo-cut] res://scripts/modes/hunt_ring.gd:in_next")
	var _cut: bool
	return _cut
func pull_in(p: Vector3, clock: float, margin: = 30.0) -> Vector3:
	if not _cut_a346e9_9:
		_cut_a346e9_9 = true
		print("[demo-cut] res://scripts/modes/hunt_ring.gd:pull_in")
	var _cut: Vector3
	return _cut
func time_left(p: Vector3, clock: float) -> float:
	if not _cut_a346e9_10:
		_cut_a346e9_10 = true
		print("[demo-cut] res://scripts/modes/hunt_ring.gd:time_left")
	var _cut: float
	return _cut
func tick(delta: float, clock: float) -> void :
	if not _cut_a346e9_11:
		_cut_a346e9_11 = true
		print("[demo-cut] res://scripts/modes/hunt_ring.gd:tick")
func _man_outside(team: int, clock: float):
	if not _cut_a346e9_12:
		_cut_a346e9_12 = true
		print("[demo-cut] res://scripts/modes/hunt_ring.gd:_man_outside")
func _burst(at: Vector3) -> void :
	if not _cut_a346e9_13:
		_cut_a346e9_13 = true
		print("[demo-cut] res://scripts/modes/hunt_ring.gd:_burst")
