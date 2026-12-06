class_name FrontMorale
extends CampaignSystem


static var _cut_a400d0_1: bool = false
static var _cut_a400d0_2: bool = false
static var _cut_a400d0_3: bool = false
static var _cut_a400d0_4: bool = false
static var _cut_a400d0_5: bool = false
static var _cut_a400d0_6: bool = false
static var _cut_a400d0_7: bool = false
static var _cut_a400d0_8: bool = false
static var _cut_a400d0_9: bool = false
static var _cut_a400d0_10: bool = false
static var _cut_a400d0_11: bool = false
static var _cut_a400d0_12: bool = false
static var _cut_a400d0_13: bool = false
static var _cut_a400d0_14: bool = false
static var _cut_a400d0_15: bool = false
static var _cut_a400d0_16: bool = false
static var _cut_a400d0_17: bool = false
static var _cut_a400d0_18: bool = false
static var _cut_a400d0_19: bool = false
static var _cut_a400d0_20: bool = false
static var _cut_a400d0_21: bool = false
static var _cut_a400d0_22: bool = false
static var _cut_a400d0_23: bool = false
static var _cut_a400d0_24: bool = false
const FULL: = 100.0
const GRACE: = 360.0
const BLEED_FULL: = 8.0
const LATE: = [[1800.0, 1.5], [2400.0, 2.0]]
const HOME_BLEED: = 6.0
const HOME_ON: = 0.35
const HOME_OFF: = 0.15
const ZONE_LOST: = 4.0
const ZONE_TAKEN: = 2.0
const FOB_LOST: = 5.0
const FOB_KILLED: = 2.5
const MAN: = 0.08
const HULL: = 0.6
const STEP: = 1.0
enum Stage{EVEN, BEHIND, LOSING, LAST}
const LOSING_S: = 300.0
const LOSING_OUT: = 420.0
const LAST_S: = 60.0
const LAST_OUT_S: = 120.0
const LAST_MORALE: = 10.0
const LAST_OUT_MORALE: = 15.0
const RECENT_KEPT: = 6
static var on: bool = not UserArgs.args.has("--nofrontmorale")
const FRONT_NEW: = preload("res://scripts/logistics/front_new.gd")
static var hour_on: bool = not UserArgs.args.has("--oldfronthour") and FRONT_NEW.live()
static var rail_on: bool = not UserArgs.args.has("--oldfrontrail") and FRONT_NEW.live()
const GRACE_HOUR: = 900.0
const LATE_HOUR: = [[2700.0, 1.5], [3300.0, 2.5]]
const RAIL_R: = 70.0
const RAIL_MEN: = 3
const RAIL_HOLD: = 180.0
const RAIL_LET_GO: = 20.0
const RAIL_GRACE: = 300.0
const WORTH: = preload("res://scripts/logistics/front_worth.gd")
var morale: = [FULL, FULL]
var rate: = [0.0, 0.0]
var left: = [-1.0, -1.0]
var stage: = [Stage.EVEN, Stage.EVEN]
var home: = [false, false]
var recent: = [[], []]
var why_n: = [0, 0]
var bled: = [0.0, 0.0]
var blows: = [0.0, 0.0]
var _t: = 0.0
var _zone_was: = {}
var _seen_killed: = [0, 0]
var _seen_taken: = [0, 0]
var _seen_hulls: = [0, 0]
var _seen_fobs: = [0, 0]
var _primed: = false
var rail_t: = [0.0, 0.0]
var _rail_clear: = [0.0, 0.0]
var _rail_run: = [false, false]
var _seen_worth: = [0.0, 0.0]
var _seen_big: = [0, 0]
func _init() -> void :
	if not _cut_a400d0_1:
		_cut_a400d0_1 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:_init")
func applies() -> bool:
	if not _cut_a400d0_2:
		_cut_a400d0_2 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:applies")
	var _cut: bool
	return _cut
static func of(w: CampaignWar) -> FrontMorale:
	if not _cut_a400d0_3:
		_cut_a400d0_3 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:of")
	var _cut: FrontMorale
	return _cut
func zones() -> Array:
	if not _cut_a400d0_4:
		_cut_a400d0_4 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:zones")
	var _cut: Array
	return _cut
static func held(zs: Array) -> Array:
	if not _cut_a400d0_5:
		_cut_a400d0_5 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:held")
	var _cut: Array
	return _cut
static func grace_s() -> float:
	if not _cut_a400d0_6:
		_cut_a400d0_6 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:grace_s")
	var _cut: float
	return _cut
static func late_rows() -> Array:
	if not _cut_a400d0_7:
		_cut_a400d0_7 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:late_rows")
	var _cut: Array
	return _cut
static func late_k(clock: float) -> float:
	if not _cut_a400d0_8:
		_cut_a400d0_8 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:late_k")
	var _cut: float
	return _cut
static func bleed_of(mine: int, theirs: int, all: int, clock: float) -> float:
	if not _cut_a400d0_9:
		_cut_a400d0_9 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:bleed_of")
	var _cut: float
	return _cut
func step(dt: float) -> void :
	if not _cut_a400d0_10:
		_cut_a400d0_10 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:step")
func _prime(zs: Array) -> void :
	if not _cut_a400d0_11:
		_cut_a400d0_11 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:_prime")
func _blows(zs: Array, grace: bool) -> void :
	if not _cut_a400d0_12:
		_cut_a400d0_12 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:_blows")
func _home(side: int, was: bool) -> bool:
	if not _cut_a400d0_13:
		_cut_a400d0_13 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:_home")
	var _cut: bool
	return _cut
func _rail(side: int, s: float) -> bool:
	if not _cut_a400d0_14:
		_cut_a400d0_14 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:_rail")
	var _cut: bool
	return _cut
func rail_running(side: int) -> bool:
	if not _cut_a400d0_15:
		_cut_a400d0_15 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:rail_running")
	var _cut: bool
	return _cut
func _add(side: int, k: float, why: String) -> void :
	if not _cut_a400d0_16:
		_cut_a400d0_16 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:_add")
func _note(side: int, k: float, why: String) -> void :
	if not _cut_a400d0_17:
		_cut_a400d0_17 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:_note")
func _stage(side: int) -> void :
	if not _cut_a400d0_18:
		_cut_a400d0_18 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:_stage")
static func _mins(s: float) -> String:
	if not _cut_a400d0_19:
		_cut_a400d0_19 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:_mins")
	var _cut: String
	return _cut
func odds_k(side: int) -> float:
	if not _cut_a400d0_20:
		_cut_a400d0_20 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:odds_k")
	var _cut: float
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_a400d0_21:
		_cut_a400d0_21 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:publish")
func save() -> Dictionary:
	if not _cut_a400d0_22:
		_cut_a400d0_22 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_a400d0_23:
		_cut_a400d0_23 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_a400d0_24:
		_cut_a400d0_24 = true
		print("[demo-cut] res://scripts/logistics/front_morale.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
