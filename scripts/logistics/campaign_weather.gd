class_name CampaignWeather
extends CampaignSystem


static var _cut_6da626_1: bool = false
static var _cut_6da626_2: bool = false
static var _cut_6da626_3: bool = false
static var _cut_6da626_4: bool = false
static var _cut_6da626_5: bool = false
static var _cut_6da626_6: bool = false
static var _cut_6da626_7: bool = false
static var _cut_6da626_8: bool = false
static var _cut_6da626_9: bool = false
static var _cut_6da626_10: bool = false
static var _cut_6da626_11: bool = false
static var _cut_6da626_12: bool = false
static var _cut_6da626_13: bool = false
static var _cut_6da626_14: bool = false
enum Skies{CLEAR, OVERCAST, SNOW, BLIZZARD, FOG, THAW}
const SKY_NAME: = ["clear", "overcast", "snow", "blizzard", "fog", "thaw"]
const SEASONS: = [
	{"name": "deep winter", "odds": [0.22, 0.26, 0.28, 0.1, 0.14, 0.0]}, 
	{"name": "late winter", "odds": [0.24, 0.26, 0.18, 0.04, 0.14, 0.14]}, 
	{"name": "the spring mud", "odds": [0.24, 0.26, 0.04, 0.0, 0.16, 0.3]}, 
]
const FOOT_K: = [1.0, 1.0, 0.88, 0.65, 0.95, 0.8]
const HULL_K: = [1.0, 1.0, 0.9, 0.7, 0.95, 0.55]
const SIGHT_K: = [1.0, 0.92, 0.75, 0.45, 0.4, 0.9]
const SNOW_DENSITY: = [0.0, 0.0, 1.0, 2.0, 0.0, 0.35]
static var sky: = Skies.CLEAR
static var sight_k: = 1.0
static var _foot_k: = 1.0
static var _hull_k: = 1.0
var season: = 0
var left: = 3600.0
var _season_t: = 0.0
var _rng: = RandomNumberGenerator.new()
var _live_sky: = -1
func _init() -> void :
	if not _cut_6da626_1:
		_cut_6da626_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_weather.gd:_init")
func setup(w: CampaignWar) -> void :
	if not _cut_6da626_2:
		_cut_6da626_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_weather.gd:setup")
static func speed_for(hull: bool) -> float:
	if not _cut_6da626_3:
		_cut_6da626_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_weather.gd:speed_for")
	var _cut: float
	return _cut
static func flyable() -> bool:
	if not _cut_6da626_4:
		_cut_6da626_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_weather.gd:flyable")
	var _cut: bool
	return _cut
static func attack_odds_k() -> float:
	if not _cut_6da626_5:
		_cut_6da626_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_weather.gd:attack_odds_k")
	var _cut: float
	return _cut
func step(dt: float) -> void :
	if not _cut_6da626_6:
		_cut_6da626_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_weather.gd:step")
static func night_k(hour: float) -> float:
	if not _cut_6da626_7:
		_cut_6da626_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_weather.gd:night_k")
	var _cut: float
	return _cut
func _apply() -> void :
	if not _cut_6da626_8:
		_cut_6da626_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_weather.gd:_apply")
func wake(c, _s: int) -> void :
	if not _cut_6da626_9:
		_cut_6da626_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_weather.gd:wake")
func live(c, _dt: float) -> void :
	if not _cut_6da626_10:
		_cut_6da626_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_weather.gd:live")
func publish(snap: Dictionary) -> void :
	if not _cut_6da626_11:
		_cut_6da626_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_weather.gd:publish")
func save() -> Dictionary:
	if not _cut_6da626_12:
		_cut_6da626_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_weather.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_6da626_13:
		_cut_6da626_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_weather.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_6da626_14:
		_cut_6da626_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_weather.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
