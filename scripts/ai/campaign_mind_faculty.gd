class_name CampaignMindFaculty
extends RefCounted


static var _cut_1e86c2_1: bool = false
static var _cut_1e86c2_2: bool = false
static var _cut_1e86c2_3: bool = false
static var _cut_1e86c2_4: bool = false
static var _cut_1e86c2_5: bool = false
static var _cut_1e86c2_6: bool = false
static var _cut_1e86c2_7: bool = false
static var _cut_1e86c2_8: bool = false
static var _cut_1e86c2_9: bool = false
static var _cut_1e86c2_10: bool = false
static var _cut_1e86c2_11: bool = false
static var _cut_1e86c2_12: bool = false
static var _cut_1e86c2_13: bool = false
static var _cut_1e86c2_14: bool = false
static var _cut_1e86c2_15: bool = false
static var _cut_1e86c2_16: bool = false
static var _cut_1e86c2_17: bool = false
static var _cut_1e86c2_18: bool = false
static var _cut_1e86c2_19: bool = false
static var _cut_1e86c2_20: bool = false
static var _cut_1e86c2_21: bool = false
enum Pri{SURVIVE, DEFEND, ATTACK, SHAPE, ECONOMY}
const HEAVY: = 3
var mind = null
var side: = 0
var name: = ""
var ver: = 1
var ready: = false
var period: = 60.0
var jitter: = 0.3
var pri: = Pri.SHAPE
var think_w: = 1
var dice: = RandomNumberGenerator.new()
var next_t: = 0.0
var stats: = {"look": 0, "prop": 0, "won": 0, "act": 0, "ref": 0, "near": 0}
func setup() -> void :
	if not _cut_1e86c2_1:
		_cut_1e86c2_1 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:setup")
func wants(_pic: CampaignMindPicture) -> bool:
	if not _cut_1e86c2_2:
		_cut_1e86c2_2 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:wants")
	var _cut: bool
	return _cut
func propose(_pic: CampaignMindPicture) -> Array:
	if not _cut_1e86c2_3:
		_cut_1e86c2_3 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:propose")
	var _cut: Array
	return _cut
func on_event(_kind: StringName, _data: Dictionary) -> float:
	if not _cut_1e86c2_4:
		_cut_1e86c2_4 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:on_event")
	var _cut: float
	return _cut
func on_answer(_p: CampaignMindProposal, _verb: String, _args: Dictionary, _ans: String) -> void :
	if not _cut_1e86c2_5:
		_cut_1e86c2_5 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:on_answer")
func review(_pic: CampaignMindPicture) -> void :
	if not _cut_1e86c2_6:
		_cut_1e86c2_6 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:review")
func verbs() -> PackedStringArray:
	if not _cut_1e86c2_7:
		_cut_1e86c2_7 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:verbs")
	var _cut: PackedStringArray
	return _cut
func answer(_verb: String, _args: Dictionary) -> String:
	if not _cut_1e86c2_8:
		_cut_1e86c2_8 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:answer")
	var _cut: String
	return _cut
func live_pass(_c, _pic: CampaignMindPicture) -> Array:
	if not _cut_1e86c2_9:
		_cut_1e86c2_9 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:live_pass")
	var _cut: Array
	return _cut
func run_job(_c, _job: Dictionary) -> bool:
	if not _cut_1e86c2_10:
		_cut_1e86c2_10 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:run_job")
	var _cut: bool
	return _cut
func expected(_pic: CampaignMindPicture) -> bool:
	if not _cut_1e86c2_11:
		_cut_1e86c2_11 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:expected")
	var _cut: bool
	return _cut
func save() -> Dictionary:
	if not _cut_1e86c2_12:
		_cut_1e86c2_12 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:save")
	var _cut: Dictionary
	return _cut
func restore(_d: Dictionary) -> void :
	if not _cut_1e86c2_13:
		_cut_1e86c2_13 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_1e86c2_14:
		_cut_1e86c2_14 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
static func paced(t: float) -> float:
	if not _cut_1e86c2_15:
		_cut_1e86c2_15 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:paced")
	var _cut: float
	return _cut
func proposal(what: String, key: String, score: float, bar: = 1.0) -> CampaignMindProposal:
	if not _cut_1e86c2_16:
		_cut_1e86c2_16 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:proposal")
	var _cut: CampaignMindProposal
	return _cut
func post(key: String, v) -> void :
	if not _cut_1e86c2_17:
		_cut_1e86c2_17 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:post")
func read(fac: String, key: String, def = null):
	if not _cut_1e86c2_18:
		_cut_1e86c2_18 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:read")
func jot(k: String, d: Dictionary) -> void :
	if not _cut_1e86c2_19:
		_cut_1e86c2_19 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:jot")
func misjudge(_key: String) -> float:
	if not _cut_1e86c2_20:
		_cut_1e86c2_20 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:misjudge")
	var _cut: float
	return _cut
func pick(cands: Array):
	if not _cut_1e86c2_21:
		_cut_1e86c2_21 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_faculty.gd:pick")
