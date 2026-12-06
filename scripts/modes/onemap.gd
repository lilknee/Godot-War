class_name OneMap
extends RefCounted


static var _cut_aa4a4d_1: bool = false
static var _cut_aa4a4d_2: bool = false
static var _cut_aa4a4d_3: bool = false
static var _cut_aa4a4d_4: bool = false
static var _cut_aa4a4d_5: bool = false
static var _cut_aa4a4d_6: bool = false
static var _cut_aa4a4d_7: bool = false
static var _cut_aa4a4d_8: bool = false
static var _cut_aa4a4d_9: bool = false
static var _cut_aa4a4d_10: bool = false
static var _cut_aa4a4d_11: bool = false
static var _cut_aa4a4d_12: bool = false
static var _cut_aa4a4d_13: bool = false
static var _cut_aa4a4d_14: bool = false
static var _cut_aa4a4d_15: bool = false
static var _cut_aa4a4d_16: bool = false
static var _cut_aa4a4d_17: bool = false
static var _cut_aa4a4d_18: bool = false
static var _cut_aa4a4d_19: bool = false
static var _cut_aa4a4d_20: bool = false
static var _cut_aa4a4d_21: bool = false
static var _cut_aa4a4d_22: bool = false
static var _cut_aa4a4d_23: bool = false
static var _cut_aa4a4d_24: bool = false
static var _cut_aa4a4d_25: bool = false
static var _cut_aa4a4d_26: bool = false
static var _cut_aa4a4d_27: bool = false
static var _cut_aa4a4d_28: bool = false
static var _cut_aa4a4d_29: bool = false
static var _cut_aa4a4d_30: bool = false
static var _cut_aa4a4d_31: bool = false
static var _cut_aa4a4d_32: bool = false
static var _cut_aa4a4d_33: bool = false
static var _cut_aa4a4d_34: bool = false
static var _cut_aa4a4d_35: bool = false
static var _cut_aa4a4d_36: bool = false
static var _cut_aa4a4d_37: bool = false
const NEAR_IN: = 110.0
const NEAR_OUT: = 260.0
const ORDERED_SQUAD: = preload("res://scripts/modes/ordered_squad.gd")
const HOLD: = 20.0
const PER_FRAME: = 2
const CONTACT_PAD: = 40.0
const LOOK: = 0.25
const LINES_EVERY: = 5.0
var _lines_t: = LINES_EVERY
const FOBS_EVERY: = 2.0
var _fobs_t: = FOBS_EVERY
var fobs_raised: = 0
var fobs_down: = 0
const CONTACT_OVER: = 1.5
const SEEN_PAD: = 40.0
const FOG_FRESH: = 10.0
static var lod_off: bool = not UserArgs.args.has("--onemaplod")
static var seen_off: bool = UserArgs.args.has("--noonemapseen")
static var gentle: bool = not UserArgs.args.has("--noonemapgentle")
const KEEP_IN: = 700.0
const KEEP_OUT: = 1100.0
const FAR_AFTER: = 60.0
static var far_on: bool = not UserArgs.args.has("--noonemapfar")
static var test_far_after: = -1.0
static var lite_on: bool = not UserArgs.args.has("--noonemaplite")
const LITE_CATCH: = 1.15
var dig: = DigIn.new()
var lite: LiteMen = null
var lited: = 0
var quiet: QuietUnits = null
static var test_cap: = -1
var c = null
var off: = {}
var since: = {}
var seen: = {}
var _queue: Array = []
var _look_t: = 0.0
var switches_on: = 0
var switches_off: = 0
var first_spawns: = 0
var shows: = 0
var let_go: = 0
var _squads_out: Array = []
var _free_q: Array = []
const FREE_PER_FRAME: = 1
static func wanted(cfg: MatchConfig, saved: Dictionary) -> bool:
	if not _cut_aa4a4d_1:
		_cut_aa4a4d_1 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:wanted")
	var _cut: bool
	return _cut
func setup(campaign) -> void :
	if not _cut_aa4a4d_2:
		_cut_aa4a4d_2 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:setup")
func now() -> float:
	if not _cut_aa4a4d_3:
		_cut_aa4a4d_3 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:now")
	var _cut: float
	return _cut
func sleeping(id: int) -> bool:
	if not _cut_aa4a4d_4:
		_cut_aa4a4d_4 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:sleeping")
	var _cut: bool
	return _cut
func after_wake() -> void :
	if not _cut_aa4a4d_5:
		_cut_aa4a4d_5 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:after_wake")
func tick(delta: float) -> void :
	if not _cut_aa4a4d_6:
		_cut_aa4a4d_6 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:tick")
func full_allowed() -> bool:
	if not _cut_aa4a4d_7:
		_cut_aa4a4d_7 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:full_allowed")
	var _cut: bool
	return _cut
func _wanted() -> Dictionary:
	if not _cut_aa4a4d_8:
		_cut_aa4a4d_8 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_wanted")
	var _cut: Dictionary
	return _cut
func view_r() -> float:
	if not _cut_aa4a4d_9:
		_cut_aa4a4d_9 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:view_r")
	var _cut: float
	return _cut
func near_camera(p: Vector2, margin: float) -> bool:
	if not _cut_aa4a4d_10:
		_cut_aa4a4d_10 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:near_camera")
	var _cut: bool
	return _cut
func _where(u: CampaignUnit) -> Vector2:
	if not _cut_aa4a4d_11:
		_cut_aa4a4d_11 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_where")
	var _cut: Vector2
	return _cut
func _look() -> void :
	if not _cut_aa4a4d_12:
		_cut_aa4a4d_12 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_look")
func _off(id: int) -> void :
	if not _cut_aa4a4d_13:
		_cut_aa4a4d_13 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_off")
static func _sleep(n: Node3D) -> void :
	if not _cut_aa4a4d_14:
		_cut_aa4a4d_14 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_sleep")
static func _wake(n: Node3D) -> void :
	if not _cut_aa4a4d_15:
		_cut_aa4a4d_15 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_wake")
func _on(id: int) -> void :
	if not _cut_aa4a4d_16:
		_cut_aa4a4d_16 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_on")
func _fobs() -> void :
	if not _cut_aa4a4d_17:
		_cut_aa4a4d_17 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_fobs")
func _seen_ground(p: Vector2) -> bool:
	if not _cut_aa4a4d_18:
		_cut_aa4a4d_18 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_seen_ground")
	var _cut: bool
	return _cut
func _in_sight(side: int, id: int) -> bool:
	if not _cut_aa4a4d_19:
		_cut_aa4a4d_19 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_in_sight")
	var _cut: bool
	return _cut
func _see() -> void :
	if not _cut_aa4a4d_20:
		_cut_aa4a4d_20 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_see")
func _gone(id: int, here: bool) -> void :
	if not _cut_aa4a4d_21:
		_cut_aa4a4d_21 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_gone")
func _free_nodes(rec: Dictionary) -> void :
	if not _cut_aa4a4d_22:
		_cut_aa4a4d_22 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_free_nodes")
func _let_go_brains(sq: Node) -> void :
	if not _cut_aa4a4d_23:
		_cut_aa4a4d_23 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_let_go_brains")
func _free_one(n, kind: int) -> void :
	if not _cut_aa4a4d_24:
		_cut_aa4a4d_24 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_free_one")
func _near_r() -> float:
	if not _cut_aa4a4d_25:
		_cut_aa4a4d_25 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_near_r")
	var _cut: float
	return _cut
func _far(t: float) -> void :
	if not _cut_aa4a4d_26:
		_cut_aa4a4d_26 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_far")
func _let_go(id: int) -> void :
	if not _cut_aa4a4d_27:
		_cut_aa4a4d_27 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_let_go")
func _show(id: int, u: CampaignUnit) -> void :
	if not _cut_aa4a4d_28:
		_cut_aa4a4d_28 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_show")
func _show_men(rec: Dictionary, fresh: bool, roster: Dictionary, shift: Vector3, redress: bool, px: float) -> void :
	if not _cut_aa4a4d_29:
		_cut_aa4a4d_29 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_show_men")
func _show_lite(rec: Dictionary, u: CampaignUnit, fresh: bool, roster: Dictionary, shift: Vector3) -> void :
	if not _cut_aa4a4d_30:
		_cut_aa4a4d_30 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_show_lite")
func _lite() -> LiteMen:
	if not _cut_aa4a4d_31:
		_cut_aa4a4d_31 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_lite")
	var _cut: LiteMen
	return _cut
func _unlite(b) -> bool:
	if not _cut_aa4a4d_32:
		_cut_aa4a4d_32 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_unlite")
	var _cut: bool
	return _cut
func _hide(id: int) -> void :
	if not _cut_aa4a4d_33:
		_cut_aa4a4d_33 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_hide")
static func _posed(b) -> void :
	if not _cut_aa4a4d_34:
		_cut_aa4a4d_34 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_posed")
var _making: = {}
func _make_new() -> void :
	if not _cut_aa4a4d_35:
		_cut_aa4a4d_35 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_make_new")
func _first(u: CampaignUnit, then_sleep: = false) -> void :
	if not _cut_aa4a4d_36:
		_cut_aa4a4d_36 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:_first")
func summary() -> String:
	if not _cut_aa4a4d_37:
		_cut_aa4a4d_37 = true
		print("[demo-cut] res://scripts/modes/onemap.gd:summary")
	var _cut: String
	return _cut
