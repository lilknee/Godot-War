class_name RoyalePage
extends CanvasLayer


static var _cut_2c3308_1: bool = false
static var _cut_2c3308_2: bool = false
static var _cut_2c3308_3: bool = false
static var _cut_2c3308_4: bool = false
static var _cut_2c3308_5: bool = false
static var _cut_2c3308_6: bool = false
static var _cut_2c3308_7: bool = false
static var _cut_2c3308_8: bool = false
static var _cut_2c3308_9: bool = false
static var _cut_2c3308_10: bool = false
static var _cut_2c3308_11: bool = false
static var _cut_2c3308_12: bool = false
static var _cut_2c3308_13: bool = false
static var _cut_2c3308_14: bool = false
static var _cut_2c3308_15: bool = false
static var _cut_2c3308_16: bool = false
static var _cut_2c3308_17: bool = false
static var _cut_2c3308_18: bool = false
static var _cut_2c3308_19: bool = false
static var _cut_2c3308_20: bool = false
static var _cut_2c3308_21: bool = false
static var _cut_2c3308_22: bool = false
static var _cut_2c3308_23: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const CFG: = "user://royale.cfg"
const CARD: = Vector2(118.0, 92.0)
const GAP: = 8.0
const SPACING: = 1.5
const ZOOM: = 11.0
const CLASSES: = [
	[SoldierClass.Kind.RIFLEMAN, "RIFLEMAN", "rifleman"], 
	[SoldierClass.Kind.LMG, "HEAVY MG", "gunner"], 
	[SoldierClass.Kind.ROCKET, "RPG", "rpg"], 
	[SoldierClass.Kind.MARKSMAN, "MARKSMAN", "marksman"], 
	[SoldierClass.Kind.SNIPER, "SNIPER + SPOTTER", "recon"], 
	[SoldierClass.Kind.MORTAR, "MORTAR, 2 MEN", "mortar_team"], 
	[SoldierClass.Kind.ATGM, "ATGM, 2 MEN", "atgm"], 
]
const SECOND: = {SoldierClass.Kind.SNIPER: SoldierClass.Kind.SPOTTER, 
	SoldierClass.Kind.MORTAR: SoldierClass.Kind.MORTAR_AMMO, SoldierClass.Kind.ATGM: SoldierClass.Kind.ATGM_AMMO}
var royale: Royale = null
var game: Node = null
var kinds: Array = [SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, SoldierClass.Kind.ROCKET, 
	SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN]
var looks: Array = [1, 2, 3, 4, 5]
var faction: = Faction.Kind.BLUE
var held: = 0
var waiting: = false
var men: Array = []
var _stage: = Vector3.ZERO
var _facing: = Vector3.BACK
var _right: = Vector3.RIGHT
var _class_row: Control = null
var _men_row: Control = null
var _side: Control = null
var _start: Control = null
var _back: Control = null
var _look: Control = null
var _map: Control = null
func setup(r: Royale) -> void :
	if not _cut_2c3308_1:
		_cut_2c3308_1 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:setup")
func _load() -> void :
	if not _cut_2c3308_2:
		_cut_2c3308_2 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:_load")
func _riflemen() -> void :
	if not _cut_2c3308_3:
		_cut_2c3308_3 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:_riflemen")
func _save() -> void :
	if not _cut_2c3308_4:
		_cut_2c3308_4 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:_save")
func _fix_looks() -> void :
	if not _cut_2c3308_5:
		_cut_2c3308_5 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:_fix_looks")
func _find_stage() -> void :
	if not _cut_2c3308_6:
		_cut_2c3308_6 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:_find_stage")
func _men_at(i: int) -> Vector3:
	if not _cut_2c3308_7:
		_cut_2c3308_7 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:_men_at")
	var _cut: Vector3
	return _cut
func _rebuild_men() -> void :
	if not _cut_2c3308_8:
		_cut_2c3308_8 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:_rebuild_men")
func _input(e: InputEvent) -> void :
	if not _cut_2c3308_9:
		_cut_2c3308_9 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:_input")
func _build_ui() -> void :
	if not _cut_2c3308_10:
		_cut_2c3308_10 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:_build_ui")
func hold(i: int) -> void :
	if not _cut_2c3308_11:
		_cut_2c3308_11 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:hold")
func _redraw() -> void :
	if not _cut_2c3308_12:
		_cut_2c3308_12 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:_redraw")
func set_class(k: int) -> void :
	if not _cut_2c3308_13:
		_cut_2c3308_13 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:set_class")
func _split(i: int) -> void :
	if not _cut_2c3308_14:
		_cut_2c3308_14 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:_split")
func _free_place(from: int) -> int:
	if not _cut_2c3308_15:
		_cut_2c3308_15 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:_free_place")
	var _cut: int
	return _cut
func step_look(d: int) -> void :
	if not _cut_2c3308_16:
		_cut_2c3308_16 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:step_look")
func set_side(f: int) -> void :
	if not _cut_2c3308_17:
		_cut_2c3308_17 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:set_side")
func set_map(ground: String) -> void :
	if not _cut_2c3308_18:
		_cut_2c3308_18 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:set_map")
func press_start() -> void :
	if not _cut_2c3308_19:
		_cut_2c3308_19 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:press_start")
func press_back() -> void :
	if not _cut_2c3308_20:
		_cut_2c3308_20 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:press_back")
func finish() -> void :
	if not _cut_2c3308_21:
		_cut_2c3308_21 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:finish")
static func class_word(k: int) -> String:
	if not _cut_2c3308_22:
		_cut_2c3308_22 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:class_word")
	var _cut: String
	return _cut
static func card_tex(k: int, f: int) -> Texture2D:
	if not _cut_2c3308_23:
		_cut_2c3308_23 = true
		print("[demo-cut] res://scripts/ui/royale_page.gd:card_tex")
	var _cut: Texture2D
	return _cut
class _HeldMark:
	extends Control
	var page: RoyalePage
	func _process(_d: float) -> void :
		pass
	func _draw() -> void :
		pass
class _Card:
	extends Control
	var page: RoyalePage
	var index: = 0
	var row: = 0
	var tex: Texture2D = null
	var word: = ""
	var lit: = false
	var hover: = false
	var dim: = false
	var _pic: Control = null
	func _ready() -> void :
		pass
	func _gui_input(e: InputEvent) -> void :
		pass
	func _notification(what: int) -> void :
		pass
	func _draw() -> void :
		pass
class _MenRow:
	extends Control
	var page: RoyalePage
	var cards: Array = []
	func _ready() -> void :
		pass
	func _draw() -> void :
		pass
class _ClassRow:
	extends Control
	var page: RoyalePage
	var cards: Array = []
	func _ready() -> void :
		pass
	func _draw() -> void :
		pass
class _ClassCard:
	extends _Card
	var kind: = 0
	func _gui_input(e: InputEvent) -> void :
		pass
class _LookRow:
	extends Control
	var page: RoyalePage
	func _ready() -> void :
		pass
	func _gui_input(e: InputEvent) -> void :
		pass
	func _draw() -> void :
		pass
class _SideChip:
	extends Control
	var page: RoyalePage
	func _ready() -> void :
		pass
	func _gui_input(e: InputEvent) -> void :
		pass
	func _draw() -> void :
		pass
class _MapChip:
	extends Control
	var page: RoyalePage
	func _ready() -> void :
		pass
	func _grounds() -> Array:
		var _cut: Array
		return _cut
	func _gui_input(e: InputEvent) -> void :
		pass
	func _draw() -> void :
		pass
class _GroundChip:
	extends Control
	var page: RoyalePage
	func _ready() -> void :
		pass
	func _word(g: int) -> String:
		var _cut: String
		return _cut
	func _gui_input(e: InputEvent) -> void :
		pass
	func _draw() -> void :
		pass
class _Back:
	extends Control
	var page: RoyalePage
	var hover: = false
	func _ready() -> void :
		pass
	func _gui_input(e: InputEvent) -> void :
		pass
	func _notification(what: int) -> void :
		pass
	func _draw() -> void :
		pass
class _Start:
	extends Control
	var page: RoyalePage
	var hover: = false
	func _ready() -> void :
		pass
	func _gui_input(e: InputEvent) -> void :
		pass
	func _notification(what: int) -> void :
		pass
	func _draw() -> void :
		pass
