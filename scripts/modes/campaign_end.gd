class_name CampaignEnd
extends RefCounted


static var _cut_2f9f23_1: bool = false
static var _cut_2f9f23_2: bool = false
const REASONS: = {
	"the enemy's railhead is ours": ["THE ENEMY'S RAILHEAD IS OURS", "YOUR RAILHEAD HAS FALLEN"], 
	"every town is ours": ["THE CITY AND EVERY TOWN ARE OURS", "THE CITY AND EVERY TOWN ARE LOST"], 
	"the city is ours": ["THE CITY IS OURS", "THE CITY IS LOST"], 
	"the enemy's army is broken": ["THE ENEMY'S ARMY IS BROKEN", "YOUR ARMY IS BROKEN"], 
	"the enemy has conceded": ["THE ENEMY HAS ASKED FOR TERMS", "YOUR SIDE HAS ASKED FOR TERMS"], 
	"the front is ours": ["THE FRONT IS OURS", "THE FRONT IS LOST"], 
}
static func over(c, vic) -> void :
	if not _cut_2f9f23_1:
		_cut_2f9f23_1 = true
		print("[demo-cut] res://scripts/modes/campaign_end.gd:over")
static var told_on: bool = not UserArgs.args.has("--oldcampaignwinner")
static func words(c, vic) -> Dictionary:
	if not _cut_2f9f23_2:
		_cut_2f9f23_2 = true
		print("[demo-cut] res://scripts/modes/campaign_end.gd:words")
	var _cut: Dictionary
	return _cut
