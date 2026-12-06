class_name CampaignWounded
extends CampaignSystem


static var _cut_d74512_1: bool = false
static var _cut_d74512_2: bool = false
static var _cut_d74512_3: bool = false
static var _cut_d74512_4: bool = false
const CARRY_SPEED: = 1.2
const CUT_OFF: = 3000.0
const DIE_CUT_OFF: = 0.35
var died: = 0
var carried: = 0
func _init() -> void :
	if not _cut_d74512_1:
		_cut_d74512_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_wounded.gd:_init")
func step(_dt: float) -> void :
	if not _cut_d74512_2:
		_cut_d74512_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_wounded.gd:step")
func save() -> Dictionary:
	if not _cut_d74512_3:
		_cut_d74512_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_wounded.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_d74512_4:
		_cut_d74512_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_wounded.gd:restore")
