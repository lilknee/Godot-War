class_name CampaignMindStaff
extends CampaignMindFaculty


static var _cut_23721c_1: bool = false
static var _cut_23721c_2: bool = false
static var _cut_23721c_3: bool = false
static var _cut_23721c_4: bool = false
static var _cut_23721c_5: bool = false
static var _cut_23721c_6: bool = false
static var _cut_23721c_7: bool = false
static var _cut_23721c_8: bool = false
static var _cut_23721c_9: bool = false
static var _cut_23721c_10: bool = false
static var _cut_23721c_11: bool = false
const LOOK_EVERY: = 4
const LOOK_ROWS: = 4
const NEVER: = 1000000000000.0
var _looks: = 0
var _was: Array = []
func _init() -> void :
	if not _cut_23721c_1:
		_cut_23721c_1 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_staff.gd:_init")
func setup() -> void :
	if not _cut_23721c_2:
		_cut_23721c_2 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_staff.gd:setup")
func wants(_pic: CampaignMindPicture) -> bool:
	if not _cut_23721c_3:
		_cut_23721c_3 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_staff.gd:wants")
	var _cut: bool
	return _cut
func on_event(kind: StringName, data: Dictionary) -> float:
	if not _cut_23721c_4:
		_cut_23721c_4 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_staff.gd:on_event")
	var _cut: float
	return _cut
func _write(data: Dictionary) -> void :
	if not _cut_23721c_5:
		_cut_23721c_5 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_staff.gd:_write")
func _stance(a: int, st: int, r: float, t: bool, e: Dictionary, hq) -> void :
	if not _cut_23721c_6:
		_cut_23721c_6 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_staff.gd:_stance")
func _objective(a: int, k: int, st: int) -> void :
	if not _cut_23721c_7:
		_cut_23721c_7 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_staff.gd:_objective")
func _budget(a: int, wt: int, ln: int, t: bool, st: int, armour: int) -> void :
	if not _cut_23721c_8:
		_cut_23721c_8 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_staff.gd:_budget")
func save() -> Dictionary:
	if not _cut_23721c_9:
		_cut_23721c_9 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_staff.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_23721c_10:
		_cut_23721c_10 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_staff.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_23721c_11:
		_cut_23721c_11 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_staff.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
