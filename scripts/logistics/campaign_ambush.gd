class_name CampaignAmbush
extends CampaignSystem


static var _cut_e221e7_1: bool = false
static var _cut_e221e7_2: bool = false
static var _cut_e221e7_3: bool = false
static var _cut_e221e7_4: bool = false
static var _cut_e221e7_5: bool = false
static var _cut_e221e7_6: bool = false
static var _cut_e221e7_7: bool = false
static var _cut_e221e7_8: bool = false
static var _cut_e221e7_9: bool = false
static var _cut_e221e7_10: bool = false
static var _cut_e221e7_11: bool = false
static var _cut_e221e7_12: bool = false
static var _cut_e221e7_13: bool = false
static var _cut_e221e7_14: bool = false
static var _cut_e221e7_15: bool = false
static var _cut_e221e7_16: bool = false
static var _cut_e221e7_17: bool = false
static var _cut_e221e7_18: bool = false
static var _cut_e221e7_19: bool = false
static var _cut_e221e7_20: bool = false
static var _cut_e221e7_21: bool = false
static var _cut_e221e7_22: bool = false
static var _cut_e221e7_23: bool = false
static var _cut_e221e7_24: bool = false
static var _cut_e221e7_25: bool = false
static var _cut_e221e7_26: bool = false
static var _cut_e221e7_27: bool = false
static var _cut_e221e7_28: bool = false
static var _cut_e221e7_29: bool = false
const LORRY_RIDE: = preload("res://scripts/logistics/lorry_ride.gd")
const FOB_DOORS: = preload("res://scripts/logistics/fob_doors.gd")
const EVERY: = 20.0
const ESCORT_EVERY: = 15.0
const TRUCKS_EVERY: = 4.0
const SET_OFF: = 400.0
const CELL: = 500.0
const LOOK_AHEAD: = [0.0, 300.0, 700.0, 1200.0]
const RISK_MAX: = 0.25
const SAY_ESCORT: = 300.0
var _raids: Array = [PackedFloat32Array(), PackedFloat32Array()]
var _drones: Array = [PackedFloat32Array(), PackedFloat32Array()]
var _cw: = 0
var _ch: = 0
var _acc: = EVERY
var _escort_t: = 0.0
var _trucks_t: = 0.0
var escorts: = {}
var _next: = 1
var _said_escort: = [ - INF, - INF]
var _truck_at: = {}
var _on_map: = {}
var hits: = [0, 0]
var trucks_hit: = [0, 0]
var causes: = {}
var escorted: = [0, 0]
var live_lorries: = 0
var drones_sent: = 0
var live_lost: = 0
var _kz: = 0.05
var _recon_r: = 1500.0
var _recon: = 0.03
var _drone_r: = 3000.0
var _drone: = 0.05
var _over: = 0.04
var _cut: = 0.4
var _escort_at: = 0.015
var _pick: = 500.0
func _init() -> void :
	if not _cut_e221e7_1:
		_cut_e221e7_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:_init")
func setup(w: CampaignWar) -> void :
	if not _cut_e221e7_2:
		_cut_e221e7_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:setup")
func risk(side: int, p: Vector2, escort: = false) -> float:
	if not _cut_e221e7_3:
		_cut_e221e7_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:risk")
	var _cut: float
	return _cut
func _cell(p: Vector2) -> int:
	if not _cut_e221e7_4:
		_cut_e221e7_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:_cell")
	var _cut: int
	return _cut
func _cause(side: int, p: Vector2) -> String:
	if not _cut_e221e7_5:
		_cut_e221e7_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:_cause")
	var _cut: String
	return _cut
func _draw_threat() -> void :
	if not _cut_e221e7_6:
		_cut_e221e7_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:_draw_threat")
func _stamp(g: PackedFloat32Array, at: Vector2, r: float, k: float) -> void :
	if not _cut_e221e7_7:
		_cut_e221e7_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:_stamp")
var _kernels: = {}
func step(dt: float) -> void :
	if not _cut_e221e7_8:
		_cut_e221e7_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:step")
func hit_convoy(c: Dictionary, to: Dictionary, at: Vector2) -> void :
	if not _cut_e221e7_9:
		_cut_e221e7_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:hit_convoy")
func _trucks() -> void :
	if not _cut_e221e7_10:
		_cut_e221e7_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:_trucks")
func _escort(side: int) -> void :
	if not _cut_e221e7_11:
		_cut_e221e7_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:_escort")
func _free_escorts(side: int) -> Array:
	if not _cut_e221e7_12:
		_cut_e221e7_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:_free_escorts")
	var _cut: Array
	return _cut
func _free_escort(free: Array, at: Vector2) -> CampaignUnit:
	if not _cut_e221e7_13:
		_cut_e221e7_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:_free_escort")
	var _cut: CampaignUnit
	return _cut
func _ride_along() -> void :
	if not _cut_e221e7_14:
		_cut_e221e7_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:_ride_along")
func _release(id: int) -> void :
	if not _cut_e221e7_15:
		_cut_e221e7_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:_release")
func wake(_c, _s: int) -> void :
	if not _cut_e221e7_16:
		_cut_e221e7_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:wake")
func live(c, _dt: float) -> void :
	if not _cut_e221e7_17:
		_cut_e221e7_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:live")
func _on_the_map(c, cv: Dictionary, at: Vector2) -> void :
	if not _cut_e221e7_18:
		_cut_e221e7_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:_on_the_map")
func base_for(c, cv: Dictionary, at: Vector3) -> Fob:
	if not _cut_e221e7_19:
		_cut_e221e7_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:base_for")
	var _cut: Fob
	return _cut
func stand_for(c, cv: Dictionary, b: Fob) -> Vector3:
	if not _cut_e221e7_20:
		_cut_e221e7_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:stand_for")
	var _cut: Vector3
	return _cut
func _drones_at(c, v: Vehicle, side: int, at: Vector2) -> void :
	if not _cut_e221e7_21:
		_cut_e221e7_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:_drones_at")
func _drive(c, id: int) -> void :
	if not _cut_e221e7_22:
		_cut_e221e7_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:_drive")
static func _off_the_map(cv: Dictionary) -> void :
	if not _cut_e221e7_23:
		_cut_e221e7_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:_off_the_map")
func _take_off(c, v) -> void :
	if not _cut_e221e7_24:
		_cut_e221e7_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:_take_off")
func fold(c, _s: int) -> void :
	if not _cut_e221e7_25:
		_cut_e221e7_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:fold")
func publish(snap: Dictionary) -> void :
	if not _cut_e221e7_26:
		_cut_e221e7_26 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:publish")
func save() -> Dictionary:
	if not _cut_e221e7_27:
		_cut_e221e7_27 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_e221e7_28:
		_cut_e221e7_28 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_e221e7_29:
		_cut_e221e7_29 = true
		print("[demo-cut] res://scripts/logistics/campaign_ambush.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
