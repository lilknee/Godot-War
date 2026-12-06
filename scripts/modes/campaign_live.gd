class_name CampaignLive
extends RefCounted


static var _cut_19b17d_1: bool = false
static var _cut_19b17d_2: bool = false
static var _cut_19b17d_3: bool = false
static var _cut_19b17d_4: bool = false
static var _cut_19b17d_5: bool = false
static var _cut_19b17d_6: bool = false
static var _cut_19b17d_7: bool = false
static var _cut_19b17d_8: bool = false
static var _cut_19b17d_9: bool = false
static var _cut_19b17d_10: bool = false
static var _cut_19b17d_11: bool = false
static var _cut_19b17d_12: bool = false
static var _cut_19b17d_13: bool = false
static var _cut_19b17d_14: bool = false
static var _cut_19b17d_15: bool = false
static var _cut_19b17d_16: bool = false
static var _cut_19b17d_17: bool = false
static var _cut_19b17d_18: bool = false
static var _cut_19b17d_19: bool = false
static var _cut_19b17d_20: bool = false
static var _cut_19b17d_21: bool = false
static var _cut_19b17d_22: bool = false
static var _cut_19b17d_23: bool = false
static var _cut_19b17d_24: bool = false
static var _cut_19b17d_25: bool = false
static var _cut_19b17d_26: bool = false
static var _cut_19b17d_27: bool = false
static var _cut_19b17d_28: bool = false
static var _cut_19b17d_29: bool = false
static var _cut_19b17d_30: bool = false
static var _cut_19b17d_31: bool = false
static var _cut_19b17d_32: bool = false
static var _cut_19b17d_33: bool = false
static var _cut_19b17d_34: bool = false
static var _cut_19b17d_35: bool = false
static var _cut_19b17d_36: bool = false
static var _cut_19b17d_37: bool = false
static var _cut_19b17d_38: bool = false
static var _cut_19b17d_39: bool = false
static var _cut_19b17d_40: bool = false
static var _cut_19b17d_41: bool = false
static var _cut_19b17d_42: bool = false
static var _cut_19b17d_43: bool = false
static var _cut_19b17d_44: bool = false
static var _cut_19b17d_45: bool = false
static var _cut_19b17d_46: bool = false
static var _cut_19b17d_47: bool = false
static var _cut_19b17d_48: bool = false
const BORDER: = preload("res://scripts/modes/campaign_border.gd")
const RTS_RECON: = preload("res://scripts/logistics/rts_recon.gd")
const LORRY_RIDE: = preload("res://scripts/logistics/lorry_ride.gd")
const FIELD_ORDER: = preload("res://scripts/ai/field_order.gd")
const HIS_WORD: = preload("res://scripts/modes/campaign_his_word.gd")
const TICK: = 1.5
const LINE_IN: = 0.5
const LINE_OUT: = 0.25
const DIG_QUIET: = 45.0
const TRENCH_GOAL_R: = 35.0
static var trench_on: bool = not UserArgs.args.has("--oldlivetrench")
var _in_line: = {}
var _goal_snap: = {}
var _into: = {}
const INTO_MS: = 120000
var relayed: = 0
const ARRIVE: = 30.0
const MOVED: = 25.0
const ROAD_WINDOW: = 260.0
const ROAD_REHAND: = 75.0
const ROAD_PASSED: = 60.0
var _road_end: = {}
static var road_run_on: bool = not UserArgs.args.has("--noroadrun")
const BEND_PASSED: = 45.0
const ARRIVE_FIRM: = 90.0
const MARCH_OVER_MS: = 4000
static var foot_road_on: bool = not UserArgs.args.has("--oldfootroad")
static var road_trace: bool = UserArgs.args.has("--roadtrace")
const CONTACT_R: = 480.0
const HULL_STANDOFF: = 85.0
const HULL_SENT_R: = 3.0
static var dig_live: = not UserArgs.args.has("--olddiglive")
const DIG_LEASH: = 20.0
const DIG_APART: = 30.0
var c = null
var _t: = 0.0
var _given: = {}
var _paper_ms: = {}
func setup(campaign) -> void :
	if not _cut_19b17d_1:
		_cut_19b17d_1 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:setup")
var lorry = LORRY_RIDE.new()
func reset() -> void :
	if not _cut_19b17d_2:
		_cut_19b17d_2 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:reset")
func tick(delta: float) -> void :
	if not _cut_19b17d_3:
		_cut_19b17d_3 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:tick")
func _put_aboard(u: CampaignUnit, rides) -> bool:
	if not _cut_19b17d_4:
		_cut_19b17d_4 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_put_aboard")
	var _cut: bool
	return _cut
func in_line(u: CampaignUnit) -> bool:
	if not _cut_19b17d_5:
		_cut_19b17d_5 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:in_line")
	var _cut: bool
	return _cut
func sent_in(u: CampaignUnit, p: Vector3) -> void :
	if not _cut_19b17d_6:
		_cut_19b17d_6 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:sent_in")
func going_in(u: CampaignUnit) -> bool:
	if not _cut_19b17d_7:
		_cut_19b17d_7 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:going_in")
	var _cut: bool
	return _cut
func _relay(u: CampaignUnit, sq, e: CampaignUnit) -> void :
	if not _cut_19b17d_8:
		_cut_19b17d_8 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_relay")
func _snapped_goal(u: CampaignUnit, to: Vector3) -> Vector3:
	if not _cut_19b17d_9:
		_cut_19b17d_9 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_snapped_goal")
	var _cut: Vector3
	return _cut
func trench_near(p: Vector3, r: float, side: = -1) -> Vector3:
	if not _cut_19b17d_10:
		_cut_19b17d_10 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:trench_near")
	var _cut: Vector3
	return _cut
func _own(q: Vector3, cy: float, sgn: float) -> bool:
	if not _cut_19b17d_11:
		_cut_19b17d_11 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_own")
	var _cut: bool
	return _cut
var _sq: = {}
var _sq_n: = -1
var _sq_e: = -1
const SQ: = 12.0
const SQ_EDGE: = 2.6
func _squares(tn) -> void :
	if not _cut_19b17d_12:
		_cut_19b17d_12 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_squares")
func _where(u: CampaignUnit) -> Vector3:
	if not _cut_19b17d_13:
		_cut_19b17d_13 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_where")
	var _cut: Vector3
	return _cut
const SPREAD: = 60.0
const BODY_R: = 45.0
static var main_body_on: bool = not UserArgs.args.has("--oldunitcentre")
static func _main_body(pts: Array[Vector3]) -> Vector3:
	if not _cut_19b17d_14:
		_cut_19b17d_14 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_main_body")
	var _cut: Vector3
	return _cut
func _want(u: CampaignUnit, at: Vector3, sq) -> Dictionary:
	if not _cut_19b17d_15:
		_cut_19b17d_15 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_want")
	var _cut: Dictionary
	return _cut
func _road_window(u: CampaignUnit, at: Vector3, sq = null) -> Dictionary:
	if not _cut_19b17d_16:
		_cut_19b17d_16 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_road_window")
	var _cut: Dictionary
	return _cut
var marches_on: = 0
func _march_over(u: CampaignUnit, sq) -> bool:
	if not _cut_19b17d_17:
		_cut_19b17d_17 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_march_over")
	var _cut: bool
	return _cut
const LEG_PAD: = 60.0
static var leg_square_on: bool = not UserArgs.args.has("--oldlegsquare")
func _leg(at: Vector3, gl: Vector3) -> Vector3:
	if not _cut_19b17d_18:
		_cut_19b17d_18 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_leg")
	var _cut: Vector3
	return _cut
static var dry_leg_on: bool = not UserArgs.args.has("--oldwetleg")
const DRY_STEP: = 8.0
const DRY_PAD: = 4.0
func _dry(at: Vector3, p: Vector3) -> Vector3:
	if not _cut_19b17d_19:
		_cut_19b17d_19 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_dry")
	var _cut: Vector3
	return _cut
var dry_legs: = 0
func _free_to_dig(u: CampaignUnit) -> bool:
	if not _cut_19b17d_20:
		_cut_19b17d_20 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_free_to_dig")
	var _cut: bool
	return _cut
static func _digs(u: CampaignUnit) -> bool:
	if not _cut_19b17d_21:
		_cut_19b17d_21 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_digs")
	var _cut: bool
	return _cut
func _dig_work(u: CampaignUnit, at: Vector3, gate: = true, within: = INF) -> Vector3:
	if not _cut_19b17d_22:
		_cut_19b17d_22 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_dig_work")
	var _cut: Vector3
	return _cut
func _open_work(side: int) -> Array:
	if not _cut_19b17d_23:
		_cut_19b17d_23 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_open_work")
	var _cut: Array
	return _cut
var _open: = {}
var _open_t: = -1
func _near_dug_line(side: int, at: Vector3) -> bool:
	if not _cut_19b17d_24:
		_cut_19b17d_24 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_near_dug_line")
	var _cut: bool
	return _cut
func _holds_dug_line(side: int, at: Vector3) -> bool:
	if not _cut_19b17d_25:
		_cut_19b17d_25 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_holds_dug_line")
	var _cut: bool
	return _cut
static var his_line_on: = not UserArgs.args.has("--nohisline")
const HIS_HOLD_R: = 40.0
static var his_work_on: = not UserArgs.args.has("--nohiswork")
static var his_move_on: = not UserArgs.args.has("--oldhismove")
const HIS_WORK_R: = 30.0
func _his_line(u: CampaignUnit, at: Vector3, sq) -> void :
	if not _cut_19b17d_26:
		_cut_19b17d_26 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_his_line")
static var dig_aboard_off: bool = not UserArgs.args.has("--olddigaboard")
func _any_aboard(u: CampaignUnit) -> bool:
	if not _cut_19b17d_27:
		_cut_19b17d_27 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_any_aboard")
	var _cut: bool
	return _cut
func _near_his_work(side: int, at: Vector3) -> bool:
	if not _cut_19b17d_28:
		_cut_19b17d_28 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_near_his_work")
	var _cut: bool
	return _cut
func _near_his_line(side: int, at: Vector3) -> bool:
	if not _cut_19b17d_29:
		_cut_19b17d_29 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_near_his_line")
	var _cut: bool
	return _cut
func _undig(u: CampaignUnit, sq) -> void :
	if not _cut_19b17d_30:
		_cut_19b17d_30 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_undig")
var digs_sent: = 0
var digs_let_go: = 0
func _nearest_enemy(u: CampaignUnit) -> CampaignUnit:
	if not _cut_19b17d_31:
		_cut_19b17d_31 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_nearest_enemy")
	var _cut: CampaignUnit
	return _cut
func _inside(p: Vector3) -> Vector3:
	if not _cut_19b17d_32:
		_cut_19b17d_32 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_inside")
	var _cut: Vector3
	return _cut
static var player_hand_on: bool = not UserArgs.args.has("--oldmaphand")
func _give(u: CampaignUnit, sq, want: Dictionary) -> void :
	if not _cut_19b17d_33:
		_cut_19b17d_33 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_give")
var _sq_last: = {}
func _sq_handed(sq, want: Dictionary) -> bool:
	if not _cut_19b17d_34:
		_cut_19b17d_34 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_sq_handed")
	var _cut: bool
	return _cut
func _cmd_at(sq, own: Vector3) -> Vector3:
	if not _cut_19b17d_35:
		_cut_19b17d_35 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_cmd_at")
	var _cut: Vector3
	return _cut
func _mirror(u: CampaignUnit, sq) -> void :
	if not _cut_19b17d_36:
		_cut_19b17d_36 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_mirror")
func hand(u: CampaignUnit) -> void :
	if not _cut_19b17d_37:
		_cut_19b17d_37 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:hand")
func on_record(u: CampaignUnit, sq) -> bool:
	if not _cut_19b17d_38:
		_cut_19b17d_38 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:on_record")
	var _cut: bool
	return _cut
func _follow(u: CampaignUnit, at: Vector3, sq) -> void :
	if not _cut_19b17d_39:
		_cut_19b17d_39 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_follow")
static func sent_to(v, go: Vector3) -> Array:
	if not _cut_19b17d_40:
		_cut_19b17d_40 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:sent_to")
	var _cut: Array
	return _cut
func conducted(u: CampaignUnit, at: Vector3, fos = null, hull_to: = {}) -> void :
	if not _cut_19b17d_41:
		_cut_19b17d_41 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:conducted")
func _note_rearm(u: CampaignUnit) -> void :
	if not _cut_19b17d_42:
		_cut_19b17d_42 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_note_rearm")
var rearm_noted: = 0
static var rearm_note: = not UserArgs.args.has("--oldrearmnote")
func _taken_over(u: CampaignUnit, sq) -> bool:
	if not _cut_19b17d_43:
		_cut_19b17d_43 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_taken_over")
	var _cut: bool
	return _cut
func _hulls_taken_over(u: CampaignUnit) -> bool:
	if not _cut_19b17d_44:
		_cut_19b17d_44 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_hulls_taken_over")
	var _cut: bool
	return _cut
func _hulls_stopped_short(u: CampaignUnit, at: Vector3, had: Dictionary) -> bool:
	if not _cut_19b17d_45:
		_cut_19b17d_45 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_hulls_stopped_short")
	var _cut: bool
	return _cut
const REHANDS_MAX: = 3
static var old_stale_goal: = UserArgs.args.has("--oldstalegoal")
static var stale_goals_ended: = 0
func _end_stale(u: CampaignUnit) -> void :
	if not _cut_19b17d_46:
		_cut_19b17d_46 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_end_stale")
func _at_leader(sq) -> bool:
	if not _cut_19b17d_47:
		_cut_19b17d_47 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_at_leader")
	var _cut: bool
	return _cut
func _in_hand(u: CampaignUnit, sq) -> bool:
	if not _cut_19b17d_48:
		_cut_19b17d_48 = true
		print("[demo-cut] res://scripts/modes/campaign_live.gd:_in_hand")
	var _cut: bool
	return _cut
