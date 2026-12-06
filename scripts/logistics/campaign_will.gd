class_name CampaignWill
extends CampaignSystem


static var _cut_5e1f8b_1: bool = false
static var _cut_5e1f8b_2: bool = false
static var _cut_5e1f8b_3: bool = false
static var _cut_5e1f8b_4: bool = false
static var _cut_5e1f8b_5: bool = false
static var _cut_5e1f8b_6: bool = false
static var _cut_5e1f8b_7: bool = false
static var _cut_5e1f8b_8: bool = false
static var _cut_5e1f8b_9: bool = false
static var _cut_5e1f8b_10: bool = false
static var _cut_5e1f8b_11: bool = false
static var _cut_5e1f8b_12: bool = false
const START: = 0.8
const REST: = 0.6
const BREAK: = 0.12
const SECTOR_LOST: = 0.02
const SECTOR_TAKEN: = 0.012
const UNIT_GONE: = 0.006
const FOB_LOST: = 0.015
const TRAIN_IN: = 0.004
const DRIFT: = 0.01
const HELD_FOR: = 3600.0
const SIZE_REF: = 96.0
var _since: = {}
var will: = [START, START]
var _seen_n: = 0
var recent: = [[], []]
const RECENT_KEPT: = 6
func _init() -> void :
	if not _cut_5e1f8b_1:
		_cut_5e1f8b_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_will.gd:_init")
func step(dt: float) -> void :
	if not _cut_5e1f8b_2:
		_cut_5e1f8b_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_will.gd:step")
func _size_k() -> float:
	if not _cut_5e1f8b_3:
		_cut_5e1f8b_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_will.gd:_size_k")
	var _cut: float
	return _cut
func _add(side: int, k: float, why: = "") -> void :
	if not _cut_5e1f8b_4:
		_cut_5e1f8b_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_will.gd:_add")
func nudge(side: int, k: float, why: String) -> void :
	if not _cut_5e1f8b_5:
		_cut_5e1f8b_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_will.gd:nudge")
func _sector(e: Dictionary) -> String:
	if not _cut_5e1f8b_6:
		_cut_5e1f8b_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_will.gd:_sector")
	var _cut: String
	return _cut
func rally(side: int) -> float:
	if not _cut_5e1f8b_7:
		_cut_5e1f8b_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_will.gd:rally")
	var _cut: float
	return _cut
func odds_k(side: int) -> float:
	if not _cut_5e1f8b_8:
		_cut_5e1f8b_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_will.gd:odds_k")
	var _cut: float
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_5e1f8b_9:
		_cut_5e1f8b_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_will.gd:publish")
func save() -> Dictionary:
	if not _cut_5e1f8b_10:
		_cut_5e1f8b_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_will.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_5e1f8b_11:
		_cut_5e1f8b_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_will.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_5e1f8b_12:
		_cut_5e1f8b_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_will.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
