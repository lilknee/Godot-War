class_name CampaignMorale
extends CampaignSystem


static var _cut_4fd7f0_1: bool = false
static var _cut_4fd7f0_2: bool = false
static var _cut_4fd7f0_3: bool = false
static var _cut_4fd7f0_4: bool = false
static var _cut_4fd7f0_5: bool = false
static var _cut_4fd7f0_6: bool = false
static var _cut_4fd7f0_7: bool = false
static var _cut_4fd7f0_8: bool = false
static var _cut_4fd7f0_9: bool = false
static var _cut_4fd7f0_10: bool = false
static var _cut_4fd7f0_11: bool = false
static var _cut_4fd7f0_12: bool = false
static var _cut_4fd7f0_13: bool = false
static var _cut_4fd7f0_14: bool = false
static var _cut_4fd7f0_15: bool = false
static var _cut_4fd7f0_16: bool = false
static var _cut_4fd7f0_17: bool = false
static var _cut_4fd7f0_18: bool = false
static var _cut_4fd7f0_19: bool = false
static var _cut_4fd7f0_20: bool = false
static var _cut_4fd7f0_21: bool = false
static var _cut_4fd7f0_22: bool = false
static var _cut_4fd7f0_23: bool = false
static var _cut_4fd7f0_24: bool = false
static var _cut_4fd7f0_25: bool = false
static var _cut_4fd7f0_26: bool = false
static var _cut_4fd7f0_27: bool = false
static var _cut_4fd7f0_28: bool = false
static var _cut_4fd7f0_29: bool = false
static var _cut_4fd7f0_30: bool = false
static var _cut_4fd7f0_31: bool = false
static var _cut_4fd7f0_32: bool = false
const BREAK_AT: = 0.2
const RALLY_AT: = 0.45
const CONTACT: = 45.0
const PINNED: = 0.15
const PINNED_CLOSE: = 15.0
const GIVE_UP_R: = 160.0
const HELD: = 0.6
const RUN_MAX: = 4200.0
const SAFE_R: = 700.0
const PATH_STEP: = 80.0
const PATH_ENEMY_R: = 110.0
const PATH_FREE: = 120.0
const BACK_RUNS: = [900.0, 550.0]
const BACK_SPREAD: = 0.6
const BACK_SAFE_R: = 420.0
const KNOWN_FRESH: = 600.0
const CLEAR_R: = 600.0
const QUIET: = 60.0
const ARRIVED: = 60.0
const REPLAN: = 30.0
const RUNNING_RECOVERY: = 0.5
const DRY: = 0.12
const DRY_LOSS: = 0.0015
const FILLED: = 0.25
const FILLED_GAIN: = 0.08
const CUT_CAP: = 0.15
const CAP_BASE: = 0.45
const CAP_WILL: = 0.65
const WILL_BROKEN: = 0.002
const WILL_SURRENDER: = 0.012
const WILL_TAKEN: = 0.006
const LOOK: = 4.0
const CANDIDATES: = 6
const GAVE_SHOWN: = 1200.0
var broken: = {}
var folded_t: = {}
const FOLD_GRACE: = 120.0
var _last: = {}
var _acc: = 0.0
var _sweep: = 0
var _caps: = [1.0, 1.0]
var _reach: = 900.0
var gave: Array = []
var broke_n: = [0, 0]
var us: = {"look": 0, "safe": 0, "safe_n": 0}
var rallied_n: = [0, 0]
var surrendered_n: = [0, 0]
var men_taken: = [0, 0]
func _init() -> void :
	if not _cut_4fd7f0_1:
		_cut_4fd7f0_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_init")
func cap(side: int) -> float:
	if not _cut_4fd7f0_2:
		_cut_4fd7f0_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:cap")
	var _cut: float
	return _cut
func is_broken(u: CampaignUnit) -> bool:
	if not _cut_4fd7f0_3:
		_cut_4fd7f0_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:is_broken")
	var _cut: bool
	return _cut
func rally_of(u: CampaignUnit) -> Vector2:
	if not _cut_4fd7f0_4:
		_cut_4fd7f0_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:rally_of")
	var _cut: Vector2
	return _cut
func step(dt: float) -> void :
	if not _cut_4fd7f0_5:
		_cut_4fd7f0_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:step")
func _in_contact(u: CampaignUnit) -> bool:
	if not _cut_4fd7f0_6:
		_cut_4fd7f0_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_in_contact")
	var _cut: bool
	return _cut
func _pinned(u: CampaignUnit) -> bool:
	if not _cut_4fd7f0_7:
		_cut_4fd7f0_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_pinned")
	var _cut: bool
	return _cut
func _heart(u: CampaignUnit, span: float, last: Vector2) -> void :
	if not _cut_4fd7f0_8:
		_cut_4fd7f0_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_heart")
func _break(u: CampaignUnit) -> void :
	if not _cut_4fd7f0_9:
		_cut_4fd7f0_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_break")
func _at_bay(u: CampaignUnit) -> void :
	if not _cut_4fd7f0_10:
		_cut_4fd7f0_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_at_bay")
func _while_broken(u: CampaignUnit) -> void :
	if not _cut_4fd7f0_11:
		_cut_4fd7f0_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_while_broken")
func _rally(u: CampaignUnit) -> void :
	if not _cut_4fd7f0_12:
		_cut_4fd7f0_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_rally")
func _surrender(u: CampaignUnit) -> void :
	if not _cut_4fd7f0_13:
		_cut_4fd7f0_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_surrender")
func _captor_of(u: CampaignUnit) -> CampaignUnit:
	if not _cut_4fd7f0_14:
		_cut_4fd7f0_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_captor_of")
	var _cut: CampaignUnit
	return _cut
func _nudge(side: int, k: float, why: String) -> void :
	if not _cut_4fd7f0_15:
		_cut_4fd7f0_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_nudge")
func _enemy_on(u: CampaignUnit) -> bool:
	if not _cut_4fd7f0_16:
		_cut_4fd7f0_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_enemy_on")
	var _cut: bool
	return _cut
func _clear_of(u: CampaignUnit, r: float) -> bool:
	if not _cut_4fd7f0_17:
		_cut_4fd7f0_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_clear_of")
	var _cut: bool
	return _cut
func _known_near(side: int, at: Vector2, r: float) -> bool:
	if not _cut_4fd7f0_18:
		_cut_4fd7f0_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_known_near")
	var _cut: bool
	return _cut
func _nearest_known(u: CampaignUnit) -> Vector2:
	if not _cut_4fd7f0_19:
		_cut_4fd7f0_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_nearest_known")
	var _cut: Vector2
	return _cut
func safe_point(u: CampaignUnit) -> Vector2:
	if not _cut_4fd7f0_20:
		_cut_4fd7f0_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:safe_point")
	var _cut: Vector2
	return _cut
func _safe_point(u: CampaignUnit) -> Vector2:
	if not _cut_4fd7f0_21:
		_cut_4fd7f0_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_safe_point")
	var _cut: Vector2
	return _cut
func _way_clear(u: CampaignUnit, to: Vector2, sgn: float) -> bool:
	if not _cut_4fd7f0_22:
		_cut_4fd7f0_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_way_clear")
	var _cut: bool
	return _cut
func _sector_name(p: Vector2) -> String:
	if not _cut_4fd7f0_23:
		_cut_4fd7f0_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_sector_name")
	var _cut: String
	return _cut
func _forget() -> void :
	if not _cut_4fd7f0_24:
		_cut_4fd7f0_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:_forget")
func order(_side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_4fd7f0_25:
		_cut_4fd7f0_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:order")
	var _cut: Variant
	return _cut
var battle: CampaignMoraleLive = null
func wake(c, s: int) -> void :
	if not _cut_4fd7f0_26:
		_cut_4fd7f0_26 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:wake")
func live(c, delta: float) -> void :
	if not _cut_4fd7f0_27:
		_cut_4fd7f0_27 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:live")
func fold(c, s: int) -> void :
	if not _cut_4fd7f0_28:
		_cut_4fd7f0_28 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:fold")
func publish(snap: Dictionary) -> void :
	if not _cut_4fd7f0_29:
		_cut_4fd7f0_29 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:publish")
func save() -> Dictionary:
	if not _cut_4fd7f0_30:
		_cut_4fd7f0_30 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_4fd7f0_31:
		_cut_4fd7f0_31 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_4fd7f0_32:
		_cut_4fd7f0_32 = true
		print("[demo-cut] res://scripts/logistics/campaign_morale.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
