class_name HuntArmyView
extends Control


static var _cut_3329bf_1: bool = false
static var _cut_3329bf_2: bool = false
static var _cut_3329bf_3: bool = false
static var _cut_3329bf_4: bool = false
static var _cut_3329bf_5: bool = false
static var _cut_3329bf_6: bool = false
static var _cut_3329bf_7: bool = false
static var _cut_3329bf_8: bool = false
static var _cut_3329bf_9: bool = false
static var _cut_3329bf_10: bool = false
signal done(army: Army)
const MARGIN: = 72.0
const TOP: = 92.0
const COLS: = 8
const CARD_GAP: = 10.0
const CARD_ASPECT: = 424.0 / 512.0
const BUTTON: = Vector2(204.0, 50.0)
const WARN_FOR: = 0.9
var army: Army = null
var faction: = Faction.Kind.BLUE
var side: = 0
var force: = 0
var cap: = 100
var purse: = 4000
var _cards: Array = []
var _warn: = 0.0
var _warn_men: = false
var _clear: Button = null
var _ai: Button = null
var _done: Button = null
static var _title_font: Font = null
func open(a: Army, seat: String, cap_men: int, purse_s: int) -> void :
	if not _cut_3329bf_1:
		_cut_3329bf_1 = true
		print("[demo-cut] res://scripts/ui/hunt_army_view.gd:open")
func _ready() -> void :
	if not _cut_3329bf_2:
		_cut_3329bf_2 = true
		print("[demo-cut] res://scripts/ui/hunt_army_view.gd:_ready")
func _build() -> void :
	if not _cut_3329bf_3:
		_cut_3329bf_3 = true
		print("[demo-cut] res://scripts/ui/hunt_army_view.gd:_build")
func _unhandled_key_input(e: InputEvent) -> void :
	if not _cut_3329bf_4:
		_cut_3329bf_4 = true
		print("[demo-cut] res://scripts/ui/hunt_army_view.gd:_unhandled_key_input")
func _layout() -> void :
	if not _cut_3329bf_5:
		_cut_3329bf_5 = true
		print("[demo-cut] res://scripts/ui/hunt_army_view.gd:_layout")
func step(u: _Card, n: int) -> void :
	if not _cut_3329bf_6:
		_cut_3329bf_6 = true
		print("[demo-cut] res://scripts/ui/hunt_army_view.gd:step")
func _refresh() -> void :
	if not _cut_3329bf_7:
		_cut_3329bf_7 = true
		print("[demo-cut] res://scripts/ui/hunt_army_view.gd:_refresh")
func _process(delta: float) -> void :
	if not _cut_3329bf_8:
		_cut_3329bf_8 = true
		print("[demo-cut] res://scripts/ui/hunt_army_view.gd:_process")
func _draw() -> void :
	if not _cut_3329bf_9:
		_cut_3329bf_9 = true
		print("[demo-cut] res://scripts/ui/hunt_army_view.gd:_draw")
static func _thousands(n: int) -> String:
	if not _cut_3329bf_10:
		_cut_3329bf_10 = true
		print("[demo-cut] res://scripts/ui/hunt_army_view.gd:_thousands")
	var _cut: String
	return _cut
class _Card:
	extends Control
	var view: HuntArmyView = null
	var card: Dictionary = {}
	var tex: Texture2D = null
	var hover: = false
	var pulse: = 0.0
	var _pic: Control = null
	func _init() -> void :
		pass
	func _ready() -> void :
		pass
	func _gui_input(e: InputEvent) -> void :
		pass
	func _notification(what: int) -> void :
		pass
	func _draw() -> void :
		pass
