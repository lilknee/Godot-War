class_name HuntSlots
extends RefCounted


static var _cut_a1ea6f_1: bool = false
static var _cut_a1ea6f_2: bool = false
static var _cut_a1ea6f_3: bool = false
static var _cut_a1ea6f_4: bool = false
static var _cut_a1ea6f_5: bool = false
static var _cut_a1ea6f_6: bool = false
static var _cut_a1ea6f_7: bool = false
static var _cut_a1ea6f_8: bool = false
static var _cut_a1ea6f_9: bool = false
static var _cut_a1ea6f_10: bool = false
static var _cut_a1ea6f_11: bool = false
static var _cut_a1ea6f_12: bool = false
static var _cut_a1ea6f_13: bool = false
static var _cut_a1ea6f_14: bool = false
static var _cut_a1ea6f_15: bool = false
static var _cut_a1ea6f_16: bool = false
static var _cut_a1ea6f_17: bool = false
static var _cut_a1ea6f_18: bool = false
static var _cut_a1ea6f_19: bool = false
static var _cut_a1ea6f_20: bool = false
static var _cut_a1ea6f_21: bool = false
static var _cut_a1ea6f_22: bool = false
static var _cut_a1ea6f_23: bool = false
static var _cut_a1ea6f_24: bool = false
static var _cut_a1ea6f_25: bool = false
static var _cut_a1ea6f_26: bool = false
static var _cut_a1ea6f_27: bool = false
static var _cut_a1ea6f_28: bool = false
static var _cut_a1ea6f_29: bool = false
static var _cut_a1ea6f_30: bool = false
static var _cut_a1ea6f_31: bool = false
static var _cut_a1ea6f_32: bool = false
static var _cut_a1ea6f_33: bool = false
static var _cut_a1ea6f_34: bool = false
static var _cut_a1ea6f_35: bool = false
static var _cut_a1ea6f_36: bool = false
enum Who{EMPTY, PERSON, AI}
const ALL_SEATS: Array[String] = ["w1", "w2", "w3", "w4", "w5", "e1", "e2", "e3", "e4", "e5", "x1", "x2", "x3", "x4", "x5", 
	"y1", "y2", "y3", "y4", "y5", "z1", "z2", "z3", "z4", "z5"]
const MATCH_MEN: = 200
const PER_MAN: = 40
const MOST_TEAMS: = 5
const MOST_PLAYERS: = 10
const SAVE_PATH: = "user://hunt.cfg"
static var persist: = true
var who: = {}
var names: = {}
var armies: = {}
var me: = "w1"
var ground: = -1
var fog: = true
var black: = false
var teams: = 2
var size: = 5
var caps: = {}
func _init() -> void :
	if not _cut_a1ea6f_1:
		_cut_a1ea6f_1 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:_init")
static func opening() -> HuntSlots:
	if not _cut_a1ea6f_2:
		_cut_a1ea6f_2 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:opening")
	var _cut: HuntSlots
	return _cut
static func side_of(seat: String) -> int:
	if not _cut_a1ea6f_3:
		_cut_a1ea6f_3 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:side_of")
	var _cut: int
	return _cut
static func force_of(seat: String) -> int:
	if not _cut_a1ea6f_4:
		_cut_a1ea6f_4 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:force_of")
	var _cut: int
	return _cut
static func team_faction(team: int) -> int:
	if not _cut_a1ea6f_5:
		_cut_a1ea6f_5 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:team_faction")
	var _cut: int
	return _cut
func faction_of(seat: String) -> int:
	if not _cut_a1ea6f_6:
		_cut_a1ea6f_6 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:faction_of")
	var _cut: int
	return _cut
static func team_word(team: int, n: int) -> String:
	if not _cut_a1ea6f_7:
		_cut_a1ea6f_7 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:team_word")
	var _cut: String
	return _cut
static func layouts() -> Array[Vector2i]:
	if not _cut_a1ea6f_8:
		_cut_a1ea6f_8 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:layouts")
	var _cut: Array[Vector2i]
	return _cut
const LAYOUT_ORDER: Array[Vector2i] = [Vector2i(2, 5), Vector2i(2, 4), Vector2i(4, 2), Vector2i(5, 1), Vector2i(2, 3), 
	Vector2i(3, 3), Vector2i(3, 2), Vector2i(5, 2), Vector2i(2, 2), Vector2i(4, 1), Vector2i(3, 1), Vector2i(2, 1)]
static func next_layout(t: int, z: int) -> Vector2i:
	if not _cut_a1ea6f_9:
		_cut_a1ea6f_9 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:next_layout")
	var _cut: Vector2i
	return _cut
static func most_size(t: int) -> int:
	if not _cut_a1ea6f_10:
		_cut_a1ea6f_10 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:most_size")
	var _cut: int
	return _cut
static func layout_word(t: int, z: int) -> String:
	if not _cut_a1ea6f_11:
		_cut_a1ea6f_11 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:layout_word")
	var _cut: String
	return _cut
static func seats_for(t: int, z: int) -> Array[String]:
	if not _cut_a1ea6f_12:
		_cut_a1ea6f_12 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:seats_for")
	var _cut: Array[String]
	return _cut
static func in_layout(seat: String, t: int, z: int) -> bool:
	if not _cut_a1ea6f_13:
		_cut_a1ea6f_13 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:in_layout")
	var _cut: bool
	return _cut
func seats() -> Array[String]:
	if not _cut_a1ea6f_14:
		_cut_a1ea6f_14 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:seats")
	var _cut: Array[String]
	return _cut
func set_layout(t: int, z: int) -> void :
	if not _cut_a1ea6f_15:
		_cut_a1ea6f_15 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:set_layout")
func in_play(seat: String) -> bool:
	if not _cut_a1ea6f_16:
		_cut_a1ea6f_16 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:in_play")
	var _cut: bool
	return _cut
func seats_in_play(side: int) -> Array[String]:
	if not _cut_a1ea6f_17:
		_cut_a1ea6f_17 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:seats_in_play")
	var _cut: Array[String]
	return _cut
func players(side: int) -> int:
	if not _cut_a1ea6f_18:
		_cut_a1ea6f_18 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:players")
	var _cut: int
	return _cut
func teams_in_play() -> int:
	if not _cut_a1ea6f_19:
		_cut_a1ea6f_19 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:teams_in_play")
	var _cut: int
	return _cut
static func share(teams_n: int, on_team: int) -> int:
	if not _cut_a1ea6f_20:
		_cut_a1ea6f_20 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:share")
	var _cut: int
	return _cut
func cap(seat: String) -> int:
	if not _cut_a1ea6f_21:
		_cut_a1ea6f_21 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:cap")
	var _cut: int
	return _cut
func purse(seat: String) -> int:
	if not _cut_a1ea6f_22:
		_cut_a1ea6f_22 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:purse")
	var _cut: int
	return _cut
func can_start() -> String:
	if not _cut_a1ea6f_23:
		_cut_a1ea6f_23 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:can_start")
	var _cut: String
	return _cut
static func card_cost(card: Dictionary) -> int:
	if not _cut_a1ea6f_24:
		_cut_a1ea6f_24 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:card_cost")
	var _cut: int
	return _cut
static func card_men(card: Dictionary, f: int) -> int:
	if not _cut_a1ea6f_25:
		_cut_a1ea6f_25 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:card_men")
	var _cut: int
	return _cut
static func count(a: Army, card: Dictionary) -> int:
	if not _cut_a1ea6f_26:
		_cut_a1ea6f_26 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:count")
	var _cut: int
	return _cut
static func set_count(a: Army, card: Dictionary, n: int) -> void :
	if not _cut_a1ea6f_27:
		_cut_a1ea6f_27 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:set_count")
static func tally(a: Army, f: int) -> Vector2i:
	if not _cut_a1ea6f_28:
		_cut_a1ea6f_28 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:tally")
	var _cut: Vector2i
	return _cut
static func fit(a: Army, f: int, cap_men: int, purse_s: int) -> Army:
	if not _cut_a1ea6f_29:
		_cut_a1ea6f_29 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:fit")
	var _cut: Army
	return _cut
const AI_HULL_ROLES: = [Vehicle.Kind.TANK, Vehicle.Kind.BMP, Vehicle.Kind.STRYKER, Vehicle.Kind.MAXXPRO, 
	Vehicle.Kind.TECHNICAL]
const AI_HULL_WEIGHT: = [3.0, 3.0, 2.0, 1.5, 1.5]
static func ai_army(f: int, cap_men: int, purse_s: int, rng: RandomNumberGenerator) -> Army:
	if not _cut_a1ea6f_30:
		_cut_a1ea6f_30 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:ai_army")
	var _cut: Army
	return _cut
func to_config() -> Array:
	if not _cut_a1ea6f_31:
		_cut_a1ea6f_31 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:to_config")
	var _cut: Array
	return _cut
static func from_config(rows: Array, t: = 2, z: = 5) -> HuntSlots:
	if not _cut_a1ea6f_32:
		_cut_a1ea6f_32 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:from_config")
	var _cut: HuntSlots
	return _cut
static func army_text(a: Army) -> String:
	if not _cut_a1ea6f_33:
		_cut_a1ea6f_33 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:army_text")
	var _cut: String
	return _cut
static func army_from_text(t: String) -> Army:
	if not _cut_a1ea6f_34:
		_cut_a1ea6f_34 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:army_from_text")
	var _cut: Army
	return _cut
func save() -> void :
	if not _cut_a1ea6f_35:
		_cut_a1ea6f_35 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:save")
static func load_saved() -> HuntSlots:
	if not _cut_a1ea6f_36:
		_cut_a1ea6f_36 = true
		print("[demo-cut] res://scripts/modes/hunt_slots.gd:load_saved")
	var _cut: HuntSlots
	return _cut
