class_name SurvivalWaves
extends RefCounted


static var _cut_2f3fb8_1: bool = false
static var _cut_2f3fb8_2: bool = false
static var _cut_2f3fb8_3: bool = false
static var _cut_2f3fb8_4: bool = false
static var _cut_2f3fb8_5: bool = false
const TABLE: = [
	[2, 0, 0, 0, 0, 0, 0, 1], 
	[1, 1, 0, 0, 0, 0, 0, 1], 
	[3, 0, 0, 0, 0, 0, 0, 1], 
	[2, 1, 8, 1, 0, 0, 0, 1], 
	[3, 1, 0, 2, 0, 1, 0, 1], 
	[3, 2, 8, 2, 1, 1, 0, 1], 
	[4, 2, 0, 2, 1, 1, 0, 2], 
	[4, 2, 8, 3, 2, 1, 0, 2], 
	[5, 3, 0, 3, 2, 2, 0, 2], 
	[5, 3, 8, 3, 2, 2, 1, 2], 
]
const KEYS: = ["carriers", "tanks", "walkers", "mortars", "drones", "grads", 
	"gunships", "fronts"]
const MEN_CAP: = 64
const INSIDE_EARLY: = 8
const INSIDE: = 10
const ON_TOP: = 4
const TANK_RIDERS: = 4
const SECTION: = [SoldierClass.Kind.LMG, SoldierClass.Kind.RIFLEMAN, 
	SoldierClass.Kind.ROCKET, SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.MEDIC, 
	SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.MARKSMAN, SoldierClass.Kind.ROCKET]
static func plan(n: int) -> Dictionary:
	if not _cut_2f3fb8_1:
		_cut_2f3fb8_1 = true
		print("[demo-cut] res://scripts/modes/survival_waves.gd:plan")
	var _cut: Dictionary
	return _cut
static func men_of(p: Dictionary) -> int:
	if not _cut_2f3fb8_2:
		_cut_2f3fb8_2 = true
		print("[demo-cut] res://scripts/modes/survival_waves.gd:men_of")
	var _cut: int
	return _cut
static func capped(p: Dictionary) -> Dictionary:
	if not _cut_2f3fb8_3:
		_cut_2f3fb8_3 = true
		print("[demo-cut] res://scripts/modes/survival_waves.gd:capped")
	var _cut: Dictionary
	return _cut
static func section(n: int) -> Array:
	if not _cut_2f3fb8_4:
		_cut_2f3fb8_4 = true
		print("[demo-cut] res://scripts/modes/survival_waves.gd:section")
	var _cut: Array
	return _cut
static func describe(p: Dictionary) -> String:
	if not _cut_2f3fb8_5:
		_cut_2f3fb8_5 = true
		print("[demo-cut] res://scripts/modes/survival_waves.gd:describe")
	var _cut: String
	return _cut
