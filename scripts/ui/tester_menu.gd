class_name TesterMenu
extends CanvasLayer





































signal play_pressed(map: int)

signal tutorial_pressed()

signal campaign_pressed()
signal royale_pressed()

signal benchmark_pressed()

signal hunt_pressed(slots: HuntSlots)

signal defend_pressed(setup: DefendSetup)


signal auto_battle_pressed(spectate: bool)

signal quit_pressed()


signal host_pressed()

signal join_requested(address: String)

signal leave_pressed()


signal join_page_toggled(on: bool)

signal mode_toggled()

signal invite_copy_pressed()

signal let_in_requested(code: String)

signal return_copy_pressed()

signal graphics_changed(preset: int)


signal display_toggled()


signal aa_changed(mode: int)

signal res_changed(full: bool)

signal cam_speed_changed(speed: float)


signal fps_changed(cap: int)



signal show_fps_changed(on: bool)
signal reports_changed(on: bool)
signal reports_name_changed(name: String)

signal vsync_changed(on: bool)


signal cleanup_changed(idx: int)



signal markers_changed(idx: int)


signal marks_opacity_changed(level: float)


signal bubbles_changed(on: bool)





signal soldier_ui_changed(on: bool)


signal blood_changed(on: bool)

signal record_replays_changed(on: bool)



signal reflections_changed(on: bool)



signal voice_changed(level: float)







const FIRST_PRESET: = Quality.Preset.POTATO
const LAST_PRESET: = Quality.Preset.EXTREME


const PRESET_NOTE: = [
	"for old or very weak laptops: no shadows, low resolution", 
	"hard shadows, low resolution, fewer effects", 
	"reduced resolution, no bloom", 
	"balanced: resolution capped for speed, sharp upscale", 
	"the default: sharper shadows, more resolution", 
	"full screen resolution, soft shadows, 4x MSAA, SSAO", 
	"full resolution, 8x MSAA, sharpest texture filtering", 
	"renders at twice your screen resolution: needs a strong GPU", 
]




























































enum Map{WINTER, DESERT, VILLAGES, FARMS, GRASS, RIVERS, CITY, FRONT, AUTUMN, DESERTMAP, DESERTRIVER, NEWMAP, SOVIET, 
	INDUSTRIAL, CITYWORKS, REALEAST, CAPITAL, REALAUTUMN}
const MAP_NAME: = ["TOWNS AND TRENCHES", "DESERT TOWNS", "VILLAGES", "SNOW FARMS", 
	"COUNTRYSIDE", "RIVERS", "CITY ASSAULT", "FRONTLINE ASSAULT", "AUTUMN", "DESERT", "DESERT RIVER", "MAP GENERATOR", 
	SovietCity.WORD, IndustrialTown.WORD, WildFlank.WORD, "EASTERN FRONT VILLAGE", "THE CAPITAL", "REALISTIC AUTUMN"]





const MAP_OLD_NAME: = {"REALISTIC EAST SNOW": Map.REALEAST, "EASTERN FRONTLINE VILLAGE": Map.REALEAST}

const DEMO_MAP: = Map.CITYWORKS
static var old_demo_map: = UserArgs.args.has("--olddemomap")

const MAP_NOTE: = [
	"Winter. One village in the middle, trenches round it.", 
	"Desert. Three towns across open country.", 
	"Desert. Villages scattered across open ground, a flag to take in every one.", 
	"Winter. Open farmland cut by tree lines, a trench belt each side.", 
	"Grassland. Three villages across open country in the evening sun.", 
	"Grassland. Rivers through open country, crossed at the bridges.", 
	"Winter. The city and its outskirts, three points to hold in it.", 
	"Winter. The city and four towns, a point in every one.", 
	"Autumn. The city, small towns, woods and ravines, a point each.", 
	"Desert. The city, four towns, cliffs and passes, a point in each.", 
	"Desert. A river city, four rivers to the edges, bridges to hold.", 
	"A map made for this match. Its size, season, towns, rivers and hills are yours.", 
	"Winter. A natural city, three points to hold in it.", 
	"Winter. A works town, three points to hold in it.", 
	"Winter. The city between you, its works on one flank, wild hills and a river on the other.", 
	"Winter. A village as it really looks, trenches round it.", 
	"Winter. The capital and its parliament, four villages and a works round it.", 
	"Autumn. The city and its towns as they really look, a point each.", 
]

const FRONT_OF: = {Map.CITY: SandboxGround.Ground.CITY, Map.FRONT: SandboxGround.Ground.FRONT, 
	Map.AUTUMN: SandboxGround.Ground.AUTUMN, Map.DESERTMAP: SandboxGround.Ground.DESERT, 
	Map.DESERTRIVER: SandboxGround.Ground.DESERT_RIVER, Map.NEWMAP: SandboxGround.Ground.GENERATED, 
	Map.SOVIET: SandboxGround.Ground.SOVIET, Map.INDUSTRIAL: SandboxGround.Ground.INDUSTRIAL, 
	Map.CITYWORKS: SandboxGround.Ground.GENERATED, Map.CAPITAL: SandboxGround.Ground.CAPITAL, 
	Map.REALAUTUMN: SandboxGround.Ground.REAL_AUTUMN}






const MAP_PICTURE: = ["res://Assets/UI/maps/towns_winter.png", 
	"res://Assets/UI/maps/desert_towns.png", "res://Assets/UI/maps/villages.png", 
	"res://Assets/UI/maps/snow_farms.png", "res://Assets/UI/maps/countryside.png", 
	"res://Assets/UI/maps/rivers.png", 

	"res://Assets/UI/maps/city_assault.jpg", "res://Assets/UI/maps/onemap_snow.jpg", 
	"res://Assets/UI/maps/onemap_autumn.jpg", "res://Assets/UI/maps/onemap_desert.jpg", 
	"res://Assets/UI/maps/onemap_desert_river.jpg", 

	"", 

	"res://Assets/UI/maps/soviet_city.jpg", 

	"res://Assets/UI/maps/industrial_town.jpg", 

	"", 

	"res://Assets/UI/maps/realeast_village.jpg", 

	"res://Assets/UI/maps/onemap_realeast.jpg", 

	"res://Assets/UI/maps/onemap_autumn.jpg"]
static var _map_shader: Shader = null

static var menu_box_on: = not UserArgs.args.has("--oldmenubox")





static var single_alone_on: = not UserArgs.args.has("--oldsinglepage")



static var single_columns_on: = not UserArgs.args.has("--oldsinglecolumn")
















const HIDDEN_MAPS: Array[int] = [Map.DESERT, Map.VILLAGES, Map.GRASS, Map.RIVERS]



static func map_hidden(i: int) -> bool:



	if demo_cut() and i != (Map.CITY if old_demo_map else DEMO_MAP):
		return true
	if HIDDEN_MAPS.has(i):
		return true
	if i == Map.AUTUMN and not Autumn.offered():
		return true


	if FRONT_OF.has(i) and not SandboxGround.offered(int(FRONT_OF[i])) and not DEMO_FRONT.on:
		return true
	return false



static func map_of_name(word: String) -> int:
	var at: = MAP_NAME.find(word)
	if at < 0:
		at = int(MAP_OLD_NAME.get(word, -1))
	return at



static func is_front(i: int) -> bool:
	return FRONT_OF.has(i)


const HIDDEN_SIZES: Array[int] = [0]



const HIDDEN_FACTIONS: Array[int] = []




const MAP_SIZE_SHOWN: = ["SMALL", "MEDIUM", "LARGE"]






const MAP_SIZE_WORD: = ["SMALLEST", "SMALL", "MEDIUM"]



const TOWN_SIZE_FILE_WORD: = ["SEVEN TOWNS", "TEN TOWNS"]

const MAP_SIZE_WORD_NOTE: = [
	"the map the playtest was tuned on", 
	"The smaller of the two. Quicker to build.", 
	"About a quarter more ground. Longer to build, harder on weaker systems.", 
	"Seven villages, a flag in each. Longer to build.", 
	"Ten villages, a flag in each. Harder on weaker systems.", 
]



const MAP_SIZE_WORD_NOTE_SIDE: = [
	"the map the playtest was tuned on", 
	"The smaller of the two. Quicker to build.", 
	"About a quarter more ground. Harder on weaker systems.", 
	"Seven villages, a flag in each. Longer to build.", 
	"Ten villages, a flag in each. Harder on weaker systems.", 
]

const SMALL_OF_FOUR_NOTE: = "The smallest. Quicker to build."
static var old_size_words: = UserArgs.args.has("--oldsizewords")





static var old_side_page: = UserArgs.args.has("--oldsidepage")






static var old_side_start: = UserArgs.args.has("--oldsidestart")

const START_WORD: = "START MATCH"










const AUTO_BATTLER_HIDDEN: = false







static func demo() -> bool:
	return OS.has_feature("demo") or UserArgs.args.has("--demo")




static func demo_cut() -> bool:
	return demo() and not DEMO_FRONT.on




static func drones_row() -> bool:
	return UserArgs.args.has("--dronesrow") or not (DEMO_FRONT.on or PLAYTEST_FRONT.on)



const DEMO_FRONT: = preload("res://scripts/core/demo_front.gd")



const PLAYTEST_FRONT: = preload("res://scripts/core/playtest_front.gd")
const PLAYTEST_OPEN_MAPS: Array[int] = [Map.REALEAST, Map.REALAUTUMN, Map.DESERTMAP, Map.DESERTRIVER, Map.SOVIET]


static var next_page: = ""




static func faction_hidden(i: int) -> bool:
	return HIDDEN_FACTIONS.has(i) or (demo_cut() and i == Faction.Kind.REBELS)



static var ACCENT: Color:
	get: return MenuStyle.ACCENT
static var DIM: Color:
	get: return MenuStyle.DIM
static var MUTE: Color:
	get: return MenuStyle.MUTE




const MAIN_HINT: = "↑↓ choose      ENTER select      F11 fullscreen      F3 frame time"
const PAGE_HINT: = "↑↓ choose      ENTER select      ESC back      F11 fullscreen"
const OPTIONS_HINT: = "↑↓ choose      ←→ change      ENTER select      ESC back"
const AUTO_HINT: = "click a unit to add one      right-click takes one away      shift for five      ctrl for 25      ENTER play      ESC back"


const COL_X: = 72.0
const PAGE_Y: = 286.0


const MAPS_PAGE_UP: = 46.0


const MAPS_ONE_COLUMN: = 7


const LOBBY_Y: = 45.0
const ROW_W: = 400.0

const HINT_FROM_BOTTOM: = 74.0

const MAIN_QUIT_GAP: = 18.0



const SHEET_PAD: = 34.0
const SHEET_GAP: = 44.0
const SHEET_W: = ROW_W * 2.0 + SHEET_GAP + 2.0 * (SHEET_PAD - 14.0)

const OPTIONS_W: = ROW_W * 3.0 + SHEET_GAP * 2.0 + 2.0 * (SHEET_PAD - 14.0)

const EARLY_ACCESS: = preload("res://scripts/core/early_access.gd")
const HUD_LOOK: = preload("res://scripts/ui/hud_look.gd")
const HUD_SIZE: = preload("res://scripts/ui/hud_size.gd")
const OPTIONS_UP: = 24.0
const SECTION_GAP: = 12.0

const SHEET_DENSITY: = 0.94


const MODE_PICTURE: = ["res://Assets/UI/maps/towns_winter.png", "res://Assets/UI/maps/onemap_snow.jpg", 
	"res://Assets/UI/maps/city_assault.jpg", "res://Assets/UI/maps/onemap_autumn.jpg", 
	"res://Assets/UI/maps/onemap_desert.jpg", "res://Assets/UI/maps/towns_winter.png", 
	"res://Assets/UI/maps/snow_farms.png", 
	"res://Assets/UI/maps/soviet_city.jpg", 
	"res://Assets/UI/maps/realeast_village.jpg"]
const MODE_NOTE: = [
	"Build bases, bring up supply, take the map.", 
	"The whole front in real time, town by town.", 
	"Twenty squads of five. The last one standing wins.", 
	"Buy an army, find the enemy, wipe him out.", 
	"Pick both armies, place them, play or watch.", 
	"The same battle on every PC. See what slows yours down.", 
	"Dig in and hold. Lose a point, fall back to the next.", 
	"One big city. Street by street, room by room.", 
	"New here? Your first battle, the basics shown as you play it.", 
]








const MAP_SIZE_NAME: = ["STANDARD", "LARGE", "HUGE"]




const MAP_SIZE_NOTE: = [
	"the map the playtest was tuned on", 
	"About a third more ground. Longer to build, harder on weaker systems.", 
	"About two thirds more ground. Can overload weaker systems, so HIGH or below is advised.", 
]




const FARMS_SIZE_NOTE: = [
	"560 m across, about the size of the other maps.", 
	"920 m across, nearly three times the ground. Longer to build, harder on weaker systems.", 
	"1.5 km across, seven times the ground. For strong machines, and HIGH or below is advised.", 
]

var graphics_preset: int = Quality.Preset.HIGH
var fullscreen: = true
var aa_mode: = -1
var full_res: = false
var cam_speed: = 1.0
var fps_cap: = 60
var show_fps_on: = false
var reports_on: = true
var reports_name: = ""
var vsync: = true
var cleanup_idx: int = Game.CLEANUP_DEFAULT
var markers_idx: int = UnitBadge.Markers.OFF
var bubbles_on: = true
var soldier_ui_on: = true
var blood_on: = true
var record_replays_on: = false
var reflections_on: = true
var voice_level: float = RadioRig.DEFAULT_LEVEL
var marks_opacity: = 0.8


var map_idx: int = Map.WINTER

var gen_code: = ""
var _gen_page: MapGenPage = null


var infantry: = false
var _infantry_btn: Button = null



var drones_on: = true





var spectate: = false
var _drones_btn: Button



var fog_idx: = 1
var _fog_btn: Button



var ai_general: = "default"
var _ai_btn: Button
const AI_GENERAL_PICK: = preload("res://scripts/logistics/ai_general_pick.gd")



var ai_supply: = 100
var _supply_btn: Button
const AI_SUPPLY: = preload("res://scripts/logistics/ai_supply.gd")


var map_size: = 0
var _size_btn: Button
var _size_note: Label


var _note_map: = -1

var faction_idx: int = Faction.Kind.BLUE
var enemy_idx: int = Faction.Kind.RED


var three_sides: = false

const THREE_WORD: = "THE OTHER TWO"




var many_sides: = 0
const MANY_WORD: = "THE OTHER FIVE"



var rts_rules: int = MatchConfig.RtsRules.CONQUEST
var rts_tickets: = 0




static var rules_left: = -1
static var tickets_left: = 0




static func opening_rules() -> int:
	if RtsConquest.off:
		return MatchConfig.RtsRules.LEGACY
	return rules_left if rules_left >= 0 else MatchConfig.RtsRules.CONQUEST
var _rules_btn: Button
var _rules_note: Label

const TICKET_ROW: = [0, 200, 400, 600, 800]


const MODE_ROW: = [[0, 0], [1, 0], [1, 200], [1, 400], [1, 600], [1, 800]]
var _side_page: VBoxContainer
var _on_side: = false
var _side_buttons: Array[Button] = []

var _start_btn: Button = null
var _side_marks: Array[SideMark] = []
var _enemy_btn: Button
var _enemy_note: Label

var _watch_note: Label = null

var _root: Control




var auto_page: AutoBattlerPage = null
var _on_auto: = false
var _auto_btn: Button


var _bench_btn: Button = null
var _chrome: Array[Control] = []
var _main_page: VBoxContainer

var _single_page: VBoxContainer
var _on_single: = false

var _net_page: VBoxContainer
var _on_net: = false


var reveal: = false


var _slab: TextureRect
const SLAB_W: = 760.0
const SLAB_WIDE: = 1180.0
var _slab_tween: Tween = null
var _options_page: VBoxContainer
var _maps_page: VBoxContainer

var _map_buttons: Array[Button] = []

var _maps_wide: = false

var _single_wide: = false
var _gfx_row: Button
var _gfx_note: Label
var _display_btn: Button
var _aa_btn: Button

var _fill_btn: Button
var _fill_note: Label
var _res_btn: Button
var _cam_btn: Button
var _fps_btn: Button
var _show_fps_btn: Button
var _vsync_btn: Button
var _cleanup_btn: Button
var _markers_btn: Button
var _bubbles_btn: Button
var _soldier_ui_btn: Button
var _layout_btn: Button
var _ui_size_row: Button
var _blood_btn: Button
var _record_btn: Button
var _reflect_btn: Button
var _voice_row: Button
var _marks_opacity_row: Button

var _sound: = SoundRows.new(self)

var _aa_note: Label
var _hint: Label
var _mark: Label
var _buttons: Array[Button] = []
var _focus: = 0
var _on_options: = false
var _on_maps: = false
var _on_join: = false
var _join_page: VBoxContainer

var _host_page: VBoxContainer
var _on_host: = false
var _mode_btn: Button
var _invite_btn: Button
var _host_status: Label

var _let_in_edit: LineEdit
var _let_in_btn: Button

var _return_btn: Button
var _join_note: Label
var _play_btn: Button

var _tutorial_btn: Button = null
var _campaign_btn: Button
var _host_btn: Button
var _join_btn: Button

var _lobby_btn: Button = null


var _tv_btn: Button = null
var _tv_note: Label = null
var _tv_busy: = false

var _replays_btn: Button = null
var _replays_page: ReplaysPage = null
var _on_replays: = false

var _credits_page: CreditsPage = null
var _on_credits: = false
var _want_credits: = false
var _lobby_page: LobbyPage = null
var _on_lobby: = false

var _hunt_page: HuntPage = null
var _on_hunt: = false
var _hunt_btn: Button = null
var hunt_army: HuntArmyView = null

var _defend_page: DefendPage = null
var _on_defend: = false
var _defend_btn: Button = null

var _notes: PatchNotesView = null

var _net_label: Label
var _addr: LineEdit
var _reports_btn: Button



var _options_scroll: ScrollContainer
var _name_field: LineEdit

var _lan_box: VBoxContainer
var _lan_keys: = ""
var _join_status: Label
var _net_role: = 0
var _net_versus: = false
var _expiry_text: = ""


func _ready() -> void :
	layer = 50

	if HIDDEN_MAPS.has(map_idx):
		map_idx = Map.WINTER
	if demo_cut():
		map_idx = Map.CITY


	if PLAYTEST_FRONT.map_locked(map_idx, PLAYTEST_OPEN_MAPS):
		map_idx = Map.REALEAST


	if DEMO_FRONT.on:
		map_idx = Map.REALEAST
		faction_idx = Faction.Kind.BLUE
		enemy_idx = Faction.Kind.RED
		three_sides = false
		many_sides = 0
		spectate = false
		infantry = false
		ai_general = DEMO_FRONT.GENERAL
	map_size = _shown_size(map_size, map_idx)
	if faction_hidden(faction_idx):
		faction_idx = Faction.Kind.BLUE
	if faction_hidden(enemy_idx):
		enemy_idx = Faction.Kind.RED


	process_mode = Node.PROCESS_MODE_ALWAYS

	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)



	_root.add_child(MenuStyle.vignette(0.34))


	var snow: = MenuSnow.make()
	if snow != null:
		_root.add_child(snow)
	var slab: = MenuStyle.slab(SLAB_W, 0.84)
	_slab = slab
	_root.add_child(slab)


	var title: = MenuLogo.add_to(_root, COL_X, ROW_W)

	var sub: = MenuStyle.heading("Isometric RTS, demo" if demo() else "Isometric RTS, test build", MUTE)

	if EARLY_ACCESS.shown() and not demo():
		sub.text = EARLY_ACCESS.SUBTITLE.to_upper()
	sub.position = Vector2(COL_X, 196)
	_root.add_child(sub)

	var title_rule: = MenuStyle.rule(ROW_W)
	title_rule.position = Vector2(COL_X, 230)
	_root.add_child(title_rule)
	_chrome = [slab, title, sub, title_rule]









	_main_page = _page()
	_make_button(_main_page, "SINGLE PLAYER", _open_single)



	_make_button(_main_page, "MULTIPLAYER", _on_multiplayer)
	_lobby_btn = _buttons[_buttons.size() - 1]

	_lobby_btn.visible = not demo_cut()






	_make_button(_main_page, "DEFILADE CLIPS", _open_tv)
	_tv_btn = _buttons[_buttons.size() - 1]


	_tv_btn.visible = ClipShare.enabled and ClipShare.wall() != "" and not DEMO_FRONT.on and not PLAYTEST_FRONT.clips_off()





	_make_button(_main_page, "REPLAYS", _open_replays)
	_replays_btn = _buttons[_buttons.size() - 1]
	_replays_btn.visible = ReplayRec.allowed
	_make_button(_main_page, "OPTIONS", _open_options)
	_main_page.add_child(MenuStyle.gap(MAIN_QUIT_GAP))



	_make_button(_main_page, "CREDITS", _open_credits, true)

	_make_button(_main_page, "QUIT", _on_quit, true)



	if DEMO_FRONT.on:
		for row: Button in _buttons:
			if row.get_parent() == _main_page and row.visible and DEMO_FRONT.first_locked(row.text):
				DEMO_FRONT.lock(row, null)
	_main_page.add_child(MenuStyle.gap(10))
	_net_label = MenuStyle.note("", ACCENT, ROW_W)
	_net_label.visible = false
	_main_page.add_child(_net_label)
	_tv_note = MenuStyle.note("", MenuStyle.DIM, ROW_W)
	_tv_note.visible = false
	_main_page.add_child(_tv_note)


	_single_page = _page()
	_single_page.position.y = PAGE_Y - MAPS_PAGE_UP
	_single_page.add_child(MenuStyle.heading("Single player"))
	_single_page.add_child(MenuStyle.gap(6))

	var first_battle = preload("res://scripts/modes/first_battle_gate.gd")
	if first_battle.enabled():
		_mode_row("TUTORIAL", func() -> void : tutorial_pressed.emit(), 8)
		_tutorial_btn = _buttons[_buttons.size() - 1]
		if not first_battle.finished_once():
			DEMO_FRONT.badge(_tutorial_btn)


	_mode_row("SKIRMISH RTS", _on_play, 0)
	_play_btn = _buttons[_buttons.size() - 1]

	if InfantryMode.enabled and not MapGen.off:
		_mode_row(InfantryMode.WORD, open_infantry, 7)
		_infantry_btn = _buttons[_buttons.size() - 1]





	_mode_row("FRONTLINES", func() -> void : campaign_pressed.emit(), 1)
	_campaign_btn = _buttons[_buttons.size() - 1]


	if Royale.enabled:
		_mode_row(Royale.WORD, func() -> void : royale_pressed.emit(), 2)

	if Hunt.enabled:
		_mode_row(Hunt.WORD, open_hunt, 3)
		_hunt_btn = _buttons[_buttons.size() - 1]

	if Hunt.enabled and Defend.enabled:
		_mode_row(Defend.WORD, open_defend, 6)
		_defend_btn = _buttons[_buttons.size() - 1]


	_mode_row("SANDBOX", open_auto, 4)
	_auto_btn = _buttons[_buttons.size() - 1]
	_auto_btn.visible = not AUTO_BATTLER_HIDDEN
	_auto_btn.get_parent().visible = not AUTO_BATTLER_HIDDEN



	if Benchmark.enabled and PerfLab.enabled:
		_mode_row("PERFORMANCE", func() -> void : benchmark_pressed.emit(), 5)
		_bench_btn = _buttons[_buttons.size() - 1]

	if demo_cut():
		for g in _single_page.get_children():
			if g.has_meta(&"mode_row") and g != _play_btn.get_parent():
				(g as Control).visible = false
				for b in g.get_children():
					if b is Button:
						(b as Button).visible = false

	if DEMO_FRONT.on:
		for g in _single_page.get_children():
			if not g.has_meta(&"mode_row"):
				continue
			for b in g.get_children():
				if b is Button and DEMO_FRONT.mode_locked((b as Button).text):
					DEMO_FRONT.lock(b as Button, g as Control)
		_play_btn.text = DEMO_FRONT.SKIRMISH_WORD


	if PLAYTEST_FRONT.on:
		for g in _single_page.get_children():
			if not g.has_meta(&"mode_row"):
				continue
			for b in g.get_children():
				if b is Button and PLAYTEST_FRONT.mode_locked((b as Button).text) and not DEMO_FRONT.locked(b):
					DEMO_FRONT.lock(b as Button, g as Control)

	_single_wide = _single_columns()
	_single_page.add_child(MenuStyle.gap(10))
	_make_button(_single_page, "BACK", _close_single)

	if _single_wide:
		_buttons[_buttons.size() - 1].size_flags_horizontal = Control.SIZE_SHRINK_BEGIN


	_net_page = _page()
	_net_page.add_child(MenuStyle.heading("Multiplayer"))
	_net_page.add_child(MenuStyle.gap(6))
	_net_page.add_child(_indent(MenuStyle.note(
		"Steam is not running, so the online lobby is off. Start Steam and open the game again"
		+ ("." if demo() else ", or play on this network."), DIM, ROW_W)))
	_net_page.add_child(MenuStyle.gap(8))


	_make_button(_net_page, "HOST", _on_host_btn)
	_host_btn = _buttons[_buttons.size() - 1]
	_host_btn.visible = not demo()
	_make_button(_net_page, "JOIN", _on_join_btn)
	_join_btn = _buttons[_buttons.size() - 1]
	_join_btn.visible = not demo()
	_net_page.add_child(MenuStyle.gap(10))
	_make_button(_net_page, "BACK", _close_net)








	_options_page = _page()
	_options_scroll = ScrollContainer.new()
	_options_scroll.position = Vector2(COL_X - SHEET_PAD, PAGE_Y - OPTIONS_UP)
	_options_scroll.size = Vector2(OPTIONS_W, 900.0 - PAGE_Y + OPTIONS_UP - HINT_FROM_BOTTOM - 10.0)
	_options_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_options_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_options_scroll.follow_focus = true

	_options_scroll.clip_contents = false
	_options_scroll.visible = false
	_root.add_child(_options_scroll)
	_root.remove_child(_options_page)
	_options_page.position = Vector2.ZERO
	_options_page.visible = true
	var sheet: = GlassSheet.new()
	for side in ["left", "right"]:
		sheet.add_theme_constant_override("margin_" + side, int(SHEET_PAD) - 14)
	sheet.add_theme_constant_override("margin_top", 20)
	sheet.add_theme_constant_override("margin_bottom", 18)
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_options_scroll.add_child(sheet)
	sheet.add_child(_options_page)
	_options_page.add_child(_inset(MenuStyle.heading("Options")))
	_options_page.add_child(MenuStyle.gap(9))
	_options_page.add_child(_inset(MenuStyle.rule(0.0, Dossier.HAIR), 14.0))
	_options_page.add_child(MenuStyle.gap(12))
	var cols: = HBoxContainer.new()
	cols.add_theme_constant_override("separation", int(SHEET_GAP))
	cols.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_options_page.add_child(cols)
	var left: = _column(cols)
	var right: = _column(cols)
	var third: = _column(cols)


	left.add_child(_section("Display"))


	_gfx_row = MenuStyle.stepper_row("Graphics", "", _nudge_graphics, ROW_W)
	_gfx_row.pressed.connect( func() -> void : _nudge_graphics(1))
	_gfx_row.focus_entered.connect( func() -> void : _focus = _buttons.find(_gfx_row))
	_gfx_row.mouse_entered.connect( func() -> void : _gfx_row.grab_focus())
	left.add_child(_gfx_row)
	_buttons.append(_gfx_row)




	_gfx_note = MenuStyle.note("", DIM, ROW_W - 14.0)
	left.add_child(_indent(_gfx_note))
	left.add_child(_indent(MenuStyle.note(
		"the men think, see and shoot the same at every preset. Renderer: "
		+ Quality.renderer_label().to_lower(), MUTE, ROW_W - 14.0)))
	left.add_child(MenuStyle.gap(4))


	_display_btn = _option(left, "Display", display_value(fullscreen), 
		func() -> void : display_toggled.emit())
	_aa_btn = _option(left, "Anti-aliasing", aa_value(aa_mode), _cycle_aa)
	_aa_note = MenuStyle.note("from the next match", MUTE, ROW_W - 14.0)
	_aa_note.visible = false
	left.add_child(_indent(_aa_note))
	_fps_btn = _option(left, "Frame rate", fps_value(fps_cap), _cycle_fps)
	_vsync_btn = _option(left, "Vsync", on_off(vsync), _toggle_vsync)
	_show_fps_btn = _option(left, "Show FPS", on_off(show_fps_on), _toggle_show_fps)


	_reflect_btn = _option(left, "Water reflections", on_off(reflections_on), 
		_toggle_reflections)


	left.add_child(MenuStyle.gap(SECTION_GAP))
	left.add_child(_section("Reports"))
	_reports_btn = _option(left, "Reports", on_off(reports_on), _toggle_reports)


	_save_every_btn = _option(left, "Save every match", on_off(save_every_on), _toggle_save_every)
	_name_field = MenuStyle.field("your name on the reports, if you like", ROW_W)
	_name_field.max_length = 40
	_name_field.text_submitted.connect( func(t: String) -> void : _name_done(t))
	_name_field.focus_entered.connect( func() -> void : PlayLog.typing = true)
	_name_field.focus_exited.connect( func() -> void :
		PlayLog.typing = false
		_name_done(_name_field.text))
	left.add_child(_name_field)



	right.add_child(_section("Sound"))
	_sound.add(SoundRows.MASTER, _slider_on(right))
	_sound.add(SoundRows.EFFECTS, _slider_on(right))

	if SoundRows.shown(SoundRows.SHOUTS):
		_sound.add(SoundRows.SHOUTS, _slider_on(right))
	_sound.add(SoundRows.MUSIC, _slider_on(right))


	_voice_row = _slider(right, "Radio", voice_level, _drag_voice)


	if SoundRows.shown(SoundRows.HQ):
		_sound.add(SoundRows.HQ, _slider_on(right))

	right.add_child(MenuStyle.gap(SECTION_GAP))
	right.add_child(_section("Game"))
	_cleanup_btn = _option(right, "Bodies & wrecks", cleanup_value(cleanup_idx), 
		_cycle_cleanup)

	_blood_btn = _option(right, "Blood", on_off(blood_on), _toggle_blood)

	_record_btn = _option(right, "Record replays", on_off(record_replays_on), _toggle_record_replays)
	_record_btn.visible = ReplayRec.allowed




	third.add_child(_section("Interface"))


	_res_btn = _option(third, "Resolution", res_value(full_res), _toggle_res)


	_fill_btn = _option(third, "Fill screen", on_off(ScreenFill.on()), _toggle_fill)
	_fill_note = MenuStyle.note("the battle, not the menus", MUTE, ROW_W - 14.0)
	_fill_note.visible = ScreenFill.on()
	third.add_child(_indent(_fill_note))
	_cam_btn = _option(third, "Camera speed", "%d%%" % roundi(cam_speed * 100.0), _cycle_cam_speed)
	if HUD_LOOK.on:
		_ui_size_row = _join(third, HUD_SIZE.row(ROW_W))

	if CommandLayout.READY:
		_layout_btn = _option(third, "Orders layout", CommandLayout.word(), _toggle_layout)


	_markers_btn = _option(third, "Unit markers", markers_value(markers_idx), 
		_cycle_markers)

	_marks_opacity_row = _slider(third, "Marker opacity", marks_opacity, _drag_marks_opacity)
	_marks_opacity_row.visible = not UserArgs.args.has("--oldunitmarks")


	_soldier_ui_btn = _option(third, "Unit UI", on_off(soldier_ui_on), 
		_toggle_soldier_ui)
	_bubbles_btn = _option(third, "Speech bubbles", on_off(bubbles_on), 
		_toggle_bubbles)

	right.add_child(MenuStyle.gap(SECTION_GAP + 8.0))
	_make_button(right, "BACK", _close_options, true)


	_maps_page = _page()


	_maps_page.position.y = PAGE_Y - MAPS_PAGE_UP
	_maps_page.add_child(MenuStyle.heading("Choose a map"))
	_maps_page.add_child(MenuStyle.gap(6))








	var shown_rows: = 0
	for i in MAP_NAME.size():
		if not map_hidden(i):
			shown_rows += 1
	_maps_wide = shown_rows > MAPS_ONE_COLUMN
	var columns: Array[VBoxContainer] = [_maps_page]
	if _maps_wide:
		var pair: = HBoxContainer.new()
		pair.add_theme_constant_override("separation", int(SHEET_GAP))
		_maps_page.add_child(pair)
		columns.clear()
		for k in 2:
			var col: = VBoxContainer.new()
			col.add_theme_constant_override("separation", 2)
			pair.add_child(col)
			columns.append(col)



	var gen_row: int = Map.NEWMAP if not map_hidden(Map.NEWMAP) else -1
	var made_rows: = shown_rows - (1 if gen_row >= 0 else 0)
	var per_column: = maxi(ceili(made_rows / float(columns.size())), 1)
	var placed: = 0
	var order: Array[int] = []
	for i in MAP_NAME.size():
		if i != gen_row:
			order.append(i)
	if gen_row >= 0:
		order.append(gen_row)
	_map_buttons.resize(MAP_NAME.size())
	for i: int in order:
		var group: = VBoxContainer.new()
		group.add_theme_constant_override("separation", 0)
		if i == gen_row:
			var last: VBoxContainer = columns[columns.size() - 1]
			last.add_child(MenuStyle.gap(6))
			last.add_child(_indent(MenuStyle.rule(ROW_W - 14.0)))
			last.add_child(MenuStyle.gap(4))
			last.add_child(group)
		else:
			columns[mini(placed / per_column, columns.size() - 1)].add_child(group)
			if not map_hidden(i):
				placed += 1
		_make_button(group, MAP_NAME[i], _pick_map.bind(i), true)
		var map_btn: Button = _buttons[_buttons.size() - 1]
		_map_buttons[i] = map_btn
		_map_picture(map_btn, i)

		map_btn.focus_entered.connect( func() -> void :
			_note_map = i
			_apply_size_note())
		group.add_child(_indent(MenuStyle.note(MAP_NOTE[i], DIM, ROW_W)))
		if map_hidden(i):
			map_btn.visible = false
			group.visible = false
		elif DEMO_FRONT.map_locked(i, Map.REALEAST):
			DEMO_FRONT.lock(map_btn, group)

		elif PLAYTEST_FRONT.map_locked(i, PLAYTEST_OPEN_MAPS):
			DEMO_FRONT.lock(map_btn, group)
	_maps_page.add_child(MenuStyle.gap(8))
	_maps_page.add_child(_indent(MenuStyle.rule(ROW_W - 14.0)))
	_maps_page.add_child(MenuStyle.gap(4))


	if old_side_page:
		_size_btn = _option(_maps_page, "Map size", size_shown(map_size), _cycle_size)
		_size_note = MenuStyle.note("", DIM, ROW_W)
		_maps_page.add_child(_indent(_size_note))
		_apply_size_note()
		_maps_page.add_child(MenuStyle.gap(10))
	_make_button(_maps_page, "BACK", _close_maps)

	if _maps_wide:
		if _size_btn != null:
			_size_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_buttons[_buttons.size() - 1].size_flags_horizontal = Control.SIZE_SHRINK_BEGIN


	_side_page = _page()



	if drones_row() and not old_side_page:
		_side_page.add_theme_constant_override("separation", 1)

	_side_page.position.y = PAGE_Y - MAPS_PAGE_UP
	_side_page.add_child(MenuStyle.heading("Choose your side"))
	_side_page.add_child(MenuStyle.gap(6))
	for i in Faction.NAME.size():
		var group: = VBoxContainer.new()
		group.add_theme_constant_override("separation", 0)
		_side_page.add_child(group)



		_make_button(group, Faction.side_word(i), _side_row.bind(i), not old_side_page)
		var b: = _buttons[_buttons.size() - 1]



		b.add_theme_color_override("font_hover_color", Faction.ACCENT[i].lightened(0.35))
		b.add_theme_color_override("font_focus_color", Faction.ACCENT[i].lightened(0.35))
		_side_buttons.append(b)

		if not old_side_start:
			var mark: = SideMark.new()
			mark.colour = Faction.ACCENT[i]
			mark.set_anchors_preset(Control.PRESET_FULL_RECT)
			mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(mark)
			_side_marks.append(mark)
		group.add_child(_indent(MenuStyle.note(Faction.NOTE[i], DIM, ROW_W)))
		if faction_hidden(i):
			b.visible = false
			group.visible = false
		elif DEMO_FRONT.side_locked(i):
			DEMO_FRONT.lock(b, group)
	_side_page.add_child(MenuStyle.gap(8))
	_side_page.add_child(_indent(MenuStyle.rule(ROW_W - 14.0)))
	_side_page.add_child(MenuStyle.gap(4))
	_enemy_btn = _option(_side_page, "Enemy", Faction.side_word(enemy_idx), _cycle_enemy)
	_enemy_note = MenuStyle.note("", DIM, ROW_W)
	_side_page.add_child(_indent(_enemy_note))
	_apply_enemy_note()


	var held: = DEMO_FRONT.settings_held()
	if held:
		DEMO_FRONT.hold_row(_enemy_btn)
		_enemy_note.get_parent().visible = false
		_side_page.add_child(_indent(DEMO_FRONT.soon_line()))

	if not RtsConquest.off:
		_rules_btn = _option(_side_page, "Mode", mode_value(rts_rules, rts_tickets), _cycle_mode)
		_rules_note = MenuStyle.note("", DIM, ROW_W)
		_side_page.add_child(_indent(_rules_note))
		_apply_mode()
		if held:
			DEMO_FRONT.hold_row(_rules_btn)
			_rules_note.get_parent().visible = false
			_side_page.add_child(_indent(DEMO_FRONT.soon_line()))


	if drones_row():
		_drones_btn = _option(_side_page, "Drones", on_off(drones_on), _toggle_drones)
	else:
		drones_on = true
	if held:
		fog_idx = DEMO_FRONT.FOG
	_fog_btn = _option(_side_page, "Fog of war", NetLobby.FOG_WORDS[clampi(fog_idx, 0, 2)], _step_fog)
	if held:
		DEMO_FRONT.hold_row(_fog_btn)
		_side_page.add_child(_indent(DEMO_FRONT.soon_line()))


	if not old_side_page:
		_size_btn = _option(_side_page, "Map size", size_shown(map_size), _cycle_size)
		_size_note = MenuStyle.note("", DIM, ROW_W)
		_side_page.add_child(_indent(_size_note))
		_apply_size_note()


	if not AI_GENERAL_PICK.off:
		_ai_btn = _option(_side_page, "AI", AI_GENERAL_PICK.word(ai_general), _step_ai)

	if DEMO_FRONT.on and _ai_btn != null:
		_ai_btn.visible = false
		_ai_btn.focus_mode = Control.FOCUS_NONE






	if AI_SUPPLY.shown() and _ai_btn != null:
		var supply_alone: = not _ai_btn.visible
		_supply_btn = _option(_side_page, AI_SUPPLY.LABEL if supply_alone else AI_SUPPLY.LABEL_SIDE, 
			AI_SUPPLY.word(ai_supply), _step_supply)
		if not supply_alone:
			AI_SUPPLY.beside(_ai_btn, _supply_btn)
		_supply_btn.focus_entered.connect(_place_hint)
		_supply_btn.focus_exited.connect(_place_hint)
	_side_page.add_child(MenuStyle.gap(8))
	_side_page.add_child(_indent(MenuStyle.rule(ROW_W - 14.0)))
	_side_page.add_child(MenuStyle.gap(4))


	_make_button(_side_page, "WATCH THE AI PLAY", _pick_spectate, not old_side_page)

	if DEMO_FRONT.on:
		DEMO_FRONT.lock(_buttons[_buttons.size() - 1], null)
	_watch_note = MenuStyle.note("The AI plays all six sides." if many_sides > 0 else (
		"The AI plays all three sides." if three_sides else "The AI plays both sides."), DIM, ROW_W)
	_side_page.add_child(_indent(_watch_note))
	_side_page.add_child(MenuStyle.gap(10))
	if old_side_start:
		_make_button(_side_page, "BACK", _close_side)
	else:



		var foot: = HBoxContainer.new()
		foot.add_theme_constant_override("separation", 10)
		foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_side_page.add_child(foot)
		_start_btn = _join(foot, LobbyParts.plate(START_WORD, true, _start_match, 190.0))
		var back: = LobbyParts.plate("BACK", false, _close_side, 0.0)
		back.custom_minimum_size.x = 0.0
		_join(foot, back)


	_join_page = _page()
	_join_page.add_child(MenuStyle.heading("Join a game"))
	_join_page.add_child(MenuStyle.gap(6))
	_lan_box = VBoxContainer.new()
	_lan_box.add_theme_constant_override("separation", 2)
	_join_page.add_child(_lan_box)
	_join_page.add_child(_indent(MenuStyle.note(
		"or the host's address or invite code, from their HOST page", MUTE, ROW_W)))
	_addr = MenuStyle.field("DFL-XXXXX-XXXXX  or  192.168.1.23", ROW_W)
	_addr.text_submitted.connect( func(t: String) -> void : join_requested.emit(t))
	_join_page.add_child(_addr)
	_make_button(_join_page, "CONNECT", func() -> void : join_requested.emit(_addr.text))
	_join_status = MenuStyle.note("", ACCENT, ROW_W)
	_join_page.add_child(_indent(_join_status))


	_make_button(_join_page, "COPY RETURN CODE", func() -> void : return_copy_pressed.emit())
	_return_btn = _buttons[_buttons.size() - 1]
	_return_btn.visible = false
	_join_note = MenuStyle.note("", DIM, ROW_W)
	_join_note.visible = false
	_join_page.add_child(_indent(_join_note))
	_join_page.add_child(MenuStyle.gap(10))
	_make_button(_join_page, "BACK", _close_join)






	_host_page = _page()
	_host_page.add_child(MenuStyle.heading("Host a game"))
	_host_page.add_child(MenuStyle.gap(6))
	_mode_btn = _option(_host_page, "Mode", "CO-OP", func() -> void : mode_toggled.emit())
	_host_status = MenuStyle.note("", ACCENT, ROW_W)
	_host_page.add_child(_indent(_host_status))
	_make_button(_host_page, "COPY INVITE CODE", func() -> void : invite_copy_pressed.emit())
	_invite_btn = _buttons[_buttons.size() - 1]
	_invite_btn.visible = false


	_let_in_edit = MenuStyle.field("their RETURN CODE", ROW_W)
	_let_in_edit.text_submitted.connect( func(t: String) -> void : let_in_requested.emit(t))
	_host_page.add_child(_let_in_edit)
	_make_button(_host_page, "LET PLAYER IN", func() -> void :
		let_in_requested.emit(_let_in_edit.text))
	_let_in_btn = _buttons[_buttons.size() - 1]
	_host_page.add_child(MenuStyle.gap(6))
	_make_button(_host_page, "PLAY", _on_play)
	_make_button(_host_page, "STOP HOSTING", _stop_hosting)
	_make_button(_host_page, "BACK", _close_host)


	if steam_up():
		_lobby_page = LobbyPage.new(NetLobby.i, _make_button)
		_lobby_page.make_option = _option


		_lobby_page.position = Vector2(COL_X - LobbyPage.INSET, LOBBY_Y)
		_lobby_page.visible = false
		_root.add_child(_lobby_page)
		_lobby_page.back_pressed.connect(_close_lobby)
		_lobby_page.rebuilt.connect(_ring_refresh)
		_lobby_page.open_army = open_hunt_army
		_lobby_page.open_sandbox = open_sandbox_for_lobby


	_hint = MenuStyle.hint(MAIN_HINT)
	_root.add_child(_hint)
	_mark = MenuStyle.hint(_expiry_text)
	_mark.name = "Expiry"
	_root.add_child(_mark)





	_notes = PatchNotesView.new()
	_notes.name = "PatchNotes"
	_root.add_child(_notes)
	_notes.closed.connect( func() -> void : _grab(_focus))
	_place_hint()



	if not demo() and not PLAYTEST_FRONT.clips_off():
		TvCard.offer(self)

	_apply_gfx_label()
	_show_page(false)
	_wire_markers()
	if reveal:
		_reveal()

	if DEMO_FRONT.faction_locked(faction_idx) or DEMO_FRONT.faction_locked(enemy_idx):
		faction_idx = Faction.Kind.BLUE
		enemy_idx = Faction.Kind.RED
	if DEMO_FRONT.on:
		three_sides = false
		many_sides = 0

	if next_page == "skirmish":
		next_page = ""
		_open_single()
		_on_play()

	elif next_page == "replays":
		next_page = ""
		_open_replays()



func _slab_to(w: float) -> void :
	if _slab == null or is_equal_approx(_slab.offset_right, w):
		return
	if _slab_tween != null and _slab_tween.is_valid():
		_slab_tween.kill()
	if not is_inside_tree():
		_slab.offset_right = w
		return
	_slab_tween = create_tween()
	_slab_tween.tween_property(_slab, "offset_right", w, 0.35).set_trans(Tween.TRANS_CUBIC)\
	.set_ease(Tween.EASE_OUT)





const REVEAL_HOLD: = 0.15
const REVEAL_S: = 0.75


func _reveal() -> void :
	_root.modulate.a = 0.0
	var t: = create_tween()
	t.tween_interval(REVEAL_HOLD)
	t.tween_property(_root, "modulate:a", 1.0, REVEAL_S).set_trans(Tween.TRANS_CUBIC)\
	.set_ease(Tween.EASE_OUT)




func _mode_row(word: String, cb: Callable, i: int) -> void :
	var group: = VBoxContainer.new()
	group.add_theme_constant_override("separation", 0)
	group.set_meta(&"mode_row", true)
	_single_page.add_child(group)

	_make_button(group, word, func() -> void :
		_leave_for_single()
		cb.call())
	_picture_behind(_buttons[_buttons.size() - 1], String(MODE_PICTURE[i]))
	group.add_child(_indent(MenuStyle.note(String(MODE_NOTE[i]), DIM, ROW_W - 14.0)))
	group.add_child(MenuStyle.gap(4))









func _single_columns() -> bool:
	if not single_columns_on:
		return false
	var rows: Array[Control] = []
	var shown: = 0
	for g in _single_page.get_children():
		if g.has_meta(&"mode_row"):
			rows.append(g as Control)
			if (g as Control).visible:
				shown += 1
	if shown <= MAPS_ONE_COLUMN:
		return false
	var pair: = HBoxContainer.new()
	pair.add_theme_constant_override("separation", int(SHEET_GAP))
	_single_page.add_child(pair)
	_single_page.move_child(pair, rows[0].get_index())
	var cols: Array[VBoxContainer] = []
	for k in 2:
		var col: = VBoxContainer.new()
		col.add_theme_constant_override("separation", 2)
		pair.add_child(col)
		cols.append(col)
	var per: = ceili(shown / 2.0)
	var placed: = 0
	for g in rows:
		_single_page.remove_child(g)
		cols[mini(placed / per, 1)].add_child(g)
		if g.visible:
			placed += 1
	return true







func _leave_for_single() -> void :
	if not single_alone_on:
		return
	if _net_role == Net.Role.CLIENT:
		leave_pressed.emit()
	elif _net_role == Net.Role.HOST:
		host_pressed.emit()



func _mode_shown(b: Button, on: bool) -> void :
	if b == null:
		return

	if demo_cut() and b != _play_btn:
		on = false
	b.visible = on

	if b.get_parent() != null and b.get_parent().has_meta(&"mode_row"):
		(b.get_parent() as Control).visible = on



func _column(into: Node) -> VBoxContainer:
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.custom_minimum_size = Vector2(ROW_W, 0.0)
	v.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	into.add_child(v)
	return v



func _section(text: String) -> Control:
	return MenuStyle.section(text)



func _inset(c: Control, right: = 0.0) -> MarginContainer:
	var m: = _indent(c)
	m.add_theme_constant_override("margin_right", int(right))
	return m





class GlassSheet extends MarginContainer:
	var solid: = 0.0

	func _ready() -> void :
		resized.connect(queue_redraw)

	func _draw() -> void :
		if solid > 0.0:
			var c: = Dossier.CUT
			draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x - c, 0.0), 
				Vector2(size.x, c), size, Vector2(0.0, size.y)]), Color(Dossier.GLASS, solid))
		Dossier.glass(self, Rect2(Vector2.ZERO, size), Dossier.GOLD, TesterMenu.SHEET_DENSITY)




class SideMark extends Control:
	var colour: = Color.WHITE
	var on: = false

	func _draw() -> void :
		if not on:
			return
		LobbyParts.type()
		var mid: = size.y * 0.5
		var right: = size.x - 14.0
		var w: = Dossier.words(self, LobbyParts._caps, Vector2(right, roundf(mid + 3.5)), "YOUR SIDE", 9, Dossier.GOLD, 
			true)
		draw_rect(Rect2(right - w - 13.0, mid - 6.0, 3.0, 12.0), colour)





func _open_tv() -> void :
	if _tv_busy:
		return
	_tv_busy = true
	_tv_say("OPENING DEFILADE CLIPS")
	var how: String = await ClipShare.open_tv(self)
	_tv_busy = false
	if how == "browser":
		_tv_say("DEFILADE CLIPS IS OPEN IN YOUR BROWSER")
	elif how == "":
		_tv_say("DEFILADE CLIPS COULD NOT BE OPENED")
	else:
		_tv_say("")


func _tv_say(text: String) -> void :
	if _tv_note == null or not is_instance_valid(_tv_note):
		return
	_tv_note.text = text
	_tv_note.visible = text != ""
	if text == "":
		return
	get_tree().create_timer(6.0).timeout.connect( func() -> void :
		if is_instance_valid(_tv_note) and _tv_note.text == text:
			_tv_note.visible = false)


func _page() -> VBoxContainer:
	var v: = VBoxContainer.new()
	v.position = Vector2(COL_X, PAGE_Y)
	v.add_theme_constant_override("separation", 2)
	v.visible = false
	_root.add_child(v)
	return v



func _indent(c: Control) -> MarginContainer:
	var m: = MarginContainer.new()
	m.add_theme_constant_override("margin_left", 14)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(c)
	return m




func _option(into: Node, label: String, value: String, cb: Callable) -> Button:
	var b: = MenuStyle.option_row(label, value, ROW_W)
	b.pressed.connect(cb)
	b.focus_entered.connect( func() -> void : _focus = _buttons.find(b))
	b.mouse_entered.connect( func() -> void :
		if b.focus_mode != Control.FOCUS_NONE:
			b.grab_focus())
	into.add_child(b)
	_buttons.append(b)
	return b



func _join(into: Node, b: Button) -> Button:
	b.focus_entered.connect( func() -> void : _focus = _buttons.find(b))
	b.mouse_entered.connect( func() -> void :
		if b.focus_mode != Control.FOCUS_NONE:
			b.grab_focus())
	into.add_child(b)
	_buttons.append(b)
	return b





func _slider(into: Node, label: String, value: float, cb: Callable) -> Button:
	var b: = MenuStyle.slider_row(label, value, cb, ROW_W)
	b.focus_entered.connect( func() -> void : _focus = _buttons.find(b))
	b.mouse_entered.connect( func() -> void :
		if b.focus_mode != Control.FOCUS_NONE:
			b.grab_focus())
	into.add_child(b)
	_buttons.append(b)
	return b



func _slider_on(into: Node) -> Callable:
	return func(label: String, value: float, cb: Callable) -> Button:
		return _slider(into, label, value, cb)



func _notification(what: int) -> void :
	if what == NOTIFICATION_WM_SIZE_CHANGED and _root != null:
		_place_hint.call_deferred()


func set_expiry_text(t: String) -> void :
	_expiry_text = t
	if _mark != null:
		_mark.text = t


func set_graphics_preset(p: int) -> void :
	graphics_preset = clampi(p, FIRST_PRESET, mini(LAST_PRESET, CardMemory.ceiling()))
	_apply_gfx_label()


func set_fullscreen(on: bool) -> void :
	fullscreen = on
	MenuStyle.set_value(_display_btn, display_value(fullscreen))


func set_aa_mode(mode: int) -> void :
	aa_mode = clampi(mode, -1, Quality.AA_NAME.size() - 1)
	MenuStyle.set_value(_aa_btn, aa_value(aa_mode))
	_apply_gfx_label()


func set_fps_cap(cap: int) -> void :
	fps_cap = maxi(cap, 0)
	MenuStyle.set_value(_fps_btn, fps_value(fps_cap))


func set_vsync(on: bool) -> void :
	vsync = on
	MenuStyle.set_value(_vsync_btn, on_off(vsync))




func _cycle_fps() -> void :
	var i: = MatchConfig.FPS_CAPS.find(fps_cap)
	set_fps_cap(int(MatchConfig.FPS_CAPS[(i + 1) % MatchConfig.FPS_CAPS.size()]))
	fps_changed.emit(fps_cap)


func set_show_fps(on: bool) -> void :
	show_fps_on = on
	MenuStyle.set_value(_show_fps_btn, on_off(show_fps_on))


func _toggle_show_fps() -> void :
	set_show_fps( not show_fps_on)
	show_fps_changed.emit(show_fps_on)


func set_reports(on: bool) -> void :
	reports_on = on
	if _reports_btn != null:
		MenuStyle.set_value(_reports_btn, on_off(reports_on))


func _toggle_reports() -> void :
	set_reports( not reports_on)
	reports_changed.emit(reports_on)



signal save_every_changed(on: bool)
var save_every_on: = false
var _save_every_btn: Button = null


func set_save_every(on: bool) -> void :
	save_every_on = on
	if _save_every_btn != null:
		MenuStyle.set_value(_save_every_btn, on_off(save_every_on))


func _toggle_save_every() -> void :
	set_save_every( not save_every_on)
	save_every_changed.emit(save_every_on)


func set_reports_name(name: String) -> void :
	reports_name = name
	if _name_field != null and _name_field.text != name:
		_name_field.text = name


func _name_done(t: String) -> void :
	t = t.strip_edges()
	if t == reports_name:
		return
	reports_name = t
	reports_name_changed.emit(t)


func _toggle_vsync() -> void :
	set_vsync( not vsync)
	vsync_changed.emit(vsync)


func set_cleanup(idx: int) -> void :
	cleanup_idx = clampi(idx, 0, Game.CLEANUP_NAME.size() - 1)
	MenuStyle.set_value(_cleanup_btn, cleanup_value(cleanup_idx))


func set_unit_markers(idx: int) -> void :
	markers_idx = clampi(idx, 0, UnitBadge.MARKER_NAME.size() - 1)
	MenuStyle.set_value(_markers_btn, markers_value(markers_idx))


func _cycle_markers() -> void :
	set_unit_markers((markers_idx + 1) % UnitBadge.MARKER_NAME.size())
	markers_changed.emit(markers_idx)


func set_speech_bubbles(on: bool) -> void :
	bubbles_on = on
	MenuStyle.set_value(_bubbles_btn, on_off(bubbles_on))


func _toggle_bubbles() -> void :
	set_speech_bubbles( not bubbles_on)
	bubbles_changed.emit(bubbles_on)


func set_soldier_ui(on: bool) -> void :
	soldier_ui_on = on
	MenuStyle.set_value(_soldier_ui_btn, on_off(soldier_ui_on))



func _toggle_layout() -> void :
	CommandLayout.set_on( not CommandLayout.on)
	MenuStyle.set_value(_layout_btn, CommandLayout.word())


func _toggle_soldier_ui() -> void :
	set_soldier_ui( not soldier_ui_on)
	soldier_ui_changed.emit(soldier_ui_on)


func set_blood(on: bool) -> void :
	blood_on = on
	MenuStyle.set_value(_blood_btn, on_off(blood_on))


func _toggle_blood() -> void :
	set_blood( not blood_on)
	blood_changed.emit(blood_on)


func set_record_replays(on: bool) -> void :
	record_replays_on = on
	MenuStyle.set_value(_record_btn, on_off(record_replays_on))


func _toggle_record_replays() -> void :


	if not record_replays_on and ReplayWarnCard.enabled:
		ReplayWarnCard.put_up(self, _record_replays_answered)
		return
	set_record_replays( not record_replays_on)
	record_replays_changed.emit(record_replays_on)



func _record_replays_answered(yes: bool) -> void :
	if yes and not record_replays_on:
		set_record_replays(true)
		record_replays_changed.emit(true)


func set_reflections(on: bool) -> void :
	reflections_on = on
	MenuStyle.set_value(_reflect_btn, on_off(reflections_on))


func _toggle_reflections() -> void :
	set_reflections( not reflections_on)
	reflections_changed.emit(reflections_on)




func _refresh_reflections() -> void :
	var g: = get_parent()
	if g != null and g.has_method("water_reflections"):
		set_reflections(bool(g.call("water_reflections")))


func set_voice_level(v: float) -> void :
	voice_level = clampf(v, 0.0, 1.0)
	MenuStyle.set_slider(_voice_row, voice_level)



func _drag_voice(v: float) -> void :
	voice_level = clampf(v, 0.0, 1.0)
	voice_changed.emit(voice_level)



func _nudge_voice(d: int) -> void :
	var was: = voice_level
	set_voice_level(snappedf(voice_level + 0.05 * d, 0.05))
	if voice_level != was:
		voice_changed.emit(voice_level)


func set_marks_opacity(v: float) -> void :
	marks_opacity = clampf(v, 0.0, 1.0)
	MenuStyle.set_slider(_marks_opacity_row, marks_opacity)



func _drag_marks_opacity(v: float) -> void :
	marks_opacity = clampf(v, 0.0, 1.0)
	marks_opacity_changed.emit(marks_opacity)



func _nudge_marks_opacity(d: int) -> void :
	var was: = marks_opacity
	set_marks_opacity(snappedf(marks_opacity + 0.05 * d, 0.05))
	if marks_opacity != was:
		marks_opacity_changed.emit(marks_opacity)





func _nudge(d: int) -> void :
	if _sound.nudge(d):
		return
	if _voice_row != null and _voice_row.has_focus():
		_nudge_voice(d)
	elif _marks_opacity_row != null and _marks_opacity_row.has_focus():
		_nudge_marks_opacity(d)
	elif _ui_size_row != null and _ui_size_row.has_focus():
		HUD_SIZE.nudge(_ui_size_row, d)
	elif _on_options:
		_nudge_graphics(d)




func _wire_markers() -> void :
	var g: = get_parent()
	if g == null or not g.has_method("set_unit_markers"):
		return
	set_unit_markers(int(g.get("unit_markers")))
	markers_changed.connect(Callable(g, "set_unit_markers"))
	if g.has_method("set_marks_opacity"):
		set_marks_opacity(float(g.call("marks_opacity")))
		marks_opacity_changed.connect(Callable(g, "set_marks_opacity"))
	if g.has_method("set_speech_bubbles"):
		set_speech_bubbles(bool(g.speech_bubbles()))
		bubbles_changed.connect(Callable(g, "set_speech_bubbles"))
	if g.has_method("set_soldier_ui"):
		set_soldier_ui(bool(g.get("soldier_ui")))
		soldier_ui_changed.connect(Callable(g, "set_soldier_ui"))
	if g.has_method("set_blood"):
		set_blood(bool(g.call("blood_on")))
		blood_changed.connect(Callable(g, "set_blood"))
	if g.has_method("set_record_replays"):
		set_record_replays(bool(g.get("record_replays")))
		record_replays_changed.connect(Callable(g, "set_record_replays"))
	if g.has_method("set_water_reflections"):
		set_reflections(bool(g.call("water_reflections")))
		reflections_changed.connect(Callable(g, "set_water_reflections"))
	if g.has_method("set_voice_level"):
		set_voice_level(float(g.call("voice_level")))
		voice_changed.connect(Callable(g, "set_voice_level"))
	if g.has_method("set_show_fps"):
		set_show_fps(bool(g.get("show_fps")))
		show_fps_changed.connect(Callable(g, "set_show_fps"))
	if g.has_method("set_reports"):
		set_reports(bool(g.get("reports_on")))
		reports_changed.connect(Callable(g, "set_reports"))
	if g.has_method("set_save_every_report"):
		set_save_every(bool(g.get("save_every_report")))
		save_every_changed.connect(Callable(g, "set_save_every_report"))
		set_reports_name(String(g.get("reports_name")))
		reports_name_changed.connect(Callable(g, "set_reports_name"))
	_sound.refresh()




static func display_value(on: bool) -> String:
	return "FULLSCREEN" if on else "WINDOWED"



static func res_value(full: bool) -> String:
	return "FULL" if full else "AUTO"


func set_cam_speed(s: float) -> void :
	cam_speed = s
	if _cam_btn != null:
		MenuStyle.set_value(_cam_btn, "%d%%" % roundi(cam_speed * 100.0))


func _cycle_cam_speed() -> void :
	var speeds: Array = Game.CAM_SPEEDS
	var i: = 0
	for k in speeds.size():
		if absf(float(speeds[k]) - cam_speed) < 0.01:
			i = k
	set_cam_speed(float(speeds[(i + 1) % speeds.size()]))
	cam_speed_changed.emit(cam_speed)


func set_full_res(on: bool) -> void :
	full_res = on
	if _res_btn != null:
		MenuStyle.set_value(_res_btn, res_value(full_res))



func _toggle_fill() -> void :
	ScreenFill.set_on( not ScreenFill.on())
	if _fill_btn != null:
		MenuStyle.set_value(_fill_btn, on_off(ScreenFill.on()))
	if _fill_note != null:
		_fill_note.visible = ScreenFill.on()


func _toggle_res() -> void :
	set_full_res( not full_res)
	res_changed.emit(full_res)


static func on_off(on: bool) -> String:
	return "ON" if on else "OFF"




static func aa_value(mode: int) -> String:
	return "OFF (OPENGL)" if Quality.is_compat() else Quality.aa_name(mode)


static func aa_text(mode: int) -> String:
	return "ANTI-ALIASING:  " + aa_value(mode)


static func fps_value(cap: int) -> String:
	return "UNCAPPED" if cap <= 0 else "%d FPS" % cap


static func cleanup_value(idx: int) -> String:
	return String(Game.CLEANUP_NAME[clampi(idx, 0, Game.CLEANUP_NAME.size() - 1)])


func _toggle_drones() -> void :
	if _drones_btn == null:
		return
	drones_on = not drones_on
	MenuStyle.set_value(_drones_btn, on_off(drones_on))



func _step_fog() -> void :

	if DEMO_FRONT.settings_held():
		fog_idx = DEMO_FRONT.FOG
		MenuStyle.set_value(_fog_btn, NetLobby.FOG_WORDS[fog_idx])
		return
	fog_idx = (clampi(fog_idx, 0, 2) + 1) % (2 if BlackFog.off else 3)
	MenuStyle.set_value(_fog_btn, NetLobby.FOG_WORDS[fog_idx])



func _step_ai() -> void :
	ai_general = AI_GENERAL_PICK.next(ai_general)
	AI_GENERAL_PICK.chosen = ai_general
	MenuStyle.set_value(_ai_btn, AI_GENERAL_PICK.word(ai_general))



func _step_supply() -> void :
	ai_supply = AI_SUPPLY.next(ai_supply)
	AI_SUPPLY.chosen = ai_supply
	MenuStyle.set_value(_supply_btn, AI_SUPPLY.word(ai_supply))



static func size_value(idx: int) -> String:
	if idx >= MAP_SIZE_SHOWN.size():
		return String(TOWN_SIZE_FILE_WORD[clampi(idx - MAP_SIZE_SHOWN.size(), 0, 1)])
	return MAP_SIZE_SHOWN[clampi(idx, 0, MAP_SIZE_SHOWN.size() - 1)]




static func size_steps(m: int) -> int:
	if m == Map.REALEAST and EastTowns.offered:
		return EastTowns.STEP_XL + 1
	return MAP_SIZE_NAME.size()




static func size_locked(m: int, idx: int) -> bool:
	return DEMO_FRONT.on and m == Map.REALEAST and EastTowns.is_step(idx)



static func size_shown(idx: int) -> String:
	if old_size_words:
		return size_value(idx)
	if idx >= MAP_SIZE_WORD.size():
		return String(EastTowns.WORD[clampi(idx - MAP_SIZE_WORD.size(), 0, 1)])
	return MAP_SIZE_WORD[clampi(idx, 0, MAP_SIZE_WORD.size() - 1)]



static func size_plain(idx: int) -> bool:
	return idx == 0 or (idx == 1 and not old_size_words)




func _size_calm() -> bool:
	var at: int = _note_map if _note_map >= 0 else map_idx
	return map_size == 0 if at == Map.FARMS else size_plain(map_size)




static func _shown_size(idx: int, m: = -1) -> int:
	var steps: = size_steps(m)
	var i: = clampi(idx, 0, steps - 1)
	for n in steps:
		if not HIDDEN_SIZES.has(i):
			return i
		i = (i + 1) % steps
	return clampi(idx, 0, steps - 1)


func _cycle_size() -> void :

	if is_front(_note_map if _note_map >= 0 else map_idx):
		return
	var at_map: int = _note_map if _note_map >= 0 else map_idx
	map_size = _shown_size((map_size + 1) % size_steps(at_map), at_map)
	MenuStyle.set_value(_size_btn, size_shown(map_size), 
		MenuStyle.INK if _size_calm() else MenuStyle.WARN)
	_apply_size_note()



const FRONT_SIZE_NOTE: = {
	Map.CITY: "One size, 1.7 km across. Longer to build than the village.", 
	Map.FRONT: "One size, 2.2 km across. Longer to build, hard on weak systems.", 
	Map.AUTUMN: "One size, 2.2 km across. Longer to build, hard on weak systems.", 
	Map.DESERTMAP: "One size, 2.2 km across. Longer to build, hard on weak systems.", 
	Map.DESERTRIVER: "One size, 2.2 km across. Longer to build, hard on weak systems.", 
	Map.NEWMAP: "Its size is one of its own rows: 1.1, 1.5 or 2.2 km across.", 
	Map.SOVIET: "One size, 1.7 km across. Longer to build than the village.", 
	Map.INDUSTRIAL: "One size, 1.7 km across. Longer to build than the village.", 
	Map.CITYWORKS: "One size, 1.5 km across. Longer to build than the village.", 
}


func _apply_size_note() -> void :
	if _size_note == null:
		return
	var at: int = _note_map if _note_map >= 0 else map_idx
	if is_front(at):

		if _size_btn != null:
			MenuStyle.set_value(_size_btn, "SET WITH THE MAP" if at == Map.NEWMAP else "ONE SIZE", MenuStyle.INK)
		_size_note.text = String(FRONT_SIZE_NOTE.get(at, ""))
		_size_note.add_theme_color_override("font_color", DIM)
		return

	if map_size >= size_steps(at):
		map_size = _shown_size(map_size, at)
	if _size_btn != null:
		MenuStyle.set_value(_size_btn, size_shown(map_size), 
			MenuStyle.INK if _size_calm() else MenuStyle.WARN)
	var notes: Array = FARMS_SIZE_NOTE if at == Map.FARMS else MAP_SIZE_NOTE
	if at != Map.FARMS and not old_size_words:
		notes = MAP_SIZE_WORD_NOTE if old_side_page else MAP_SIZE_WORD_NOTE_SIDE
	_size_note.text = notes[clampi(map_size, 0, notes.size() - 1)]
	if at == Map.REALEAST and map_size == 1 and EastTowns.offered and not old_size_words:
		_size_note.text = SMALL_OF_FOUR_NOTE
	_size_note.add_theme_color_override("font_color", 
		DIM if _size_calm() else MenuStyle.WARN)

	var locked: = size_locked(at, map_size)
	if locked:
		_size_note.text = DEMO_FRONT.WORD
		_size_note.add_theme_color_override("font_color", DIM)
	if _start_btn != null:
		_start_btn.disabled = locked


static func markers_value(idx: int) -> String:
	return String(UnitBadge.MARKER_NAME[clampi(idx, 0, UnitBadge.MARKER_NAME.size() - 1)])





static func preset_note(preset: int, aa: int) -> String:
	var n: String = PRESET_NOTE[clampi(preset, 0, PRESET_NOTE.size() - 1)]
	if aa < 0 or Quality.is_compat():
		return n + CardMemory.note(preset)
	return n.replace(", 4x MSAA", "").replace(", 8x MSAA", "")\
	+ "; anti-aliasing " + Quality.aa_name(aa) + CardMemory.note(preset)





func _make_button(into: Node, text: String, cb: Callable, compact: = false) -> void :
	var b: = MenuStyle.item(text, ROW_W, compact)
	b.pressed.connect(cb)
	b.focus_entered.connect( func() -> void : _focus = _buttons.find(b))
	b.mouse_entered.connect( func() -> void :
		if b.focus_mode != Control.FOCUS_NONE:
			b.grab_focus())
	into.add_child(b)
	_buttons.append(b)




func _map_picture(b: Button, i: int) -> void :
	_picture_behind(b, String(MAP_PICTURE[i]))




func _picture_behind(b: Button, path: String) -> void :
	if not ResourceLoader.exists(path):
		return
	if _map_shader == null:
		_map_shader = Shader.new()
		_map_shader.code = "\nshader_type canvas_item;\nrender_mode unshaded;\nuniform vec2 rect = vec2(380.0, 40.0);\nuniform float strength = 0.42;\nvarying vec2 local;\nvoid vertex() {\n\tlocal = VERTEX / rect;\n}\nvoid fragment() {\n\tvec4 c = texture(TEXTURE, UV);\n\tvec3 q = vec3(0.14) + 0.46 * c.rgb;\n\tfloat y = dot(q, vec3(0.299, 0.587, 0.114));\n\tvec3 g = mix(vec3(y) * vec3(1.0, 0.91, 0.77), q, 0.22);\n\tfloat a = smoothstep(0.0, 0.22, local.x) * (1.0 - smoothstep(0.62, 1.0, local.x))\n\t\t* smoothstep(0.0, 0.18, local.y) * (1.0 - smoothstep(0.82, 1.0, local.y));\n\tCOLOR = vec4(g, a * strength);\n}\n"


















	var pic: = TextureRect.new()
	pic.texture = load(path) as Texture2D
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pic.show_behind_parent = true
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat: = ShaderMaterial.new()
	mat.shader = _map_shader
	pic.material = mat
	pic.resized.connect( func() -> void : mat.set_shader_parameter("rect", pic.size))
	b.add_child(pic)
	b.focus_entered.connect( func() -> void : mat.set_shader_parameter("strength", 0.62))
	b.focus_exited.connect( func() -> void : mat.set_shader_parameter("strength", 0.42))




func _show_page(options: bool, maps: = false, join: = false, host: = false, 
		side: = false, lobby: = false, hunt: = false, single: = false, net: = false, replays: = false) -> void :
	_set_auto(false)
	_on_options = options
	_on_maps = maps and not options
	_on_join = join and not options and not _on_maps
	_on_host = host and not options and not _on_maps and not _on_join
	_on_side = side and not options and not _on_maps and not _on_join and not _on_host
	_on_lobby = lobby and _lobby_page != null and not options and not _on_maps and not _on_join\
	and not _on_host and not _on_side
	_on_hunt = hunt and (_hunt_page != null or _defend_page != null) and not options and not _on_maps and not _on_join\
	and not _on_host and not _on_side and not _on_lobby
	_on_defend = _on_defend and _on_hunt and _defend_page != null
	var deeper: = options or _on_maps or _on_join or _on_host or _on_side or _on_lobby or _on_hunt
	_on_replays = replays and _replays_page != null and not deeper
	deeper = deeper or _on_replays
	_on_credits = _want_credits and _credits_page != null and not deeper
	_want_credits = false
	deeper = deeper or _on_credits
	_on_single = single and not deeper
	_on_net = net and not deeper and not _on_single
	_main_page.visible = not deeper and not _on_single and not _on_net
	_single_page.visible = _on_single
	_net_page.visible = _on_net
	_options_scroll.visible = options
	_maps_page.visible = _on_maps
	if _side_page != null:
		_side_page.visible = _on_side

	if _on_side and not old_side_page:
		_note_map = map_idx
		_apply_size_note()


	if _on_side and not old_side_start:
		var open: = _open_side(faction_idx)
		if open != faction_idx:
			faction_idx = open
			_apply_enemy_note()
		_mark_side()
	if _join_page != null:
		_join_page.visible = _on_join
	if _host_page != null:
		_host_page.visible = _on_host
	if _lobby_page != null:
		_lobby_page.visible = _on_lobby
		_lobby_page.set_open(_on_lobby)
	if _hunt_page != null:
		_hunt_page.visible = _on_hunt and not _on_defend
	if _replays_page != null:
		_replays_page.visible = _on_replays
	if _credits_page != null:
		_credits_page.visible = _on_credits
	if _defend_page != null:
		_defend_page.visible = _on_defend
	if hunt_army != null and not _on_hunt and not _on_lobby:
		hunt_army.visible = false
	if _net_label != null:
		_net_label.visible = _main_page.visible and _net_label.text != ""

	_slab_to(SLAB_WIDE if _on_lobby or _on_defend or (_on_maps and _maps_wide) or (_on_single and _single_wide) else SLAB_W)
	if _on_credits:
		_slab_to(SLAB_WIDE)

	for c in _chrome.slice(1):
		c.visible = not _on_lobby
	_place_hint.call_deferred()

	_buttons.clear()
	var page: = _current_page()
	for child in _collect_buttons(page):
		_buttons.append(child)




	_focus = faction_idx if _on_side else 0
	if _on_maps and map_idx >= 0 and map_idx < _map_buttons.size():
		_focus = maxi(_buttons.find(_map_buttons[map_idx]), 0)

	if _on_lobby and _lobby_page.primary() != null:
		_focus = maxi(_buttons.find(_lobby_page.primary()), 0)

	if _on_side and _start_btn != null and not old_side_start:
		_focus = maxi(_buttons.find(_start_btn), 0)
	_grab(_focus)





func _place_hint() -> void :
	if _hint == null or _mark == null or _root == null:
		return

	if _notes != null:
		_notes.set_main(_main_page.visible and not _on_auto)
	var bottom: float = _root.size.y if _root.size.y > 100.0 else 900.0


	if _on_auto and auto_page != null:
		var fy: = minf(auto_page.foot_bottom() + 14.0, bottom - 36.0)
		_hint.position = Vector2(COL_X, fy)
		_mark.position = Vector2(COL_X, fy + 17.0)
		return
	_hint.text = MAIN_HINT if _main_page.visible else (OPTIONS_HINT if _on_options else PAGE_HINT)


	if _on_side and _supply_btn != null and is_instance_valid(_supply_btn) and _supply_btn.has_focus():
		_hint.text = AI_SUPPLY.NOTE
	var y: = bottom - HINT_FROM_BOTTOM
	var page: = _current_page()
	if _on_options and _options_scroll != null:

		_options_scroll.size.y = bottom - _options_scroll.position.y - HINT_FROM_BOTTOM - 10.0



		for ch in _options_scroll.get_children():
			if ch is Control and (ch as Control).visible:
				y = maxf(y, _options_scroll.position.y + (ch as Control).size.y + 10.0)
	elif _on_lobby and _lobby_page != null:

		_lobby_page.fit(bottom - _lobby_page.position.y - HINT_FROM_BOTTOM - 10.0)
		y = maxf(y, page.position.y + page.get_combined_minimum_size().y + 26.0)
	elif _on_replays and _replays_page != null:
		_replays_page.fit(bottom - _replays_page.position.y - HINT_FROM_BOTTOM - 10.0)
		y = maxf(y, page.position.y + page.get_combined_minimum_size().y + 26.0)
	elif _on_credits and _credits_page != null:
		_hint.text = CreditsPage.HINT
		_credits_page.fit(bottom - _credits_page.position.y - HINT_FROM_BOTTOM - 10.0)
		y = maxf(y, page.position.y + page.get_combined_minimum_size().y + 26.0)
	elif page != null:
		y = maxf(y, page.position.y + page.get_combined_minimum_size().y + 26.0)
	y = minf(y, bottom - 40.0)
	_hint.position = Vector2(COL_X, y)
	_mark.position = Vector2(COL_X, y + 22.0)


func set_join_note(t: String) -> void :
	if _join_note != null:
		_join_note.text = t
		_join_note.visible = t != ""
		_place_hint.call_deferred()


func _collect_buttons(n: Node) -> Array[Button]:
	var out: Array[Button] = []
	for c in n.get_children():
		if c is Button:

			if (c as Button).focus_mode != Control.FOCUS_NONE and (c as Button).visible:
				out.append(c)
		else:
			out.append_array(_collect_buttons(c))
	return out


func _grab(i: int) -> void :
	if _buttons.is_empty():
		return
	_focus = wrapi(i, 0, _buttons.size())
	_buttons[_focus].grab_focus()


func _open_options() -> void :
	_show_page(true)



func _open_notes() -> void :
	if _notes != null:
		_notes.open()


func _close_options() -> void :
	_show_page(false)



func _open_single() -> void :
	_show_page(false, false, false, false, false, false, false, true)



func _close_single() -> void :
	_show_page(false)



func _back_to_single() -> void :
	_show_page(false, false, false, false, false, false, false, true)



func _open_replays() -> void :
	if not ReplayRec.allowed:
		return
	if _replays_page == null:
		_replays_page = ReplaysPage.new(get_parent() as Game, _make_button, _join, func() -> void : _show_page(false))
		_replays_page.name = "ReplaysPage"
		_replays_page.position = Vector2(COL_X, PAGE_Y)
		_replays_page.visible = false
		_root.add_child(_replays_page)
	else:
		_replays_page.refresh()
	_show_page(false, false, false, false, false, false, false, false, false, true)



func _open_credits() -> void :
	if _credits_page == null:
		_credits_page = CreditsPage.new(_make_button, func() -> void : _show_page(false))
		_credits_page.name = "CreditsPage"
		_credits_page.position = Vector2(COL_X, PAGE_Y)
		_credits_page.visible = false
		_root.add_child(_credits_page)
	_want_credits = true
	_show_page(false)
	_credits_page.opened()



func _on_multiplayer() -> void :
	if DEMO_FRONT.on:
		return
	if steam_up() and _lobby_page != null:
		_on_lobby_btn()
	else:
		_show_page(false, false, false, false, false, false, false, false, true)


func _close_net() -> void :
	_show_page(false)



func _back_to_net() -> void :
	_show_page(false, false, false, false, false, false, false, false, true)



func _on_play() -> void :
	infantry = false
	_show_page(false, true)



func open_infantry() -> void :
	if _gen_page != null and is_instance_valid(_gen_page):
		return
	infantry = true
	_gen_page = MapGenPage.open_infantry(self, gen_code, _infantry_next)



func _infantry_next(code: String) -> void :
	gen_code = code
	map_idx = Map.NEWMAP
	rts_rules = MatchConfig.RtsRules.LEGACY if RtsConquest.off else MatchConfig.RtsRules.CONQUEST
	_show_page(false, false, false, false, true)
	_apply_mode()





func open_auto() -> void :
	if auto_page == null:
		auto_page = AutoBattlerPage.new()
		auto_page.name = "AutoBattler"
		auto_page.visible = false
		_root.add_child(auto_page)

		_root.move_child(auto_page, _hint.get_index())


		auto_page.back_pressed.connect( func() -> void :
			if auto_page.lobby_mode:
				_back_to_lobby()
				return
			_back_to_single())
		auto_page.start_pressed.connect( func(spectate: bool) -> void :
			if auto_page.lobby_mode:
				_back_to_lobby()
				return
			auto_battle_pressed.emit(spectate))
		auto_page.set_net(_net_role, _net_versus)
	_show_page(false)
	_set_auto(true)
	_main_page.visible = false
	if _net_label != null:
		_net_label.visible = false
	_buttons.clear()
	var f: = get_viewport().gui_get_focus_owner()
	if f != null:
		f.release_focus()
	_place_hint.call_deferred()



func _set_auto(on: bool) -> void :
	_on_auto = on and auto_page != null
	if auto_page != null:
		auto_page.visible = _on_auto
	for c in _chrome:
		c.visible = not _on_auto
	if _hint != null:
		_hint.text = AUTO_HINT if _on_auto else MAIN_HINT


func _close_maps() -> void :

	if _net_role == Net.Role.HOST:
		_show_page(false, false, false, true)
	else:
		_back_to_single()



func _pick_map(i: int) -> void :

	if i == Map.NEWMAP and not MapGen.off:
		_open_gen()
		return
	map_idx = i
	_show_page(false, false, false, false, true)



func _open_gen() -> void :
	if _gen_page != null and is_instance_valid(_gen_page):
		return
	_gen_page = MapGenPage.open_in(self, gen_code, _gen_next)



func _gen_next(code: String) -> void :
	gen_code = code
	map_idx = Map.NEWMAP
	_show_page(false, false, false, false, true)




func _side_row(i: int) -> void :
	if old_side_start:
		_pick_side(i)
		return
	_choose_side(i)





func _pick_side(i: int) -> void :
	if not _choose_side(i):
		return
	spectate = false
	play_pressed.emit(map_idx)




func _choose_side(i: int) -> bool:
	if DEMO_FRONT.side_locked(i):
		return false
	faction_idx = clampi(i, 0, Faction.NAME.size() - 1)
	_mark_side()

	_apply_enemy_note()
	return true



func _start_match() -> void :

	if size_locked(map_idx, map_size):
		return
	faction_idx = _open_side(faction_idx)
	spectate = false
	play_pressed.emit(map_idx)



func _open_side(i: int) -> int:
	if i >= 0 and i < Faction.NAME.size() and not faction_hidden(i) and not DEMO_FRONT.side_locked(i):
		return i
	for f in Faction.NAME.size():
		if not faction_hidden(f) and not DEMO_FRONT.side_locked(f):
			return f
	return clampi(i, 0, Faction.NAME.size() - 1)




func _mark_side() -> void :
	for f in _side_marks.size():
		var on: = f == faction_idx
		_side_marks[f].on = on
		_side_marks[f].queue_redraw()
		var b: Button = _side_buttons[f] if f < _side_buttons.size() else null
		if b != null and not DEMO_FRONT.locked(b):
			b.add_theme_color_override("font_color", Faction.ACCENT[f].lightened(0.35) if on else DIM)



func _pick_spectate() -> void :
	if DEMO_FRONT.on:
		return
	spectate = true
	play_pressed.emit(map_idx)


func _close_side() -> void :

	if infantry:
		_back_to_single()
		open_infantry()
		return
	_show_page(false, true)



static func mode_value(r: int, t: = 0) -> String:
	if r != MatchConfig.RtsRules.CONQUEST:
		return "LEGACY"
	return "CONQUEST" if t <= 0 else "CONQUEST  %d" % t



static func tickets_value(t: int) -> String:
	return "BY MAP" if t <= 0 else str(t)


func _cycle_mode() -> void :

	if infantry or DEMO_FRONT.settings_held():
		_apply_mode()
		return
	var i: = MODE_ROW.find([rts_rules if rts_rules == MatchConfig.RtsRules.CONQUEST else 0, 
		rts_tickets if rts_rules == MatchConfig.RtsRules.CONQUEST else 0])
	var nx: Array = MODE_ROW[(i + 1) % MODE_ROW.size()]
	rts_rules = int(nx[0])
	rts_tickets = int(nx[1])

	rules_left = rts_rules
	tickets_left = rts_tickets
	_apply_mode()



func _apply_mode() -> void :
	if _rules_btn == null:
		return
	if RtsConquest.off:
		rts_rules = MatchConfig.RtsRules.LEGACY
	elif infantry:
		rts_rules = MatchConfig.RtsRules.CONQUEST

	elif DEMO_FRONT.settings_held():
		rts_rules = MatchConfig.RtsRules.CONQUEST
		rts_tickets = 0
	MenuStyle.set_value(_rules_btn, mode_value(rts_rules, rts_tickets))
	if _rules_note != null:
		_rules_note.text = "Hold more flags than the enemy. His tickets run down."\
		if rts_rules == MatchConfig.RtsRules.CONQUEST else "Take or destroy every enemy base to win."
	_place_hint.call_deferred()




func _cycle_enemy() -> void :

	if DEMO_FRONT.on:
		enemy_idx = Faction.Kind.RED
		_apply_enemy_note()
		return
	if three_sides and MatchSeats.on and many_sides == 0:

		three_sides = false
		many_sides = MatchSeats.MOST_SIDES
		_apply_enemy_note()
		return
	if three_sides or many_sides > 0:
		three_sides = false
		many_sides = 0
		enemy_idx = 0
		while faction_hidden(enemy_idx):
			enemy_idx = (enemy_idx + 1) % Faction.NAME.size()
		_apply_enemy_note()
		return
	var was: = enemy_idx
	enemy_idx = (enemy_idx + 1) % Faction.NAME.size()
	while faction_hidden(enemy_idx) or DEMO_FRONT.faction_locked(enemy_idx):
		enemy_idx = (enemy_idx + 1) % Faction.NAME.size()

	if enemy_idx <= was and three_offered() and not DEMO_FRONT.on:
		three_sides = true
	_apply_enemy_note()




static func three_offered() -> bool:
	if not Game.three_sides_on:
		return false
	for f in Faction.NAME.size():
		if faction_hidden(f):
			return false
	return true


func _apply_enemy_note() -> void :
	if three_sides and ( not three_offered() or DEMO_FRONT.on):
		three_sides = false
	if DEMO_FRONT.on:
		many_sides = 0
	if many_sides > 0 and not (three_offered() and MatchSeats.on):
		many_sides = 0

	if _watch_note != null:
		_watch_note.text = "The AI plays all six sides." if many_sides > 0 else (
			"The AI plays all three sides." if three_sides else "The AI plays both sides.")

	if many_sides > 0:
		if _enemy_btn != null:
			MenuStyle.set_value(_enemy_btn, MANY_WORD)
		if _enemy_note != null:
			_enemy_note.text = "Six sides, every army on the map twice. Everyone for himself."
		_place_hint.call_deferred()
		return
	if three_sides:
		if _enemy_btn != null:
			MenuStyle.set_value(_enemy_btn, THREE_WORD)
		if _enemy_note != null:
			_enemy_note.text = "Three sides, one of each army. Every side fights the other two."
		_place_hint.call_deferred()
		return
	if _enemy_btn != null:
		MenuStyle.set_value(_enemy_btn, Faction.side_word(enemy_idx), 
			Faction.ACCENT[enemy_idx].lightened(0.35))
	if _enemy_note != null:
		_enemy_note.text = Faction.NOTE[enemy_idx]\
		+ ". The same kit as yours fights as the %s, in %s bands." % [
			Faction.side_word(enemy_idx, true), _band_word(enemy_idx)]\
			if enemy_idx == faction_idx else Faction.NOTE[enemy_idx]


	if DEMO_FRONT.on and _enemy_note != null:
		_enemy_note.text = DEMO_FRONT.ENEMY_NOTE
	_place_hint.call_deferred()



static func _band_word(f: int) -> String:
	match f:
		Faction.Kind.BLUE: return "pale blue"
		Faction.Kind.RED: return "orange"
	return "amber"


func _on_quit() -> void :
	quit_pressed.emit()


func _current_page() -> VBoxContainer:
	if _on_options:
		return _options_page
	if _on_maps:
		return _maps_page
	if _on_side:
		return _side_page
	if _on_join:
		return _join_page
	if _on_host:
		return _host_page
	if _on_lobby and _lobby_page != null:
		return _lobby_page
	if _on_defend and _defend_page != null:
		return _defend_page
	if _on_hunt and _hunt_page != null:
		return _hunt_page
	if _on_replays and _replays_page != null:
		return _replays_page
	if _on_credits and _credits_page != null:
		return _credits_page
	if _on_single:
		return _single_page
	if _on_net:
		return _net_page
	return _main_page



static func steam_up() -> bool:
	return NetLobby.i != null and NetLobby.i.on()



func _on_lobby_btn() -> void :
	_show_page(false, false, false, false, false, true)



func open_hunt() -> void :
	if _hunt_page == null:
		_hunt_page = HuntPage.new(_make_button, open_hunt_army)
		_hunt_page.position = Vector2(COL_X, PAGE_Y)
		_hunt_page.visible = false
		_root.add_child(_hunt_page)
		_hunt_page.back_pressed.connect(_back_to_single)
		_hunt_page.start_pressed.connect( func(h: HuntSlots) -> void : hunt_pressed.emit(h))
		_hunt_page.rebuilt.connect(_ring_refresh)
	_on_defend = false
	_show_page(false, false, false, false, false, false, true)



func open_defend() -> void :
	if _defend_page == null:
		_defend_page = DefendPage.new(_make_button)
		_defend_page.position = Vector2(COL_X, PAGE_Y - MAPS_PAGE_UP)
		_defend_page.visible = false
		_root.add_child(_defend_page)
		_defend_page.back_pressed.connect(_back_to_single)
		_defend_page.start_pressed.connect( func(st: DefendSetup) -> void : defend_pressed.emit(st))
		_defend_page.rebuilt.connect(_ring_refresh)
	_on_defend = true
	_show_page(false, false, false, false, false, false, true)




func open_hunt_army(a: Army, seat: String, cap: int, purse: int, done_cb: Callable) -> void :
	if hunt_army == null:
		hunt_army = HuntArmyView.new()
		hunt_army.name = "HuntArmy"
		hunt_army.visible = false
		_root.add_child(hunt_army)
	for c in hunt_army.done.get_connections():
		hunt_army.done.disconnect(c.callable)
	hunt_army.done.connect( func(got: Army) -> void :
		done_cb.call(got)
		_grab(_focus), CONNECT_ONE_SHOT)
	_root.move_child(hunt_army, _root.get_child_count() - 1)

	var f: = get_viewport().gui_get_focus_owner()
	if f != null:
		f.release_focus()
	hunt_army.open(a, seat, cap, purse)


func _close_lobby() -> void :
	_show_page(false)



func open_sandbox_for_lobby() -> void :
	open_auto()
	auto_page.set_lobby_mode(true)


func _back_to_lobby() -> void :
	if auto_page != null:
		auto_page.set_lobby_mode(false)
	_show_page(false, false, false, false, false, true)
	if _lobby_page != null:
		_lobby_page.rebuild()



func _ring_refresh() -> void :
	_buttons.clear()
	for b in _collect_buttons(_current_page()):
		_buttons.append(b)

	_place_hint.call_deferred()
	if not _buttons.is_empty():
		_focus = clampi(_focus, 0, _buttons.size() - 1)
	_place_hint.call_deferred()



func _on_host_btn() -> void :
	if _net_role != Net.Role.HOST:
		host_pressed.emit()
	_show_page(false, false, false, true)


func _close_host() -> void :
	_back_to_net()


func _stop_hosting() -> void :
	if _net_role == Net.Role.HOST:
		host_pressed.emit()
	_back_to_net()



func _on_join_btn() -> void :
	if _net_role == Net.Role.CLIENT:
		leave_pressed.emit()
		return
	_show_page(false, false, true)
	join_page_toggled.emit(true)


func _close_join() -> void :
	_back_to_net()
	join_page_toggled.emit(false)


func set_join_address(a: String) -> void :
	if _addr != null and a != "":
		_addr.text = a




func set_net_state(role: int, _stage: int, status: String, lan: Dictionary, 
		versus: = false, invite: = "", return_code: = "") -> void :

	if EARLY_ACCESS.shown():
		status = status.replace("your tester", "the other player")
	_net_role = role
	if _return_btn != null:
		_return_btn.visible = return_code != ""
		if return_code == "" and _join_note != null and _join_note.visible:
			set_join_note("")
	MenuStyle.set_value(_mode_btn, "VERSUS" if versus else "CO-OP")
	if _invite_btn != null:
		_invite_btn.visible = invite != ""
	if _host_status != null:
		_host_status.text = status if role == Net.Role.HOST else ""




	if _host_btn != null:
		_host_btn.text = "HOSTING  ›" if role == Net.Role.HOST else "HOST"
		_host_btn.visible = role != Net.Role.CLIENT and not demo()
	if _join_btn != null:
		_join_btn.text = "LEAVE" if role == Net.Role.CLIENT else "JOIN"
		_join_btn.visible = role != Net.Role.HOST and not demo()

	if _lobby_page != null and _on_lobby:
		_lobby_page.rebuild()


	if not single_alone_on:

		_mode_shown(_play_btn, role != Net.Role.CLIENT)
		_mode_shown(_campaign_btn, role == Net.Role.OFF)

		_mode_shown(_hunt_btn, role == Net.Role.OFF)
		_mode_shown(_defend_btn, role == Net.Role.OFF)
		_mode_shown(_bench_btn, role == Net.Role.OFF)

		_mode_shown(_auto_btn, role != Net.Role.CLIENT and not AUTO_BATTLER_HIDDEN)
	_net_versus = versus
	if auto_page != null:
		auto_page.set_net(role, versus)
	if _net_label != null:

		_net_label.text = status.get_slice("\n", 0) if role == Net.Role.HOST else status
		_net_label.visible = status != "" and _main_page.visible
	if _join_status != null:
		_join_status.text = status if role != Net.Role.HOST else ""
	var keys: = ",".join(PackedStringArray(lan.keys()))
	if _lan_box != null and keys != _lan_keys:
		_lan_keys = keys
		for c in _lan_box.get_children():
			_lan_box.remove_child(c)
			c.queue_free()
		if lan.is_empty():
			_lan_box.add_child(_indent(MenuStyle.note(
				"no games found on this network yet …", MUTE, ROW_W)))
		for ip in lan:
			var h: Dictionary = lan[ip]
			var where: = "%s:%d" % [ip, int(h.get("port", Net.PORT))]
			_make_button(_lan_box, "%s   %s%s" % [str(h.get("name", "?")), ip, 
				"   in a match" if h.get("match", false) else ""], 
				func() -> void : join_requested.emit(where))

	_buttons.clear()
	for b in _collect_buttons(_current_page()):
		_buttons.append(b)
	if not _buttons.is_empty():
		_focus = clampi(_focus, 0, _buttons.size() - 1)
	_place_hint.call_deferred()




func _nudge_graphics(d: int) -> void :
	var was: = graphics_preset

	graphics_preset = clampi(graphics_preset + d, FIRST_PRESET, mini(LAST_PRESET, CardMemory.ceiling()))
	if graphics_preset != was:
		_apply_gfx_label()
		graphics_changed.emit(graphics_preset)
		_refresh_reflections()


func _apply_gfx_label() -> void :
	var i: = clampi(graphics_preset, 0, Quality.LEVELS - 1)
	MenuStyle.set_value(_gfx_row, Quality.PRESET_NAME[i], ACCENT)
	if _gfx_note != null:
		_gfx_note.text = preset_note(i, aa_mode)


func _cycle_aa() -> void :
	if Quality.is_compat():
		return
	set_aa_mode(Quality.aa_next(aa_mode))
	aa_changed.emit(aa_mode)

	if _aa_note != null:
		_aa_note.visible = true


func _cycle_cleanup() -> void :
	set_cleanup((cleanup_idx + 1) % Game.CLEANUP_NAME.size())
	cleanup_changed.emit(cleanup_idx)




func _unhandled_input(e: InputEvent) -> void :
	if not visible or not (e is InputEventKey) or not e.pressed or e.echo:
		return


	if _on_auto or (_notes != null and _notes.is_open()):
		return

	if _gen_page != null and is_instance_valid(_gen_page):
		return

	if hunt_army != null and hunt_army.visible:
		return




	var with_keys: = get_viewport().gui_get_focus_owner()
	if menu_box_on and (with_keys is LineEdit or with_keys is TextEdit):
		return


	var held: = _buttons.find(with_keys) if (with_keys is Button or not menu_box_on) else -1
	if held >= 0:
		_focus = held

	if _on_credits and _credits_page != null and _credits_page.key(e as InputEventKey):
		get_viewport().set_input_as_handled()
		return
	match (e as InputEventKey).keycode:
		KEY_UP, KEY_W:
			_grab(_focus - 1)
		KEY_DOWN, KEY_S:
			_grab(_focus + 1)
		KEY_LEFT, KEY_A:
			if _on_options or _sound.has_focus():
				_nudge(-1)
			else:
				return
		KEY_RIGHT, KEY_D:
			if _on_options or _sound.has_focus():
				_nudge(1)
			else:
				return
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:





			if get_viewport().gui_get_focus_owner() is Button:
				return
			if not _buttons.is_empty():
				_buttons[_focus].pressed.emit()
		KEY_ESCAPE:
			if _on_options:
				_close_options()
			elif _on_side:
				_close_side()
			elif _on_maps:
				_close_maps()
			elif _on_join:
				_close_join()
			elif _on_host:
				_close_host()
			elif _on_hunt:
				_back_to_single()
			elif _on_replays:
				_show_page(false)
			elif _on_credits:
				_show_page(false)
			elif _on_single:
				_close_single()
			elif _on_net:
				_close_net()
			elif _on_lobby and _lobby_page != null:

				_lobby_page.go_back()
			else:
				return
		_:
			return
	get_viewport().set_input_as_handled()
