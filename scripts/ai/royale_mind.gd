class_name RoyaleMind
extends RefCounted


static var _cut_1338a5_1: bool = false
static var _cut_1338a5_2: bool = false
static var _cut_1338a5_3: bool = false
static var _cut_1338a5_4: bool = false
static var _cut_1338a5_5: bool = false
static var _cut_1338a5_6: bool = false
static var _cut_1338a5_7: bool = false
static var _cut_1338a5_8: bool = false
static var _cut_1338a5_9: bool = false
static var _cut_1338a5_10: bool = false
static var _cut_1338a5_11: bool = false
static var _cut_1338a5_12: bool = false
static var _cut_1338a5_13: bool = false
static var _cut_1338a5_14: bool = false
static var _cut_1338a5_15: bool = false
static var _cut_1338a5_16: bool = false
static var _cut_1338a5_17: bool = false
static var _cut_1338a5_18: bool = false
static var _cut_1338a5_19: bool = false
static var _cut_1338a5_20: bool = false
static var _cut_1338a5_21: bool = false
static var _cut_1338a5_22: bool = false
static var _cut_1338a5_23: bool = false
static var _cut_1338a5_24: bool = false
static var _cut_1338a5_25: bool = false
static var _cut_1338a5_26: bool = false
static var _cut_1338a5_27: bool = false
static var _cut_1338a5_28: bool = false
static var _cut_1338a5_29: bool = false
static var _cut_1338a5_30: bool = false
static var _cut_1338a5_31: bool = false
static var _cut_1338a5_32: bool = false
static var _cut_1338a5_33: bool = false
static var _cut_1338a5_34: bool = false
static var _cut_1338a5_35: bool = false
const THINK_S: = 1.3
const LAND_SHARE: = 1.12
const APART_SHARE: = 0.34
const ROOF_SHARE: = 0.16
const TOWN_SHARE: = 0.36
const HIGH_SHARE: = 0.2
const FIRST_IN: = 0.8
static var no_first_close: = UserArgs.args.has("--noroyalefirstclose")
const EARSHOT: = 300.0
const THIRD_STANDOFF: = 95.0
const CRATE_SIGHT: = 85.0
const PACE: = 3.1
const SAME_AT: = 12.0
const SHORT: = 0.34
const LEAVE_ODDS: = 1.5
const LEAVE_M: = 50.0
const LEAVE_EVERY: = 60.0
const LEAVE_HOLD: = 35.0
const LEAVE_MEMORY: = 120.0
const HOLD_MIN: = 18.0
const HOLD_MAX: = 42.0
const AMMO_EVERY: = 110.0
const BODY_SIGHT: = 60.0
const LINE_WARN_S: = 14.0
const LINE_WARN_M: = 8.0
const LINE_SAFE_S: = 24.0
const LINE_SAFE_M: = 16.0
const ROTATE_GO: = 0.9
const ROTATE_STOP: = 0.78
const INSIDE_NEXT_S: = 50.0
const THERE: = 8.0
const THIRD_KEEP_S: = 12.0
const MISSION_EVERY: = 100.0
const MISSION_ROUNDS: = 3
const MISSION_SHEAF: = 22.0
const SALVO_EVERY: = 200.0
const HIDE_AT: = 2
const THIRD_NEEDS: = 4
const HUNT_S: = 90.0
var royale: Royale = null
var game: Node = null
var side: Royale.Party = null
var rng: = RandomNumberGenerator.new()
var jump_t: = 0.0
var _next: = 0.0
var _given: = {}
var _hold_until: = 0.0
var _goal: = Vector3.INF
var _crate = null
var _crate_watch_until: = 0.0
var _third_at: = Vector3.INF
var _third_since: = -1.0
var _third_q = null
var _third_seen: = -100.0
var _coming: = {}
var _rotating: = false
var _salvo_t: = -1000.0
var _crate_man = null
var _crate_man_t: = 0.0
var why: = ""
var _left_at: = -200.0
var _left_way: = Vector3.ZERO
var _mortar_t: = {}
var _shop_t: = 40.0
var _ammo_t: = -1000.0
var _body_t: = -100.0
var _last_seen: = Vector3.INF
var _last_seen_t: = -1000.0
var dumb: = false
var _spread_checked: = -100.0
var hunts: = 0
var rotations: = 0
var leaves: = 0
var thirds: = 0
var crate_trips: = 0
var buys: = 0
var scavenge: RoyaleScavenge = null
func _init(r: Royale, s: Royale.Party) -> void :
	if not _cut_1338a5_1:
		_cut_1338a5_1 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_init")
func due(now: float) -> bool:
	if not _cut_1338a5_2:
		_cut_1338a5_2 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:due")
	var _cut: bool
	return _cut
func plan_landing(_r: RandomNumberGenerator) -> void :
	if not _cut_1338a5_3:
		_cut_1338a5_3 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:plan_landing")
func _apart() -> float:
	if not _cut_1338a5_4:
		_cut_1338a5_4 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_apart")
	var _cut: float
	return _cut
func _a_spot(apart: float) -> Vector3:
	if not _cut_1338a5_5:
		_cut_1338a5_5 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_a_spot")
	var _cut: Vector3
	return _cut
func _nearest_other(p: Vector3) -> float:
	if not _cut_1338a5_6:
		_cut_1338a5_6 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_nearest_other")
	var _cut: float
	return _cut
func _jump_time() -> void :
	if not _cut_1338a5_7:
		_cut_1338a5_7 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_jump_time")
static func space_landings(r: Royale, _rng: RandomNumberGenerator) -> void :
	if not _cut_1338a5_8:
		_cut_1338a5_8 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:space_landings")
func man_landed(_s: Soldier) -> void :
	if not _cut_1338a5_9:
		_cut_1338a5_9 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:man_landed")
func crate_down(_c) -> void :
	if not _cut_1338a5_10:
		_cut_1338a5_10 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:crate_down")
func think(now: float) -> void :
	if not _cut_1338a5_11:
		_cut_1338a5_11 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:think")
func _steer_clear(now: float) -> void :
	if not _cut_1338a5_12:
		_cut_1338a5_12 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_steer_clear")
func _live_squads() -> Array:
	if not _cut_1338a5_13:
		_cut_1338a5_13 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_live_squads")
	var _cut: Array
	return _cut
func _ammo(q) -> float:
	if not _cut_1338a5_14:
		_cut_1338a5_14 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_ammo")
	var _cut: float
	return _cut
func _inside(at: Vector3, now: float) -> Vector3:
	if not _cut_1338a5_15:
		_cut_1338a5_15 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_inside")
	var _cut: Vector3
	return _cut
func _order_move(q, at: Vector3, face: = Vector3.ZERO, same: = SAME_AT) -> bool:
	if not _cut_1338a5_16:
		_cut_1338a5_16 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_order_move")
	var _cut: bool
	return _cut
func _ground(p: Vector3) -> Vector3:
	if not _cut_1338a5_17:
		_cut_1338a5_17 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_ground")
	var _cut: Vector3
	return _cut
func _rotate(q, c: Vector3, ctr: Vector2, r: float) -> void :
	if not _cut_1338a5_18:
		_cut_1338a5_18 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_rotate")
func _come_in(q, now: float) -> bool:
	if not _cut_1338a5_19:
		_cut_1338a5_19 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_come_in")
	var _cut: bool
	return _cut
func _keep_close(q, c: Vector3) -> void :
	if not _cut_1338a5_20:
		_cut_1338a5_20 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_keep_close")
func _fight(q, c: Vector3, now: float) -> void :
	if not _cut_1338a5_21:
		_cut_1338a5_21 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_fight")
func _body_trip(q, c: Vector3, now: float) -> bool:
	if not _cut_1338a5_22:
		_cut_1338a5_22 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_body_trip")
	var _cut: bool
	return _cut
func _crate_trip(q, c: Vector3, now: float, must: bool) -> bool:
	if not _cut_1338a5_23:
		_cut_1338a5_23 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_crate_trip")
	var _cut: bool
	return _cut
func _to_the_box(q, at: Vector3, now: float) -> void :
	if not _cut_1338a5_24:
		_cut_1338a5_24 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_to_the_box")
func _tick_crate_man(now: float) -> void :
	if not _cut_1338a5_25:
		_cut_1338a5_25 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_tick_crate_man")
func _crate_in_sight(q):
	if not _cut_1338a5_26:
		_cut_1338a5_26 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_crate_in_sight")
func _sees(s: Soldier, at: Vector3) -> bool:
	if not _cut_1338a5_27:
		_cut_1338a5_27 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_sees")
	var _cut: bool
	return _cut
func _third_squad(q, c: Vector3, now: float) -> bool:
	if not _cut_1338a5_28:
		_cut_1338a5_28 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_third_squad")
	var _cut: bool
	return _cut
func _fight_heard(c: Vector3):
	if not _cut_1338a5_29:
		_cut_1338a5_29 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_fight_heard")
func _remember(live: Array, now: float) -> void :
	if not _cut_1338a5_30:
		_cut_1338a5_30 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_remember")
func _hunt(q, c: Vector3, now: float, ctr: Vector2, r: float) -> void :
	if not _cut_1338a5_31:
		_cut_1338a5_31 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_hunt")
func _fires(live: Array, now: float) -> void :
	if not _cut_1338a5_32:
		_cut_1338a5_32 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_fires")
func _target_of(live: Array) -> Vector3:
	if not _cut_1338a5_33:
		_cut_1338a5_33 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_target_of")
	var _cut: Vector3
	return _cut
func _buy(q, c: Vector3, now: float) -> void :
	if not _cut_1338a5_34:
		_cut_1338a5_34 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_buy")
func _dead_of_mine() -> int:
	if not _cut_1338a5_35:
		_cut_1338a5_35 = true
		print("[demo-cut] res://scripts/ai/royale_mind.gd:_dead_of_mine")
	var _cut: int
	return _cut
