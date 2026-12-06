class_name MapGenPage
extends CanvasLayer


static var _cut_593aff_1: bool = false
static var _cut_593aff_2: bool = false
static var _cut_593aff_3: bool = false
static var _cut_593aff_4: bool = false
static var _cut_593aff_5: bool = false
static var _cut_593aff_6: bool = false
static var _cut_593aff_7: bool = false
static var _cut_593aff_8: bool = false
const LAYER: = 60
const CARD_W: = 380.0
var game: Game = null
var local: Local = null
var on_next: = Callable()
var _col: VBoxContainer = null
var _card: Control = null
class Local extends RefCounted:
	signal changed()
	var data: = {}
	var word: = RtsLobby.WORD
	var gen_page: = true
	func i_am_owner() -> bool:
		var _cut: bool
		return _cut
	func rts_data(key: String) -> String:
		var _cut: String
		return _cut
	func set_rts_data(key: String, value: String) -> void :
		pass
	func map_word() -> String:
		var _cut: String
		return _cut
	func fog() -> bool:
		var _cut: bool
		return _cut
	func hunt_ground() -> int:
		var _cut: int
		return _cut
static func wanted() -> bool:
	if not _cut_593aff_1:
		_cut_593aff_1 = true
		print("[demo-cut] res://scripts/ui/map_gen_page.gd:wanted")
	var _cut: bool
	return _cut
static func open(g: Game) -> MapGenPage:
	if not _cut_593aff_2:
		_cut_593aff_2 = true
		print("[demo-cut] res://scripts/ui/map_gen_page.gd:open")
	var _cut: MapGenPage
	return _cut
static func open_infantry(menu: Node, code: String, next: Callable) -> MapGenPage:
	if not _cut_593aff_3:
		_cut_593aff_3 = true
		print("[demo-cut] res://scripts/ui/map_gen_page.gd:open_infantry")
	var _cut: MapGenPage
	return _cut
static func open_in(menu: Node, code: String, next: Callable) -> MapGenPage:
	if not _cut_593aff_4:
		_cut_593aff_4 = true
		print("[demo-cut] res://scripts/ui/map_gen_page.gd:open_in")
	var _cut: MapGenPage
	return _cut
func _ready() -> void :
	if not _cut_593aff_5:
		_cut_593aff_5 = true
		print("[demo-cut] res://scripts/ui/map_gen_page.gd:_ready")
func _redraw() -> void :
	if not _cut_593aff_6:
		_cut_593aff_6 = true
		print("[demo-cut] res://scripts/ui/map_gen_page.gd:_redraw")
func _play() -> void :
	if not _cut_593aff_7:
		_cut_593aff_7 = true
		print("[demo-cut] res://scripts/ui/map_gen_page.gd:_play")
func _unhandled_input(e: InputEvent) -> void :
	if not _cut_593aff_8:
		_cut_593aff_8 = true
		print("[demo-cut] res://scripts/ui/map_gen_page.gd:_unhandled_input")
