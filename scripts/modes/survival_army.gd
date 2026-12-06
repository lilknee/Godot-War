class_name SurvivalArmy
extends RefCounted


static var _cut_49dfc1_1: bool = false
static var _cut_49dfc1_2: bool = false
static var _cut_49dfc1_3: bool = false
static var _cut_49dfc1_4: bool = false
static var _cut_49dfc1_5: bool = false
static var _cut_49dfc1_6: bool = false
static var _cut_49dfc1_7: bool = false
static var _cut_49dfc1_8: bool = false
static var _cut_49dfc1_9: bool = false
static var _cut_49dfc1_10: bool = false
const POINTS: = 60
const MAN: = 1
const HULL: = 5
const MAX_HULLS: = 6
const MIN_MEN: = 10
const SECTION: = 8
const ROLES: = [Vehicle.Kind.TANK, Vehicle.Kind.APC, Vehicle.Kind.TECHNICAL, 
	Vehicle.Kind.SAM]
static func cards(f: int) -> Array:
	if not _cut_49dfc1_1:
		_cut_49dfc1_1 = true
		print("[demo-cut] res://scripts/modes/survival_army.gd:cards")
	var _cut: Array
	return _cut
static func cost(a: Army) -> int:
	if not _cut_49dfc1_2:
		_cut_49dfc1_2 = true
		print("[demo-cut] res://scripts/modes/survival_army.gd:cost")
	var _cut: int
	return _cut
static func left(a: Army) -> int:
	if not _cut_49dfc1_3:
		_cut_49dfc1_3 = true
		print("[demo-cut] res://scripts/modes/survival_army.gd:left")
	var _cut: int
	return _cut
static func valid(a: Army) -> bool:
	if not _cut_49dfc1_4:
		_cut_49dfc1_4 = true
		print("[demo-cut] res://scripts/modes/survival_army.gd:valid")
	var _cut: bool
	return _cut
static func room(a: Army, card: Dictionary) -> int:
	if not _cut_49dfc1_5:
		_cut_49dfc1_5 = true
		print("[demo-cut] res://scripts/modes/survival_army.gd:room")
	var _cut: int
	return _cut
static func step(a: Army, card: Dictionary, d: int) -> int:
	if not _cut_49dfc1_6:
		_cut_49dfc1_6 = true
		print("[demo-cut] res://scripts/modes/survival_army.gd:step")
	var _cut: int
	return _cut
static func count(a: Army, card: Dictionary) -> int:
	if not _cut_49dfc1_7:
		_cut_49dfc1_7 = true
		print("[demo-cut] res://scripts/modes/survival_army.gd:count")
	var _cut: int
	return _cut
static func opening(f: int) -> Army:
	if not _cut_49dfc1_8:
		_cut_49dfc1_8 = true
		print("[demo-cut] res://scripts/modes/survival_army.gd:opening")
	var _cut: Army
	return _cut
static func army(cfg: MatchConfig) -> Army:
	if not _cut_49dfc1_9:
		_cut_49dfc1_9 = true
		print("[demo-cut] res://scripts/modes/survival_army.gd:army")
	var _cut: Army
	return _cut
static func store(cfg: MatchConfig, a: Army) -> void :
	if not _cut_49dfc1_10:
		_cut_49dfc1_10 = true
		print("[demo-cut] res://scripts/modes/survival_army.gd:store")
