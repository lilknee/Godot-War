class_name RoyaleRing
extends RefCounted


static var _cut_9a5674_1: bool = false
static var _cut_9a5674_2: bool = false
static var _cut_9a5674_3: bool = false
static var _cut_9a5674_4: bool = false
static var _cut_9a5674_5: bool = false
static var _cut_9a5674_6: bool = false
static var _cut_9a5674_7: bool = false
static var _cut_9a5674_8: bool = false
static var _cut_9a5674_9: bool = false
static var _cut_9a5674_10: bool = false
static var _cut_9a5674_11: bool = false
static var _cut_9a5674_12: bool = false
static var _cut_9a5674_13: bool = false
static var _cut_9a5674_14: bool = false
static var _cut_9a5674_15: bool = false
static var _cut_9a5674_16: bool = false
static var _cut_9a5674_17: bool = false
const STAGES: = [[2.2, 120.0, 165.0], [1.55, 215.0, 260.0], [1.22, 310.0, 350.0], [0.98, 390.0, 430.0], [0.76, 470.0, 510.0], 
	[0.56, 550.0, 590.0], [0.4, 640.0, 680.0], [0.28, 730.0, 770.0], [0.18, 820.0, 860.0], [0.0, 930.0, 990.0]]
const GRACE_S: = 105.0
const GAP_FIRST: = 7.0
const GAP_LAST: = 3.5
const SPREAD_FIRST: = 42.0
const SPREAD_LAST: = 24.0
const SPREAD_LATE: = 8.0
const SPREAD_STAYED: = 0.4
const STAYED_S: = 60.0
const MOST_DUE: = 5
const ROUND_EVERY: = 2.4
const ROUND_EVERY_LATE: = 1.0
const LAND_S: = 1.3
const SLACK: = 1.5
const AFTER_S: = 40.0
const EDGE_EVERY: = 1.7
const EDGE_OUT_MIN: = 16.0
const EDGE_OUT_MAX: = 46.0
enum Round{LIGHT, HEAVY, THERMO}
const HEAVY_ONE_IN: = 7
const THERMO_STAYED: = 40.0
const THERMO_MAN_OUT: = 20.0
const THERMO_EVERY: = 180.0
const THERMO_EDGE_ONE_IN: = 45
const THERMO_EDGE_EVERY: = 240.0
static var big_on: bool = not UserArgs.args.has("--noroyalebig")
var royale: Royale = null
var game: Node = null
var open: = false
var open_r: = 0.0
var centres: Array[Vector2] = []
var radii: Array[float] = []
var _due: Array = []
var _next: = {}
var _edge_at: = {}
var _thump_t: = 0.0
var _round_t: = 0.0
var _stayed: = {}
var _turn: = 0
var fired: = 0
var edge_fired: = 0
var heavy_fired: = 0
var thermo_fired: = 0
var big_held: = 0
var _thermo_at: = 0.0
var _thermo_edge: = {}
func _init(r: Royale) -> void :
	if not _cut_9a5674_1:
		_cut_9a5674_1 = true
		print("[demo-cut] res://scripts/modes/royale_ring.gd:_init")
func plan(dice: int, last_spot: Vector2, city_c: Vector2, city_r: float, first_r: float) -> void :
	if not _cut_9a5674_2:
		_cut_9a5674_2 = true
		print("[demo-cut] res://scripts/modes/royale_ring.gd:plan")
static func deal_last_spot(game_n: Node, rng: RandomNumberGenerator) -> Vector2:
	if not _cut_9a5674_3:
		_cut_9a5674_3 = true
		print("[demo-cut] res://scripts/modes/royale_ring.gd:deal_last_spot")
	var _cut: Vector2
	return _cut
func stage_at(clock: float) -> int:
	if not _cut_9a5674_4:
		_cut_9a5674_4 = true
		print("[demo-cut] res://scripts/modes/royale_ring.gd:stage_at")
	var _cut: int
	return _cut
func now(clock: float) -> Array:
	if not _cut_9a5674_5:
		_cut_9a5674_5 = true
		print("[demo-cut] res://scripts/modes/royale_ring.gd:now")
	var _cut: Array
	return _cut
func next(clock: float) -> Array:
	if not _cut_9a5674_6:
		_cut_9a5674_6 = true
		print("[demo-cut] res://scripts/modes/royale_ring.gd:next")
	var _cut: Array
	return _cut
func outside(p: Vector3, clock: float) -> float:
	if not _cut_9a5674_7:
		_cut_9a5674_7 = true
		print("[demo-cut] res://scripts/modes/royale_ring.gd:outside")
	var _cut: float
	return _cut
func time_left(p: Vector3, clock: float) -> float:
	if not _cut_9a5674_8:
		_cut_9a5674_8 = true
		print("[demo-cut] res://scripts/modes/royale_ring.gd:time_left")
	var _cut: float
	return _cut
func tick(delta: float, clock: float) -> void :
	if not _cut_9a5674_9:
		_cut_9a5674_9 = true
		print("[demo-cut] res://scripts/modes/royale_ring.gd:tick")
func _round_at(side, man, clock: float) -> int:
	if not _cut_9a5674_10:
		_cut_9a5674_10 = true
		print("[demo-cut] res://scripts/modes/royale_ring.gd:_round_at")
	var _cut: int
	return _cut
static func _keep(k: int) -> float:
	if not _cut_9a5674_11:
		_cut_9a5674_11 = true
		print("[demo-cut] res://scripts/modes/royale_ring.gd:_keep")
	var _cut: float
	return _cut
func _put_out(at: Vector3, keep: float, clock: float) -> Vector3:
	if not _cut_9a5674_12:
		_cut_9a5674_12 = true
		print("[demo-cut] res://scripts/modes/royale_ring.gd:_put_out")
	var _cut: Vector3
	return _cut
func _open(g: Vector3) -> Vector3:
	if not _cut_9a5674_13:
		_cut_9a5674_13 = true
		print("[demo-cut] res://scripts/modes/royale_ring.gd:_open")
	var _cut: Vector3
	return _cut
func _man_outside(side, clock: float):
	if not _cut_9a5674_14:
		_cut_9a5674_14 = true
		print("[demo-cut] res://scripts/modes/royale_ring.gd:_man_outside")
func edge_fire(who: int, cam: Vector3, zoom: float, delta: float, clock: float) -> void :
	if not _cut_9a5674_15:
		_cut_9a5674_15 = true
		print("[demo-cut] res://scripts/modes/royale_ring.gd:edge_fire")
func edge_point(cam: Vector3, zoom: float, clock: float, keep: = 0.0) -> Vector3:
	if not _cut_9a5674_16:
		_cut_9a5674_16 = true
		print("[demo-cut] res://scripts/modes/royale_ring.gd:edge_point")
	var _cut: Vector3
	return _cut
func _burst(at: Vector3, hurts: bool, k: = Round.LIGHT) -> void :
	if not _cut_9a5674_17:
		_cut_9a5674_17 = true
		print("[demo-cut] res://scripts/modes/royale_ring.gd:_burst")
