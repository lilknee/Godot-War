class_name CampaignSquadIcons
extends Control


static var _cut_1fad9e_1: bool = false
static var _cut_1fad9e_2: bool = false
static var _cut_1fad9e_3: bool = false
static var _cut_1fad9e_4: bool = false
static var _cut_1fad9e_5: bool = false
static var _cut_1fad9e_6: bool = false
static var _cut_1fad9e_7: bool = false
static var _cut_1fad9e_8: bool = false
const FROM: = 158.0
const WHOLE: = 188.0
const OPACITY: = 0.6
const LIFT: = 30.0
static var enabled: = not UserArgs.args.has("--nosquadicons")
static var trace: = false
var drawn: = {}
var drawn_n: = 0
var drawn_a: = 0.0
var c = null
var _by_id: = {}
var _publish_seen: = -1
func setup(campaign) -> void :
	if not _cut_1fad9e_1:
		_cut_1fad9e_1 = true
		print("[demo-cut] res://scripts/ui/campaign_squad_icons.gd:setup")
func _can() -> bool:
	if not _cut_1fad9e_2:
		_cut_1fad9e_2 = true
		print("[demo-cut] res://scripts/ui/campaign_squad_icons.gd:_can")
	var _cut: bool
	return _cut
func share() -> float:
	if not _cut_1fad9e_3:
		_cut_1fad9e_3 = true
		print("[demo-cut] res://scripts/ui/campaign_squad_icons.gd:share")
	var _cut: float
	return _cut
func lift_now() -> float:
	if not _cut_1fad9e_4:
		_cut_1fad9e_4 = true
		print("[demo-cut] res://scripts/ui/campaign_squad_icons.gd:lift_now")
	var _cut: float
	return _cut
func _process(_delta: float) -> void :
	if not _cut_1fad9e_5:
		_cut_1fad9e_5 = true
		print("[demo-cut] res://scripts/ui/campaign_squad_icons.gd:_process")
func _up(id: int) -> bool:
	if not _cut_1fad9e_6:
		_cut_1fad9e_6 = true
		print("[demo-cut] res://scripts/ui/campaign_squad_icons.gd:_up")
	var _cut: bool
	return _cut
func list() -> Array:
	if not _cut_1fad9e_7:
		_cut_1fad9e_7 = true
		print("[demo-cut] res://scripts/ui/campaign_squad_icons.gd:list")
	var _cut: Array
	return _cut
func _draw() -> void :
	if not _cut_1fad9e_8:
		_cut_1fad9e_8 = true
		print("[demo-cut] res://scripts/ui/campaign_squad_icons.gd:_draw")
