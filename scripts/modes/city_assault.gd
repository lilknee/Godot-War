class_name CityAssault
extends RefCounted


static var _cut_388280_1: bool = false
static var _cut_388280_2: bool = false
static var _cut_388280_3: bool = false
static var _cut_388280_4: bool = false
static var _cut_388280_5: bool = false
static var _cut_388280_6: bool = false
static var _cut_388280_7: bool = false
static var _cut_388280_8: bool = false
static var _cut_388280_9: bool = false
static var _cut_388280_10: bool = false
static var _cut_388280_11: bool = false
static var _cut_388280_12: bool = false
static var _cut_388280_13: bool = false
static var _cut_388280_14: bool = false
static var _cut_388280_15: bool = false
static var on: = false
const GRID: = 3
const WORD: = "CITY ASSAULT"
const RULES: = ["HOLD ALL SEVEN FLAGS FIVE MINUTES TO WIN", "NO AIR, NO HEAVY GUNS: MORTARS ONLY", 
	"ONE TANK, TWO BMPS, SIX OTHER VEHICLES"]
static func rules() -> Array:
	if not _cut_388280_1:
		_cut_388280_1 = true
		print("[demo-cut] res://scripts/modes/city_assault.gd:rules")
	var _cut: Array
	return _cut
const BASE_OFF: = 470.0
const ROAD_ACROSS: = 0.72
const ROAD_OUT: = 0.92
const FOB_APART: = 160.0
const FOB_KEEP: = 110.0
const HOLD_S: = 300.0
const HOLD_STEP: = 1.0
const BANNED: = ["heli", "artillery", "grad", "tos", "air_defence", "manpads", "sam"]
enum Hull{NONE, TANK, BMP, VEHICLE}
const LIMITS: = {Hull.TANK: 1, Hull.BMP: 2, Hull.VEHICLE: 6}
const LIMIT_WORD: = {Hull.TANK: "TANK", Hull.BMP: "BMP", Hull.VEHICLE: "VEHICLE"}
const CAP_BASE: = 56
const CAP_FLAG: = 4
static var cap_base: int = ( func() -> int:
	for a in UserArgs.args:
		if a.begins_with("--assaultcap="):
			return int(a.substr(13))
	return CAP_BASE).call()
const PAY_FLAG: = 40.0
const MEN_FLAG: = 21.4
static func sync(cfg: MatchConfig) -> void :
	if not _cut_388280_2:
		_cut_388280_2 = true
		print("[demo-cut] res://scripts/modes/city_assault.gd:sync")
static func asked() -> bool:
	if not _cut_388280_3:
		_cut_388280_3 = true
		print("[demo-cut] res://scripts/modes/city_assault.gd:asked")
	var _cut: bool
	return _cut
static func units() -> bool:
	if not _cut_388280_4:
		_cut_388280_4 = true
		print("[demo-cut] res://scripts/modes/city_assault.gd:units")
	var _cut: bool
	return _cut
static func fields(d: Dictionary) -> bool:
	if not _cut_388280_5:
		_cut_388280_5 = true
		print("[demo-cut] res://scripts/modes/city_assault.gd:fields")
	var _cut: bool
	return _cut
static func hull_of(d: Dictionary) -> int:
	if not _cut_388280_6:
		_cut_388280_6 = true
		print("[demo-cut] res://scripts/modes/city_assault.gd:hull_of")
	var _cut: int
	return _cut
static var per_player_on: bool = not UserArgs.args.has("--oldsidelimits")
static func most_of(kind: int, side: int, force: int) -> int:
	if not _cut_388280_7:
		_cut_388280_7 = true
		print("[demo-cut] res://scripts/modes/city_assault.gd:most_of")
	var _cut: int
	return _cut
static func side_most(kind: int, side: int) -> int:
	if not _cut_388280_8:
		_cut_388280_8 = true
		print("[demo-cut] res://scripts/modes/city_assault.gd:side_most")
	var _cut: int
	return _cut
static func count(war, side: int, kind: int, force: = -1) -> int:
	if not _cut_388280_9:
		_cut_388280_9 = true
		print("[demo-cut] res://scripts/modes/city_assault.gd:count")
	var _cut: int
	return _cut
static func why_not(war, side: int, d: Dictionary) -> String:
	if not _cut_388280_10:
		_cut_388280_10 = true
		print("[demo-cut] res://scripts/modes/city_assault.gd:why_not")
	var _cut: String
	return _cut
static func role_open(war, side: int, role: int) -> bool:
	if not _cut_388280_11:
		_cut_388280_11 = true
		print("[demo-cut] res://scripts/modes/city_assault.gd:role_open")
	var _cut: bool
	return _cut
static func limits_of(war, side: int, force: = -1) -> Array:
	if not _cut_388280_12:
		_cut_388280_12 = true
		print("[demo-cut] res://scripts/modes/city_assault.gd:limits_of")
	var _cut: Array
	return _cut
static func card_limit(d: Dictionary, limits: Array) -> String:
	if not _cut_388280_13:
		_cut_388280_13 = true
		print("[demo-cut] res://scripts/modes/city_assault.gd:card_limit")
	var _cut: String
	return _cut
static func flags_held(war, side: int) -> int:
	if not _cut_388280_14:
		_cut_388280_14 = true
		print("[demo-cut] res://scripts/modes/city_assault.gd:flags_held")
	var _cut: int
	return _cut
static func flags_all(war) -> int:
	if not _cut_388280_15:
		_cut_388280_15 = true
		print("[demo-cut] res://scripts/modes/city_assault.gd:flags_all")
	var _cut: int
	return _cut
