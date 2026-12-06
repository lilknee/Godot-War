class_name FrontReserve
extends CampaignSystem


static var _cut_512ede_1: bool = false
static var _cut_512ede_2: bool = false
static var _cut_512ede_3: bool = false
static var _cut_512ede_4: bool = false
static var _cut_512ede_5: bool = false
static var _cut_512ede_6: bool = false
static var _cut_512ede_7: bool = false
static var _cut_512ede_8: bool = false
static var _cut_512ede_9: bool = false
static var _cut_512ede_10: bool = false
static var _cut_512ede_11: bool = false
static var _cut_512ede_12: bool = false
static var _cut_512ede_13: bool = false
static var _cut_512ede_14: bool = false
static var _cut_512ede_15: bool = false
static var _cut_512ede_16: bool = false
static var _cut_512ede_17: bool = false
static var _cut_512ede_18: bool = false
static var _cut_512ede_19: bool = false
static var _cut_512ede_20: bool = false
static var _cut_512ede_21: bool = false
static var _cut_512ede_22: bool = false
static var _cut_512ede_23: bool = false
static var _cut_512ede_24: bool = false
static var _cut_512ede_25: bool = false
static var _cut_512ede_26: bool = false
static var on: bool = not UserArgs.args.has("--nofrontreserve")
const OPEN_LORRY: = preload("res://scripts/vehicles/open_lorry.gd")
const ORDERED_SQUAD: = preload("res://scripts/modes/ordered_squad.gd")
const OPEN_LEAD: = 7.0
const SEATS: = 12
const GATE_OUT: = 55.0
const LIVE_MS: = 500
const THERE: = 16.0
const STUCK_S: = 45.0
const HOME_S: = 240.0
const AI_SHORT: = 220.0
var held: Array = [[], []]
var lifts: Array = []
var deployed: = [0, 0]
var lost: = [0, 0]
var _n: = 0
var _live_ms: = 0
var _trucks: = {}
var _way: = {}
func _init() -> void :
	if not _cut_512ede_1:
		_cut_512ede_1 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:_init")
func applies() -> bool:
	if not _cut_512ede_2:
		_cut_512ede_2 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:applies")
	var _cut: bool
	return _cut
static func of(w: CampaignWar) -> FrontReserve:
	if not _cut_512ede_3:
		_cut_512ede_3 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:of")
	var _cut: FrontReserve
	return _cut
static func takes(d: Dictionary) -> bool:
	if not _cut_512ede_4:
		_cut_512ede_4 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:takes")
	var _cut: bool
	return _cut
func add(side: int, def: int, force: int, group: int) -> void :
	if not _cut_512ede_5:
		_cut_512ede_5 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:add")
func weight(side: int, force: = -1) -> float:
	if not _cut_512ede_6:
		_cut_512ede_6 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:weight")
	var _cut: float
	return _cut
func gate(side: int) -> Vector2:
	if not _cut_512ede_7:
		_cut_512ede_7 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:gate")
	var _cut: Vector2
	return _cut
static func gate_on(f: CampaignFront, side: int) -> Vector2:
	if not _cut_512ede_8:
		_cut_512ede_8 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:gate_on")
	var _cut: Vector2
	return _cut
static func _v2(v) -> Vector2:
	if not _cut_512ede_9:
		_cut_512ede_9 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:_v2")
	var _cut: Vector2
	return _cut
func order(side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_512ede_10:
		_cut_512ede_10 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:order")
	var _cut: Variant
	return _cut
func _send(side: int, rows: Array, at: Vector2, player: bool) -> void :
	if not _cut_512ede_11:
		_cut_512ede_11 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:_send")
static func _pack(rows: Array) -> Array:
	if not _cut_512ede_12:
		_cut_512ede_12 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:_pack")
	var _cut: Array
	return _cut
func step(_dt: float) -> void :
	if not _cut_512ede_13:
		_cut_512ede_13 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:step")
func _ai_deploy(side: int) -> void :
	if not _cut_512ede_14:
		_cut_512ede_14 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:_ai_deploy")
func live(c, _delta: float) -> void :
	if not _cut_512ede_15:
		_cut_512ede_15 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:live")
func _men_of(c, L: Dictionary) -> Array:
	if not _cut_512ede_16:
		_cut_512ede_16 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:_men_of")
	var _cut: Array
	return _cut
func _expected(c, L: Dictionary) -> int:
	if not _cut_512ede_17:
		_cut_512ede_17 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:_expected")
	var _cut: int
	return _cut
func _lift(c, L: Dictionary, now: int) -> void :
	if not _cut_512ede_18:
		_cut_512ede_18 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:_lift")
func _raise_lorry(c, L: Dictionary) -> Vehicle:
	if not _cut_512ede_19:
		_cut_512ede_19 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:_raise_lorry")
	var _cut: Vehicle
	return _cut
func _take_off(c, v) -> void :
	if not _cut_512ede_20:
		_cut_512ede_20 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:_take_off")
func _end(L: Dictionary) -> void :
	if not _cut_512ede_21:
		_cut_512ede_21 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:_end")
func fold(c, _s: int) -> void :
	if not _cut_512ede_22:
		_cut_512ede_22 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:fold")
func publish(snap: Dictionary) -> void :
	if not _cut_512ede_23:
		_cut_512ede_23 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:publish")
func save() -> Dictionary:
	if not _cut_512ede_24:
		_cut_512ede_24 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_512ede_25:
		_cut_512ede_25 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_512ede_26:
		_cut_512ede_26 = true
		print("[demo-cut] res://scripts/logistics/front_reserve.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
