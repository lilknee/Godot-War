class_name LobbyGames
extends RefCounted


static var _cut_4b4da3_1: bool = false
static var _cut_4b4da3_2: bool = false
static var _cut_4b4da3_3: bool = false
static var _cut_4b4da3_4: bool = false
static var _cut_4b4da3_5: bool = false
static var _cut_4b4da3_6: bool = false
static var _cut_4b4da3_7: bool = false
static var _cut_4b4da3_8: bool = false
static var _cut_4b4da3_9: bool = false
static var _cut_4b4da3_10: bool = false
static var _cut_4b4da3_11: bool = false
static var _cut_4b4da3_12: bool = false
static var _cut_4b4da3_13: bool = false
static var _cut_4b4da3_14: bool = false
static var _cut_4b4da3_15: bool = false
static var _cut_4b4da3_16: bool = false
static var _cut_4b4da3_17: bool = false
static var _cut_4b4da3_18: bool = false
static var _cut_4b4da3_19: bool = false
static var _cut_4b4da3_20: bool = false
static var _cut_4b4da3_21: bool = false
static var _cut_4b4da3_22: bool = false
static var _cut_4b4da3_23: bool = false
static var _cut_4b4da3_24: bool = false
static var _cut_4b4da3_25: bool = false
static var _cut_4b4da3_26: bool = false
static var _cut_4b4da3_27: bool = false
static var old_ui: bool = UserArgs.args.has("--oldlobbygame")
const FRONTLINES: = "FRONTLINES"
const KEY_FRONT: = "fmap"
const PIC_FRONT: = "res://Assets/UI/maps/onemap_snow.jpg"
const PIC_CITY: = "res://Assets/UI/maps/city_assault.jpg"
const PIC_SOVIET: = "res://Assets/UI/maps/soviet_city.jpg"
const PIC_INDUSTRIAL: = "res://Assets/UI/maps/industrial_town.jpg"
const PIC_DESERT: = "res://Assets/UI/maps/onemap_desert.jpg"
const PIC_DESERT_RIVER: = "res://Assets/UI/maps/onemap_desert_river.jpg"
const REAL_EAST: = preload("res://scripts/world/real_east.gd")
const PIC_REAL_EAST: = "res://Assets/UI/maps/onemap_realeast.jpg"
const CAPITAL: = preload("res://scripts/world/capital.gd")
const PIC_CAPITAL: = "res://Assets/UI/maps/onemap_realeast.jpg"
const MAP_DOOR: = preload("res://scripts/world/map_door.gd")
static func on() -> bool:
	if not _cut_4b4da3_1:
		_cut_4b4da3_1 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:on")
	var _cut: bool
	return _cut
static func games() -> Array[String]:
	if not _cut_4b4da3_2:
		_cut_4b4da3_2 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:games")
	var _cut: Array[String]
	return _cut
static func fronts() -> Array[String]:
	if not _cut_4b4da3_3:
		_cut_4b4da3_3 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:fronts")
	var _cut: Array[String]
	return _cut
static func front_gen_offered() -> bool:
	if not _cut_4b4da3_4:
		_cut_4b4da3_4 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:front_gen_offered")
	var _cut: bool
	return _cut
static func is_front_word(word: String) -> bool:
	if not _cut_4b4da3_5:
		_cut_4b4da3_5 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:is_front_word")
	var _cut: bool
	return _cut
static func game_of(word: String) -> String:
	if not _cut_4b4da3_6:
		_cut_4b4da3_6 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:game_of")
	var _cut: String
	return _cut
static func game(lb) -> String:
	if not _cut_4b4da3_7:
		_cut_4b4da3_7 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:game")
	var _cut: String
	return _cut
static func next_game(lb) -> void :
	if not _cut_4b4da3_8:
		_cut_4b4da3_8 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:next_game")
static func fronts_of(lb) -> Array[String]:
	if not _cut_4b4da3_9:
		_cut_4b4da3_9 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:fronts_of")
	var _cut: Array[String]
	return _cut
static func step_front_mode(lb) -> void :
	if not _cut_4b4da3_10:
		_cut_4b4da3_10 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:step_front_mode")
static func next_front(lb) -> void :
	if not _cut_4b4da3_11:
		_cut_4b4da3_11 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:next_front")
static func _roll_first(lb) -> void :
	if not _cut_4b4da3_12:
		_cut_4b4da3_12 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:_roll_first")
static func map_name(lb) -> String:
	if not _cut_4b4da3_13:
		_cut_4b4da3_13 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:map_name")
	var _cut: String
	return _cut
static func map_line(lb) -> String:
	if not _cut_4b4da3_14:
		_cut_4b4da3_14 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:map_line")
	var _cut: String
	return _cut
static func picture(lb) -> String:
	if not _cut_4b4da3_15:
		_cut_4b4da3_15 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:picture")
	var _cut: String
	return _cut
static func picture_texture(lb) -> Texture2D:
	if not _cut_4b4da3_16:
		_cut_4b4da3_16 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:picture_texture")
	var _cut: Texture2D
	return _cut
static func map_code(lb) -> String:
	if not _cut_4b4da3_17:
		_cut_4b4da3_17 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:map_code")
	var _cut: String
	return _cut
static func _generated(lb) -> bool:
	if not _cut_4b4da3_18:
		_cut_4b4da3_18 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:_generated")
	var _cut: bool
	return _cut
static func front_generated(lb) -> bool:
	if not _cut_4b4da3_19:
		_cut_4b4da3_19 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:front_generated")
	var _cut: bool
	return _cut
static func generated(lb) -> bool:
	if not _cut_4b4da3_20:
		_cut_4b4da3_20 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:generated")
	var _cut: bool
	return _cut
static func front_code(lb) -> String:
	if not _cut_4b4da3_21:
		_cut_4b4da3_21 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:front_code")
	var _cut: String
	return _cut
static func _gen_rows(lb, out: Array, small: = false) -> void :
	if not _cut_4b4da3_22:
		_cut_4b4da3_22 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:_gen_rows")
static func map_rows(lb) -> Array:
	if not _cut_4b4da3_23:
		_cut_4b4da3_23 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:map_rows")
	var _cut: Array
	return _cut
static func on_map_card(label: String) -> bool:
	if not _cut_4b4da3_24:
		_cut_4b4da3_24 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:on_map_card")
	var _cut: bool
	return _cut
static func _royale_word(lb) -> String:
	if not _cut_4b4da3_25:
		_cut_4b4da3_25 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:_royale_word")
	var _cut: String
	return _cut
static func _sandbox_ground() -> int:
	if not _cut_4b4da3_26:
		_cut_4b4da3_26 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:_sandbox_ground")
	var _cut: int
	return _cut
static func _sandbox_name() -> String:
	if not _cut_4b4da3_27:
		_cut_4b4da3_27 = true
		print("[demo-cut] res://scripts/core/lobby_games.gd:_sandbox_name")
	var _cut: String
	return _cut
