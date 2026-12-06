class_name DefendWaves
extends RefCounted


static var _cut_06fa4d_1: bool = false
static var _cut_06fa4d_2: bool = false
static var _cut_06fa4d_3: bool = false
static var _cut_06fa4d_4: bool = false
static var _cut_06fa4d_5: bool = false
static var _cut_06fa4d_6: bool = false
static var _cut_06fa4d_7: bool = false
static var _cut_06fa4d_8: bool = false
static var _cut_06fa4d_9: bool = false
static var _cut_06fa4d_10: bool = false
static var _cut_06fa4d_11: bool = false
static var _cut_06fa4d_12: bool = false
static var _cut_06fa4d_13: bool = false
static var _cut_06fa4d_14: bool = false
static var _cut_06fa4d_15: bool = false
const DEF_MEN: = [40, 52, 60, 64]
const ATT_K: = 2.0
const FIRST_BUILD: = 150.0
const BREAK_S: = 40.0
const LULL_S: = 55.0
const WAVE_MAX: = 180.0
const WAVE_LEFT: = 0.25
const FOUGHT_OUT_PAY: = 0.6
const WAVE_LEFT_MIN: = 3
const DEF_START: = 900.0
const WAVE_PAY: = 240.0
const WAVE_PAY_STEP: = 40.0
const DEF_INCOME: = 90.0
const FALL_BACK_PAY: = 250.0
const ATT_START: = 600.0
const ATT_INCOME: = 200.0
const ATT_WAVE_PAY: = 120.0
const POINT_SUPPLY: = 300.0
const RESERVE_K: = 2.0
const POINT_RESERVE: = 0.15
const KILL_MAN: = 12.0
const KILL_HULL: = 120.0
const TIER_STEP: = 2
const TAKE_S: = 45.0
const TAKE_S_RING: = 75.0
static var push: bool = not UserArgs.args.has("--nodefendpush")
static var old_grad: bool = UserArgs.args.has("--olddefendgrad")
const GRAD_FROM: = 6
const PUSH_MEN0: = 32.0
const WAVE_MEN0: = 24.0
const WAVE_MEN_STEP: = 6.0
const PUSH_CARRIERS0: = 4
const PUSH_CARRIERS_MOST: = 8
const PUSH_DEEP: = 0.5
const PUSH_DEEP_MIN: = 12.0
const PUSH_ARRIVE: = 9.0
const PUSH_DEBUS_HP: = 0.55
const PUSH_STALL: = 9.0
const NERVE: = 1.6
const AGGRESSION_MIN: = 0.85
const DISCIPLINE_MIN: = 0.7
const SECTION: = [SoldierClass.Kind.LMG, SoldierClass.Kind.ROCKET, SoldierClass.Kind.MEDIC, 
	SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, 
	SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.MARKSMAN]
const FIRE_TEAM: = [SoldierClass.Kind.LMG, SoldierClass.Kind.ROCKET, SoldierClass.Kind.RIFLEMAN, 
	SoldierClass.Kind.RIFLEMAN]
const INSIDE: = 8
const ON_TOP: = 2
const TANK_RIDERS: = 4
static func def_men(seats: int) -> int:
	if not _cut_06fa4d_1:
		_cut_06fa4d_1 = true
		print("[demo-cut] res://scripts/modes/defend_waves.gd:def_men")
	var _cut: int
	return _cut
static func def_cap(seats: int) -> int:
	if not _cut_06fa4d_2:
		_cut_06fa4d_2 = true
		print("[demo-cut] res://scripts/modes/defend_waves.gd:def_cap")
	var _cut: int
	return _cut
static func att_men(def_seats: int) -> int:
	if not _cut_06fa4d_3:
		_cut_06fa4d_3 = true
		print("[demo-cut] res://scripts/modes/defend_waves.gd:att_men")
	var _cut: int
	return _cut
static func att_cap(def_seats: int, att_seats: int) -> int:
	if not _cut_06fa4d_4:
		_cut_06fa4d_4 = true
		print("[demo-cut] res://scripts/modes/defend_waves.gd:att_cap")
	var _cut: int
	return _cut
static func scale(def_seats: int) -> float:
	if not _cut_06fa4d_5:
		_cut_06fa4d_5 = true
		print("[demo-cut] res://scripts/modes/defend_waves.gd:scale")
	var _cut: float
	return _cut
static func start_kit(cap: int, nth: int, seats: int) -> Dictionary:
	if not _cut_06fa4d_6:
		_cut_06fa4d_6 = true
		print("[demo-cut] res://scripts/modes/defend_waves.gd:start_kit")
	var _cut: Dictionary
	return _cut
static func strength(n: int, tier: int) -> int:
	if not _cut_06fa4d_7:
		_cut_06fa4d_7 = true
		print("[demo-cut] res://scripts/modes/defend_waves.gd:strength")
	var _cut: int
	return _cut
static func wave(n: int, tier: int, k: float, cap: int) -> Dictionary:
	if not _cut_06fa4d_8:
		_cut_06fa4d_8 = true
		print("[demo-cut] res://scripts/modes/defend_waves.gd:wave")
	var _cut: Dictionary
	return _cut
static func opening(k: float, cap: int) -> Dictionary:
	if not _cut_06fa4d_9:
		_cut_06fa4d_9 = true
		print("[demo-cut] res://scripts/modes/defend_waves.gd:opening")
	var _cut: Dictionary
	return _cut
static func men_of(p: Dictionary) -> int:
	if not _cut_06fa4d_10:
		_cut_06fa4d_10 = true
		print("[demo-cut] res://scripts/modes/defend_waves.gd:men_of")
	var _cut: int
	return _cut
static func fitted(p: Dictionary, room: int) -> Dictionary:
	if not _cut_06fa4d_11:
		_cut_06fa4d_11 = true
		print("[demo-cut] res://scripts/modes/defend_waves.gd:fitted")
	var _cut: Dictionary
	return _cut
static func for_faction(p: Dictionary, f: int) -> Dictionary:
	if not _cut_06fa4d_12:
		_cut_06fa4d_12 = true
		print("[demo-cut] res://scripts/modes/defend_waves.gd:for_faction")
	var _cut: Dictionary
	return _cut
static func share(p: Dictionary, i: int, fronts: int) -> Dictionary:
	if not _cut_06fa4d_13:
		_cut_06fa4d_13 = true
		print("[demo-cut] res://scripts/modes/defend_waves.gd:share")
	var _cut: Dictionary
	return _cut
static func section(n: int) -> Array:
	if not _cut_06fa4d_14:
		_cut_06fa4d_14 = true
		print("[demo-cut] res://scripts/modes/defend_waves.gd:section")
	var _cut: Array
	return _cut
static func describe(p: Dictionary) -> String:
	if not _cut_06fa4d_15:
		_cut_06fa4d_15 = true
		print("[demo-cut] res://scripts/modes/defend_waves.gd:describe")
	var _cut: String
	return _cut
