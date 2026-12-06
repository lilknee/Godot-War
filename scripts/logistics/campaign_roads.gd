class_name CampaignRoads
extends CampaignSystem


static var _cut_f8e816_1: bool = false
static var _cut_f8e816_2: bool = false
static var _cut_f8e816_3: bool = false
static var _cut_f8e816_4: bool = false
static var _cut_f8e816_5: bool = false
static var _cut_f8e816_6: bool = false
static var _cut_f8e816_7: bool = false
static var _cut_f8e816_8: bool = false
static var _cut_f8e816_9: bool = false
static var _cut_f8e816_10: bool = false
static var _cut_f8e816_11: bool = false
static var _cut_f8e816_12: bool = false
static var _cut_f8e816_13: bool = false
static var _cut_f8e816_14: bool = false
static var _cut_f8e816_15: bool = false
static var _cut_f8e816_16: bool = false
static var _cut_f8e816_17: bool = false
static var _cut_f8e816_18: bool = false
static var _cut_f8e816_19: bool = false
static var _cut_f8e816_20: bool = false
static var _cut_f8e816_21: bool = false
static var _cut_f8e816_22: bool = false
static var _cut_f8e816_23: bool = false
static var _cut_f8e816_24: bool = false
static var _cut_f8e816_25: bool = false
static var _cut_f8e816_26: bool = false
static var _cut_f8e816_27: bool = false
const EVERY: = 10.0
const PLACE_EVERY: = 90.0
const ON_ROAD: = 40.0
const GRID: = 200.0
const MEND_FAR: = 3000.0
const KEEP_FROM_LINE: = 300.0
const IDLE: = 120.0
const ON_ROUTE: = 60.0
var stretches: Array = []
var holes: = PackedInt32Array()
var mend: = PackedFloat32Array()
var worn: Array[int] = []
var errands: = {}
var _fills: Array = []
var filled_n: = [0, 0]
var worst: = 0
var _grid: = {}
var _gw: = 1
var _of_sector: = {}
var _acc: = 0.0
var _place_t: = [PLACE_EVERY * 0.5, PLACE_EVERY]
var _shell_t: = [0.0, 0.0]
var interdicted: = [0, 0]
var _every: = 240.0
var _keep: = 0.7
var _burst_t: = - INF
var _recount: = {}
var _recount_all: = true
var _need_n: = [0, 0]
var _hit: = 16.0
var _slow: = 0.22
var _min: = 0.3
var _mend_r: = 140.0
var _mend_s: = 150.0
func _init() -> void :
	if not _cut_f8e816_1:
		_cut_f8e816_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:_init")
func setup(w: CampaignWar) -> void :
	if not _cut_f8e816_2:
		_cut_f8e816_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:setup")
func _key(p: Vector2) -> int:
	if not _cut_f8e816_3:
		_cut_f8e816_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:_key")
	var _cut: int
	return _cut
func _file(si: int, p: Vector2) -> void :
	if not _cut_f8e816_4:
		_cut_f8e816_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:_file")
func stretch_at(p: Vector2, r: = ON_ROAD) -> int:
	if not _cut_f8e816_5:
		_cut_f8e816_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:stretch_at")
	var _cut: int
	return _cut
func pace_at(p: Vector2) -> float:
	if not _cut_f8e816_6:
		_cut_f8e816_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:pace_at")
	var _cut: float
	return _cut
static func between(c) -> void :
	if not _cut_f8e816_7:
		_cut_f8e816_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:between")
func between_steps(c) -> void :
	if not _cut_f8e816_8:
		_cut_f8e816_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:between_steps")
func _count_bursts(c, counted: Dictionary) -> void :
	if not _cut_f8e816_9:
		_cut_f8e816_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:_count_bursts")
func _count_sector(c, s: int) -> void :
	if not _cut_f8e816_10:
		_cut_f8e816_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:_count_sector")
func _list_worn() -> void :
	if not _cut_f8e816_11:
		_cut_f8e816_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:_list_worn")
func _take_out_filled(c) -> void :
	if not _cut_f8e816_12:
		_cut_f8e816_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:_take_out_filled")
func _crater_on(c, s: int, cr: PackedFloat32Array, st: Array) -> int:
	if not _cut_f8e816_13:
		_cut_f8e816_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:_crater_on")
	var _cut: int
	return _cut
func fold(_c, s: int) -> void :
	if not _cut_f8e816_14:
		_cut_f8e816_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:fold")
func restore(d: Dictionary) -> void :
	if not _cut_f8e816_15:
		_cut_f8e816_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:restore")
func save() -> Dictionary:
	if not _cut_f8e816_16:
		_cut_f8e816_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:save")
	var _cut: Dictionary
	return _cut
func step(dt: float) -> void :
	if not _cut_f8e816_17:
		_cut_f8e816_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:step")
func _mend(dt: float) -> void :
	if not _cut_f8e816_18:
		_cut_f8e816_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:_mend")
func _place(side: int) -> void :
	if not _cut_f8e816_19:
		_cut_f8e816_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:_place")
func _interdict(side: int) -> void :
	if not _cut_f8e816_20:
		_cut_f8e816_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:_interdict")
func _ours(side: int, si: int) -> bool:
	if not _cut_f8e816_21:
		_cut_f8e816_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:_ours")
	var _cut: bool
	return _cut
static func free_engineers(w: CampaignWar, side: int, at: Vector2, far: float) -> CampaignUnit:
	if not _cut_f8e816_22:
		_cut_f8e816_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:free_engineers")
	var _cut: CampaignUnit
	return _cut
func _errands() -> void :
	if not _cut_f8e816_23:
		_cut_f8e816_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:_errands")
static func needs(w: CampaignWar, side: int) -> int:
	if not _cut_f8e816_24:
		_cut_f8e816_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:needs")
	var _cut: int
	return _cut
func _where(p: Vector2) -> String:
	if not _cut_f8e816_25:
		_cut_f8e816_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:_where")
	var _cut: String
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_f8e816_26:
		_cut_f8e816_26 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:publish")
func ai_rows() -> PackedStringArray:
	if not _cut_f8e816_27:
		_cut_f8e816_27 = true
		print("[demo-cut] res://scripts/logistics/campaign_roads.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
