class_name CqbLabVary
extends RefCounted


static var _cut_5853e9_1: bool = false
static var _cut_5853e9_2: bool = false
static var _cut_5853e9_3: bool = false
static var _cut_5853e9_4: bool = false
static var _cut_5853e9_5: bool = false
static var _cut_5853e9_6: bool = false
static var _cut_5853e9_7: bool = false
static var _cut_5853e9_8: bool = false
static var _cut_5853e9_9: bool = false
static var _cut_5853e9_10: bool = false
const ATT: = [4, 5, 6, 8]
const OUT: = [12, 30, 50]
const SIDES: = ["door", "blind", "windows"]
const PLACES: = ["door", "far", "windows", "upstairs", "hall", "stair", "outside", "split"]
const SPLIT_FROM: = ["door", "far", "windows", "upstairs", "hall", "stair"]
const DOS: = ["hold", "loose"]
const ORDERS: = ["click", "auto"]
const GUNNER_FROM: = 6
const AUTO_FROM: = 4
const LINE_GAP: = 2.0
static func fixed() -> Dictionary:
	if not _cut_5853e9_1:
		_cut_5853e9_1 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_vary.gd:fixed")
	var _cut: Dictionary
	return _cut
static func draw(rng: RandomNumberGenerator, fx: Dictionary, vary: bool, deep: bool) -> Dictionary:
	if not _cut_5853e9_2:
		_cut_5853e9_2 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_vary.gd:draw")
	var _cut: Dictionary
	return _cut
static func att_kinds(n: int) -> Array:
	if not _cut_5853e9_3:
		_cut_5853e9_3 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_vary.gd:att_kinds")
	var _cut: Array
	return _cut
static func words(v: Dictionary) -> String:
	if not _cut_5853e9_4:
		_cut_5853e9_4 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_vary.gd:words")
	var _cut: String
	return _cut
static func _shuffle(a: Array, rng: RandomNumberGenerator) -> void :
	if not _cut_5853e9_5:
		_cut_5853e9_5 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_vary.gd:_shuffle")
static func rect_dist(r: Rect2, p: Vector3) -> float:
	if not _cut_5853e9_6:
		_cut_5853e9_6 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_vary.gd:rect_dist")
	var _cut: float
	return _cut
static func _flat(d: Vector3) -> Vector3:
	if not _cut_5853e9_7:
		_cut_5853e9_7 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_vary.gd:_flat")
	var _cut: Vector3
	return _cut
static func start(lab, b, door, v: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	if not _cut_5853e9_8:
		_cut_5853e9_8 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_vary.gd:start")
	var _cut: Dictionary
	return _cut
static func places(lab, b, door, v: Dictionary, from: Vector3, rng: RandomNumberGenerator) -> Dictionary:
	if not _cut_5853e9_9:
		_cut_5853e9_9 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_vary.gd:places")
	var _cut: Dictionary
	return _cut
static func _of_kind(lab, b, door, kind: String, n: int, from: Vector3, rng: RandomNumberGenerator) -> Array:
	if not _cut_5853e9_10:
		_cut_5853e9_10 = true
		print("[demo-cut] res://scripts/modes/cqb_lab_vary.gd:_of_kind")
	var _cut: Array
	return _cut
