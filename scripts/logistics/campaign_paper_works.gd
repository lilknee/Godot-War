class_name CampaignPaperWorks
extends CampaignSystem


static var _cut_17f6cd_1: bool = false
static var _cut_17f6cd_2: bool = false
static var _cut_17f6cd_3: bool = false
static var _cut_17f6cd_4: bool = false
static var _cut_17f6cd_5: bool = false
static var _cut_17f6cd_6: bool = false
static var _cut_17f6cd_7: bool = false
static var _cut_17f6cd_8: bool = false
static var _cut_17f6cd_9: bool = false
const TICK: = 4.0
const REACH: = 140.0
const UNDER_FIRE_S: = 60.0
const JOBS: = [TrenchNet.JOB_WIRE, TrenchNet.JOB_MINE, TrenchNet.JOB_NET, TrenchNet.JOB_TRAPS]
const OWED_BATCH: = 8
var _acc: = 0.0
var _rate: = 1.0
var sections_dug: = 0
var jobs_laid: = 0
var passes: = 0
func _init() -> void :
	if not _cut_17f6cd_1:
		_cut_17f6cd_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_paper_works.gd:_init")
func setup(w: CampaignWar) -> void :
	if not _cut_17f6cd_2:
		_cut_17f6cd_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_paper_works.gd:setup")
func _read_rate() -> void :
	if not _cut_17f6cd_3:
		_cut_17f6cd_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_paper_works.gd:_read_rate")
func wake(c, s: int) -> void :
	if not _cut_17f6cd_4:
		_cut_17f6cd_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_paper_works.gd:wake")
func step(dt: float) -> void :
	if not _cut_17f6cd_5:
		_cut_17f6cd_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_paper_works.gd:step")
func _dig_sector(s: int, rec: Dictionary, t: float) -> void :
	if not _cut_17f6cd_6:
		_cut_17f6cd_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_paper_works.gd:_dig_sector")
static func _lay_job(rec: Dictionary, e: Array) -> void :
	if not _cut_17f6cd_7:
		_cut_17f6cd_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_paper_works.gd:_lay_job")
static func catch_up(g: Node, rec: Dictionary) -> int:
	if not _cut_17f6cd_8:
		_cut_17f6cd_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_paper_works.gd:catch_up")
	var _cut: int
	return _cut
static func _same_ends(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	if not _cut_17f6cd_9:
		_cut_17f6cd_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_paper_works.gd:_same_ends")
	var _cut: bool
	return _cut
