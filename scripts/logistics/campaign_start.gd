class_name CampaignStart
extends RefCounted


static var _cut_7baefa_1: bool = false
static var _cut_7baefa_2: bool = false
static var _cut_7baefa_3: bool = false
static var _cut_7baefa_4: bool = false
static var _cut_7baefa_5: bool = false
static var _cut_7baefa_6: bool = false
const FRONT: = "front"
const ZERO: = "zero"
const TRENCH: = "trench"
static func configure(w: CampaignWar, c: MatchConfig, saved: Dictionary) -> void :
	if not _cut_7baefa_1:
		_cut_7baefa_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_start.gd:configure")
static func zero(w: CampaignWar) -> bool:
	if not _cut_7baefa_2:
		_cut_7baefa_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_start.gd:zero")
	var _cut: bool
	return _cut
static func trench(w: CampaignWar) -> bool:
	if not _cut_7baefa_3:
		_cut_7baefa_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_start.gd:trench")
	var _cut: bool
	return _cut
static func band(f: CampaignFront) -> float:
	if not _cut_7baefa_4:
		_cut_7baefa_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_start.gd:band")
	var _cut: float
	return _cut
static func lay_ground(w: CampaignWar) -> void :
	if not _cut_7baefa_5:
		_cut_7baefa_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_start.gd:lay_ground")
static func first_sector(f: CampaignFront, side: int) -> int:
	if not _cut_7baefa_6:
		_cut_7baefa_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_start.gd:first_sector")
	var _cut: int
	return _cut
