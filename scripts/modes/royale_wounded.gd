class_name RoyaleWounded
extends RefCounted


static var _cut_39343d_1: bool = false
static var _cut_39343d_2: bool = false
static var _cut_39343d_3: bool = false
static var _cut_39343d_4: bool = false
static var _cut_39343d_5: bool = false
static var _cut_39343d_6: bool = false
static var _cut_39343d_7: bool = false
static var _cut_39343d_8: bool = false
static var _cut_39343d_9: bool = false
static var _cut_39343d_10: bool = false
static var _cut_39343d_11: bool = false
const SEE_R: = 60.0
const MEDIC_K: = 1.6
const AI_SAFE_R: = 45.0
const AI_REACH: = 55.0
const AI_EVERY: = 4.0
static var off: bool = UserArgs.args.has("--noroyalewounded")
var royale: Royale = null
var game: Node = null
var _taking: = {}
var ordered: = 0
var taken: = 0
var refused: = 0
var _ai_t: = {}
func _init(r: Royale) -> void :
	if not _cut_39343d_1:
		_cut_39343d_1 = true
		print("[demo-cut] res://scripts/modes/royale_wounded.gd:_init")
func why_not(team: int, m: Soldier) -> String:
	if not _cut_39343d_2:
		_cut_39343d_2 = true
		print("[demo-cut] res://scripts/modes/royale_wounded.gd:why_not")
	var _cut: String
	return _cut
func seen_by(team: int, most: = 8) -> Array:
	if not _cut_39343d_3:
		_cut_39343d_3 = true
		print("[demo-cut] res://scripts/modes/royale_wounded.gd:seen_by")
	var _cut: Array
	return _cut
func being_taken(m: Soldier) -> bool:
	if not _cut_39343d_4:
		_cut_39343d_4 = true
		print("[demo-cut] res://scripts/modes/royale_wounded.gd:being_taken")
	var _cut: bool
	return _cut
func busy(team: int) -> bool:
	if not _cut_39343d_5:
		_cut_39343d_5 = true
		print("[demo-cut] res://scripts/modes/royale_wounded.gd:busy")
	var _cut: bool
	return _cut
func taking_by(h) -> bool:
	if not _cut_39343d_6:
		_cut_39343d_6 = true
		print("[demo-cut] res://scripts/modes/royale_wounded.gd:taking_by")
	var _cut: bool
	return _cut
func order(team: int, m: Soldier, held: Array) -> String:
	if not _cut_39343d_7:
		_cut_39343d_7 = true
		print("[demo-cut] res://scripts/modes/royale_wounded.gd:order")
	var _cut: String
	return _cut
func tick(step: float) -> void :
	if not _cut_39343d_8:
		_cut_39343d_8 = true
		print("[demo-cut] res://scripts/modes/royale_wounded.gd:tick")
func revived(medic: Soldier, m: Soldier) -> void :
	if not _cut_39343d_9:
		_cut_39343d_9 = true
		print("[demo-cut] res://scripts/modes/royale_wounded.gd:revived")
func ai_take(team: int, now: float) -> bool:
	if not _cut_39343d_10:
		_cut_39343d_10 = true
		print("[demo-cut] res://scripts/modes/royale_wounded.gd:ai_take")
	var _cut: bool
	return _cut
func report() -> String:
	if not _cut_39343d_11:
		_cut_39343d_11 = true
		print("[demo-cut] res://scripts/modes/royale_wounded.gd:report")
	var _cut: String
	return _cut
