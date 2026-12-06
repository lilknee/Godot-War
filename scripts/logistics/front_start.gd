class_name FrontStart
extends RefCounted


static var _cut_129595_1: bool = false
static var _cut_129595_2: bool = false
static var _cut_129595_3: bool = false
static var _cut_129595_4: bool = false
static var _cut_129595_5: bool = false
const FRONT_NEW: = preload("res://scripts/logistics/front_new.gd")
static var on: bool = not UserArgs.args.has("--oldfrontstart") and FRONT_NEW.live()
const ORDERED_SQUAD: = preload("res://scripts/modes/ordered_squad.gd")
const SET: = ["rifles", "digger", "snipers", "at", "LIGHT", "digger"]
const LIGHT: = ["maxxpro", "kozak"]
const SHARE: = 0.65
const FIRST_X: = -210.0
const STEP_X: = 70.0
const BACK: = 60.0
const ROW: = 45.0
static func applies(w: CampaignWar) -> bool:
	if not _cut_129595_1:
		_cut_129595_1 = true
		print("[demo-cut] res://scripts/logistics/front_start.gd:applies")
	var _cut: bool
	return _cut
static func weight(d: Dictionary) -> float:
	if not _cut_129595_2:
		_cut_129595_2 = true
		print("[demo-cut] res://scripts/logistics/front_start.gd:weight")
	var _cut: float
	return _cut
static func light_of(side: int) -> int:
	if not _cut_129595_3:
		_cut_129595_3 = true
		print("[demo-cut] res://scripts/logistics/front_start.gd:light_of")
	var _cut: int
	return _cut
static func set_for(side: int, forces: int) -> Array:
	if not _cut_129595_4:
		_cut_129595_4 = true
		print("[demo-cut] res://scripts/logistics/front_start.gd:set_for")
	var _cut: Array
	return _cut
static func give(w: CampaignWar, forces_by_side: Array = []) -> int:
	if not _cut_129595_5:
		_cut_129595_5 = true
		print("[demo-cut] res://scripts/logistics/front_start.gd:give")
	var _cut: int
	return _cut
