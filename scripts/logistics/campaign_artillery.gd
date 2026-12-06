class_name CampaignArtillery
extends CampaignSystem


static var _cut_628894_1: bool = false
static var _cut_628894_2: bool = false
static var _cut_628894_3: bool = false
static var _cut_628894_4: bool = false
static var _cut_628894_5: bool = false
static var _cut_628894_6: bool = false
static var _cut_628894_7: bool = false
static var _cut_628894_8: bool = false
static var _cut_628894_9: bool = false
static var _cut_628894_10: bool = false
static var _cut_628894_11: bool = false
static var _cut_628894_12: bool = false
static var _cut_628894_13: bool = false
static var _cut_628894_14: bool = false
static var _cut_628894_15: bool = false
static var _cut_628894_16: bool = false
static var _cut_628894_17: bool = false
static var _cut_628894_18: bool = false
static var _cut_628894_19: bool = false
static var _cut_628894_20: bool = false
static var _cut_628894_21: bool = false
static var _cut_628894_22: bool = false
static var _cut_628894_23: bool = false
static var _cut_628894_24: bool = false
static var _cut_628894_25: bool = false
static var _cut_628894_26: bool = false
static var _cut_628894_27: bool = false
static var _cut_628894_28: bool = false
static var _cut_628894_29: bool = false
static var _cut_628894_30: bool = false
static var _cut_628894_31: bool = false
static var _cut_628894_32: bool = false
static var _cut_628894_33: bool = false
static var _cut_628894_34: bool = false
static var _cut_628894_35: bool = false
static var _cut_628894_36: bool = false
static var _cut_628894_37: bool = false
static var _cut_628894_38: bool = false
static var _cut_628894_39: bool = false
static var _cut_628894_40: bool = false
static var _cut_628894_41: bool = false
static var _cut_628894_42: bool = false
static var _cut_628894_43: bool = false
static var _cut_628894_44: bool = false
static var _cut_628894_45: bool = false
static var _cut_628894_46: bool = false
static var _cut_628894_47: bool = false
static var _cut_628894_48: bool = false
static var _cut_628894_49: bool = false
static var _cut_628894_50: bool = false
static var _cut_628894_51: bool = false
static var _cut_628894_52: bool = false
const LAY: = 8.0
const SHEAF_LO: = 15.0
const SHEAF_HI: = 250.0
const UP_MARGIN: = 0.9
const UP_NEAREST: = 0.2
const LOST_AFTER: = 150.0
const AI_EVERY: = 20.0
const BURST_REACH: = 1.5
const SUPP_K: = 1.6
const SECTION: = 8.0
const INF_MIX: = {RtsEstimator.Role.INF: 8}
const LIVE_EVERY: = 0.5
const CROWD_N: = 3
const CROWD_R: = 300.0
var _landings: Array = []
var _ranged: = {}
var _ai_t: = [AI_EVERY * 0.3, AI_EVERY * 0.8]
var _live_t: = 0.0
var _synced: = {}
var _rack: = {}
var volleys: = 0
var fired_by: = {}
var landed: = 0
var hurt_done: = 0.0
var hull_hurt_done: = 0.0
var ai_aims: = 0
var live_in: = 0
var live_out: = 0
var _arcs: = {}
static var arc_by_round: = not UserArgs.args.has("--oldlivearc")
static var his_fire_on: = not UserArgs.args.has("--oldfiremission")
static var standing_on: = not UserArgs.args.has("--nostandingfire")
static var wait_on: = not UserArgs.args.has("--oldfreefire")
var will: = [false, false, false, false, false, false]
var own: = [false, false, false, false, false, false]
var _sup: = [false, false]
var _salvo_seen: = {}
var _live_c = null
const ARC_WAIT_MS: = 90000
var arcs_drawn: = 0
func _init() -> void :
	if not _cut_628894_1:
		_cut_628894_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_init")
func order(side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_628894_2:
		_cut_628894_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:order")
	var _cut: Variant
	return _cut
func aim(u: CampaignUnit, side: int, at: Vector2, target: = -1, player: = false, seen: = false) -> String:
	if not _cut_628894_3:
		_cut_628894_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:aim")
	var _cut: String
	return _cut
func _known_at(side: int, b: CampaignUnit) -> Vector2:
	if not _cut_628894_4:
		_cut_628894_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_known_at")
	var _cut: Vector2
	return _cut
static func mission_volleys(u: CampaignUnit) -> int:
	if not _cut_628894_5:
		_cut_628894_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:mission_volleys")
	var _cut: int
	return _cut
static func firing_spot(w: CampaignWar, u: CampaignUnit, at: Vector2) -> Vector2:
	if not _cut_628894_6:
		_cut_628894_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:firing_spot")
	var _cut: Vector2
	return _cut
static func own_ground(w: CampaignWar, side: int, p: Vector2) -> bool:
	if not _cut_628894_7:
		_cut_628894_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:own_ground")
	var _cut: bool
	return _cut
func at_will(side: int, force: = 0) -> bool:
	if not _cut_628894_8:
		_cut_628894_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:at_will")
	var _cut: bool
	return _cut
func wills_of(side: int) -> Array:
	if not _cut_628894_9:
		_cut_628894_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:wills_of")
	var _cut: Array
	return _cut
func set_will(side: int, force: int, on: bool, quiet: = false) -> String:
	if not _cut_628894_10:
		_cut_628894_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:set_will")
	var _cut: String
	return _cut
func _human(side: int) -> bool:
	if not _cut_628894_11:
		_cut_628894_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_human")
	var _cut: bool
	return _cut
func _slot(side: int, force: int) -> int:
	if not _cut_628894_12:
		_cut_628894_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_slot")
	var _cut: int
	return _cut
func _supreme_looks() -> void :
	if not _cut_628894_13:
		_cut_628894_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_supreme_looks")
func _tell_battle() -> void :
	if not _cut_628894_14:
		_cut_628894_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_tell_battle")
func step(dt: float) -> void :
	if not _cut_628894_15:
		_cut_628894_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:step")
func _tick(u: CampaignUnit) -> void :
	if not _cut_628894_16:
		_cut_628894_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_tick")
func aim_point(u: CampaignUnit) -> Vector2:
	if not _cut_628894_17:
		_cut_628894_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:aim_point")
	var _cut: Vector2
	return _cut
static var old_aim_seen: = UserArgs.args.has("--oldaimseen")
const SEEN_NOW_S: = 5.0
func seen_now(side: int, b: CampaignUnit) -> bool:
	if not _cut_628894_18:
		_cut_628894_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:seen_now")
	var _cut: bool
	return _cut
func _follow(u: CampaignUnit, at: Vector2) -> void :
	if not _cut_628894_19:
		_cut_628894_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_follow")
func volley(u: CampaignUnit, at: Vector2) -> void :
	if not _cut_628894_20:
		_cut_628894_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:volley")
func landing(u: CampaignUnit, at: Vector2, n: int, t: float) -> Dictionary:
	if not _cut_628894_21:
		_cut_628894_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:landing")
	var _cut: Dictionary
	return _cut
func add_landing(u: CampaignUnit, at: Vector2, n: int, t: float) -> void :
	if not _cut_628894_22:
		_cut_628894_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:add_landing")
func _aim_key(u: CampaignUnit) -> String:
	if not _cut_628894_23:
		_cut_628894_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_aim_key")
	var _cut: String
	return _cut
static func rounds_word(u: CampaignUnit) -> String:
	if not _cut_628894_24:
		_cut_628894_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:rounds_word")
	var _cut: String
	return _cut
func _land_due() -> void :
	if not _cut_628894_25:
		_cut_628894_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_land_due")
func _land(l: Dictionary) -> void :
	if not _cut_628894_26:
		_cut_628894_26 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_land")
static func hull_share(am: Dictionary, b: CampaignUnit) -> float:
	if not _cut_628894_27:
		_cut_628894_27 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:hull_share")
	var _cut: float
	return _cut
func _say(u: CampaignUnit, text: String) -> void :
	if not _cut_628894_28:
		_cut_628894_28 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_say")
func ai_fire(side: int) -> void :
	if not _cut_628894_29:
		_cut_628894_29 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:ai_fire")
static var dump_fire: = not UserArgs.args.has("--nodumpfire")
const DUMP_ROUNDS: = 8.0
func _ai_dump(u: CampaignUnit, side: int, picks: Dictionary, dp) -> Dictionary:
	if not _cut_628894_30:
		_cut_628894_30 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_ai_dump")
	var _cut: Dictionary
	return _cut
func _seen_of(side: int) -> Array:
	if not _cut_628894_31:
		_cut_628894_31 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_seen_of")
	var _cut: Array
	return _cut
func _ai_target(u: CampaignUnit, assault_only: bool, picks: Dictionary, seen: Array) -> Dictionary:
	if not _cut_628894_32:
		_cut_628894_32 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_ai_target")
	var _cut: Dictionary
	return _cut
func wake(c, _s: int) -> void :
	if not _cut_628894_33:
		_cut_628894_33 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:wake")
func _load_racks(c, u: CampaignUnit) -> void :
	if not _cut_628894_34:
		_cut_628894_34 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_load_racks")
func _pool(c, u: CampaignUnit) -> int:
	if not _cut_628894_35:
		_cut_628894_35 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_pool")
	var _cut: int
	return _cut
func _top_up(c, u: CampaignUnit, gl: GradLauncher) -> void :
	if not _cut_628894_36:
		_cut_628894_36 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_top_up")
func _read_rounds(c, u: CampaignUnit) -> void :
	if not _cut_628894_37:
		_cut_628894_37 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_read_rounds")
func fold(c, _s: int) -> void :
	if not _cut_628894_38:
		_cut_628894_38 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:fold")
func live(c, delta: float) -> void :
	if not _cut_628894_39:
		_cut_628894_39 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:live")
func _fire_live(c, u: CampaignUnit, at: Vector2, out: bool, whole: = false) -> int:
	if not _cut_628894_40:
		_cut_628894_40 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_fire_live")
	var _cut: int
	return _cut
func _watch_salvos(c, u: CampaignUnit, note_only: = false) -> void :
	if not _cut_628894_41:
		_cut_628894_41 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_watch_salvos")
func _let_go(u: CampaignUnit) -> void :
	if not _cut_628894_42:
		_cut_628894_42 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_let_go")
func _cease_live(u: CampaignUnit) -> void :
	if not _cut_628894_43:
		_cut_628894_43 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_cease_live")
func _launchers(c, u: CampaignUnit) -> Array:
	if not _cut_628894_44:
		_cut_628894_44 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_launchers")
	var _cut: Array
	return _cut
func _live_refusal(u: CampaignUnit, at: Vector2) -> String:
	if not _cut_628894_45:
		_cut_628894_45 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_live_refusal")
	var _cut: String
	return _cut
func _marks(c, u: CampaignUnit) -> Dictionary:
	if not _cut_628894_46:
		_cut_628894_46 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_marks")
	var _cut: Dictionary
	return _cut
func _draw_live(c) -> void :
	if not _cut_628894_47:
		_cut_628894_47 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_draw_live")
static func _full(l) -> int:
	if not _cut_628894_48:
		_cut_628894_48 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:_full")
	var _cut: int
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_628894_49:
		_cut_628894_49 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:publish")
func save() -> Dictionary:
	if not _cut_628894_50:
		_cut_628894_50 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_628894_51:
		_cut_628894_51 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_628894_52:
		_cut_628894_52 = true
		print("[demo-cut] res://scripts/logistics/campaign_artillery.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
