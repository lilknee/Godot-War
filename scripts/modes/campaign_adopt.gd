class_name CampaignAdopt
extends RefCounted


static var _cut_fc7438_1: bool = false
static var on: bool = not UserArgs.args.has("--oldcampaignadopt")
static var taken: = 0
static func pass_over(c) -> int:
	if not _cut_fc7438_1:
		_cut_fc7438_1 = true
		print("[demo-cut] res://scripts/modes/campaign_adopt.gd:pass_over")
	var _cut: int
	return _cut
