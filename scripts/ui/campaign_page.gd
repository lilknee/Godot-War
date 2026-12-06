class_name CampaignPage
extends CanvasLayer


static var _cut_62706d_1: bool = false
static var _cut_62706d_2: bool = false
static var _cut_62706d_3: bool = false
static var _cut_62706d_4: bool = false
static var _cut_62706d_5: bool = false
static var _cut_62706d_6: bool = false
static var _cut_62706d_7: bool = false
static var _cut_62706d_8: bool = false
static var _cut_62706d_9: bool = false
static var _cut_62706d_10: bool = false
static var _cut_62706d_11: bool = false
static var _cut_62706d_12: bool = false
static var _cut_62706d_13: bool = false
static var _cut_62706d_14: bool = false
static var _cut_62706d_15: bool = false
static var _cut_62706d_16: bool = false
static var _cut_62706d_17: bool = false
static var _cut_62706d_18: bool = false
static var _cut_62706d_19: bool = false
static var _cut_62706d_20: bool = false
static var _cut_62706d_21: bool = false
static var _cut_62706d_22: bool = false
static var _cut_62706d_23: bool = false
static var _cut_62706d_24: bool = false
static var _cut_62706d_25: bool = false
static var _cut_62706d_26: bool = false
static var _cut_62706d_27: bool = false
static var _cut_62706d_28: bool = false
static var _cut_62706d_29: bool = false
static var _cut_62706d_30: bool = false
static var _cut_62706d_31: bool = false
static var _cut_62706d_32: bool = false
static var _cut_62706d_33: bool = false
static var _cut_62706d_34: bool = false
static var _cut_62706d_35: bool = false
static var _cut_62706d_36: bool = false
static var _cut_62706d_37: bool = false
static var _cut_62706d_38: bool = false
static var _cut_62706d_39: bool = false
static var _cut_62706d_40: bool = false
static var _cut_62706d_41: bool = false
static var _cut_62706d_42: bool = false
static var _cut_62706d_43: bool = false
static var _cut_62706d_44: bool = false
static var _cut_62706d_45: bool = false
static var _cut_62706d_46: bool = false
static var _cut_62706d_47: bool = false
static var _cut_62706d_48: bool = false
static var _cut_62706d_49: bool = false
static var _cut_62706d_50: bool = false
static var _cut_62706d_51: bool = false
static var _cut_62706d_52: bool = false
static var _cut_62706d_53: bool = false
static var _cut_62706d_54: bool = false
static var _cut_62706d_55: bool = false
static var _cut_62706d_56: bool = false
static var _cut_62706d_57: bool = false
static var _cut_62706d_58: bool = false
static var _cut_62706d_59: bool = false
static var _cut_62706d_60: bool = false
static var _cut_62706d_61: bool = false
static var _cut_62706d_62: bool = false
static var _cut_62706d_63: bool = false
static var _cut_62706d_64: bool = false
static var _cut_62706d_65: bool = false
static var _cut_62706d_66: bool = false
static var _cut_62706d_67: bool = false
static var _cut_62706d_68: bool = false
static var _cut_62706d_69: bool = false
const BORDER: = preload("res://scripts/modes/campaign_border.gd")
signal started()
signal backed()
const PIC: = preload("res://scripts/ui/campaign_front_picture.gd")
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const AMMO_CHIPS: = preload("res://scripts/ui/ammo_chips.gd")
const GEN_VIEW: = preload("res://scripts/ui/front_gen_view.gd")
const REAL_EAST: = preload("res://scripts/world/real_east.gd")
const CAPITAL: = preload("res://scripts/world/capital.gd")
const REAL_AUTUMN: = preload("res://scripts/world/real_autumn.gd")
const MAP_DOOR: = preload("res://scripts/world/map_door.gd")
const MARGIN: = 72.0
const TITLE_Y: = 92.0
const PANEL_Y: = 124.0
const PANEL_W: = 900.0
const PAD: = 26.0
const CARD: = Vector2(184.0, 102.0)
const CARD_GAP: = 12.0
const BOARD: = Vector2(100.0, 60.0)
const BOARD_GAP: = 14.0
const BUTTON: = Vector2(204.0, 50.0)
const PHOTO_W: = 300.0
const ARRIVE: = 0.2
const SIZES: = [0, 1, 2, 3]
const BATTLES: = [40, 60, 80]
const SPEEDS: = [1.0, 2.0, 4.0, 8.0, 16.0]
const START_WORD: = {"front": "THE LIVING FRONT", "zero": "FROM YOUR FOB", "trench": "THE TRENCH WAR", 
	"onemap": "FRONTLINE ASSAULT", "assault": CityAssault.WORD, "soviet": SovietCity.WORD, 
	"industrial": IndustrialTown.WORD}
const MODE_CARD: = Vector2(152.0, 102.0)
const SIDES: = [[Faction.Kind.BLUE, Faction.Kind.RED], [Faction.Kind.RED, Faction.Kind.BLUE]]
const SIDE_WORD: = ["WEST", "EAST"]
const SIDE_SEG: = Vector2(104.0, 34.0)
const SIDE_ROW_H: = 14.0 + 34.0 + 30.0
const SIDE_COL_H: = 14.0 + 34.0 + 12.0 + 13.0 * 2.0
const MAP_IDS: = ["mode:onemap", "mode:assault", "mode:soviet", "mode:industrial", "mode:autumn", "mode:realautumn", 
	"mode:desert", "mode:desertriver", "mode:realeast", "mode:capital"]
const MAP_PIC: = {"mode:onemap": "res://Assets/UI/maps/onemap_snow.jpg", 
	"mode:assault": "res://Assets/UI/maps/city_assault.jpg", 
	"mode:soviet": "res://Assets/UI/maps/soviet_city.jpg", 
	"mode:industrial": "res://Assets/UI/maps/industrial_town.jpg", 
	"mode:autumn": "res://Assets/UI/maps/onemap_autumn.jpg", 
	"mode:realautumn": "res://Assets/UI/maps/onemap_autumn.jpg", 
	"mode:desert": "res://Assets/UI/maps/onemap_desert.jpg", 
	"mode:desertriver": "res://Assets/UI/maps/onemap_desert_river.jpg", 
	"mode:realeast": "res://Assets/UI/maps/onemap_realeast.jpg", 
	"mode:capital": "res://Assets/UI/maps/onemap_realeast.jpg"}
const MAP_LINE: = {"mode:onemap": "THE CITY AND FOUR SNOW TOWNS", 
	"mode:assault": "THE CITY ALONE, SEVEN FLAGS", 
	"mode:soviet": "A NATURAL CITY, SEVEN FLAGS", 
	"mode:industrial": "A WORKS TOWN, SEVEN FLAGS", 
	"mode:autumn": "THE CITY, WOODS AND RAVINES", 
	"mode:realautumn": "THE AUTUMN FRONT AS IT REALLY IS", 
	"mode:desert": "THE CITY, CLIFFS AND PASSES", 
	"mode:desertriver": "THE CITY IN ITS RIVER, BRIDGES", 
	"mode:realeast": "THE SNOW FRONT AS IT REALLY IS", 
	"mode:capital": "THE PARLIAMENT IN ITS CITY"}
const MAP_CARD: = Vector2(320.0, 232.0)
const MAP_WORDS_H: = 52.0
const FOOT_CLEAR: = 36.0
const SIDE_CELL_TOP: = 8.0
const TAB_H: = 30.0
const TAB_PAD: = 14.0
const TAB_GAP: = 4.0
const TAB_UP: = 24.0
const TAB_SWAP: = 0.16
const TAB_WORD: = "THE MAPS"
const TAB_PX: = 11
const MODE_SEG: = Vector2(132.0, 38.0)
const MODE_PX: = 11
const MODE_ROW_H: = 14.0 + 38.0 + 40.0
const MAP_PHOTO_SHADER: = "\nshader_type canvas_item;\nrender_mode unshaded;\nuniform float pick = 0.0;\nuniform float lift = 0.0;\nuniform float quiet = 0.0;\nuniform vec2 px = vec2(320.0, 180.0);\nuniform float cut = 7.0;\nvoid fragment() {\n\tvec4 c = COLOR;\n\tfloat y = max(dot(c.rgb, vec3(0.299, 0.587, 0.114)), 0.0);\n\tvec3 toned = vec3(pow(y, 0.72)) * vec3(1.0, 0.93, 0.80) * 0.62;\n\tvec3 col = mix(toned, c.rgb, pick);\n\tcol *= (1.0 + lift) * (1.0 - 0.45 * quiet);\n\tvec2 p = UV * px;\n\tcol *= mix(0.80, 1.0, smoothstep(0.0, 14.0, min(p.x, px.x - p.x)));\n\tfloat a = 1.0 - smoothstep(0.80, 1.0, UV.y);\n\ta *= clamp(px.x - cut + p.y - p.x + 0.5, 0.0, 1.0);\n\tCOLOR = vec4(col, c.a * a);\n}\n"




















var cfg: MatchConfig = null
var _root: Control = null
var _start = null
var _back = null
var _panel: = Rect2()
var _hits: Array = []
var _hover: = ""
var _saved: = {}
var _cards: = {}
var _photo: _Front = null
var _hair: Control = null
var _imgs: = {}
var _want: Array = []
var _arrive: = 0.0
var _rows_y: = {}
var _towns: = {}
var _gen_pick: = false
var _gen_view: GEN_VIEW = null
var _last_made: = "mode:onemap"
var _swap: = 0.0
var _swap_to: = 0.0
static var gen_code: = ""
static var infantry_last: = false
var _last_of_mode: = {false: "mode:onemap", true: "mode:assault"}
func _ready() -> void :
	if not _cut_62706d_1:
		_cut_62706d_1 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_ready")
func _add_card(id: String) -> Control:
	if not _cut_62706d_2:
		_cut_62706d_2 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_add_card")
	var _cut: Control
	return _cut
func _conquest_offered() -> bool:
	if not _cut_62706d_3:
		_cut_62706d_3 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_conquest_offered")
	var _cut: bool
	return _cut
func _has_start() -> bool:
	if not _cut_62706d_4:
		_cut_62706d_4 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_has_start")
	var _cut: bool
	return _cut
static func playtest() -> bool:
	if not _cut_62706d_5:
		_cut_62706d_5 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:playtest")
	var _cut: bool
	return _cut
static func offered_save(header: Dictionary) -> Dictionary:
	if not _cut_62706d_6:
		_cut_62706d_6 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:offered_save")
	var _cut: Dictionary
	return _cut
func _carrying() -> bool:
	if not _cut_62706d_7:
		_cut_62706d_7 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_carrying")
	var _cut: bool
	return _cut
func _start_kind() -> String:
	if not _cut_62706d_8:
		_cut_62706d_8 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_start_kind")
	var _cut: String
	return _cut
func _onemap() -> bool:
	if not _cut_62706d_9:
		_cut_62706d_9 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_onemap")
	var _cut: bool
	return _cut
func _autumn() -> bool:
	if not _cut_62706d_10:
		_cut_62706d_10 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_autumn")
	var _cut: bool
	return _cut
func _desert() -> bool:
	if not _cut_62706d_11:
		_cut_62706d_11 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_desert")
	var _cut: bool
	return _cut
func _desert_river() -> bool:
	if not _cut_62706d_12:
		_cut_62706d_12 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_desert_river")
	var _cut: bool
	return _cut
func _capital() -> bool:
	if not _cut_62706d_13:
		_cut_62706d_13 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_capital")
	var _cut: bool
	return _cut
func _real_east() -> bool:
	if not _cut_62706d_14:
		_cut_62706d_14 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_real_east")
	var _cut: bool
	return _cut
func _real_autumn() -> bool:
	if not _cut_62706d_15:
		_cut_62706d_15 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_real_autumn")
	var _cut: bool
	return _cut
func _title() -> String:
	if not _cut_62706d_16:
		_cut_62706d_16 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_title")
	var _cut: String
	return _cut
func _assault() -> bool:
	if not _cut_62706d_17:
		_cut_62706d_17 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_assault")
	var _cut: bool
	return _cut
func _soviet() -> bool:
	if not _cut_62706d_18:
		_cut_62706d_18 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_soviet")
	var _cut: bool
	return _cut
func _industrial() -> bool:
	if not _cut_62706d_19:
		_cut_62706d_19 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_industrial")
	var _cut: bool
	return _cut
static func gen_offered() -> bool:
	if not _cut_62706d_20:
		_cut_62706d_20 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:gen_offered")
	var _cut: bool
	return _cut
func gen_tabs() -> bool:
	if not _cut_62706d_21:
		_cut_62706d_21 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:gen_tabs")
	var _cut: bool
	return _cut
static func mode_offered() -> bool:
	if not _cut_62706d_22:
		_cut_62706d_22 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:mode_offered")
	var _cut: bool
	return _cut
func _infantry() -> bool:
	if not _cut_62706d_23:
		_cut_62706d_23 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_infantry")
	var _cut: bool
	return _cut
func _shown(id: String) -> bool:
	if not _cut_62706d_24:
		_cut_62706d_24 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_shown")
	var _cut: bool
	return _cut
func _made_id() -> String:
	if not _cut_62706d_25:
		_cut_62706d_25 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_made_id")
	var _cut: String
	return _cut
func _mode_last() -> String:
	if not _cut_62706d_26:
		_cut_62706d_26 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_mode_last")
	var _cut: String
	return _cut
func _fit_mode() -> void :
	if not _cut_62706d_27:
		_cut_62706d_27 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_fit_mode")
func pick_mode(infantry: bool) -> void :
	if not _cut_62706d_28:
		_cut_62706d_28 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:pick_mode")
func mode_rect() -> Rect2:
	if not _cut_62706d_29:
		_cut_62706d_29 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:mode_rect")
	var _cut: Rect2
	return _cut
func mode_line_rect() -> Rect2:
	if not _cut_62706d_30:
		_cut_62706d_30 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:mode_line_rect")
	var _cut: Rect2
	return _cut
func _gen() -> bool:
	if not _cut_62706d_31:
		_cut_62706d_31 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_gen")
	var _cut: bool
	return _cut
func pick_tab(gen: bool) -> void :
	if not _cut_62706d_32:
		_cut_62706d_32 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:pick_tab")
func _sync_gen(instant: = false) -> void :
	if not _cut_62706d_33:
		_cut_62706d_33 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_sync_gen")
func _on_gen_changed(code: String) -> void :
	if not _cut_62706d_34:
		_cut_62706d_34 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_on_gen_changed")
func _apply_swap() -> void :
	if not _cut_62706d_35:
		_cut_62706d_35 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_apply_swap")
func settle_swap() -> void :
	if not _cut_62706d_36:
		_cut_62706d_36 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:settle_swap")
func tabs_rect() -> Rect2:
	if not _cut_62706d_37:
		_cut_62706d_37 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:tabs_rect")
	var _cut: Rect2
	return _cut
func _gen_cover(code: String) -> Texture2D:
	if not _cut_62706d_38:
		_cut_62706d_38 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_gen_cover")
	var _cut: Texture2D
	return _cut
func _grid() -> Vector2i:
	if not _cut_62706d_39:
		_cut_62706d_39 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_grid")
	var _cut: Vector2i
	return _cut
func _size() -> int:
	if not _cut_62706d_40:
		_cut_62706d_40 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_size")
	var _cut: int
	return _cut
func _side() -> int:
	if not _cut_62706d_41:
		_cut_62706d_41 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_side")
	var _cut: int
	return _cut
func _key(kind: String) -> String:
	if not _cut_62706d_42:
		_cut_62706d_42 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_key")
	var _cut: String
	return _cut
func _ask_pictures() -> void :
	if not _cut_62706d_43:
		_cut_62706d_43 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_ask_pictures")
const ONEMAP_ASPECT: = 4.0 / 3.0
func _paint(key: String) -> void :
	if not _cut_62706d_44:
		_cut_62706d_44 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_paint")
func _show_pictures() -> void :
	if not _cut_62706d_45:
		_cut_62706d_45 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_show_pictures")
func _process(delta: float) -> void :
	if not _cut_62706d_46:
		_cut_62706d_46 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_process")
func _layout() -> void :
	if not _cut_62706d_47:
		_cut_62706d_47 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_layout")
func _layout_playtest() -> void :
	if not _cut_62706d_48:
		_cut_62706d_48 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_layout_playtest")
func _map_card_w(room: float, n: int) -> float:
	if not _cut_62706d_49:
		_cut_62706d_49 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_map_card_w")
	var _cut: float
	return _cut
func _map_words_w(ids: Array) -> float:
	if not _cut_62706d_50:
		_cut_62706d_50 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_map_words_w")
	var _cut: float
	return _cut
func cut_cards() -> PackedStringArray:
	if not _cut_62706d_51:
		_cut_62706d_51 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:cut_cards")
	var _cut: PackedStringArray
	return _cut
func _side_col_w() -> float:
	if not _cut_62706d_52:
		_cut_62706d_52 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_side_col_w")
	var _cut: float
	return _cut
func _side_cell_h() -> float:
	if not _cut_62706d_53:
		_cut_62706d_53 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_side_cell_h")
	var _cut: float
	return _cut
func _layout_foot() -> void :
	if not _cut_62706d_54:
		_cut_62706d_54 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_layout_foot")
func _place_card(id: String, at: Vector2, sz: = CARD) -> void :
	if not _cut_62706d_55:
		_cut_62706d_55 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_place_card")
func card_state(id: String) -> Array:
	if not _cut_62706d_56:
		_cut_62706d_56 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:card_state")
	var _cut: Array
	return _cut
func map_line(id: String) -> String:
	if not _cut_62706d_57:
		_cut_62706d_57 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:map_line")
	var _cut: String
	return _cut
static var _map_tex: = {}
static var _map_imgs: = {}
static var _covers: = {}
static func map_picture(id: String) -> Texture2D:
	if not _cut_62706d_58:
		_cut_62706d_58 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:map_picture")
	var _cut: Texture2D
	return _cut
static func _map_image(id: String) -> Image:
	if not _cut_62706d_59:
		_cut_62706d_59 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_map_image")
	var _cut: Image
	return _cut
static func cover(id: String, sz: Vector2) -> Texture2D:
	if not _cut_62706d_60:
		_cut_62706d_60 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:cover")
	var _cut: Texture2D
	return _cut
func card_words(id: String) -> Array:
	if not _cut_62706d_61:
		_cut_62706d_61 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:card_words")
	var _cut: Array
	return _cut
func choose(id: String) -> void :
	if not _cut_62706d_62:
		_cut_62706d_62 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:choose")
func _draw_root(c: Control) -> void :
	if not _cut_62706d_63:
		_cut_62706d_63 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_draw_root")
func _draw_mode(c: Control, locked: bool) -> void :
	if not _cut_62706d_64:
		_cut_62706d_64 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_draw_mode")
func _draw_tabs(c: Control, locked: bool) -> void :
	if not _cut_62706d_65:
		_cut_62706d_65 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_draw_tabs")
func _draw_side(c: Control, x0: float, locked: bool) -> void :
	if not _cut_62706d_66:
		_cut_62706d_66 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_draw_side")
func _board(c: Control, tile: Rect2, s: int, on: bool, hot: bool, locked: bool) -> void :
	if not _cut_62706d_67:
		_cut_62706d_67 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_board")
func _hit(p: Vector2) -> Array:
	if not _cut_62706d_68:
		_cut_62706d_68 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_hit")
	var _cut: Array
	return _cut
func _input_root(e: InputEvent) -> void :
	if not _cut_62706d_69:
		_cut_62706d_69 = true
		print("[demo-cut] res://scripts/ui/campaign_page.gd:_input_root")
class _Root extends Control:
	var page: CampaignPage
	func _draw() -> void :
		pass
	func _gui_input(e: InputEvent) -> void :
		pass
	func _notification(what: int) -> void :
		pass
class _Pick extends Control:
	var page: CampaignPage = null
	var id: = ""
	var hover: = false
	var _pic: Control = null
	var _map: = ""
	func _init() -> void :
		pass
	func _ready() -> void :
		pass
	func set_picture(t: Texture2D) -> void :
		pass
	func set_map(map_id: String) -> void :
		pass
	func _fit_map() -> void :
		pass
	func _gui_input(e: InputEvent) -> void :
		pass
	func _notification(what: int) -> void :
		pass
	func _draw() -> void :
		pass
class _MapCard extends Control:
	var page: CampaignPage = null
	var id: = ""
	var hover: = false
	var _pic: _MapPhoto = null
	var _face: _MapFace = null
	func _init() -> void :
		pass
	func _ready() -> void :
		pass
	func _place() -> void :
		pass
	func photo_h() -> float:
		var _cut: float
		return _cut
	func _gui_input(e: InputEvent) -> void :
		pass
	func _notification(what: int) -> void :
		pass
	func _draw() -> void :
		pass
	func draw_face(c: CanvasItem) -> void :
		pass
class _MapPhoto extends Control:
	var tex: Texture2D = null
	static var _shader: Shader = null
	func _init() -> void :
		pass
	func tone(pick: float, lift: float, quiet: float) -> void :
		pass
	func _draw() -> void :
		pass
class _MapFace extends Control:
	var card: _MapCard = null
	func _init() -> void :
		pass
	func _draw() -> void :
		pass
class _Front extends Control:
	var tex: Texture2D = null
	static var _shader: Shader = null
	func _init() -> void :
		pass
	func set_picture(t: Texture2D) -> void :
		pass
	func _draw() -> void :
		pass
class _Hair extends Control:
	func _draw() -> void :
		pass
