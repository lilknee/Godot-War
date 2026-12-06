class_name FrontGeneral
extends CampaignSystem


static var _cut_2dbaff_1: bool = false
static var _cut_2dbaff_2: bool = false
static var _cut_2dbaff_3: bool = false
static var _cut_2dbaff_4: bool = false
static var _cut_2dbaff_5: bool = false
static var _cut_2dbaff_6: bool = false
static var _cut_2dbaff_7: bool = false
static var _cut_2dbaff_8: bool = false
static var _cut_2dbaff_9: bool = false
static var _cut_2dbaff_10: bool = false
static var _cut_2dbaff_11: bool = false
static var _cut_2dbaff_12: bool = false
static var _cut_2dbaff_13: bool = false
static var _cut_2dbaff_14: bool = false
static var _cut_2dbaff_15: bool = false
static var _cut_2dbaff_16: bool = false
static var _cut_2dbaff_17: bool = false
static var _cut_2dbaff_18: bool = false
static var _cut_2dbaff_19: bool = false
static var _cut_2dbaff_20: bool = false
static var _cut_2dbaff_21: bool = false
static var _cut_2dbaff_22: bool = false
static var _cut_2dbaff_23: bool = false
static var _cut_2dbaff_24: bool = false
static var _cut_2dbaff_25: bool = false
static var _cut_2dbaff_26: bool = false
static var _cut_2dbaff_27: bool = false
static var _cut_2dbaff_28: bool = false
static var _cut_2dbaff_29: bool = false
const ROLE_GUARD: = "front_rail_guard"
const ROLE_STRIKE: = "front_rail_strike"
const EVERY: = 4.0
const GUARD_SEE: = 350.0
const GUARD_AGE: = 90.0
const GUARD_FAR: = 1600.0
const GUARD_K: = 1.3
const GUARD_PLUS: = 3
const GUARD_MAX: = 3
const GUARD_FREE: = 60.0
const GUARD_AT: = 45.0
const ROLE_HOME: = "front_home"
const HOME_FROM: = 360.0
const HOME_FAR: = 1200.0
const HOME_MEN: = 3
const HOME_PICK: = {CampaignUnit.Kind.MG: 0.0, CampaignUnit.Kind.AT: 250.0, CampaignUnit.Kind.RECON: 400.0}
const STRIKE_FROM: = 900.0
const STRIKE_SEE: = 220.0
const STRIKE_EYES: = 500.0
const STRIKE_UNIT_MEN: = 4
const STRIKE_AGE: = 150.0
const STRIKE_THIN: = 4
const STRIKE_MEN: = 8
const STRIKE_UNITS: = 2
const STRIKE_OFF: = 1.5
const STRIKE_GAP: = 240.0
const ROLE_SWEEP: = "front_road_sweep"
const SWEEP_FRESH: = 240.0
const SWEEP_FAR: = 1500.0
const SWEEP_MEN: = 3
const SWEEP_ON: = 80.0
const SWEEP_SEE: = 300.0
const SWEEP_AGE: = 30.0
const SWEEP_STAY: = 60.0
const SWEEP_MAX: = 360.0
const SWEEP_LEAD: = 30.0
const SWEEP_WAIT_MAX: = 240.0
const ROLE_KEEP: = "front_keep"
const KEEP_WORTH: = 4.0
const KEEP_SEE: = 400.0
const KEEP_AGE: = 60.0
const KEEP_COVER: = 250.0
const KEEP_ODDS: = 1.0
const KEEP_STEP: = 200.0
const KEEP_FREE: = 90.0
const ROLE_PROBE: = "front_probe"
const PROBE_FROM: = 720.0
const PROBE_SHORT: = 160.0
const PROBE_LOOK: = 30.0
const PROBE_MAX: = 420.0
const PROBE_GAP: = 300.0
const PROBE_RUN: = 2.0
const PROBE_NEAR: = 300.0
const EYES: = 200.0
const LOOK_AGE: = 600.0
const ROLE_BLOW: = "front_blow"
const BLOW_FROM: = 1500.0
const BLOW_SEE: = 250.0
const BLOW_AGE: = 120.0
const BLOW_FOE_M: = 150.0
const BLOW_REACH: = 2500.0
const BLOW_UNIT_MEN: = 4
const BLOW_MIN: = 3
const BLOW_UNITS: = 6
const BLOW_MEN: = 8
const BLOW_ODDS: = 2.0
const BLOW_GARRISON: = 8.0
const BLOW_QUIT: = 1.0
const BLOW_MEN_LEFT: = 4
const BLOW_ON: = 70.0
const BLOW_MAX: = 900.0
const BLOW_GAP: = 420.0
const WORTH: = preload("res://scripts/logistics/front_worth.gd")
const FIGHTERS: = [CampaignUnit.Kind.RIFLES, CampaignUnit.Kind.MG, CampaignUnit.Kind.AT, CampaignUnit.Kind.IFV, 
	CampaignUnit.Kind.TANKS, CampaignUnit.Kind.RECON]
const FRONT_NEW: = preload("res://scripts/logistics/front_new.gd")
static var sides: Array = _sides_arg()
static var log_on: bool = UserArgs.args.has("--frontgenlog")
const SHIP: = false
const PARTS: = ["home", "guard", "strike", "sweep", "keep", "probe", "blow"]
const OFF_BY_DEFAULT: = ["blow"]
static var off: PackedStringArray = _off_arg()
var _t: = 0.0
var _threat_t: = [ - INF, - INF]
var _strike_next: = [0.0, 0.0]
var guards_sent: = [0, 0]
var guards_freed: = [0, 0]
var strikes: = [0, 0]
var strikes_off: = [0, 0]
var homes: = [0, 0]
var sweeps: = [0, 0]
var sweeps_done: = [0, 0]
var kept: = [0, 0]
var probes: = [0, 0]
var blows: = [0, 0]
var blows_won: = [0, 0]
var blows_off: = [0, 0]
var _sweeps: = {}
var _keep_t: = {}
var _looked: = [[-1, - INF, 0.0], [-1, - INF, 0.0]]
var _probe_fob: = [-1, -1]
var _probe_until: = [0.0, 0.0]
var _probe_there: = [-1.0, -1.0]
var _probe_next: = [0.0, 0.0]
var _blow_fob: = [-1, -1]
var _blow_until: = [0.0, 0.0]
var _blow_next: = [0.0, 0.0]
static func _sides_arg() -> Array:
	if not FRONT_NEW.live():
		return [false, false]
	if not SHIP and (OS.has_feature("tester") or OS.has_feature("demo") or OS.has_feature("template")):
		return [false, false]
	for a: String in UserArgs.args:
		if a.begins_with("--frontgeneral="):
			var v: = a.substr(15)
			if v == "off":
				return [false, false]
			if v == "0":
				return [true, false]
			if v == "1":
				return [false, true]
	return [true, true]
static func _off_arg() -> PackedStringArray:
	var out: = PackedStringArray(OFF_BY_DEFAULT)
	for a: String in UserArgs.args:
		if a.begins_with("--frontgenoff="):
			for nm: String in a.substr(14).split(",", false):
				if not out.has(nm):
					out.append(nm)
		elif a.begins_with("--frontgenon="):
			for nm: String in a.substr(13).split(",", false):
				if out.has(nm):
					out.remove_at(out.find(nm))
	return out
func _init() -> void :
	if not _cut_2dbaff_1:
		_cut_2dbaff_1 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_init")
func runs(side: int) -> bool:
	if not _cut_2dbaff_2:
		_cut_2dbaff_2 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:runs")
	var _cut: bool
	return _cut
func step(dt: float) -> void :
	if not _cut_2dbaff_3:
		_cut_2dbaff_3 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:step")
func _rail(side: int) -> Vector2:
	if not _cut_2dbaff_4:
		_cut_2dbaff_4 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_rail")
	var _cut: Vector2
	return _cut
func _seen_men(side: int, at: Vector2, r: float, age: float) -> int:
	if not _cut_2dbaff_5:
		_cut_2dbaff_5 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_seen_men")
	var _cut: int
	return _cut
func _mine(side: int, role: String) -> Array:
	if not _cut_2dbaff_6:
		_cut_2dbaff_6 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_mine")
	var _cut: Array
	return _cut
func _free(u: CampaignUnit, side: int) -> bool:
	if not _cut_2dbaff_7:
		_cut_2dbaff_7 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_free")
	var _cut: bool
	return _cut
func _men_of(us: Array) -> int:
	if not _cut_2dbaff_8:
		_cut_2dbaff_8 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_men_of")
	var _cut: int
	return _cut
func _take(u: CampaignUnit, role: String, at: Vector2, attack: bool) -> void :
	if not _cut_2dbaff_9:
		_cut_2dbaff_9 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_take")
func _let_go(us: Array) -> void :
	if not _cut_2dbaff_10:
		_cut_2dbaff_10 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_let_go")
func _home(side: int) -> void :
	if not _cut_2dbaff_11:
		_cut_2dbaff_11 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_home")
func _guard(side: int) -> void :
	if not _cut_2dbaff_12:
		_cut_2dbaff_12 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_guard")
func _strike(side: int) -> void :
	if not _cut_2dbaff_13:
		_cut_2dbaff_13 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_strike")
func _idle(u: CampaignUnit) -> bool:
	if not _cut_2dbaff_14:
		_cut_2dbaff_14 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_idle")
	var _cut: bool
	return _cut
func _own_base_near(side: int, p: Vector2) -> Vector2:
	if not _cut_2dbaff_15:
		_cut_2dbaff_15 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_own_base_near")
	var _cut: Vector2
	return _cut
func _note_look(side: int, f: Dictionary) -> void :
	if not _cut_2dbaff_16:
		_cut_2dbaff_16 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_note_look")
func _held_by(side: int, f: Dictionary) -> float:
	if not _cut_2dbaff_17:
		_cut_2dbaff_17 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_held_by")
	var _cut: float
	return _cut
func _eyes_on(side: int, at: Vector2) -> bool:
	if not _cut_2dbaff_18:
		_cut_2dbaff_18 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_eyes_on")
	var _cut: bool
	return _cut
func _blow_target(side: int) -> Dictionary:
	if not _cut_2dbaff_19:
		_cut_2dbaff_19 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_blow_target")
	var _cut: Dictionary
	return _cut
func _sweep(side: int) -> void :
	if not _cut_2dbaff_20:
		_cut_2dbaff_20 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_sweep")
func _back_of(side: int, p: Vector2) -> Vector2:
	if not _cut_2dbaff_21:
		_cut_2dbaff_21 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_back_of")
	var _cut: Vector2
	return _cut
func _keep(side: int) -> void :
	if not _cut_2dbaff_22:
		_cut_2dbaff_22 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_keep")
func _probe(side: int) -> void :
	if not _cut_2dbaff_23:
		_cut_2dbaff_23 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_probe")
func _probe_spot(side: int, fp: Vector2) -> Vector2:
	if not _cut_2dbaff_24:
		_cut_2dbaff_24 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_probe_spot")
	var _cut: Vector2
	return _cut
func _blow(side: int) -> void :
	if not _cut_2dbaff_25:
		_cut_2dbaff_25 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_blow")
func _riders_men(u: CampaignUnit) -> int:
	if not _cut_2dbaff_26:
		_cut_2dbaff_26 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:_riders_men")
	var _cut: int
	return _cut
func save() -> Dictionary:
	if not _cut_2dbaff_27:
		_cut_2dbaff_27 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_2dbaff_28:
		_cut_2dbaff_28 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_2dbaff_29:
		_cut_2dbaff_29 = true
		print("[demo-cut] res://scripts/ai/front_general.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
