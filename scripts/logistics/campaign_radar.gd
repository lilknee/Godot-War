class_name CampaignRadar
extends CampaignSystem


static var _cut_bba27c_1: bool = false
static var _cut_bba27c_2: bool = false
static var _cut_bba27c_3: bool = false
static var _cut_bba27c_4: bool = false
static var _cut_bba27c_5: bool = false
static var _cut_bba27c_6: bool = false
static var _cut_bba27c_7: bool = false
static var _cut_bba27c_8: bool = false
static var _cut_bba27c_9: bool = false
static var _cut_bba27c_10: bool = false
static var _cut_bba27c_11: bool = false
static var _cut_bba27c_12: bool = false
static var _cut_bba27c_13: bool = false
static var _cut_bba27c_14: bool = false
static var _cut_bba27c_15: bool = false
static var _cut_bba27c_16: bool = false
static var _cut_bba27c_17: bool = false
static var _cut_bba27c_18: bool = false
static var _cut_bba27c_19: bool = false
static var _cut_bba27c_20: bool = false
static var _cut_bba27c_21: bool = false
static var _cut_bba27c_22: bool = false
static var _cut_bba27c_23: bool = false
const EVERY: = 2.0
const SITE_EVERY: = 120.0
const INCOMING_KEPT: = 1800.0
const INCOMING_MOST: = 600
const SAY_GAP: = 600.0
var fixes: Array = []
var _due: Array = []
var _seen_fire: = 0
var _said: = {}
var _incoming: Array = [[], []]
var fixed_n: = [0, 0]
var answered: = [0, 0]
var warned: = 0
var _acc: = 0.0
var _site_t: = [SITE_EVERY * 0.5, SITE_EVERY]
var _rings: = {}
var _line = null
var _fix_error: = 60.0
var _answer_guns: = 2
var _keep: = 0.15
var _supp: = 0.25
var _hurt: = 0.6
var _kept: = 900.0
func _init() -> void :
	if not _cut_bba27c_1:
		_cut_bba27c_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:_init")
func setup(w: CampaignWar) -> void :
	if not _cut_bba27c_2:
		_cut_bba27c_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:setup")
static func reach_of(u: CampaignUnit) -> float:
	if not _cut_bba27c_3:
		_cut_bba27c_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:reach_of")
	var _cut: float
	return _cut
static func warn_of(u: CampaignUnit) -> float:
	if not _cut_bba27c_4:
		_cut_bba27c_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:warn_of")
	var _cut: float
	return _cut
func radar_on(side: int, gun_at: Vector2, list = null) -> CampaignUnit:
	if not _cut_bba27c_5:
		_cut_bba27c_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:radar_on")
	var _cut: CampaignUnit
	return _cut
func _radars() -> Array:
	if not _cut_bba27c_6:
		_cut_bba27c_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:_radars")
	var _cut: Array
	return _cut
func step(dt: float) -> void :
	if not _cut_bba27c_7:
		_cut_bba27c_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:step")
func _new_missions() -> void :
	if not _cut_bba27c_8:
		_cut_bba27c_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:_new_missions")
func _fix(side: int, gun: CampaignUnit, r: CampaignUnit) -> void :
	if not _cut_bba27c_9:
		_cut_bba27c_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:_fix")
func _answer(side: int, at: Vector2) -> int:
	if not _cut_bba27c_10:
		_cut_bba27c_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:_answer")
	var _cut: int
	return _cut
func _land() -> void :
	if not _cut_bba27c_11:
		_cut_bba27c_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:_land")
func _site(side: int) -> void :
	if not _cut_bba27c_12:
		_cut_bba27c_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:_site")
static func want(w: CampaignWar, side: int) -> float:
	if not _cut_bba27c_13:
		_cut_bba27c_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:want")
	var _cut: float
	return _cut
func _where(p: Vector2) -> String:
	if not _cut_bba27c_14:
		_cut_bba27c_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:_where")
	var _cut: String
	return _cut
func live(c, _dt: float) -> void :
	if not _cut_bba27c_15:
		_cut_bba27c_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:live")
func _grid(c, at: Vector2) -> String:
	if not _cut_bba27c_16:
		_cut_bba27c_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:_grid")
	var _cut: String
	return _cut
func fold(_c, _s: int) -> void :
	if not _cut_bba27c_17:
		_cut_bba27c_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:fold")
func wake(_c, _s: int) -> void :
	if not _cut_bba27c_18:
		_cut_bba27c_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:wake")
func rings() -> Array:
	if not _cut_bba27c_19:
		_cut_bba27c_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:rings")
	var _cut: Array
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_bba27c_20:
		_cut_bba27c_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:publish")
func save() -> Dictionary:
	if not _cut_bba27c_21:
		_cut_bba27c_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_bba27c_22:
		_cut_bba27c_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_bba27c_23:
		_cut_bba27c_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_radar.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
