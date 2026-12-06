class_name SamStage
extends Node


static var _cut_b8f0ce_1: bool = false
static var _cut_b8f0ce_2: bool = false
static var _cut_b8f0ce_3: bool = false
static var _cut_b8f0ce_4: bool = false
static var _cut_b8f0ce_5: bool = false
static var _cut_b8f0ce_6: bool = false
static var _cut_b8f0ce_7: bool = false
static var _cut_b8f0ce_8: bool = false
static var _cut_b8f0ce_9: bool = false
static var _cut_b8f0ce_10: bool = false
var game: Game = null
var mode: = "raw:manpads"
var hind: Vehicle = null
var launcher: Vehicle = null
var gunner: Soldier = null
var home: = Vector3.ZERO
var hover: = Vector3.ZERO
var shots_wanted: = 0
var interval: = 9.0
var range_m: = 150.0
var heal: = false
var quit_after: = false
var cam: = false
var live: = false
var follow_missile: = false
var fired: = 0
var _t: = 0.0
var _cool: = 4.0
var _flying: SamMissile = null
var _watching: = false
var _said: = {}
var _w: = 0
var _f: = 0
var _b: = 0
var _hp0: = 0.0
var _raw_type: = SamMissile.Type.MANPADS
var _dead_t: = 0.0
var _dbg_t: = 0.0
var _heal_t: = 0.0
var _seen: = {}
var _last_end: = 0
static func from_args(g: Game) -> SamStage:
	if not _cut_b8f0ce_1:
		_cut_b8f0ce_1 = true
		print("[demo-cut] res://scripts/modes/sam_stage.gd:from_args")
	var _cut: SamStage
	return _cut
func _ready() -> void :
	if not _cut_b8f0ce_2:
		_cut_b8f0ce_2 = true
		print("[demo-cut] res://scripts/modes/sam_stage.gd:_ready")
func _spawn_hind(pad: Vector3) -> void :
	if not _cut_b8f0ce_3:
		_cut_b8f0ce_3 = true
		print("[demo-cut] res://scripts/modes/sam_stage.gd:_spawn_hind")
func _physics_process(delta: float) -> void :
	if not _cut_b8f0ce_4:
		_cut_b8f0ce_4 = true
		print("[demo-cut] res://scripts/modes/sam_stage.gd:_physics_process")
func _log_warnings(h: Helicopter) -> void :
	if not _cut_b8f0ce_5:
		_cut_b8f0ce_5 = true
		print("[demo-cut] res://scripts/modes/sam_stage.gd:_log_warnings")
func _frame() -> void :
	if not _cut_b8f0ce_6:
		_cut_b8f0ce_6 = true
		print("[demo-cut] res://scripts/modes/sam_stage.gd:_frame")
func _ground_under_drawn(p: Vector3) -> Vector3:
	if not _cut_b8f0ce_7:
		_cut_b8f0ce_7 = true
		print("[demo-cut] res://scripts/modes/sam_stage.gd:_ground_under_drawn")
	var _cut: Vector3
	return _cut
func _fire() -> void :
	if not _cut_b8f0ce_8:
		_cut_b8f0ce_8 = true
		print("[demo-cut] res://scripts/modes/sam_stage.gd:_fire")
func _raw_guide() -> Node3D:
	if not _cut_b8f0ce_9:
		_cut_b8f0ce_9 = true
		print("[demo-cut] res://scripts/modes/sam_stage.gd:_raw_guide")
	var _cut: Node3D
	return _cut
func _done() -> void :
	if not _cut_b8f0ce_10:
		_cut_b8f0ce_10 = true
		print("[demo-cut] res://scripts/modes/sam_stage.gd:_done")
