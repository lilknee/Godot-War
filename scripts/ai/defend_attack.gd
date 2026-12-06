class_name DefendAttack
extends RefCounted


static var _cut_aefbc5_1: bool = false
static var _cut_aefbc5_2: bool = false
static var _cut_aefbc5_3: bool = false
static var _cut_aefbc5_4: bool = false
static var _cut_aefbc5_5: bool = false
static var _cut_aefbc5_6: bool = false
static var _cut_aefbc5_7: bool = false
static var _cut_aefbc5_8: bool = false
static var _cut_aefbc5_9: bool = false
static var _cut_aefbc5_10: bool = false
static var _cut_aefbc5_11: bool = false
static var _cut_aefbc5_12: bool = false
static var _cut_aefbc5_13: bool = false
static var _cut_aefbc5_14: bool = false
static var _cut_aefbc5_15: bool = false
const FIELD_GENERAL: = preload("res://scripts/ai/field_general.gd")
const SWEEP_EVERY: = 2.0
var defend = null
var hunt = null
var game: Node = null
var extra: = {}
var bought: = 0
var _sweep_t: = 0.0
func _init(d) -> void :
	if not _cut_aefbc5_1:
		_cut_aefbc5_1 = true
		print("[demo-cut] res://scripts/ai/defend_attack.gd:_init")
func _make(p, front: int):
	if not _cut_aefbc5_2:
		_cut_aefbc5_2 = true
		print("[demo-cut] res://scripts/ai/defend_attack.gd:_make")
static func steel(bodies: Array) -> int:
	if not _cut_aefbc5_3:
		_cut_aefbc5_3 = true
		print("[demo-cut] res://scripts/ai/defend_attack.gd:steel")
	var _cut: int
	return _cut
static func steel_brains(brains: Array) -> int:
	if not _cut_aefbc5_4:
		_cut_aefbc5_4 = true
		print("[demo-cut] res://scripts/ai/defend_attack.gd:steel_brains")
	var _cut: int
	return _cut
func take(p) -> void :
	if not _cut_aefbc5_5:
		_cut_aefbc5_5 = true
		print("[demo-cut] res://scripts/ai/defend_attack.gd:take")
func general_for(p, front: int):
	if not _cut_aefbc5_6:
		_cut_aefbc5_6 = true
		print("[demo-cut] res://scripts/ai/defend_attack.gd:general_for")
func take_in(p, men: Array, hulls: Array, front: = 0) -> void :
	if not _cut_aefbc5_7:
		_cut_aefbc5_7 = true
		print("[demo-cut] res://scripts/ai/defend_attack.gd:take_in")
func _hand(gen, p) -> void :
	if not _cut_aefbc5_8:
		_cut_aefbc5_8 = true
		print("[demo-cut] res://scripts/ai/defend_attack.gd:_hand")
func generals() -> Array:
	if not _cut_aefbc5_9:
		_cut_aefbc5_9 = true
		print("[demo-cut] res://scripts/ai/defend_attack.gd:generals")
	var _cut: Array
	return _cut
func target(p, front: int) -> Vector3:
	if not _cut_aefbc5_10:
		_cut_aefbc5_10 = true
		print("[demo-cut] res://scripts/ai/defend_attack.gd:target")
	var _cut: Vector3
	return _cut
func retarget() -> void :
	if not _cut_aefbc5_11:
		_cut_aefbc5_11 = true
		print("[demo-cut] res://scripts/ai/defend_attack.gd:retarget")
func _aim(gen, p, front: int) -> void :
	if not _cut_aefbc5_12:
		_cut_aefbc5_12 = true
		print("[demo-cut] res://scripts/ai/defend_attack.gd:_aim")
func tick(step: float) -> void :
	if not _cut_aefbc5_13:
		_cut_aefbc5_13 = true
		print("[demo-cut] res://scripts/ai/defend_attack.gd:tick")
func shop(p) -> void :
	if not _cut_aefbc5_14:
		_cut_aefbc5_14 = true
		print("[demo-cut] res://scripts/ai/defend_attack.gd:shop")
func _has_mortar(p) -> bool:
	if not _cut_aefbc5_15:
		_cut_aefbc5_15 = true
		print("[demo-cut] res://scripts/ai/defend_attack.gd:_has_mortar")
	var _cut: bool
	return _cut
