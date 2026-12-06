extends Control


static var _cut_5c6724_1: bool = false
static var _cut_5c6724_2: bool = false
static var _cut_5c6724_3: bool = false
static var _cut_5c6724_4: bool = false
static var _cut_5c6724_5: bool = false
static var _cut_5c6724_6: bool = false
static var _cut_5c6724_7: bool = false
static var _cut_5c6724_8: bool = false
static var _cut_5c6724_9: bool = false
static var _cut_5c6724_10: bool = false
static var _cut_5c6724_11: bool = false
static var _cut_5c6724_12: bool = false
static var _cut_5c6724_13: bool = false
static var _cut_5c6724_14: bool = false
static var _cut_5c6724_15: bool = false
static var _cut_5c6724_16: bool = false
static var _cut_5c6724_17: bool = false
static var _cut_5c6724_18: bool = false
static var _cut_5c6724_19: bool = false
static var _cut_5c6724_20: bool = false
static var _cut_5c6724_21: bool = false
static var _cut_5c6724_22: bool = false
static var _cut_5c6724_23: bool = false
const SQUAD: = preload("res://scripts/ui/squad_card.gd")
const HULL_CARD: = preload("res://scripts/ui/hull_card.gd")
const HULL: = preload("res://scripts/ui/hull_readout.gd")
const AMMO: = preload("res://scripts/ui/ammo_readout.gd")
const FIRE_CHIP: = preload("res://scripts/ui/fire_mission_chip.gd")
const DOING: = ["HOLDING", "MOVING", "ATTACKING", "PULLING BACK", "REARMING"]
const CLASS_GLYPH: = [SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, SoldierClass.Kind.ROCKET, 
	SoldierClass.Kind.MORTAR, SoldierClass.Kind.MARKSMAN, -1, SoldierClass.Kind.RIFLEMAN, 
	SoldierClass.Kind.ENGINEER, -1, -1, -1, -1, -1, SoldierClass.Kind.MANPADS, -1]
const CLOSE: = 30.0
var map = null
var _col: VBoxContainer = null
var _squad: SquadCard = null
var _hull: HullCard = null
var _man = null
var _roster = null
var _ids: Array = []
var _pick_man: = -1
var _pick_hull: = -1
var _parts: Array = []
var _fire: FIRE_CHIP = null
var _height: = -1.0
func setup(m) -> void :
	if not _cut_5c6724_1:
		_cut_5c6724_1 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:setup")
func _hide_all() -> void :
	if not _cut_5c6724_2:
		_cut_5c6724_2 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:_hide_all")
func _process(delta: float) -> void :
	if not _cut_5c6724_3:
		_cut_5c6724_3 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:_process")
func held(ids: Array) -> void :
	if not _cut_5c6724_4:
		_cut_5c6724_4 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:held")
func up() -> bool:
	if not _cut_5c6724_5:
		_cut_5c6724_5 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:up")
	var _cut: bool
	return _cut
func top() -> float:
	if not _cut_5c6724_6:
		_cut_5c6724_6 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:top")
	var _cut: float
	return _cut
func refresh() -> void :
	if not _cut_5c6724_7:
		_cut_5c6724_7 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:refresh")
func _picked(body) -> void :
	if not _cut_5c6724_8:
		_cut_5c6724_8 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:_picked")
func _fire_pressed() -> void :
	if not _cut_5c6724_9:
		_cut_5c6724_9 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:_fire_pressed")
func _fire_ceased() -> void :
	if not _cut_5c6724_10:
		_cut_5c6724_10 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:_fire_ceased")
func _watch() -> void :
	if not _cut_5c6724_11:
		_cut_5c6724_11 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:_watch")
static func _man_of(d: Dictionary, id: int) -> Dictionary:
	if not _cut_5c6724_12:
		_cut_5c6724_12 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:_man_of")
	var _cut: Dictionary
	return _cut
static func _doing(d: Dictionary) -> Array:
	if not _cut_5c6724_13:
		_cut_5c6724_13 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:_doing")
	var _cut: Array
	return _cut
static func _load(d: Dictionary, man: Dictionary) -> Array:
	if not _cut_5c6724_14:
		_cut_5c6724_14 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:_load")
	var _cut: Array
	return _cut
static func _man_row(d: Dictionary, man: Dictionary) -> Dictionary:
	if not _cut_5c6724_15:
		_cut_5c6724_15 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:_man_row")
	var _cut: Dictionary
	return _cut
static func _unit_row(d: Dictionary) -> Dictionary:
	if not _cut_5c6724_16:
		_cut_5c6724_16 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:_unit_row")
	var _cut: Dictionary
	return _cut
static func _hull_kind(d: Dictionary, kind: int) -> int:
	if not _cut_5c6724_17:
		_cut_5c6724_17 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:_hull_kind")
	var _cut: int
	return _cut
static func taken_of(snap: Dictionary, label: String, side: int) -> int:
	if not _cut_5c6724_18:
		_cut_5c6724_18 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:taken_of")
	var _cut: int
	return _cut
static func _count_fit(title: String, word: String, parts: PackedStringArray, dot: bool) -> String:
	if not _cut_5c6724_19:
		_cut_5c6724_19 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:_count_fit")
	var _cut: String
	return _cut
static func _squad_vm(d: Dictionary, taken: = 0) -> Dictionary:
	if not _cut_5c6724_20:
		_cut_5c6724_20 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:_squad_vm")
	var _cut: Dictionary
	return _cut
func _man_vm(d: Dictionary, man: Dictionary) -> Dictionary:
	if not _cut_5c6724_21:
		_cut_5c6724_21 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:_man_vm")
	var _cut: Dictionary
	return _cut
func _hull_vm(d: Dictionary, k: int) -> Dictionary:
	if not _cut_5c6724_22:
		_cut_5c6724_22 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:_hull_vm")
	var _cut: Dictionary
	return _cut
static func publish(c, snap: Dictionary) -> void :
	if not _cut_5c6724_23:
		_cut_5c6724_23 = true
		print("[demo-cut] res://scripts/ui/campaign_unit_card.gd:publish")
