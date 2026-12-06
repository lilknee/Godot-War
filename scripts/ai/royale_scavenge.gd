class_name RoyaleScavenge
extends RefCounted


static var _cut_f5a778_1: bool = false
static var _cut_f5a778_2: bool = false
static var _cut_f5a778_3: bool = false
static var _cut_f5a778_4: bool = false
static var _cut_f5a778_5: bool = false
static var _cut_f5a778_6: bool = false
static var _cut_f5a778_7: bool = false
static var _cut_f5a778_8: bool = false
static var _cut_f5a778_9: bool = false
static var _cut_f5a778_10: bool = false
static var _cut_f5a778_11: bool = false
const HALT_R: = 30.0
const HALT_S: = 45.0
const APART: = 110.0
const MOST: = 2
const KEEP: = 300.0
const SEARCHED_R: = 30.0
const SEARCH_R: = 420.0
const SHOP_EVERY: = 12.0
const CACHE_EVERY: = 3.0
const AGAIN_S: = 120.0
const DROPPED_NEAR: = 90.0
var mind = null
var royale: Royale = null
var game: Node = null
var side = null
var rng: = RandomNumberGenerator.new()
var _looks: Array = []
var _staked: Array = []
var _shop_t: = 30.0
var _cache_t: = 0.0
var _cache_man = null
var _searched: = {}
var _bought_at: = {}
var positions: = 0
var caches_sent: = 0
var searches: = 0
func _init(m, r: Royale, s) -> void :
	if not _cut_f5a778_1:
		_cut_f5a778_1 = true
		print("[demo-cut] res://scripts/ai/royale_scavenge.gd:_init")
func think(main, c: Vector3, now: float) -> bool:
	if not _cut_f5a778_2:
		_cut_f5a778_2 = true
		print("[demo-cut] res://scripts/ai/royale_scavenge.gd:think")
	var _cut: bool
	return _cut
func tick(main, c: Vector3, now: float) -> void :
	if not _cut_f5a778_3:
		_cut_f5a778_3 = true
		print("[demo-cut] res://scripts/ai/royale_scavenge.gd:tick")
func _cache(main, c: Vector3, now: float) -> bool:
	if not _cut_f5a778_4:
		_cut_f5a778_4 = true
		print("[demo-cut] res://scripts/ai/royale_scavenge.gd:_cache")
	var _cut: bool
	return _cut
func _kit(_now: float) -> void :
	if not _cut_f5a778_5:
		_cut_f5a778_5 = true
		print("[demo-cut] res://scripts/ai/royale_scavenge.gd:_kit")
func dig(main, c: Vector3, now: float) -> void :
	if not _cut_f5a778_6:
		_cut_f5a778_6 = true
		print("[demo-cut] res://scripts/ai/royale_scavenge.gd:dig")
func buy(main, c: Vector3, now: float) -> void :
	if not _cut_f5a778_7:
		_cut_f5a778_7 = true
		print("[demo-cut] res://scripts/ai/royale_scavenge.gd:buy")
func _may_again(id: String, kind: int, c: Vector3, now: float) -> bool:
	if not _cut_f5a778_8:
		_cut_f5a778_8 = true
		print("[demo-cut] res://scripts/ai/royale_scavenge.gd:_may_again")
	var _cut: bool
	return _cut
func search_point(c: Vector3) -> Vector3:
	if not _cut_f5a778_9:
		_cut_f5a778_9 = true
		print("[demo-cut] res://scripts/ai/royale_scavenge.gd:search_point")
	var _cut: Vector3
	return _cut
func _mark_searched(c: Vector3) -> void :
	if not _cut_f5a778_10:
		_cut_f5a778_10 = true
		print("[demo-cut] res://scripts/ai/royale_scavenge.gd:_mark_searched")
func report() -> String:
	if not _cut_f5a778_11:
		_cut_f5a778_11 = true
		print("[demo-cut] res://scripts/ai/royale_scavenge.gd:report")
	var _cut: String
	return _cut
