class_name CampaignMindLive
extends Node


static var _cut_adcd9b_1: bool = false
static var _cut_adcd9b_2: bool = false
static var _cut_adcd9b_3: bool = false
var sides: Array = []
var mind = null
var campaign = null
var lines: Array = []
func setup(m, c) -> void :
	if not _cut_adcd9b_1:
		_cut_adcd9b_1 = true
		print("[demo-cut] res://scripts/modes/campaign_mind_live.gd:setup")
func idle_step(_budget_us: int) -> bool:
	if not _cut_adcd9b_2:
		_cut_adcd9b_2 = true
		print("[demo-cut] res://scripts/modes/campaign_mind_live.gd:idle_step")
	var _cut: bool
	return _cut
func drain() -> Array:
	if not _cut_adcd9b_3:
		_cut_adcd9b_3 = true
		print("[demo-cut] res://scripts/modes/campaign_mind_live.gd:drain")
	var _cut: Array
	return _cut
