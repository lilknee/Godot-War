class_name CampaignMap
extends CanvasLayer


static var _cut_e3af2b_1: bool = false
static var _cut_e3af2b_2: bool = false
static var _cut_e3af2b_3: bool = false
static var _cut_e3af2b_4: bool = false
static var _cut_e3af2b_5: bool = false
static var _cut_e3af2b_6: bool = false
static var _cut_e3af2b_7: bool = false
static var _cut_e3af2b_8: bool = false
static var _cut_e3af2b_9: bool = false
static var _cut_e3af2b_10: bool = false
static var _cut_e3af2b_11: bool = false
static var _cut_e3af2b_12: bool = false
static var _cut_e3af2b_13: bool = false
static var _cut_e3af2b_14: bool = false
static var _cut_e3af2b_15: bool = false
static var _cut_e3af2b_16: bool = false
static var _cut_e3af2b_17: bool = false
static var _cut_e3af2b_18: bool = false
static var _cut_e3af2b_19: bool = false
static var _cut_e3af2b_20: bool = false
static var _cut_e3af2b_21: bool = false
static var _cut_e3af2b_22: bool = false
static var _cut_e3af2b_23: bool = false
static var _cut_e3af2b_24: bool = false
static var _cut_e3af2b_25: bool = false
static var _cut_e3af2b_26: bool = false
static var _cut_e3af2b_27: bool = false
static var _cut_e3af2b_28: bool = false
static var _cut_e3af2b_29: bool = false
static var _cut_e3af2b_30: bool = false
static var _cut_e3af2b_31: bool = false
static var _cut_e3af2b_32: bool = false
static var _cut_e3af2b_33: bool = false
static var _cut_e3af2b_34: bool = false
static var _cut_e3af2b_35: bool = false
static var _cut_e3af2b_36: bool = false
static var _cut_e3af2b_37: bool = false
static var _cut_e3af2b_38: bool = false
static var _cut_e3af2b_39: bool = false
static var _cut_e3af2b_40: bool = false
static var _cut_e3af2b_41: bool = false
static var _cut_e3af2b_42: bool = false
static var _cut_e3af2b_43: bool = false
static var _cut_e3af2b_44: bool = false
static var _cut_e3af2b_45: bool = false
static var _cut_e3af2b_46: bool = false
static var _cut_e3af2b_47: bool = false
static var _cut_e3af2b_48: bool = false
static var _cut_e3af2b_49: bool = false
static var _cut_e3af2b_50: bool = false
static var _cut_e3af2b_51: bool = false
static var _cut_e3af2b_52: bool = false
static var _cut_e3af2b_53: bool = false
static var _cut_e3af2b_54: bool = false
static var _cut_e3af2b_55: bool = false
static var _cut_e3af2b_56: bool = false
static var _cut_e3af2b_57: bool = false
static var _cut_e3af2b_58: bool = false
static var _cut_e3af2b_59: bool = false
static var _cut_e3af2b_60: bool = false
static var _cut_e3af2b_61: bool = false
static var _cut_e3af2b_62: bool = false
static var _cut_e3af2b_63: bool = false
static var _cut_e3af2b_64: bool = false
static var _cut_e3af2b_65: bool = false
static var _cut_e3af2b_66: bool = false
static var _cut_e3af2b_67: bool = false
static var _cut_e3af2b_68: bool = false
static var _cut_e3af2b_69: bool = false
static var _cut_e3af2b_70: bool = false
static var _cut_e3af2b_71: bool = false
static var _cut_e3af2b_72: bool = false
static var _cut_e3af2b_73: bool = false
static var _cut_e3af2b_74: bool = false
static var _cut_e3af2b_75: bool = false
static var _cut_e3af2b_76: bool = false
static var _cut_e3af2b_77: bool = false
static var _cut_e3af2b_78: bool = false
static var _cut_e3af2b_79: bool = false
static var _cut_e3af2b_80: bool = false
static var _cut_e3af2b_81: bool = false
static var _cut_e3af2b_82: bool = false
static var SNOW: = Color(0.9, 0.92, 0.93)
static var TABLE: = Color(0.085, 0.1, 0.115)
static var TRACK: = Color(0.55, 0.57, 0.59, 0.85)
static var TRENCH: = Color(0.2, 0.21, 0.22, 0.85)
static var PENCIL: = Color(0.8, 0.56, 0.18)
const RESERVE_RING: = 11.0
static var FLASH: = Color(1.0, 0.8, 0.45)
const CROWN_ZOOM: = 1300.0
const GROUP_ZOOM: = 2300.0
const CROWN_R: = 0.27
const PHOTO_PX: = 768
var campaign = null
var ground: Node2D
var marks: Control
var hud: Control
var keep: Control
var _base: Node2D
const TOP_BAR: = preload("res://scripts/ui/campaign_top_bar.gd")
const RADIO: = preload("res://scripts/ui/campaign_radio.gd")
const PLATE: = preload("res://scripts/ui/campaign_plate.gd")
const HUD_GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const STAFF: = preload("res://scripts/ui/campaign_staff.gd")
const MAP_STAFF: = preload("res://scripts/ui/campaign_map_staff.gd")
const WORDS: = preload("res://scripts/ui/campaign_map_words.gd")
const MASSING: = preload("res://scripts/ui/campaign_map_massing.gd")
const MAP_MORALE: = preload("res://scripts/ui/campaign_map_morale.gd")
const MAP_GROUND: = preload("res://scripts/ui/campaign_map_ground.gd")
const MAP_PENS: = preload("res://scripts/ui/campaign_map_pens.gd")
const DELIVERY: = preload("res://scripts/ui/campaign_delivery.gd")
const UNIT_CARD: = preload("res://scripts/ui/campaign_unit_card.gd")
const MAP_ETA: = preload("res://scripts/ui/campaign_map_eta.gd")
const SUPPLY_CARD: = preload("res://scripts/ui/campaign_supply_card.gd")
const MAP_TOWNS: = preload("res://scripts/ui/campaign_map_towns.gd")
var towns_fx = MAP_TOWNS.new()
var card = null
const MAP_FIRE: = preload("res://scripts/ui/campaign_map_fire.gd")
const MAP_REINF: = preload("res://scripts/logistics/campaign_reinforcements.gd")
var fire = null
var supply_card: Control = null
var delivery: Control = null
var staff: Control = null
const PRISONERS_PANEL: = preload("res://scripts/ui/campaign_prisoners_panel.gd")
var prisoners: Control = null
var staff_fx = MAP_STAFF.new()
var words = WORDS.new()
var top_bar: Control = null
var radio: Control = null
var plate: Control = null
var base_panel: CampaignBasePanel = null
var _hud_ms: = 0
var _alpha: = 0.0
var _ink: = 1.0
static var old_alpha: = UserArgs.args.has("--oldmapalpha")
var _zoom: = 0.0
var _tf: = Transform2D.IDENTITY
var _painted: = {}
var _paint_task: = -1
var _paint_job: = -1
var _paint_mutex: = Mutex.new()
var _paint_out: = {}
var _near: = true
var _photos: = {}
const WARM_FRAMES: = 4
var _warm: = WARM_FRAMES
var _crown_tex: ImageTexture = null
var _crown_mesh: ArrayMesh = null
var _selected: = -1
var _sel: Array = []
var _box_from: = Vector2.INF
var _box_to: = Vector2.ZERO
var _boxing: = false
var _box_add: = false
var _fob_sel: = -1
var _group_tap: = {}
var _group_of: = {}
var _groups_src = null
var _last_click_ms: = 0
var _drawing: = -1
var _draw_pts: = PackedVector2Array()
var _draw_last: = Vector2.ZERO
var _last_click_at: = Vector2.INF
var _fx: = CampaignMapFx.new()
var supply_view: = false
var diary: CampaignDiaryPanel = null
var _snap_n: = -1
var _snap_ms: = 0
var _rally_chip: = Rect2()
var _fob_said: = ""
var _fob_said_ms: = 0
var table: CampaignTable = null
var war_table: WarTable = null
var front_fx: CampaignMapFront = null
var counters: CampaignCounters = null
var _sectors: Node2D = null
var _craters_root: Node2D = null
var _crowns_root: Node2D = null
var _roofs_root: Node2D = null
var _rivers: _Rivers = null
var _old_front: = false
var _old_ground: = false
var _old_table: = false
var _old_night: = false
var _old_photo: = false
var _paint_tasks: = {}
const PAINT_AT_ONCE: = 2
var _dirty: = {}
var _fading: Array = []
var _sprite_mesh: ArrayMesh = null
var _crown_mat: ShaderMaterial = null
var _roof_mat: ShaderMaterial = null
var _block_mat: ShaderMaterial = null
var _crater_mat: ShaderMaterial = null
var _crater_check: = 0
var night_now: = 0.0
func setup(c) -> void :
	if not _cut_e3af2b_1:
		_cut_e3af2b_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:setup")
func style() -> int:
	if not _cut_e3af2b_2:
		_cut_e3af2b_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:style")
	var _cut: int
	return _cut
func _make_sprite_materials() -> void :
	if not _cut_e3af2b_3:
		_cut_e3af2b_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_make_sprite_materials")
func _warm_fonts() -> void :
	if not _cut_e3af2b_4:
		_cut_e3af2b_4 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_warm_fonts")
func _make_crown() -> void :
	if not _cut_e3af2b_5:
		_cut_e3af2b_5 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_make_crown")
func _build_hud() -> void :
	if not _cut_e3af2b_6:
		_cut_e3af2b_6 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_build_hud")
func _place_hud() -> void :
	if not _cut_e3af2b_7:
		_cut_e3af2b_7 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_place_hud")
func set_zoom(z: float, hold: = -1.0) -> void :
	if not _cut_e3af2b_8:
		_cut_e3af2b_8 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:set_zoom")
func set_ink(k: float) -> void :
	if not _cut_e3af2b_9:
		_cut_e3af2b_9 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:set_ink")
func _set_alpha(a: float) -> void :
	if not _cut_e3af2b_10:
		_cut_e3af2b_10 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_set_alpha")
func _mark_input() -> void :
	if not _cut_e3af2b_11:
		_cut_e3af2b_11 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_mark_input")
func shown() -> bool:
	if not _cut_e3af2b_12:
		_cut_e3af2b_12 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:shown")
	var _cut: bool
	return _cut
func show_building(sector_name: String) -> void :
	if not _cut_e3af2b_13:
		_cut_e3af2b_13 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:show_building")
func _process(_delta: float) -> void :
	if not _cut_e3af2b_14:
		_cut_e3af2b_14 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_process")
var _one_shown: = false
func _process_map() -> void :
	if not _cut_e3af2b_15:
		_cut_e3af2b_15 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_process_map")
func _tick_look() -> void :
	if not _cut_e3af2b_16:
		_cut_e3af2b_16 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_tick_look")
func _projection() -> void :
	if not _cut_e3af2b_17:
		_cut_e3af2b_17 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_projection")
func to_screen(p: Vector2) -> Vector2:
	if not _cut_e3af2b_18:
		_cut_e3af2b_18 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:to_screen")
	var _cut: Vector2
	return _cut
func to_front(s: Vector2) -> Vector2:
	if not _cut_e3af2b_19:
		_cut_e3af2b_19 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:to_front")
	var _cut: Vector2
	return _cut
func px_per_m() -> float:
	if not _cut_e3af2b_20:
		_cut_e3af2b_20 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:px_per_m")
	var _cut: float
	return _cut
func _paint_next(ring: bool) -> void :
	if not _cut_e3af2b_21:
		_cut_e3af2b_21 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_paint_next")
func _paint_pick(ring: bool) -> int:
	if not _cut_e3af2b_22:
		_cut_e3af2b_22 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_paint_pick")
	var _cut: int
	return _cut
func _paint_new(i: int, f: CampaignFront, st: int, craters: PackedFloat32Array, works: Array, 
		front_roads: bool) -> void :
	if not _cut_e3af2b_23:
		_cut_e3af2b_23 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_paint_new")
func _paint(i: int, sector_seed: int, centre: Vector2) -> void :
	if not _cut_e3af2b_24:
		_cut_e3af2b_24 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_paint")
static func _field_colour(kind: int, tint: float) -> Color:
	if not _cut_e3af2b_25:
		_cut_e3af2b_25 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_field_colour")
	var _cut: Color
	return _cut
static func _hash01(k: int) -> float:
	if not _cut_e3af2b_26:
		_cut_e3af2b_26 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_hash01")
	var _cut: float
	return _cut
func _collect_paint() -> void :
	if not _cut_e3af2b_27:
		_cut_e3af2b_27 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_collect_paint")
func _collect_old(out: Dictionary) -> void :
	if not _cut_e3af2b_28:
		_cut_e3af2b_28 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_collect_old")
func _lod() -> void :
	if not _cut_e3af2b_29:
		_cut_e3af2b_29 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_lod")
func photograph(s: int) -> void :
	if not _cut_e3af2b_30:
		_cut_e3af2b_30 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:photograph")
func painting() -> bool:
	if not _cut_e3af2b_31:
		_cut_e3af2b_31 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:painting")
	var _cut: bool
	return _cut
func painted_count() -> int:
	if not _cut_e3af2b_32:
		_cut_e3af2b_32 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:painted_count")
	var _cut: int
	return _cut
func _exit_tree() -> void :
	if not _cut_e3af2b_33:
		_cut_e3af2b_33 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_exit_tree")
func finish() -> void :
	if not _cut_e3af2b_34:
		_cut_e3af2b_34 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:finish")
func _tick_hud() -> void :
	if not _cut_e3af2b_35:
		_cut_e3af2b_35 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_tick_hud")
func _front_y_near(snap: Dictionary, x: float) -> float:
	if not _cut_e3af2b_36:
		_cut_e3af2b_36 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_front_y_near")
	var _cut: float
	return _cut
func _radio_pressed(at: Vector2) -> void :
	if not _cut_e3af2b_37:
		_cut_e3af2b_37 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_radio_pressed")
static var reserve_map_on: bool = not UserArgs.args.has("--oldreservemap")
static var reserve_said_on: bool = not UserArgs.args.has("--oldreservesaid")
static var reserve_said_n: = 0
var _ptr: = Vector2.INF
func reserve_armed() -> bool:
	if not _cut_e3af2b_38:
		_cut_e3af2b_38 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:reserve_armed")
	var _cut: bool
	return _cut
func _on_marks_input(e: InputEvent) -> void :
	if not _cut_e3af2b_39:
		_cut_e3af2b_39 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_on_marks_input")
func _draw_waypoints(ci: Control, snap: Dictionary) -> void :
	if not _cut_e3af2b_40:
		_cut_e3af2b_40 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_draw_waypoints")
func _plan_at(sp: Vector2) -> int:
	if not _cut_e3af2b_41:
		_cut_e3af2b_41 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_plan_at")
	var _cut: int
	return _cut
func _unit_at(sp: Vector2) -> int:
	if not _cut_e3af2b_42:
		_cut_e3af2b_42 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_unit_at")
	var _cut: int
	return _cut
func _units_in(r: Rect2) -> Array:
	if not _cut_e3af2b_43:
		_cut_e3af2b_43 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_units_in")
	var _cut: Array
	return _cut
func _mine_unit(u: Dictionary) -> bool:
	if not _cut_e3af2b_44:
		_cut_e3af2b_44 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_mine_unit")
	var _cut: bool
	return _cut
func _mine_unit_id(id: int) -> bool:
	if not _cut_e3af2b_45:
		_cut_e3af2b_45 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_mine_unit_id")
	var _cut: bool
	return _cut
func force_tint(side: int, force: int) -> Color:
	if not _cut_e3af2b_46:
		_cut_e3af2b_46 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:force_tint")
	var _cut: Color
	return _cut
func _fob_at(sp: Vector2) -> int:
	if not _cut_e3af2b_47:
		_cut_e3af2b_47 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_fob_at")
	var _cut: int
	return _cut
func is_selected(id: int) -> bool:
	if not _cut_e3af2b_48:
		_cut_e3af2b_48 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:is_selected")
	var _cut: bool
	return _cut
func _set_sel(ids: Array) -> void :
	if not _cut_e3af2b_49:
		_cut_e3af2b_49 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_set_sel")
func group_num(id: int) -> int:
	if not _cut_e3af2b_50:
		_cut_e3af2b_50 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:group_num")
	var _cut: int
	return _cut
func _input(e: InputEvent) -> void :
	if not _cut_e3af2b_51:
		_cut_e3af2b_51 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_input")
func _look_at_units(ids: Array) -> void :
	if not _cut_e3af2b_52:
		_cut_e3af2b_52 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_look_at_units")
func _draw_held(ci: Control) -> void :
	if not _cut_e3af2b_53:
		_cut_e3af2b_53 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_draw_held")
func rally_on() -> bool:
	if not _cut_e3af2b_54:
		_cut_e3af2b_54 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:rally_on")
	var _cut: bool
	return _cut
func _my_rally() -> int:
	if not _cut_e3af2b_55:
		_cut_e3af2b_55 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_my_rally")
	var _cut: int
	return _cut
func _rally_toggle() -> void :
	if not _cut_e3af2b_56:
		_cut_e3af2b_56 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_rally_toggle")
func _pieces_live() -> bool:
	if not _cut_e3af2b_57:
		_cut_e3af2b_57 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_pieces_live")
	var _cut: bool
	return _cut
func _enemy_at(sp: Vector2) -> bool:
	if not _cut_e3af2b_58:
		_cut_e3af2b_58 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_enemy_at")
	var _cut: bool
	return _cut
func _enemy_id_at(sp: Vector2) -> int:
	if not _cut_e3af2b_59:
		_cut_e3af2b_59 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_enemy_id_at")
	var _cut: int
	return _cut
func _enemy_pos(id: int) -> Vector2:
	if not _cut_e3af2b_60:
		_cut_e3af2b_60 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_enemy_pos")
	var _cut: Vector2
	return _cut
class _FrontBase extends Node2D:
	var map: CampaignMap
	func _draw() -> void :
		pass
class _Rivers extends Node2D:
	var map: CampaignMap
	var n: = -1
	func _draw() -> void :
		pass
class _Marks extends Control:
	var map: CampaignMap
	func _ready() -> void :
		pass
	func _draw() -> void :
		pass
func draw_marks(ci: Control) -> void :
	if not _cut_e3af2b_61:
		_cut_e3af2b_61 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:draw_marks")
func _draw_reserve(ci: Control) -> void :
	if not _cut_e3af2b_62:
		_cut_e3af2b_62 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_draw_reserve")
func _draw_marks(ci: Control) -> void :
	if not _cut_e3af2b_63:
		_cut_e3af2b_63 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_draw_marks")
const LINE_BAND: = 1.6
var _line_geo: = {}
func _draw_lines(ci: Control, snap: Dictionary, view: Rect2, ppm: float, mine: int) -> void :
	if not _cut_e3af2b_64:
		_cut_e3af2b_64 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_draw_lines")
const BELT_DRAW: = 90.0
var _front_key: = ""
var _front_geo: = {}
func _front_geometry(snap: Dictionary, mine: int, ppm: float) -> Dictionary:
	if not _cut_e3af2b_65:
		_cut_e3af2b_65 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_front_geometry")
	var _cut: Dictionary
	return _cut
func _line_geometry(ln: Dictionary, stage: int, band: int, bppm: float, close: bool) -> Dictionary:
	if not _cut_e3af2b_66:
		_cut_e3af2b_66 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_line_geometry")
	var _cut: Dictionary
	return _cut
static func _dash_segs(into: PackedVector2Array, a: Vector2, b: Vector2, on: float, off: float) -> void :
	if not _cut_e3af2b_67:
		_cut_e3af2b_67 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_dash_segs")
func _view_box(r: Rect2) -> Rect2:
	if not _cut_e3af2b_68:
		_cut_e3af2b_68 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_view_box")
	var _cut: Rect2
	return _cut
func _draw_ops(ci: Control, snap: Dictionary, view: Rect2, mine: int) -> void :
	if not _cut_e3af2b_69:
		_cut_e3af2b_69 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_draw_ops")
func _draw_towns(ci: Control, snap: Dictionary, view: Rect2) -> void :
	if not _cut_e3af2b_70:
		_cut_e3af2b_70 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_draw_towns")
func _clock_of(t: float) -> String:
	if not _cut_e3af2b_71:
		_cut_e3af2b_71 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_clock_of")
	var _cut: String
	return _cut
func _rect_of(pts: PackedVector2Array) -> Rect2:
	if not _cut_e3af2b_72:
		_cut_e3af2b_72 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_rect_of")
	var _cut: Rect2
	return _cut
func counter_list(snap: Dictionary) -> Array:
	if not _cut_e3af2b_73:
		_cut_e3af2b_73 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:counter_list")
	var _cut: Array
	return _cut
func counter_scale() -> float:
	if not _cut_e3af2b_74:
		_cut_e3af2b_74 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:counter_scale")
	var _cut: float
	return _cut
func _draw_units(ci: Control, snap: Dictionary, view: Rect2) -> void :
	if not _cut_e3af2b_75:
		_cut_e3af2b_75 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_draw_units")
func _attack_arrow(ci: Control, a: Vector2, b: Vector2, col: Color) -> void :
	if not _cut_e3af2b_76:
		_cut_e3af2b_76 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_attack_arrow")
func _draw_grouped(ci: Control, snap: Dictionary, view: Rect2) -> void :
	if not _cut_e3af2b_77:
		_cut_e3af2b_77 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_draw_grouped")
func _symbol(ci: Control, at: Vector2, own: bool, kind: int, size: int, strength: float, faded: bool) -> void :
	if not _cut_e3af2b_78:
		_cut_e3af2b_78 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_symbol")
func _draw_plan(ci: Control, kind: int, pts: PackedVector2Array, stage: int) -> void :
	if not _cut_e3af2b_79:
		_cut_e3af2b_79 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_draw_plan")
func _draw_path_arrow(ci: Control, pts: PackedVector2Array, stage: int) -> void :
	if not _cut_e3af2b_80:
		_cut_e3af2b_80 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_draw_path_arrow")
func _pencil_arrow(ci: Control, a: Vector2, b: Vector2) -> void :
	if not _cut_e3af2b_81:
		_cut_e3af2b_81 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_pencil_arrow")
func _dash(ci: CanvasItem, a: Vector2, b: Vector2, c: Color, w: float, on: float, off: float) -> void :
	if not _cut_e3af2b_82:
		_cut_e3af2b_82 = true
		print("[demo-cut] res://scripts/ui/campaign_map.gd:_dash")
