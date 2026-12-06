class_name CampaignNews
extends RefCounted


static var _cut_2506cc_1: bool = false
static var _cut_2506cc_2: bool = false
const NEWS: = ["they are in our line", "is lost", "overrun", "is cut off", "Front command:", "The war is", 
	"surrendered", "has fallen"]
const QUIET: = 20.0
var c = null
var _seen_n: = 0
var _quiet_ms: = 0
var last: = ""
func setup(campaign) -> void :
	if not _cut_2506cc_1:
		_cut_2506cc_1 = true
		print("[demo-cut] res://scripts/modes/campaign_news.gd:setup")
func tick() -> void :
	if not _cut_2506cc_2:
		_cut_2506cc_2 = true
		print("[demo-cut] res://scripts/modes/campaign_news.gd:tick")
