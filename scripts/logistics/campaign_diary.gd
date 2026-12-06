class_name CampaignDiary
extends CampaignSystem


static var _cut_4ceb33_1: bool = false
static var _cut_4ceb33_2: bool = false
static var _cut_4ceb33_3: bool = false
static var _cut_4ceb33_4: bool = false
static var _cut_4ceb33_5: bool = false
static var _cut_4ceb33_6: bool = false
const KEEP: = ["Front command", "is lost", "overrun", "surrendered", "counterattacking", "is up.", 
	"cut off", "The war is", "has finished training", "is gone", "beaten off", "breakthrough", "pincer", 
	"is promoted", "Supreme command", "Objective taken", "of ours freed", "prisoner", "Prisoner", 
	"were taken", "was taken", "cut loose", "raided", "freed on the road", "got away", "gave up to us"]
const DROP: = ["back to the rear"]
const SHOWN: = 120
var entries: Array = []
var _seen_n: = 0
func _init() -> void :
	if not _cut_4ceb33_1:
		_cut_4ceb33_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_diary.gd:_init")
func step(_dt: float) -> void :
	if not _cut_4ceb33_2:
		_cut_4ceb33_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_diary.gd:step")
func roll(side: int) -> Dictionary:
	if not _cut_4ceb33_3:
		_cut_4ceb33_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_diary.gd:roll")
	var _cut: Dictionary
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_4ceb33_4:
		_cut_4ceb33_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_diary.gd:publish")
func save() -> Dictionary:
	if not _cut_4ceb33_5:
		_cut_4ceb33_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_diary.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_4ceb33_6:
		_cut_4ceb33_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_diary.gd:restore")
