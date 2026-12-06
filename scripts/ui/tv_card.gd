class_name TvCard
extends CanvasLayer


static var _cut_ea803d_1: bool = false
static var _cut_ea803d_2: bool = false
static var _cut_ea803d_3: bool = false
static var _cut_ea803d_4: bool = false
static var _cut_ea803d_5: bool = false
static var _cut_ea803d_6: bool = false
static var _cut_ea803d_7: bool = false
static var _cut_ea803d_8: bool = false
static var _cut_ea803d_9: bool = false
static var _cut_ea803d_10: bool = false
static var _cut_ea803d_11: bool = false
static var _cut_ea803d_12: bool = false
static var _cut_ea803d_13: bool = false
static var _cut_ea803d_14: bool = false
signal closed()
const W: = 520.0
const LAYER: = 72
const SEEN: = "user://tv.cfg"
const LINES: = [
	"Clips from every player, in the game. It is on the main menu.", 
	"Press R in a match to record, and R again to stop. The clip goes up by itself, under the map's name.", 
	"R uses Steam's recorder. Switch it on once: Steam, Settings, Game Recording, Record in Background.", 
]
const SEEN_KEY: = "seen_r"
static var enabled: = not UserArgs.args.has("--notvcard")
static var _open: TvCard = null
var menu: Node = null
var _root: Control
var _panel: PanelContainer
var _buttons: Array[Button] = []
var _focus: = 0
static func seen() -> bool:
	if not _cut_ea803d_1:
		_cut_ea803d_1 = true
		print("[demo-cut] res://scripts/ui/tv_card.gd:seen")
	var _cut: bool
	return _cut
static func _keep_seen() -> void :
	if not _cut_ea803d_2:
		_cut_ea803d_2 = true
		print("[demo-cut] res://scripts/ui/tv_card.gd:_keep_seen")
static func is_open() -> bool:
	if not _cut_ea803d_3:
		_cut_ea803d_3 = true
		print("[demo-cut] res://scripts/ui/tv_card.gd:is_open")
	var _cut: bool
	return _cut
static func offer(over: Node) -> void :
	if not _cut_ea803d_4:
		_cut_ea803d_4 = true
		print("[demo-cut] res://scripts/ui/tv_card.gd:offer")
static func put_up(over: Node) -> TvCard:
	if not _cut_ea803d_5:
		_cut_ea803d_5 = true
		print("[demo-cut] res://scripts/ui/tv_card.gd:put_up")
	var _cut: TvCard
	return _cut
func _ready() -> void :
	if not _cut_ea803d_6:
		_cut_ea803d_6 = true
		print("[demo-cut] res://scripts/ui/tv_card.gd:_ready")
func _exit_tree() -> void :
	if not _cut_ea803d_7:
		_cut_ea803d_7 = true
		print("[demo-cut] res://scripts/ui/tv_card.gd:_exit_tree")
func close() -> void :
	if not _cut_ea803d_8:
		_cut_ea803d_8 = true
		print("[demo-cut] res://scripts/ui/tv_card.gd:close")
func _watch() -> void :
	if not _cut_ea803d_9:
		_cut_ea803d_9 = true
		print("[demo-cut] res://scripts/ui/tv_card.gd:_watch")
func _word(text: String, weight: int, colour: Color) -> Label:
	if not _cut_ea803d_10:
		_cut_ea803d_10 = true
		print("[demo-cut] res://scripts/ui/tv_card.gd:_word")
	var _cut: Label
	return _cut
func _inset(c: Control) -> Control:
	if not _cut_ea803d_11:
		_cut_ea803d_11 = true
		print("[demo-cut] res://scripts/ui/tv_card.gd:_inset")
	var _cut: Control
	return _cut
func _item(col: Control, text: String, cb: Callable) -> Button:
	if not _cut_ea803d_12:
		_cut_ea803d_12 = true
		print("[demo-cut] res://scripts/ui/tv_card.gd:_item")
	var _cut: Button
	return _cut
func _grab(k: int) -> void :
	if not _cut_ea803d_13:
		_cut_ea803d_13 = true
		print("[demo-cut] res://scripts/ui/tv_card.gd:_grab")
func _input(e: InputEvent) -> void :
	if not _cut_ea803d_14:
		_cut_ea803d_14 = true
		print("[demo-cut] res://scripts/ui/tv_card.gd:_input")
