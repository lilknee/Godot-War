class_name CampaignCarry
extends RefCounted


static var _cut_6fd2df_1: bool = false
static var _cut_6fd2df_2: bool = false
static var _cut_6fd2df_3: bool = false
static var _cut_6fd2df_4: bool = false
static var _cut_6fd2df_5: bool = false
static var _cut_6fd2df_6: bool = false
static var _cut_6fd2df_7: bool = false
static var _cut_6fd2df_8: bool = false
static var _cut_6fd2df_9: bool = false
const BORDER: = preload("res://scripts/modes/campaign_border.gd")
static var old: bool = UserArgs.args.has("--oldcampaignfold")
const MADE_GROUND: = 2.0
const STALL_MS: = 3000
static func headings(c) -> Dictionary:
	if not _cut_6fd2df_1:
		_cut_6fd2df_1 = true
		print("[demo-cut] res://scripts/modes/campaign_carry.gd:headings")
	var _cut: Dictionary
	return _cut
static func heading(c, u: CampaignUnit, now: int) -> Dictionary:
	if not _cut_6fd2df_2:
		_cut_6fd2df_2 = true
		print("[demo-cut] res://scripts/modes/campaign_carry.gd:heading")
	var _cut: Dictionary
	return _cut
static func _players(c, u: CampaignUnit) -> Dictionary:
	if not _cut_6fd2df_3:
		_cut_6fd2df_3 = true
		print("[demo-cut] res://scripts/modes/campaign_carry.gd:_players")
	var _cut: Dictionary
	return _cut
static func _sent(c, u: CampaignUnit, now: int) -> Dictionary:
	if not _cut_6fd2df_4:
		_cut_6fd2df_4 = true
		print("[demo-cut] res://scripts/modes/campaign_carry.gd:_sent")
	var _cut: Dictionary
	return _cut
const RUN_IN: = 12.0
static func running_start(c, u: CampaignUnit) -> void :
	if not _cut_6fd2df_5:
		_cut_6fd2df_5 = true
		print("[demo-cut] res://scripts/modes/campaign_carry.gd:running_start")
const ROLL: = 0.6
static func _roll(v) -> void :
	if not _cut_6fd2df_6:
		_cut_6fd2df_6 = true
		print("[demo-cut] res://scripts/modes/campaign_carry.gd:_roll")
const COLUMN: = 14.0
static var no_column: bool = not UserArgs.args.has("--hullcolumn")
static func hull_spot(c, u: CampaignUnit, s: int, local: Vector3, i: int) -> Vector3:
	if not _cut_6fd2df_7:
		_cut_6fd2df_7 = true
		print("[demo-cut] res://scripts/modes/campaign_carry.gd:hull_spot")
	var _cut: Vector3
	return _cut
static var running_starts: = 0
static var why_not: = {}
const WHY_KEPT: = 64
static func _why(u: CampaignUnit, words: String) -> void :
	if not _cut_6fd2df_8:
		_cut_6fd2df_8 = true
		print("[demo-cut] res://scripts/modes/campaign_carry.gd:_why")
static func fold_unit(war: CampaignWar, u: CampaignUnit, going: Dictionary) -> void :
	if not _cut_6fd2df_9:
		_cut_6fd2df_9 = true
		print("[demo-cut] res://scripts/modes/campaign_carry.gd:fold_unit")
