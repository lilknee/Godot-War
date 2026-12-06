class_name CampaignReinforcements
extends RefCounted


static var _cut_80773c_1: bool = false
static var _cut_80773c_2: bool = false
static var _cut_80773c_3: bool = false
static var _cut_80773c_4: bool = false
const ETA: = preload("res://scripts/logistics/campaign_eta.gd")
static var on: = not UserArgs.args.has("--noreinftags")
const FIGHT_R: = 500.0
const GROUP_R: = 220.0
const ETA_MIN: = 10.0
const ETA_MAX: = 900.0
static func groups(war: CampaignWar, player_side: int, fog: bool) -> Array:
	if not _cut_80773c_1:
		_cut_80773c_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_reinforcements.gd:groups")
	var _cut: Array
	return _cut
static func _into_fight(war: CampaignWar, u: CampaignUnit, player_side: int, fog: bool, towns) -> bool:
	if not _cut_80773c_2:
		_cut_80773c_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_reinforcements.gd:_into_fight")
	var _cut: bool
	return _cut
const SAY_AGAIN: = 150.0
const SAY_MIN_ETA: = 30.0
static func say_new(war: CampaignWar, front, player_side: int, gs: Array, said: Dictionary) -> void :
	if not _cut_80773c_3:
		_cut_80773c_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_reinforcements.gd:say_new")
static func draw_map(map, ci: Control, snap: Dictionary, view: Rect2) -> void :
	if not _cut_80773c_4:
		_cut_80773c_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_reinforcements.gd:draw_map")
