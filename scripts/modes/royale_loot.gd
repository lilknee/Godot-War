class_name RoyaleLoot
extends RefCounted


static var _cut_271e08_1: bool = false
static var _cut_271e08_2: bool = false
static var _cut_271e08_3: bool = false
static var _cut_271e08_4: bool = false
static var _cut_271e08_5: bool = false
static var _cut_271e08_6: bool = false
static var _cut_271e08_7: bool = false
static var _cut_271e08_8: bool = false
static var _cut_271e08_9: bool = false
static var _cut_271e08_10: bool = false
static var _cut_271e08_11: bool = false
static var _cut_271e08_12: bool = false
static var _cut_271e08_13: bool = false
static var _cut_271e08_14: bool = false
static var _cut_271e08_15: bool = false
static var _cut_271e08_16: bool = false
static var _cut_271e08_17: bool = false
static var _cut_271e08_18: bool = false
static var _cut_271e08_19: bool = false
static var _cut_271e08_20: bool = false
static var _cut_271e08_21: bool = false
static var _cut_271e08_22: bool = false
static var _cut_271e08_23: bool = false
static var _cut_271e08_24: bool = false
static var _cut_271e08_25: bool = false
static var _cut_271e08_26: bool = false
static var _cut_271e08_27: bool = false
static var _cut_271e08_28: bool = false
static var _cut_271e08_29: bool = false
static var _cut_271e08_30: bool = false
static var _cut_271e08_31: bool = false
static var _cut_271e08_32: bool = false
static var _cut_271e08_33: bool = false
static var _cut_271e08_34: bool = false
static var _cut_271e08_35: bool = false
enum Kind{AMMO, MEDICAL, ROCKETS, AT, HMG, MORTAR, ATGM, MANPADS, REPAIR}
const WORD: = ["AMMO", "MEDICAL SUPPLIES", "ROCKETS", "AT", "HEAVY MACHINE GUN", "MORTAR", "ATGM", "MANPADS", 
	"REPAIR KIT"]
const SHORT: = ["AMMO", "MEDICAL", "ROCKETS", "RPG", "HMG", "MORTAR", "ATGM", "MANPADS", "KIT"]
const VERB: = ["TAKE THE AMMO", "TAKE THE MEDICAL SUPPLIES", "TAKE THE ROCKETS", "TAKE THE RPG", 
	"TAKE THE HEAVY MACHINE GUN", "TAKE THE MORTAR", "TAKE THE ATGM", "TAKE THE MANPADS", "TAKE THE REPAIR KIT"]
const WEIGHTS: = [24, 16, 14, 12, 10, 6, 6, 6, 6]
const WEIGHTS_CITY: = [16, 12, 12, 14, 12, 9, 9, 8, 8]
const LONG: = [false, false, false, true, true, true, true, true, false]
const PER_BUILDING: = 2.2
const LEAST: = 50
const MOST: = 180
const YARD_SHARE: = 0.1
const APART: = 5.0
const SEE_R: = 60.0
const OPEN_R: = 1.8
const OPEN_FLOOR: = 1.4
const OPEN_S: = 1.2
const SERVE_R: = 28.0
const PAIR_R: = 30.0
const GO_FOR: = 75.0
const KIT_R: = 4.5
const KIT_S: = 6.0
static var off: bool = UserArgs.args.has("--noroyaleloot")
class Cache:
	extends RefCounted
	var id: = 0
	var kind: = 0
	var at: = Vector3.ZERO
	var node: Node3D = null
	var taken: = false
	var dropped: = false
var royale: Royale = null
var game: Node = null
var caches: Array = []
var _by_id: = {}
var _next_id: = 1
var _jobs: Array = []
var _mends: Array = []
var kits_used: = 0
var dealt: = 0
var opened: = 0
var dropped: = 0
var opened_kinds: = {}
func _init(r: Royale) -> void :
	if not _cut_271e08_1:
		_cut_271e08_1 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:_init")
func scatter(d: int) -> void :
	if not _cut_271e08_2:
		_cut_271e08_2 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:scatter")
func _deal_kind(rng: RandomNumberGenerator, in_city: bool) -> int:
	if not _cut_271e08_3:
		_cut_271e08_3 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:_deal_kind")
	var _cut: int
	return _cut
func _spot_in(b, rng: RandomNumberGenerator, yard: bool) -> Vector3:
	if not _cut_271e08_4:
		_cut_271e08_4 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:_spot_in")
	var _cut: Vector3
	return _cut
func _floor(p: Vector3) -> Vector3:
	if not _cut_271e08_5:
		_cut_271e08_5 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:_floor")
	var _cut: Vector3
	return _cut
func _near_another(at: Vector3, r: float) -> bool:
	if not _cut_271e08_6:
		_cut_271e08_6 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:_near_another")
	var _cut: bool
	return _cut
func add(kind: int, at: Vector3, from_kit: bool, id: = 0) -> Cache:
	if not _cut_271e08_7:
		_cut_271e08_7 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:add")
	var _cut: Cache
	return _cut
func _dress(c: Cache) -> Node3D:
	if not _cut_271e08_8:
		_cut_271e08_8 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:_dress")
	var _cut: Node3D
	return _cut
func by_id(id: int) -> Cache:
	if not _cut_271e08_9:
		_cut_271e08_9 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:by_id")
	var _cut: Cache
	return _cut
func of_node(n: Object) -> Cache:
	if not _cut_271e08_10:
		_cut_271e08_10 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:of_node")
	var _cut: Cache
	return _cut
func seen_by(team: int, most: = 12) -> Array:
	if not _cut_271e08_11:
		_cut_271e08_11 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:seen_by")
	var _cut: Array
	return _cut
func order(team: int, c: Cache, held: Array) -> String:
	if not _cut_271e08_12:
		_cut_271e08_12 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:order")
	var _cut: String
	return _cut
func send(h, c: Cache) -> void :
	if not _cut_271e08_13:
		_cut_271e08_13 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:send")
func _walk(h, c: Cache) -> void :
	if not _cut_271e08_14:
		_cut_271e08_14 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:_walk")
func busy(h) -> bool:
	if not _cut_271e08_15:
		_cut_271e08_15 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:busy")
	var _cut: bool
	return _cut
func use_kit(team: int) -> String:
	if not _cut_271e08_16:
		_cut_271e08_16 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:use_kit")
	var _cut: String
	return _cut
func _tick_mends(step: float) -> void :
	if not _cut_271e08_17:
		_cut_271e08_17 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:_tick_mends")
func tick(step: float) -> void :
	if not _cut_271e08_18:
		_cut_271e08_18 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:tick")
func take(c: Cache, s: Soldier) -> void :
	if not _cut_271e08_19:
		_cut_271e08_19 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:take")
func _open(c: Cache, team: int) -> void :
	if not _cut_271e08_20:
		_cut_271e08_20 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:_open")
func opened_from_host(id: int) -> void :
	if not _cut_271e08_21:
		_cut_271e08_21 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:opened_from_host")
static func arm(s: Soldier, kind: int) -> void :
	if not _cut_271e08_22:
		_cut_271e08_22 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:arm")
func _feed(m: Soldier) -> bool:
	if not _cut_271e08_23:
		_cut_271e08_23 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:_feed")
	var _cut: bool
	return _cut
func _rifleman_for(s: Soldier, skip: Array = []) -> Soldier:
	if not _cut_271e08_24:
		_cut_271e08_24 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:_rifleman_for")
	var _cut: Soldier
	return _cut
func _mates_near(s: Soldier, r: float) -> Array:
	if not _cut_271e08_25:
		_cut_271e08_25 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:_mates_near")
	var _cut: Array
	return _cut
func _has_kind(team: int, k: int) -> bool:
	if not _cut_271e08_26:
		_cut_271e08_26 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:_has_kind")
	var _cut: bool
	return _cut
static func kind_of_class(k: int) -> int:
	if not _cut_271e08_27:
		_cut_271e08_27 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:kind_of_class")
	var _cut: int
	return _cut
func on_death(s: Soldier) -> void :
	if not _cut_271e08_28:
		_cut_271e08_28 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:on_death")
func drop_kit(s: Soldier) -> void :
	if not _cut_271e08_29:
		_cut_271e08_29 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:drop_kit")
func _put(k: int, near: Vector3) -> void :
	if not _cut_271e08_30:
		_cut_271e08_30 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:_put")
func wire_list() -> Array:
	if not _cut_271e08_31:
		_cut_271e08_31 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:wire_list")
	var _cut: Array
	return _cut
func from_host_list(list: Array) -> void :
	if not _cut_271e08_32:
		_cut_271e08_32 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:from_host_list")
func _say(team: int, words: String) -> void :
	if not _cut_271e08_33:
		_cut_271e08_33 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:_say")
static func _name(s: Soldier) -> String:
	if not _cut_271e08_34:
		_cut_271e08_34 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:_name")
	var _cut: String
	return _cut
func report() -> String:
	if not _cut_271e08_35:
		_cut_271e08_35 = true
		print("[demo-cut] res://scripts/modes/royale_loot.gd:report")
	var _cut: String
	return _cut
