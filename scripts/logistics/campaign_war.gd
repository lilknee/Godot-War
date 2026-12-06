class_name CampaignWar
extends RefCounted


static var _cut_cf334d_1: bool = false
static var _cut_cf334d_2: bool = false
static var _cut_cf334d_3: bool = false
static var _cut_cf334d_4: bool = false
static var _cut_cf334d_5: bool = false
static var _cut_cf334d_6: bool = false
static var _cut_cf334d_7: bool = false
static var _cut_cf334d_8: bool = false
static var _cut_cf334d_9: bool = false
static var _cut_cf334d_10: bool = false
static var _cut_cf334d_11: bool = false
static var _cut_cf334d_12: bool = false
static var _cut_cf334d_13: bool = false
static var _cut_cf334d_14: bool = false
static var _cut_cf334d_15: bool = false
static var _cut_cf334d_16: bool = false
static var _cut_cf334d_17: bool = false
static var _cut_cf334d_18: bool = false
static var _cut_cf334d_19: bool = false
static var _cut_cf334d_20: bool = false
static var _cut_cf334d_21: bool = false
static var _cut_cf334d_22: bool = false
static var _cut_cf334d_23: bool = false
static var _cut_cf334d_24: bool = false
static var _cut_cf334d_25: bool = false
static var _cut_cf334d_26: bool = false
static var _cut_cf334d_27: bool = false
static var _cut_cf334d_28: bool = false
static var _cut_cf334d_29: bool = false
static var _cut_cf334d_30: bool = false
static var _cut_cf334d_31: bool = false
static var _cut_cf334d_32: bool = false
static var _cut_cf334d_33: bool = false
static var _cut_cf334d_34: bool = false
static var _cut_cf334d_35: bool = false
static var _cut_cf334d_36: bool = false
static var _cut_cf334d_37: bool = false
static var _cut_cf334d_38: bool = false
static var _cut_cf334d_39: bool = false
static var _cut_cf334d_40: bool = false
static var _cut_cf334d_41: bool = false
static var _cut_cf334d_42: bool = false
static var _cut_cf334d_43: bool = false
static var _cut_cf334d_44: bool = false
static var _cut_cf334d_45: bool = false
static var _cut_cf334d_46: bool = false
static var _cut_cf334d_47: bool = false
static var _cut_cf334d_48: bool = false
static var _cut_cf334d_49: bool = false
static var _cut_cf334d_50: bool = false
static var _cut_cf334d_51: bool = false
static var _cut_cf334d_52: bool = false
static var _cut_cf334d_53: bool = false
static var _cut_cf334d_54: bool = false
static var _cut_cf334d_55: bool = false
static var _cut_cf334d_56: bool = false
static var _cut_cf334d_57: bool = false
static var _cut_cf334d_58: bool = false
static var _cut_cf334d_59: bool = false
static var _cut_cf334d_60: bool = false
static var _cut_cf334d_61: bool = false
static var _cut_cf334d_62: bool = false
static var _cut_cf334d_63: bool = false
static var _cut_cf334d_64: bool = false
static var _cut_cf334d_65: bool = false
static var _cut_cf334d_66: bool = false
static var _cut_cf334d_67: bool = false
static var _cut_cf334d_68: bool = false
static var _cut_cf334d_69: bool = false
static var _cut_cf334d_70: bool = false
static var _cut_cf334d_71: bool = false
static var _cut_cf334d_72: bool = false
static var _cut_cf334d_73: bool = false
static var _cut_cf334d_74: bool = false
static var _cut_cf334d_75: bool = false
static var _cut_cf334d_76: bool = false
static var _cut_cf334d_77: bool = false
static var _cut_cf334d_78: bool = false
static var _cut_cf334d_79: bool = false
static var _cut_cf334d_80: bool = false
static var _cut_cf334d_81: bool = false
static var _cut_cf334d_82: bool = false
static var _cut_cf334d_83: bool = false
static var _cut_cf334d_84: bool = false
static var _cut_cf334d_85: bool = false
static var _cut_cf334d_86: bool = false
static var _cut_cf334d_87: bool = false
static var _cut_cf334d_88: bool = false
const MOVE_STEP: = 0.5
const FIGHT_STEP: = 2.0
const CONTROL_STEP: = 4.0
const COMMAND_STEP: = 15.0
const CELL: = 100.0
const LETHALITY: = 0.0025
const HULL_LETHAL: = 6.0
const AA_ON_AIR: = 6.0
const HARASS: = 0.15
const HARASS_TUBE: = 0.25
const GROUND_COVER: = 1.8
const GROUND_HULL: = 1.3
const HULL_ON_MEN: = 0.5
const CLOSE: = 30.0
const CLOSE_R: = 160.0
const UNDER_FIRE_PACE: = 0.2
var _close: = 70.0 if CampaignUnit.old_reach else CLOSE
var _under_fire: = 0.55 if CampaignUnit.old_reach else UNDER_FIRE_PACE
const FORT_DIRECT: = [1.0, 1.25, 1.45, 1.65, 1.75]
const FORT_INDIRECT: = [1.0, 1.15, 1.3, 1.9, 2.1]
const NESTS_FIRE: = 1.25
const FORT_CLOSE: = 0.25
const WIRE_SLOW: = 0.4
const TRAPS_SLOW: = 0.12
const MINE_HURT: = 0.006
const MINE_HULL: = 0.012
const DIG_SECONDS: = 1440.0
const WOUNDED_SHARE: = 0.7
const KNOWN_FOR: = 1800.0
const FRESH_SHARE: = 0.12
const RECOVER_SECONDS: = 7200.0
var front: CampaignFront
var units: Array[CampaignUnit] = []
var _by_id: = {}
var _next_unit: = 1
var _next_man: = 1
var clock: = 0.0
const START_HOUR: = 6.0
const DESERT_START_HOUR: = 8.5
static func start_hour() -> float:
	if not _cut_cf334d_1:
		_cut_cf334d_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:start_hour")
	var _cut: float
	return _cut
var rng: = RandomNumberGenerator.new()
var commanders: Array[CampaignCommander] = []
var battle_size: = 60
var live_sector: = -1
var live_circle: = Vector3.ZERO
var own: = PackedFloat32Array()
var ccols: = 0
var crows: = 0
var line_pts: = PackedVector2Array()
var line_dir: = PackedVector2Array()
var grand: = false
var trench = null
var pin: = PackedFloat32Array()
const OWN_T: = 0.2
var _side_pts: Array = [PackedVector2Array(), PackedVector2Array()]
var _side_dir: Array = [PackedVector2Array(), PackedVector2Array()]
var neutral_cells: = 0
var _share0: = PackedFloat32Array()
var _share1: = PackedFloat32Array()
var fights: Array = []
var fire_lines: Array = []
var fire_out: Array = []
var fire_n: = 0
var fired_live: = [0, 0]
var fire_rng: = RandomNumberGenerator.new()
var _fights_due: Array = []
var known: Array = [{}, {}]
var fobs: Array = []
var convoys: Array = []
var logistics: CampaignLogistics = null
var lines: CampaignLines = null
var hqs: Array = []
var built_sector: = -1
var radio: Array = []
var events: Array = []
const EVENTS_KEPT: = 4000
var plans: Array = []
var _next_plan: = 1
const PLAN_LINE: = 0
const PLAN_ARROW: = 1
const PLAN_KINDS: = ["line", "arrow"]
var player_side: = -1
var ai_runs_player: = false
var full_control: = false
var human_sides: = [false, false]
var full_control_sides: = [false, false]
var wounded: = [0, 0]
var killed: = [0, 0]
var captured: = [0, 0]
var hospital: Array = [[], []]
var fallen: Array = [[], []]
var prisoners: Array = [[], []]
var _opening: = [0, 0]
var _fresh_owed: = [0.0, 0.0]
var _raised: = [0, 0]
var hulls_lost: = [0, 0]
var worth_lost: = [0.0, 0.0]
var worth_big: = [-1, -1]
var worth_big_n: = [0, 0]
const _WORTH: = preload("res://scripts/logistics/front_worth.gd")
var hold: = PackedFloat32Array()
var hold_posts: Array = []
var hold_post_ids: = {}
var posts_lost: = [0, 0]
var hold_pts: Array = [PackedVector2Array(), PackedVector2Array()]
var hold_dir: Array = [PackedVector2Array(), PackedVector2Array()]
var hold_flips: Array = []
const _HOLD: = preload("res://scripts/logistics/front_hold.gd")
const _FRONT_GENERAL: = preload("res://scripts/ai/front_general.gd")
func hold_live() -> bool:
	if not _cut_cf334d_2:
		_cut_cf334d_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:hold_live")
	var _cut: bool
	return _cut
func rule_at(p: Vector2) -> float:
	if not _cut_cf334d_3:
		_cut_cf334d_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:rule_at")
	var _cut: float
	return _cut
func rule_field() -> PackedFloat32Array:
	if not _cut_cf334d_4:
		_cut_cf334d_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:rule_field")
	var _cut: PackedFloat32Array
	return _cut
func rule_lines_of(side: int) -> PackedVector2Array:
	if not _cut_cf334d_5:
		_cut_cf334d_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:rule_lines_of")
	var _cut: PackedVector2Array
	return _cut
func rule_dirs_of(side: int) -> PackedVector2Array:
	if not _cut_cf334d_6:
		_cut_cf334d_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:rule_dirs_of")
	var _cut: PackedVector2Array
	return _cut
func rule_line_pts() -> PackedVector2Array:
	if not _cut_cf334d_7:
		_cut_cf334d_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:rule_line_pts")
	var _cut: PackedVector2Array
	return _cut
func rule_line_dir() -> PackedVector2Array:
	if not _cut_cf334d_8:
		_cut_cf334d_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:rule_line_dir")
	var _cut: PackedVector2Array
	return _cut
func rule_flips() -> Array:
	if not _cut_cf334d_9:
		_cut_cf334d_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:rule_flips")
	var _cut: Array
	return _cut
func hull_lost(u: CampaignUnit) -> void :
	if not _cut_cf334d_10:
		_cut_cf334d_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:hull_lost")
var _acc_move: = 0.0
var _acc_fight: = 0.0
var _acc_control: = 0.0
var _acc_command: = 0.0
var _grid = []
var systems: Array = []
var mind = null
var wire: Array = []
var wire_n: = 0
const WIRE_KEPT: = 3000
var settings: = {}
func setup(f: CampaignFront, war_seed: int, size_battle: int) -> void :
	if not _cut_cf334d_11:
		_cut_cf334d_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:setup")
var _takes: CampaignTakes = null
func make_systems() -> void :
	if not _cut_cf334d_12:
		_cut_cf334d_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:make_systems")
static func system_scripts() -> Array:
	if not _cut_cf334d_13:
		_cut_cf334d_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:system_scripts")
	var _cut: Array
	return _cut
func system(n: String) -> CampaignSystem:
	if not _cut_cf334d_14:
		_cut_cf334d_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:system")
	var _cut: CampaignSystem
	return _cut
func _fuel_on():
	if not _cut_cf334d_15:
		_cut_cf334d_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_fuel_on")
func post(kind: String, side: int, at: Vector2, data: Dictionary = {}) -> void :
	if not _cut_cf334d_16:
		_cut_cf334d_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:post")
static var live_orders: bool = not UserArgs.args.has("--oldliveorder")
func order(side: int, kind: String, args: Dictionary) -> String:
	if not _cut_cf334d_17:
		_cut_cf334d_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:order")
	var _cut: String
	return _cut
func front_y() -> float:
	if not _cut_cf334d_18:
		_cut_cf334d_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:front_y")
	var _cut: float
	return _cut
func ai_buys(side: int) -> bool:
	if not _cut_cf334d_19:
		_cut_cf334d_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:ai_buys")
	var _cut: bool
	return _cut
func stood_down(side: int) -> bool:
	if not _cut_cf334d_20:
		_cut_cf334d_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:stood_down")
	var _cut: bool
	return _cut
func mark_full_control() -> void :
	if not _cut_cf334d_21:
		_cut_cf334d_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:mark_full_control")
func set_full_control(side: int, on: bool, quiet: = false) -> String:
	if not _cut_cf334d_22:
		_cut_cf334d_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:set_full_control")
	var _cut: String
	return _cut
func hour() -> float:
	if not _cut_cf334d_23:
		_cut_cf334d_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:hour")
	var _cut: float
	return _cut
func day() -> int:
	if not _cut_cf334d_24:
		_cut_cf334d_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:day")
	var _cut: int
	return _cut
func unit(id: int) -> CampaignUnit:
	if not _cut_cf334d_25:
		_cut_cf334d_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:unit")
	var _cut: CampaignUnit
	return _cut
func add_unit(side: int, kind: int, at: Vector2, dug: = 0.0) -> CampaignUnit:
	if not _cut_cf334d_26:
		_cut_cf334d_26 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:add_unit")
	var _cut: CampaignUnit
	return _cut
func add_unit_def(side: int, def: int, at: Vector2, dug: = 0.0) -> CampaignUnit:
	if not _cut_cf334d_27:
		_cut_cf334d_27 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:add_unit_def")
	var _cut: CampaignUnit
	return _cut
func _deploy() -> void :
	if not _cut_cf334d_28:
		_cut_cf334d_28 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_deploy")
func _held_at(p: Vector2) -> Vector2:
	if not _cut_cf334d_29:
		_cut_cf334d_29 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_held_at")
	var _cut: Vector2
	return _cut
func opening_fobs(side: int) -> void :
	if not _cut_cf334d_30:
		_cut_cf334d_30 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:opening_fobs")
func _clamp(p: Vector2) -> Vector2:
	if not _cut_cf334d_31:
		_cut_cf334d_31 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_clamp")
	var _cut: Vector2
	return _cut
func step(dt: float) -> void :
	if not _cut_cf334d_32:
		_cut_cf334d_32 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:step")
const TUBE_KEEP: = 0.4
const HELD_ANSWER: = 600.0
static func held_keep(u: CampaignUnit) -> float:
	if not _cut_cf334d_33:
		_cut_cf334d_33 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:held_keep")
	var _cut: float
	return _cut
var peak_us: = {}
var sum_us: = {}
var loss_by: = {}
func losses_named() -> Dictionary:
	if not _cut_cf334d_34:
		_cut_cf334d_34 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:losses_named")
	var _cut: Dictionary
	return _cut
func _peak(part: StringName, since: int) -> int:
	if not _cut_cf334d_35:
		_cut_cf334d_35 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_peak")
	var _cut: int
	return _cut
var _fuel = null
var _roads = null
var _recovery = null
var _artillery = null
var legs_out: = false
func _move(dt: float) -> void :
	if not _cut_cf334d_36:
		_cut_cf334d_36 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_move")
func _arrive(u: CampaignUnit) -> void :
	if not _cut_cf334d_37:
		_cut_cf334d_37 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_arrive")
static var edge_trace: = false
static var edge_sent: = {}
const EDGE_SEEN: = 150.0
static var old_edges: = UserArgs.args.has("--oldmapedge")
const RIM_KEEP: = 200.0
func _rim_m() -> float:
	if not _cut_cf334d_38:
		_cut_cf334d_38 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_rim_m")
	var _cut: float
	return _cut
func off_rim(p: Vector2, side: = -1, deep: = false) -> Vector2:
	if not _cut_cf334d_39:
		_cut_cf334d_39 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:off_rim")
	var _cut: Vector2
	return _cut
const DEEP_SIDE: = 450.0
const RIM_HOME: = 250.0
func room_behind(p: Vector2, back: Vector2) -> float:
	if not _cut_cf334d_40:
		_cut_cf334d_40 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:room_behind")
	var _cut: float
	return _cut
func _note_edge(u: CampaignUnit, order: int, to: Vector2) -> void :
	if not _cut_cf334d_41:
		_cut_cf334d_41 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_note_edge")
func send(u: CampaignUnit, order: int, to: Vector2) -> void :
	if not _cut_cf334d_42:
		_cut_cf334d_42 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:send")
const ROAD_MIN: = 120.0
func road_way(u: CampaignUnit) -> void :
	if not _cut_cf334d_43:
		_cut_cf334d_43 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:road_way")
const NEAR_CELL: = 500.0
var _gw: = 0
var _gh: = 0
func _hash() -> void :
	if not _cut_cf334d_44:
		_cut_cf334d_44 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_hash")
func _near(p: Vector2, r: float) -> Array:
	if not _cut_cf334d_45:
		_cut_cf334d_45 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_near")
	var _cut: Array
	return _cut
var _rally: = [1.0, 1.0]
var _smoke = null
var _night = null
func _fight(dt: float) -> void :
	if not _cut_cf334d_46:
		_cut_cf334d_46 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_fight")
func _close_fights() -> void :
	if not _cut_cf334d_47:
		_cut_cf334d_47 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_close_fights")
func _free_held(d: CampaignUnit, a: CampaignUnit) -> void :
	if not _cut_cf334d_48:
		_cut_cf334d_48 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_free_held")
func _target_for(a: CampaignUnit) -> CampaignUnit:
	if not _cut_cf334d_49:
		_cut_cf334d_49 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_target_for")
	var _cut: CampaignUnit
	return _cut
func _fire(a: CampaignUnit, b: CampaignUnit, dt: float) -> void :
	if not _cut_cf334d_50:
		_cut_cf334d_50 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_fire")
func _fire_live(a: CampaignUnit, b: CampaignUnit) -> void :
	if not _cut_cf334d_51:
		_cut_cf334d_51 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_fire_live")
func mission(a: CampaignUnit, at: Vector2, n: int, on_live: bool, op: = 0, first: = false, 
		sheaf: = 0.0) -> Dictionary:
	if not _cut_cf334d_52:
		_cut_cf334d_52 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:mission")
	var _cut: Dictionary
	return _cut
func time_of_flight(a: CampaignUnit, at: Vector2) -> float:
	if not _cut_cf334d_53:
		_cut_cf334d_53 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:time_of_flight")
	var _cut: float
	return _cut
func _protection(b: CampaignUnit, indirect: bool) -> float:
	if not _cut_cf334d_54:
		_cut_cf334d_54 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_protection")
	var _cut: float
	return _cut
const TOWN_COVER: = 1.35
const RIDE_INSIDE: = 2.5
const HEIGHT_SIGHT: = 1.2
func _sight_of(u: CampaignUnit) -> float:
	if not _cut_cf334d_55:
		_cut_cf334d_55 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_sight_of")
	var _cut: float
	return _cut
func _belt(u: CampaignUnit, dt: float) -> float:
	if not _cut_cf334d_56:
		_cut_cf334d_56 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_belt")
	var _cut: float
	return _cut
func next_aim(u: CampaignUnit) -> Vector2:
	if not _cut_cf334d_57:
		_cut_cf334d_57 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:next_aim")
	var _cut: Vector2
	return _cut
func _hull_share(a: CampaignUnit, b: CampaignUnit) -> float:
	if not _cut_cf334d_58:
		_cut_cf334d_58 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_hull_share")
	var _cut: float
	return _cut
func _resolve(u: CampaignUnit, dt: float) -> void :
	if not _cut_cf334d_59:
		_cut_cf334d_59 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_resolve")
func settle_hurt(u: CampaignUnit) -> void :
	if not _cut_cf334d_60:
		_cut_cf334d_60 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:settle_hurt")
func _detect() -> void :
	if not _cut_cf334d_61:
		_cut_cf334d_61 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_detect")
const FRONT_SIGHT: = preload("res://scripts/modes/front_line_sight.gd")
var _front_sight: Array = [FRONT_SIGHT.new(0), FRONT_SIGHT.new(1)]
var battle_sight: = false
func know(side: int, e: CampaignUnit) -> void :
	if not _cut_cf334d_62:
		_cut_cf334d_62 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:know")
func _reinforce(dt: float) -> void :
	if not _cut_cf334d_63:
		_cut_cf334d_63 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_reinforce")
func nearest_fob(side: int, p: Vector2, open_only: = true) -> Dictionary:
	if not _cut_cf334d_64:
		_cut_cf334d_64 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:nearest_fob")
	var _cut: Dictionary
	return _cut
var flips: Array = []
const FLIPS_KEPT: = 3000
const INFL_RAD: = 4
const PIN_YIELD: = 6.0
const PIN_ODDS: = 4.0
static var old_pin: bool = UserArgs.args.has("--oldpin")
static var _infl_kernel: = PackedFloat32Array()
func _control() -> void :
	if not _cut_cf334d_65:
		_cut_cf334d_65 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_control")
var _held: = PackedInt32Array()
func derive(announce: = false) -> void :
	if not _cut_cf334d_66:
		_cut_cf334d_66 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:derive")
func own_at(p: Vector2) -> float:
	if not _cut_cf334d_67:
		_cut_cf334d_67 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:own_at")
	var _cut: float
	return _cut
func line_pts_of(side: int) -> PackedVector2Array:
	if not _cut_cf334d_68:
		_cut_cf334d_68 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:line_pts_of")
	var _cut: PackedVector2Array
	return _cut
func line_dir_of(side: int) -> PackedVector2Array:
	if not _cut_cf334d_69:
		_cut_cf334d_69 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:line_dir_of")
	var _cut: PackedVector2Array
	return _cut
func holder_of(k: int) -> int:
	if not _cut_cf334d_70:
		_cut_cf334d_70 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:holder_of")
	var _cut: int
	return _cut
func share_of(k: int, side: int) -> float:
	if not _cut_cf334d_71:
		_cut_cf334d_71 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:share_of")
	var _cut: float
	return _cut
func neutral_of(k: int) -> float:
	if not _cut_cf334d_72:
		_cut_cf334d_72 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:neutral_of")
	var _cut: float
	return _cut
func _trace() -> void :
	if not _cut_cf334d_73:
		_cut_cf334d_73 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_trace")
func _trace_sides() -> void :
	if not _cut_cf334d_74:
		_cut_cf334d_74 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_trace_sides")
static func _march(a: float, b: float, c: float, d: float, p0: Vector2, dir: Vector2, 
		pts: PackedVector2Array, dirs: PackedVector2Array) -> void :
	if not _cut_cf334d_75:
		_cut_cf334d_75 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_march")
func barrage(side: int, at: Vector2, r: float, dt: float, op: = 0) -> float:
	if not _cut_cf334d_76:
		_cut_cf334d_76 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:barrage")
	var _cut: float
	return _cut
func _barrage_guns(side: int, at: Vector2, r: float, dt: float, op: int) -> float:
	if not _cut_cf334d_77:
		_cut_cf334d_77 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_barrage_guns")
	var _cut: float
	return _cut
func reaches_live(at: Vector2, r: float) -> bool:
	if not _cut_cf334d_78:
		_cut_cf334d_78 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:reaches_live")
	var _cut: bool
	return _cut
func shell_area(side: int, at: Vector2, r: float, supp: float, morale: float, hurt: float, 
		why: String) -> int:
	if not _cut_cf334d_79:
		_cut_cf334d_79 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:shell_area")
	var _cut: int
	return _cut
func _noted_near(side: int, at: Vector2) -> bool:
	if not _cut_cf334d_80:
		_cut_cf334d_80 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_noted_near")
	var _cut: bool
	return _cut
func note(side: int, kind: String, n: int, at: Vector2) -> void :
	if not _cut_cf334d_81:
		_cut_cf334d_81 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:note")
func say(side: int, text: String, at: Vector2) -> void :
	if not _cut_cf334d_82:
		_cut_cf334d_82 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:say")
func _trim() -> void :
	if not _cut_cf334d_83:
		_cut_cf334d_83 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:_trim")
func add_plan(side: int, kind: int, pts: PackedVector2Array) -> Dictionary:
	if not _cut_cf334d_84:
		_cut_cf334d_84 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:add_plan")
	var _cut: Dictionary
	return _cut
func remove_plan(id: int) -> void :
	if not _cut_cf334d_85:
		_cut_cf334d_85 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:remove_plan")
func plan_of(side: int, area: int, kind: int) -> Dictionary:
	if not _cut_cf334d_86:
		_cut_cf334d_86 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:plan_of")
	var _cut: Dictionary
	return _cut
func units_in(sector: int, side: = -1) -> Array[CampaignUnit]:
	if not _cut_cf334d_87:
		_cut_cf334d_87 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:units_in")
	var _cut: Array[CampaignUnit]
	return _cut
func men_in(sector: int, side: int) -> float:
	if not _cut_cf334d_88:
		_cut_cf334d_88 = true
		print("[demo-cut] res://scripts/logistics/campaign_war.gd:men_in")
	var _cut: float
	return _cut
