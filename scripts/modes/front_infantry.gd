class_name FrontInfantry
extends RefCounted


static var _cut_d9c354_1: bool = false
static var _cut_d9c354_2: bool = false
static var _cut_d9c354_3: bool = false
static var _cut_d9c354_4: bool = false
static var _cut_d9c354_5: bool = false
static var _cut_d9c354_6: bool = false
static var _cut_d9c354_7: bool = false
static var _cut_d9c354_8: bool = false
static var enabled: bool = not UserArgs.args.has("--nofrontinfantry")
static var on: = false
const DEFAULT_WORD: = "DEFAULT"
const WORD: = "INFANTRY"
const LINE_DEFAULT: = "THE WHOLE WAR: ARMOUR, ARTILLERY, AIRCRAFT AND ANTI AIR"
const LINE_INFANTRY: = "THE CITY FIGHT: NO AIR, NO HEAVY GUNS, A FEW HULLS, SMALL MAPS"
const RULES: = ["NO AIR, NO HEAVY GUNS: MORTARS ONLY", "ONE TANK, TWO BMPS, SIX OTHER VEHICLES"]
const MAPS: = ["mode:assault", "mode:soviet", "mode:industrial"]
const KEY: = "fmode"
const KEY_ON: = "infantry"
const MAP_DOOR: = preload("res://scripts/world/map_door.gd")
static func sync(cfg) -> void :
	if not _cut_d9c354_1:
		_cut_d9c354_1 = true
		print("[demo-cut] res://scripts/modes/front_infantry.gd:sync")
static func asked() -> bool:
	if not _cut_d9c354_2:
		_cut_d9c354_2 = true
		print("[demo-cut] res://scripts/modes/front_infantry.gd:asked")
	var _cut: bool
	return _cut
static func wanted(c, saved: Dictionary, city: bool) -> bool:
	if not _cut_d9c354_3:
		_cut_d9c354_3 = true
		print("[demo-cut] res://scripts/modes/front_infantry.gd:wanted")
	var _cut: bool
	return _cut
static func card_in(id: String, infantry: bool) -> bool:
	if not _cut_d9c354_4:
		_cut_d9c354_4 = true
		print("[demo-cut] res://scripts/modes/front_infantry.gd:card_in")
	var _cut: bool
	return _cut
static func word_in(word: String, infantry: bool) -> bool:
	if not _cut_d9c354_5:
		_cut_d9c354_5 = true
		print("[demo-cut] res://scripts/modes/front_infantry.gd:word_in")
	var _cut: bool
	return _cut
static func small(s: MapGen.Settings) -> MapGen.Settings:
	if not _cut_d9c354_6:
		_cut_d9c354_6 = true
		print("[demo-cut] res://scripts/modes/front_infantry.gd:small")
	var _cut: MapGen.Settings
	return _cut
static func line(infantry: bool) -> String:
	if not _cut_d9c354_7:
		_cut_d9c354_7 = true
		print("[demo-cut] res://scripts/modes/front_infantry.gd:line")
	var _cut: String
	return _cut
static func of_lobby(lb) -> bool:
	if not _cut_d9c354_8:
		_cut_d9c354_8 = true
		print("[demo-cut] res://scripts/modes/front_infantry.gd:of_lobby")
	var _cut: bool
	return _cut
