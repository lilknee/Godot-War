class_name CampaignRivers
extends CampaignSystem


static var _cut_9f2bf5_1: bool = false
static var _cut_9f2bf5_2: bool = false
static var _cut_9f2bf5_3: bool = false
static var _cut_9f2bf5_4: bool = false
static var _cut_9f2bf5_5: bool = false
static var _cut_9f2bf5_6: bool = false
static var _cut_9f2bf5_7: bool = false
static var _cut_9f2bf5_8: bool = false
static var _cut_9f2bf5_9: bool = false
static var _cut_9f2bf5_10: bool = false
static var _cut_9f2bf5_11: bool = false
static var _cut_9f2bf5_12: bool = false
static var _cut_9f2bf5_13: bool = false
static var _cut_9f2bf5_14: bool = false
static var _cut_9f2bf5_15: bool = false
static var _cut_9f2bf5_16: bool = false
static var _cut_9f2bf5_17: bool = false
static var _cut_9f2bf5_18: bool = false
static var _cut_9f2bf5_19: bool = false
static var _cut_9f2bf5_20: bool = false
static var _cut_9f2bf5_21: bool = false
static var _cut_9f2bf5_22: bool = false
static var _cut_9f2bf5_23: bool = false
static var _cut_9f2bf5_24: bool = false
static var _cut_9f2bf5_25: bool = false
static var _cut_9f2bf5_26: bool = false
static var _cut_9f2bf5_27: bool = false
const BORDER: = preload("res://scripts/modes/campaign_border.gd")
const ON_BRIDGE: = 45.0
const APPROACH: = 55.0
const BLOW_NEAR: = 700.0
const MEND_NEAR: = 260.0
const MEND_SECONDS: = 2400.0
const THREAT_R: = 750.0
const SEEN_S: = 180.0
const KEEP_R: = 1200.0
const THINK: = 15.0
var blown: = {}
var mending: = {}
var _xr: Array = []
var _think_t: = - INF
var _said: = {}
var _clear: = {}
var _built_bridges: Array = []
var _built_sector: = -1
var _whole_at_wake: Array = []
func _init() -> void :
	if not _cut_9f2bf5_1:
		_cut_9f2bf5_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:_init")
func setup(w: CampaignWar) -> void :
	if not _cut_9f2bf5_2:
		_cut_9f2bf5_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:setup")
func standing(i: int) -> bool:
	if not _cut_9f2bf5_3:
		_cut_9f2bf5_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:standing")
	var _cut: bool
	return _cut
func aim(u: CampaignUnit, want: Vector2) -> Vector2:
	if not _cut_9f2bf5_4:
		_cut_9f2bf5_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:aim")
	var _cut: Vector2
	return _cut
func _crossing(a: Vector2, b: Vector2) -> Dictionary:
	if not _cut_9f2bf5_5:
		_cut_9f2bf5_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:_crossing")
	var _cut: Dictionary
	return _cut
func _bridge_near(p: Vector2, r: float) -> int:
	if not _cut_9f2bf5_6:
		_cut_9f2bf5_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:_bridge_near")
	var _cut: int
	return _cut
func _best_bridge(ri: int, a: Vector2, b: Vector2) -> int:
	if not _cut_9f2bf5_7:
		_cut_9f2bf5_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:_best_bridge")
	var _cut: int
	return _cut
func route_cut(r: PackedVector2Array) -> bool:
	if not _cut_9f2bf5_8:
		_cut_9f2bf5_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:route_cut")
	var _cut: bool
	return _cut
func order(side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_9f2bf5_9:
		_cut_9f2bf5_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:order")
	var _cut: Variant
	return _cut
func blow(i: int, side: = -1) -> void :
	if not _cut_9f2bf5_10:
		_cut_9f2bf5_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:blow")
func _name(i: int) -> String:
	if not _cut_9f2bf5_11:
		_cut_9f2bf5_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:_name")
	var _cut: String
	return _cut
func _engineers(side: int, at: Vector2, r: float) -> CampaignUnit:
	if not _cut_9f2bf5_12:
		_cut_9f2bf5_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:_engineers")
	var _cut: CampaignUnit
	return _cut
func step(dt: float) -> void :
	if not _cut_9f2bf5_13:
		_cut_9f2bf5_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:step")
func _think(side: int) -> void :
	if not _cut_9f2bf5_14:
		_cut_9f2bf5_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:_think")
static func prepare(c, s: int) -> void :
	if not _cut_9f2bf5_15:
		_cut_9f2bf5_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:prepare")
static func clear_next() -> void :
	if not _cut_9f2bf5_16:
		_cut_9f2bf5_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:clear_next")
func _prepare(s: int) -> void :
	if not _cut_9f2bf5_17:
		_cut_9f2bf5_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:_prepare")
func wake(c, s: int) -> void :
	if not _cut_9f2bf5_18:
		_cut_9f2bf5_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:wake")
static func _drop(bn) -> void :
	if not _cut_9f2bf5_19:
		_cut_9f2bf5_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:_drop")
func fold(c, s: int) -> void :
	if not _cut_9f2bf5_20:
		_cut_9f2bf5_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:fold")
func _down_in_battle(c, s: int) -> Array:
	if not _cut_9f2bf5_21:
		_cut_9f2bf5_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:_down_in_battle")
	var _cut: Array
	return _cut
static func passable(bn) -> bool:
	if not _cut_9f2bf5_22:
		_cut_9f2bf5_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:passable")
	var _cut: bool
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_9f2bf5_23:
		_cut_9f2bf5_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:publish")
func save() -> Dictionary:
	if not _cut_9f2bf5_24:
		_cut_9f2bf5_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:save")
	var _cut: Dictionary
	return _cut
func save_view(c, s: int) -> Dictionary:
	if not _cut_9f2bf5_25:
		_cut_9f2bf5_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:save_view")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_9f2bf5_26:
		_cut_9f2bf5_26 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_9f2bf5_27:
		_cut_9f2bf5_27 = true
		print("[demo-cut] res://scripts/logistics/campaign_rivers.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
