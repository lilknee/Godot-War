class_name CampaignHelos
extends CampaignSystem


static var _cut_0c50e3_1: bool = false
static var _cut_0c50e3_2: bool = false
static var _cut_0c50e3_3: bool = false
static var _cut_0c50e3_4: bool = false
static var _cut_0c50e3_5: bool = false
static var _cut_0c50e3_6: bool = false
static var _cut_0c50e3_7: bool = false
static var _cut_0c50e3_8: bool = false
static var _cut_0c50e3_9: bool = false
static var _cut_0c50e3_10: bool = false
static var _cut_0c50e3_11: bool = false
static var _cut_0c50e3_12: bool = false
static var _cut_0c50e3_13: bool = false
static var _cut_0c50e3_14: bool = false
static var _cut_0c50e3_15: bool = false
static var _cut_0c50e3_16: bool = false
static var _cut_0c50e3_17: bool = false
static var _cut_0c50e3_18: bool = false
const EVERY: = 10.0
var _t: = 0.0
var sorties: = [0, 0]
var lost: = [0, 0]
var state: = {}
func _init() -> void :
	if not _cut_0c50e3_1:
		_cut_0c50e3_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:_init")
func step(dt: float) -> void :
	if not _cut_0c50e3_2:
		_cut_0c50e3_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:step")
func _task(u: CampaignUnit) -> void :
	if not _cut_0c50e3_3:
		_cut_0c50e3_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:_task")
func based_at(u: CampaignUnit, fob_id: int, at: = Vector2.INF) -> void :
	if not _cut_0c50e3_4:
		_cut_0c50e3_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:based_at")
func _home(u: CampaignUnit, st: Dictionary, base: Vector2) -> void :
	if not _cut_0c50e3_5:
		_cut_0c50e3_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:_home")
func _target(u: CampaignUnit, from: Vector2, r: float) -> Vector2:
	if not _cut_0c50e3_6:
		_cut_0c50e3_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:_target")
	var _cut: Vector2
	return _cut
func _threat_at(side: int, p: Vector2, r: float) -> float:
	if not _cut_0c50e3_7:
		_cut_0c50e3_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:_threat_at")
	var _cut: float
	return _cut
func _ours_near(side: int, p: Vector2, r: float) -> bool:
	if not _cut_0c50e3_8:
		_cut_0c50e3_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:_ours_near")
	var _cut: bool
	return _cut
func _base_for(u: CampaignUnit) -> Vector2:
	if not _cut_0c50e3_9:
		_cut_0c50e3_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:_base_for")
	var _cut: Vector2
	return _cut
func _foe_middle(side: int) -> Vector2:
	if not _cut_0c50e3_10:
		_cut_0c50e3_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:_foe_middle")
	var _cut: Vector2
	return _cut
static func spawn(c, u: CampaignUnit, local: Vector3, kind: int, spot: = Vector3.INF) -> Vehicle:
	if not _cut_0c50e3_11:
		_cut_0c50e3_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:spawn")
	var _cut: Vehicle
	return _cut
static func pad_stand(g, side: int) -> Vector3:
	if not _cut_0c50e3_12:
		_cut_0c50e3_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:pad_stand")
	var _cut: Vector3
	return _cut
static func _flying(c, u: CampaignUnit) -> bool:
	if not _cut_0c50e3_13:
		_cut_0c50e3_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:_flying")
	var _cut: bool
	return _cut
static func faction_hull(g, side: int, kind: int) -> int:
	if not _cut_0c50e3_14:
		_cut_0c50e3_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:faction_hull")
	var _cut: int
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_0c50e3_15:
		_cut_0c50e3_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:publish")
func save() -> Dictionary:
	if not _cut_0c50e3_16:
		_cut_0c50e3_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_0c50e3_17:
		_cut_0c50e3_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_0c50e3_18:
		_cut_0c50e3_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_helos.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
