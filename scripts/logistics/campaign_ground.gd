class_name CampaignGround
extends CampaignSystem


static var _cut_7496f9_1: bool = false
static var _cut_7496f9_2: bool = false
static var _cut_7496f9_3: bool = false
static var _cut_7496f9_4: bool = false
static var _cut_7496f9_5: bool = false
static var _cut_7496f9_6: bool = false
static var _cut_7496f9_7: bool = false
static var _cut_7496f9_8: bool = false
static var _cut_7496f9_9: bool = false
static var _cut_7496f9_10: bool = false
static var _cut_7496f9_11: bool = false
static var _cut_7496f9_12: bool = false
static var _cut_7496f9_13: bool = false
static var _cut_7496f9_14: bool = false
static var _cut_7496f9_15: bool = false
static var _cut_7496f9_16: bool = false
static var _cut_7496f9_17: bool = false
static var _cut_7496f9_18: bool = false
static var _cut_7496f9_19: bool = false
static var _cut_7496f9_20: bool = false
static var _cut_7496f9_21: bool = false
static var _cut_7496f9_22: bool = false
static var _cut_7496f9_23: bool = false
static var _cut_7496f9_24: bool = false
const STEP: = 12.0
const CLOSED: = -0.35
var _t: = 0.0
var _share: = PackedFloat32Array()
var conn: Array = [PackedByteArray(), PackedByteArray()]
var via_node: Array = [PackedInt32Array(), PackedInt32Array()]
var via_sector: Array = [PackedInt32Array(), PackedInt32Array()]
var prev: Array = [PackedInt32Array(), PackedInt32Array()]
var rate: = [0.0, 0.0]
var accrued: = [0.0, 0.0]
var paid: = [0.0, 0.0]
var held_n: = [0, 0]
var cut_n: = [0, 0]
var closed_at: Array = [PackedVector2Array(), PackedVector2Array()]
const CUTS_MOST: = 24
const BUCKET_M: = 60.0
var _la: = PackedInt32Array()
var _lb: = PackedInt32Array()
var _lc0: = PackedInt32Array()
var _lc1: = PackedInt32Array()
var _lbr: = PackedInt32Array()
var _llen: = PackedFloat32Array()
var _lcells: = PackedInt32Array()
var _nl0: = PackedInt32Array()
var _nl: = PackedInt32Array()
var _node_sector: = PackedInt32Array()
var _node_cd: = PackedFloat32Array()
var _nbrs: Array = []
var _root: = [-1, -1]
var _read: = false
var _pub: = {}
var _pub_dirty: = true
func _init() -> void :
	if not _cut_7496f9_1:
		_cut_7496f9_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:_init")
func setup(w: CampaignWar) -> void :
	if not _cut_7496f9_2:
		_cut_7496f9_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:setup")
func _weigh() -> void :
	if not _cut_7496f9_3:
		_cut_7496f9_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:_weigh")
func base_k() -> float:
	if not _cut_7496f9_4:
		_cut_7496f9_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:base_k")
	var _cut: float
	return _cut
func pay_k() -> float:
	if not _cut_7496f9_5:
		_cut_7496f9_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:pay_k")
	var _cut: float
	return _cut
func worth_of(side: int, k: int) -> float:
	if not _cut_7496f9_6:
		_cut_7496f9_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:worth_of")
	var _cut: float
	return _cut
func _base(side: int) -> float:
	if not _cut_7496f9_7:
		_cut_7496f9_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:_base")
	var _cut: float
	return _cut
func train_supply(side: int, base: float, left: float) -> float:
	if not _cut_7496f9_8:
		_cut_7496f9_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:train_supply")
	var _cut: float
	return _cut
func expected(side: int, left: float) -> float:
	if not _cut_7496f9_9:
		_cut_7496f9_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:expected")
	var _cut: float
	return _cut
func collect(side: int, came: bool) -> void :
	if not _cut_7496f9_10:
		_cut_7496f9_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:collect")
func step(dt: float) -> void :
	if not _cut_7496f9_11:
		_cut_7496f9_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:step")
func _read_roads() -> void :
	if not _cut_7496f9_12:
		_cut_7496f9_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:_read_roads")
static func _nearest(nodes: PackedVector2Array, p: Vector2) -> int:
	if not _cut_7496f9_13:
		_cut_7496f9_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:_nearest")
	var _cut: int
	return _cut
func _trace(side: int) -> void :
	if not _cut_7496f9_14:
		_cut_7496f9_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:_trace")
func _cut_point(li: int, from: int, sgn: float, own: PackedFloat32Array) -> Vector2:
	if not _cut_7496f9_15:
		_cut_7496f9_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:_cut_point")
	var _cut: Vector2
	return _cut
func choke_of(side: int, k: int) -> float:
	if not _cut_7496f9_16:
		_cut_7496f9_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:choke_of")
	var _cut: float
	return _cut
var _choke: Array = [PackedFloat32Array(), PackedFloat32Array()]
var _choke_at: = [-1.0, -1.0]
func _chokes(side: int) -> PackedFloat32Array:
	if not _cut_7496f9_17:
		_cut_7496f9_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:_chokes")
	var _cut: PackedFloat32Array
	return _cut
func connected(side: int, k: int) -> bool:
	if not _cut_7496f9_18:
		_cut_7496f9_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:connected")
	var _cut: bool
	return _cut
func road_home(side: int, k: int) -> PackedVector2Array:
	if not _cut_7496f9_19:
		_cut_7496f9_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:road_home")
	var _cut: PackedVector2Array
	return _cut
static func path_home(nodes: PackedVector2Array, f: CampaignFront, cn: PackedByteArray, vn: PackedInt32Array, 
		vs: PackedInt32Array, pv: PackedInt32Array, k: int) -> PackedVector2Array:
	if not _cut_7496f9_20:
		_cut_7496f9_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:path_home")
	var _cut: PackedVector2Array
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_7496f9_21:
		_cut_7496f9_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:publish")
func save() -> Dictionary:
	if not _cut_7496f9_22:
		_cut_7496f9_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_7496f9_23:
		_cut_7496f9_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_7496f9_24:
		_cut_7496f9_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_ground.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
