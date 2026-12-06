class_name ScudStage
extends RefCounted


static var _cut_65a329_1: bool = false
static var _cut_65a329_2: bool = false
static var _cut_65a329_3: bool = false
static var _cut_65a329_4: bool = false
const RANGE: = 260.0
static var on: = false
static var mode: = "fire"
static var impact: = false
static var far: = false
static var near: = false
static var _read: = false
static var _t: = 0.0
static var _scud: Vehicle = null
static var _made: = false
static var _done: = false
static var _said: = {}
static var _last_stance: = -1
static var _team: = 0
static var _down_at: = Vector3.INF
static var _down_t: = 0.0
const HOLD_VIEW: = 10.0
static func _args() -> void :
	if not _cut_65a329_1:
		_cut_65a329_1 = true
		print("[demo-cut] res://scripts/modes/scud_stage.gd:_args")
static func tick(game, delta: float) -> void :
	if not _cut_65a329_2:
		_cut_65a329_2 = true
		print("[demo-cut] res://scripts/modes/scud_stage.gd:tick")
static func _view(L: ScudLauncher) -> Vector3:
	if not _cut_65a329_3:
		_cut_65a329_3 = true
		print("[demo-cut] res://scripts/modes/scud_stage.gd:_view")
	var _cut: Vector3
	return _cut
static func _say(key: String, line: String) -> void :
	if not _cut_65a329_4:
		_cut_65a329_4 = true
		print("[demo-cut] res://scripts/modes/scud_stage.gd:_say")
