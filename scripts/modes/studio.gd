class_name PhotoStudio
extends Node


static var _cut_324b96_1: bool = false
static var _cut_324b96_2: bool = false
static var _cut_324b96_3: bool = false
static var _cut_324b96_4: bool = false
static var _cut_324b96_5: bool = false
static var _cut_324b96_6: bool = false
static var _cut_324b96_7: bool = false
static var _cut_324b96_8: bool = false
static var _cut_324b96_9: bool = false
static var _cut_324b96_10: bool = false
static var _cut_324b96_11: bool = false
static var _cut_324b96_12: bool = false
static var _cut_324b96_13: bool = false
static var _cut_324b96_14: bool = false
static var _cut_324b96_15: bool = false
static var _cut_324b96_16: bool = false
static var _cut_324b96_17: bool = false
static var _cut_324b96_18: bool = false
static var _cut_324b96_19: bool = false
static var _cut_324b96_20: bool = false
static var _cut_324b96_21: bool = false
static var _cut_324b96_22: bool = false
static var _cut_324b96_23: bool = false
static var _cut_324b96_24: bool = false
static var _cut_324b96_25: bool = false
static var _cut_324b96_26: bool = false
static var _cut_324b96_27: bool = false
static var _cut_324b96_28: bool = false
static var _cut_324b96_29: bool = false
static var _cut_324b96_30: bool = false
static var _cut_324b96_31: bool = false
static var _cut_324b96_32: bool = false
static var _cut_324b96_33: bool = false
static var _cut_324b96_34: bool = false
static var _cut_324b96_35: bool = false
static var _cut_324b96_36: bool = false
static var _cut_324b96_37: bool = false
static var _cut_324b96_38: bool = false
static var _cut_324b96_39: bool = false
static var _cut_324b96_40: bool = false
static var _cut_324b96_41: bool = false
static var _cut_324b96_42: bool = false
static var _cut_324b96_43: bool = false
static var _cut_324b96_44: bool = false
static var _cut_324b96_45: bool = false
static var _cut_324b96_46: bool = false
static var _cut_324b96_47: bool = false
static var _cut_324b96_48: bool = false
static var _cut_324b96_49: bool = false
enum Tool{UNIT, VEHICLE, BLAST, MOVE}
const TOOL_NAME: = ["PLACE UNIT", "PLACE VEHICLE", "EXPLOSION", "MOVE / POSE"]
const UNIT_KINDS: = [
	SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, 
	SoldierClass.Kind.MARKSMAN, SoldierClass.Kind.MEDIC, 
	SoldierClass.Kind.SUPPORT, SoldierClass.Kind.ROCKET, 
	SoldierClass.Kind.DRONE, SoldierClass.Kind.MORTAR, 
	SoldierClass.Kind.ENGINEER, SoldierClass.Kind.CREW, 
]
const HULL_KINDS: = [
	Vehicle.Kind.TANK, Vehicle.Kind.APC, Vehicle.Kind.TECHNICAL, 
	Vehicle.Kind.TRUCK, Vehicle.Kind.GRAD, Vehicle.Kind.ARTILLERY, 
	Vehicle.Kind.HIND, Vehicle.Kind.LEOPARD, Vehicle.Kind.BMP, 
	Vehicle.Kind.BRADLEY, Vehicle.Kind.T90, 

	Vehicle.Kind.T72, 

	Vehicle.Kind.APACHE, 

	Vehicle.Kind.BLACKHAWK, 

	Vehicle.Kind.MTLB, 

	Vehicle.Kind.TOS, 

	Vehicle.Kind.KOZAK, Vehicle.Kind.MAXXPRO, 

	Vehicle.Kind.STRYKER, Vehicle.Kind.BTR, 

	Vehicle.Kind.JEEP, 

	Vehicle.Kind.BM13, 

	Vehicle.Kind.EXCAVATOR, 
]
const BLAST_KINDS: = [
	ExplosionFX.Kind.GRENADE, ExplosionFX.Kind.ROCKET, 
	ExplosionFX.Kind.SHELL, ExplosionFX.Kind.VEHICLE, 
	ExplosionFX.Kind.BOMB_SMALL, ExplosionFX.Kind.BOMB, 
	ExplosionFX.Kind.HEAVY_ARTILLERY, 
]
const BLAST_NAME: = ["GRENADE", "ROCKET", "TANK ROUND", "WRECK", "SMALL BOMB", 
	"BOMB", "HEAVY ARTILLERY"]
const BLAST_SPEC: = [
	[1.0, 1.0, 1.0, Vehicle.GRENADE_ARMOUR], 
	[1.15, 1.15, 1.2, Vehicle.ROCKET_ARMOUR], 
	[1.55, 1.55, 1.7, Vehicle.SHELL_ARMOUR], 
	[1.4, 1.4, 1.5, Vehicle.ROCKET_ARMOUR], 
	[1.6, 1.75, 1.85, Vehicle.SHELL_ARMOUR * 1.2], 
	[2.0, 2.3, 2.3, Vehicle.SHELL_ARMOUR * 1.5], 
	[2.3, 2.6, 2.7, Vehicle.SHELL_ARMOUR * 1.8], 
]
const SIZE_STEPS: = [0.5, 0.7, 1.0, 1.4, 1.9, 2.6]
const RATES: = [0.0, 0.1, 0.25, 0.5, 1.0]
const RATE_NAME: = ["FROZEN", "1/10", "1/4", "1/2", "LIVE"]
const TIMELINE_MAX: = 200
const POSE_BUDGET: = 2600
const PICK_PX: = 40.0
const DRAG_SLOP: = 6.0
const ROTATE_STEP: = 15.0
const PITCHES: = [15.0, 20.0, 27.0, 35.264, 45.0, 55.0, 65.0]
const PANEL_AT: = Vector2(40, 512)
const PANEL_SIZE: = Vector2(560, 352)
const RING_R: = 1.4
var game: Game = null
var tool: int = Tool.UNIT
var team: = 0
var unit_i: = 0
var hull_i: = 0
var blast_i: = 0
var size_i: = 2
var rate_i: = 0
var pitch_i: = 3
var posed: = true
var _layer: CanvasLayer = null
var _text: RichTextLabel = null
var _hint: Label = null
var _flash: Label = null
var _flash_t: = 0.0
var _marks: MeshInstance3D = null
var _open: = false
var _cursor: = Vector3.INF
var _held: Node3D = null
var _drag_from: = Vector2.ZERO
var _dragging: = false
var _last_us: = 0
var _want_ticks: = 0
var _ticks_ran: = 0
var _pace: = 0.0
var _frames: Array = []
var _play_i: = -1
var _poses_kept: = true
var _shot_n: = 0
var _last_shot: = ""
var _restore_steps: = 0
var _demo: = ""
var _demo_t: = 0
func setup(g: Game) -> void :
	if not _cut_324b96_1:
		_cut_324b96_1 = true
		print("[demo-cut] res://scripts/modes/studio.gd:setup")
func _exit_tree() -> void :
	if not _cut_324b96_2:
		_cut_324b96_2 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_exit_tree")
func frozen() -> bool:
	if not _cut_324b96_3:
		_cut_324b96_3 = true
		print("[demo-cut] res://scripts/modes/studio.gd:frozen")
	var _cut: bool
	return _cut
func _freeze() -> void :
	if not _cut_324b96_4:
		_cut_324b96_4 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_freeze")
func step(n: int) -> void :
	if not _cut_324b96_5:
		_cut_324b96_5 = true
		print("[demo-cut] res://scripts/modes/studio.gd:step")
func scrub(n: int) -> void :
	if not _cut_324b96_6:
		_cut_324b96_6 = true
		print("[demo-cut] res://scripts/modes/studio.gd:scrub")
func _set_rate(i: int) -> void :
	if not _cut_324b96_7:
		_cut_324b96_7 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_set_rate")
func _physics_process(_d: float) -> void :
	if not _cut_324b96_8:
		_cut_324b96_8 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_physics_process")
func _process(_scaled: float) -> void :
	if not _cut_324b96_9:
		_cut_324b96_9 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_process")
func _record() -> void :
	if not _cut_324b96_10:
		_cut_324b96_10 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_record")
func _snap(root: Node3D, xf: Array[Transform3D], ids: PackedInt64Array, 
		counts: PackedInt32Array, bones: PackedInt32Array, 
		budget: int) -> int:
	if not _cut_324b96_11:
		_cut_324b96_11 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_snap")
	var _cut: int
	return _cut
func _apply_frame(f: Dictionary) -> void :
	if not _cut_324b96_12:
		_cut_324b96_12 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_apply_frame")
func _node_list(root: Node3D) -> Array[Node3D]:
	if not _cut_324b96_13:
		_cut_324b96_13 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_node_list")
	var _cut: Array[Node3D]
	return _cut
func _walk(n: Node, out: Array[Node3D]) -> void :
	if not _cut_324b96_14:
		_cut_324b96_14 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_walk")
func _skeleton(root: Node3D) -> Skeleton3D:
	if not _cut_324b96_15:
		_cut_324b96_15 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_skeleton")
	var _cut: Skeleton3D
	return _cut
func _place(at: Vector3) -> void :
	if not _cut_324b96_16:
		_cut_324b96_16 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_place")
func _place_unit(at: Vector3) -> void :
	if not _cut_324b96_17:
		_cut_324b96_17 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_place_unit")
func _place_hull(at: Vector3) -> void :
	if not _cut_324b96_18:
		_cut_324b96_18 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_place_hull")
func detonate(at: Vector3) -> void :
	if not _cut_324b96_19:
		_cut_324b96_19 = true
		print("[demo-cut] res://scripts/modes/studio.gd:detonate")
func set_posed(on: bool) -> void :
	if not _cut_324b96_20:
		_cut_324b96_20 = true
		print("[demo-cut] res://scripts/modes/studio.gd:set_posed")
func engage() -> void :
	if not _cut_324b96_21:
		_cut_324b96_21 = true
		print("[demo-cut] res://scripts/modes/studio.gd:engage")
func _nearest_foe(team: int, from: Vector3, armour_only: bool) -> Node3D:
	if not _cut_324b96_22:
		_cut_324b96_22 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_nearest_foe")
	var _cut: Node3D
	return _cut
func _apply_posed() -> void :
	if not _cut_324b96_23:
		_cut_324b96_23 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_apply_posed")
func _snap_side(t: int, at: Vector3) -> void :
	if not _cut_324b96_24:
		_cut_324b96_24 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_snap_side")
func _face(n: Node3D, dir: Vector3) -> void :
	if not _cut_324b96_25:
		_cut_324b96_25 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_face")
func _rotate_held(deg: float) -> void :
	if not _cut_324b96_26:
		_cut_324b96_26 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_rotate_held")
func _delete(n: Node3D) -> void :
	if not _cut_324b96_27:
		_cut_324b96_27 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_delete")
func _forget_nodes() -> void :
	if not _cut_324b96_28:
		_cut_324b96_28 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_forget_nodes")
func _compose(spec: String) -> void :
	if not _cut_324b96_29:
		_cut_324b96_29 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_compose")
func _pick(mp: Vector2) -> Node3D:
	if not _cut_324b96_30:
		_cut_324b96_30 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_pick")
	var _cut: Node3D
	return _cut
func _ground_under_mouse() -> Vector3:
	if not _cut_324b96_31:
		_cut_324b96_31 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_ground_under_mouse")
	var _cut: Vector3
	return _cut
func capture() -> void :
	if not _cut_324b96_32:
		_cut_324b96_32 = true
		print("[demo-cut] res://scripts/modes/studio.gd:capture")
func _input(e: InputEvent) -> void :
	if not _cut_324b96_33:
		_cut_324b96_33 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_input")
func _mouse_button(e: InputEventMouseButton) -> void :
	if not _cut_324b96_34:
		_cut_324b96_34 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_mouse_button")
func _mouse_motion(e: InputEventMouseMotion) -> void :
	if not _cut_324b96_35:
		_cut_324b96_35 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_mouse_motion")
func _key(e: InputEventKey) -> void :
	if not _cut_324b96_36:
		_cut_324b96_36 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_key")
func _number(i: int) -> void :
	if not _cut_324b96_37:
		_cut_324b96_37 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_number")
func _cycle_item(d: int) -> void :
	if not _cut_324b96_38:
		_cut_324b96_38 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_cycle_item")
func _set_pitch(i: int) -> void :
	if not _cut_324b96_39:
		_cut_324b96_39 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_set_pitch")
func _build_overlay() -> void :
	if not _cut_324b96_40:
		_cut_324b96_40 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_build_overlay")
func _say(s: String) -> void :
	if not _cut_324b96_41:
		_cut_324b96_41 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_say")
func _item_line() -> String:
	if not _cut_324b96_42:
		_cut_324b96_42 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_item_line")
	var _cut: String
	return _cut
func _refresh() -> void :
	if not _cut_324b96_43:
		_cut_324b96_43 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_refresh")
func _bar() -> String:
	if not _cut_324b96_44:
		_cut_324b96_44 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_bar")
	var _cut: String
	return _cut
func _build_marks() -> void :
	if not _cut_324b96_45:
		_cut_324b96_45 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_build_marks")
func _draw() -> void :
	if not _cut_324b96_46:
		_cut_324b96_46 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_draw")
func _vert(im: ImmediateMesh, at: Vector3, col: Color) -> void :
	if not _cut_324b96_47:
		_cut_324b96_47 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_vert")
func _ring(im: ImmediateMesh, at: Vector3, r: float, col: Color) -> void :
	if not _cut_324b96_48:
		_cut_324b96_48 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_ring")
func _cross(im: ImmediateMesh, at: Vector3, col: Color) -> void :
	if not _cut_324b96_49:
		_cut_324b96_49 = true
		print("[demo-cut] res://scripts/modes/studio.gd:_cross")
