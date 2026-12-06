class_name TosStage
extends RefCounted


static var _cut_9e5270_1: bool = false
static var _cut_9e5270_2: bool = false
static var _cut_9e5270_3: bool = false
static var _cut_9e5270_4: bool = false
static var _cut_9e5270_5: bool = false
static var on: = false
static var mode: = "fire"
static var impact: = false
static var late: = false
static var _read: = false
static var _t: = 0.0
static var _tos: Vehicle = null
static var _made: = false
static var _done: = false
static var _said: = {}
static func _args() -> void :
	if not _cut_9e5270_1:
		_cut_9e5270_1 = true
		print("[demo-cut] res://scripts/modes/tos_stage.gd:_args")
static func tick(game, delta: float) -> void :
	if not _cut_9e5270_2:
		_cut_9e5270_2 = true
		print("[demo-cut] res://scripts/modes/tos_stage.gd:tick")
static func _compare(game) -> void :
	if not _cut_9e5270_3:
		_cut_9e5270_3 = true
		print("[demo-cut] res://scripts/modes/tos_stage.gd:_compare")
static func _view(l: TosLauncher) -> Vector3:
	if not _cut_9e5270_4:
		_cut_9e5270_4 = true
		print("[demo-cut] res://scripts/modes/tos_stage.gd:_view")
	var _cut: Vector3
	return _cut
static func _say(key: String, line: String) -> void :
	if not _cut_9e5270_5:
		_cut_9e5270_5 = true
		print("[demo-cut] res://scripts/modes/tos_stage.gd:_say")
