class_name Survival
extends Node


static var _cut_0f1276_1: bool = false
static var _cut_0f1276_2: bool = false
static var _cut_0f1276_3: bool = false
static var _cut_0f1276_4: bool = false
static var _cut_0f1276_5: bool = false
static var _cut_0f1276_6: bool = false
static var _cut_0f1276_7: bool = false
static var _cut_0f1276_8: bool = false
static var _cut_0f1276_9: bool = false
static var _cut_0f1276_10: bool = false
static var _cut_0f1276_11: bool = false
static var _cut_0f1276_12: bool = false
static var _cut_0f1276_13: bool = false
static var _cut_0f1276_14: bool = false
static var _cut_0f1276_15: bool = false
static var _cut_0f1276_16: bool = false
static var _cut_0f1276_17: bool = false
static var _cut_0f1276_18: bool = false
static var _cut_0f1276_19: bool = false
static var _cut_0f1276_20: bool = false
static var _cut_0f1276_21: bool = false
static var _cut_0f1276_22: bool = false
static var _cut_0f1276_23: bool = false
static var _cut_0f1276_24: bool = false
static var _cut_0f1276_25: bool = false
static var _cut_0f1276_26: bool = false
static var _cut_0f1276_27: bool = false
static var _cut_0f1276_28: bool = false
static var _cut_0f1276_29: bool = false
static var _cut_0f1276_30: bool = false
static var _cut_0f1276_31: bool = false
static var _cut_0f1276_32: bool = false
static var _cut_0f1276_33: bool = false
static var _cut_0f1276_34: bool = false
static var _cut_0f1276_35: bool = false
static var _cut_0f1276_36: bool = false
static var _cut_0f1276_37: bool = false
static var _cut_0f1276_38: bool = false
static var _cut_0f1276_39: bool = false
static var _cut_0f1276_40: bool = false
static var _cut_0f1276_41: bool = false
static var _cut_0f1276_42: bool = false
static var _cut_0f1276_43: bool = false
static var _cut_0f1276_44: bool = false
static var _cut_0f1276_45: bool = false
static var _cut_0f1276_46: bool = false
static var _cut_0f1276_47: bool = false
static var _cut_0f1276_48: bool = false
static var _cut_0f1276_49: bool = false
static var _cut_0f1276_50: bool = false
static var _cut_0f1276_51: bool = false
static var _cut_0f1276_52: bool = false
static var _cut_0f1276_53: bool = false
static var _cut_0f1276_54: bool = false
static var _cut_0f1276_55: bool = false
static var _cut_0f1276_56: bool = false
signal wave_started(n: int)
signal wave_held(n: int)
enum Phase{BUILD, WAVE, OVER}
const PHASE_NAME: = ["BUILD", "WAVE", "OVER"]
const TICK: = 0.25
const FIRST_BUILD: = 180.0
const BREAK: = 75.0
const HOLD_R: = 22.0
const BREACH_TIME: = 20.0
const BREACH_DRAIN: = 0.7
const HULL_HOLD: = 90.0
const STRAGGLE_T: = 45.0
const STRAGGLE_SHARE: = 0.08
const EDGE_IN: = 16.0
const TURN_MIN: = 1.3
const SECOND_FRONT: = 2.2
const DEBUS_OUT: = 25.0
const DEBUS_NEAR: = 14.0
const LANE: = 14.0
const DEBUS_STALL: = 16.0
const DEBUS_PROGRESS: = 4.0
const DEBUS_TIMEOUT: = 110.0
const SEEN_FRESH: = 4.0
const SEEN_NEAR: = 40.0
const LAND_T: = 14.0
const SWEEP_T: = 2.0
const AMMO_EVERY: = 5.0
const BARRAGE_SHEAF: = 18.0
const GRAD_SHORT: = 25.0
const GRAD_DRIVE: = 75.0
const BOTTOMLESS: = 1000000000.0
const TOOLS: = [CommandLayer.Tool.TRENCH, CommandLayer.Tool.WIRE, CommandLayer.Tool.MINE, CommandLayer.Tool.IED, 
	CommandLayer.Tool.NETTING, CommandLayer.Tool.TANKPIT, CommandLayer.Tool.FOB, 
	CommandLayer.Tool.CWALL, CommandLayer.Tool.TANKTRAP, CommandLayer.Tool.HMG, 
	CommandLayer.Tool.TOWER, CommandLayer.Tool.MEDIC_TENT, CommandLayer.Tool.SHAFT, 
	CommandLayer.Tool.TUNNEL, CommandLayer.Tool.DUMP, CommandLayer.Tool.CHARGE, 
	CommandLayer.Tool.AID_POST, CommandLayer.Tool.BUNKER, CommandLayer.Tool.BUNKER_FORT, CommandLayer.Tool.SANDBAGS, 

	CommandLayer.Tool.OUTPOST, 

	CommandLayer.Tool.DEFENCES]
const RECORD_PATH: = "user://survival.cfg"
const FIELD_GENERAL: = preload("res://scripts/ai/field_general.gd")
static var _build_s: = -1.0
static var _break_s: = -1.0
static var _first_wave: = 1
var game: Node = null
var phase: int = Phase.BUILD
var wave: = 0
var timer: = FIRST_BUILD
var timer_total: = FIRST_BUILD
var town: = Vector3.ZERO
var town_r: = 90.0
var hq: Fob = null
var breach: = 0.0
var best: = 0
var held: = 0
var heading: = ""
var entries: Array = []
var fielded: = 0
var fell_why: = ""
var _to_tent: Array = []
var _t: = 0.0
var _ammo_t: = 0.0
var _sweep_t: = 0.0
var _wave_t: = 0.0
var _hull_hold: = 0.0
var _straggle: = 0.0
var _peak: = 0
var _plan: = {}
var _grad_jobs: = {}
var _bearing: = INF
var _serial: = 0
var _squads_owed: = false
var _men: Array = []
var _front_of: = {}
var _hulls: Array = []
var _pads: Array = []
var _generals: Array = []
var _next_general: = 0
var _carrying: Array = []
var _landing: Array = []
var _ring: MeshInstance3D = null
var hud: SurvivalHud = null
var _to_free: Array = []
const FREE_AFTER: = 3.0
static func _flags() -> void :
	if not _cut_0f1276_1:
		_cut_0f1276_1 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_flags")
func setup(g: Node) -> void :
	if not _cut_0f1276_2:
		_cut_0f1276_2 = true
		print("[demo-cut] res://scripts/modes/survival.gd:setup")
func _find_town() -> void :
	if not _cut_0f1276_3:
		_cut_0f1276_3 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_find_town")
func on_round_spawned() -> void :
	if not _cut_0f1276_4:
		_cut_0f1276_4 = true
		print("[demo-cut] res://scripts/modes/survival.gd:on_round_spawned")
func _raise_hq() -> void :
	if not _cut_0f1276_5:
		_cut_0f1276_5 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_raise_hq")
func _finish(site: Node) -> void :
	if not _cut_0f1276_6:
		_cut_0f1276_6 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_finish")
func _physics_process(delta: float) -> void :
	if not _cut_0f1276_7:
		_cut_0f1276_7 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_physics_process")
func send_now() -> void :
	if not _cut_0f1276_8:
		_cut_0f1276_8 = true
		print("[demo-cut] res://scripts/modes/survival.gd:send_now")
func request_send() -> void :
	if not _cut_0f1276_9:
		_cut_0f1276_9 = true
		print("[demo-cut] res://scripts/modes/survival.gd:request_send")
var note_text: = ""
var note_left: = 0.0
func note(text: String) -> void :
	if not _cut_0f1276_10:
		_cut_0f1276_10 = true
		print("[demo-cut] res://scripts/modes/survival.gd:note")
func _keep_supplied(step: float) -> void :
	if not _cut_0f1276_11:
		_cut_0f1276_11 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_keep_supplied")
func _start_wave() -> void :
	if not _cut_0f1276_12:
		_cut_0f1276_12 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_start_wave")
func _fit(p: Dictionary, f: int) -> Dictionary:
	if not _cut_0f1276_13:
		_cut_0f1276_13 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_fit")
	var _cut: Dictionary
	return _cut
func _share(p: Dictionary, i: int, fronts: int) -> Dictionary:
	if not _cut_0f1276_14:
		_cut_0f1276_14 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_share")
	var _cut: Dictionary
	return _cut
func _bearings(n: int) -> Array:
	if not _cut_0f1276_15:
		_cut_0f1276_15 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_bearings")
	var _cut: Array
	return _cut
func _entry(b: float) -> Vector3:
	if not _cut_0f1276_16:
		_cut_0f1276_16 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_entry")
	var _cut: Vector3
	return _cut
static func _compass(d: Vector3) -> String:
	if not _cut_0f1276_17:
		_cut_0f1276_17 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_compass")
	var _cut: String
	return _cut
func _spawn_front(i: int, p: Dictionary, at: Vector3, f: int) -> void :
	if not _cut_0f1276_18:
		_cut_0f1276_18 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_spawn_front")
func _hull(kind: int, at: Vector3, inward: Vector3, placed: Array[Vector3]) -> Vehicle:
	if not _cut_0f1276_19:
		_cut_0f1276_19 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_hull")
	var _cut: Vehicle
	return _cut
func _note(s: Soldier, front: int) -> void :
	if not _cut_0f1276_20:
		_cut_0f1276_20 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_note")
func _next_squad() -> int:
	if not _cut_0f1276_21:
		_cut_0f1276_21 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_next_squad")
	var _cut: int
	return _cut
func _tick_rides(step: float) -> void :
	if not _cut_0f1276_22:
		_cut_0f1276_22 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_tick_rides")
func _engaged(v: Vehicle, r: Dictionary, d: float) -> bool:
	if not _cut_0f1276_23:
		_cut_0f1276_23 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_engaged")
	var _cut: bool
	return _cut
func _tick_landing(step: float) -> void :
	if not _cut_0f1276_24:
		_cut_0f1276_24 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_tick_landing")
func _sweep() -> void :
	if not _cut_0f1276_25:
		_cut_0f1276_25 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_sweep")
func _general(i: int):
	if not _cut_0f1276_26:
		_cut_0f1276_26 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_general")
func _tick_barrage() -> void :
	if not _cut_0f1276_27:
		_cut_0f1276_27 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_tick_barrage")
func _works_target(v: Vehicle) -> Vector3:
	if not _cut_0f1276_28:
		_cut_0f1276_28 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_works_target")
	var _cut: Vector3
	return _cut
func _tick_breach(step: float) -> void :
	if not _cut_0f1276_29:
		_cut_0f1276_29 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_tick_breach")
func breach_fraction() -> float:
	if not _cut_0f1276_30:
		_cut_0f1276_30 = true
		print("[demo-cut] res://scripts/modes/survival.gd:breach_fraction")
	var _cut: float
	return _cut
func _tick_lost() -> void :
	if not _cut_0f1276_31:
		_cut_0f1276_31 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_tick_lost")
func _fall(why: String) -> void :
	if not _cut_0f1276_32:
		_cut_0f1276_32 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_fall")
func _tick_wave_end(step: float) -> void :
	if not _cut_0f1276_33:
		_cut_0f1276_33 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_tick_wave_end")
func _held() -> void :
	if not _cut_0f1276_34:
		_cut_0f1276_34 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_held")
func _clear_wave() -> void :
	if not _cut_0f1276_35:
		_cut_0f1276_35 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_clear_wave")
func _remove_man(s: Soldier) -> void :
	if not _cut_0f1276_36:
		_cut_0f1276_36 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_remove_man")
func _free_vanished() -> void :
	if not _cut_0f1276_37:
		_cut_0f1276_37 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_free_vanished")
func _free_spent_squads() -> void :
	if not _cut_0f1276_38:
		_cut_0f1276_38 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_free_spent_squads")
func home_of(team: int) -> Vector3:
	if not _cut_0f1276_39:
		_cut_0f1276_39 = true
		print("[demo-cut] res://scripts/modes/survival.gd:home_of")
	var _cut: Vector3
	return _cut
func commanded(v) -> bool:
	if not _cut_0f1276_40:
		_cut_0f1276_40 = true
		print("[demo-cut] res://scripts/modes/survival.gd:commanded")
	var _cut: bool
	return _cut
func idle_step(budget_us: int) -> bool:
	if not _cut_0f1276_41:
		_cut_0f1276_41 = true
		print("[demo-cut] res://scripts/modes/survival.gd:idle_step")
	var _cut: bool
	return _cut
func wave_left() -> int:
	if not _cut_0f1276_42:
		_cut_0f1276_42 = true
		print("[demo-cut] res://scripts/modes/survival.gd:wave_left")
	var _cut: int
	return _cut
func _armour_left() -> int:
	if not _cut_0f1276_43:
		_cut_0f1276_43 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_armour_left")
	var _cut: int
	return _cut
func ours_left() -> int:
	if not _cut_0f1276_44:
		_cut_0f1276_44 = true
		print("[demo-cut] res://scripts/modes/survival.gd:ours_left")
	var _cut: int
	return _cut
func make_medic(brains: Array, tent: Facility) -> int:
	if not _cut_0f1276_45:
		_cut_0f1276_45 = true
		print("[demo-cut] res://scripts/modes/survival.gd:make_medic")
	var _cut: int
	return _cut
func _tick_medics(step: float) -> void :
	if not _cut_0f1276_46:
		_cut_0f1276_46 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_tick_medics")
func medics_owed() -> int:
	if not _cut_0f1276_47:
		_cut_0f1276_47 = true
		print("[demo-cut] res://scripts/modes/survival.gd:medics_owed")
	var _cut: int
	return _cut
func _build_ring() -> void :
	if not _cut_0f1276_48:
		_cut_0f1276_48 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_build_ring")
func _tint_ring() -> void :
	if not _cut_0f1276_49:
		_cut_0f1276_49 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_tint_ring")
func _record_key() -> String:
	if not _cut_0f1276_50:
		_cut_0f1276_50 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_record_key")
	var _cut: String
	return _cut
func _load_record() -> void :
	if not _cut_0f1276_51:
		_cut_0f1276_51 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_load_record")
func _save_record() -> void :
	if not _cut_0f1276_52:
		_cut_0f1276_52 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_save_record")
func net_pack() -> Array:
	if not _cut_0f1276_53:
		_cut_0f1276_53 = true
		print("[demo-cut] res://scripts/modes/survival.gd:net_pack")
	var _cut: Array
	return _cut
func net_state(a: Array) -> void :
	if not _cut_0f1276_54:
		_cut_0f1276_54 = true
		print("[demo-cut] res://scripts/modes/survival.gd:net_state")
var _net_left: = 0
func wave_count() -> int:
	if not _cut_0f1276_55:
		_cut_0f1276_55 = true
		print("[demo-cut] res://scripts/modes/survival.gd:wave_count")
	var _cut: int
	return _cut
static func _flat_dist(a: Vector3, b: Vector3) -> float:
	if not _cut_0f1276_56:
		_cut_0f1276_56 = true
		print("[demo-cut] res://scripts/modes/survival.gd:_flat_dist")
	var _cut: float
	return _cut
