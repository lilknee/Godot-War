class_name CampaignSave
extends RefCounted


static var _cut_c30951_1: bool = false
static var _cut_c30951_2: bool = false
static var _cut_c30951_3: bool = false
static var _cut_c30951_4: bool = false
static var _cut_c30951_5: bool = false
static var _cut_c30951_6: bool = false
static var _cut_c30951_7: bool = false
static var _cut_c30951_8: bool = false
static var _cut_c30951_9: bool = false
static var _cut_c30951_10: bool = false
static var _cut_c30951_11: bool = false
static var _cut_c30951_12: bool = false
static var _cut_c30951_13: bool = false
static var _cut_c30951_14: bool = false
static var _cut_c30951_15: bool = false
static var _cut_c30951_16: bool = false
static var _cut_c30951_17: bool = false
static var _cut_c30951_18: bool = false
static var _cut_c30951_19: bool = false
static var _cut_c30951_20: bool = false
static var _cut_c30951_21: bool = false
static var _cut_c30951_22: bool = false
static var _cut_c30951_23: bool = false
static var _cut_c30951_24: bool = false
static var _cut_c30951_25: bool = false
static var _cut_c30951_26: bool = false
const VERSION: = 2
const V1_UNITS: = ["rifles", "mg", "at", "mortar", "recon", "tanks", "ifv"]
const V1_CLASSES: = ["RIFLEMAN", "LMG", "MARKSMAN", "MEDIC", "SUPPORT", "ROCKET", "DRONE", 
	"MORTAR", "MORTAR_AMMO", "MEDEVAC", "ENGINEER", "CREW", "PORTER", "MANPADS", "ATGM", "ATGM_AMMO"]
const V1_HULLS: = ["TANK", "APC", "TRUCK", "GRAD", "TECHNICAL", "ARTILLERY", "HIND", "LEOPARD", "BMP", 
	"BRADLEY", "AMMO", "RADAR", "T90", "SAM", "BRIDGE", "APACHE", "BLACKHAWK"]
const PATH: = "user://campaigns/front.json"
const TEST_PATH: = "user://campaigns/test.json"
static var path: = PATH
static func exists() -> bool:
	if not _cut_c30951_1:
		_cut_c30951_1 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:exists")
	var _cut: bool
	return _cut
static func save(c) -> bool:
	if not _cut_c30951_2:
		_cut_c30951_2 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:save")
	var _cut: bool
	return _cut
static func to_dict(c) -> Dictionary:
	if not _cut_c30951_3:
		_cut_c30951_3 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:to_dict")
	var _cut: Dictionary
	return _cut
static func _tickets_out(c) -> Array:
	if not _cut_c30951_4:
		_cut_c30951_4 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_tickets_out")
	var _cut: Array
	return _cut
static func _pow_out(e: Dictionary) -> Dictionary:
	if not _cut_c30951_5:
		_cut_c30951_5 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_pow_out")
	var _cut: Dictionary
	return _cut
static func _pow_in(e: Dictionary) -> Dictionary:
	if not _cut_c30951_6:
		_cut_c30951_6 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_pow_in")
	var _cut: Dictionary
	return _cut
static func _man_out(m: Dictionary) -> Dictionary:
	if not _cut_c30951_7:
		_cut_c30951_7 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_man_out")
	var _cut: Dictionary
	return _cut
static func _hull_out(h: Dictionary) -> Dictionary:
	if not _cut_c30951_8:
		_cut_c30951_8 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_hull_out")
	var _cut: Dictionary
	return _cut
static func _class_name(k: int) -> String:
	if not _cut_c30951_9:
		_cut_c30951_9 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_class_name")
	var _cut: String
	return _cut
static func _hull_name(k: int) -> String:
	if not _cut_c30951_10:
		_cut_c30951_10 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_hull_name")
	var _cut: String
	return _cut
static func _class_of(n) -> int:
	if not _cut_c30951_11:
		_cut_c30951_11 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_class_of")
	var _cut: int
	return _cut
static func _hull_of(n) -> int:
	if not _cut_c30951_12:
		_cut_c30951_12 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_hull_of")
	var _cut: int
	return _cut
static func _man_in(m: Dictionary) -> Dictionary:
	if not _cut_c30951_13:
		_cut_c30951_13 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_man_in")
	var _cut: Dictionary
	return _cut
static func _systems_out(w: CampaignWar, c = null, live_s: = -1) -> Dictionary:
	if not _cut_c30951_14:
		_cut_c30951_14 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_systems_out")
	var _cut: Dictionary
	return _cut
static func _upgrade(d: Dictionary) -> Dictionary:
	if not _cut_c30951_15:
		_cut_c30951_15 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_upgrade")
	var _cut: Dictionary
	return _cut
static func _upgrade_1(d: Dictionary) -> Dictionary:
	if not _cut_c30951_16:
		_cut_c30951_16 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_upgrade_1")
	var _cut: Dictionary
	return _cut
static func _b64(bytes: PackedByteArray) -> String:
	if not _cut_c30951_17:
		_cut_c30951_17 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_b64")
	var _cut: String
	return _cut
static func _raw(s: String) -> PackedByteArray:
	if not _cut_c30951_18:
		_cut_c30951_18 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_raw")
	var _cut: PackedByteArray
	return _cut
static func _plans(list: Array) -> Array:
	if not _cut_c30951_19:
		_cut_c30951_19 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_plans")
	var _cut: Array
	return _cut
static func _lines_out(list: Array) -> Array:
	if not _cut_c30951_20:
		_cut_c30951_20 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_lines_out")
	var _cut: Array
	return _cut
static func _hqs_out(list: Array) -> Array:
	if not _cut_c30951_21:
		_cut_c30951_21 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_hqs_out")
	var _cut: Array
	return _cut
static func _radio_line(r: Dictionary) -> Dictionary:
	if not _cut_c30951_22:
		_cut_c30951_22 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_radio_line")
	var _cut: Dictionary
	return _cut
static func _v2(a) -> Vector2:
	if not _cut_c30951_23:
		_cut_c30951_23 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:_v2")
	var _cut: Vector2
	return _cut
static func load_into(c) -> bool:
	if not _cut_c30951_24:
		_cut_c30951_24 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:load_into")
	var _cut: bool
	return _cut
static func sides(fallback: Array) -> Array:
	if not _cut_c30951_25:
		_cut_c30951_25 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:sides")
	var _cut: Array
	return _cut
static func header() -> Dictionary:
	if not _cut_c30951_26:
		_cut_c30951_26 = true
		print("[demo-cut] res://scripts/core/campaign_save.gd:header")
	var _cut: Dictionary
	return _cut
