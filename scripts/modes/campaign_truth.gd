class_name CampaignTruth
extends RefCounted


static var _cut_bc9d53_1: bool = false
static var _cut_bc9d53_2: bool = false
static var _cut_bc9d53_3: bool = false
static var _cut_bc9d53_4: bool = false
static var _cut_bc9d53_5: bool = false
static var _cut_bc9d53_6: bool = false
static var _cut_bc9d53_7: bool = false
static var _cut_bc9d53_8: bool = false
static var _cut_bc9d53_9: bool = false
static var _cut_bc9d53_10: bool = false
static var _cut_bc9d53_11: bool = false
static var enabled: bool = not UserArgs.args.has("--notruth")
const MEMORY: = 120.0
const TOLD_KEEP: = 600.0
const TAKEN_SETTLE: = 20.0
const HULL_SIGHT: = 60.0
const HELI_SIGHT: = 120.0
const HELI_EYES: = 160.0
const ATGM_TEAM: = preload("res://scripts/units/atgm_team.gd")
const ROOF_REACH: = preload("res://scripts/ai/roof_reach.gd")
const FRONT_SIGHT: = preload("res://scripts/modes/front_line_sight.gd")
const FRONT_KEY: = preload("res://scripts/logistics/front_key_points.gd")
var _front: Array = [null, null]
var _front_in: Array = [{}, {}]
var _seen: Array = [{}, {}]
var _held_since: = {}
var filed: = 0
var placed: = 0
var known_cleared: = 0
var seen_now: = [0, 0]
var depot_seen: = [0, 0]
func tick(c) -> void :
	if not _cut_bc9d53_1:
		_cut_bc9d53_1 = true
		print("[demo-cut] res://scripts/modes/campaign_truth.gd:tick")
func _settle_taken(c, w: CampaignWar) -> void :
	if not _cut_bc9d53_2:
		_cut_bc9d53_2 = true
		print("[demo-cut] res://scripts/modes/campaign_truth.gd:_settle_taken")
func _place_absent(c, w: CampaignWar) -> void :
	if not _cut_bc9d53_3:
		_cut_bc9d53_3 = true
		print("[demo-cut] res://scripts/modes/campaign_truth.gd:_place_absent")
func _clear_gone(w: CampaignWar) -> void :
	if not _cut_bc9d53_4:
		_cut_bc9d53_4 = true
		print("[demo-cut] res://scripts/modes/campaign_truth.gd:_clear_gone")
func _sight(c, w: CampaignWar) -> void :
	if not _cut_bc9d53_5:
		_cut_bc9d53_5 = true
		print("[demo-cut] res://scripts/modes/campaign_truth.gd:_sight")
func _eyes(g, side: int, seen: Dictionary) -> void :
	if not _cut_bc9d53_6:
		_cut_bc9d53_6 = true
		print("[demo-cut] res://scripts/modes/campaign_truth.gd:_eyes")
func _front_eyes(c, side: int, seen: Dictionary) -> void :
	if not _cut_bc9d53_7:
		_cut_bc9d53_7 = true
		print("[demo-cut] res://scripts/modes/campaign_truth.gd:_front_eyes")
func _depot_eyes(g, side: int, seen: Dictionary) -> void :
	if not _cut_bc9d53_8:
		_cut_bc9d53_8 = true
		print("[demo-cut] res://scripts/modes/campaign_truth.gd:_depot_eyes")
static func _mark(seen: Dictionary, node) -> void :
	if not _cut_bc9d53_9:
		_cut_bc9d53_9 = true
		print("[demo-cut] res://scripts/modes/campaign_truth.gd:_mark")
static func _hull_seen(v, ours: Array, hulls: Array, side: int) -> bool:
	if not _cut_bc9d53_10:
		_cut_bc9d53_10 = true
		print("[demo-cut] res://scripts/modes/campaign_truth.gd:_hull_seen")
	var _cut: bool
	return _cut
static func _bar(e: CampaignUnit) -> float:
	if not _cut_bc9d53_11:
		_cut_bc9d53_11 = true
		print("[demo-cut] res://scripts/modes/campaign_truth.gd:_bar")
	var _cut: float
	return _cut
