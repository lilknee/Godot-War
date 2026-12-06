class_name CampaignMapFire
extends RefCounted


static var _cut_efd9b9_1: bool = false
static var _cut_efd9b9_2: bool = false
static var _cut_efd9b9_3: bool = false
static var _cut_efd9b9_4: bool = false
static var _cut_efd9b9_5: bool = false
static var _cut_efd9b9_6: bool = false
static var _cut_efd9b9_7: bool = false
static var _cut_efd9b9_8: bool = false
static var _cut_efd9b9_9: bool = false
static var _cut_efd9b9_10: bool = false
static var _cut_efd9b9_11: bool = false
static var _cut_efd9b9_12: bool = false
static var _cut_efd9b9_13: bool = false
static var COL: = Color(1.0, 0.44, 0.2, 0.92)
static var BAD: = Color(0.62, 0.62, 0.66, 0.55)
static var standing_fire_on: = not UserArgs.args.has("--nostandingfire")
const DRAG_PX: = 6.0
var map = null
var on: = false
var r: = 0.0
var _press: = Vector2.INF
var _from: = Vector2.INF
var _drag: = false
var said: = ""
var said_ms: = 0
var fired: = 0
var ceases: = 0
func _init(m) -> void :
	if not _cut_efd9b9_1:
		_cut_efd9b9_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fire.gd:_init")
func guns() -> Array:
	if not _cut_efd9b9_2:
		_cut_efd9b9_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fire.gd:guns")
	var _cut: Array
	return _cut
func card() -> Dictionary:
	if not _cut_efd9b9_3:
		_cut_efd9b9_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fire.gd:card")
	var _cut: Dictionary
	return _cut
func _aiming_ids() -> Array:
	if not _cut_efd9b9_4:
		_cut_efd9b9_4 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fire.gd:_aiming_ids")
	var _cut: Array
	return _cut
func cease() -> void :
	if not _cut_efd9b9_5:
		_cut_efd9b9_5 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fire.gd:cease")
func press() -> void :
	if not _cut_efd9b9_6:
		_cut_efd9b9_6 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fire.gd:press")
func _off() -> void :
	if not _cut_efd9b9_7:
		_cut_efd9b9_7 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fire.gd:_off")
func _radius() -> float:
	if not _cut_efd9b9_8:
		_cut_efd9b9_8 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fire.gd:_radius")
	var _cut: float
	return _cut
func input(e: InputEvent) -> bool:
	if not _cut_efd9b9_9:
		_cut_efd9b9_9 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fire.gd:input")
	var _cut: bool
	return _cut
func escape() -> bool:
	if not _cut_efd9b9_10:
		_cut_efd9b9_10 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fire.gd:escape")
	var _cut: bool
	return _cut
func fire(at: Vector2) -> void :
	if not _cut_efd9b9_11:
		_cut_efd9b9_11 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fire.gd:fire")
func _reachable(at: Vector2) -> bool:
	if not _cut_efd9b9_12:
		_cut_efd9b9_12 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fire.gd:_reachable")
	var _cut: bool
	return _cut
func draw(ci: Control) -> void :
	if not _cut_efd9b9_13:
		_cut_efd9b9_13 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fire.gd:draw")
