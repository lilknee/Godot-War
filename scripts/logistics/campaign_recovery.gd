class_name CampaignRecovery
extends CampaignSystem


static var _cut_fe3c18_1: bool = false
static var _cut_fe3c18_2: bool = false
static var _cut_fe3c18_3: bool = false
static var _cut_fe3c18_4: bool = false
static var _cut_fe3c18_5: bool = false
static var _cut_fe3c18_6: bool = false
static var _cut_fe3c18_7: bool = false
static var _cut_fe3c18_8: bool = false
static var _cut_fe3c18_9: bool = false
static var _cut_fe3c18_10: bool = false
static var _cut_fe3c18_11: bool = false
static var _cut_fe3c18_12: bool = false
static var _cut_fe3c18_13: bool = false
static var _cut_fe3c18_14: bool = false
static var _cut_fe3c18_15: bool = false
static var _cut_fe3c18_16: bool = false
static var _cut_fe3c18_17: bool = false
static var _cut_fe3c18_18: bool = false
static var _cut_fe3c18_19: bool = false
static var _cut_fe3c18_20: bool = false
static var _cut_fe3c18_21: bool = false
static var _cut_fe3c18_22: bool = false
static var _cut_fe3c18_23: bool = false
static var _cut_fe3c18_24: bool = false
static var _cut_fe3c18_25: bool = false
static var _cut_fe3c18_26: bool = false
static var _cut_fe3c18_27: bool = false
static var _cut_fe3c18_28: bool = false
static var _cut_fe3c18_29: bool = false
static var _cut_fe3c18_30: bool = false
static var _cut_fe3c18_31: bool = false
static var _cut_fe3c18_32: bool = false
const EVERY: = 10.0
const PLACE_EVERY: = 60.0
const KEPT: = 300
const AT: = 40.0
var wrecks: Array = []
var _next: = 1
var errands: = {}
var lorries: = {}
var captured_units: = {}
var _unscar: Array = []
var towed: = [0, 0]
var repaired: = [0, 0]
var captured: = [0, 0]
var _acc: = 0.0
var _place_t: = [PLACE_EVERY * 0.5, PLACE_EVERY]
var _dirty: = true
var _far: = 3000.0
var _keep: = 250.0
var _hook: = 120.0
var _repair: = 3600.0
var _tow: = 0.6
var _lorry_r: = 2500.0
var _lorry_tow: = 0.5
func _init() -> void :
	if not _cut_fe3c18_1:
		_cut_fe3c18_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_init")
func setup(w: CampaignWar) -> void :
	if not _cut_fe3c18_2:
		_cut_fe3c18_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:setup")
func knocked_out(u: CampaignUnit, hull: Dictionary) -> void :
	if not _cut_fe3c18_3:
		_cut_fe3c18_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:knocked_out")
func lorry_down(side: int, at: Vector2) -> void :
	if not _cut_fe3c18_4:
		_cut_fe3c18_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:lorry_down")
func _add(side: int, def: String, kind: int, at: Vector2, face: float, scar: int) -> Dictionary:
	if not _cut_fe3c18_5:
		_cut_fe3c18_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_add")
	var _cut: Dictionary
	return _cut
func wreck(id: int) -> Dictionary:
	if not _cut_fe3c18_6:
		_cut_fe3c18_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:wreck")
	var _cut: Dictionary
	return _cut
func _claimed(id: int) -> bool:
	if not _cut_fe3c18_7:
		_cut_fe3c18_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_claimed")
	var _cut: bool
	return _cut
func between_steps(c) -> void :
	if not _cut_fe3c18_8:
		_cut_fe3c18_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:between_steps")
func fold(c, s: int) -> void :
	if not _cut_fe3c18_9:
		_cut_fe3c18_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:fold")
func _battle_hulls(c, s: int) -> Array:
	if not _cut_fe3c18_10:
		_cut_fe3c18_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_battle_hulls")
	var _cut: Array
	return _cut
func save_view(c, s: int) -> Dictionary:
	if not _cut_fe3c18_11:
		_cut_fe3c18_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:save_view")
	var _cut: Dictionary
	return _cut
func step(dt: float) -> void :
	if not _cut_fe3c18_12:
		_cut_fe3c18_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:step")
func _place(side: int) -> void :
	if not _cut_fe3c18_13:
		_cut_fe3c18_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_place")
func _errands(dt: float) -> void :
	if not _cut_fe3c18_14:
		_cut_fe3c18_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_errands")
func _hooked(u: CampaignUnit, e: Dictionary, wr: Dictionary) -> void :
	if not _cut_fe3c18_15:
		_cut_fe3c18_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_hooked")
func _send_lorry(side: int) -> void :
	if not _cut_fe3c18_16:
		_cut_fe3c18_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_send_lorry")
func _lorries_out(dt: float) -> void :
	if not _cut_fe3c18_17:
		_cut_fe3c18_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_lorries_out")
func _in_battle(wr: Dictionary) -> bool:
	if not _cut_fe3c18_18:
		_cut_fe3c18_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_in_battle")
	var _cut: bool
	return _cut
func _off_the_ground(wr: Dictionary) -> void :
	if not _cut_fe3c18_19:
		_cut_fe3c18_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_off_the_ground")
func _tow_to(u: CampaignUnit, to: Vector2) -> void :
	if not _cut_fe3c18_20:
		_cut_fe3c18_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_tow_to")
func _in_shop(u: CampaignUnit, wr: Dictionary, f: Dictionary) -> void :
	if not _cut_fe3c18_21:
		_cut_fe3c18_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_in_shop")
func _shop(side: int, wr: Dictionary, f: Dictionary, who: String) -> void :
	if not _cut_fe3c18_22:
		_cut_fe3c18_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_shop")
func _drop(id: int, u: CampaignUnit, wr: Dictionary) -> void :
	if not _cut_fe3c18_23:
		_cut_fe3c18_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_drop")
func _let_go(u: CampaignUnit) -> void :
	if not _cut_fe3c18_24:
		_cut_fe3c18_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_let_go")
func _workshops() -> void :
	if not _cut_fe3c18_25:
		_cut_fe3c18_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_workshops")
static func needs(w: CampaignWar, side: int) -> int:
	if not _cut_fe3c18_26:
		_cut_fe3c18_26 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:needs")
	var _cut: int
	return _cut
func _hull_word(kind: int) -> String:
	if not _cut_fe3c18_27:
		_cut_fe3c18_27 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_hull_word")
	var _cut: String
	return _cut
func _where(p: Vector2) -> String:
	if not _cut_fe3c18_28:
		_cut_fe3c18_28 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:_where")
	var _cut: String
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_fe3c18_29:
		_cut_fe3c18_29 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:publish")
func save() -> Dictionary:
	if not _cut_fe3c18_30:
		_cut_fe3c18_30 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_fe3c18_31:
		_cut_fe3c18_31 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_fe3c18_32:
		_cut_fe3c18_32 = true
		print("[demo-cut] res://scripts/logistics/campaign_recovery.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
