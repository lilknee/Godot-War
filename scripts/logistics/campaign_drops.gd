class_name CampaignDrops
extends CampaignSystem


static var _cut_e5094f_1: bool = false
static var _cut_e5094f_2: bool = false
static var _cut_e5094f_3: bool = false
static var _cut_e5094f_4: bool = false
static var _cut_e5094f_5: bool = false
static var _cut_e5094f_6: bool = false
static var _cut_e5094f_7: bool = false
static var _cut_e5094f_8: bool = false
static var _cut_e5094f_9: bool = false
var owed: Array = []
var _sent: = [{}, {}]
var _t: = 0.0
var _said_id: = -1
var _said_by: = 0
var paid: = 0.0
var sent_n: = 0
const EVERY: = 6.0
const REACH: = 3000.0
func _init() -> void :
	if not _cut_e5094f_1:
		_cut_e5094f_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_drops.gd:_init")
func live(c, delta: float) -> void :
	if not _cut_e5094f_2:
		_cut_e5094f_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_drops.gd:live")
func _pay(c) -> void :
	if not _cut_e5094f_3:
		_cut_e5094f_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_drops.gd:_pay")
func _tend(c, side: int, d) -> void :
	if not _cut_e5094f_4:
		_cut_e5094f_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_drops.gd:_tend")
func _nearest(side: int, at: Vector2, leaving: bool) -> CampaignUnit:
	if not _cut_e5094f_5:
		_cut_e5094f_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_drops.gd:_nearest")
	var _cut: CampaignUnit
	return _cut
func _free(u: CampaignUnit) -> bool:
	if not _cut_e5094f_6:
		_cut_e5094f_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_drops.gd:_free")
	var _cut: bool
	return _cut
func _can_leave(u: CampaignUnit) -> bool:
	if not _cut_e5094f_7:
		_cut_e5094f_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_drops.gd:_can_leave")
	var _cut: bool
	return _cut
func _let_go(was: Dictionary) -> void :
	if not _cut_e5094f_8:
		_cut_e5094f_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_drops.gd:_let_go")
func ai_rows() -> PackedStringArray:
	if not _cut_e5094f_9:
		_cut_e5094f_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_drops.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
