class_name CampaignSupplyWatch
extends CampaignSystem


static var _cut_3f1426_1: bool = false
static var _cut_3f1426_2: bool = false
static var _cut_3f1426_3: bool = false
static var _cut_3f1426_4: bool = false
static var _cut_3f1426_5: bool = false
static var _cut_3f1426_6: bool = false
static var _cut_3f1426_7: bool = false
const EVERY: = 30.0
const STARVED: = 0.3
const STARVED_FOR: = 90.0
var why: = {}
var runs: = [0, 0]
var _low_since: = {}
var _t: = 0.0
func _init() -> void :
	if not _cut_3f1426_1:
		_cut_3f1426_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_supply_watch.gd:_init")
func step(dt: float) -> void :
	if not _cut_3f1426_2:
		_cut_3f1426_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_supply_watch.gd:step")
func _run(f: Dictionary, eco, L: CampaignLogistics) -> bool:
	if not _cut_3f1426_3:
		_cut_3f1426_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_supply_watch.gd:_run")
	var _cut: bool
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_3f1426_4:
		_cut_3f1426_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_supply_watch.gd:publish")
func save() -> Dictionary:
	if not _cut_3f1426_5:
		_cut_3f1426_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_supply_watch.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_3f1426_6:
		_cut_3f1426_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_supply_watch.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_3f1426_7:
		_cut_3f1426_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_supply_watch.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
