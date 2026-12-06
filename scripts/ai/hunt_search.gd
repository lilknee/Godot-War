class_name HuntSearch
extends RefCounted


static var _cut_42dc6d_1: bool = false
static var _cut_42dc6d_2: bool = false
static var _cut_42dc6d_3: bool = false
static var _cut_42dc6d_4: bool = false
static var _cut_42dc6d_5: bool = false
static var _cut_42dc6d_6: bool = false
static var _cut_42dc6d_7: bool = false
static var _cut_42dc6d_8: bool = false
static var _cut_42dc6d_9: bool = false
const LOOK_R: = 55.0
const RELOOK: = 300.0
const GIVE_UP: = 240.0
const EDGE_K: = 0.13
const GRID: = 5
const TICK: = 2.0
const TOWN_PULL: = 260.0
const HIGH_PULL: = 180.0
const HOME_PUSH: = 900.0
const PARTNER_PUSH: = 420.0
const HOME_NEAR: = 350.0
const HEAR_R: = 340.0
var game: Node = null
var places: Array = []
var looked: Array = []
var target: = {}
var side_of: = {}
var _t: = 0.0
func setup(g: Node) -> void :
	if not _cut_42dc6d_1:
		_cut_42dc6d_1 = true
		print("[demo-cut] res://scripts/ai/hunt_search.gd:setup")
func _towns() -> Array:
	if not _cut_42dc6d_2:
		_cut_42dc6d_2 = true
		print("[demo-cut] res://scripts/ai/hunt_search.gd:_towns")
	var _cut: Array
	return _cut
func _ground(p: Vector3) -> Vector3:
	if not _cut_42dc6d_3:
		_cut_42dc6d_3 = true
		print("[demo-cut] res://scripts/ai/hunt_search.gd:_ground")
	var _cut: Vector3
	return _cut
func tick(delta: float) -> void :
	if not _cut_42dc6d_4:
		_cut_42dc6d_4 = true
		print("[demo-cut] res://scripts/ai/hunt_search.gd:tick")
func _now() -> float:
	if not _cut_42dc6d_5:
		_cut_42dc6d_5 = true
		print("[demo-cut] res://scripts/ai/hunt_search.gd:_now")
	var _cut: float
	return _cut
func _fresh(side: int, i: int, now: float) -> bool:
	if not _cut_42dc6d_6:
		_cut_42dc6d_6 = true
		print("[demo-cut] res://scripts/ai/hunt_search.gd:_fresh")
	var _cut: bool
	return _cut
func next(gen: Object, sd, from: Vector3) -> Vector3:
	if not _cut_42dc6d_7:
		_cut_42dc6d_7 = true
		print("[demo-cut] res://scripts/ai/hunt_search.gd:next")
	var _cut: Vector3
	return _cut
func drop(gen: Object) -> void :
	if not _cut_42dc6d_8:
		_cut_42dc6d_8 = true
		print("[demo-cut] res://scripts/ai/hunt_search.gd:drop")
func looked_count(side: int) -> int:
	if not _cut_42dc6d_9:
		_cut_42dc6d_9 = true
		print("[demo-cut] res://scripts/ai/hunt_search.gd:looked_count")
	var _cut: int
	return _cut
