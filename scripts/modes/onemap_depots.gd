class_name OneMapDepots
extends RefCounted


static var _cut_720628_1: bool = false
static var _cut_720628_2: bool = false
static var _cut_720628_3: bool = false
static var _cut_720628_4: bool = false
static var _cut_720628_5: bool = false
static var _cut_720628_6: bool = false
static var _cut_720628_7: bool = false
static var _cut_720628_8: bool = false
static var _cut_720628_9: bool = false
static var _cut_720628_10: bool = false
static var _cut_720628_11: bool = false
static var _cut_720628_12: bool = false
static var _cut_720628_13: bool = false
static var _cut_720628_14: bool = false
static var _cut_720628_15: bool = false
const DIR: = "res://Assets/Campaign/Depots/"
const MODEL: = ["", "fuel_depot.glb", "ammo_dump.glb"]
const WRECKED: = "ammo_dump_wrecked.glb"
const FLAG_OFF: = 14.0
const CLEAR_PAD: = 14.0
const BOXES: = {
	"fuel_depot.glb": [
		[0.25, -9.25, 17.5, 0.5, 0.6], [0, -8.75, 21, 0.5, 1.05], [0, -8.25, 22, 0.5, 1.1], [0, -7.75, 23, 0.5, 1.05], [-7.75, -7.25, 7.5, 0.5, 1.05], [2.25, -7.25, 11.5, 0.5, 0.6], 
		[10.25, -7.25, 3.5, 0.5, 1.05], [-10.75, -6.75, 2.5, 0.5, 1.05], [10.75, -6.75, 2.5, 0.5, 1.05], [-11, -6.25, 2, 0.5, 1], [6.75, -6.25, 2.5, 0.5, 6], [9, -6.25, 1, 0.5, 11.6], 
		[11, -6, 2, 1, 1.1], [6.75, -5.75, 3.5, 0.5, 6.15], [6.5, -5, 5, 1, 7], [6.75, -4, 4.5, 1, 6.95], [7, -3.25, 5, 0.5, 6.95], [7.25, -2.75, 4.5, 0.5, 6.95], 
		[6.5, -2.25, 2, 0.5, 6.95], [2.75, -1.75, 0.5, 0.5, 0.55], [3.75, -1.25, 2.5, 0.5, 0.9], [5.75, -1.25, 0.5, 1.5, 0.65], [4, -0.75, 2, 0.5, 0.9], [6.25, -0.25, 6.5, 0.5, 2.5], 
		[6.75, 0.25, 5.5, 0.5, 2.55], [11.25, -2, 2.5, 7, 1.15], [7, 1, 5, 1, 3.55], [-11.25, -2, 2.5, 8, 1.1], [-2.75, -2, 6.5, 9, 4.15], [11, 2, 2, 1, 1.1], 
		[-11, 2.25, 2, 0.5, 1.1], [-8, -1.75, 3, 9.5, 4.3], [-4.5, 2.75, 3, 0.5, 4.3], [0.5, 2.75, 6, 0.5, 4.3], [11.25, 2.75, 2.5, 0.5, 1.1], [6.75, 2.5, 5.5, 2, 4.95], 
		[-8.5, 3.25, 1, 0.5, 1.75], [-5.25, 3.25, 1.5, 0.5, 1.75], [-1.75, 3.25, 1.5, 0.5, 1.75], [2, 3.25, 3, 0.5, 1.6], [11, 3.25, 2, 0.5, 1.1], [-2, 3.75, 14, 0.5, 1.15], 
		[9.75, 3.75, 4.5, 0.5, 8.2], [-2, 4.25, 4, 0.5, 3.75], [2.75, 4.25, 0.5, 0.5, 1.15], [7.75, 4.25, 0.5, 0.5, 0.95], [11, 4.5, 2, 1, 1.1], [-1.75, 4.75, 4.5, 0.5, 3.75], 
		[8, 5, 1, 1, 1.85], [-0.25, 5.25, 7.5, 0.5, 4.75], [11.25, 5.25, 2.5, 0.5, 1.1], [-11.25, 4.25, 2.5, 3.5, 1.15], [7.75, 5.75, 0.5, 0.5, 0.95], [11, 5.75, 2, 0.5, 1.1], 
		[-0.75, 6, 2.5, 1, 4.15], [-11, 6.25, 2, 0.5, 1.1], [10.75, 6.5, 2.5, 1, 1.1], [-10.75, 6.75, 2.5, 0.5, 1.1], [-1.25, 6.75, 1.5, 0.5, 3.75], [-6.75, 7.25, 10.5, 0.5, 1.05], 
		[9.5, 7.25, 4, 0.5, 1.05], [-6.25, 7.75, 10.5, 0.5, 1.05], [9.25, 7.75, 4.5, 0.5, 1.05], [-5.75, 8.25, 10.5, 0.5, 1.1], [8.75, 8.25, 4.5, 0.5, 1.05], [-5.5, 8.75, 9, 0.5, 0.95], 
		[8.25, 8.75, 3.5, 0.5, 0.95], [-7.5, 9.25, 2, 0.5, 0.55], [-4.75, 9.25, 0.5, 0.5, 0.55], [-2, 9.25, 1, 0.5, 0.55], [7.75, 9.25, 0.5, 0.5, 0.55], 
	], 
	"ammo_dump.glb": [
		[0, -4.75, 11, 0.5, 0.55], [-3, -2.25, 4, 1.5, 1.7], [1, -2.25, 3, 1.5, 1.7], [-3.25, 2, 2.5, 1, 1.05], [1.25, 1.75, 1.5, 2.5, 1], [-5.75, -0.5, 0.5, 8, 0.55], 
		[4, 3.25, 1, 0.5, 0.9], [4.25, 3.75, 1.5, 0.5, 0.9], [4.25, 4.25, 0.5, 0.5, 0.9], [-4.25, 4.75, 0.5, 0.5, 1.1], 
	], 
	"ammo_dump_wrecked.glb": [
		[-3.5, -1.75, 1, 0.5, 0.55], [0.75, -1.25, 0.5, 0.5, 0.5], [0, -0.25, 1, 0.5, 0.5], [-0.25, 0.25, 0.5, 0.5, 0.5], [5.25, 2.75, 0.5, 0.5, 0.55], [5, 3.25, 1, 0.5, 0.6], 
	], 
}
const DUMP_HP: = 5.0
const HIT_R: = 12.0
const CRATES: = 6
const CRATE_RING: = Vector2(5.0, 8.0)
static var off: = UserArgs.args.has("--noonemapdepots")
static var _built: = {}
static var _hits: = {}
static var _owner: = 0
static var _missing: = {}
static func _for(c) -> void :
	if not _cut_720628_1:
		_cut_720628_1 = true
		print("[demo-cut] res://scripts/modes/onemap_depots.gd:_for")
static func tick(c, _dt: float) -> void :
	if not _cut_720628_2:
		_cut_720628_2 = true
		print("[demo-cut] res://scripts/modes/onemap_depots.gd:tick")
static func _flag_state(d: Dictionary, need: float) -> Vector2:
	if not _cut_720628_3:
		_cut_720628_3 = true
		print("[demo-cut] res://scripts/modes/onemap_depots.gd:_flag_state")
	var _cut: Vector2
	return _cut
static func put(c, d: Dictionary, at: Vector3) -> void :
	if not _cut_720628_4:
		_cut_720628_4 = true
		print("[demo-cut] res://scripts/modes/onemap_depots.gd:put")
static func _build(c, d: Dictionary, at: Vector3) -> void :
	if not _cut_720628_5:
		_cut_720628_5 = true
		print("[demo-cut] res://scripts/modes/onemap_depots.gd:_build")
static func _model(file: String) -> Node3D:
	if not _cut_720628_6:
		_cut_720628_6 = true
		print("[demo-cut] res://scripts/modes/onemap_depots.gd:_model")
	var _cut: Node3D
	return _cut
static func _ground(g, arena, e: Dictionary, node: Node3D, file: String) -> void :
	if not _cut_720628_7:
		_cut_720628_7 = true
		print("[demo-cut] res://scripts/modes/onemap_depots.gd:_ground")
static func _wreck(c, e: Dictionary) -> void :
	if not _cut_720628_8:
		_cut_720628_8 = true
		print("[demo-cut] res://scripts/modes/onemap_depots.gd:_wreck")
static func _tend_crates(c, d: Dictionary, e: Dictionary) -> void :
	if not _cut_720628_9:
		_cut_720628_9 = true
		print("[demo-cut] res://scripts/modes/onemap_depots.gd:_tend_crates")
static func _drop_crates(c, e: Dictionary) -> void :
	if not _cut_720628_10:
		_cut_720628_10 = true
		print("[demo-cut] res://scripts/modes/onemap_depots.gd:_drop_crates")
static func blast(g, at: Vector3, team: int, size: float, kind: int) -> void :
	if not _cut_720628_11:
		_cut_720628_11 = true
		print("[demo-cut] res://scripts/modes/onemap_depots.gd:blast")
static func _go_up(g, e: Dictionary, team: int) -> void :
	if not _cut_720628_12:
		_cut_720628_12 = true
		print("[demo-cut] res://scripts/modes/onemap_depots.gd:_go_up")
static func _weight(kind: int) -> float:
	if not _cut_720628_13:
		_cut_720628_13 = true
		print("[demo-cut] res://scripts/modes/onemap_depots.gd:_weight")
	var _cut: float
	return _cut
static func report() -> Dictionary:
	if not _cut_720628_14:
		_cut_720628_14 = true
		print("[demo-cut] res://scripts/modes/onemap_depots.gd:report")
	var _cut: Dictionary
	return _cut
static func counts() -> Vector2i:
	if not _cut_720628_15:
		_cut_720628_15 = true
		print("[demo-cut] res://scripts/modes/onemap_depots.gd:counts")
	var _cut: Vector2i
	return _cut
