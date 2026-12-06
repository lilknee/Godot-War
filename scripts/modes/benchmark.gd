class_name Benchmark
extends Node


static var _cut_927611_1: bool = false
static var _cut_927611_2: bool = false
static var _cut_927611_3: bool = false
static var _cut_927611_4: bool = false
static var _cut_927611_5: bool = false
static var _cut_927611_6: bool = false
static var _cut_927611_7: bool = false
static var _cut_927611_8: bool = false
static var _cut_927611_9: bool = false
static var _cut_927611_10: bool = false
static var _cut_927611_11: bool = false
static var _cut_927611_12: bool = false
static var _cut_927611_13: bool = false
static var _cut_927611_14: bool = false
static var enabled: = not UserArgs.args.has("--nobenchmark")
static var active: = false
const SIZES: = [["LIGHT", 30, 4, 2, 1], ["STANDARD", 60, 10, 3, 2], ["HEAVY", 110, 18, 4, 3]]
static var size: = 1
const SEED: = 4242
static var auto_check: = not UserArgs.args.has("--nobenchauto")
const AUTO_AFTER_S: = 14.0
const GAP: = 52.0
const MEN_PER_SECTION: = 8
const SHED_KINDS: = [0, 1, 3, 1, 0, 2]
const OPEN_ZOOM: = 120.0
var game: Game = null
var _arena: Node = null
static func start(g: Game, which: = -1) -> void :
	if not _cut_927611_1:
		_cut_927611_1 = true
		print("[demo-cut] res://scripts/modes/benchmark.gd:start")
func _ready() -> void :
	if not _cut_927611_2:
		_cut_927611_2 = true
		print("[demo-cut] res://scripts/modes/benchmark.gd:_ready")
func _exit_tree() -> void :
	if not _cut_927611_3:
		_cut_927611_3 = true
		print("[demo-cut] res://scripts/modes/benchmark.gd:_exit_tree")
func _process(_delta: float) -> void :
	if not _cut_927611_4:
		_cut_927611_4 = true
		print("[demo-cut] res://scripts/modes/benchmark.gd:_process")
func _stage() -> void :
	if not _cut_927611_5:
		_cut_927611_5 = true
		print("[demo-cut] res://scripts/modes/benchmark.gd:_stage")
func _count_bases(net, team: int) -> int:
	if not _cut_927611_6:
		_cut_927611_6 = true
		print("[demo-cut] res://scripts/modes/benchmark.gd:_count_bases")
	var _cut: int
	return _cut
func _count_sheds(net, team: int) -> int:
	if not _cut_927611_7:
		_cut_927611_7 = true
		print("[demo-cut] res://scripts/modes/benchmark.gd:_count_sheds")
	var _cut: int
	return _cut
func _stage_bases(net, cmd, team: int, want: int) -> int:
	if not _cut_927611_8:
		_cut_927611_8 = true
		print("[demo-cut] res://scripts/modes/benchmark.gd:_stage_bases")
	var _cut: int
	return _cut
func _stage_sheds(net, team: int, bases: int, want: int) -> int:
	if not _cut_927611_9:
		_cut_927611_9 = true
		print("[demo-cut] res://scripts/modes/benchmark.gd:_stage_sheds")
	var _cut: int
	return _cut
func _shed_spot(host: Node3D, team: int, kind: int) -> Vector3:
	if not _cut_927611_10:
		_cut_927611_10 = true
		print("[demo-cut] res://scripts/modes/benchmark.gd:_shed_spot")
	var _cut: Vector3
	return _cut
func _fronts() -> Array:
	if not _cut_927611_11:
		_cut_927611_11 = true
		print("[demo-cut] res://scripts/modes/benchmark.gd:_fronts")
	var _cut: Array
	return _cut
func _stage_fight(men: int, tanks: int) -> void :
	if not _cut_927611_12:
		_cut_927611_12 = true
		print("[demo-cut] res://scripts/modes/benchmark.gd:_stage_fight")
func _stage_men(team: int, n: int, line: Vector3, along: Vector3) -> void :
	if not _cut_927611_13:
		_cut_927611_13 = true
		print("[demo-cut] res://scripts/modes/benchmark.gd:_stage_men")
func _stage_tanks(team: int, n: int, line: Vector3, along: Vector3, enemy_line: Vector3) -> Array:
	if not _cut_927611_14:
		_cut_927611_14 = true
		print("[demo-cut] res://scripts/modes/benchmark.gd:_stage_tanks")
	var _cut: Array
	return _cut
