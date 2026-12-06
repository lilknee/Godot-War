class_name RoyaleMap
extends RefCounted


static var _cut_1f3322_1: bool = false
static var _cut_1f3322_2: bool = false
static var _cut_1f3322_3: bool = false
static var _cut_1f3322_4: bool = false
static var _cut_1f3322_5: bool = false
static var _cut_1f3322_6: bool = false
static var _cut_1f3322_7: bool = false
static var _cut_1f3322_8: bool = false
static var _cut_1f3322_9: bool = false
static var _cut_1f3322_10: bool = false
static var _cut_1f3322_11: bool = false
static var _cut_1f3322_12: bool = false
static var _cut_1f3322_13: bool = false
const FRONT_SEED: = 4242
const MAN_APART: = 8.0
const ROOF_MEN: = 5
const ROOF_APART: = 2.4
const CITY_LEAST: = 120.0
const TOWN_GAP: = 22.0
const FIRST_PAST_TOWNS: = 34.0
static var towns: Array = []
static var _front_desert: = false
const DESERT_TOWNS_R: = 470.0
static var _city_for: = 0
static var _city: Array = []
static func plain() -> bool:
	if not _cut_1f3322_1:
		_cut_1f3322_1 = true
		print("[demo-cut] res://scripts/modes/royale_map.gd:plain")
	var _cut: bool
	return _cut
static func apply(cfg: MatchConfig) -> void :
	if not _cut_1f3322_2:
		_cut_1f3322_2 = true
		print("[demo-cut] res://scripts/modes/royale_map.gd:apply")
static func clear(cfg: MatchConfig) -> void :
	if not _cut_1f3322_3:
		_cut_1f3322_3 = true
		print("[demo-cut] res://scripts/modes/royale_map.gd:clear")
static func town_place(o: Vector2, k: int, n: int, r: float, first_at: float) -> Vector2:
	if not _cut_1f3322_4:
		_cut_1f3322_4 = true
		print("[demo-cut] res://scripts/modes/royale_map.gd:town_place")
	var _cut: Vector2
	return _cut
static func first_circle(game: Node) -> float:
	if not _cut_1f3322_5:
		_cut_1f3322_5 = true
		print("[demo-cut] res://scripts/modes/royale_map.gd:first_circle")
	var _cut: float
	return _cut
static func city_of(game: Node) -> Array:
	if not _cut_1f3322_6:
		_cut_1f3322_6 = true
		print("[demo-cut] res://scripts/modes/royale_map.gd:city_of")
	var _cut: Array
	return _cut
static func land_point(game: Node, p: Vector3, roofs: = true) -> Vector3:
	if not _cut_1f3322_7:
		_cut_1f3322_7 = true
		print("[demo-cut] res://scripts/modes/royale_map.gd:land_point")
	var _cut: Vector3
	return _cut
static func ground_y(p: Vector3) -> float:
	if not _cut_1f3322_8:
		_cut_1f3322_8 = true
		print("[demo-cut] res://scripts/modes/royale_map.gd:ground_y")
	var _cut: float
	return _cut
static func _out_of(blk, q: Vector3) -> Vector3:
	if not _cut_1f3322_9:
		_cut_1f3322_9 = true
		print("[demo-cut] res://scripts/modes/royale_map.gd:_out_of")
	var _cut: Vector3
	return _cut
static func block_under(game: Node, p: Vector3):
	if not _cut_1f3322_10:
		_cut_1f3322_10 = true
		print("[demo-cut] res://scripts/modes/royale_map.gd:block_under")
static func spread(game: Node, at: Vector3, n: int, rng: RandomNumberGenerator) -> Array:
	if not _cut_1f3322_11:
		_cut_1f3322_11 = true
		print("[demo-cut] res://scripts/modes/royale_map.gd:spread")
	var _cut: Array
	return _cut
static func _clear_of(list: Array, p: Vector3, d: float) -> bool:
	if not _cut_1f3322_12:
		_cut_1f3322_12 = true
		print("[demo-cut] res://scripts/modes/royale_map.gd:_clear_of")
	var _cut: bool
	return _cut
static func can_land(game: Node, p: Vector3) -> bool:
	if not _cut_1f3322_13:
		_cut_1f3322_13 = true
		print("[demo-cut] res://scripts/modes/royale_map.gd:can_land")
	var _cut: bool
	return _cut
