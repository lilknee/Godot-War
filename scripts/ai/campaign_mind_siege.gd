class_name CampaignMindSiege
extends CampaignMindFaculty


static var _cut_b05667_1: bool = false
func _init() -> void :
	if not _cut_b05667_1:
		_cut_b05667_1 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_siege.gd:_init")
