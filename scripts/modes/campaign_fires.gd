class_name CampaignFires
extends RefCounted


static var _cut_acd0d6_1: bool = false
static var _cut_acd0d6_2: bool = false
static var _cut_acd0d6_3: bool = false
static var _cut_acd0d6_4: bool = false
static var _cut_acd0d6_5: bool = false
static var _cut_acd0d6_6: bool = false
static var _cut_acd0d6_7: bool = false
static var _cut_acd0d6_8: bool = false
static var _cut_acd0d6_9: bool = false
static var _cut_acd0d6_10: bool = false
static var _cut_acd0d6_11: bool = false
static var _cut_acd0d6_12: bool = false
static var _cut_acd0d6_13: bool = false
static var _cut_acd0d6_14: bool = false
static var _cut_acd0d6_15: bool = false
static var _cut_acd0d6_16: bool = false
static var _cut_acd0d6_17: bool = false
static var _cut_acd0d6_18: bool = false
static var _cut_acd0d6_19: bool = false
static var _cut_acd0d6_20: bool = false
static var _cut_acd0d6_21: bool = false
static var _cut_acd0d6_22: bool = false
static var old: bool = UserArgs.args.has("--oldlivebarrage")
const PER_FRAME: = 3
const BOMBER_LEAD: = 9.0
const IMPACTS_KEPT: = 64
const BLAST_SOUND: = preload("res://scripts/fx/blast_sound.gd")
var c = null
var _queue: Array = []
var _taken: = 0
var _seen_pub: = -1
var clock: = 0.0
var _flying: Array = []
var taken: = 0
var reports: = 0
var spawned: = 0
var asked_in: = 0
var landed: = 0
var moved_off: = 0
var held_off: = 0
var outside: = 0
var elsewhere: = 0
var bombers: = 0
var aborted: = 0
var held_bombs: = 0
var impacts: Array = []
var last_bomber: Node = null
var last_lane: = {}
var us_sum: = 0
var us_peak: = 0
var ticks: = 0
func setup(campaign) -> void :
	if not _cut_acd0d6_1:
		_cut_acd0d6_1 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:setup")
static func flight(d: float, elev_deg: float) -> Vector2:
	if not _cut_acd0d6_2:
		_cut_acd0d6_2 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:flight")
	var _cut: Vector2
	return _cut
static func arrival(gun: Vector3, aim: Vector3, elev_deg: float, height: float) -> Dictionary:
	if not _cut_acd0d6_3:
		_cut_acd0d6_3 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:arrival")
	var _cut: Dictionary
	return _cut
func tick(delta: float) -> void :
	if not _cut_acd0d6_4:
		_cut_acd0d6_4 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:tick")
func _step(delta: float) -> void :
	if not _cut_acd0d6_5:
		_cut_acd0d6_5 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:_step")
func _take() -> void :
	if not _cut_acd0d6_6:
		_cut_acd0d6_6 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:_take")
func _on_live(p: Vector2) -> bool:
	if not _cut_acd0d6_7:
		_cut_acd0d6_7 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:_on_live")
	var _cut: bool
	return _cut
func _drop_due() -> void :
	if not _cut_acd0d6_8:
		_cut_acd0d6_8 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:_drop_due")
func _expand(m: Dictionary) -> void :
	if not _cut_acd0d6_9:
		_cut_acd0d6_9 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:_expand")
func _push(r: Dictionary) -> void :
	if not _cut_acd0d6_10:
		_cut_acd0d6_10 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:_push")
func pending() -> int:
	if not _cut_acd0d6_11:
		_cut_acd0d6_11 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:pending")
	var _cut: int
	return _cut
func _spawn_due() -> void :
	if not _cut_acd0d6_12:
		_cut_acd0d6_12 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:_spawn_due")
func _round(r: Dictionary) -> void :
	if not _cut_acd0d6_13:
		_cut_acd0d6_13 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:_round")
func _ask_ahead(speed: float) -> void :
	if not _cut_acd0d6_14:
		_cut_acd0d6_14 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:_ask_ahead")
func _landed(where: Vector3, _normal: Vector3, side: int, round: String, dir: Vector3, n: int) -> void :
	if not _cut_acd0d6_15:
		_cut_acd0d6_15 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:_landed")
func _report(m: Dictionary) -> void :
	if not _cut_acd0d6_16:
		_cut_acd0d6_16 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:_report")
func _clear_of_own(g, side: int, aim: Vector3) -> Vector3:
	if not _cut_acd0d6_17:
		_cut_acd0d6_17 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:_clear_of_own")
	var _cut: Vector3
	return _cut
func _strike(r: Dictionary) -> void :
	if not _cut_acd0d6_18:
		_cut_acd0d6_18 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:_strike")
func _fly(r: Dictionary, side: int, from: Vector3, to: Vector3, turn: float, bearing: Vector2, 
		held: PackedByteArray) -> void :
	if not _cut_acd0d6_19:
		_cut_acd0d6_19 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:_fly")
func _tell(r: Dictionary, dropped: int, held: int) -> void :
	if not _cut_acd0d6_20:
		_cut_acd0d6_20 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:_tell")
func _held_bombs(g, side: int, from: Vector3, to: Vector3) -> PackedByteArray:
	if not _cut_acd0d6_21:
		_cut_acd0d6_21 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:_held_bombs")
	var _cut: PackedByteArray
	return _cut
func _lane_clear(g, side: int, from: Vector3, to: Vector3) -> bool:
	if not _cut_acd0d6_22:
		_cut_acd0d6_22 = true
		print("[demo-cut] res://scripts/modes/campaign_fires.gd:_lane_clear")
	var _cut: bool
	return _cut
