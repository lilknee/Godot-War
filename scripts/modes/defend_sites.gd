class_name DefendSites
extends RefCounted


static var _cut_36dc57_1: bool = false
static var _cut_36dc57_2: bool = false
static var _cut_36dc57_3: bool = false
static var _cut_36dc57_4: bool = false
static var _cut_36dc57_5: bool = false
static var _cut_36dc57_6: bool = false
static var _cut_36dc57_7: bool = false
static var _cut_36dc57_8: bool = false
static var _cut_36dc57_9: bool = false
static var _cut_36dc57_10: bool = false
static var _cut_36dc57_11: bool = false
static var _cut_36dc57_12: bool = false
static var _cut_36dc57_13: bool = false
static var _cut_36dc57_14: bool = false
static var _cut_36dc57_15: bool = false
static var _cut_36dc57_16: bool = false
static var _cut_36dc57_17: bool = false
static var _cut_36dc57_18: bool = false
static var _cut_36dc57_19: bool = false
static var _cut_36dc57_20: bool = false
static var _cut_36dc57_21: bool = false
const STATIONS: = [0.22, 0.5, 0.7, 0.87]
const TOWN_ORDER: = [1, 0, 3]
const LETTERS: = ["A", "B", "C", "D", "E", "F"]
const LANE_HALF: = 235.0
const EDGE_K: = 0.16
const SNAP_TOWN: = 110.0
const POINT_R: = 32.0
const TOWN_R: = 40.0
const RALLY_BEHIND: = 46.0
const RALLY_SHORT: = 175.0
var kind: = 1
var axis: = Vector3(0.0, 0.0, 1.0)
var across: = Vector3(1.0, 0.0, 0.0)
var mid: = Vector3.ZERO
var att_base: = Vector3.ZERO
var def_base: = Vector3.ZERO
var att_in: = Vector3.ZERO
var def_in: = Vector3.ZERO
var half: = 100.0
var lane_half: = LANE_HALF
var points: Array = []
static func stations_for(towns: int) -> Array:
	if not _cut_36dc57_1:
		_cut_36dc57_1 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:stations_for")
	var _cut: Array
	return _cut
static func settings(kind_: int, biome: int, towns: int, hills: int, woods: int, seed: int) -> MapGen.Settings:
	if not _cut_36dc57_2:
		_cut_36dc57_2 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:settings")
	var _cut: MapGen.Settings
	return _cut
func lay(game: Node, kind_: int, towns: Array, named: Array) -> void :
	if not _cut_36dc57_3:
		_cut_36dc57_3 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:lay")
func _lay_line(game: Node, towns: Array, named: Array) -> void :
	if not _cut_36dc57_4:
		_cut_36dc57_4 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:_lay_line")
func _lay_ring(game: Node, towns: Array, named: Array) -> void :
	if not _cut_36dc57_5:
		_cut_36dc57_5 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:_lay_ring")
const FLAG_SLIDE: = 34.0
const FLAG_CLEAR: = 3.2
func _stand(game: Node, at: Vector3) -> Vector3:
	if not _cut_36dc57_6:
		_cut_36dc57_6 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:_stand")
	var _cut: Vector3
	return _cut
static func _flag_ground(game: Node, q: Vector3) -> bool:
	if not _cut_36dc57_7:
		_cut_36dc57_7 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:_flag_ground")
	var _cut: bool
	return _cut
func _name_of(at: Vector3, named: Array) -> String:
	if not _cut_36dc57_8:
		_cut_36dc57_8 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:_name_of")
	var _cut: String
	return _cut
func _rim(p: Vector3) -> Vector3:
	if not _cut_36dc57_9:
		_cut_36dc57_9 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:_rim")
	var _cut: Vector3
	return _cut
static func open_near(game: Node, p: Vector3, toward: Vector3) -> Vector3:
	if not _cut_36dc57_10:
		_cut_36dc57_10 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:open_near")
	var _cut: Vector3
	return _cut
func along(p: Vector3) -> float:
	if not _cut_36dc57_11:
		_cut_36dc57_11 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:along")
	var _cut: float
	return _cut
func lateral(p: Vector3) -> float:
	if not _cut_36dc57_12:
		_cut_36dc57_12 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:lateral")
	var _cut: float
	return _cut
func inside(p: Vector3, pad: = 0.0) -> bool:
	if not _cut_36dc57_13:
		_cut_36dc57_13 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:inside")
	var _cut: bool
	return _cut
func pull_in(p: Vector3, keep: = 12.0) -> Vector3:
	if not _cut_36dc57_14:
		_cut_36dc57_14 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:pull_in")
	var _cut: Vector3
	return _cut
func corners() -> Array:
	if not _cut_36dc57_15:
		_cut_36dc57_15 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:corners")
	var _cut: Array
	return _cut
func rally(side: int, active: int, bearing: = 0.0) -> Vector3:
	if not _cut_36dc57_16:
		_cut_36dc57_16 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:rally")
	var _cut: Vector3
	return _cut
func entry(game: Node, side: int, k: = 0, bearing: = 0.0) -> Vector3:
	if not _cut_36dc57_17:
		_cut_36dc57_17 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:entry")
	var _cut: Vector3
	return _cut
func entry_lat(game: Node, side: int, k: int, lat: float) -> Vector3:
	if not _cut_36dc57_18:
		_cut_36dc57_18 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:entry_lat")
	var _cut: Vector3
	return _cut
func ring_entry(game: Node, bearing: float) -> Vector3:
	if not _cut_36dc57_19:
		_cut_36dc57_19 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:ring_entry")
	var _cut: Vector3
	return _cut
static func _flat(v: Vector3) -> Vector3:
	if not _cut_36dc57_20:
		_cut_36dc57_20 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:_flat")
	var _cut: Vector3
	return _cut
static func _dist(a: Vector3, b: Vector3) -> float:
	if not _cut_36dc57_21:
		_cut_36dc57_21 = true
		print("[demo-cut] res://scripts/modes/defend_sites.gd:_dist")
	var _cut: float
	return _cut
