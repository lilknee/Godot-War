class_name CampaignMindJournal
extends RefCounted


static var _cut_89b37e_1: bool = false
static var _cut_89b37e_2: bool = false
static var _cut_89b37e_3: bool = false
static var _cut_89b37e_4: bool = false
static var _cut_89b37e_5: bool = false
static var _cut_89b37e_6: bool = false
static var _cut_89b37e_7: bool = false
static var _cut_89b37e_8: bool = false
static var _cut_89b37e_9: bool = false
static var _cut_89b37e_10: bool = false
static var _cut_89b37e_11: bool = false
static var _cut_89b37e_12: bool = false
static var _cut_89b37e_13: bool = false
static var _cut_89b37e_14: bool = false
static var _cut_89b37e_15: bool = false
static var _cut_89b37e_16: bool = false
static var _cut_89b37e_17: bool = false
static var _cut_89b37e_18: bool = false
static var _cut_89b37e_19: bool = false
static var _cut_89b37e_20: bool = false
static var _cut_89b37e_21: bool = false
static var _cut_89b37e_22: bool = false
static var _cut_89b37e_23: bool = false
static var _cut_89b37e_24: bool = false
static var _cut_89b37e_25: bool = false
static var _cut_89b37e_26: bool = false
static var _cut_89b37e_27: bool = false
static var _cut_89b37e_28: bool = false
static var _cut_89b37e_29: bool = false
static var _cut_89b37e_30: bool = false
static var _cut_89b37e_31: bool = false
static var _cut_89b37e_32: bool = false
static var _cut_89b37e_33: bool = false
static var _cut_89b37e_34: bool = false
const CAP: = 6000
const PART_MAX: = 4 * 1024 * 1024
const KEEP: = 30
const WRITE_S: = 1.5
const V: = 1
const SEED_DEFAULT: = 4242
const PTS_MOST: = 64
var war: CampaignWar = null
var lines: Array = []
var dropped: = 0
var dec_n: = 0
var path: = ""
var attached: = false
var act_n: = 0
var counts: = {}
var refused: = 0
var part: = 0
var part_bytes: = 0
var part_lines: = 0
var bytes: = 0
var part_max: = PART_MAX
var write_ms: = -100000
var write_us: = 0
var write_peak_us: = 0
var old_write: bool = UserArgs.args.has("--oldmindwrite")
var pool_writes: = 0
var _mx: = Mutex.new()
var _writing: = -1
var _file: FileAccess = null
var _old: = ""
var _old_lines: = 0
var _head: = {}
var _war_n: = 0
var _shown: = {}
var _noted_day: = 0
static var _current: WeakRef = null
static var _wars: = 0
func setup(w: CampaignWar) -> void :
	if not _cut_89b37e_1:
		_cut_89b37e_1 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:setup")
func line(k: String, d: Dictionary) -> void :
	if not _cut_89b37e_2:
		_cut_89b37e_2 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:line")
func decide(d: Dictionary) -> String:
	if not _cut_89b37e_3:
		_cut_89b37e_3 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:decide")
	var _cut: String
	return _cut
func act(dec: String, s: int, verb: String, args: Dictionary, ans: String, via: = "door", why: = "") -> String:
	if not _cut_89b37e_4:
		_cut_89b37e_4 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:act")
	var _cut: String
	return _cut
func outcome(dec: String, res: String, n: = {}) -> void :
	if not _cut_89b37e_5:
		_cut_89b37e_5 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:outcome")
func player(kind: String, args: Dictionary, ans: String) -> void :
	if not _cut_89b37e_6:
		_cut_89b37e_6 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:player")
func reload(d: = {}) -> void :
	if not _cut_89b37e_7:
		_cut_89b37e_7 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:reload")
func take(ls: Array) -> void :
	if not _cut_89b37e_8:
		_cut_89b37e_8 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:take")
func _stamp(k: String, d: Dictionary) -> void :
	if not _cut_89b37e_9:
		_cut_89b37e_9 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:_stamp")
static func hm_of(clock: float) -> String:
	if not _cut_89b37e_10:
		_cut_89b37e_10 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:hm_of")
	var _cut: String
	return _cut
static func side_of(dec: String) -> int:
	if not _cut_89b37e_11:
		_cut_89b37e_11 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:side_of")
	var _cut: int
	return _cut
func shown(snap: Dictionary) -> void :
	if not _cut_89b37e_12:
		_cut_89b37e_12 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:shown")
func publish(snap: Dictionary) -> void :
	if not _cut_89b37e_13:
		_cut_89b37e_13 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:publish")
func flush_pending(force: = false) -> void :
	if not _cut_89b37e_14:
		_cut_89b37e_14 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:flush_pending")
func _flush(force: bool, snap) -> void :
	if not _cut_89b37e_15:
		_cut_89b37e_15 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:_flush")
func _store_here(text: PackedStringArray) -> void :
	if not _cut_89b37e_16:
		_cut_89b37e_16 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:_store_here")
func _store_job(f: FileAccess, s: String, _keep: RefCounted) -> void :
	if not _cut_89b37e_17:
		_cut_89b37e_17 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:_store_job")
func _settle() -> void :
	if not _cut_89b37e_18:
		_cut_89b37e_18 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:_settle")
func close() -> void :
	if not _cut_89b37e_19:
		_cut_89b37e_19 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:close")
static func flush_now() -> void :
	if not _cut_89b37e_20:
		_cut_89b37e_20 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:flush_now")
func _target() -> String:
	if not _cut_89b37e_21:
		_cut_89b37e_21 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:_target")
	var _cut: String
	return _cut
func _begin(p: String) -> void :
	if not _cut_89b37e_22:
		_cut_89b37e_22 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:_begin")
func _prune(dir: String) -> void :
	if not _cut_89b37e_23:
		_cut_89b37e_23 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:_prune")
func _open_part() -> void :
	if not _cut_89b37e_24:
		_cut_89b37e_24 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:_open_part")
func _rotate() -> void :
	if not _cut_89b37e_25:
		_cut_89b37e_25 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:_rotate")
func _put(s: String) -> void :
	if not _cut_89b37e_26:
		_cut_89b37e_26 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:_put")
func _note_day() -> void :
	if not _cut_89b37e_27:
		_cut_89b37e_27 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:_note_day")
func head() -> Dictionary:
	if not _cut_89b37e_28:
		_cut_89b37e_28 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:head")
	var _cut: Dictionary
	return _cut
static func _campaign_of(w: CampaignWar) -> Node:
	if not _cut_89b37e_29:
		_cut_89b37e_29 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:_campaign_of")
	var _cut: Node
	return _cut
func flush_to(p: String) -> bool:
	if not _cut_89b37e_30:
		_cut_89b37e_30 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:flush_to")
	var _cut: bool
	return _cut
func canonical() -> String:
	if not _cut_89b37e_31:
		_cut_89b37e_31 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:canonical")
	var _cut: String
	return _cut
static func canonical_of(ls: Array) -> String:
	if not _cut_89b37e_32:
		_cut_89b37e_32 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:canonical_of")
	var _cut: String
	return _cut
static func plain(v):
	if not _cut_89b37e_33:
		_cut_89b37e_33 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:plain")
static func _clean(s: String) -> String:
	if not _cut_89b37e_34:
		_cut_89b37e_34 = true
		print("[demo-cut] res://scripts/core/campaign_mind_journal.gd:_clean")
	var _cut: String
	return _cut
