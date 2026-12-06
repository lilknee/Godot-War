class_name CampaignLeaver
extends RefCounted


static var _cut_2d5561_1: bool = false
static var on: bool = not UserArgs.args.has("--oldcoopleave")
static func hand_over(g: Game, side: int, force: int) -> int:
	if not _cut_2d5561_1:
		_cut_2d5561_1 = true
		print("[demo-cut] res://scripts/modes/campaign_leaver.gd:hand_over")
	var _cut: int
	return _cut
