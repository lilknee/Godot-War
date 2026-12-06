class_name CampaignAir
extends CampaignSystem


static var _cut_a67e2a_1: bool = false
static var _cut_a67e2a_2: bool = false
static var _cut_a67e2a_3: bool = false
static var _cut_a67e2a_4: bool = false
static var _cut_a67e2a_5: bool = false
static var _cut_a67e2a_6: bool = false
static var _cut_a67e2a_7: bool = false
static var _cut_a67e2a_8: bool = false
static var _cut_a67e2a_9: bool = false
static var _cut_a67e2a_10: bool = false
static var _cut_a67e2a_11: bool = false
static var _cut_a67e2a_12: bool = false
static var _cut_a67e2a_13: bool = false
static var _cut_a67e2a_14: bool = false
static var _cut_a67e2a_15: bool = false
static var _cut_a67e2a_16: bool = false
static var _cut_a67e2a_17: bool = false
static var _cut_a67e2a_18: bool = false
static var _cut_a67e2a_19: bool = false
static var _cut_a67e2a_20: bool = false
static var _cut_a67e2a_21: bool = false
static var _cut_a67e2a_22: bool = false
static var _cut_a67e2a_23: bool = false
static var _cut_a67e2a_24: bool = false
static var _cut_a67e2a_25: bool = false
enum Kind{AIRFIELD, STRIP}
const KIND_ID: = ["airfield", "airstrip"]
const KIND_WORD: = ["Airfield", "Strip"]
var fields: Array = []
var strikes: Array = []
var _next_id: = 1
var _strike_n: = 0
var flown: = [0, 0]
var shot_down: = [0, 0]
var fields_lost: = [0, 0]
var strips: = [0, 0]
var aa_scale: = 1.0
func _init() -> void :
	if not _cut_a67e2a_1:
		_cut_a67e2a_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:_init")
func setup(w: CampaignWar) -> void :
	if not _cut_a67e2a_2:
		_cut_a67e2a_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:setup")
func _def(kind: int) -> Dictionary:
	if not _cut_a67e2a_3:
		_cut_a67e2a_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:_def")
	var _cut: Dictionary
	return _cut
func _add(side: int, kind: int, at: Vector2, built: float) -> Dictionary:
	if not _cut_a67e2a_4:
		_cut_a67e2a_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:_add")
	var _cut: Dictionary
	return _cut
func max_sorties(f: Dictionary) -> float:
	if not _cut_a67e2a_5:
		_cut_a67e2a_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:max_sorties")
	var _cut: float
	return _cut
func _works(f: Dictionary) -> bool:
	if not _cut_a67e2a_6:
		_cut_a67e2a_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:_works")
	var _cut: bool
	return _cut
func power(side: int) -> float:
	if not _cut_a67e2a_7:
		_cut_a67e2a_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:power")
	var _cut: float
	return _cut
func priority(side: int) -> float:
	if not _cut_a67e2a_8:
		_cut_a67e2a_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:priority")
	var _cut: float
	return _cut
func loss_chance(side: int) -> float:
	if not _cut_a67e2a_9:
		_cut_a67e2a_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:loss_chance")
	var _cut: float
	return _cut
func sorties_ready(side: int) -> int:
	if not _cut_a67e2a_10:
		_cut_a67e2a_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:sorties_ready")
	var _cut: int
	return _cut
func working(side: int) -> int:
	if not _cut_a67e2a_11:
		_cut_a67e2a_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:working")
	var _cut: int
	return _cut
func building(side: int) -> bool:
	if not _cut_a67e2a_12:
		_cut_a67e2a_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:building")
	var _cut: bool
	return _cut
func step(dt: float) -> void :
	if not _cut_a67e2a_13:
		_cut_a67e2a_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:step")
func _over_target(s: Dictionary) -> void :
	if not _cut_a67e2a_14:
		_cut_a67e2a_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:_over_target")
func live_run(n: int, dropped: int, held: int) -> void :
	if not _cut_a67e2a_15:
		_cut_a67e2a_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:live_run")
static var old_strike: bool = UserArgs.args.has("--oldairstrike")
const SORTIE_COST: = 600.0
var called_off: = [0, 0]
func order(side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_a67e2a_16:
		_cut_a67e2a_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:order")
	var _cut: Variant
	return _cut
func _strike(side: int, args: Dictionary) -> String:
	if not _cut_a67e2a_17:
		_cut_a67e2a_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:_strike")
	var _cut: String
	return _cut
func strip_why_not(side: int, at: Vector2) -> String:
	if not _cut_a67e2a_18:
		_cut_a67e2a_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:strip_why_not")
	var _cut: String
	return _cut
func _lay_strip(side: int, at) -> String:
	if not _cut_a67e2a_19:
		_cut_a67e2a_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:_lay_strip")
	var _cut: String
	return _cut
func strip_sites(side: int) -> Array:
	if not _cut_a67e2a_20:
		_cut_a67e2a_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:strip_sites")
	var _cut: Array
	return _cut
func _where(p: Vector2) -> String:
	if not _cut_a67e2a_21:
		_cut_a67e2a_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:_where")
	var _cut: String
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_a67e2a_22:
		_cut_a67e2a_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:publish")
func save() -> Dictionary:
	if not _cut_a67e2a_23:
		_cut_a67e2a_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_a67e2a_24:
		_cut_a67e2a_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_a67e2a_25:
		_cut_a67e2a_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_air.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
