class_name CqbLab
extends Node


static var _cut_7f57fa_1: bool = false
static var _cut_7f57fa_2: bool = false
static var _cut_7f57fa_3: bool = false
static var _cut_7f57fa_4: bool = false
static var _cut_7f57fa_5: bool = false
static var _cut_7f57fa_6: bool = false
static var _cut_7f57fa_7: bool = false
static var _cut_7f57fa_8: bool = false
static var _cut_7f57fa_9: bool = false
static var _cut_7f57fa_10: bool = false
static var _cut_7f57fa_11: bool = false
static var _cut_7f57fa_12: bool = false
static var _cut_7f57fa_13: bool = false
static var _cut_7f57fa_14: bool = false
static var _cut_7f57fa_15: bool = false
static var _cut_7f57fa_16: bool = false
static var _cut_7f57fa_17: bool = false
static var _cut_7f57fa_18: bool = false
static var _cut_7f57fa_19: bool = false
static var _cut_7f57fa_20: bool = false
static var _cut_7f57fa_21: bool = false
static var _cut_7f57fa_22: bool = false
static var _cut_7f57fa_23: bool = false
static var _cut_7f57fa_24: bool = false
static var _cut_7f57fa_25: bool = false
static var _cut_7f57fa_26: bool = false
static var _cut_7f57fa_27: bool = false
static var _cut_7f57fa_28: bool = false
static var _cut_7f57fa_29: bool = false
static var _cut_7f57fa_30: bool = false
static var _cut_7f57fa_31: bool = false
static var _cut_7f57fa_32: bool = false
static var _cut_7f57fa_33: bool = false
static var _cut_7f57fa_34: bool = false
static var _cut_7f57fa_35: bool = false
static var _cut_7f57fa_36: bool = false
static var _cut_7f57fa_37: bool = false
static var _cut_7f57fa_38: bool = false
static var _cut_7f57fa_39: bool = false
static var _cut_7f57fa_40: bool = false
static var _cut_7f57fa_41: bool = false
static var _cut_7f57fa_42: bool = false
static var _cut_7f57fa_43: bool = false
static var _cut_7f57fa_44: bool = false
static var _cut_7f57fa_45: bool = false
static var _cut_7f57fa_46: bool = false
static var _cut_7f57fa_47: bool = false
static var _cut_7f57fa_48: bool = false
static var _cut_7f57fa_49: bool = false
static var _cut_7f57fa_50: bool = false
static var _cut_7f57fa_51: bool = false
static var _cut_7f57fa_52: bool = false
static var _cut_7f57fa_53: bool = false
static var _cut_7f57fa_54: bool = false
static var _cut_7f57fa_55: bool = false
static var _cut_7f57fa_56: bool = false
static var _cut_7f57fa_57: bool = false
static var _cut_7f57fa_58: bool = false
static var _cut_7f57fa_59: bool = false
static var _cut_7f57fa_60: bool = false
static var _cut_7f57fa_61: bool = false
static var _cut_7f57fa_62: bool = false
static var _cut_7f57fa_63: bool = false
static var _cut_7f57fa_64: bool = false
static var _cut_7f57fa_65: bool = false
static var _cut_7f57fa_66: bool = false
static var _cut_7f57fa_67: bool = false
static var _cut_7f57fa_68: bool = false
static var _cut_7f57fa_69: bool = false
static var _cut_7f57fa_70: bool = false
static var _cut_7f57fa_71: bool = false
static var _cut_7f57fa_72: bool = false
static var _cut_7f57fa_73: bool = false
const DIALS: = preload("res://scripts/ai/cqb_dials.gd")
const PANEL: = preload("res://scripts/ui/cqb_lab_panel.gd")
const SIM: = preload("res://scripts/modes/sim_lab.gd")
const LEARN: = "res://scripts/modes/cqb_lab_learn.gd"
const VARY: = preload("res://scripts/modes/cqb_lab_vary.gd")
const GLITCH: = preload("res://scripts/modes/cqb_lab_glitch.gd")
const SCENES: = [
	["A", "SMALL HOUSE", "towns", "house", -1], 
	["B", "VILLAGE HOUSE", "realeast", "vhouse", 0], 
	["C", "TOWN HOUSE", "towns", "house", 1], 
	["D", "CITY BLOCK", "city", "block", 0], 
	["E", "THE PARLIAMENT", "capital", "parliament", 0], 
	["F", "DESERT HOUSE", "villages", "house", 0], 
	["G", "SOVIET BLOCK", "soviet", "block", 0], 
	["H", "AUTUMN VILLAGE HOUSE", "realautumn", "vhouse", 0], 
]
const ALLOWED: = "BHFDG"
const DEFAULT_SCENES: = "BHFDG"
const ATT_N: = 4
const DEF_N: = 2
const RUN_CAP: = 150.0
const DEAD_S: = 45.0
const OWN_HURT_HP: = 20.0
const SAMPLE: = 0.25
const END_PAUSE: = 2.5
const END_WATCHED: = 5.0
const OUT_M: = 12.0
const FRAME_D: = 0.55
const DWELL_S: = 0.8
const REACT_R: = 16.0
const LOAD_CAP: = 150.0
static var live: CqbLab = null
enum St{LOADING, STAGING, SETTLE, RUNNING, ENDING}
var game: Game = null
var panel = null
var state: = St.LOADING
var paused: = false
var scenes: = DEFAULT_SCENES
var scene_i: = -1
var letter: = ""
var ground: = ""
var used: = {}
var rounds: = {}
var version: = 0
var version_sig: = ""
var code_stamp: = ""
var switches: = {}
var pending: = {}
var rules: = {"narrow": false, "wait": false, "doorpost": false}
var learn_on: = false
var learn = null
var explore: = false
enum Cam{FOLLOW, HOLD, OFF}
var cam_mode: int = Cam.FOLLOW
var _cam_jump: = false
var _user_cam: = false
var tilt: = -1.0
var _tilt_was: = -1.0
var zoom: = 18.0
var runs_left: = -1
var runs_done: = 0
var last: Array = []
var rec_dir: = ""
var rec_arg: = ""
var _dials_mtime: = 0
var _was: = {}
var _rng: = RandomNumberGenerator.new()
var _say_log: Array[String] = []
var vary: = true
var vary_fixed: = {}
var vars: = {}
var _vrng: = RandomNumberGenerator.new()
var _a_face: = Vector3.FORWARD
var vote_now: = ""
var ended_here: = 0
var end_frame: Image = null
var end_frame_id: = ""
var _gl = null
var _ever_in: = false
var _note_last: = false
var run_id: = ""
var run_dials: = {}
var b = null
var door = null
var att: Array = []
var dfn: Array = []
var sq = null
var t0: = 0.0
var t_state: = 0.0
var deep: = false
var ev: Array = []
var tracks: = {}
var m: = {}
var _qa = null
var _qd = null
var _settle: = 0
var _spots: Array = []
var _a_line: Array = []
var _next_sample: = 0.0
var _act_t: = 0.0
var _quiet: = false
var _burst_t: = [ - INF, - INF]
var _per: = {}
var _nades: = {}
var _stage_seen: = -1
var _clear_seen = null
var _kept_seen: = 0
var _kick_seen: = false
var _react_open: = {}
var _cam_at: = Vector3.INF
var _pin_t: = 0.0
var _load_t: = 0.0
var _own0: = Vector2i.ZERO
var _hud_was: = true
var _old_arena = null
var _skips: = 0
var _quit_due: = false
var _pause_t0: = -1.0
var _beat_t: = 0.0
var _paused_tree: = false
var typing: = false
var _note_layer: CanvasLayer = null
var _note_head: Label = null
var _note_edit: LineEdit = null
var _note_ctx: = {}
var _note_was_paused: = false
var _note_n: = 0
var notes_n: = 0
static func _now() -> float:
	if not _cut_7f57fa_1:
		_cut_7f57fa_1 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_now")
	var _cut: float
	return _cut
static func wanted() -> bool:
	if not _cut_7f57fa_2:
		_cut_7f57fa_2 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:wanted")
	var _cut: bool
	return _cut
static func open_in(g: Node) -> Node:
	if not _cut_7f57fa_3:
		_cut_7f57fa_3 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:open_in")
	var _cut: Node
	return _cut
static func shut() -> void :
	if not _cut_7f57fa_4:
		_cut_7f57fa_4 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:shut")
func _ready() -> void :
	if not _cut_7f57fa_5:
		_cut_7f57fa_5 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_ready")
func _exit_tree() -> void :
	if not _cut_7f57fa_6:
		_cut_7f57fa_6 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_exit_tree")
func _say(s: String) -> void :
	if not _cut_7f57fa_7:
		_cut_7f57fa_7 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_say")
func _unhandled_key_input(e: InputEvent) -> void :
	if not _cut_7f57fa_8:
		_cut_7f57fa_8 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_unhandled_key_input")
func _input(e: InputEvent) -> void :
	if not _cut_7f57fa_9:
		_cut_7f57fa_9 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_input")
func open_note(last_round: = false) -> void :
	if not _cut_7f57fa_10:
		_cut_7f57fa_10 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:open_note")
func _save_note(text: String) -> void :
	if not _cut_7f57fa_11:
		_cut_7f57fa_11 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_save_note")
func _close_note() -> void :
	if not _cut_7f57fa_12:
		_cut_7f57fa_12 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_close_note")
func _last_context() -> Dictionary:
	if not _cut_7f57fa_13:
		_cut_7f57fa_13 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_last_context")
	var _cut: Dictionary
	return _cut
func _note_context() -> Dictionary:
	if not _cut_7f57fa_14:
		_cut_7f57fa_14 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_note_context")
	var _cut: Dictionary
	return _cut
static func _apply_rules(r: Dictionary) -> void :
	if not _cut_7f57fa_15:
		_cut_7f57fa_15 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_apply_rules")
func toggle_rule(id: String) -> void :
	if not _cut_7f57fa_16:
		_cut_7f57fa_16 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:toggle_rule")
func set_tilt(deg: float) -> void :
	if not _cut_7f57fa_17:
		_cut_7f57fa_17 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:set_tilt")
func said() -> Array[String]:
	if not _cut_7f57fa_18:
		_cut_7f57fa_18 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:said")
	var _cut: Array[String]
	return _cut
static func _letters(s: String) -> String:
	if not _cut_7f57fa_19:
		_cut_7f57fa_19 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_letters")
	var _cut: String
	return _cut
static func _ground_offered(ch: String) -> bool:
	if not _cut_7f57fa_20:
		_cut_7f57fa_20 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_ground_offered")
	var _cut: bool
	return _cut
static func offered_scenes() -> Array:
	if not _cut_7f57fa_21:
		_cut_7f57fa_21 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:offered_scenes")
	var _cut: Array
	return _cut
func end_pause() -> float:
	if not _cut_7f57fa_22:
		_cut_7f57fa_22 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:end_pause")
	var _cut: float
	return _cut
func vars_words() -> String:
	if not _cut_7f57fa_23:
		_cut_7f57fa_23 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:vars_words")
	var _cut: String
	return _cut
func _stands(bb, q: Vector3) -> bool:
	if not _cut_7f57fa_24:
		_cut_7f57fa_24 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_stands")
	var _cut: bool
	return _cut
static func scene_of(l: String) -> Array:
	if not _cut_7f57fa_25:
		_cut_7f57fa_25 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:scene_of")
	var _cut: Array
	return _cut
func _physics_process(delta: float) -> void :
	if not _cut_7f57fa_26:
		_cut_7f57fa_26 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_physics_process")
func _process(_delta: float) -> void :
	if not _cut_7f57fa_27:
		_cut_7f57fa_27 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_process")
func _next() -> void :
	if not _cut_7f57fa_28:
		_cut_7f57fa_28 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_next")
func _load_ground(gid: String) -> void :
	if not _cut_7f57fa_29:
		_cut_7f57fa_29 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_load_ground")
func _tick_loading(now: float) -> void :
	if not _cut_7f57fa_30:
		_cut_7f57fa_30 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_tick_loading")
func _stage(now: float) -> void :
	if not _cut_7f57fa_31:
		_cut_7f57fa_31 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_stage")
func _tick_settle(now: float) -> void :
	if not _cut_7f57fa_32:
		_cut_7f57fa_32 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_tick_settle")
const LOOSE_OUT: = 8.0
func _tell(s: Soldier, sp: Dictionary) -> void :
	if not _cut_7f57fa_33:
		_cut_7f57fa_33 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_tell")
func _begin(now: float) -> void :
	if not _cut_7f57fa_34:
		_cut_7f57fa_34 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_begin")
static func _side_books() -> Dictionary:
	if not _cut_7f57fa_35:
		_cut_7f57fa_35 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_side_books")
	var _cut: Dictionary
	return _cut
func _open_man(s: Soldier, side: int) -> void :
	if not _cut_7f57fa_36:
		_cut_7f57fa_36 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_open_man")
func _ev(now: float, kind: String, text: String) -> void :
	if not _cut_7f57fa_37:
		_cut_7f57fa_37 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_ev")
func _up(s) -> bool:
	if not _cut_7f57fa_38:
		_cut_7f57fa_38 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_up")
	var _cut: bool
	return _cut
func _check_end(now: float) -> void :
	if not _cut_7f57fa_39:
		_cut_7f57fa_39 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_check_end")
func _measure(now: float, dt: float) -> void :
	if not _cut_7f57fa_40:
		_cut_7f57fa_40 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_measure")
func _frame_of(p: Vector3) -> int:
	if not _cut_7f57fa_41:
		_cut_7f57fa_41 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_frame_of")
	var _cut: int
	return _cut
func _crossings(s: Soldier, pr: Dictionary, side: int, p: Vector3, now: float) -> void :
	if not _cut_7f57fa_42:
		_cut_7f57fa_42 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_crossings")
func _react_look(now: float) -> void :
	if not _cut_7f57fa_43:
		_cut_7f57fa_43 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_react_look")
func _react_shot(s: Soldier, now: float) -> void :
	if not _cut_7f57fa_44:
		_cut_7f57fa_44 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_react_shot")
func _sample(now: float) -> void :
	if not _cut_7f57fa_45:
		_cut_7f57fa_45 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_sample")
func _end(now: float, outcome: String) -> void :
	if not _cut_7f57fa_46:
		_cut_7f57fa_46 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_end")
static func _med(a: Array) -> float:
	if not _cut_7f57fa_47:
		_cut_7f57fa_47 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_med")
	var _cut: float
	return _cut
func _write(rec: Dictionary) -> void :
	if not _cut_7f57fa_48:
		_cut_7f57fa_48 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_write")
func _learn_deal() -> void :
	if not _cut_7f57fa_49:
		_cut_7f57fa_49 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_learn_deal")
func toggle_learn() -> void :
	if not _cut_7f57fa_50:
		_cut_7f57fa_50 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:toggle_learn")
func learn_rows() -> Array:
	if not _cut_7f57fa_51:
		_cut_7f57fa_51 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:learn_rows")
	var _cut: Array
	return _cut
func mark(id: String, what: String) -> void :
	if not _cut_7f57fa_52:
		_cut_7f57fa_52 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:mark")
func set_pending(id: String, v: float) -> void :
	if not _cut_7f57fa_53:
		_cut_7f57fa_53 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:set_pending")
func reset_pending() -> void :
	if not _cut_7f57fa_54:
		_cut_7f57fa_54 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:reset_pending")
func toggle_pause() -> void :
	if not _cut_7f57fa_55:
		_cut_7f57fa_55 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:toggle_pause")
func skip() -> void :
	if not _cut_7f57fa_56:
		_cut_7f57fa_56 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:skip")
func set_scenes(s: String) -> void :
	if not _cut_7f57fa_57:
		_cut_7f57fa_57 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:set_scenes")
func _explored(base: Dictionary) -> Dictionary:
	if not _cut_7f57fa_58:
		_cut_7f57fa_58 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_explored")
	var _cut: Dictionary
	return _cut
static func _rec_dir(arg: String) -> String:
	if not _cut_7f57fa_59:
		_cut_7f57fa_59 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_rec_dir")
	var _cut: String
	return _cut
func _read_records() -> void :
	if not _cut_7f57fa_60:
		_cut_7f57fa_60 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_read_records")
func _load_dials_file(first: bool) -> void :
	if not _cut_7f57fa_61:
		_cut_7f57fa_61 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_load_dials_file")
func _save_dials_file() -> void :
	if not _cut_7f57fa_62:
		_cut_7f57fa_62 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_save_dials_file")
const STAMPED: = ["res://scripts/ai/own_nade.gd", "res://scripts/ai/door_line.gd", "res://scripts/ai/cqb_muzzle.gd", 
	"res://scripts/ai/cqb_kick.gd", "res://scripts/ai/cqb_home.gd", "res://scripts/ai/cqb_entry.gd", 
	"res://scripts/ai/cqb_dials.gd", "res://scripts/ai/house_clear.gd", "res://scripts/ai/block_clear.gd", 
	"res://scripts/ai/surrender.gd", "res://scripts/ai/door_bowl.gd", "res://scripts/ai/garrison_hunt.gd", 
	"res://scripts/ai/room_sense.gd", "res://scripts/ai/room_stance.gd", "res://scripts/ai/run_fire.gd", 
	"res://scripts/ai/post_keep.gd", "res://scripts/ai/fire_team.gd", "res://scripts/ai/cqb_blind.gd", 
	"res://scripts/ai/blind_tactics.gd", "res://scripts/ai/assault_play.gd", "res://scripts/ai/squad.gd", 
	"res://scripts/ai/soldier_brain.gd", "res://scripts/world/hall_jamb.gd", "res://scripts/modes/cqb_lab.gd", 
	"res://scripts/modes/cqb_lab_vary.gd", "res://scripts/modes/cqb_lab_glitch.gd", 
	"res://scripts/modes/cqb_lab_learn.gd"]
static func _code_stamp() -> String:
	if not _cut_7f57fa_63:
		_cut_7f57fa_63 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_code_stamp")
	var _cut: String
	return _cut
static func _switches() -> Dictionary:
	if not _cut_7f57fa_64:
		_cut_7f57fa_64 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_switches")
	var _cut: Dictionary
	return _cut
func _kind(bb) -> String:
	if not _cut_7f57fa_65:
		_cut_7f57fa_65 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_kind")
	var _cut: String
	return _cut
func _pick(kind: String, size: int, rng: RandomNumberGenerator = null) -> Dictionary:
	if not _cut_7f57fa_66:
		_cut_7f57fa_66 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_pick")
	var _cut: Dictionary
	return _cut
func _free_door(bb):
	if not _cut_7f57fa_67:
		_cut_7f57fa_67 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_free_door")
func _in_any(p: Vector3, pad: float) -> bool:
	if not _cut_7f57fa_68:
		_cut_7f57fa_68 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_in_any")
	var _cut: bool
	return _cut
func _open_ground(p: Vector3) -> Vector3:
	if not _cut_7f57fa_69:
		_cut_7f57fa_69 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_open_ground")
	var _cut: Vector3
	return _cut
func _put(s: Soldier, p: Vector3, face: Vector3) -> void :
	if not _cut_7f57fa_70:
		_cut_7f57fa_70 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_put")
func _defender_spots(bb, dr, n: int, far_only: bool) -> Array:
	if not _cut_7f57fa_71:
		_cut_7f57fa_71 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_defender_spots")
	var _cut: Array
	return _cut
func _clear_men() -> void :
	if not _cut_7f57fa_72:
		_cut_7f57fa_72 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:_clear_men")
func head_line() -> String:
	if not _cut_7f57fa_73:
		_cut_7f57fa_73 = true
		print("[demo-cut] res://scripts/modes/cqb_lab.gd:head_line")
	var _cut: String
	return _cut
