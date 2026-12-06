class_name WarTable
extends Control


static var _cut_127370_1: bool = false
static var _cut_127370_2: bool = false
static var _cut_127370_3: bool = false
static var _cut_127370_4: bool = false
static var _cut_127370_5: bool = false
static var _cut_127370_6: bool = false
static var _cut_127370_7: bool = false
static var _cut_127370_8: bool = false
static var _cut_127370_9: bool = false
static var _cut_127370_10: bool = false
static var _cut_127370_11: bool = false
static var _cut_127370_12: bool = false
static var _cut_127370_13: bool = false
static var _cut_127370_14: bool = false
static var _cut_127370_15: bool = false
static var _cut_127370_16: bool = false
static var _cut_127370_17: bool = false
static var _cut_127370_18: bool = false
static var _cut_127370_19: bool = false
static var _cut_127370_20: bool = false
static var _cut_127370_21: bool = false
static var _cut_127370_22: bool = false
static var _cut_127370_23: bool = false
static var _cut_127370_24: bool = false
static var _cut_127370_25: bool = false
static var _cut_127370_26: bool = false
static var _cut_127370_27: bool = false
static var _cut_127370_28: bool = false
static var _cut_127370_29: bool = false
static var _cut_127370_30: bool = false
static var _cut_127370_31: bool = false
static var _cut_127370_32: bool = false
static var _cut_127370_33: bool = false
static var _cut_127370_34: bool = false
static var _cut_127370_35: bool = false
static var _cut_127370_36: bool = false
static var _cut_127370_37: bool = false
static var _cut_127370_38: bool = false
static var _cut_127370_39: bool = false
const PRINT: = preload("res://shaders/war_table_print.gdshader")
const WAX: = preload("res://shaders/war_table_wax.gdshader")
const FLAME: = preload("res://shaders/war_table_flame.gdshader")
const SMOKE: = preload("res://shaders/war_table_smoke.gdshader")
const LENS: = preload("res://shaders/war_table_lens.gdshader")
const DIAL: = preload("res://shaders/war_table_dial.gdshader")
const PROP: = preload("res://shaders/war_table_prop.gdshader")
const GLASS: = preload("res://shaders/war_table_glass.gdshader")
const ROOM: = preload("res://shaders/war_table_room.gdshader")
const PHOTO: = preload("res://scripts/ui/war_table_photo.gd")
const DIR: = "res://Assets/WarTable/"
const CRATE: = "res://Assets/AmmoCrate/ammo_crate.glb"
const MODELS: = ["table.glb", "maps.glb", "ak47.glb", "compass.glb", "candle.glb", "pen.glb"]
const TEXTURES: = ["tex/table_albedo.png", "tex/table_normal.png", "tex/table_orm.png", "tex/paper_albedo.png", 
	"tex/paper_back.png", "tex/paper_normal.png", "tex/paper_orm.png", "tex/ak47_albedo.png", "tex/ak47_normal.png", 
	"tex/ak47_orm.png", "tex/compass_dial.png", "tex/compass_scratch.png"]
const PRINTS: = ["tex/print_desert.png", "tex/print_city.png", "tex/print_autumn.png", "tex/print_river.png"]
const PAPER_SCALE: = 1.25
const FOLD: = 0.069
const SHEET_INSET: = 0.06
const MARGIN_SIDE: = 0.2
const MARGIN_FAR: = 0.075
const MARGIN_NEAR: = 0.075
const PAPER_Y: = 0.0007
const TABLE_L: = 2.0
const TABLE_W: = 1.3
const FLOOR_Y: = -0.78
const CAM_BACK: = 4.0
const FOCUS_DEEP: = 0.24
const FOCUS_SOFT: = 0.42
const BLUR: = 0.11
const WARM: = 4
const LAYER_OWN: = 1 << 4
const LAYER_AK: = 1 << 5
const SMOKE_THREAD: = false
static var off: = UserArgs.args.has("--oldwartable")
static var old_size: = UserArgs.args.has("--oldwartablesize")
const TRUE_NEAR: = 320.0
const TRUE_FAR: = 900.0
const POOL: = 0.18
const LENS_SMOKE: = 0.55
const LENS_VIGNETTE: = 0.62
const LENS_GRAIN: = 0.045
static var old_colour: = UserArgs.args.has("--oldwartablecolour")
static var force_true: = -1.0
const SHIP: = true
var map = null
var vp: SubViewport = null
var cam: Camera3D = null
var attrs: CameraAttributesPractical = null
var env: Environment = null
var scene: Node3D = null
var lamp: SpotLight3D = null
var candle_light: OmniLight3D = null
var lens: ShaderMaterial = null
var print_mat: ShaderMaterial = null
var flame_mats: Array = []
var smoke_mats: Array = []
var wax_mats: Array = []
var k: = 0.0003
var centre: = Vector3.ZERO
var mid: = Vector2.ZERO
var origin: = Vector2.ZERO
var _true: _TrueColour = null
var _alpha: = 0.0
var _built: = false
var _warm: = 0
var _photo_v: = -1
var _flame_at: = Vector3.ZERO
var _light_at: = Vector3.ZERO
var _t: = 0.0
var _flick: = 1.0
var _gust: = 0.0
var _gust_t: = 0.0
var _dof_on: = false
var _size: = Vector2i.ZERO
var _res: = {}
var _wanted: Array = []
var _done: = false
var _parts: Array = []
static func wanted(c) -> bool:
	if not _cut_127370_1:
		_cut_127370_1 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:wanted")
	var _cut: bool
	return _cut
func setup(m) -> void :
	if not _cut_127370_2:
		_cut_127370_2 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:setup")
func _files() -> Array:
	if not _cut_127370_3:
		_cut_127370_3 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_files")
	var _cut: Array
	return _cut
func _make_view() -> void :
	if not _cut_127370_4:
		_cut_127370_4 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_make_view")
func _process(delta: float) -> void :
	if not _cut_127370_5:
		_cut_127370_5 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_process")
func _loaded() -> bool:
	if not _cut_127370_6:
		_cut_127370_6 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_loaded")
	var _cut: bool
	return _cut
func _load(path: String) -> Resource:
	if not _cut_127370_7:
		_cut_127370_7 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_load")
	var _cut: Resource
	return _cut
func _tex(f: String) -> Texture2D:
	if not _cut_127370_8:
		_cut_127370_8 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_tex")
	var _cut: Texture2D
	return _cut
func _meshes(f: String) -> Dictionary:
	if not _cut_127370_9:
		_cut_127370_9 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_meshes")
	var _cut: Dictionary
	return _cut
func _put(mesh: Mesh, mat: Material, at: Vector3, yaw_deg: = 0.0, s: = 1.0, shadow: = true) -> MeshInstance3D:
	if not _cut_127370_10:
		_cut_127370_10 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_put")
	var _cut: MeshInstance3D
	return _cut
func _prop(col: Color, metal: float, rough: float, albedo: = "", normal: = "", orm: = "") -> ShaderMaterial:
	if not _cut_127370_11:
		_cut_127370_11 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_prop")
	var _cut: ShaderMaterial
	return _cut
func _orm(albedo: String, normal: String, orm: String, tint: = Color.WHITE) -> ShaderMaterial:
	if not _cut_127370_12:
		_cut_127370_12 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_orm")
	var _cut: ShaderMaterial
	return _cut
func _brass(rough: = 0.32) -> ShaderMaterial:
	if not _cut_127370_13:
		_cut_127370_13 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_brass")
	var _cut: ShaderMaterial
	return _cut
func _plain(col: Color, metal: float, rough: float) -> ShaderMaterial:
	if not _cut_127370_14:
		_cut_127370_14 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_plain")
	var _cut: ShaderMaterial
	return _cut
func _room() -> ShaderMaterial:
	if not _cut_127370_15:
		_cut_127370_15 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_room")
	var _cut: ShaderMaterial
	return _cut
func _paper(print_tex: Texture2D = null, by_uv: = false, uv_rect: = Rect2(0.04, 0.04, 0.92, 0.92), turn: = false) -> ShaderMaterial:
	if not _cut_127370_16:
		_cut_127370_16 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_paper")
	var _cut: ShaderMaterial
	return _cut
func _part(what: String, t0: int) -> void :
	if not _cut_127370_17:
		_cut_127370_17 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_part")
func _build() -> void :
	if not _cut_127370_18:
		_cut_127370_18 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_build")
func _turned(v: Vector3, yaw_deg: float) -> Vector3:
	if not _cut_127370_19:
		_cut_127370_19 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_turned")
	var _cut: Vector3
	return _cut
func _bounds(n: Node) -> AABB:
	if not _cut_127370_20:
		_cut_127370_20 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_bounds")
	var _cut: AABB
	return _cut
func _wax(wick: Vector3, lit: float) -> ShaderMaterial:
	if not _cut_127370_21:
		_cut_127370_21 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_wax")
	var _cut: ShaderMaterial
	return _cut
func _dial_mat() -> ShaderMaterial:
	if not _cut_127370_22:
		_cut_127370_22 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_dial_mat")
	var _cut: ShaderMaterial
	return _cut
func _add_flame(at: Vector3, s: float, seed: float) -> void :
	if not _cut_127370_23:
		_cut_127370_23 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_add_flame")
func _warm_view() -> void :
	if not _cut_127370_24:
		_cut_127370_24 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_warm_view")
func _tone_chain() -> void :
	if not _cut_127370_25:
		_cut_127370_25 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_tone_chain")
func _scene(w: Vector3) -> Vector3:
	if not _cut_127370_26:
		_cut_127370_26 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_scene")
	var _cut: Vector3
	return _cut
func candle_front() -> Vector2:
	if not _cut_127370_27:
		_cut_127370_27 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:candle_front")
	var _cut: Vector2
	return _cut
func gpu_ms() -> float:
	if not _cut_127370_28:
		_cut_127370_28 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:gpu_ms")
	var _cut: float
	return _cut
func cpu_ms() -> float:
	if not _cut_127370_29:
		_cut_127370_29 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:cpu_ms")
	var _cut: float
	return _cut
func _take_photo() -> void :
	if not _cut_127370_30:
		_cut_127370_30 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_take_photo")
func _overprint(c, sheet: Rect2, b0: Vector3, e: Vector2) -> void :
	if not _cut_127370_31:
		_cut_127370_31 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_overprint")
func _title(c) -> String:
	if not _cut_127370_32:
		_cut_127370_32 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_title")
	var _cut: String
	return _cut
func set_alpha(a: float) -> void :
	if not _cut_127370_33:
		_cut_127370_33 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:set_alpha")
func _dof(on: bool) -> void :
	if not _cut_127370_34:
		_cut_127370_34 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_dof")
func _exit_tree() -> void :
	if not _cut_127370_35:
		_cut_127370_35 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_exit_tree")
func _fit_size() -> void :
	if not _cut_127370_36:
		_cut_127370_36 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_fit_size")
func _draw() -> void :
	if not _cut_127370_37:
		_cut_127370_37 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_draw")
func view() -> void :
	if not _cut_127370_38:
		_cut_127370_38 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:view")
func _flicker(dt: float) -> void :
	if not _cut_127370_39:
		_cut_127370_39 = true
		print("[demo-cut] res://scripts/ui/war_table.gd:_flicker")
class _TrueColour extends Node2D:
	var wt: WarTable = null
	var a: = 0.0
	func _draw() -> void :
		pass
class _Ink extends Node2D:
	var sheet: = Rect2()
	var px: = Vector2.ONE
	var board: = Rect2()
	var cols: = 5
	var rows: = 5
	var metres: = Vector2.ONE
	var title: = ""
	func _p(x: float, z: float) -> Vector2:
		var _cut: Vector2
		return _cut
	func _m(v: float) -> float:
		var _cut: float
		return _cut
	func _word(f: Font, s: String, at: Vector2, size: int, spacing: = 0.0) -> void :
		pass
	func _left(f: Font, s: String, at: Vector2, size: int, spacing: = 0.0) -> float:
		var _cut: float
		return _cut
	func _draw() -> void :
		pass
