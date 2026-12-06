class_name CampaignConductor
extends RefCounted


static var _cut_76ed53_1: bool = false
static var _cut_76ed53_2: bool = false
static var _cut_76ed53_3: bool = false
static var _cut_76ed53_4: bool = false
static var _cut_76ed53_5: bool = false
static var _cut_76ed53_6: bool = false
static var _cut_76ed53_7: bool = false
static var _cut_76ed53_8: bool = false
static var _cut_76ed53_9: bool = false
static var _cut_76ed53_10: bool = false
static var _cut_76ed53_11: bool = false
static var _cut_76ed53_12: bool = false
static var _cut_76ed53_13: bool = false
static var _cut_76ed53_14: bool = false
static var _cut_76ed53_15: bool = false
static var _cut_76ed53_16: bool = false
static var _cut_76ed53_17: bool = false
static var _cut_76ed53_18: bool = false
static var _cut_76ed53_19: bool = false
static var _cut_76ed53_20: bool = false
static var _cut_76ed53_21: bool = false
static var _cut_76ed53_22: bool = false
static var _cut_76ed53_23: bool = false
static var _cut_76ed53_24: bool = false
static var _cut_76ed53_25: bool = false
static var _cut_76ed53_26: bool = false
static var _cut_76ed53_27: bool = false
const TICK: = 1.0
const TANK_POST: = 46.0
const LEAD: = 10.0
const PREP_NEAR: = 46.0
const PREP_FAR: = 95.0
const LIFT_STEP: = 90.0
const ABORT_LOSS: = 0.4
const TAKEN_R: = 60.0
const SCREEN_SPACING: = 9.4
const SCREEN_AT: = 0.64
const EVERYWHERE: = -1
const ARMS: = 8
const LANE_R: = CampaignBreach.LANE_R
const LANE_PAST: = 14.0
const CUT_RATE: = 0.45
const CUT_MEN: = 4
const FACE_NEAR: = 24.0
const LIFT_AHEAD: = 4.0
const ARMOUR_WAIT: = 30.0
const BREACH_MAX: = 150.0
var c = null
var _t: = 0.0
var ops: = {}
var claimed: = {}
var _hhour: = {}
var _done: = {}
var assaults: = 0
var lifts: = 0
var called_off: = 0
var taken: = 0
var breaches: = 0
var breaches_failed: = 0
var screens: = 0
var ditches: = 0
var lane_cuts: = 0
var lane_us: = 0
var lane_worst_us: = 0
static var enabled: = not UserArgs.args.has("--nocampaignconductor")
static var old_lane_cut: = UserArgs.args.has("--oldlanecut")
static func arm_key(op_key: int, gi: int) -> int:
	if not _cut_76ed53_1:
		_cut_76ed53_1 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:arm_key")
	var _cut: int
	return _cut
static func op_of(arm: int) -> int:
	if not _cut_76ed53_2:
		_cut_76ed53_2 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:op_of")
	var _cut: int
	return _cut
func setup(campaign) -> void :
	if not _cut_76ed53_3:
		_cut_76ed53_3 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:setup")
func reset() -> void :
	if not _cut_76ed53_4:
		_cut_76ed53_4 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:reset")
func tick(delta: float) -> void :
	if not _cut_76ed53_5:
		_cut_76ed53_5 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:tick")
func _seen_through(arm: int) -> bool:
	if not _cut_76ed53_6:
		_cut_76ed53_6 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_seen_through")
	var _cut: bool
	return _cut
const START_NEAR: = 300.0
func _begin(op: Dictionary, gi: int) -> void :
	if not _cut_76ed53_7:
		_cut_76ed53_7 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_begin")
func _armour_go(o: Dictionary, lane: bool) -> void :
	if not _cut_76ed53_8:
		_cut_76ed53_8 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_armour_go")
func _armour_wait(o: Dictionary) -> void :
	if not _cut_76ed53_9:
		_cut_76ed53_9 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_armour_wait")
func _arm_of(o: Dictionary) -> int:
	if not _cut_76ed53_10:
		_cut_76ed53_10 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_arm_of")
	var _cut: int
	return _cut
func _conduct(arm: int) -> void :
	if not _cut_76ed53_11:
		_cut_76ed53_11 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_conduct")
func _attack(u: CampaignUnit, goal: Vector3, _o: Dictionary) -> void :
	if not _cut_76ed53_12:
		_cut_76ed53_12 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_attack")
func _lane_for(side: int, start: Vector3, goal: Vector3, axis: Vector3) -> Dictionary:
	if not _cut_76ed53_13:
		_cut_76ed53_13 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_lane_for")
	var _cut: Dictionary
	return _cut
static func _along(start: Vector3, axis: Vector3, p: Vector3) -> Vector2:
	if not _cut_76ed53_14:
		_cut_76ed53_14 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_along")
	var _cut: Vector2
	return _cut
func _engineers_for(o: Dictionary, arm: int) -> Array:
	if not _cut_76ed53_15:
		_cut_76ed53_15 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_engineers_for")
	var _cut: Array
	return _cut
func _send_engineers(o: Dictionary) -> void :
	if not _cut_76ed53_16:
		_cut_76ed53_16 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_send_engineers")
func _face(o: Dictionary) -> Vector3:
	if not _cut_76ed53_17:
		_cut_76ed53_17 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_face")
	var _cut: Vector3
	return _cut
func _work_lane(o: Dictionary, arm: int) -> void :
	if not _cut_76ed53_18:
		_cut_76ed53_18 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_work_lane")
func _clear_to(o: Dictionary, t: float) -> int:
	if not _cut_76ed53_19:
		_cut_76ed53_19 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_clear_to")
	var _cut: int
	return _cut
func _bridge_ditch(o: Dictionary) -> void :
	if not _cut_76ed53_20:
		_cut_76ed53_20 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_bridge_ditch")
func _up_of(id: int) -> int:
	if not _cut_76ed53_21:
		_cut_76ed53_21 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_up_of")
	var _cut: int
	return _cut
func _foe_near(side: int, at: Vector3, r: float) -> bool:
	if not _cut_76ed53_22:
		_cut_76ed53_22 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_foe_near")
	var _cut: bool
	return _cut
func _smoke(o: Dictionary) -> void :
	if not _cut_76ed53_23:
		_cut_76ed53_23 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_smoke")
func _screen(o: Dictionary, mid: Vector3) -> void :
	if not _cut_76ed53_24:
		_cut_76ed53_24 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_screen")
func aim_for(op_key: int, at: Vector3) -> Vector3:
	if not _cut_76ed53_25:
		_cut_76ed53_25 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:aim_for")
	var _cut: Vector3
	return _cut
func arms_of(op_key: int) -> Array:
	if not _cut_76ed53_26:
		_cut_76ed53_26 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:arms_of")
	var _cut: Array
	return _cut
func _release(arm: int) -> void :
	if not _cut_76ed53_27:
		_cut_76ed53_27 = true
		print("[demo-cut] res://scripts/ai/campaign_conductor.gd:_release")
