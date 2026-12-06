class_name CampaignSelCarry
extends RefCounted


static var _cut_27b121_1: bool = false
static var _cut_27b121_2: bool = false
static var _cut_27b121_3: bool = false
static var _cut_27b121_4: bool = false
static var _cut_27b121_5: bool = false
static var _cut_27b121_6: bool = false
static var on: bool = not UserArgs.args.has("--oldselcarry")
static var click_cross: bool = not UserArgs.args.has("--oldselcross")
const WAKE_S: = 4.0
var _ids: Array = []
var _until_ms: = 0
var _put: Array = []
var _out: Array = []
func cross(c, to_map: bool) -> void :
	if not _cut_27b121_1:
		_cut_27b121_1 = true
		print("[demo-cut] res://scripts/modes/campaign_sel_carry.gd:cross")
func tick(c) -> void :
	if not _cut_27b121_2:
		_cut_27b121_2 = true
		print("[demo-cut] res://scripts/modes/campaign_sel_carry.gd:tick")
static func _squad_of(c, id: int):
	if not _cut_27b121_3:
		_cut_27b121_3 = true
		print("[demo-cut] res://scripts/modes/campaign_sel_carry.gd:_squad_of")
static func _held_ids(c, cl) -> Array:
	if not _cut_27b121_4:
		_cut_27b121_4 = true
		print("[demo-cut] res://scripts/modes/campaign_sel_carry.gd:_held_ids")
	var _cut: Array
	return _cut
static func _same(a: Array, b: Array) -> bool:
	if not _cut_27b121_5:
		_cut_27b121_5 = true
		print("[demo-cut] res://scripts/modes/campaign_sel_carry.gd:_same")
	var _cut: bool
	return _cut
static func _empty_hand(cl) -> void :
	if not _cut_27b121_6:
		_cut_27b121_6 = true
		print("[demo-cut] res://scripts/modes/campaign_sel_carry.gd:_empty_hand")
