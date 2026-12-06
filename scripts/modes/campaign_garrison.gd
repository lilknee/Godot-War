class_name CampaignGarrison
extends RefCounted


static var _cut_2705d6_1: bool = false
const NEAR: = 80.0
static var on: bool = not UserArgs.args.has("--oldwaketrench")
static func put_in(c, units: Array) -> int:
	if not _cut_2705d6_1:
		_cut_2705d6_1 = true
		print("[demo-cut] res://scripts/modes/campaign_garrison.gd:put_in")
	var _cut: int
	return _cut
