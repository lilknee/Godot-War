class_name CampaignSystem
extends RefCounted


static var _cut_cfc1ca_1: bool = false
static var _cut_cfc1ca_2: bool = false
static var _cut_cfc1ca_3: bool = false
static var _cut_cfc1ca_4: bool = false
static var _cut_cfc1ca_5: bool = false
static var _cut_cfc1ca_6: bool = false
static var _cut_cfc1ca_7: bool = false
static var _cut_cfc1ca_8: bool = false
static var _cut_cfc1ca_9: bool = false
static var _cut_cfc1ca_10: bool = false
static var _cut_cfc1ca_11: bool = false
var war: CampaignWar = null
var name: = ""
var flag: = ""
func off_switch() -> String:
	if not _cut_cfc1ca_1:
		_cut_cfc1ca_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_system.gd:off_switch")
	var _cut: String
	return _cut
func setup(w: CampaignWar) -> void :
	if not _cut_cfc1ca_2:
		_cut_cfc1ca_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_system.gd:setup")
func step(_dt: float) -> void :
	if not _cut_cfc1ca_3:
		_cut_cfc1ca_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_system.gd:step")
func order(_side: int, _kind: String, _args: Dictionary) -> Variant:
	if not _cut_cfc1ca_4:
		_cut_cfc1ca_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_system.gd:order")
	var _cut: Variant
	return _cut
func wake(_c, _s: int) -> void :
	if not _cut_cfc1ca_5:
		_cut_cfc1ca_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_system.gd:wake")
func fold(_c, _s: int) -> void :
	if not _cut_cfc1ca_6:
		_cut_cfc1ca_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_system.gd:fold")
func live(_c, _delta: float) -> void :
	if not _cut_cfc1ca_7:
		_cut_cfc1ca_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_system.gd:live")
func publish(_snap: Dictionary) -> void :
	if not _cut_cfc1ca_8:
		_cut_cfc1ca_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_system.gd:publish")
func save() -> Dictionary:
	if not _cut_cfc1ca_9:
		_cut_cfc1ca_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_system.gd:save")
	var _cut: Dictionary
	return _cut
func restore(_d: Dictionary) -> void :
	if not _cut_cfc1ca_10:
		_cut_cfc1ca_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_system.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_cfc1ca_11:
		_cut_cfc1ca_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_system.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
