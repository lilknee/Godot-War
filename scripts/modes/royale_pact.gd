class_name RoyalePact
extends RefCounted


static var _cut_3501e1_1: bool = false
static var _cut_3501e1_2: bool = false
static var _cut_3501e1_3: bool = false
static var _cut_3501e1_4: bool = false
static var _cut_3501e1_5: bool = false
static var _cut_3501e1_6: bool = false
static var _cut_3501e1_7: bool = false
static var _cut_3501e1_8: bool = false
static var _cut_3501e1_9: bool = false
static var _cut_3501e1_10: bool = false
static var _cut_3501e1_11: bool = false
static var _cut_3501e1_12: bool = false
static var _cut_3501e1_13: bool = false
static var _cut_3501e1_14: bool = false
static var _cut_3501e1_15: bool = false
static var _cut_3501e1_16: bool = false
static var _cut_3501e1_17: bool = false
static var _cut_3501e1_18: bool = false
static var _cut_3501e1_19: bool = false
static var _cut_3501e1_20: bool = false
const BREAK_S: = 30.0
const ANSWER_S: = 30.0
const GIFTS: = [100, 250, 500]
const AI_STRONGER: = 1.6
const AI_GRUDGE: = 180.0
const AI_EVERY: = 6.0
const AI_OFFER_EVERY: = 120.0
const AI_MET_R: = 260.0
const AI_THIRD_R: = 420.0
const AI_GIVE: = 250
const AI_GIVE_HAS: = 1200.0
const AI_GIVE_LOW: = 150.0
static var off: bool = UserArgs.args.has("--noroyalepact")
static var _truce: = PackedInt32Array()
var royale: Royale = null
var game: Node = null
var ally: = {}
var ending: = {}
var offers: = {}
var _hurt: = {}
var _ai_t: = {}
var _ai_offered: = {}
var formed: = 0
var ended: = 0
var gifts: = 0
func _init(r: Royale) -> void :
	if not _cut_3501e1_1:
		_cut_3501e1_1 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:_init")
static func truce_with(team: int) -> int:
	if not _cut_3501e1_2:
		_cut_3501e1_2 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:truce_with")
	var _cut: int
	return _cut
static func clear_all() -> void :
	if not _cut_3501e1_3:
		_cut_3501e1_3 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:clear_all")
func allied(a: int, b: int) -> bool:
	if not _cut_3501e1_4:
		_cut_3501e1_4 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:allied")
	var _cut: bool
	return _cut
func ally_of(team: int) -> int:
	if not _cut_3501e1_5:
		_cut_3501e1_5 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:ally_of")
	var _cut: int
	return _cut
func all_one(sides: Array) -> bool:
	if not _cut_3501e1_6:
		_cut_3501e1_6 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:all_one")
	var _cut: bool
	return _cut
func offer(from: int, to: int) -> String:
	if not _cut_3501e1_7:
		_cut_3501e1_7 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:offer")
	var _cut: String
	return _cut
func answer(to: int, yes: bool) -> void :
	if not _cut_3501e1_8:
		_cut_3501e1_8 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:answer")
func _form(a: int, b: int) -> void :
	if not _cut_3501e1_9:
		_cut_3501e1_9 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:_form")
func end(team: int) -> void :
	if not _cut_3501e1_10:
		_cut_3501e1_10 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:end")
func give(from: int, to: int, amount: int) -> String:
	if not _cut_3501e1_11:
		_cut_3501e1_11 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:give")
	var _cut: String
	return _cut
func tick(_step: float) -> void :
	if not _cut_3501e1_12:
		_cut_3501e1_12 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:tick")
func hurt(by_team: int, victim_team: int) -> void :
	if not _cut_3501e1_13:
		_cut_3501e1_13 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:hurt")
static func _key(a: int, b: int) -> String:
	if not _cut_3501e1_14:
		_cut_3501e1_14 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:_key")
	var _cut: String
	return _cut
func ai_answer(team: int, from: int) -> String:
	if not _cut_3501e1_15:
		_cut_3501e1_15 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:ai_answer")
	var _cut: String
	return _cut
func ai_tick(s, now: float) -> void :
	if not _cut_3501e1_16:
		_cut_3501e1_16 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:ai_tick")
func _centre(s) -> Vector3:
	if not _cut_3501e1_17:
		_cut_3501e1_17 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:_centre")
	var _cut: Vector3
	return _cut
func from_host(what: String, a: int, b: int) -> void :
	if not _cut_3501e1_18:
		_cut_3501e1_18 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:from_host")
func _tell(team: int, words: String) -> void :
	if not _cut_3501e1_19:
		_cut_3501e1_19 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:_tell")
func report() -> String:
	if not _cut_3501e1_20:
		_cut_3501e1_20 = true
		print("[demo-cut] res://scripts/modes/royale_pact.gd:report")
	var _cut: String
	return _cut
