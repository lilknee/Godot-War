class_name Campaign
extends Node


static var _cut_4be699_1: bool = false
static var _cut_4be699_2: bool = false
static var _cut_4be699_3: bool = false
static var _cut_4be699_4: bool = false
static var _cut_4be699_5: bool = false
static var _cut_4be699_6: bool = false
static var _cut_4be699_7: bool = false
static var _cut_4be699_8: bool = false
static var _cut_4be699_9: bool = false
static var _cut_4be699_10: bool = false
static var _cut_4be699_11: bool = false
static var _cut_4be699_12: bool = false
static var _cut_4be699_13: bool = false
static var _cut_4be699_14: bool = false
static var _cut_4be699_15: bool = false
static var _cut_4be699_16: bool = false
static var _cut_4be699_17: bool = false
static var _cut_4be699_18: bool = false
static var _cut_4be699_19: bool = false
static var _cut_4be699_20: bool = false
static var _cut_4be699_21: bool = false
static var _cut_4be699_22: bool = false
static var _cut_4be699_23: bool = false
static var _cut_4be699_24: bool = false
static var _cut_4be699_25: bool = false
static var _cut_4be699_26: bool = false
static var _cut_4be699_27: bool = false
static var _cut_4be699_28: bool = false
static var _cut_4be699_29: bool = false
static var _cut_4be699_30: bool = false
static var _cut_4be699_31: bool = false
static var _cut_4be699_32: bool = false
static var _cut_4be699_33: bool = false
static var _cut_4be699_34: bool = false
static var _cut_4be699_35: bool = false
static var _cut_4be699_36: bool = false
static var _cut_4be699_37: bool = false
static var _cut_4be699_38: bool = false
static var _cut_4be699_39: bool = false
static var _cut_4be699_40: bool = false
static var _cut_4be699_41: bool = false
static var _cut_4be699_42: bool = false
static var _cut_4be699_43: bool = false
static var _cut_4be699_44: bool = false
static var _cut_4be699_45: bool = false
static var _cut_4be699_46: bool = false
static var _cut_4be699_47: bool = false
static var _cut_4be699_48: bool = false
static var _cut_4be699_49: bool = false
static var _cut_4be699_50: bool = false
static var _cut_4be699_51: bool = false
static var _cut_4be699_52: bool = false
static var _cut_4be699_53: bool = false
static var _cut_4be699_54: bool = false
static var _cut_4be699_55: bool = false
static var _cut_4be699_56: bool = false
static var _cut_4be699_57: bool = false
static var _cut_4be699_58: bool = false
static var _cut_4be699_59: bool = false
static var _cut_4be699_60: bool = false
static var _cut_4be699_61: bool = false
static var _cut_4be699_62: bool = false
static var _cut_4be699_63: bool = false
static var _cut_4be699_64: bool = false
static var _cut_4be699_65: bool = false
static var _cut_4be699_66: bool = false
static var _cut_4be699_67: bool = false
static var _cut_4be699_68: bool = false
static var _cut_4be699_69: bool = false
static var _cut_4be699_70: bool = false
static var _cut_4be699_71: bool = false
static var _cut_4be699_72: bool = false
static var _cut_4be699_73: bool = false
static var _cut_4be699_74: bool = false
static var _cut_4be699_75: bool = false
static var _cut_4be699_76: bool = false
static var _cut_4be699_77: bool = false
static var _cut_4be699_78: bool = false
static var _cut_4be699_79: bool = false
static var _cut_4be699_80: bool = false
static var _cut_4be699_81: bool = false
static var _cut_4be699_82: bool = false
static var _cut_4be699_83: bool = false
static var _cut_4be699_84: bool = false
static var _cut_4be699_85: bool = false
static var _cut_4be699_86: bool = false
static var _cut_4be699_87: bool = false
static var _cut_4be699_88: bool = false
static var _cut_4be699_89: bool = false
static var _cut_4be699_90: bool = false
static var _cut_4be699_91: bool = false
static var _cut_4be699_92: bool = false
static var _cut_4be699_93: bool = false
static var _cut_4be699_94: bool = false
static var _cut_4be699_95: bool = false
const BORDER: = preload("res://scripts/modes/campaign_border.gd")
const MAP_DOOR: = preload("res://scripts/world/map_door.gd")
const FRONT_START: = preload("res://scripts/logistics/front_start.gd")
const FIELD_GENERAL: = preload("res://scripts/ai/field_general.gd")
const UNIT_CARD: = preload("res://scripts/ui/campaign_unit_card.gd")
const UNIT_FIGURES: = preload("res://scripts/ui/unit_figures.gd")
const DESCENT: = preload("res://scripts/ui/campaign_descent.gd")
const TRUTH: = preload("res://scripts/modes/campaign_truth.gd")
const CLOSE: = preload("res://scripts/ai/close_assault.gd")
const END: = preload("res://scripts/modes/campaign_end.gd")
const SEL_CARRY: = preload("res://scripts/modes/campaign_sel_carry.gd")
const HIS_WORD: = preload("res://scripts/modes/campaign_his_word.gd")
const ADOPT: = preload("res://scripts/modes/campaign_adopt.gd")
const ETA: = preload("res://scripts/logistics/campaign_eta.gd")
const REINF: = preload("res://scripts/logistics/campaign_reinforcements.gd")
const REINF_TAGS: = preload("res://scripts/ui/onemap_reinf_tags.gd")
var _reinf_said: = {}
const SQUAD_ICONS: = preload("res://scripts/ui/campaign_squad_icons.gd")
const MECH_SQUAD: = preload("res://scripts/ai/mech_squad.gd")
const ORDERED_SQUAD: = preload("res://scripts/modes/ordered_squad.gd")
const SQUAD_DRILL_SCRIPT: = preload("res://scripts/ai/squad_drill.gd")
const STAY_CLEAR_S: = 30.0
const MAP_IN: = 190.0
const MAP_FULL: = 280.0
const FAR_3D: = 330.0
const DIVE: = 250.0
const LINGER: = 90.0
const SPEEDS: = [0.0, 1.0, 2.0, 4.0, 8.0, 16.0]
const STEP_MAX: = 4.0
const MAX_WRECKS: = 40
const MAX_PAPER_CRATERS: = 400
const EXIT_BAND: = 12.0
const FREE_AFTER: = 3.0
const AUTOSAVE: = 300.0
const TOOLS: = [CommandLayer.Tool.TRENCH, CommandLayer.Tool.WIRE, CommandLayer.Tool.MINE, CommandLayer.Tool.IED, 
	CommandLayer.Tool.NETTING, CommandLayer.Tool.TANKPIT, CommandLayer.Tool.FOB, 
	CommandLayer.Tool.CWALL, CommandLayer.Tool.TANKTRAP, CommandLayer.Tool.HMG, 
	CommandLayer.Tool.TOWER, CommandLayer.Tool.MEDIC_TENT, CommandLayer.Tool.DUMP, 
	CommandLayer.Tool.CHARGE, CommandLayer.Tool.BUNKER, CommandLayer.Tool.BUNKER_FORT, CommandLayer.Tool.SANDBAGS, 

	CommandLayer.Tool.OUTPOST, 

	CommandLayer.Tool.DEFENCES, 


	CommandLayer.Tool.HELIPAD]
const SUPPLY_PER_STOCK: = 2000.0
const SUPPLY_REACH: = 1400.0
const FOG_OF_WAR: = false
var fog: = FOG_OF_WAR
var deploying: = false
var tried_down_ms: = 0
var _owed_craters: = PackedFloat32Array()
var _owed_sector: = -1
var game = null
var cfg: MatchConfig = null
var front: = CampaignFront.new()
var war: = CampaignWar.new()
var map: CampaignMap = null
var descent = null
var built: = -1
var live: = -1
var speed_i: = 1
var player_side: = 0
var snap: = {}
var _next: = -1
var _dive_at: = Vector2.INF
var _task: = -1
var _owed: = 0.0
var _linger: = -1.0
var _waiting: = false
var _folding: = false
var _generals: Array = []
var _next_general: = 0
var _squad_index: = 0
var _scar_t: = 0.0
var _to_free: Array = []
var _saved_at: = 0
var last_build_ms: = 0.0
var _offered: = 0.0
var _panels_on: = true
var _ui_was: = true
var _held: = false
var _built_frame: = -1000
var _belts: Array = []
const CONTACT_MARGIN: = 180.0
const DOOR_MARGIN: = 120.0
const DOOR_NEAR: = 20.0
var _shell_t: = 0.0
var _stake_t: = 0.0
const HIDDEN_PUBLISH: = 2.0
var _publish_t: = 0.0
var _map_was_shown: = false
var _sel_carry = SEL_CARRY.new()
var _map_had_click: = false
var publish_n: = 0
var _live_sys_ms: = 0
const LIVE_SHELL_T: = 2.2
var _layout_jobs: = {}
var _layout_out: = {}
var _layout_mutex: = Mutex.new()
const LAYOUTS_AT_ONCE: = 1
static var _old_layouts: = UserArgs.args.has("--oldlayouts")
var _men_of: = {}
var onemap: OneMap = null
var _squad_of: = {}
var _live: = CampaignLive.new()
var slow_on_news: = UserArgs.args.has("--oldspeedhold")
var news: = CampaignNews.new()
var conductor: = CampaignConductor.new()
var _won_seen: = false
var _collapse: FrontCollapse = null
var _down: = false
var _down_won: = false
var fobs_lost_live: = {}
var arrivals: CampaignArrivals = null
var squad_icons = null
var note: CampaignNote = null
var _arrivals_t: = 0.0
var _hulls_of: = {}
var _as_left: = {}
var _live_pos: = {}
var _ground: = {}
var fires: = CampaignFires.new()
var truth = TRUTH.new()
var close_assault = CLOSE.new()
func begin(g, c: MatchConfig) -> void :
	if not _cut_4be699_1:
		_cut_4be699_1 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:begin")
func _open_war() -> void :
	if not _cut_4be699_2:
		_cut_4be699_2 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_open_war")
func begin_war() -> void :
	if not _cut_4be699_3:
		_cut_4be699_3 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:begin_war")
func _dig_first(hours: float) -> void :
	if not _cut_4be699_4:
		_cut_4be699_4 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_dig_first")
func _busiest() -> Array:
	if not _cut_4be699_5:
		_cut_4be699_5 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_busiest")
	var _cut: Array
	return _cut
func _continue_asked() -> bool:
	if not _cut_4be699_6:
		_cut_4be699_6 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_continue_asked")
	var _cut: bool
	return _cut
func save() -> void :
	if not _cut_4be699_7:
		_cut_4be699_7 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:save")
func _note_live() -> void :
	if not _cut_4be699_8:
		_cut_4be699_8 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_note_live")
func _note_taken() -> void :
	if not _cut_4be699_9:
		_cut_4be699_9 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_note_taken")
func _note_losses() -> void :
	if not _cut_4be699_10:
		_cut_4be699_10 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_note_losses")
func _notification(what: int) -> void :
	if not _cut_4be699_11:
		_cut_4be699_11 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_notification")
func _first_sector() -> int:
	if not _cut_4be699_12:
		_cut_4be699_12 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_first_sector")
	var _cut: int
	return _cut
func prepare(c: MatchConfig) -> void :
	if not _cut_4be699_13:
		_cut_4be699_13 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:prepare")
func on_round_spawned() -> void :
	if not _cut_4be699_14:
		_cut_4be699_14 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:on_round_spawned")
func _land_dive() -> void :
	if not _cut_4be699_15:
		_cut_4be699_15 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_land_dive")
func zoom_max() -> float:
	if not _cut_4be699_16:
		_cut_4be699_16 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:zoom_max")
	var _cut: float
	return _cut
func clamp_pivot(pivot: Node3D) -> void :
	if not _cut_4be699_17:
		_cut_4be699_17 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:clamp_pivot")
func _no_battle_under() -> bool:
	if not _cut_4be699_18:
		_cut_4be699_18 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_no_battle_under")
	var _cut: bool
	return _cut
func camera_front() -> Vector2:
	if not _cut_4be699_19:
		_cut_4be699_19 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:camera_front")
	var _cut: Vector2
	return _cut
func _process(delta: float) -> void :
	if not _cut_4be699_20:
		_cut_4be699_20 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_process")
func _back_out(going: bool) -> void :
	if not _cut_4be699_21:
		_cut_4be699_21 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_back_out")
static var one_ui_on: bool = not UserArgs.args.has("--oldmapui")
static func one_ui() -> bool:
	if not _cut_4be699_22:
		_cut_4be699_22 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:one_ui")
	var _cut: bool
	return _cut
static var _opening: = false
func _battle_panels(on: bool) -> void :
	if not _cut_4be699_23:
		_cut_4be699_23 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_battle_panels")
func lay_works() -> void :
	if not _cut_4be699_24:
		_cut_4be699_24 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:lay_works")
func dive_at(at: Vector2) -> void :
	if not _cut_4be699_25:
		_cut_4be699_25 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:dive_at")
func _build(s: int) -> void :
	if not _cut_4be699_26:
		_cut_4be699_26 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_build")
func set_speed(i: int) -> void :
	if not _cut_4be699_27:
		_cut_4be699_27 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:set_speed")
func speed_cap() -> float:
	if not _cut_4be699_28:
		_cut_4be699_28 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:speed_cap")
	var _cut: float
	return _cut
func war_speed() -> float:
	if not _cut_4be699_29:
		_cut_4be699_29 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:war_speed")
	var _cut: float
	return _cut
func _run_war(delta: float) -> void :
	if not _cut_4be699_30:
		_cut_4be699_30 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_run_war")
func _ask_layouts() -> void :
	if not _cut_4be699_31:
		_cut_4be699_31 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_ask_layouts")
func _layout_job(id: int, sector_seed: int, centre: Vector2, k: int, side: int) -> void :
	if not _cut_4be699_32:
		_cut_4be699_32 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_layout_job")
var card_ids: Array = []
func hold_cards(ids: Array) -> void :
	if not _cut_4be699_33:
		_cut_4be699_33 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:hold_cards")
func _sync() -> void :
	if not _cut_4be699_34:
		_cut_4be699_34 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_sync")
func snap_for(side: int) -> Dictionary:
	if not _cut_4be699_35:
		_cut_4be699_35 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:snap_for")
	var _cut: Dictionary
	return _cut
func _purses_to_battle() -> void :
	if not _cut_4be699_36:
		_cut_4be699_36 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_purses_to_battle")
func apply_wire_snap(d: Dictionary) -> void :
	if not _cut_4be699_37:
		_cut_4be699_37 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:apply_wire_snap")
static var old_wire_said: = UserArgs.args.has("--oldwiresaid")
const WIRE_SAID_S: = 14.0
var _wire_lines: Array = []
var wire_said_n: = 0
func wire_said(text: String) -> void :
	if not _cut_4be699_38:
		_cut_4be699_38 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:wire_said")
func _keep_wire_said() -> void :
	if not _cut_4be699_39:
		_cut_4be699_39 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_keep_wire_said")
func _publish() -> void :
	if not _cut_4be699_40:
		_cut_4be699_40 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_publish")
func barrage_aim(_side: int, op_key, at: Vector2) -> Vector2:
	if not _cut_4be699_41:
		_cut_4be699_41 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:barrage_aim")
	var _cut: Vector2
	return _cut
func _live_barrage(delta: float) -> void :
	if not _cut_4be699_42:
		_cut_4be699_42 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_live_barrage")
func _ops_for_map() -> Array:
	if not _cut_4be699_43:
		_cut_4be699_43 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_ops_for_map")
	var _cut: Array
	return _cut
func shown_pos(u: Dictionary) -> Vector2:
	if not _cut_4be699_44:
		_cut_4be699_44 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:shown_pos")
	var _cut: Vector2
	return _cut
func submit(kind: String, args: Dictionary) -> String:
	if not _cut_4be699_45:
		_cut_4be699_45 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:submit")
	var _cut: String
	return _cut
var reserve_armed: = false
var reserve_pick: Array = []
func deploy_reserve(at: Vector3) -> String:
	if not _cut_4be699_46:
		_cut_4be699_46 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:deploy_reserve")
	var _cut: String
	return _cut
func deploy_reserve_at(at2: Vector2) -> String:
	if not _cut_4be699_47:
		_cut_4be699_47 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:deploy_reserve_at")
	var _cut: String
	return _cut
func submit_from(side: int, force: int, kind: String, args: Dictionary) -> String:
	if not _cut_4be699_48:
		_cut_4be699_48 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:submit_from")
	var _cut: String
	return _cut
static func _v2(v) -> Vector2:
	if not _cut_4be699_49:
		_cut_4be699_49 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_v2")
	var _cut: Vector2
	return _cut
var player_force: int
func _submit_as(side: int, force: int, kind: String, args: Dictionary) -> String:
	if not _cut_4be699_50:
		_cut_4be699_50 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_submit_as")
	var _cut: String
	return _cut
func set_supreme(on: bool) -> String:
	if not _cut_4be699_51:
		_cut_4be699_51 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:set_supreme")
	var _cut: String
	return _cut
func set_full_control(on: bool) -> String:
	if not _cut_4be699_52:
		_cut_4be699_52 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:set_full_control")
	var _cut: String
	return _cut
func set_fire_at_will(on: bool) -> String:
	if not _cut_4be699_53:
		_cut_4be699_53 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:set_fire_at_will")
	var _cut: String
	return _cut
func full_control() -> bool:
	if not _cut_4be699_54:
		_cut_4be699_54 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:full_control")
	var _cut: bool
	return _cut
func set_rally(fob_id: int, on: bool) -> String:
	if not _cut_4be699_55:
		_cut_4be699_55 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:set_rally")
	var _cut: String
	return _cut
func set_rally_at(at: Vector2, on: bool) -> String:
	if not _cut_4be699_56:
		_cut_4be699_56 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:set_rally_at")
	var _cut: String
	return _cut
func add_plan(kind: int, pts: PackedVector2Array) -> void :
	if not _cut_4be699_57:
		_cut_4be699_57 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:add_plan")
func remove_plan(id: int) -> void :
	if not _cut_4be699_58:
		_cut_4be699_58 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:remove_plan")
func add_defence(pts: PackedVector2Array, face: Vector2) -> String:
	if not _cut_4be699_59:
		_cut_4be699_59 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:add_defence")
	var _cut: String
	return _cut
func place_fob(at: Vector2) -> String:
	if not _cut_4be699_60:
		_cut_4be699_60 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:place_fob")
	var _cut: String
	return _cut
func war_ahead() -> float:
	if not _cut_4be699_61:
		_cut_4be699_61 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:war_ahead")
	var _cut: float
	return _cut
func order(id: int, at: Vector2, attack: bool, road: = false) -> void :
	if not _cut_4be699_62:
		_cut_4be699_62 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:order")
static var map_orders_whole: bool = not UserArgs.args.has("--oldmaporders")
var chase: = CampaignChase.new()
var _chasing: = false
static var wire_map_orders: = 0
static var wire_map_taken: = 0
func order_all(ids: Array, at: Vector2, attack: bool, road: = false, append: = false) -> String:
	if not _cut_4be699_63:
		_cut_4be699_63 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:order_all")
	var _cut: String
	return _cut
func chase_units(ids: Array, target: int) -> String:
	if not _cut_4be699_64:
		_cut_4be699_64 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:chase_units")
	var _cut: String
	return _cut
func _predict(ids: Array, at: Vector2, attack: bool) -> void :
	if not _cut_4be699_65:
		_cut_4be699_65 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_predict")
func _sub_as(side: int, force: int, kind: String, args: Dictionary) -> String:
	if not _cut_4be699_66:
		_cut_4be699_66 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_sub_as")
	var _cut: String
	return _cut
func _order_all_as(side: int, force: int, ids: Array, at: Vector2, attack: bool, road: = false, append: = false) -> String:
	if not _cut_4be699_67:
		_cut_4be699_67 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_order_all_as")
	var _cut: String
	return _cut
func wake(s: int) -> void :
	if not _cut_4be699_68:
		_cut_4be699_68 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:wake")
func _near_sector(s: int, p: Vector2, margin: float) -> bool:
	if not _cut_4be699_69:
		_cut_4be699_69 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_near_sector")
	var _cut: bool
	return _cut
func wake_margin() -> float:
	if not _cut_4be699_70:
		_cut_4be699_70 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:wake_margin")
	var _cut: float
	return _cut
func _units_near(s: int, margin: float) -> Array[CampaignUnit]:
	if not _cut_4be699_71:
		_cut_4be699_71 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_units_near")
	var _cut: Array[CampaignUnit]
	return _cut
func _spawn_unit(u: CampaignUnit, s: int, gentle: = false) -> Array:
	if not _cut_4be699_72:
		_cut_4be699_72 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_spawn_unit")
	var _cut: Array
	return _cut
func commanded(v) -> bool:
	if not _cut_4be699_73:
		_cut_4be699_73 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:commanded")
	var _cut: bool
	return _cut
func _general(side: int):
	if not _cut_4be699_74:
		_cut_4be699_74 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_general")
func _doors() -> void :
	if not _cut_4be699_75:
		_cut_4be699_75 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_doors")
func _exits() -> void :
	if not _cut_4be699_76:
		_cut_4be699_76 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_exits")
func _free_walked_off() -> void :
	if not _cut_4be699_77:
		_cut_4be699_77 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_free_walked_off")
func _walk_off(u: CampaignUnit, at: Vector2) -> void :
	if not _cut_4be699_78:
		_cut_4be699_78 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_walk_off")
func _live_strength(u: CampaignUnit) -> float:
	if not _cut_4be699_79:
		_cut_4be699_79 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_live_strength")
	var _cut: float
	return _cut
func _storm_point(s: int, side: int) -> Vector3:
	if not _cut_4be699_80:
		_cut_4be699_80 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_storm_point")
	var _cut: Vector3
	return _cut
func _wait_at_edge(u: CampaignUnit, s: int) -> void :
	if not _cut_4be699_81:
		_cut_4be699_81 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_wait_at_edge")
static var counter_main_body: bool = not UserArgs.args.has("--oldcountermiddle")
var _apart: = {}
var _track_pts: Array[Vector3] = []
static var counters_on_body: = 0
func _track_live() -> void :
	if not _cut_4be699_82:
		_cut_4be699_82 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_track_live")
func fold() -> void :
	if not _cut_4be699_83:
		_cut_4be699_83 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:fold")
func _supplying_fob(s: int) -> Dictionary:
	if not _cut_4be699_84:
		_cut_4be699_84 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_supplying_fob")
	var _cut: Dictionary
	return _cut
func _offer_supply(s: int) -> void :
	if not _cut_4be699_85:
		_cut_4be699_85 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_offer_supply")
func _take_back_supply(s: int) -> void :
	if not _cut_4be699_86:
		_cut_4be699_86 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_take_back_supply")
func _record_scars(s: int) -> void :
	if not _cut_4be699_87:
		_cut_4be699_87 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_record_scars")
func _keep_works(s: int) -> void :
	if not _cut_4be699_88:
		_cut_4be699_88 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_keep_works")
func _raise_works(s: int) -> void :
	if not _cut_4be699_89:
		_cut_4be699_89 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_raise_works")
func scars_now(s: int) -> Dictionary:
	if not _cut_4be699_90:
		_cut_4be699_90 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:scars_now")
	var _cut: Dictionary
	return _cut
func _scars_on_map(s: int) -> Dictionary:
	if not _cut_4be699_91:
		_cut_4be699_91 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_scars_on_map")
	var _cut: Dictionary
	return _cut
func _apply_scars(s: int, craters: bool) -> void :
	if not _cut_4be699_92:
		_cut_4be699_92 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_apply_scars")
func _paper_scars() -> void :
	if not _cut_4be699_93:
		_cut_4be699_93 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:_paper_scars")
func idle_step(budget_us: int) -> bool:
	if not _cut_4be699_94:
		_cut_4be699_94 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:idle_step")
	var _cut: bool
	return _cut
func finish() -> void :
	if not _cut_4be699_95:
		_cut_4be699_95 = true
		print("[demo-cut] res://scripts/modes/campaign.gd:finish")
